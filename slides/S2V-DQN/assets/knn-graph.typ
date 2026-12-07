#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// TSP input graph: the complete graph is replaced by a K-nearest-neighbor graph (paper: K = 10;
// K = 3 here for display). Points and neighbors are computed here, not placed by hand.
#let _rand(seed, k) = {
  let out = ()
  let s = seed
  for _ in range(k) {
    s = calc.rem(48271 * s, 2147483647)
    out.push(s / 2147483647)
  }
  out
}

#let _n = 16
#let _pts = {
  let r = _rand(126622, 2 * _n)
  range(_n).map(i => (r.at(2 * i), r.at(2 * i + 1)))
}

#let _d(a, b) = calc.sqrt(calc.pow(a.at(0) - b.at(0), 2) + calc.pow(a.at(1) - b.at(1), 2))

#let _nearest(i, k) = range(_n).filter(j => j != i).sorted(key: j => _d(_pts.at(i), _pts.at(j))).slice(0, k)

#let knn-graph(k: 3, focus: 5, size: 6.2, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let pos(i) = (_pts.at(i).at(0) * size, _pts.at(i).at(1) * size)
  let edges = ()
  for i in range(_n) {
    for j in _nearest(i, k) {
      let e = (calc.min(i, j), calc.max(i, j))
      if not edges.contains(e) { edges.push(e) }
    }
  }
  let hot = _nearest(focus, k)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    for (a, b) in edges {
      let lit = (a == focus and hot.contains(b)) or (b == focus and hot.contains(a))
      line(pos(a), pos(b), stroke: if lit { 2pt + p.accent } else { 0.8pt + p.muted })
    }
    for i in range(_n) {
      let (fill, ring) = if i == focus { (p.accent, p.accent) } else if hot.contains(i) {
        (p.accent.lighten(70%), p.accent)
      } else { (p.primary.lighten(85%), p.primary) }
      circle(pos(i), radius: 0.13, fill: fill, stroke: 1.2pt + ring)
    }
  })
}
