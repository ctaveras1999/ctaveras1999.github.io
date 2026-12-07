---
title: "Lebesgue Integration"
generated: vault
redirect_from:
  - /math/notes/analysis/functional-analysis/lp-spaces/
---
## Integration of Simple Functions

> [!def] Integral of Simple Function
> Let $$\cS^+(X,\cM,\mu) := \setcond{f: (X, \cM) \to [0,\infty]}{f \text{ simple and measurable}}.$$For $f \in \cS^+$, define $$\int f d\mu = \sum_j c_j \mu(A_j)$$where $\sum_{j} c_j A_j$ is the standard representation of $f$.
^def-integral-simple-function

> [!prop]
> Let $\phi, \psi \in \cS^+(X,\cM, \mu)$
> 1. If $c \ge 0$, then $\int c \phi d\mu = c \int \phi d\mu$. 
> 2. $\int (\phi+\psi) d\mu = \int \phi d\mu + \int \psi d\mu$ 
> 3. If $\phi(x) \leq \psi(x)$ for all $x \in X$, then $$\int \phi d\mu \leq \int \psi d\mu.$$
> 4. Let $f: \cM \to [0,\infty]$ and define $\mu_f: \cM \to [0,\infty]$ by $\mu_f(A) = \int_X f \cdot \chi_A d\mu$. Then $\mu_f$ is a measure. 
^prop-phi-psi-cs-x

## Integration of Non-negative Functions

> [!thm] Monotone Convergence
> Let $\set{f_j}_{j=1}^{\infty} \in \cL^+(X, \cM, \mu)$ such that $f_{j} \leq f_{j+1}$. If $f_j \to f_\infty$ pointwise then 
> $$\lim \int f_j \ d\mu = \int \lim \ f_j d\mu = \int f_\infty d\mu.$$
>
> **Corollary:**
> If $f \in \cL^+(X, \cM, \mu)$ and $0 \leq \vphi_1 \leq \vphi_2 \leq \cdots$ is any set of functions in $\cS^+(X, \cM, \mu)$ converging pointwise to $f$ then $\int f d \mu = \lim \int \vphi_j d\mu$. 
^thm-monotone-convergence

> [!proof] [[#^thm-monotone-convergence]]
> Let $\vphi \leq \cS^{+}(X, \cM, \mu)$ be such that $\vphi \leq f_\infty$. Observe $\chi_E \cdot \alpha \vphi \in \cS^{+}(X,\cM, \mu)$, $\chi_{E} \alpha \vphi \leq f_j$ and so 
> $$
> \int \chi_{E_j} \alpha \vphi d \mu \leq \int f_j d \mu.
> $$
> Now $\vphi = \sum_{j=1}^{n} c_j \chi_{A_j}$ such that $A_j \in \cM$ and $c_j \ge 0$. 
> $$
> \lim \mu(E_i \cap A_j) = \mu \bigparen{\bigcup_{i=1}^{\infty} E_i \cap A_j} = \mu(A_j)
> $$and so 
> $$
> \lim_{i \to \infty} \int \chi_{E_i} \alpha \vphi d\mu = \int \alpha \vphi d\mu.
> $$
> Thus, for all $\vphi \in \cS^+$, $\vphi \leq f_\infty$ 
> $$\lim_j \int_j d\mu \ge \alpha \int \vphi d\mu.$$
> Because $\alpha$ arbitrary, 
> $$\lim_{j} \int f_j d\mu \ge \int \vphi d \mu$$
> and because $\vphi$ arbitrary
> $$\lim_ j \int f_j d\mu \ge \int f_{\infty} d\mu. $$
>
> For LHS $\leq$ RHS if $\vphi\leq f_j$ and $\vphi \in \cS^+$, then $\vphi \leq f_\infty$ and $\vphi \in \cS^+$. 
>
> **Key Example:**
> Let $f_n = \chi_{[n, \infty)}$, $\cM$ borel $\sigma$-algebra, $\lambda$ be Lebesgue [[Measure Space Basics#^def-measure-measure-space|measure]].
> $$\lim_{n \to \infty} f_n = 0 \implies f_\infty =0.$$
> BUT $$\int f_n d\lambda = \infty.$$Note $f_1 \leq f_2 \leq \cdots$ so no contradiction with MCT. Good example that MCT is false for monotone decreasing.

> [!cor] MCT for simple functions
> If $\vphi_1 \leq \vphi_2 \leq \cdots \in \cS^+$ and $\phi_j \to f$ then $$\lim \int \vphi_j d\mu = \int f d \mu.$$ 
^cor-mct-simple-functions

> [!prop]
> Let $f_j \in L^+(X, \cM, \mu)$
> 1. $\int (f_1 + f_2) d\mu = \int f_1 d\mu + \int f_2 d\mu$ 
> 2. $\int \sum_{j=1}^{\infty} f_j d\mu = \sum_{i=1}^{\infty} \int f_j d\mu$
> 3. $\int c f d \mu = c \int f d \mu$ for all $c \ge 0$
> 4. $f_1 \leq f_2 \implies \int f_1 d \mu \leq \int f_2 d \mu$
> 5. $\mu_f$ is a measure where $\mu_f(A) = \int f \chi_A d\mu$. 
^prop-f-j-l-x

> [!thm] Folland (2.18)
> If $\set{f_n}$ is any sequence in $L^+$, then 
> $$
> \int \lim \inf f_n \leq \lim \inf \int f_n.
> $$
^thm-folland-3

> [!cor]
> If $f_1, ... \in L^+$ and $f_j \to f_\infty$ then $$\lim \int f_n d\mu \ge \int f_\infty d\mu.$$
^cor-f-1-l-f

> [!lemma]
> If $f \in L^+(X,\cM,\mu)$ and $\int f d \mu = 0$ then $f = 0$ $\mu$-a.e.
^lem-f-l-x-cm

## Integration of Complex Functions

> [!def] $\int$ for measurable functions
> Let $f: (X, \cM, \mu) \to [-\infty,\infty]$ be measurable. 
> Let $f^+ = \max\set{f,0}$ and $f^-=\max\set{-f,0}$, both of which are measurable, so that $f = f^+ - f^{-}$.
> Now, $\int f^+$ and $\int f^{-}$ are both defined and we want $$\int f d\mu = \int f^+ d\mu - \int f^{-} d\mu.$$
> We say that $f: (X, \cM, \mu) \to (\infty,\infty)$ is integrable if $\int |f| d\mu < \infty$ which is equivalent to both $\int |f^+| d\mu, \int|f^-| d\mu < \infty$. 
>
> For $f$ integrable we define 
> $$
> \int f d\mu := \int f^+ d\mu - \int f^- d\mu.
> $$
^def-int-measurable-functions

> [!prop]
> The set of integrable measurable functions is a vector space over $\RR$ and $\int$ is a linear map from this vector space to $\CC$. 
^prop-set-integrable-measurable-functions

> [!lemma]
> 1. If $F4 is integrable then $\setcond{x}{f(x)\neq0}$ is $\sigma$-finite
> 2. If $f,g$ are integrable, then $\int_E f d\mu = \int_E g d\mu$ for all $E \in \cM$ if and only if $f = g$ $\mu$-a.e.
^lem-1-f4-integrable-x

> [!thm] Folland (2.24)
> Let $\set{f_n}$ be a sequence in $L^1$ such 
> 1. $f_n \to f$ a.e.
> 2. there exists a non-negative $g \in L^1$ such that $|f_n| \leq g$ a.e. for all $n$.
> Then, $f \in L^1$ and $\int f = \lim_{n \to \infty} \int f_n$. 
^thm-folland-4

> [!thm]
> If $f_1, ... \in L^1(\mu)$ and $\sum|\int f_n| < \infty$, then $\sum f_j$ converges a.e. to an $L^1(\mu)$ function and $\int \sum_n f_n = \sum_n \int f_n$.  
^thm-f-1-l-1

> [!thm]
> Let $f \in L^1(\mu)$ and $\eps > 0$. Then, there exists $\phi$ simple with $\phi \in L^1(\mu)$ such that $\int |f-\phi| d\mu < \eps$. 
^thm-f-l-1-mu

> [!thm] Folland (2.25)
> If $f \in L^1(\mu)$ and $\eps >0$, there is an integrable simple functions $\phi = \sum_j a_j \chi_{E_j}$ such that $\int|f-g| d\mu < \eps$ (i.e. integrable simple functions are dense in $L^1$). If $\mu$ is a Lebesgue-Stieltjes measure on $\RR$, the sets $E_j$ in the definition of $\phi$ can be taken to be finite unions of open intervals; moreover, there is a continuous function $g$ that vanishes outside a bounded interval such that $\int |f-g| d\mu < \eps$. 
^thm-folland-5

> [!prop]
> If $X = \RR, \cM = \cB_\RR$ on $\cM_{\lambda^*}$ and $\mu = \lambda$, $f \in L^1(\mu)$ and $\eps > 0$, then there exists $g \in C_c(\RR)$ such that
> $\int|f-g| d\mu < \eps$. 
^prop-x-rr-cm-cb

## Comparison with the Riemann Integral

> [!thm]
> 1. Let $f: [a,b] \to \CC$ be Riemann-integrable. Then $f$ is Lebesgue integrable (and measurable wrt Lebesgue $\sigma$-algebra).
> 2. If $f: [a,b] \to \CC$ is measurable and bounded, then $$f \text{ is Riemann integrable } \iff \lambda(\setcond{x}{f\text{ is discontinuous at } x}) = 0.$$
^thm-1-f-b-cc

## $L^p$ Spaces

> [!thm]
> Let $(X,\cM, \mu)$ be a [[Measure Space Basics#^def-measure-measure-space|measure space]] and $p \ge 1$. Then $$L^p(X,\cM,\mu)=\setcond{f:X \to \CC}{f \text{ is }\cM-\text{measurable}, \text{and } \int |f|^p d\mu < \infty}/\sim$$where $f\sim g$ if $f=g$ $\mu$-a.e.
^thm-x-cm-mu-measure
