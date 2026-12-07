#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Arrows above the comparison table; centers are the x positions (pt) of the
// PN + PG, S2V-DQN and AM columns.
#let method-relation(width: 890pt, centers: (260pt, 510pt, 760pt), palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let (a, b, c) = centers.map(x => x / 1pt)
  let tag(body, color) = box(fill: white, inset: (x: 4pt, y: 1pt), text(fill: color, body))
  cetz.canvas(length: 1pt, {
    import cetz.draw: *
    let arrow(color) = (end: "stealth", fill: color, scale: 0.8)
    // keep the canvas as wide as the table
    line((0, 0), (width / 1pt, 0), stroke: none)

    let improve = 1.4pt + p.primary
    line((a + 12, 0), (a + 12, 18), (b - 18, 18), (b - 18, 0), stroke: improve, mark: arrow(p.primary))
    content(((a + b) / 2, 18), tag([improved by], p.primary))
    line((a - 12, 0), (a - 12, 44), (c + 12, 44), (c + 12, 0), stroke: improve, mark: arrow(p.primary))
    content(((b + c) / 2, 44), tag([improved by], p.primary))

    line((c - 12, 0), (c - 12, 18), (b + 18, 18), (b + 18, 0),
      stroke: (paint: p.accent, thickness: 1.4pt, dash: "dashed"), mark: arrow(p.accent))
    content(((b + c) / 2, 18), tag([compared with (TSP)], p.accent))
  })
}
