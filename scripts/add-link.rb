#!/usr/bin/env ruby
# Adds an entry to the Math and AI list from a link: a YouTube video, an arXiv paper, or any web page.
# It fills in what it can find (title, date, source, and authors or speakers) and you can override
# any field with a flag.
#
#   ruby scripts/add-link.rb URL [--tags TYPE] [--people "A, B and C"] [options]
#   (on this machine also: mathai-add ..., a launcher in ~/Tools/Website that runs this script)
#
#   --tags TYPE       The entry's type (the `topics` field). Short forms work: "talks" -> "Talks & Panels".
#                     Comma-separate several types; the entry is filed under the first one.
#                     Without it, the type is guessed: videos -> Talks & Panels, arXiv -> Recent Results,
#                     other pages -> Blog Posts.
#   --people NAMES    Authors / speakers. Replaces whatever was guessed.
#   --title TEXT      Use instead of the fetched title.
#   --source TEXT     Use instead of the fetched source, e.g. "YouTube: Numberphile".
#   --date DATE       YYYY-MM-DD or YYYY, instead of the fetched date.
#   --description T   A short note (Markdown works).
#   --link LABEL=URL  An extra link shown on the right; repeat for more, e.g. --link "Slides=https://..."
#   --website         Write to the website's _data/mathai.yml. By default the entry goes to the working copy
#                     in Obsidian (Notes/Math and AI/Math and AI List.md), if it exists.
#   --file PATH       Write to this file instead (a .yml file, or a note with the list in a ```yaml block).
#   -n, --dry-run     Print the entry without changing anything.
#
# The entry goes at the top of its type's group, so "Grouped by type" shows newest additions first.
# Guessed speakers are marked "(guessed)" in the output: check them. Uses only Ruby's standard library.

require "net/http"
require "uri"
require "json"
require "cgi"
require "optparse"

WEBSITE_FILE = File.expand_path("../_data/mathai.yml", __dir__)
VAULT_FILE = File.expand_path("~/Documents/Academic/Notes/Math and AI/Math and AI List.md")
TYPES = ["Blogs", "Blog Posts", "Essays & Articles", "Declarations & Statements", "Classics",
         "Talks & Panels", "Recent Results", "Using AI for Research", "Education",
         "Interview Series", "SAIR", "Candid Reactions"].freeze

opts = { links: [] }
parser = OptionParser.new do |o|
  o.banner = "Usage: mathai-add URL [--tags TYPE] [--people NAMES] [options]"
  o.on("--tags TYPE", "--type TYPE", "Type(s), comma-separated: #{TYPES.join(', ')}") { |v| opts[:tags] = v }
  o.on("--people NAMES", "Authors or speakers, e.g. \"Terence Tao and Yu Deng\"") { |v| opts[:people] = v }
  o.on("--title TITLE", "Use this title instead of the fetched one") { |v| opts[:title] = v }
  o.on("--source SOURCE", "Use this source instead of the fetched one") { |v| opts[:source] = v }
  o.on("--date DATE", "YYYY-MM-DD or YYYY, instead of the fetched one") { |v| opts[:date] = v }
  o.on("--description TEXT", "A short note (Markdown works)") { |v| opts[:description] = v }
  o.on("--link LABEL=URL", "Extra link on the right; repeat for more") do |v|
    label, href = v.split("=", 2)
    abort "--link needs LABEL=URL, got: #{v}" unless href && !label.strip.empty?
    opts[:links] << [label.strip, href.strip]
  end
  o.on("--website", "Write to the website's _data/mathai.yml") { opts[:file] = WEBSITE_FILE }
  o.on("--file PATH", "Write to this file instead") { |v| opts[:file] = File.expand_path(v) }
  o.on("-n", "--dry-run", "Print the entry without changing anything") { opts[:dry] = true }
end
parser.parse!
url = ARGV.shift&.strip
abort parser.help unless url
url = "https://#{url}" unless url.match?(%r{\Ahttps?://})

# Match a type the way you'd type it: exact, then case-insensitive start, then any word.
def resolve_type(t)
  t = t.strip
  return t if TYPES.include?(t)
  d = t.downcase
  hit = TYPES.find { |x| x.downcase == d } || TYPES.find { |x| x.downcase.start_with?(d) } ||
        TYPES.find { |x| x.downcase.split(/[\s&]+/).any? { |w| w.start_with?(d) } }
  return hit if hit
  warn "Note: \"#{t}\" is a new type; it will get its own filter chip and group."
  t
end

# ---------- Fetching ----------

def fetch(url, limit = 5)
  uri = URI(url)
  req = Net::HTTP::Get.new(uri, "User-Agent" => "Mozilla/5.0 (X11; Linux x86_64) Firefox/140.0",
                                "Accept-Language" => "en-US")
  res = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                        open_timeout: 15, read_timeout: 25) { |h| h.request(req) }
  if res.is_a?(Net::HTTPRedirection) && limit > 0
    return fetch(URI.join(url, res["location"]).to_s, limit - 1)
  end
  res.is_a?(Net::HTTPSuccess) ? res.body.to_s.force_encoding("UTF-8").scrub : ""
rescue StandardError => e
  warn "Couldn't fetch #{url}: #{e.message}"
  ""
end

def meta(html, *names)
  names.each do |n|
    m = html.match(/<meta[^>]+(?:property|name)=["']#{Regexp.escape(n)}["'][^>]+content=["']([^"']*)["']/i) ||
        html.match(/<meta[^>]+content=["']([^"']*)["'][^>]+(?:property|name)=["']#{Regexp.escape(n)}["']/i)
    return CGI.unescapeHTML(m[1]).strip if m && !m[1].strip.empty?
  end
  nil
end

# arXiv titles and names often use TeX accents, e.g. Schr\"odinger.
TEX_ACCENTS = { '"' => "̈", "'" => "́", "`" => "̀", "^" => "̂", "~" => "̃",
                "c" => "̧" }.freeze
def untex(s)
  return s unless s
  s.gsub(/\\([\"'`^~c])\{?\\?([A-Za-z])\}?/) { ($2 + TEX_ACCENTS[$1]).unicode_normalize(:nfc) }
   .gsub(/[{}]/, "")
end

def join_names(names)
  names = names.map(&:strip).reject(&:empty?).uniq
  return nil if names.empty?
  names.size > 1 ? "#{names[0..-2].join(', ')} and #{names[-1]}" : names.first
end

# Author names from a page's structured data (JSON-LD), e.g. "author":{"name":"..."}.
def jsonld_authors(html)
  names = []
  html.scan(%r{<script[^>]+application/ld\+json[^>]*>(.*?)</script>}m).flatten.each do |js|
    data = JSON.parse(js) rescue next
    [data].flatten.each do |d|
      next unless d.is_a?(Hash)
      [d["author"]].flatten.compact.each { |a| names << (a.is_a?(Hash) ? a["name"] : a) }
    end
  end
  join_names(names.compact)
end

def iso_date(s)
  return nil unless s
  m = s.match(/(\d{4})[-\/](\d{2})[-\/](\d{2})/)
  m ? "#{m[1]}-#{m[2]}-#{m[3]}" : nil
end

# "Ken Ono", "Álvaro Lozano-Robledo", "J. Obloj": 2-4 capitalised words, no digits.
NAME = /\A(?:\p{Lu}[\p{L}'’.\-]*\s+){1,3}\p{Lu}[\p{L}'’.\-]+\z/
def name?(s) = s.strip.match?(NAME)

def split_names(s)
  s.gsub(/\([^)]*\)/, "").split(/\s*(?:,|;|&|\band\b|\bwith\b)\s*/).map(&:strip).reject(&:empty?)
end

# Guess the speakers of a video from its description and title.
def guess_speakers(title, desc)
  desc.to_s.each_line do |line|
    next unless (m = line.match(/\A\s*(speakers?|panel(?:ists?)?|guests?|presenters?|lecturers?|featuring|with)\s*[:\-–]\s*(.+)/i))
    text = m[2].strip
    # One speaker is usually "Name, Affiliation": keep the name.
    names = m[1].downcase.end_with?("s") || text.include?(";") ? split_names(text) : [text.split(/\s*[,(–\-]\s+|\s*\(/).first.to_s]
    names = names.select { |n| name?(n) }
    return join_names(names) unless names.empty?
  end
  # "Name | Talk title" (common for seminar channels)
  if (m = title.to_s.match(/\A([^|]+?)\s*\|\s*.+\z/)) && name?(m[1])
    return m[1].strip
  end
  # "Talk title - A and B with C"
  if (m = title.to_s.match(/\s[-–—:]\s([^-–—:]+)\z/))
    names = split_names(m[1])
    return join_names(names) if names.any? && names.all? { |n| name?(n) }
  end
  nil
end

info = {}
youtube = url.match(%r{(?:youtu\.be/|youtube\.com/(?:watch\?(?:.*&)?v=|live/|shorts/|embed/))([\w-]{11})})
arxiv = url.match(%r{arxiv\.org/(?:abs|pdf)/(\d{4}\.\d{4,5})})

if youtube
  id = youtube[1]
  url = "https://youtu.be/#{id}?t=0" # canonical form; t=0 starts at the beginning
  o = JSON.parse(fetch("https://www.youtube.com/oembed?format=json&url=https://youtu.be/#{id}")) rescue {}
  page = fetch("https://www.youtube.com/watch?v=#{id}")
  desc = (JSON.parse(%("#{page[/"shortDescription":"((?:[^"\\]|\\.)*)"/, 1]}")) rescue nil)
  info[:title] = o["title"]
  info[:source] = "YouTube: #{o['author_name']}" if o["author_name"]
  info[:date] = iso_date(page[/"uploadDate":"([^"]+)"/, 1] || page[/"publishDate":"([^"]+)"/, 1])
  info[:people] = guess_speakers(info[:title], desc)
  info[:people_guessed] = !info[:people].nil?
  # "Ken Ono | Talk title" -> the name goes in people, the title keeps the rest (as in the list).
  if (m = info[:title].to_s.match(/\A([^|]+?)\s*\|\s*(.+)\z/)) && name?(m[1])
    info[:title] = m[2].strip
    info[:people] ||= m[1].strip
  end
  info[:type] = "Talks & Panels"
elsif arxiv
  html = fetch("https://arxiv.org/abs/#{arxiv[1]}")
  info[:title] = untex(meta(html, "citation_title"))
  authors = html.scan(/<meta name="citation_author" content="([^"]+)"/).flatten.map do |a|
    last, first = a.split(", ", 2) # arXiv lists "Last, First"
    untex([first, last].compact.join(" "))
  end
  info[:people] = join_names(authors)
  info[:date] = iso_date(meta(html, "citation_date"))
  info[:source] = "arXiv"
  info[:type] = "Recent Results"
else
  html = fetch(url)
  info[:title] = meta(html, "og:title", "twitter:title") ||
                 (CGI.unescapeHTML(html[%r{<title>([^<]*)</title>}i, 1].to_s).strip if html =~ /<title>/i)
  info[:source] = meta(html, "og:site_name")
  info[:people] = jsonld_authors(html) || meta(html, "author", "citation_author")
  info[:people] = nil if info[:people].to_s.start_with?("http") # some sites put a profile URL here
  info[:date] = iso_date(meta(html, "article:published_time", "citation_date", "date") ||
                         html[/"datePublished"\s*:\s*"([^"]+)"/, 1])
  info[:date] ||= iso_date(url[%r{/(\d{4}/\d{2}/\d{2})/}, 1]) # e.g. WordPress URLs
  info[:type] = "Blog Posts"
end

# Drop a trailing " | Site name" / " - Site name" that many pages add to their titles.
if info[:title] && info[:source]
  info[:title] = info[:title].sub(/\s+[|\-–—]\s+#{Regexp.escape(info[:source].sub(/^YouTube: /, ''))}\s*\z/, "")
end

types = opts[:tags] ? opts[:tags].split(",").map { |t| resolve_type(t) }.reject(&:empty?).uniq : [info[:type]]
abort "--tags is empty." if types.empty?

entry = {
  name: opts[:title] || info[:title],
  url: url,
  people: opts[:people] || info[:people],
  source: opts[:source] || info[:source],
  date: opts[:date] || info[:date],
  topics: types,
  description: opts[:description],
  links: opts[:links]
}
abort "Couldn't find a title; pass one with --title." if entry[:name].to_s.empty?

# ---------- Writing ----------

q = ->(s) { JSON.generate(s.to_s) } # JSON strings are valid YAML strings
lines = ["- name: #{q[entry[:name]]}", "  url: #{q[entry[:url]]}"]
lines << (entry[:people] ? "  people: #{q[entry[:people]]}" : "  # people: \"\"   <- add authors/speakers")
lines << "  source: #{q[entry[:source]]}" if entry[:source]
lines << (entry[:date] ? "  date: #{q[entry[:date]]}" : "  # date: \"YYYY-MM-DD\"   <- add if known")
lines << "  topics: [#{types.map { |t| q[t] }.join(', ')}]"
lines << "  description: #{q[entry[:description]]}" if entry[:description]
unless entry[:links].empty?
  lines << "  links:"
  entry[:links].each { |l, h| lines << "    - {label: #{q[l]}, url: #{q[h]}}" }
end
block = lines.join("\n")

file = opts[:file] || (File.exist?(VAULT_FILE) ? VAULT_FILE : WEBSITE_FILE)
abort "No such file: #{file}" unless File.exist?(file)
text = File.read(file)

# In a note, only the ```yaml block is the list.
fence = text.match(/^```ya?ml[^\n]*\n(.*?)^```/m)
abort "#{file} has no ```yaml block." if file.end_with?(".md") && !fence
list_start, list_end = fence ? [fence.begin(1), fence.end(1)] : [0, text.length]
list = text[list_start...list_end]

dup_key = youtube ? youtube[1] : url.sub(%r{\Ahttps?://(www\.)?}, "").sub(%r{[/?#]+\z}, "")
if list.each_line.any? { |l| l =~ /^\s*url:/ && l.include?(dup_key) }
  abort "Already in the list: #{url}"
end

puts block
puts "  (people guessed from the video: check)" if info[:people_guessed] && !opts[:people]
short = file.sub(Dir.home, "~")
if opts[:dry]
  puts "\n(dry run: #{short} not changed)"
  exit
end

header = "# ---------- #{types.first} ----------\n"
if (i = list.index(header))
  i += header.length
  list = list[0...i] + block + "\n" + list[i..]
else
  list = list.rstrip + "\n\n" + header + block + "\n"
end
File.write(file, text[0...list_start] + list + text[list_end..])
puts "\nAdded to #{short} under \"#{types.first}\"."
