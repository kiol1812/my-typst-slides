#import "@preview/cetz:0.5.2"
#import "@preview/cetz-plot:0.1.4": plot
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Time vs. approximation ratio on MAXCUT 100-200 nodes (20 graphs per type): mean ratio of
// HiGHS MILP incumbents over time (once all 20 have one) and single-shot methods as points.
// Own reproduction of the paper's Figure 3; data: optimization repo, `experiments maxcut export`.
#let _data = json("data/maxcut.json")
#let _lg(x) = calc.log(x, base: 10)

#let maxcut-trace(kind: "ba", ylim: (1.0, 1.05), step: 0.01, width: 7.6, height: 4.6, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  let t = _data.kinds.at(kind).trace
  let curve = range(t.grid.len())
    .filter(i => t.feasible.at(i) == t.n and t.milp.at(i) != none)
    .map(i => (_lg(t.grid.at(i)), t.milp.at(i)))
  let pt(key) = {
    let (s, r) = t.points.at(key)
    ((_lg(s), r),)
  }
  set text(size: sizes.small)
  cetz.canvas({
    import cetz.draw: *
    set-style(axes: (stroke: 0.8pt + p.text, tick: (stroke: 0.8pt + p.text), grid: (stroke: 0.5pt + p.muted.lighten(50%))))
    plot.plot(
      size: (width, height),
      legend: none,
      x-min: -3.3,
      x-max: 3,
      x-ticks: range(-3, 4).map(k => (k, [$10^#k$])),
      x-tick-step: none,
      x-label: [Time per graph (s)],
      y-min: ylim.at(0),
      y-max: ylim.at(1),
      y-tick-step: step,
      y-grid: true,
      y-label: [Approx. ratio],
      {
        plot.add(curve, style: (stroke: 2pt + p.primary))
        plot.add(pt("maxcut_approx"), style: (stroke: none),
          mark: "square", mark-size: 0.22, mark-style: (fill: p.muted, stroke: none))
        plot.add(pt("sdp"), style: (stroke: none),
          mark: "triangle", mark-size: 0.26, mark-style: (fill: p.surface, stroke: none))
        plot.add(pt("s2v_40-50"), style: (stroke: none),
          mark: "o", mark-size: 0.24, mark-style: (fill: p.accent, stroke: none))
      },
    )
  })
}

#let maxcut-trace-legend(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let swatch(body) = box(baseline: 15%, body)
  stack(dir: ltr, spacing: 16pt,
    swatch(line(length: 18pt, stroke: 2pt + p.primary)) + h(4pt) + [MILP (HiGHS), mean incumbent],
    swatch(circle(radius: 4.5pt, fill: p.accent, stroke: none)) + h(4pt) + [S2V-DQN],
    swatch(polygon.regular(vertices: 3, size: 10pt, fill: p.surface, stroke: none)) + h(4pt) + [SDP],
    swatch(rect(width: 8pt, height: 8pt, fill: p.muted, stroke: none)) + h(4pt) + [MaxcutApprox],
  )
}
