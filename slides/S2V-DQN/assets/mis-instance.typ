#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// 6-cycle plus the chord (v1, v4). S = {v1, v3, v5} is a minimum vertex cover and its
// complement I = {v2, v4, v6} is a maximum independent set.
#let _n = 6
#let _edges = range(6).map(i => (i, calc.rem(i + 1, 6))) + ((0, 3),)
#let _cover = (0, 2, 4)

#let _graph(cx, p, mis) = {
  import cetz.draw: *
  let r = 1.2
  let pos(i) = {
    let a = 90deg + i * 360deg / _n
    (cx + r * calc.cos(a), r * calc.sin(a))
  }
  for (a, b) in _edges {
    line(pos(a), pos(b), stroke: if mis { 0.8pt + p.muted } else { 2pt + p.primary })
  }
  for i in range(_n) {
    let in-s = _cover.contains(i)
    let (fill, ring, ink) = if in-s {
      (p.primary, p.primary, white)
    } else if mis {
      (p.accent, p.accent, white)
    } else {
      (white, p.muted, p.muted)
    }
    circle(pos(i), radius: 0.28, fill: fill, stroke: 1.2pt + ring)
    content(pos(i), text(fill: ink)[$v_#(i + 1)$])
  }
}

#let mis-instance(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let gap = 4.5
    _graph(0, p, false)
    _graph(gap, p, true)
    line((1.55, 0), (gap - 1.55, 0), stroke: 1.2pt + p.text, mark: (end: "stealth", fill: p.text), name: "arr")
    content("arr.mid", anchor: "south", padding: 0.1, text(fill: p.muted)[$V without S$])
    content((0, -1.55), anchor: "north", [MVC: #text(fill: p.primary)[$S$]])
    content((gap, -1.55), anchor: "north", [MIS: #text(fill: p.accent)[$I$]])
  })
}
