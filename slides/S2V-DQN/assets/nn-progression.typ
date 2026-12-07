#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// What one output unit looks at: every input (FFN), a fixed grid window (CNN),
// graph neighbors of any degree (GNN). Red: the unit; blue: its inputs.

#let _ffn(ox, p) = {
  import cetz.draw: *
  let ins = range(4).map(i => (ox, 1.95 - i * 0.65))
  let outs = range(3).map(i => (ox + 1.6, 1.63 - i * 0.65))
  for (j, o) in outs.enumerate() {
    for q in ins {
      line(q, o, stroke: if j == 1 { 1.2pt + p.primary } else { 0.6pt + p.muted.lighten(30%) })
    }
  }
  for q in ins { circle(q, radius: 0.16, fill: p.primary.lighten(60%), stroke: 1.2pt + p.primary) }
  for (j, o) in outs.enumerate() {
    circle(o, radius: 0.16, fill: if j == 1 { p.accent } else { white }, stroke: 1.2pt + if j == 1 { p.accent } else { p.muted })
  }
}

#let _cnn(ox, p) = {
  import cetz.draw: *
  let s = 0.4
  for r in range(5) {
    for c in range(5) {
      let near = calc.abs(r - 2) <= 1 and calc.abs(c - 2) <= 1
      let fill = if r == 2 and c == 2 { p.accent } else if near { p.primary.lighten(60%) } else { white }
      rect((ox + c * s, r * s), (ox + (c + 1) * s, (r + 1) * s), fill: fill, stroke: 0.6pt + p.muted)
    }
  }
  rect((ox + s, s), (ox + 4 * s, 4 * s), stroke: 1.6pt + p.primary)
}

#let _gnn(ox, p) = {
  import cetz.draw: *
  let pts = ((1.0, 1.0), (0.2, 1.7), (1.9, 1.6), (0.4, 0.2), (1.8, 0.3), (2.5, 1.0), (1.0, 2.2))
  let edges = ((0, 1), (0, 2), (0, 3), (2, 5), (4, 5), (3, 4), (1, 6), (2, 6))
  let pos(i) = (ox + pts.at(i).at(0) * 0.85, pts.at(i).at(1) * 0.85)
  let near = (1, 2, 3)
  for (a, b) in edges {
    let lit = a == 0 or b == 0
    line(pos(a), pos(b), stroke: if lit { 1.6pt + p.primary } else { 0.8pt + p.muted })
  }
  for i in range(pts.len()) {
    let (fill, ring) = if i == 0 { (p.accent, p.accent) } else if near.contains(i) {
      (p.primary.lighten(60%), p.primary)
    } else { (white, p.muted) }
    circle(pos(i), radius: 0.16, fill: fill, stroke: 1.2pt + ring)
  }
}

#let nn-progression(gap: 3.5, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    _ffn(0.15, p)
    _cnn(gap, p)
    _gnn(2 * gap, p)
    let labels = (
      ([FFN], [all inputs]),
      ([CNN], [grid window]),
      ([GNN], [graph neighbors]),
    )
    for (i, (name, desc)) in labels.enumerate() {
      content((i * gap + 0.95, -0.45), anchor: "north", align(center)[*#name* \ #text(fill: p.muted, desc)])
    }
    for i in range(2) {
      let x = i * gap + 2.2
      line((x, 1.0), (x + 0.75, 1.0), stroke: 1.2pt + p.text, mark: (end: "stealth", fill: p.text))
    }
  })
}
