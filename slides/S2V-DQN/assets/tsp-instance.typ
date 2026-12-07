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
  circle(at, radius: if label == none { 0.14 } else { 0.27 },
    fill: p.primary.lighten(85%), stroke: 1.2pt + p.primary)
  if label != none { content(at, label) }
}

#let tsp-instance(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let tour = 2pt + p.accent

    for i in range(_pts.len()) {
      line(_pts.at(i), _pts.at(calc.rem(i + 1, _pts.len())), stroke: tour)
    }
    for q in _pts { _node(q, p, sizes) }
    content((1.3, -0.65), anchor: "north", align(center)[Euclidean \ #text(fill: p.muted)[$w =$ distance]])

    let ox = 3.6
    let at(i) = (ox + _quad.at(i).at(0), _quad.at(i).at(1))
    for ((a, b), w) in _w {
      let on = _tour.contains((a, b)) or _tour.contains((b, a))
      line(at(a), at(b), stroke: if on { tour } else { (paint: p.muted, thickness: 0.8pt, dash: "dashed") }, name: "e")
      let (ax, ay) = at(a)
      let (bx, by) = at(b)
      let mid = ((ax + bx) / 2, (ay + by) / 2)
      let shift = if a == 0 and b == 2 { (-0.28, 0.32) } else if a == 1 and b == 3 { (0.28, 0.32) } else { (0, 0) }
      content((mid.at(0) + shift.at(0), mid.at(1) + shift.at(1)),
        box(fill: white, inset: 1.5pt, text(fill: if on { p.accent } else { p.muted })[#w]))
    }
    for (i, name) in ("a", "b", "c", "d").enumerate() { _node(at(i), p, sizes, label: [$#name$]) }
    content((ox + 1.1, -0.65), anchor: "north", align(center)[non-Euclidean \ #text(fill: p.muted)[any $w(u, v)$]])
  })
}
