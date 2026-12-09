#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Redrawn from the Wikipedia "Maximum cut" example: filled nodes S, hollow nodes V \ S;
// 5 of 6 edges are cut, which is optimal because the triangle leaves one edge uncut.
#let _nodes = ((0, 1), (1.5, 2), (3.5, 2), (1.5, 0), (3.5, 0))
#let _edges = ((0, 1), (0, 3), (1, 3), (1, 2), (2, 4), (3, 4))
#let _side = (0, 2, 3)
// dashed boundary: around the top node, out between the right pair, down between the bottom pair
#let _boundary = ((0.7, 1.6), (1.0, 2.7), (2.45, 2.6), (2.6, 1.3), (4.5, 1.0))
#let _boundary2 = ((0.7, 1.6), (1.5, 1.0), (2.5, 0.2), (2.8, -0.75))

#let maxcut-instance(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let k = 0.95
    let pos(i) = (_nodes.at(i).at(0) * k, _nodes.at(i).at(1) * k)
    let scaled(pts) = pts.map(((x, y)) => (x * k, y * k))
    for (a, b) in _edges {
      let cut = _side.contains(a) != _side.contains(b)
      line(pos(a), pos(b), stroke: if cut { 2pt + p.accent } else { 1pt + p.text })
    }
    let dashed = (paint: p.text, thickness: 1.6pt, dash: "dashed")
    catmull(..scaled(_boundary), stroke: dashed)
    catmull(..scaled(_boundary2), stroke: dashed)
    for i in range(_nodes.len()) {
      let filled = _side.contains(i)
      circle(pos(i), radius: 0.26, fill: if filled { p.primary } else { white }, stroke: 1.2pt + p.primary)
    }
  })
}
