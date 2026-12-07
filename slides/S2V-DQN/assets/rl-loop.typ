#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Agent-environment loop of reinforcement learning, labeled with the S2V-DQN instance.
#let rl-loop(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  let hot = (stroke: 1.2pt + p.accent, fill: p.accent.lighten(88%))
  let note(body) = text(size: sizes.small, fill: p.muted, body)
  set text(size: sizes.label)
  diagram(
    spacing: (34mm, 14mm),
    node-stroke: 1.2pt + p.primary,
    node-fill: p.primary.lighten(88%),
    node-corner-radius: 4pt,
    node-inset: 8pt,
    edge-stroke: 1.2pt + p.text,

    node((0, 0), [*Agent* \ #note[$hat(Q)$ + $epsilon$-greedy]], name: <agent>, ..hot),
    node((1, 0), [*Environment* \ #note[graph $G$, helper $h$]], name: <env>),

    edge(<agent>, <env>, "-|>", bend: 35deg, [action $a_t$ #note[(add node $v$)]], label-side: left),
    edge(<env>, <agent>, "-|>", bend: 35deg, [state $s_(t+1)$, reward $r_t$], label-side: left),
  )
}
