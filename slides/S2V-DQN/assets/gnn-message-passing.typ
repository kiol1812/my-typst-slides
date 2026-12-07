#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Receptive field of node v after t rounds of message passing. Hop distances are
// computed by BFS here, not marked by hand.
#let _pos = (
  (0, 0), (-1.1, 0.8), (1.1, 0.8), (0, -1.0),
  (-2.2, 1.3), (2.2, 1.5), (-1.2, -1.8), (1.2, -1.8), (-2.5, -0.2), (3.0, 0.3),
)
#let _edges = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (1, 8), (2, 5), (3, 6), (3, 7), (5, 9), (4, 8))

#let _hops = {
  let dist = range(_pos.len()).map(_ => none)
  dist.at(0) = 0
  let frontier = (0,)
  while frontier.len() > 0 {
    let next = ()
    for v in frontier {
      for (a, b) in _edges {
        let u = if a == v { b } else if b == v { a } else { none }
        if u != none and dist.at(u) == none {
          dist.at(u) = dist.at(v) + 1
          next.push(u)
        }
      }
    }
    frontier = next
  }
  dist
}

#let _panel(ox, t, p, k) = {
  import cetz.draw: *
  let pos(i) = (ox + _pos.at(i).at(0) * k, _pos.at(i).at(1) * k)
  let seen(i) = _hops.at(i) <= t
  for (a, b) in _edges {
    // only edges between consecutive hop layers carry information toward v
    let lit = seen(a) and seen(b) and t > 0 and calc.abs(_hops.at(a) - _hops.at(b)) == 1
    line(pos(a), pos(b), stroke: if lit { 1.6pt + p.primary } else { 0.8pt + p.muted })
  }
  // messages flowing into v in the latest round
  if t > 0 {
    for (a, b) in _edges {
      let (u, w) = if _hops.at(a) == t and _hops.at(b) == t - 1 { (a, b) } else if _hops.at(b) == t and _hops.at(a) == t - 1 { (b, a) } else { (none, none) }
      if u != none {
        line(pos(u), (pos(u), 62%, pos(w)), stroke: 1.6pt + p.accent, mark: (end: "stealth", fill: p.accent, scale: 0.7))
      }
    }
  }
  for i in range(_pos.len()) {
    let (fill, ring) = if i == 0 { (p.accent, p.accent) } else if seen(i) {
      (p.primary.lighten(60%), p.primary)
    } else { (white, p.muted) }
    circle(pos(i), radius: if i == 0 { 0.26 } else { 0.18 }, fill: fill, stroke: 1.2pt + ring)
  }
  content(pos(0), text(fill: white)[$v$])
}

#let gnn-message-passing(k: 0.72, gap: 5.6, palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let labels = (
    [$t = 0$: own feature $x_v$],
    [$t = 1$: + neighbors $N(v)$],
    [$t = 2$: + 2-hop neighbors],
  )
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    for t in range(3) {
      _panel(t * gap, t, p, k)
      content((t * gap + 0.2, -1.95 * k / 0.72), anchor: "north", labels.at(t))
    }
    for t in range(2) {
      let x = t * gap + 3.1 * k + 0.25
      line((x, 0), (x + 0.55, 0), stroke: 1.2pt + p.text, mark: (end: "stealth", fill: p.text))
    }
  })
}
