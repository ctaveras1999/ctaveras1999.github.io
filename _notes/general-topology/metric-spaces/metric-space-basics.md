---
title: "Metric Space Basics"
generated: vault
redirect_from:
  - /math/notes/analysis/metric-spaces/
---
## Preliminary Definitions
> [!def] Metric / Pseudometric
> Given a set $X$, a function $d : X \times X \to \RR_{\ge 0}$ is called a $\textbf{metric}$ on $X$ if for any $x,y,z \in X$ it satisfies the following axioms:
> 1. $d(x,x) = 0$
> 2. $d(x,y)=0$ implies $x = y$
> 3. $d(x,y) = d(y,x)$ $\, \, \qquad \qquad \qquad \qquad (\text{symmetry})$ 
> 4. $d(x,z) \leq d(x,y) + d(y,z)$. $\qquad \qquad (\triangle-\text{inequality})$ 
> 
> If $d$ satisfies axioms $1$, $2$, and $3$, then it is called a $\textbf{pseudometric}$ on $X$. 
^def-metric

> [!def] Metric Space
> A metric space is a pair $(X,d)$ where $X$ is a set and $d: X \times X \to \RR_{\ge0}$ is a [[#^def-metric|metric]] on $X$.
^def-metric-sp
