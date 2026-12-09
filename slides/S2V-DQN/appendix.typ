#import "@local/theme-academic:0.2.1": slide, appendix, default-palette, card, equal-row
#import "assets/maxcut-generalization.typ": maxcut-generalization, maxcut-legend
#import "assets/maxcut-trace.typ": maxcut-trace, maxcut-trace-legend
#import "assets/pn-ac.typ": pn-ac
#import "assets/attention-model.typ": attention-model
#import "assets/gnn-message-passing.typ": gnn-message-passing
#import "assets/rl-loop.typ": rl-loop
#import "assets/nn-progression.typ": nn-progression

#let palette = default-palette + (:)
#let note(body) = text(size: 15pt, fill: palette.muted, body)
#let src(body) = [Source: Khalil et al. (NIPS 2017), #body]

#appendix()

#slide(source: [#link(<cmp-table>)[#sym.arrow.l Back to comparison] #h(0.6em) Source: Bello et al. (2017), Sec. 3–4; Kool et al. (ICLR 2019), Sec. 3–4 and 5; diagrams self-drawn])[Appendix A: PN-AC & AM Pipelines][
  #metadata(none) <pg-pipelines>
  #v(-0.6em)
  #figure(pn-ac(), caption: [Pointer Network + actor-critic (PN-AC), Bello et al., 2017])
  #v(1fr)
  #figure(attention-model(), caption: [Attention Model (AM) + REINFORCE with greedy rollout baseline, Kool et al., 2019])
  #v(8pt)
]

#slide(source: [#link(<prereq>)[#sym.arrow.l Back to prerequisites] #h(0.6em) Source: Khalil et al. (NIPS 2017), Sec. 3 and Eq. (5)–(6); standard Q-learning (Sutton & Barto, 1998); diagram self-drawn])[Appendix B: Reinforcement Learning in One Page][
  #metadata(none) <app-rl>
  #grid(
    columns: (auto, 1fr),
    column-gutter: 20pt,
    align: (center + horizon, left + horizon),
    rl-loop(),
    table(
      columns: (auto, 1fr, 1.1fr),
      align: left + horizon,
      inset: (x: 7pt, y: 5pt),
      [*RL term*], [*Meaning*], [*In S2V-DQN*],
      [state $s$], [what the agent sees], [partial solution $S$ on $G$],
      [action $a$], [one decision], [add one node $v$],
      [reward $r$], [immediate feedback], [change in cost, Eq. (5)],
      [episode], [start to end], [$S = ()$ until $t(h(S))$],
      [$Q(s, a)$], [total future reward after $a$], [$hat(Q)(h(S), v; Theta)$],
    ),
  )
  - *Bellman target*: $Q(s, a) = r + gamma max_(a') Q(s', a')$; Q-learning regresses $hat(Q)$ to it, Eq. (6)
  - *$epsilon$-greedy*: a random action w.p. $epsilon$ to explore, else the best one
  - *Value-based* (Q-learning): scores each step $->$ update every step, reuse old data (replay)
  - *Policy-based* (PG, as in PN-AC / AM): reweights whole solutions $->$ one update per solution
]

#slide(source: [#link(<m1-gnn>)[#sym.arrow.l Back to $hat(Q)$ from graph embedding] #h(0.6em) Source: message passing view of structure2vec, Khalil et al. (NIPS 2017), Eq. (3)–(4); Dai et al. (2016); diagram self-drawn])[Appendix C: What Does a GNN Do?][
  #metadata(none) <app-gnn>
  #align(center, grid(
    columns: (auto, auto, auto),
    column-gutter: 20pt,
    align: horizon,
    nn-progression(),
    line(angle: 90deg, length: 3.6cm, stroke: (paint: palette.muted, thickness: 0.8pt, dash: "dashed")),
    gnn-message-passing(k: 0.76, gap: 5.9),
  ))
  #v(4pt)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 16pt,
    [
      - *Node embedding* $mu_v$: a vector describing $v$ and its surroundings
      - *One round*: collect neighbors' $mu_u$, mix with own feature, shared weights + ReLU
      - *$T$ rounds*: $mu_v$ sees the $T$-hop neighborhood
      - *Same $theta$ for every node*: any graph size, any node order
    ],
    table(
      columns: (auto, 1fr),
      align: left + horizon,
      inset: (x: 7pt, y: 8pt),
      [*Term in Eq. (3) / (4)*], [*Meaning*],
      [$theta_1 x_v$], [own tag: is $v$ already in $S$?],
      [$theta_2 sum_(u in N(v)) mu_u^((t))$], [messages from neighbors],
      [$theta_3 sum_(u in N(v)) "relu"(theta_4 w(v, u))$], [edge weights to neighbors],
      [$sum_(u in V) mu_u^((T))$], [whole graph: state $h(S)$],
      [$mu_v^((T))$], [one node: action $v$],
    ),
  )
]

#slide(source: [#link(<inst-dist>)[#sym.arrow.l Back to distributions] #h(0.6em) Source: Khalil et al. (NIPS 2017), Figure 2(a), p. 8 (cropped); Sec. 5 Instance generation, PN-AC, Baselines, Validation and Testing, pp. 6–7; Sec. 5.1, p. 8; Table 2 (MVC row, values unchanged) and Sec. 5.2, p. 8])[Appendix D: MVC on ER / BA (Paper)][
  #metadata(none) <app-mvc>
  #set text(size: 15pt)
  #equal-row(
    columns: (0.62fr, 1fr),
    _ => figure(
      image("assets/fig-2a.pdf", width: 100%),
      caption: [Same train / test distribution (Figure 2(a))],
    ),
    h => card([Setup. Claim: beats MVC baselines and PN-AC], height: h)[
      *Data*: BA graphs; train / test sizes in the same range \
      *Compared*: PN-AC (rank-8 SVD of adjacency as input); \
      MVCApprox, MVCApprox-Greedy (2-approximations) \
      *Same*: 1000 test graphs; OPT $=$ CPLEX best within 1 h \
      *Not stated*: meaning of error bars \
      *Reading* ($R = |S| \/ "OPT"$, lower is better): \
      S2V-DQN $approx 1$ at every size; others $approx 1.2$–$1.5$ \
      *Supports*: near-optimal MVC
    ],
  )
  #card([Generalization to larger instances: train on 50–100 nodes only, test up to 1200 (Table 2)])[
    #table(
      columns: (auto,) + (1fr,) * 7,
      align: (left + horizon,) + (center + horizon,) * 7,
      inset: (x: 6pt, y: 4pt),
      fill: (_, y) => if y == 0 { palette.primary },
      [*Test size*], [50–100], [100–200], [200–300], [300–400], [400–500], [500–600], [1000–1200],
      [MVC (BA)], [1.0033], [1.0041], [1.0045], [1.0040], [1.0045], [1.0048], [1.0062],
    )
    *Caveat*: 1-hour CPLEX "OPT" gets worse on larger graphs (p. 8), so ratios at larger sizes look optimistic
  ]
]

#slide(source: [#link(<inst-dist>)[#sym.arrow.l Back to distributions] #h(0.6em) Source: own reproduction (100 test graphs per size; 100k training steps vs. paper\'s 800k); paper values: Khalil et al. (NIPS 2017), Appendix Tables D.3–D.4])[Appendix E: MAXCUT on ER / BA (Reproduction)][
  #metadata(none) <app-maxcut>
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 12pt,
    figure(maxcut-generalization(kind: "ba", ylim: (0.98, 1.06), step: 0.02, height: 6), caption: [BA: better on larger graphs]),
    figure(maxcut-generalization(kind: "er", ylim: (0.98, 1.14), step: 0.04, height: 6), caption: [ER: worse on larger graphs]),
  )
  #v(-0.4em)
  #align(center, maxcut-legend())
  - *BA*: 1.003 at 1000–1200 (paper 0.99); beats SDP and MaxcutApprox from 200 nodes
  - *ER*: 1.118 at 1000–1200 (paper 1.053); loses to both from 200 nodes
  - Ratio vs. best cut of all methods, never below 1 #note[(paper: 1-hour CPLEX)]
]

#slide(source: [#link(<ev-overview>)[#sym.arrow.l Back to setup] #h(0.6em) Source: Khalil et al. (NIPS 2017), Table 2 and Sec. 5.2, p. 8; MAXCUT ER (paper): appendix generalization table; ours: own reproduction, 100 test graphs per size])[Appendix F: Generalization to Larger Graphs][
  #metadata(none) <app-gen>
  #set figure(supplement: "Table")
  #let ours(body) = text(fill: palette.accent, body)
  #figure(
    kind: table,
    table(
      columns: (auto,) + (1fr,) * 7,
      align: (left + horizon,) + (center + horizon,) * 7,
      inset: (x: 6pt, y: 5pt),
      [*Test size*], [50–100], [100–200], [200–300], [300–400], [400–500], [500–600], [1000–1200],
      [MVC (BA)], [1.0033], [1.0041], [1.0045], [1.0040], [1.0045], [1.0048], [1.0062],
      [MAXCUT (BA)], [1.0150], [1.0181], [1.0202], [1.0188], [1.0123], [1.0177], [1.0038],
      ours[MAXCUT (BA), ours], ours[1.0095], ours[1.0132], ours[1.0116], ours[1.0088], ours[1.0065], ours[1.0065], ours[1.0033],
      [MAXCUT (ER)], [1.0112], [1.0024], [1.0109], [1.0467], [1.0926], [1.1426], [1.1297],
      ours[MAXCUT (ER), ours], ours[1.0142], ours[1.0282], ours[1.0451], ours[1.0753], ours[1.0927], ours[1.0992], ours[1.1173],
      [TSP (clustered)], [1.0730], [1.0895], [1.0869], [1.0918], [1.0944], [1.0975], [1.1065],
    ),
    caption: [Average approximation ratio; trained on 50–100 nodes only. Black: paper; #text(fill: palette.accent)[red: ours]],
  )
  - *BA*: flat up to 1200 nodes in both, $<= 1.3%$ (ours) / $<= 2.0%$ (paper)
  - *ER*: degrades with size in both, up to 1.14 (paper) / 1.12 (ours)
  - Ours: the "50–100" model is the 40–50 model #note[(resumed training never beat its start)]
  - Ours: ratio vs. best cut of all methods #note[(paper: 1-hour CPLEX)]
]

#slide(source: [#link(<ev-overview>)[#sym.arrow.l Back to setup] #h(0.6em) Source: Khalil et al. (NIPS 2017), Figure 3(b) (cropped) and Sec. 5.3, pp. 8–9; ours: own reproduction with HiGHS (paper: CPLEX), 20 graphs per type, 10-minute limit])[Appendix G: Running Time vs. Solution Quality][
  #metadata(none) <app-time>
  #grid(
    columns: (0.8fr, 1fr, 1fr),
    column-gutter: 10pt,
    align: center + bottom,
    figure(image("assets/fig-3b.pdf", width: 100%), caption: [Paper: MAXCUT BA 200–300]),
    figure(maxcut-trace(kind: "ba", ylim: (0.995, 1.05), step: 0.01, width: 7.2, height: 4.4), caption: [Ours: BA 100–200]),
    figure(maxcut-trace(kind: "er", ylim: (1.0, 1.05), step: 0.01, width: 7.2, height: 4.4), caption: [Ours: ER 100–200]),
  )
  #align(center, maxcut-trace-legend())
  #table(
    columns: (auto, 1fr, 1fr, 1fr),
    align: (left + horizon,) + (center + horizon,) * 3,
    inset: (x: 7pt, y: 4pt),
    [*MILP needs* (mean)], [*to match S2V-DQN*], [*to match SDP*], [*S2V-DQN / SDP, 1000–1200*],
    [BA], [7.6 s (all 20 optimal)], [–], [$approx 1$ s / 9.6 s],
    [ER], [197 s (3 / 20 never)], [255 s (16 / 20 never)], [$approx 20$ s / 9 s],
  )
]

#slide(source: [#link(<tsp-length>)[#sym.arrow.l Back to TSP results] #h(0.6em) Source: Khalil et al. (NIPS 2017), Table 3 and Sec. 5.4, p. 9; ours: own reproduction on substitute instances (original Physics set unavailable)])[Appendix H: Real-world Data][
  #metadata(none) <app-real>
  #set figure(supplement: "Table")
  #let ours(body) = text(fill: palette.accent, body)
  #figure(
    kind: table,
    table(
      columns: (auto, auto, 1fr, 1.6fr, 1.6fr),
      align: (left + horizon, left + horizon, center + horizon, center + horizon, center + horizon),
      [*Problem*], [*Dataset*], [*S2V-DQN*], [*Best competitor*], [*2nd best competitor*],
      [MVC], [MemeTracker], [*1.0021*], [1.2220 (MVCApprox-Greedy)], [1.4080 (MVCApprox)],
      [MAXCUT], [Physics], [*1.0223*], [1.2825 (MaxcutApprox)], [1.8996 (SDP)],
      ours[MAXCUT, ours], ours[3D $plus.minus 1$ spin glass], ours[*1.0241*], ours[1.0262 (SDP)], ours[1.3279 (MaxcutApprox)],
      [TSP], [TSPLIB], [*1.0475*], [1.0800 (Farthest insertion)], [1.0947 (2-opt)],
    ),
    caption: [Average approximation ratio on public benchmark / real-world instances. Black: paper (Table 3); #text(fill: palette.accent)[red: ours]],
  )
  - Ours: 10 toroidal $5 times 5 times 5$ instances (125 nodes), MILP proves all optimal
  - S2V-DQN 1.024 $approx$ paper 1.022, but SDP 1.026 vs. paper 1.90: the paper's SDP looks weak
  - MemeTracker and TSPLIB not reproduced
]

#slide(source: [#link(<mis-drift>)[#sym.arrow.l Back to checkpoint drift] #h(0.6em) Source: Angelini & Ricci-Tersenghi (PRE 2019), Table I; Wormald (1995) via Angelini & Ricci-Tersenghi (PRE 2019); own experiments, RV GA at $n = 10^5$])[Appendix I: Pitfall in the MIS Benchmark Table][
  #metadata(none) <app-pitfall>
  #table(
    columns: (2fr, 1fr),
    align: (left + horizon, center + horizon),
    [*RV GA density, $d = 20$*], [*Value*],
    [PRE Table I], [0.1512],
    [Wormald's formula ($d$-regular)], [0.1395],
    [Ours, $n = 10^5$], [0.1395],
    [$ln(d + 1) \/ d$ (Erdős–Rényi)], [0.1522],
  )
  - Our measurement matches Wormald's formula, not the table
  - The table value is close to the Erdős–Rényi result
]
