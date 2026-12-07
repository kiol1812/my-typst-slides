#import "@preview/cetz:0.5.2"
#import "@preview/cetz-plot:0.1.4": plot
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Share of S2V-DQN steps that pick the farthest-insertion node, Kool test set (10000
// instances per n). Source: optimization repo, experiments/docs/log.md (2026-12-04).
#let _n = (20, 50, 100)
#let _agree = (
  clustered: (0.374, 0.185, 0.113),
  uniform: (0.340, 0.180, 0.104),
  negative: (0.166, 0.060, 0.031),
)

#let tsp-fi-agree(width: 7.5, height: 4.6, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let pts(vals) = range(3).map(i => (i, vals.at(i)))
  cetz.canvas({
    import cetz.draw: *
    set-style(
      axes: (stroke: 0.8pt + p.text, tick: (stroke: 0.8pt + p.text), grid: (stroke: 0.5pt + p.muted.lighten(50%))),
      legend: (stroke: none, fill: white.transparentize(20%), padding: 0.1, item: (spacing: 0.15)),
    )
    plot.plot(
      size: (width, height),
      legend: "inner-north-east",
      x-min: -0.3,
      x-max: 2.3,
      x-ticks: _n.enumerate().map(((i, n)) => (i, [#n])),
      x-tick-step: none,
      x-label: [$n$],
      y-min: 0,
      y-max: 0.5,
      y-tick-step: 0.1,
      y-grid: true,
      y-label: [FI agreement],
      {
        plot.add(pts(_agree.clustered), style: (stroke: 2pt + p.primary),
          mark: "o", mark-size: 0.14, mark-style: (fill: p.primary, stroke: none), label: [clustered, $s = +1$])
        plot.add(pts(_agree.uniform), style: (stroke: (paint: p.primary, thickness: 1.6pt, dash: "dashed")),
          mark: "o", mark-size: 0.14, mark-style: (fill: white, stroke: 1.2pt + p.primary), label: [uniform, $s = +1$])
        plot.add(pts(_agree.negative), style: (stroke: 2pt + p.accent),
          mark: "o", mark-size: 0.14, mark-style: (fill: p.accent, stroke: none), label: [uniform, $s = -1$])
      },
    )
  })
}
