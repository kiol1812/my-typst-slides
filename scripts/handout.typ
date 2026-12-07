// Speaker handout: slide page on the left, its script on the right.
// Data comes from out/<slide>-handout.json, written by scripts/handout.py.
#let slide = sys.inputs.slide
#let data = json("/out/" + slide + "-handout.json")

#let page-h = 16.5cm
#let margin-y = 0.7cm
#set page(width: 46cm, height: page-h, margin: (x: 0.8cm, y: margin-y))
#set text(font: "Noto Sans CJK TC", size: 12pt, lang: "zh", region: "tw")
#set par(leading: 0.75em, justify: false)
#set list(spacing: 0.75em, indent: 0.2em)

#let ink = rgb("#0E3445")
#let muted = rgb("#7F7F7F")
#let accent = rgb("#F9604D")

#let inline(spans) = for (kind, s) in spans {
  if kind == "strong" { strong(s) }
  else if kind == "code" { raw(s) }
  else if kind == "hint" { text(fill: muted, s) }
  else { s }
}

#let render(b) = {
  if b.kind == "list" { list(..b.items.map(inline)) }
  else if b.kind == "cue" { block(above: 1em, text(fill: accent, inline(b.spans))) }
  else { block(above: 0.8em, below: 0.8em, inline(b.spans)) }
}

#for (i, p) in data.pages.enumerate() {
  let n = i + 1
  grid(
    columns: (26cm, 1fr),
    column-gutter: 0.9cm,
    align: (center + horizon, left + top),
    box(stroke: 0.6pt + muted, image("/out/" + slide + ".pdf", page: n, width: 26cm)),
    layout(avail => {
      // shrink long scripts until the page holds them
      let column(size) = {
        set text(size: size)
        text(size: 10pt, fill: muted)[PDF p. #n]
        v(-0.2em)
        text(size: 16pt, weight: "bold", fill: ink, p.title)
        line(length: 100%, stroke: 0.6pt + muted)
        for b in p.blocks { render(b) }
      }
      let limit = page-h - 2 * margin-y
      let fits = (12pt, 11pt, 10pt, 9.5pt, 9pt).filter(s => measure(block(width: avail.width, column(s))).height <= limit)
      if fits.len() > 0 { column(fits.first()) } else {
        [#metadata(n) <handout-overflow>]
        column(9pt)
      }
    }),
  )
  if n < data.pages.len() { pagebreak() }
}
