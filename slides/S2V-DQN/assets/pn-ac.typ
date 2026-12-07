#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Pointer Network trained by actor-critic (Bello et al., 2017, Sec. 3-4): the pointer loops
// over decoding steps; a separate critic network predicts the baseline b(s).
#let pn-ac(palette: (:), sizes: academic-sizes) = {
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
    node((1, 0), [LSTM encoder \ $"enc"_1, ..., "enc"_n$], name: <enc>),
    node((2, 0), [LSTM decoder \ query $q = "dec"_t$], name: <dec>),
    node((3, 0), [Pointer $A("ref", q)$ \ #note[1 glimpse; visited masked]], name: <ptr>),
    node((4, 0), [Tour $pi$ \ length $L(pi)$], name: <tour>),

    node((1, 1), [Critic $b_(theta_v)(s)$ \ #note[LSTM enc. #sym.arrow process block #sym.arrow 2-layer ReLU]], name: <critic>, ..aux),
    node((2.5, 1), [Actor update \ $(L(pi) - b_(theta_v)(s)) nabla log p_theta (pi | s)$ \ #note[one update per full tour]], name: <upd>, ..hot),
    node((4, 1), [Critic loss \ $(b_(theta_v)(s) - L(pi))^2$], name: <mse>, ..aux),

    edge(<in>, <enc>, "-|>"),
    edge(<enc>, <dec>, "-|>"),
    edge(<dec>, <ptr>, "-|>"),
    edge(<ptr>, <dec>, "-|>", bend: -45deg, note[chosen city: next input]),
    edge(<ptr>, <tour>, "-|>"),
    edge(<in>, <critic>, "-|>", corner: left),
    edge(<critic>, <upd>, "-|>"),
    edge(<tour>, <upd>, "-|>"),
    edge(<tour>, <mse>, "-|>"),
    edge(<upd>, <enc>, "--|>", stroke: p.accent, text(fill: p.accent)[$theta$], label-side: right),
  )
}
