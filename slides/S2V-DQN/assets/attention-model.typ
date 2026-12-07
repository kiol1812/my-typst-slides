#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Attention Model trained by REINFORCE with a greedy rollout baseline (Kool et al., 2019, Sec. 3-4).
#let attention-model(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  let hot = (stroke: 1.2pt + p.accent, fill: p.accent.lighten(88%))
  let aux = (stroke: 1.2pt + p.surface, fill: p.surface.lighten(88%))
  let note(body) = text(size: sizes.small, fill: p.muted, body)
  set text(size: sizes.small)
  diagram(
    spacing: (9mm, 5mm),
    node-stroke: 1.2pt + p.primary,
    node-fill: p.primary.lighten(88%),
    node-corner-radius: 4pt,
    node-inset: 6pt,
    edge-stroke: 1.2pt + p.text,

    node((0, 0), [Cities $s$ \ $(x_1, ..., x_n)$], name: <in>),
    node((1, 0), [Encoder: $N = 3$ layers \ #note[MHA + FF, skip + BN; no pos. enc.]], name: <enc>),
    node((2, 0), [Embeddings \ $h_i$, #h(0.2em) $overline(h) = "mean"_i h_i$], name: <emb>),
    node((3, 0), [Decoder: context \ $(overline(h), h_(pi_1), h_(pi_(t-1)))$ \ #note[1 node / step; mask visited; $tanh$ clip $C = 10$]], name: <dec>),
    node((4, 0), [Tour $pi$ \ length $L(pi)$], name: <tour>),

    node((0.5, 1), [Baseline policy $theta^"BL"$ \ #note[best model so far; replaced per epoch \ if paired t-test, $alpha = 5%$]], name: <bl>, ..aux),
    node((2.9, 1), [REINFORCE \ $(L(pi) - L(pi^"greedy")) nabla log p_theta (pi | s)$ \ #note[one update per full tour]], name: <upd>, ..hot),
    node((1.8, 1), [Greedy rollout \ $L(pi^"greedy")$ with $theta^"BL"$], name: <roll>, ..aux),

    edge(<in>, <enc>, "-|>"),
    edge(<enc>, <emb>, "-|>"),
    edge(<emb>, <dec>, "-|>"),
    edge(<dec>, <tour>, "-|>"),
    edge(<bl>, <roll>, "-|>"),
    edge(<roll>, <upd>, "-|>"),
    edge(<tour>, <upd>, "-|>", corner: right),
    edge(<upd>, <enc>, "--|>", stroke: p.accent, text(fill: p.accent)[$theta$], label-side: right, label-pos: 0.3),
  )
}
