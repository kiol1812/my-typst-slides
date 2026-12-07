#import "@preview/cetz:0.5.2"
#import "@preview/cetz-plot:0.1.4": plot
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// MAXCUT generalization of the model trained on 40-50 nodes, own reproduction vs. the
// paper's appendix tables. Data: optimization repo, `experiments maxcut export`.
#let _data = json("data/maxcut.json")
#let _ticks = ([20], [50], [100], [200], [300], [400], [500], [600], [1.2k])

#let _series(vals) = vals.enumerate().filter(((i, v)) => v != none and i >= 1).map(((i, v)) => (i, v))

#let maxcut-generalization(kind: "ba", ylim: (0.98, 1.06), step: 0.02, width: 11.5, height: 4.6, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  let d = _data.kinds.at(kind)
  set text(size: sizes.small)
  cetz.canvas({
    import cetz.draw: *
    set-style(
      axes: (stroke: 0.8pt + p.text, tick: (stroke: 0.8pt + p.text), grid: (stroke: 0.5pt + p.muted.lighten(50%))),
      legend: (stroke: none, fill: none),
    )
    plot.plot(
      size: (width, height),
      legend: none,
      x-min: 0.7,
      x-max: 8.3,
      x-ticks: _ticks.enumerate().slice(1),
      x-tick-step: none,
      x-label: [Test size (max nodes)],
      y-min: ylim.at(0),
      y-max: ylim.at(1),
      y-tick-step: step,
      y-grid: true,
      y-label: [Approx. ratio],
      {
        plot.add-hline(1, style: (stroke: (paint: p.muted, thickness: 0.8pt, dash: "dotted")))
        plot.add(_series(d.ratio.maxcut_approx), style: (stroke: 1.4pt + p.muted),
          mark: "square", mark-size: 0.14, mark-style: (fill: p.muted, stroke: none))
        plot.add(_series(d.ratio.sdp), style: (stroke: 1.4pt + p.surface),
          mark: "triangle", mark-size: 0.16, mark-style: (fill: p.surface, stroke: none))
        plot.add(_series(d.paper.at("40-50")), style: (stroke: (paint: p.accent, thickness: 1.6pt, dash: "dashed")),
          mark: "o", mark-size: 0.14, mark-style: (fill: white, stroke: 1.2pt + p.accent))
        plot.add(_series(d.ratio.at("s2v_40-50")), style: (stroke: 2pt + p.accent),
          mark: "o", mark-size: 0.14, mark-style: (fill: p.accent, stroke: none))
      },
    )
  })
}

// Shared legend, drawn once below both charts.
#let maxcut-legend(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let item(color, dash, body) = box(baseline: 20%, cetz.canvas({
    cetz.draw.line((0, 0), (0.8, 0), stroke: (paint: color, thickness: 1.6pt, dash: dash))
  })) + h(4pt) + body
  stack(dir: ltr, spacing: 18pt,
    item(p.accent, none, [S2V-DQN, ours (train 40–50)]),
    item(p.accent, "dashed", [S2V-DQN, paper (train 40–50)]),
    item(p.surface, none, [SDP (Goemans–Williamson)]),
    item(p.muted, none, [MaxcutApprox]),
  )
}
