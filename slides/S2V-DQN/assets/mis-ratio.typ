#import "@preview/cetz:0.5.2"
#import "@preview/cetz-plot:0.1.4": plot
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// MIS on d-RRG, n = 1000, 10 graphs each: approximation ratio = density / reference
// (d = 3, 5: McKay upper bound; d = 20, 100: 1RSB rho_max). Source: `experiments mis summary`.
// Columns: RV GA, DGA (min-degree greedy), S2V-DQN, S2V-DQN + fill.
#let _rows = (
  ([$d = 3$], 0.8226, 0.9500, 0.9619, 0.9621),
  ([$d = 5$], 0.7830, 0.9211, 0.9466, 0.9487),
  ([$d = 20$], 0.7171, 0.8866, 0.5000, 0.7936),
  ([$d = 100$], 0.6484, 0.8101, 0.1409, 0.6409),
)

#let mis-ratio(width: 12, height: 5.2, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  let shades = (p.muted.lighten(45%), p.primary, p.accent, p.accent.lighten(55%))
  set text(size: sizes.small)
  cetz.canvas({
    import cetz.draw: *
    set-style(axes: (
      stroke: 0.8pt + p.text,
      tick: (length: 0, stroke: 0.8pt + p.text),
      grid: (stroke: (paint: p.muted.lighten(50%), dash: "dotted")),
    ))
    plot.plot(
      size: (width, height),
      axis-style: "scientific-auto",
      legend: none,
      y-grid: true,
      x-label: none,
      x-min: -0.5,
      x-max: _rows.len() - 0.5,
      x-tick-step: none,
      x-ticks: _rows.enumerate().map(((i, row)) => (i, row.at(0))),
      y-min: 0,
      y-max: 1.08,
      y-tick-step: 0.2,
      y-label: [Density / bound],
      plot-style: i => (fill: shades.at(calc.rem(i, shades.len())), stroke: none),
      {
        plot.add-bar(_rows.enumerate().map(((i, row)) => (i, row.slice(1))),
          x-key: 0, y-key: 1, mode: "clustered", bar-width: 0.8)
        plot.add-vline(1.5, style: (stroke: (paint: p.text, thickness: 0.8pt, dash: "dashed")))
        plot.annotate({
          content((0.5, 1.04), text(fill: p.muted)[easy: $d < 16$])
          content((2.5, 1.04), text(fill: p.accent)[hard: $d > 16$ (Angelini)])
        })
      },
    )
  })
}

#let mis-legend(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let item(color, body) = box(baseline: 15%, rect(width: 10pt, height: 10pt, fill: color, stroke: none)) + h(4pt) + body
  grid(columns: 2, column-gutter: 16pt, row-gutter: 6pt,
    item(p.muted.lighten(45%), [RV GA (random)]),
    item(p.primary, [DGA (min-degree)]),
    item(p.accent, [S2V-DQN]),
    item(p.accent.lighten(55%), [S2V-DQN + fill]),
  )
}
