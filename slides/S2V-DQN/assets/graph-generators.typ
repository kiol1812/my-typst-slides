#import "@preview/cetz:0.5.2"
#import "@local/theme-academic:0.2.1": default-palette, academic-sizes

// Small samples of each instance distribution, generated here with a seeded
// Lehmer generator (not drawn by hand); sizes are shrunk for display.

#let _rand(seed, k) = {
  let out = ()
  let s = seed
  for _ in range(k) {
    s = calc.rem(48271 * s, 2147483647)
    out.push(s / 2147483647)
  }
  out
}

#let _er(n, prob, seed) = {
  let r = _rand(seed, n * n)
  let edges = ()
  let k = 0
  for i in range(n) {
    for j in range(i + 1, n) {
      if r.at(k) < prob { edges.push((i, j)) }
      k += 1
    }
  }
  edges
}

// networkx.barabasi_albert_graph: star on m + 1 nodes, then each new node links to
// m distinct targets drawn from the endpoint list (probability proportional to degree).
#let _ba(n, m, seed) = {
  let r = _rand(seed, 40 * n)
  let k = 0
  let edges = range(1, m + 1).map(j => (0, j))
  let ends = edges.flatten()
  for v in range(m + 1, n) {
    let targets = ()
    while targets.len() < m {
      let t = ends.at(calc.floor(r.at(k) * ends.len()))
      k += 1
      if not targets.contains(t) { targets.push(t) }
    }
    for t in targets {
      edges.push((t, v))
      ends += (t, v)
    }
  }
  edges
}

// Pairing model: shuffle d * n half-edges, pair neighbours, retry on loops or multi-edges.
#let _rrg(n, d, seed) = {
  let s = seed
  while true {
    let r = _rand(s, n * d)
    let stubs = range(n * d).map(i => calc.quo(i, d))
    for i in range(stubs.len() - 1, 0, step: -1) {
      let j = calc.floor(r.at(i) * (i + 1))
      let (a, b) = (stubs.at(i), stubs.at(j))
      stubs.at(i) = b
      stubs.at(j) = a
    }
    let edges = range(0, stubs.len(), step: 2).map(i => {
      let (a, b) = (stubs.at(i), stubs.at(i + 1))
      (calc.min(a, b), calc.max(a, b))
    })
    let ok = edges.all(((a, b)) => a != b) and edges.dedup().len() == edges.len()
    if ok { return edges }
    s += 1
  }
}

#let _degrees(n, edges) = {
  let deg = range(n).map(_ => 0)
  for (a, b) in edges {
    deg.at(a) += 1
    deg.at(b) += 1
  }
  deg
}

#let _graph(n, edges, p, r: 1.45, hubs: false) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let pos(i) = {
    let a = 90deg - i * 360deg / n
    (r * calc.cos(a), r * calc.sin(a))
  }
  let deg = _degrees(n, edges)
  let top = calc.max(..deg)
  for (a, b) in edges { line(pos(a), pos(b), stroke: 0.8pt + p.muted) }
  for i in range(n) {
    let rad = if hubs { 0.08 + 0.035 * deg.at(i) } else { 0.13 }
    circle(pos(i), radius: rad,
      fill: p.primary.lighten(85%),
      stroke: 1.2pt + p.primary )
  }
})

#let er-sample(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  _graph(14, _er(14, 0.2, 11), p)
}

#let ba-sample(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  _graph(14, _ba(14, 2, 7), p, hubs: true)
}

#let rrg-sample(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  _graph(14, _rrg(14, 3, 5), p)
}

#let points-sample(palette: (:), sizes: academic-sizes) = {
  let p = default-palette + palette
  set text(size: sizes.small)
  let w = 1.45
  let uni = _rand(3, 40)
  let cl = _rand(17, 60)
  let centers = ((0.5, 2.2), (2.3, 2.0), (1.4, 0.6))
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let frame(ox) = rect((ox, 0), (ox + w * 2, w * 2), stroke: 0.6pt + p.muted)
    frame(0)
    for i in range(20) {
      circle((uni.at(2 * i) * w * 2, uni.at(2 * i + 1) * w * 2), radius: 0.07, fill: p.primary, stroke: none)
    }
    content((w, -0.15), anchor: "north", [uniform])
    let ox = w * 2 + 0.3
    frame(ox)
    for i in range(20) {
      let (cx, cy) = centers.at(calc.rem(i, 3))
      let dx = (cl.at(3 * i) - 0.5) * 0.8
      let dy = (cl.at(3 * i + 1) - 0.5) * 0.8
      circle((ox + cx * w * 2 / 2.9 + dx, cy * w * 2 / 2.9 + dy), radius: 0.07, fill: p.primary, stroke: none)
    }
    content((ox + w, -0.15), anchor: "north", [clustered])
  })
}

// Preview entry for `just fig`.
#let graph-generators(palette: (:), sizes: academic-sizes) = grid(
  columns: 4,
  column-gutter: 12pt,
  er-sample(palette: palette, sizes: sizes),
  ba-sample(palette: palette, sizes: sizes),
  rrg-sample(palette: palette, sizes: sizes),
  points-sample(palette: palette, sizes: sizes),
)
