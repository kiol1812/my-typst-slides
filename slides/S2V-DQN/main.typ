#import "@local/theme-academic:0.2.1": *
#import "@preview/cetz:0.5.2"
#import "assets/maxcut-instance.typ": maxcut-instance
#import "assets/tsp-instance.typ": tsp-instance
#import "assets/mis-instance.typ": mis-instance
#import "assets/tsp-insertion.typ": tsp-insertion
#import "assets/pointer-network.typ": pointer-network
#import "assets/method-relation.typ": method-relation
#import "assets/greedy-loop.typ": greedy-loop
#import "assets/knn-graph.typ": knn-graph
#import "assets/graph-generators.typ": er-sample, ba-sample, rrg-sample, points-sample
#import "assets/mis-ratio.typ": mis-ratio, mis-legend
#import "assets/tsp-fi-agree.typ": tsp-fi-agree
#import "assets/n-step-target.typ": n-step-target

#let title-text = "Learning Combinatorial Optimization Algorithms over Graphs"

#show: deck.with(footer: [S2V-DQN (Khalil et al., NIPS 2017)], text-size: 21pt)

#let palette = default-palette + (:)

#set figure(supplement: "Figure", numbering: none)
#show figure: set block(below: 1em)
#show table: set text(size: 16pt)
#show footnote.entry: set text(size: 13pt, fill: palette.muted)
#set footnote.entry(clearance: 8pt, gap: 4pt)
#set block(spacing: 1em)
#show list: set block(above: 0.8em, below: 0.8em)
#show math.equation.where(block: true): set block(above: 0.7em, below: 0.7em)

#let note(body) = text(size: 15pt, fill: palette.muted, body)
#let dim(body) = text(fill: palette.primary, body)
#let src(body) = [Source: Khalil et al. (NIPS 2017), #body]
#let eq(n, e) = math.equation(block: true, numbering: (..) => [(#n)], e.body)

// ───────── 封面 ─────────
#title-slide(
  title: title-text,
  authors: [Hanjun Dai#super[†\*], Elias B. Khalil#super[†\*], Yuyu Zhang#super[†], Bistra Dilkina#super[†], Le Song#super[†§]],
  affiliations: [#super[†]Georgia Institute of Technology #h(1em) #super[§]Ant Financial #h(1em) #super[\*]Equal contribution],
  venue: [NIPS 2017 (Advances in Neural Information Processing Systems 30)],
  year: [],
  presenters: ([11557028 楊育哲]),
  date: [2026/12/09],
)

#section[Problem]

#slide(source: [Source: Khalil et al. (NIPS 2017), Sec. 2, p. 3 (problem definitions); MIS: Angelini & Ricci-Tersenghi (PRE 2019; Nat. Mach. Intell. 2023); MAXCUT example redrawn from Wikipedia "Maximum cut"; other examples self-drawn])[Research Problem][
  - Learn a *greedy meta-algorithm* for graph combinatorial problems
  - Problems: #underline[Minimum Vertex Cover (MVC)], #underline[MAXCUT], #underline[TSP], Maximum Independent Set (MIS) \
  #equal-row(
    columns: (1fr, 1.25fr, 1fr),
    gutter: 12pt,
    h => card([MAXCUT], height: h)[
      #block(height: 3.9cm, width: 100%, align(center + horizon, maxcut-instance()))
      $max_S sum_((u, v) in C) w(u, v)$ \
      #note[cut-set $C$: edges between $S$ and $overline(S)$]
    ],
    h => card([TSP (Euclidean & non-Euclidean)], height: h)[
      #block(height: 3.9cm, width: 100%, align(center + horizon, tsp-instance()))
      min total weight of a tour \
      #note[visits every node exactly once; the paper tests 2D Euclidean]
    ],
    h => card([MIS], height: h)[
      #block(height: 3.9cm, width: 100%, align(center + horizon, mis-instance()))
      $max |I|$, no edge inside $I$ \
      #note[$I = V without S$ for a minimum vertex cover $S$: $|I| = n - |S|$]
    ],
  )
]

#slide(source: src[Sec. 2, p. 3 ($h$, $c$, $t$; TSP insertion helper); Sec. 5, p. 7 ($R(S, G)$); diagrams self-drawn])[Optimization Problem][
  #grid(
    columns: (auto, 1fr),
    column-gutter: 24pt,
    [
      *Meta-level* #note[(the same for every problem)]
      - *Adjustable*: $Theta$, parameters of $hat(Q)(h(S), v; Theta)$
      - *Objective*: minimize the approximation ratio \
        $R(S, G) = max(("OPT"(G)) / (c(h(S))), (c(h(S))) / ("OPT"(G))), quad G tilde DD$
      - *Constraints*: one node per step; \
        $h(S)$ feasible until $t(h(S))$
      #v(4pt)
      *Given by the problem (not learned)* #note[(TSP as example)]
      - *Helper function* $h(S)$: $S ->$ feasible tour \
        #note[insert each new node where the tour grows least]
      - *Cost function* $c(h(S), G) = -$ tour length
      - *Termination criterion* $t(h(S))$: $S = V$
    ],
    align(left + horizon, box(stack(
      spacing: 36pt,
      align(center, greedy-loop(spacing: (6mm, 7mm), inset: 5pt)),
      align(center, tsp-insertion()),
    ))),
  )
]

#section[Background]

#slide(source: [Source: Khalil et al. (NIPS 2017), Sec. 1; pointer network redrawn from Bello et al. (2017), Figure 1; AM critique: Kool et al. (ICLR 2019), Sec. 2])[Existing Approaches & Difficulties][
  #{
    show table: set text(size: 17pt)
    table(
      columns: (auto, auto, auto, 1fr),
      align: left + horizon,
      inset: (x: 8pt, y: 6pt),
      fill: (_, y) => if y == 0 { palette.primary },
      [*Approach*], [*How it works*], [*Strength*], [*Difficulty*],
      [Exact], [Branch-and-bound, integer programming], [Optimal solution], text(fill: palette.accent)[Too slow for large instances],
      [Approximation], [Polynomial-time algorithms], [Provable ratio], text(fill: palette.accent)[Weak or no guarantees],
      [Heuristics], [Hand-designed rules], [Fast in practice], text(fill: palette.accent)[Problem-specific trial-and-error],
      [Deep learning], [Pointer Networks#footnote[Vinyals et al., 2015; Bello et al., 2017]: seq2seq over nodes], [Learned from data], text(fill: palette.accent)[Graph-agnostic; many samples; one update per solution; padding for size],
    )
  }
  #grid(
    columns: (13.2cm, 1fr),
    column-gutter: 40pt,
    align: (center + horizon, left + horizon),
    figure(
      pointer-network(),
      caption: [Pointer network (Vinyals et al., 2015); #text(fill: palette.accent)[red]: pointed to, $tack.t$: masked],
    ),
    [
      *Later: Attention Model (AM)* (Kool et al., 2019) \
      compared with S2V-DQN on TSP; its critique:
      - learns only the order; helper $h$ picks the position
      - 1-step rewards $->$ greedy behavior
      - negative reward + discount $->$ farthest-first
    ],
  )
]

#slide(source: [Source: Bello et al. (2017), Sec. 3–4; Khalil et al. (NIPS 2017), Sec. 3–5 and Appendix; Kool et al. (ICLR 2019), Sec. 3–5; diagrams self-drawn])[PN-AC vs. S2V-DQN vs. AM][
  #let aspect = 150pt
  #place(top + left, dy: 10pt, note[#link(<pg-pipelines>)[Training pipelines: \ Appendix A #sym.arrow.r]])
  #layout(size => {
    let w = (size.width - aspect) / 3
    method-relation(width: size.width, centers: range(3).map(i => aspect + (i + 0.5) * w))
  })
  #v(-0.6em)
  #table(
    columns: (aspect, 1fr, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 8pt, y: 8pt),
    fill: (x, y) => if y == 0 { palette.text } else if x == 2 { palette.primary.lighten(85%) } else if calc.odd(y) { palette.text.lighten(93%) },
    [],
    [Pointer Network + AC (PN-AC)#footnote[Vinyals et al., 2015; Bello et al., 2017]],
    [S2V-DQN#footnote[Khalil et al., NIPS 2017]],
    [Attention Model (AM)#footnote[Kool et al., ICLR 2019]],
    [*Encoder*], [LSTM over the node sequence], [structure2vec: aggregates neighbor embeddings #note[#link(<m1-gnn>)[(Method #sym.arrow.r)]]], [Attention, no positional encoding],
    [*Graph structure*], [Not used], [Used (local, 3–5 hops)], [Full attention over nodes (masking can add graph edges)],
    [*Graph size*], [Zero-padding to max size], [Any size, shared parameters], [Any size, order-invariant],
    [*Training*], [Actor-critic policy gradient], [n-step fitted Q-learning + experience replay #note[#link(<m2-learn>)[(Method #sym.arrow.r)]]], [REINFORCE + greedy-rollout baseline],
    [*RL family*], [Policy-based, on-policy], [Value-based, off-policy], [Policy-based, on-policy],
    [*Parameter update*], [Once per full solution], [Every step (n-step target)], [Once per full solution],
    [*Problems*], [TSP], [MVC, MAXCUT, TSP], [TSP, CVRP, SDVRP, OP, PCTSP],
  )
  #metadata(none) <cmp-table>
]

#slide(source: src[Eq. (1) p. 3; Eq. (2) pp. 4–5; Eq. (6) p. 6; diagram self-drawn from Sec. 2])[Prerequisite Methods: Core Formulas][
  #metadata(none) <prereq>
  #set text(size: 16pt)
  #equal-row(
    columns: (1fr, auto),
    h => card([A. Greedy meta-algorithm], height: h)[
      #eq(1, $ S := (S, v^*), quad v^* := op("argmax")_(v in overline(S)) Q(h(S), v) $)
      *Role*: always feasible, one node per step \
      *Difficulty*: $Q$ is hand-crafted
    ],
    h => block(height: h, align(horizon, greedy-loop())),
  )
  #equal-row(
    columns: (1fr, 1fr),
    h => card([B. structure2vec#footnote[Dai et al., 2016]: node embedding], height: h)[
      #eq(2, $ mu_v^((t+1)) <- F(x_v, {mu_u^((t))}_(u in N(v)), {w(v, u)}_(u in N(v)); Theta) $)
      *Role*: size-independent features of the $T$-hop neighborhood \
      *Difficulty*: trained with labels (softmax + cross-entropy)
    ],
    h => card([C. 1-step Q-learning #note[#link(<app-rl>)[(RL basics: App. B #sym.arrow.r)]]], height: h)[
      #eq(6, $ (y - hat(Q)(h(S_t), v_t; Theta))^2 $)
      $ y = max_(v') hat(Q)(h(S_(t+1)), v'; Theta) + r(S_t, v_t) $
      *Role*: learns values from rewards, no labels \
      *Difficulty*: objective revealed late $->$ myopic
    ],
  )
  *S2V-DQN keeps* A and the loss of C; *replaces* $Q$ with B; *trains* B by RL; *adds* n-step targets + replay
]

#section[Method]

#slide(source: [#link(<cmp-table>)[#sym.arrow.l Comparison table] #h(0.6em) Source: Khalil et al. (NIPS 2017), Figure 1, p. 2 (cropped); Eq. (3) p. 4; Eq. (4) p. 5])[$hat(Q)$ from Graph Embedding][
  #metadata(none) <m1-gnn>
  #place(top + left, dy: 10pt, note[#link(<app-gnn>)[What is a graph neural \ network (GNN)? App. C #sym.arrow.r]])
  #figure(
    image("assets/fig-1.pdf", page: 3, width: 47%),
    caption: [Two greedy iterations on MVC: embed graph + partial solution (yellow), score nodes (green), add the best (Figure 1)],
  )
  #set text(size: 17pt)
  *Embedding*, $T$ rounds (3–5 per problem) #h(1fr) #note[$x_v = 1$ marks $S$; re-embedded every step: $O(k|E|)$ per instance]
  #eq(3, $ underbrace(mu_v^((t+1)), #dim($p times 1$)) <- "relu"\(underbrace(theta_1, #dim($p times 1$)) underbrace(x_v, #dim($1$)) + underbrace(theta_2, #dim($p times p$)) underbrace(scripts(sum)_(u in N(v)) mu_u^((t)), #dim($p times 1$)) + underbrace(theta_3, #dim($p times p$)) underbrace(scripts(sum)_(u in N(v)) "relu"\(underbrace(theta_4, #dim($p times 1$)) underbrace(w(v, u), #dim($1$))\), #dim($p times 1$))\) $)
  *Score* (replaces hand-crafted $Q$) #h(1fr) #note[pooled embedding: state $h(S)$; $mu_v^((T))$: action $v$]
  #eq(4, $ underbrace(hat(Q)(h(S), v; Theta), #dim($1 times 1$)) = underbrace(theta_5^top, #dim($1 times 2p$)) "relu"\(\[underbrace(theta_6, #dim($p times p$)) underbrace(scripts(sum)_(u in V) mu_u^((T)), #dim($p times 1$)), underbrace(theta_7, #dim($p times p$)) underbrace(mu_v^((T)), #dim($p times 1$))\]\) $)
]

#slide(source: [#link(<cmp-table>)[#sym.arrow.l Comparison table] #h(0.6em) Source: Khalil et al. (NIPS 2017), Eq. (5) p. 5; Eq. (6), n-step target and Algorithm 1, p. 6; diagram self-drawn])[n-step Fitted Q-learning][
  #metadata(none) <m2-learn>
  #set text(size: 16pt)
  #equal-row(
    columns: (1fr, 1fr),
    _ => [
      #layout(size => {
        let fig = n-step-target()
        scale(size.width / measure(fig).width * 100%, reflow: true, fig)
      })
      #note[sum $n$ observed rewards, then bootstrap once with the current $hat(Q)$]
      #v(4pt)
      *Reward* #note[cumulative reward $=$ objective]
      #eq(5, $ r(S, v) = c(h(S'), G) - c(h(S), G), quad S' = (S, v) $)
      *n-step target* (C with $n$ steps)
      $ y = sum_(i=0)^(n-1) r(S_(t+i), v_(t+i)) + max_(v') hat(Q)(h(S_(t+n)), v'; Theta) $
      *Loss* #note[SGD on replay batches, not one sample]
      #eq(6, $ (y - hat(Q)(h(S_t), v_t; Theta))^2 $)
      *Model selection*: best checkpoint on 100 held-out graphs from $DD$
    ],
    h => block(
      height: h,
      width: 100%,
      fill: palette.highlight.lighten(85%),
      inset: 10pt,
      radius: 4pt,
      {
        set text(size: 15pt)
        [*Algorithm 1* Q-learning for the Greedy Algorithm]
        v(-2pt)
        line(length: 100%, stroke: 0.8pt + palette.text)
        let lines = (
          (0, [Initialize experience replay memory $M$ to capacity $N$]),
          (0, [*for* episode $e = 1$ *to* $L$ *do*]),
          (1, [Draw graph $G$ from distribution $DD$]),
          (1, [Initialize the state to empty $S_1 = ()$]),
          (1, [*for* step $t = 1$ *to* $T$ *do*]),
          (2, [$v_t = display(cases(
            "random node" v in overline(S)_t\, & "w.p." epsilon,
            op("argmax")_(v in overline(S)_t) hat(Q)(h(S_t), v; Theta)\, & "otherwise",
          ))$]),
          (2, [Add $v_t$ to partial solution: $S_(t+1) := (S_t, v_t)$]),
          (2, [*if* $t >= n$ *then*]),
          (3, [Add tuple $(S_(t-n), v_(t-n), R_(t-n,t), S_t)$ to $M$]),
          (3, [Sample random batch $B tilde M$ (iid.)]),
          (3, [Update $Theta$ by SGD over (6) for $B$]),
          (2, [*end if*]),
          (1, [*end for*]),
          (0, [*end for*]),
          (0, [*return* $Theta$]),
        )
        grid(
          columns: (auto, 1fr),
          column-gutter: 8pt,
          row-gutter: 0.62em,
          align: (right + horizon, left + horizon),
          ..lines.enumerate().map(((i, (d, body))) => (
            text(fill: palette.muted)[#(i + 1):], pad(left: d * 1.2em, body),
          )).flatten(),
        )
      },
    ),
  )
]

#slide(source: src[Sec. 2, p. 3 and Table 1, p. 5 (RL components); Appendix (S2V-DQN configuration table, discount factor); MIS row: own setting, not in the paper])[One Framework, Four Problems][
  #table(
    columns: (auto, 1fr, 1fr, 1.1fr, 1.2fr),
    align: left + horizon,
    inset: (x: 7pt, y: 5pt),
    [*Problem*], [*State* $S$], [*Helper* $h$], [*Reward* $r$], [*Termination* $t$],
    [MVC], [nodes selected so far], [none], [$-1$ #h(0.3em) ($c = -|S|$)], [all edges covered],
    [MAXCUT], [nodes selected so far], [none #note[(cut set $C$)]], [change in cut weight], [cut cannot be improved],
    [TSP], [partial tour], [cheapest insertion], [change in tour cost], [$S = V$],
    [MIS #note[(ours)]], [reuse the MVC model], [$I = V without S$ (+ fill)], [as MVC], [as MVC],
  )
  #v(4pt)
  #table(
    columns: (auto, 1.3fr, 1.2fr, auto, auto, auto),
    align: (left + horizon, left + horizon, left + horizon, center + horizon, center + horizon, center + horizon),
    inset: (x: 7pt, y: 5pt),
    [*Problem*], [*Node features*], [*Edge features*], [$T$], [*n-step*], [$gamma$],
    [MVC], [0/1 tag], [–], [5], [5], [1.0],
    [MAXCUT], [0/1 tag], [edge length; end-node tag], [3], [1], [1.0],
    [TSP], [coordinates; 0/1 tag; start / end node], [edge length; end-node tag], [4], [1], [*0.1*],
  )
  - Same $hat(Q)$ architecture and Algorithm 1; only $h$, $c$, $t$ and features change
]

#slide(source: src[Sec. 2, p. 3 (insertion helper); Sec. 5, p. 7 ($K$-NN graph); Appendix (configuration table; discount factor; negative reward); released code: hanjun-dai/graph_comb_opt, code/s2v_tsp2d/main.py (SetSign(1)); $K$-NN example self-drawn])[Instantiating for TSP][
  #grid(
    columns: (1fr, 9cm),
    column-gutter: 20pt,
    align: (left + horizon, center + horizon),
    [
      - *Graph*: complete $->$ $K$-NN graph ($K = 10$) to scale up
      - *Features*: coordinates, 0/1 tag, start / end node
      - *Helper* $h$: insert at the cheapest position
      - *Reward*: change in tour cost; $gamma = 0.1$ #note[(MVC, MAXCUT: $gamma = 1.0$)]
      - *Reward sign*: the "negative version", flipping the sign shifts focus to future rewards
    ],
    figure(knn-graph(size: 4.2), caption: [$K$-NN graph ($K = 3$ for display); red: one node\'s neighbors]),
  )
  #callout(title: [Why this matters for the evidence], kind: "info")[The helper $h$ is hand-designed, so $hat(Q)$ only learns the insertion order; the TSP results later check which order it learned.]
]

#section[Evidence]

#slide(source: [Source: Khalil et al. (NIPS 2017), Sec. 5 and Appendix (instance generation); Kool et al. (ICLR 2019), Appendix; Angelini & Ricci-Tersenghi (PRE 2019; Nat. Mach. Intell. 2023); samples generated with a fixed seed, sizes shrunk for display])[Instance Distributions $DD$: Graph Generators][
  #equal-row(
    columns: (1fr, 1fr, 1.3fr, 1fr),
    gutter: 10pt,
    h => card([Erdős–Rényi (ER)], height: h)[
      #block(height: 3.4cm, width: 100%, align(center + horizon, er-sample()))
      Each edge kept independently w.p. $p$ \
      #note[paper: $p = 0.15$ (MVC, MAXCUT); degrees concentrate near $n p$]
    ],
    h => card([Barabási–Albert (BA)], height: h)[
      #block(height: 3.4cm, width: 100%, align(center + horizon, ba-sample()))
      New node links to $m$ nodes, prob. $prop$ degree \
      #note[paper: avg. degree 4 (MVC, MAXCUT); hubs (larger nodes)]
    ],
    h => card([2D points (TSP)], height: h)[
      #block(height: 3.4cm, width: 100%, align(center + horizon, points-sample()))
      Complete graph, $w =$ Euclidean distance \
      #note[paper: DIMACS uniform / $n\/100$ clusters; Kool: uniform in $[0, 1]^2$]
    ],
    h => card([Random $d$-regular], height: h)[
      #block(height: 3.4cm, width: 100%, align(center + horizon, rrg-sample()))
      $d$-RRG: every node has degree exactly $d$ \
      #note[MIS benchmark: $d = 3, 5, 20, 100$ (Angelini & Ricci-Tersenghi)]
    ],
  )
  - *Size*: $|V|$ drawn uniformly from a range (e.g. 50–100), then the graph is sampled
  - *MAXCUT*: same ER / BA graphs, edge weights $w tilde U[0, 1]$ #h(1fr) #note[#link(<app-mvc>)[MVC: App. D #sym.arrow.r] #h(0.6em) #link(<app-maxcut>)[MAXCUT: App. E #sym.arrow.r]]
  #metadata(none) <inst-dist>
]

#slide(source: [Source: own experiments (optimization repo, experiments/docs/log.md); test sets and baselines follow Kool et al. (ICLR 2019) for TSP, Angelini & Ricci-Tersenghi (PRE 2019; Nat. Mach. Intell. 2023) for MIS, and Khalil et al. (NIPS 2017) for MAXCUT])[Experimental Setup: Distributions & Baselines][
  #metadata(none) <ev-overview>
  #table(
    columns: (auto, 1.15fr, 1.15fr, 1.2fr, auto),
    align: left + horizon,
    inset: (x: 7pt, y: 6pt),
    [*Experiment*], [*S2V-DQN trained on*], [*Tested on*], [*Compared with*], [*Metric*],
    [TSP], [2D, 15–20 nodes: \ clustered / uniform], [Kool test set: uniform, \ $n = 20, 50, 100$ (10k each)], [AM (greedy, sampling); \ farthest / random insertion], [tour length],
    [MIS], [BA, 15–20 nodes \ (MVC model, $m = 4$); \ $d$-RRG, $d = 20$, 40–100], [$d$-RRG, $d = 3, 5, 20, 100$; \ $n = 1000$ (greedy to $10^5$); \ $d = 20$ also $n = 50, 100$], [RV GA (random); \ DGA (min-degree)], [density / bound],
    [MAXCUT \ #note[#link(<app-gen>)[App. F #sym.arrow.r] #h(0.3em) #link(<app-time>)[App. G #sym.arrow.r]]], [ER / BA, 15–20 / 40–50 nodes], [ER / BA up to 1000–1200 \ (100 graphs per size)], [SDP; MaxcutApprox; \ MILP (HiGHS)], [ratio, time],
  )
  - *Train small* (15–50 nodes), *test larger or on a shifted distribution*
  #card([Baselines in one line])[
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 16pt,
      row-gutter: 6pt,
      [*Farthest insertion*: farthest node, at its cheapest position],
      [*RV GA*: add a random remaining node, delete its neighbors],
      [*Random insertion*: random node, at its cheapest position],
      [*DGA*: add a minimum-degree node, delete its neighbors],
      [*AM sampling*: best of 1280 sampled tours],
      [*SDP*: Goemans–Williamson relaxation + 100 roundings],
    )
  ]
]

#slide(source: [Source: Khalil et al. (NIPS 2017), Table 2, Figure 2, Table 3; own experiments on Kool et al. (ICLR 2019) test set (seed 1234, 10,000 instances per $n$); Concorde and Khalil et al. rows: Kool et al., Table 1 (listed there as Dai et al., 2017)])[2D Points (1): TSP Tour Length][
  #equal-row(
    columns: (0.75fr, 1.5fr),
    gutter: 12pt,
    h => card([Paper], height: h)[
      - Clustered: ratio 1.07–1.11 up to 1200 nodes #note[(Table 2)]
      - Random: farthest insertion, 2-opt on par #note[(Figure 2)]
      - TSPLIB: 1.0475, best of all #note[#link(<app-real>)[(Table 3, App. H #sym.arrow.r)]]
      #metadata(none) <tsp-length>
    ],
    h => card([Ours: Kool test set (uniform in $[0, 1]^2$)], height: h)[
      #table(
        columns: (1.6fr, 1fr, 1fr, 1fr),
        align: (left + horizon,) + (center + horizon,) * 3,
        inset: (x: 6pt, y: 4pt),
        [*Avg. tour length*], [$n = 20$], [$n = 50$], [$n = 100$],
        [Concorde (optimal)], [3.84], [5.70], [7.76],
        [AM, sampling 1280], [*3.838*], [*5.724*], [*7.944*],
        [AM, greedy], [3.847], [5.790], [8.102],
        [S2V-DQN, train uniform], [3.918], [6.010], [8.369],
        [S2V-DQN, train clustered], [3.926], [6.013], [8.379],
        [#note[Khalil et al., reported by Kool]], [#note[3.89]], [#note[5.99]], [#note[8.31]],
        [Farthest insertion], [3.928], [6.019], [8.357],
        [Random insertion], [4.003], [6.132], [8.517],
      )
    ],
  )
  - S2V-DQN $approx$ farthest insertion; AM greedy 2–4% shorter
  - Training distribution (uniform vs. clustered): $< 0.01$ difference
]

#slide(source: [Source: own experiments on Kool et al. (ICLR 2019) test set, 10,000 instances per $n$; claim from Kool et al., Sec. 2 (related work)])[2D Points (2): Is S2V-DQN Just Farthest Insertion?][
  #grid(
    columns: (auto, 1fr),
    column-gutter: 20pt,
    align: (center + horizon, left + horizon),
    figure(tsp-fi-agree(width: 10, height: 6), caption: [Steps choosing the FI node; legend: training data]),
    [
      *Claim (Kool et al.)*: S2V-DQN behaves like farthest insertion (FI)
      - *Overall: yes*: length within $plus.minus 0.03$ of FI; 38–53% of tours shorter
      - *Step-wise: no*: 34–37% same choice at $n = 20$, 10–11% at $n = 100$
    ],
  )
  #callout(title: [Takeaway], kind: "info")[Same length as FI, different choices: S2V-DQN learned another insertion order. Its position is still fixed by the hand-designed helper $h$; AM has no such helper: it appends to the tour end.]
]

#slide(source: [Source: own experiments, $n = 1000$, 10 graphs per $d$; benchmark and bounds: Angelini & Ricci-Tersenghi (PRE 2019, Table I; Nat. Mach. Intell. 2023, Figure 1)])[$d$-RRG (1): MIS vs. Greedy Baselines][
  #grid(
    columns: (auto, 1fr),
    column-gutter: 20pt,
    align: (center + horizon, left + horizon),
    stack(spacing: 8pt, mis-ratio(width: 12, height: 7.5), mis-legend()),
    [
      *Setup*
      - MVC model (BA 15–20), no retraining: \
        $I = V without S$
      - Score $= rho \/ rho^*$, density $rho = abs(I) \/ n$ \
        #note[$<= 1$, higher is better (not $R$ of p. 2)]
      - Bound $rho^*$ (max. density):
        - $d = 3, 5$: McKay upper bound
        - $d = 20, 100$: 1RSB $rho_max$
      *Reading*
      - Easy ($d = 3, 5$): slightly above DGA
      - Hard ($d = 20, 100$): below RV GA; fill $approx$ RV GA
      - 0.5–5.2 s / graph vs. DGA 0.002–0.07 s \
        #note[DGA stays flat from $n = 10^3$ to $10^5$]
    ],
  )
]

#slide(source: [Source: own experiments; MVC training resumed to 200k steps (paper 1M); MIS at $n = 1000$, 10 graphs per $d$; Wormald (1995) via Angelini & Ricci-Tersenghi (PRE 2019)])[$d$-RRG (2): Checkpoint Drift Out of Distribution][
  #table(
    columns: (1.4fr, 1.3fr, 1fr, 1fr, 1fr),
    align: (left + horizon,) + (center + horizon,) * 4,
    [*Model*], [*Valid. cover* (BA 15–20)], [*MIS* $d = 3$], [*MIS* $d = 20$], [*MIS* $d = 100$],
    [S2V-DQN, step 23k], [10.64], [0.4380], [0.0974], [0.0095],
    [S2V-DQN, step 37.8k (best)], [10.63], [*0.4393*], [0.1608], [0.0223],
    [S2V-DQN, step 200k (last)], [10.63–10.65], [0.4376], [0.1590], [0.0176],
    [DGA], [–], [0.4326], [*0.1727*], [*0.0546*],
    [RV GA], [–], [0.3746], [0.1397], [0.0437],
  )
  - *In distribution*: validation flat (optimum 10.585, ratio already 1.0009)
  - *Out of distribution*: $d = 20$ density 0.097 $->$ 0.161 $->$ 0.159, not monotone
  - Validation on $DD$ cannot pick a model for another distribution
  #metadata(none) <mis-drift>
  #align(right, note[#link(<app-pitfall>)[RV GA in the benchmark table: App. I #sym.arrow.r]])
]

#slide(source: [Source: own experiments; MVC retrained on $d$-RRG ($d = 20$), 50k steps per model, checkpoint picked by $d$-RRG validation; MIS density, 20 graphs at $n = 50$, otherwise 10 graphs per setting])[$d$-RRG (3): Training on $d$-RRG][
  #table(
    columns: (1.9fr, 1fr, 1fr, 1fr, 1fr),
    align: (left + horizon,) + (center + horizon,) * 4,
    [*Model* (training data, step)], [$d = 20$ \ $n = 50$], [$d = 20$ \ $n = 100$], [$d = 20$ \ $n = 1000$], [$d = 100$ \ $n = 1000$],
    [DGA], [0.1450], [0.1640], [*0.1727*], [*0.0546*],
    [RV GA], [0.1200], [0.1330], [0.1397], [0.0437],
    [S2V-DQN, BA 15–20, 37.8k], [–], [0.1640], [0.1608], [0.0223],
    [S2V-DQN, $d$-RRG 40–50, 20.1k], [*0.1530*], [0.1340], [0.1082], [0.0148],
    [S2V-DQN, $d$-RRG 40–50, 48.3k], [0.1520], [*0.1680*], [0.1661], [0.0296],
    [S2V-DQN, $d$-RRG 80–100, 48k], [0.1510], [0.1640], [0.1579], [0.0238],
  )
  #grid(
    columns: (1.1fr, 1fr),
    column-gutter: 16pt,
    align: horizon,
    [
      - *Near training size* ($n <= 100$): \ ties or beats DGA
      - *$n = 1000$*: below DGA ($-4%$, $-9%$) \
        *$d = 100$*: below RV GA
      - *Drift again*: validation 38.66 $->$ 38.52, \ $n = 1000$: 0.108 $->$ 0.166
    ],
    callout(title: [Takeaway], kind: "info")[Training on the test degree narrows the gap: distribution shift matters. But quality still drops with $n$ and varies by checkpoint: no "no degradation as $n$ grows" (Angelini).],
  )
]

#section[Summary]

#slide(source: [Assignment note: generative AI (Claude) was used to organize slides, draw diagrams and typeset formulas; all statements were checked against the papers and our experiment logs.])[Summary][
  #equal-row(
    columns: (1fr, 1fr, 1fr),
    gutter: 12pt,
    ..(
      ("1", [Feasibility], [Greedy + helper $h$ until $t$; only $hat(Q)$ is learned]),
      ("2", [Data efficiency], [n-step targets + replay; update every step]),
      ("3", [Paper evidence], [Near-optimal on BA (MVC, MAXCUT); best on TSPLIB]),
    ).map(((k, name, body)) => h => { set block(height: h); mini(k, name, body) }),
  )
  #v(4pt)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 12pt,
    card([TSP: 2D points (vs. AM, Kool test set)])[
      - Length $approx$ farthest insertion; AM greedy 2–4% shorter
      - Step-wise only 10–37% same as FI: another insertion order
      - Only the order is learned; the helper $h$ picks the position
    ],
    card([MIS: $d$-RRG (vs. greedy, Angelini benchmark)])[
      - Easy ($d = 3, 5$): slightly above DGA
      - Hard ($d = 20, 100$): below RV GA
      - Trained on $d$-RRG: $>=$ DGA only at $n <= 100$
      - In-distribution validation cannot pick models for other $DD$
    ],
  )
  #callout(title: [Takeaway], kind: "info")[A learned greedy works well inside its training distribution $DD$; outside it, classical greedy heuristics remain a necessary baseline.]
]

#include "appendix.typ"
