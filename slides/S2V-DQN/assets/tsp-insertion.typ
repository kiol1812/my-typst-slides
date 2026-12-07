#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// TSP helper h(S): each new node v replaces the tour edge (i, j) that increases the length least.
// Insertion positions are computed here, not placed by hand.
#let _pts = ((0, 0), (1.5, 2.0), (3.4, 1.5), (3.2, -0.1), (1.7, -0.5), (0.6, 1.3))
#let _start = (0, 1, 2)
#let _adds = (3, 4, 5)

#let _d(a, b) = {
  let (ax, ay) = _pts.at(a)
  let (bx, by) = _pts.at(b)
  calc.sqrt(calc.pow(ax - bx, 2) + calc.pow(ay - by, 2))
}

// Index k such that v goes between tour.at(k) and the next node.
#let _cheapest(tour, v) = {
  let n = tour.len()
  let costs = range(n).map(k => {
    let (i, j) = (tour.at(k), tour.at(calc.rem(k + 1, n)))
    _d(i, v) + _d(v, j) - _d(i, j)
  })
  costs.position(c => c == calc.min(..costs))
}

#let _panel(origin, k, p, tour, new: none, removed: none) = {
  import cetz.draw: *
  let (ox, oy) = origin
  let pos(i) = (ox + _pts.at(i).at(0) * k, oy + _pts.at(i).at(1) * k)
  let n = tour.len()
  if removed != none {
    line(pos(removed.at(0)), pos(removed.at(1)), stroke: (paint: p.muted, thickness: 1.2pt, dash: "dashed"))
  }
  for t in range(n) {
    let (a, b) = (tour.at(t), tour.at(calc.rem(t + 1, n)))
    let fresh = new != none and (a == new or b == new)
    line(pos(a), pos(b), stroke: if fresh { 2pt + p.accent } else { 1.2pt + p.primary })
  }
  for i in range(_pts.len()) {
    let (fill, ring, ink) = if i == new {
      (p.accent, p.accent, white)
    } else if tour.contains(i) {
      (p.primary.lighten(85%), p.primary, p.text)
    } else {
      (white, p.muted, p.muted)
    }
    circle(pos(i), radius: 0.25, fill: fill, stroke: 1.2pt + ring)
    content(pos(i), text(fill: ink)[$#(i + 1)$])
  }
}

#let tsp-insertion(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let k = 0.9
    let gap = 3.9
    let tour = _start
    _panel((0, 0), k, p, tour)
    content((1.7 * k, -0.95), anchor: "north", [$S = (v_1, v_2, v_3)$])
    for (s, v) in _adds.enumerate() {
      let at = _cheapest(tour, v)
      let removed = (tour.at(at), tour.at(calc.rem(at + 1, tour.len())))
      tour = tour.slice(0, at + 1) + (v,) + tour.slice(at + 1)
      let ox = (s + 1) * gap
      _panel((ox, 0), k, p, tour, new: v, removed: removed)
      let last = s == _adds.len() - 1
      content((ox + 1.7 * k, -0.95), anchor: "north",
        if last { [add $v_#(v + 1)$: #text(fill: p.accent)[$t$ true]] } else { [add $v_#(v + 1)$] })
    }
    content((2 * gap - 0.4, -1.65), anchor: "north",
      text(fill: p.accent)[insert $v$ at $min_((i, j)) w(i, v) + w(v, j) - w(i, j)$])
  })
}
