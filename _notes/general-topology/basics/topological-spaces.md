---
title: "Topological Spaces"
generated: vault
redirect_from:
  - /math/notes/topology/general-topology/topological-spaces/
---
## Basic Definitions

> [!def] Topology
> Let $X$ be a set. A set $\cT \subseteq \cP(X)$ is called a topology on $X$ if it satisfies
> 1. $\emptyset, X \subseteq \cT$
> 2. $\cT$ is closed under arbitrary union, i.e. $\bigcup_{\alpha} \in \cT$ for any collection of sets $(A_\alpha)_{\alpha \in I}$ where $A_\alpha \in \cT$
> 3. $\cT$ is closed under finite intersection, i.e. $\bigcap_{i=1}^{n} A_{i} \in \cT$ for any collection $(A_{i})_{i=1}^{n}$ where $A_i \in \cT$.
>
> We call a set $A \subseteq X$ open if $A \in \cT$ and closed if $X \setminus A \in \cT$.  
^def-topology
