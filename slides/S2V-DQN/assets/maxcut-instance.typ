#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Two triangles joined by two edges; S = {v2, v3, v6} cuts 7 of 9 edges, which is optimal
// because each triangle must leave one edge uncut.
#let _nodes = ((0, 1), (1.2, 2), (1.2, 0), (2.6, 2), (2.6, 0), (3.8, 1))
#let _edges = ((0, 1), (0, 2), (1, 2), (1, 3), (2, 4), (3, 4), (3, 5), (4, 5), (1, 4))
#let _side = (1, 2, 5)

#let maxcut-instance(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let k = 1.15
    let pos(i) = (_nodes.at(i).at(0) * k, _nodes.at(i).at(1) * k)
    for (a, b) in _edges {
      let cut = _side.contains(a) != _side.contains(b)
      line(pos(a), pos(b), stroke: if cut { 2pt + p.accent } else { (paint: p.muted, thickness: 0.8pt, dash: "dashed") })
    }
    for i in range(_nodes.len()) {
      let hot = _side.contains(i)
      circle(pos(i), radius: 0.3,
        fill: if hot { p.accent } else { p.primary.lighten(85%) },
        stroke: 1.2pt + if hot { p.accent } else { p.primary })
      content(pos(i), text(fill: if hot { white } else { p.text })[$v_#(i + 1)$])
    }
  })
}
