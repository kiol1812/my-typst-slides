#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Pointer network (Vinyals et al., 2015), redrawn from Bello et al. (2017), Figure 1.
// Decoder step k points to _order.at(k); cities chosen before step k are masked.
#let _order = (3, 4, 0, 1, 2)

#let pointer-network(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.label)
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let n = _order.len()
    let (bw, bh, step) = (0.85, 1.6, 1.3)
    let enc-x(j) = j * step
    let dec-x(k) = (n + 0.7 + k) * step
    let (in-y, cell-y) = (0, 1.15)
    let top = cell-y + bh
    let level(k) = top + 0.4 + k * 0.45
    let ink = 0.9pt + p.text
    let arrow = (end: "stealth", fill: p.text, scale: 0.6)

    let cell(x, color) = rect((x - bw / 2, cell-y), (x + bw / 2, top),
      fill: color.lighten(70%), stroke: 1.2pt + p.text)
    let input(x, body) = {
      rect((x - bw / 2, in-y), (x + bw / 2, in-y + 0.75),
        fill: p.highlight.lighten(85%), stroke: 1.2pt + p.text)
      content((x, in-y + 0.375), body)
      line((x, in-y + 0.75), (x, cell-y), stroke: ink, mark: arrow)
    }

    for j in range(n) {
      cell(enc-x(j), p.primary)
      input(enc-x(j), $bold(x)_#(j + 1)$)
      if j > 0 { line((enc-x(j - 1) + bw / 2, cell-y + bh / 2), (enc-x(j) - bw / 2, cell-y + bh / 2), stroke: ink, mark: arrow) }
    }
    line((enc-x(n - 1) + bw / 2, cell-y + bh / 2), (dec-x(0) - bw / 2, cell-y + bh / 2), stroke: ink, mark: arrow)
    for k in range(n) {
      cell(dec-x(k), p.accent)
      input(dec-x(k), if k == 0 { $chevron.l g chevron.r$ } else { $bold(x)_#(_order.at(k - 1) + 1)$ })
      if k > 0 { line((dec-x(k - 1) + bw / 2, cell-y + bh / 2), (dec-x(k) - bw / 2, cell-y + bh / 2), stroke: ink, mark: arrow) }
    }

    // Pointer of decoder step k: a line up to level k, then down to every encoder city.
    for k in range(n) {
      let y = level(k)
      line((dec-x(k), top), (dec-x(k), y), (enc-x(0), y), stroke: ink)
      let below = if k == 0 { top } else { level(k - 1) + 0.12 }
      for j in range(n) {
        let x = enc-x(j)
        if _order.at(k) == j {
          line((x, y), (x, below), stroke: 2pt + p.accent, mark: (end: "stealth", fill: p.accent, scale: 0.6))
        } else if _order.slice(0, k).contains(j) {
          line((x, y), (x, y - 0.26), stroke: ink, mark: (end: "|", scale: 0.8))
        } else {
          line((x, y), (x, below), stroke: ink, mark: arrow)
        }
      }
    }
  })
}
