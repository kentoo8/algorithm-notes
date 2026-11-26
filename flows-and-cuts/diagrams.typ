// 座標は各図の左上からの pt。数式と文字は本文と同じ書体で組む。
#let ink = "#263444"
#let blue = "#175CD3"
#let muted-edge = "#808080"
#let left-fill = "#DCEAFF"
#let right-fill = "#F7EFD9"

// 始点・終点の字形は保ち、図中でわずかに太くする。
#let terminal-name(body) = text(stroke: 0.18pt + rgb(ink), body)

#let label(x, y, body, size: 10pt, anchor: center, width: 180pt) = place(top + left,
  dx: x * 1pt - if anchor == center { width / 2 } else { 0pt }, dy: (y - 8) * 1pt,
  box(width: width, height: 16pt, align(anchor + horizon, text(size: size, body))),
)

// 「カットとカットセット」と同じ縦横同寸の塗り矢尻を、
// 元図の掲載縮尺に合わせて辺の中点に置く。
#let arrow-path(path, color: ink, weight: 1.2, dashed: false, at-end: false) = {
  let dash = if dashed { " stroke-dasharray='4 3'" } else { "" }
  let marker = if color == blue { "blue" } else if color == muted-edge { "muted" } else { "ink" }
  let position = if at-end { "end" } else { "mid" }
  "<path d='" + path + "' fill='none' stroke='" + color + "' stroke-width='" + str(weight) + "'" + dash + " marker-" + position + "='url(#" + marker + ")'/>"
}

#let edge-arrow(x1, y1, x2, y2, color: ink, weight: 1.2, dashed: false, at-end: false) = {
  let point(x, y) = str(x) + "," + str(y)
  let path = "M" + point(x1, y1) + " L" + point((x1 + x2) / 2, (y1 + y2) / 2) + " L" + point(x2, y2)
  arrow-path(path, color: color, weight: weight, dashed: dashed, at-end: at-end)
}
#let region(x, y, w, h, fill) = "<rect x='" + str(x) + "' y='" + str(y) + "' width='" + str(w) + "' height='" + str(h) + "' rx='8' fill='" + fill + "' stroke='#7E8792'/>"
#let dot(x, y, r: 9, fill: "white", outside: false, outline: ink) = "<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(r) + "' fill='" + fill + "' stroke='" + outline + "' " + (if outside { "stroke-dasharray='3 1.8'" } else { "" }) + "/>"

#let markers = "<defs>" + (("ink", ink), ("blue", blue), ("muted", muted-edge)).map(((name, color)) =>
  "<marker id='" + name + "' viewBox='0 0 8 8' refX='4' refY='4' markerUnits='userSpaceOnUse' markerWidth='8' markerHeight='8' orient='auto'><path d='M0,0 L8,4 L0,8 Z' fill='" + color + "'/></marker>"
).join() + "</defs>"

#let drawing(w, h, svg, labels, alt: "") = align(center, box(width: w * 1pt, height: h * 1pt)[
  #place(top + left, image(bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>" + markers + svg + "</svg>"), width: 100%, alt: alt))
  #labels
])

#let flow-gauge(x, y, flow, capacity, centered: true, divider: false, previous: none) = {
  let unit = 6
  let start = if centered { x - unit * capacity / 2 } else { x }
  let cells = range(capacity).map(index => {
    let changed = previous != none and (index < flow) != (index < previous)
    let fill = if changed { "#F5A6C5" } else if index < flow { "#78AAE5" } else { "white" }
    let left = start + unit * index
    let cell = "<rect x='" + str(left) + "' y='" + str(y - unit / 2) + "' width='" + str(unit) + "' height='" + str(unit) + "' fill='" + fill + "' stroke='" + ink + "' stroke-width='0.55'/>"
    if changed {
      let horizontal = "M" + str(left + 1.2) + "," + str(y) + " h3.6"
      let vertical = if index < flow { " M" + str(left + 3) + "," + str(y - 1.6) + " v3.2" } else { "" }
      cell + "<path d='" + horizontal + vertical + "' stroke='" + ink + "' stroke-width='0.75'/>"
    } else { cell }
  }).join()
  if divider {
    let split = str(start + unit * flow)
    cells + "<line x1='" + split + "' x2='" + split + "' y1='" + str(y - 3.5) + "' y2='" + str(y + 3.5) + "' stroke='" + ink + "' stroke-width='1.25'/>"
  } else {
    cells
  }
}

#let flow-label(flow, capacity, emphasize: false) = {
  let amount = str(flow)
  let unused = str(capacity - flow)
  [#if emphasize { strong(amount) } else { amount } | #unused]
}

#let change-cell(increase: true) = {
  let (flow, previous) = if increase { (1, 0) } else { (0, 1) }
  let cell = flow-gauge(3.5, 3.5, flow, 1, previous: previous)
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 7 7'>" + cell + "</svg>"
  box(baseline: 1pt, image(bytes(svg), width: 11pt,
    alt: if increase { "＋入りのピンクのマス" } else { "−入りのピンクのマス" }))
}

#let adjustment-arrow = drawing(32, 105,
  "<path d='M4,53 H20 V49 L28,56 L20,63 V59 H4 Z' fill='" + ink + "'/>",
  [],
  alt: "左のフローから右のフローへの変更")

#let mixed-adjustment = {
  let vertices = (terminal-name($s$), $a$, $b$, $c$, $d$, terminal-name($t$))
  let shapes = ""
  let labels = []
  for (i, name) in vertices.enumerate() {
    let x = 25 + 70 * i
    shapes += dot(x, 42)
    labels += label(x, 42, name)
  }
  for (i, increase) in (true, false, false, true, true).enumerate() {
    let left = 25 + 70 * i
    let (from, to) = if increase { (left + 9, left + 61) } else { (left + 61, left + 9) }
    shapes += edge-arrow(from, 42, to, 42, color: blue, weight: 2.4, dashed: not increase)
    labels += label(left + 35, 22, change-cell(increase: increase))
  }
  drawing(400, 56, shapes, labels,
    alt: "左から s、a、b、c、d、t。元の辺の向きは右、左、左、右、右。流量は順に増加、減少、減少、増加、増加します。")
}

#let gauge-movement = drawing(320, 96,
  "<g transform='translate(100,12) scale(3)'>" + flow-gauge(15,8,3,5,divider: true) + "</g>"
    + "<path d='M154,45 V61' stroke='" + ink + "' stroke-width='0.65'/>"
    + edge-arrow(150,61,140,61,at-end: true, dashed: true)
    + edge-arrow(158,61,168,61,at-end: true, color: blue),
  label(127,15,[流量]) + label(172,15,[空き容量])
    + label(104,84,[左へ：流量を減らす])
    + label(204,84,[右へ：流量を増やす]),
  alt: "水量ゲージには、仕切りの左に流量3マス、右に空き容量2マスがあります。左右の矢印は仕切りを1マス動かす操作を示します。左へ動かすと流量が1減り、右へ動かすと1増えます。")

#let network(
  flow: none, side: none, title: none, highlight-source: false,
  empty-gauges: false, previous: none, crossing-flow: false,
  alt: "同じ配置の頂点 s、a、b、t を結ぶ5本の有向辺",
) = {
  let nodes = ((20, 56, terminal-name($s$)), (97, 20, $a$), (97, 92, $b$), (174, 56, terminal-name($t$)))
  let edges = ((0,1,5,58.5,26), (0,2,3,58.5,86), (1,3,3,135.5,26), (2,3,4,135.5,86), (1,2,2,105,56))
  let shapes = ""
  let labels = []
  for (index, (i, j, capacity, lx, ly)) in edges.enumerate() {
    let (x1, y1, _) = nodes.at(i)
    let (x2, y2, _) = nodes.at(j)
    let length = calc.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1))
    let ox = 9 * (x2 - x1) / length
    let oy = 9 * (y2 - y1) / length
    let outgoing = side != none and i in side and j not in side
    let incoming = side != none and i not in side and j in side
    let internal = crossing-flow and not (outgoing or incoming)
    let amount = if flow == none { 0 } else { flow.at(index) }
    let before = if previous == none { amount } else { previous.at(index) }
    let highlighted = amount != before or outgoing or (highlight-source and i == 0)
    shapes += edge-arrow(x1 + ox, y1 + oy, x2 - ox, y2 - oy,
      color: if internal { muted-edge } else if highlighted { blue } else { ink },
      weight: if highlighted or (crossing-flow and incoming) { 2.4 } else if side == none and flow == none {
        0.7 + 0.3 * capacity
      } else { 1.1 },
      dashed: amount < before or incoming,
    )
    let vertical = x1 == x2
    let has-gauge = not crossing-flow and (flow != none or empty-gauges)
    let label-y = if not has-gauge { ly } else if vertical {
      ly - 11
    } else if ly < 56 { ly - 12 } else { ly }
    if has-gauge {
      shapes += flow-gauge(lx,label-y + 11,amount,capacity,
        centered: not vertical, divider: flow != none, previous: before)
    }
    if not internal {
      let value = if crossing-flow { str(amount) } else if flow == none { str(capacity) } else {
        flow-label(flow.at(index),capacity,emphasize: highlight-source and i == 0)
      }
      labels += label(lx, label-y, value, size: 9pt, anchor: if vertical { left } else { center })
    }
  }
  for (i, (x,y,name)) in nodes.enumerate() {
    let fill = if side == none { "white" } else if i in side { left-fill } else { right-fill }
    shapes += dot(x, y, fill: fill, outside: side != none and i not in side)
    labels += label(x, y, name)
  }
  if title != none { labels += label(97, 111, title) }
  drawing(194, if title == none { 105 } else { 121 }, shapes, labels, alt: alt)
}

#let boundary(amounts: none, result: none, reverse: false) = {
  let left-center = 96
  let right-center = 294
  let shapes = region(8, 3, 176, 125, left-fill) + region(206, 3, 176, 125, right-fill)
  let heading(symbol, detail) = [
    #text(size: 13pt, symbol)#if reverse { [#h(5pt)#detail] }
  ]
  let labels = (
    label(left-center, 22, heading($S$, [到達可能]))
    + label(right-center, 22, heading($V backslash S$, [到達不能]))
  )
  if reverse {
    shapes += dot(52, 76) + dot(338, 76) + edge-arrow(294, 76, 96, 76, dashed: true)
    labels += (
      label(52, 76, terminal-name($s$)) + label(338, 76, terminal-name($t$))
      + label(right-center, 57, [内向きの残余容量は正でもよい], size: 9pt)
      + label(left-center, 103, [外向きの残余容量はすべて $0$], size: 9pt)
    )
  } else {
    let (out, incoming) = if amounts == none { ([], []) } else {
      amounts.map(value => [#h(5pt)#value])
    }
    shapes += (
      edge-arrow(left-center, 68, right-center, 68, color: blue, weight: 1.7)
      + edge-arrow(right-center, 89, left-center, 89, dashed: true)
    )
    labels += (
      label(left-center, 53, [$delta^+(S)$ #h(5pt) 出る辺#out])
      + label(right-center, 104, [$delta^-(S)$ #h(5pt) 入る辺#incoming])
    )
  }
  if result != none { labels += label(195, 151, result) }
  drawing(390, if result == none { 135 } else { 163 }, shapes, labels,
    alt: if reverse { "正の残余容量を持つ辺で始点から到達できる集合 S では、外向きの残余容量はすべて0です。" } else { "実線は S から外向き、破線は S への内向きです。" })
}
#let reachable = boundary(reverse: true)

#let cut-definition-example = drawing(370, 157,
  region(6, 3, 160, 126, left-fill) + region(204, 3, 160, 126, right-fill)
    + edge-arrow(95, 49, 275, 49, color: blue)
    + edge-arrow(95, 109, 275, 109, color: blue)
    + edge-arrow(275.4, 51.6, 94.6, 106.4, color: muted-edge, dashed: true)
    + edge-arrow(86, 58, 86, 100, color: muted-edge)
    + edge-arrow(284, 58, 284, 100, color: muted-edge)
    + dot(86, 49) + dot(86, 109) + dot(284, 49) + dot(284, 109)
    + edge-arrow(64, 146, 90, 146, color: blue),
  label(86, 19, $S = {s,b}$) + label(284, 19, $V backslash S = {a,t}$)
    + label(86, 49, terminal-name($s$)) + label(86, 109, $b$)
    + label(284, 49, $a$) + label(284, 109, terminal-name($t$))
    + label(185, 38, $5$) + label(185, 98, $4$)
    + label(97, 146, [カットセット $delta^+(S)$], anchor: left)
    + label(253, 146, $C(S) = 5 + 4 = 9$),
  alt: "左のカット S には s と b、右の補集合には a と t が入ります。左から右へ出る s から a（容量5）と b から t（容量4）の辺がカットセットで、カット容量は9です。")

#let conservation = {
  let outgoing-label-x = 257
  drawing(300, 115,
    edge-arrow(25,18,139.5,36) + edge-arrow(25,60,139.5,42)
      + edge-arrow(160.5,36,275,10) + edge-arrow(161,39,275,39)
      + edge-arrow(160.5,42,275,68) + dot(150,39,r: 11),
    label(150,39,$v$) + label(69,17,$4$) + label(69,44,$5$)
      + label(outgoing-label-x, 5, $1$) + label(outgoing-label-x, 31, $2$)
      + label(outgoing-label-x, 56, $6$)
      + label(150,102,$4+5=1+2+6$),
    alt: "頂点 v に 2 本の辺から 4 と 5 が入り、3 本の辺に 1、2、6 が出ます。流入も流出も合計は 9 です。")
}

#let residual-capacity-gauge = drawing(285, 47,
  "<rect x='90' y='6' width='56' height='11' fill='" + left-fill + "' stroke='" + ink + "'/>"
    + "<rect x='146' y='6' width='49' height='11' fill='white' stroke='" + ink + "'/>"
    + "<path d='M146,4 V27' fill='none' stroke='" + ink + "' stroke-width='1.4'/>"
    + edge-arrow(141,27,95,27,at-end: true,dashed: true)
    + edge-arrow(151,27,190,27,at-end: true,color: blue),
  label(91,40,[左への余裕 $f(e)$], size: 9pt)
    + label(201,40,[右への余裕 $c(e)-f(e)$], size: 9pt),
  alt: "水量ゲージの仕切りを左へ動かせる余裕は流量 f(e)、右へ動かせる余裕は空き容量 c(e)−f(e) です。")

#let residual = {
  let capacity = 5
  let flow = 3
  let remaining = capacity - flow
  let offset = 7
  let inset = calc.sqrt(9 * 9 - offset * offset)
  let forward = edge-arrow(216 + inset, 64 - offset, 321 - inset, 64 - offset, color: blue)
  let backward = edge-arrow(321 - inset, 64 + offset, 216 + inset, 64 + offset, dashed: true)
  drawing(350, 115,
    edge-arrow(38,64,125,64) + dot(29,64) + dot(134,64)
    + forward + backward
    + dot(216,64) + dot(321,64)
    + flow-gauge(82,38,flow,capacity,divider: true)
    + "<path d='M85,42 V51' stroke='" + ink + "' stroke-width='0.65'/>"
    + "<path d='M82,51 H67' stroke='" + ink + "' stroke-dasharray='3 2'/>"
    + "<path d='M70,48 L67,51 L70,54' fill='none' stroke='" + ink + "'/>"
    + "<path d='M88,51 H97 M94,48 L97,51 L94,54' fill='none' stroke='" + blue + "'/>"
    + flow-gauge(269,38,0,remaining)
    + flow-gauge(269,105,flow,flow),
    label(82,9,[元の辺]) + label(269,9,[残余辺])
    + label(29,64,$u$) + label(134,64,$v$)
    + label(216,64,$u$) + label(321,64,$v$)
    + label(82,26,$f(e) "|" (c(e)-f(e)) = #flow "|" #remaining$)
    + label(269,26,$c(e)-f(e)=#remaining$)
    + label(269,92,$f(e)=#flow$),
    alt: "元の辺のゲージの仕切りから左右に矢印が伸びます。右へ動かせる2マスが順方向、左へ動かせる3マスが逆方向の残余容量です。")
}

#let residual-diagram(path-only: false, updates: 0) = {
  let first-path = ((0,1), (1,3))
  let second-forward = ((0,1), (2,3))
  let second-reverse = (2,1)
  let updated = updates > 0
  let nodes = (
    (28,102,terminal-name($s$)), (210,44,$a$),
    (210,160,$b$), (392,102,terminal-name($t$)),
  )
  let panel-gap = 200
  // 曲げる向きは元の辺を基準にし、戻り辺は曲線の向きだけ反転する。
  let lane(i, j, bend, offset: 0, reverse: false, dashed: none, color: ink, weight: 1.2) = {
    let (x1,y1,_) = nodes.at(i)
    let (x2,y2,_) = nodes.at(j)
    let dx = x2 - x1
    let dy = y2 - y1
    let length = calc.sqrt(dx * dx + dy * dy)
    let mx = (x1 + x2) / 2 - bend * dy / length
    let my = (y1 + y2) / 2 + bend * dx / length
    let trim(x, y) = {
      let distance = calc.sqrt((mx - x) * (mx - x) + (my - y) * (my - y))
      (x + 9 * (mx - x) / distance, y + 9 * (my - y) / distance)
    }
    let (ax, ay) = trim(x1, y1)
    let (bx, by) = trim(x2, y2)
    let point(x, y) = str(x) + "," + str(y + offset)
    let points = (
      point(ax, ay), point(mx - dx / 4, my - dy / 4), point(mx, my),
      point(mx + dx / 4, my + dy / 4), point(bx, by),
    )
    let (start, c1, middle, c2, end) = if reverse { points.rev() } else { points }
    arrow-path("M" + start + " Q" + c1 + " " + middle + " Q" + c2 + " " + end,
      color: color, weight: weight, dashed: if dashed == none { reverse } else { dashed },
    )
  }
  let edges = (
    // 始点、終点、流量、容量、ラベル位置、残余辺2本の曲がりとラベル位置。
    (0,1,3,5,0,(119,48),-18,-5,(119,243),(119,278)),
    (0,2,2,3,0,(119,144),18,5,(119,359),(119,326)),
    (1,3,2,3,0,(301,48),-18,-5,(301,243),(301,278)),
    (2,3,3,4,0,(301,144),18,5,(301,359),(301,326)),
    (1,2,2,3,20,(168,91),42,17,(159,302),(184,302)),
    (2,1,1,4,20,(252,91),42,17,(261,302),(236,302)),
  )
  let residual-offset = if path-only { 0 } else { panel-gap }
  let shapes = ""
  let labels = if path-only { [] } else { (
    label(28,14,if updated { [*更新後のフロー*（流量｜空き容量）] } else { [*元のグラフ*（流量｜空き容量）] }, anchor: left)
    + label(28,213,if updated { [*更新後の残余グラフ*] } else { [*残余グラフ*] }, anchor: left)
  ) }
  for (i,j,initial,capacity,bend,(x,y),forward,backward,(fx,fy),(bx,by)) in edges {
    let on-first-path = (i,j) in first-path
    let previous = if updates == 2 and on-first-path { initial + 1 } else { initial }
    let change = if updates == 1 and on-first-path or updates == 2 and (i,j) in second-forward {
      1
    } else if updates == 2 and (i,j) == second-reverse {
      -1
    } else {
      0
    }
    let flow = previous + change
    if not path-only {
      shapes += lane(i,j,bend,color: if change != 0 { blue } else { ink },weight: if change != 0 { 2.4 } else { 1.2 },dashed: change < 0)
      shapes += flow-gauge(x,y + 12,flow,capacity,divider: true,previous: previous)
      labels += label(x,y,flow-label(flow,capacity))
    }
    let selected-forward = path-only and if updated { (i,j) in second-forward } else { on-first-path }
    let selected-backward = path-only and updated and (i,j) == second-reverse
    let forward-color = if path-only and not selected-forward { muted-edge } else { blue }
    let backward-color = if selected-backward { blue } else if path-only { muted-edge } else { ink }
    shapes += lane(i,j,forward,offset: residual-offset,color: forward-color,weight: if selected-forward { 2.4 } else { 1.2 })
    shapes += lane(i,j,backward,offset: residual-offset,reverse: true,color: backward-color,weight: if selected-backward { 2.4 } else { 1.2 })
    let forward-value = str(capacity - flow)
    let backward-value = str(flow)
    if path-only {
      labels += label(fx,fy - panel-gap,text(fill: rgb(if selected-forward { blue } else { "595959" }), weight: if selected-forward { "bold" } else { "regular" }, forward-value))
      labels += label(bx,by - panel-gap,text(fill: rgb(if selected-backward { blue } else { "595959" }), weight: if selected-backward { "bold" } else { "regular" }, backward-value))
    } else {
      labels += label(fx,fy,forward-value) + label(bx,by,backward-value)
    }
  }
  for (i, (x,y,name)) in nodes.enumerate() {
    let muted = path-only and not updated and i == 2
    for baseline in if path-only { (y,) } else { (y,y + panel-gap) } {
      shapes += dot(x,baseline,outline: if muted { muted-edge } else { ink })
      labels += label(x,baseline,if muted { text(fill: rgb("595959"), name) } else { name })
    }
  }
  drawing(420, if path-only { 175 } else { 375 }, shapes, labels,
    alt: if path-only and updated {
      "2回目の増加路は s、a、b、t を通ります。残余容量はすべて1です。中央の a から b は、元の辺 b から a の流量を取り消す逆方向残余辺です。両端は太い実線、中央は太い破線です。"
    } else if path-only {
      "前の図と同じ配置の残余グラフです。増加路 s、a、t の2本の辺が太線で、残余容量は順に2、1です。ほかの辺は灰色です。"
    } else if updates == 2 {
      "上段は2回目の更新後のフロー、下段は残余グラフです。s から a と b から t の流量を1ずつ増やし、b から a の流量を1減らしました。たどった3本の残余容量はいずれも0です。"
    } else if updated {
      "上段は更新後のフロー、下段は更新後の残余グラフです。s から a、a から t の流量が1ずつ増え、順方向残余容量はそれぞれ1、0になりました。"
    } else {
      "上段は頂点 s、a、b、t のフローネットワークです。中央の a から b は流量2、容量3で、逆の b から a は流量1、容量4です。下段の残余グラフでは中央に各方向2本の辺があり、実線は流量を増やす辺、破線は流量を取り消す辺です。"
    })
}

#let residual-overview = residual-diagram()
#let augmenting-path = residual-diagram(path-only: true)
#let updated-residual = residual-diagram(updates: 1)
#let second-augmenting-path = residual-diagram(path-only: true, updates: 1)
#let twice-updated-residual = residual-diagram(updates: 2)

#let values = {
  let svg = edge-arrow(128,71,338,71, at-end: true) + "<line x1='133' x2='280' y1='23' y2='23' stroke='#175CD3' stroke-width='3'/>" + "<line x1='280' x2='280' y1='23' y2='71' stroke='#59616D' stroke-dasharray='3 3'/>"
  let labels = label(62,23,[実現できるフローの値]) + label(62,47,[カットの容量])
  for (x, n) in ((133,0),(280,7),(301,8),(322,9)) {
    labels += label(x,83,str(n))
  }
  for x in (133,280) { svg += dot(x,23,r: 3,fill: blue) }
  for x in (280,301,322) { svg += dot(x,47,r: 3,fill: ink) }
  drawing(350,93,svg,labels,alt: "フローの値の区間は 0 から 7、カット容量は 7、8、9。両者が 7 で一致します。")
}

#let roadmap = {
  let shapes = (
    region(7, 30, 194, 47, "#F2F6FC")
    + region(227, 30, 194, 47, "#FCF8EF")
    + region(7, 104, 194, 51, "#F2F6FC")
    + region(227, 104, 194, 51, "#FCF8EF")
    + region(77, 193, 274, 53, left-fill)
    + edge-arrow(104, 78, 104, 99, at-end: true)
    + edge-arrow(324, 78, 324, 99, at-end: true)
    + arrow-path("M104,156 V168 Q104,175 111,175 H147 Q154,175 154,182 V189", at-end: true)
    + arrow-path("M324,156 V168 Q324,175 317,175 H281 Q274,175 274,182 V189", at-end: true)
  )
  let labels = (
    label(104, 14, [*すべてのカットが与える上限*])
    + label(324, 14, [*上限を達成するカット*])
    + label(104, 45, [流量保存則])
    + label(104, 63, [どのカットでも正味流量は同じ], size: 9pt)
    + label(324, 45, [最大フローの残余グラフ])
    + label(324, 63, [始点から終点への増加路がない], size: 9pt)
    + label(104, 120, [弱双対性])
    + label(104, 137, $abs(f) <= C(S)$)
    + label(324, 120, [正の残余容量でたどれる範囲を取る])
    + label(324, 137, $abs(f^ast) = C(S)$)
    + label(214, 209, [*最大フロー・最小カット定理*], size: 11pt)
    + label(214, 228, $max lr(size: #125%, {abs(f) #h(0.42em) mid(|) #h(0.42em) f in cal(F)}) = min lr(size: #125%, {C(S) #h(0.42em) mid(|) #h(0.42em) S in cal(C)})$, size: 11pt, width: 250pt)
  )
  drawing(428, 250, shapes, labels,
    alt: "流量保存則から弱双対性が従い、どのカットの容量もフローの値の上限になります。最大フローでは、始点から正の残余容量で到達できる集合のカット容量がフローの値に一致します。")
}
