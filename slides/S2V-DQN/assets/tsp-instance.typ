#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Left: points in the plane, w = Euclidean distance. Right: a complete graph whose weights
// violate the triangle inequality (w(a, b) = 9 > w(a, c) + w(c, b) = 4), so no point layout exists.
#let _pts = ((0, 0.3), (0.9, 1.6), (2.1, 1.9), (2.6, 0.8), (1.9, -0.1), (0.9, 0.5))
#let _quad = ((0, 1.6), (2.2, 1.6), (2.2, 0), (0, 0))
#let _w = (((0, 1), 9), ((1, 2), 2), ((2, 3), 3), ((3, 0), 2), ((0, 2), 2), ((1, 3), 4))
#let _tour = ((0, 2), (2, 1), (1, 3), (3, 0))

#let _node(at, p, sizes, label: none) = {
  import cetz.draw: *
  circle(at, radius: 0.26,
    fill: p.primary.lighten(85%), stroke: 1.2pt + p.primary)
  if label != none { content(at, label) }
}

#let tsp-instance(label-fill: auto, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  // weight labels mask the edges with the card background (theme card fill)
  let bg = if label-fill == auto { p.primary.lighten(92%) } else { label-fill }
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let tour = 2pt + p.accent
    let ke = 1.15
    let pt(i) = (_pts.at(i).at(0) * ke, _pts.at(i).at(1) * ke)

    for i in range(_pts.len()) {
      line(pt(i), pt(calc.rem(i + 1, _pts.len())), stroke: tour)
    }
    for i in range(_pts.len()) { _node(pt(i), p, sizes) }
    content((1.5, -0.75), anchor: "north", align(center)[Euclidean \ #text(fill: p.muted)[$w =$ distance]])

    let ox = 4.0
    let kq = 1.1
    let at(i) = (ox + _quad.at(i).at(0) * kq, _quad.at(i).at(1) * kq)
    for ((a, b), w) in _w {
      let on = _tour.contains((a, b)) or _tour.contains((b, a))
      line(at(a), at(b), stroke: if on { tour } else { (paint: p.muted, thickness: 1pt, dash: "dashed") }, name: "e")
      let (ax, ay) = at(a)
      let (bx, by) = at(b)
      let mid = ((ax + bx) / 2, (ay + by) / 2)
      let shift = if a == 0 and b == 2 { (-0.28, 0.32) } else if a == 1 and b == 3 { (0.28, 0.32) } else { (0, 0) }
      content((mid.at(0) + shift.at(0), mid.at(1) + shift.at(1)),
        box(fill: bg, inset: 1.5pt, text(fill: if on { p.accent } else { p.muted })[#w]))
    }
    for (i, name) in ("a", "b", "c", "d").enumerate() { _node(at(i), p, sizes, label: [$#name$]) }
    content((ox + 1.2, -0.75), anchor: "north", align(center)[non-Euclidean \ #text(fill: p.muted)[any $w(u, v)$]])
  })
}
