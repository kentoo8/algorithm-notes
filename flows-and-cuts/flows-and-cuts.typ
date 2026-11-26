#import "@preview/ctheorems:2.0.0": *
#show: thm-rules.with(qed-symbol: $square$)

#set page(paper: "a4", margin: (x: 30mm, y: 25mm), numbering: "1")
#set text(font: ("Hiragino Sans", "Libertinus Serif"), size: 10.5pt, lang: "ja")
#show regex("[0-9]+"): set text(font: "Arial")
#set par(leading: 0.94em, spacing: 1.4em)
#set heading(numbering: "1.")
#set figure(gap: 12pt)
// 図とキャプションを一組にし、次の本文とは広めに離す。
#show figure: set block(above: 1.75em, below: 2.7em)
#show heading.where(level: 1): it => block(
  width: 100%,
  inset: (bottom: 9pt),
  stroke: (bottom: 0.8pt + rgb("606060")),
  below: 1em,
)[#it]
#show heading.where(level: 2): it => block(
  width: 100%,
  inset: (bottom: 6pt),
  stroke: (bottom: 0.4pt + rgb("B0B0B0")),
  above: 2.2em,
  below: 1.15em,
)[#it]

#show heading.where(level: 3): set block(above: 1.65em, below: 0.85em)
#show heading.where(level: 4): set block(above: 1.5em, below: 0.75em)

#let blue = rgb("175CD3")
#let intuition(body) = block(
  inset: (left: 12pt, top: 7pt, bottom: 9pt),
  stroke: (left: 2pt + blue),
  text(fill: blue)[#body],
)

// 環境全体を囲み、番号と参照は ctheorems に任せる。
#let framed = thm.with(
  base: none,
  numbering: "1",
  fmt: thm-fmt-block.with(
    body-fmt: body => body,
    separator: [#linebreak()],
  ),
  breakable: false,
  stroke: 0.6pt + rgb("9CA3AF"),
  inset: (x: 16pt, y: 14pt),
  above: 16pt,
  below: 16pt,
)
#let definition = framed.with(supplement: "定義", counter: "definition")
#let theorem = framed.with(supplement: "定理", counter: "theorem", fill: rgb("FFFCF3"))
#let remark = framed.with(supplement: "注意", counter: "remark")
#let proof-env = proof.with(
  supplement: "証明",
  title-fmt: strong,
  separator: [．],
  above: 7pt,
  below: 7pt,
)

#let proof(body) = {
  v(10pt)
  line(length: 100%, stroke: 0.4pt + rgb("B0B0B0"))
  v(8pt)
  proof-env(body)
}

#import "diagrams.typ": network, boundary, cut-definition-example, conservation, change-cell, adjustment-arrow, mixed-adjustment, gauge-movement, residual-capacity-gauge, residual, residual-overview, reachable, augmenting-path, updated-residual, second-augmenting-path, twice-updated-residual, values, roadmap
#let proposition = framed.with(supplement: "命題", counter: "proposition")
#let corollary = framed.with(supplement: "系", counter: "corollary")

= 最大フロー・最小カット定理

このノートでは、有向グラフの各辺を、矢印の向きに水が流れる管に見立てます。各辺を通れる量に上限を設け、始点から終点へどれだけ送れるかを考えます。始点と終点を隔てる頂点の分け方を使って、送れる量の最大値を求めます。

== フローネットワーク

どの頂点からどこまで流すかを決め、各辺に流せる量の上限を指定します。

#definition[
有限有向グラフ $G=(V,E)$、異なる2頂点 $s,t in V$、関数 #box[$c:E arrow bb(R)_(>=0)$] の組 $(G,s,t,c)$ を*フローネットワーク*（flow network）と呼びます。$s$ を*始点*（source）、$t$ を*終点*（sink）と呼びます。各辺 $e in E$ に対し、$c(e)$ を辺 $e$ の*容量*（capacity）と呼びます。
]

#intuition[容量 $c(e)$ はパイプの太さに当たります。太いほど多く流せます。]

以下では、次の4頂点の例を使って、どの辺にどれだけ流せるかを考えます。

#figure(
  network(empty-gauges: true),
  caption: [フローネットワークの例],
) <fig-capacities>

#block(breakable: false)[
== フロー

各辺に割り当てる値が満たすべき条件を定めます。その準備として、頂点に入る辺と出る辺を区別します。

=== 出辺境界と入辺境界

頂点集合を出入りする量を数えるために、境界を越える辺を向きで分けます。

#definition[
頂点集合 $S subset.eq V$ に対し、以下を順に $S$ の#box[*出辺境界*（outgoing edge boundary）]と#box[*入辺境界*（incoming edge boundary）]と定めます。
$ delta^+(S) = lr(size: #125%, {(u,v) in E #h(0.42em) mid(|) #h(0.42em) u in S, v in.not S}), $
$ delta^-(S) = lr(size: #125%, {(u,v) in E #h(0.42em) mid(|) #h(0.42em) u in.not S, v in S}). $

1頂点の境界は $delta^+(v) = delta^+({v})$、$delta^-(v) = delta^-({v})$ と略記します。
]

#figure(boundary(), caption: [出辺境界と入辺境界])
]

=== フローの定義と例

#definition[
フローネットワーク $(G,s,t,c)$ において、次の2条件を満たす写像 #box[$f:E arrow bb(R)_(>=0)$] を#box[*フロー*（flow）]と定義します。

+ *容量制約*（capacity constraint）
  $ 0 <= f(e) <= c(e) quad (e in E) $
+ *流量保存則*（flow conservation）
  $ sum_(e in delta^-(v)) f(e) = sum_(e in delta^+(v)) f(e) quad (v in V backslash {s,t}) $

各辺 $e$ に対して、$f(e)$ を辺 $e$ の*流量*（flow on an edge）と呼びます。
]

#block(breakable: false)[
#intuition[パイプには、その太さで決まる量まで流せます。

途中の頂点では、入る流量の合計と出る流量の合計が釣り合います。]

#figure(conservation, caption: [流量保存の例])
]
#remark[閉路に沿う流れや、始点への流入、終点からの流出も定義上は許されます。]

#let first-flow = (3, 2, 1, 4, 2)

#block(breakable: false)[
@fig-capacities のフローネットワークで、容量を固定したまま流し方を変えた2つの例を比べます。

辺 $e$ の*空き容量*（unused capacity）を $c(e)-f(e)$ と定めます。

#figure(grid(columns: (1fr,1fr), gutter: 14pt,
  network(flow: first-flow, title: [例1]),
  network(flow: (4,3,3,4,1), title: [例2]),
), caption: [2つのフロー（流量｜空き容量）]) <fig-flows>
]

#block(sticky: true)[
== フローの値と最大フロー

流し方を比べるために、始点に接する辺の流量を1つの値にまとめます。
]

#definition[
フロー $f$ に対し、
$ abs(f) = sum_(e in delta^+(s)) f(e) - sum_(e in delta^-(s)) f(e) $
を*フローの値*（value of a flow）と呼びます。
]

#intuition[この差は、始点 $s$ から出ていく量から、始点に入ってくる量を引いたものです。]

#block(breakable: false)[
@fig-flows の2例では、始点に入る辺がありません。下の図で太線にした、始点から出る辺の流量を足します。

#figure(grid(columns: (1fr,1fr), gutter: 14pt,
  network(flow: first-flow, title: [例1　$3+2=5$], highlight-source: true),
  network(flow: (4,3,3,4,1), title: [例2　$4+3=7$], highlight-source: true),
), caption: [始点での流量の合計（流量｜空き容量）])
]

始点に流入する辺もある場合は、その流量を差し引きます。流入が流出を上回ると値は負になります。

#proposition(name: [終点の流量による表示])[
始点で定めたフローの値は、終点に接する辺の流量からも求められます。
$ abs(f) = sum_(e in delta^-(t)) f(e) - sum_(e in delta^+(t)) f(e). $
]

後で示す @prop-crossing に $S=V backslash {t}$ を代入すると、この式が得られます。

#definition[
フロー全体の集合を $cal(F)$ とします。$f^ast in cal(F)$ が
$ abs(f^ast)=max lr(size: #125%, {abs(f) #h(0.42em) mid(|) #h(0.42em) f in cal(F)}) $
を満たすとき、$f^ast$ を*最大フロー*（maximum flow）と呼びます。
] <def-max>

最大フローは一般に複数あり得ます。その値はどの最大フローでも共通です。

*最大フローの存在*　辺の流量を座標とする有限次元空間 $bb(R)^E$ に、通常の#box[ユークリッド位相]を入れます。

$cal(F)$ はすべての辺の流量が $0$ のフローを含みます。各座標は $0 <= f(e) <= c(e)$ を満たすので、$cal(F)$ は有界です。容量制約では各座標が閉区間に属し、流量保存則では流入と流出の差が $0$ です。これらの条件は連続関数による閉集合の逆像で表せるので、$cal(F)$ は閉です。

有限次元のユークリッド空間では、閉かつ有界な集合はコンパクトです。また、空でないコンパクト集合上の実数値連続関数は最大値を取ります。関数 $f mapsto abs(f)$ は辺の流量の線形結合なので連続です。したがって、この関数は $cal(F)$ 上で最大値を取ります。

#block(sticky: true)[
== カットとその容量

始点と終点を別々の側に分けると、送れる量は始点側から出る辺の容量で制限されます。この分け方をカットとして定めます。
]

#block(breakable: false)[
#definition[
始点 $s$ を含み、終点 $t$ を含まない頂点集合 $S subset.eq V$ を*カット*（cut）と呼びます。#linebreak()
残りの頂点は $V backslash S$ に入ります。

$S$ から外へ出る辺の集合 $delta^+(S) subset.eq E$ を、$S$ の*カットセット*（cutset）と呼びます。

カットセットの辺の容量の和を、*カットの容量*（cut capacity）$C(S)$ とします。
$ C(S) = sum_(e in delta^+(S)) c(e). $
]

#cut-definition-example
]

#block(sticky: true)[
@fig-capacities のグラフで、$a$ と $b$ をどちら側に置くかによってカット容量が変わります。4通りの分け方を比べます。破線の円は $S$ の外の頂点、太線は容量に数える辺です。
]

#figure(grid(columns: (1fr,1fr), column-gutter: 12pt, row-gutter: 20pt,
  network(side: (0,), title: [$S = {s}$　$C(S) = 5 + 3 = 8$]),
  network(side: (0,1), title: [$S = {s,a}$　$C(S) = 3 + 3 + 2 = 8$]),
  network(side: (0,2), title: [$S = {s,b}$　$C(S) = 5 + 4 = 9$]),
  network(side: (0,1,2), title: [$S = {s,a,b}$　$C(S) = 3 + 4 = 7$]),
), caption: [カット容量の比較])

#definition[
カット全体を $cal(C) = lr(size: #125%, {S subset.eq V #h(0.42em) mid(|) #h(0.42em) s in S, t in.not S})$ とします。
$ C(S^ast)=min lr(size: #125%, {C(S) #h(0.42em) mid(|) #h(0.42em) S in cal(C)}) $
を満たす $S^ast in cal(C)$ を*最小カット*（minimum cut）と呼びます。
]

カットは有限個で、少なくとも $S={s}$ があるため、最小カットは存在します。

最小カットは複数あり得ますが、容量の最小値は共通です。上の例で最小なのは $S={s,a,b}$ のみで、容量は $7$ です。

#block(sticky: true)[
== フローの値とカット容量の関係

カット容量が上限になる理由を、境界を横切る辺の流量から示します。
]

#block(sticky: true)[@fig-flows の例1で $S={s,b}$ を選びます。太い実線は $S$ から出る辺、破線は $S$ に入る辺で、数値は各辺の流量です。]

#figure(grid(
  columns: (auto, auto), column-gutter: 26pt, align: center + horizon,
  scale(120%, reflow: true, network(
    flow: first-flow, side: (0,2), crossing-flow: true,
    alt: "カット S は s と b からなります。s から a へ3、b から t へ4出ていき、a から b へ2入ってきます。",
  )),
  [$underbrace(3+4, "出る流量") - underbrace(2, "入る流量") = 5 = abs(f)$],
), caption: [カット $S={s,b}$ を横切る流量])

#proposition(name: [カットを横切る正味の流量])[
任意のフロー $f$ と任意のカット $S$ について
$ abs(f)=sum_(e in delta^+(S)) f(e)-sum_(e in delta^-(S)) f(e) $
が成り立ちます。
] <prop-crossing>

#proof[
各頂点 $v$ の*正味流出量*（net outflow）$D_f(v)$#footnote[記号 $D_f(v)$ はこの証明でのみ使います。] を次の式で定めます。
$ D_f(v) = sum_(e in delta^+(v))f(e)-sum_(e in delta^-(v))f(e). $
これをカット $S$ の頂点について足します。流量保存則より $s,t$ 以外では $D_f(v)=0$ で、$S$ には $s$ が入り $t$ は入らないので、$sum_(v in S)D_f(v)=D_f(s)=abs(f)$ です。

#block(breakable: false)[
一方、$S$ の内部の辺は出発頂点で正に、到着頂点で負に数えられ、寄与が相殺します。境界を越える辺の寄与が残ります。
$ sum_(v in S)D_f(v)=sum_(e in delta^+(S))f(e)-sum_(e in delta^-(S))f(e). #qedhere $
]
]

#intuition[領域内の頂点の正味流出量を足すと、境界を横切る分だけが残ります。]

#proposition(name: [弱双対性（weak duality）])[
任意のフロー $f$ と任意のカット $S$ について $abs(f)<=C(S)$ が成り立ちます。
] <prop-weak>

#proof[
@prop-crossing にフローの非負性と容量制約を適用すると
$ abs(f) = sum_(e in delta^+(S)) f(e)-sum_(e in delta^-(S)) f(e)
  <= sum_(e in delta^+(S)) f(e)
  <= sum_(e in delta^+(S)) c(e) = C(S) $
となります。
]

したがって、最大フローの値も最小カットの容量以下です。

== 最大フロー・最小カット定理

最小カットの容量が与える上限は、どのネットワークでも達成できます。

#theorem[
任意のフローネットワークに対して
$ max lr(size: #125%, {abs(f) #h(0.42em) mid(|) #h(0.42em) f in cal(F)})=min lr(size: #125%, {C(S) #h(0.42em) mid(|) #h(0.42em) S in cal(C)}) $
が成り立ちます。
] <thm-max>

@fig-flows の例2で各辺の流量を同じ割合で縮めれば、値は $0$ から $7$ まで取れます。弱双対性により、最小カットの容量 $7$ が上限です。

#figure(values, caption: [フローの値とカット容量])

#block(sticky: true)[
=== 等号が成り立つ条件

定理の証明では、カット容量がフローの値と等しくなる場合を使います。そこで、境界の各辺が満たす条件に言い換えます。
]

#proposition(name: [フローの値とカット容量の一致条件])[
フロー $f$ とカット $S$ について、等式 $abs(f)=C(S)$ が成り立つことは、次の2条件をともに満たすことと同値です。

+ $f(e)=c(e)$　（すべての $e in delta^+(S)$）
+ $f(e)=0$　（すべての $e in delta^-(S)$）
] <prop-equal>

#block(breakable: false)[
#proof[
@prop-crossing より
$ C(S)-abs(f)=sum_(e in delta^+(S))(c(e)-f(e))+sum_(e in delta^-(S))f(e). $
右辺の各項は非負です。したがって、左辺が $0$ になることと、すべての項が $0$ になることは同値です。
]
]

#figure(boundary(amounts: ([$f(e)=c(e)$], [$f(e)=0$]), result: [$abs(f)=C(S)$]),
  caption: [等号成立時の境界])

この条件を満たす $f,S$ では $abs(f)=C(S)$ です。弱双対性から、どのフローの値も $C(S)$ 以下で、どのカットの容量も $abs(f)$ 以上です。よって $f$ は最大フロー、$S$ は最小カットです。

#let adjustment(after, caption) = figure(grid(
  columns: (194pt, 1fr, 194pt),
  network(flow: first-flow),
  adjustment-arrow,
  network(flow: after, previous: first-flow),
), caption: caption)

#block(breakable: false)[
== 残余グラフによる証明

最大フローから、容量がそのフローの値に等しいカットを構成します。その手掛かりは、各辺で流量をどの向きに変えられるかです。

=== 水量ゲージで考えるフローの増やし方

各辺のマスの列を、水量ゲージとして読みます。マス1つは流量1に当たり、仕切りの左が流量、右が空き容量です。仕切りを右へ動かすと流量が増え、左へ動かすと減ります。仕切りはマスの途中にも置けます。たとえば、右へ半マス動かすと流量は $0.5$ 増えます。

#figure(gauge-movement, caption: [水量ゲージの操作])

@fig-flows の例1から、フローの値を増やす方法を2つ比べます。矢印の右側では、太い実線は流量を増やした辺、太い破線は減らした辺です。

#change-cell() は流量を1増やした分、#change-cell(increase: false) は1減らした分です。

==== 仕切りを右へ動かす

$s arrow a arrow t$ の各辺には空き容量が2あります。両方の仕切りを右へ2マス動かすと、頂点 $a$ の流入と流出が2ずつ増えて釣り合い、フローの値は5から7に増えます。

#adjustment((5, 2, 3, 4, 2), [流量を増やす調整（流量｜空き容量）])
]

#block(breakable: false)[
==== 仕切りを右へ動かす辺と左へ動かす辺を組み合わせる

今度は #box[$s arrow b arrow a arrow t$] とたどります。$b$ から $a$ へ進むときは、元の辺 $a arrow b$ の流量を減らします。各仕切りを動かせる余裕を経路順に比べます。

- $s arrow b$ は右へ最大1マス（空き容量1）。
- $a arrow b$ は左へ最大2マス（現在の流量2）。
- $a arrow t$ は右へ最大2マス（空き容量2）。

余裕の最小値は1です。3本の仕切りを指定の向きへ1マスずつ動かすと、フローの値は5から6になります。

#adjustment((3, 3, 2, 4, 1), [流量を増減する調整（流量｜空き容量）])

$b$ では $s$ からの流入が1増え、$a$ からの流入が1減ります。$a$ では $t$ への流出が1増え、$b$ への流出が1減ります。どちらの頂点でも流入と流出の合計は釣り合ったままです。
]

#block(breakable: false)[
==== $s$ から $t$ までの経路に沿う調整

ここまでの2例には、どちらも $s$ から $t$ までの経路に沿って流量を調整しているという共通点があります。1つ目は #box[$s arrow a arrow t$]、2つ目は #box[$s arrow b arrow a arrow t$] です。2つ目の $b arrow a$ では、元の辺 $a arrow b$ を逆向きにたどって流量を減らしました。

一般に、$s$ から $t$ まで異なる頂点を辺でつないだ経路なら、元の辺の向きは図のように混ざっていても構いません。進む向きと同じ辺では仕切りを右へ、逆向きの辺では左へ、どちらも同じ量だけ動かします。図の符号は増減の向きを表します。

#figure(mixed-adjustment, caption: [経路に沿う流量調整])

右へ動かせる余裕は空き容量、左へ動かせる余裕は現在の流量です。経路上での余裕の最小値が、すべての仕切りを同じ量だけ動かせる上限です。上限が正なら、その上限以下の正の実数 $epsilon$ を動かす量として選べます。

途中の頂点では、左隣との調整で流入から流出を引いた値が $epsilon$ 増え、右隣との調整で $epsilon$ 減ります。図の $b$ では、流入と流出がともに $epsilon$ 減ります。こうして途中の頂点で流量保存則が保たれ、フローの値は $epsilon$ 増えます。
]

#block(breakable: false)[
=== 残余グラフと増加路

前節では、流量を増やす操作と減らす操作をつないで、フローの値を増やしました。各辺でできる操作を矢印で表せば、操作の組み合わせを $s$ から $t$ への経路として探せます。

各辺の流量を増やす操作は元の辺と同じ向きの矢印で、減らす操作は逆向きの矢印で表します。それぞれの矢印には、その操作で増減できる量の上限を割り当てます。

#definition[
フロー $f$ を固定します。元の辺 $e=(u,v)$ ごとに、$u$ から $v$ への辺と $v$ から $u$ への辺を1本ずつ作ります。こうして作った辺を*残余辺*（residual edge）と呼びます。

各残余辺に下の表の右列の値を割り当て、その値を*残余容量*（residual capacity）と呼びます。この割り当てを関数 $c_f$ で表します。

#table(columns: (auto, auto, auto), inset: (x: 12pt, y: 6pt),
  stroke: (y: 0.4pt + rgb("B0B0B0")),
  table.header([残余辺], [向き], [残余容量 $c_f$]),
  [順方向], [$u arrow v$], [$c(e)-f(e)$],
  [逆方向], [$v arrow u$], [$f(e)$],
)

すべての残余辺を集めた集合を $E_f$ とし、$G_f=(V,E_f)$ を*残余グラフ*#box[（residual graph）]と呼びます。残余容量が $0$ の辺も $E_f$ に含めます。残余辺は、元の辺と順・逆の別で識別します。

#residual-capacity-gauge
]
]

#block(breakable: false)[
流量が $3$、空き容量が $2$ の辺を例に、ゲージと残余辺の対応を確かめます。

#figure(residual, caption: [順方向と逆方向の残余辺])

#intuition[
仕切りを右へ動かせる2マスが、順方向の残余容量2に対応します。#linebreak()
仕切りを左へ動かせる3マスが、逆方向の残余容量3に対応します。
]
]

#block(breakable: false)[
4頂点のフローネットワークで、残余グラフを作る例を見ます。

#figure(residual-overview, caption: [フローネットワークと残余グラフ]) <fig-residual-overview>

元の辺 $a arrow b$ と $b arrow a$ は、それぞれ順方向と逆方向の残余辺を持ちます。そのため、$a$ と $b$ を結ぶ残余辺は各向きに2本ずつ並びます。
]

残余グラフでは、各辺で流量をどちら向きにどれだけ調整できるかが分かります。矢印を手掛かりに、フローの値を増やす方法を探しやすくなります。

#block(breakable: false)[
==== 増加路

水量ゲージの2例では、流量を増やした辺を元の向きに、減らした辺を逆向きにたどると、調整の手順は #box[$s arrow a arrow t$] と #box[$s arrow b arrow a arrow t$] の経路で表せました。

残余容量が正の矢印に沿って、流量を調整できます。そこで、フローの値を増やす調整を、正の残余容量を持つ矢印で $s$ から $t$ に至る経路として探します。

#definition[
残余グラフで、残余容量が正の辺を向きに沿ってたどり、頂点を重複させずに $s$ から $t$ に至る経路を*増加路*（augmenting path）と呼びます。
]

@fig-residual-overview の残余グラフから、増加路を1本選びます。

#figure(augmenting-path, caption: [増加路の例])

この増加路の残余容量は順に $2$ と $1$ なので、増やせる量は $1$ までです。2本とも順方向残余辺なので、元の辺 $s arrow a$ と $a arrow t$ の流量をそれぞれ $1$ 増やします。頂点 $a$ での釣り合いは保たれ、フローの値は $5$ から $6$ になります。
]

#block(breakable: false)[
次の増加路を探すため、更新後の残余容量を計算します。流量を $1$ 増やした2本の辺では、順方向の残余容量が $1$ 減り、逆方向の残余容量が $1$ 増えます。

#figure(updated-residual, caption: [1回目の更新]) <fig-first-update>

下段の矢印は更新前と同じ位置に置き、各位置で残余容量を比べられるようにしています。
]

#block(breakable: false)[
続けて、@fig-first-update の残余グラフで #box[$s arrow a arrow b arrow t$] をたどります。中央の $a arrow b$ では、元の辺 $b arrow a$ に対応する青い破線を選びます。

#figure(second-augmenting-path, caption: [2回目の増加路])

選んだ3本の残余容量はすべて $1$ です。元の辺 $s arrow a$ と $b arrow t$ では流量を $1$ 増やし、$b arrow a$ では流量を $1$ 減らします。頂点 $a$ では流入の合計、頂点 $b$ では流出の合計がそれぞれ保たれます。フローの値は $6$ から $7$ になります。
]

#block(breakable: false)[
更新すると、元の辺 $b arrow a$ の順方向残余容量は $4$、逆方向は $0$ になります。終点 $t$ に入る残余容量はどちらも $0$ になり、増加路がなくなります。

#figure(twice-updated-residual, caption: [2回目の更新])
]

#block(sticky: true)[
この更新でフローの値が増える理由を、任意の増加路について示します。
]

#proposition(name: [増加路によるフローの改善])[
フロー $f$ の残余グラフに増加路があれば、$abs(f')>abs(f)$ を満たすフロー $f'$ が存在します。
] <prop-augment>

#proof[
増加路の辺集合を $P$ とし、$epsilon = min lr(size: #125%, {c_f(a) #h(0.42em) mid(|) #h(0.42em) a in P})>0$ とします。$P$ の順方向残余辺では元の流量を $epsilon$ 増やし、逆方向では $epsilon$ 減らします。他の辺は変えません。

順方向と逆方向の両方を通ると頂点を再訪するため、元の各辺への変更は高々1回です。$epsilon$ は各残余容量以下なので、容量制約が保たれます。

どちらの種類の残余辺でも、その出発頂点の正味流出量が $epsilon$ 増え、到着頂点の正味流出量が $epsilon$ 減ります。増加路の途中の頂点ではこの増減が相殺し、流量保存則が成り立ちます。始点 $s$ では正味流出量が $epsilon$ 増え、$abs(f')=abs(f)+epsilon$ となります。
]

#block(above: 1.4em)[
対偶より、最大フローの残余グラフには増加路がありません。
]

#block(sticky: true)[
=== 到達可能集合から最小カットを構成する

@thm-max（最大フロー・最小カット定理）を証明します。最大フローから、その値に等しい容量のカットを構成し、弱双対性と合わせて等式を示します。

#proof[
#block(breakable: false)[
最大フロー $f^ast$ を1つ取ります。その残余グラフで、残余容量が正の辺だけを通って $s$ から到達できる頂点全体を $S$ とします。始点自身は $S$ に入り、増加路がないので $t$ は入りません。よって $S$ はカットです。

#figure(reachable, caption: [残余グラフの到達可能集合])
]

$S$ から外に出る残余辺に正の残余容量があれば、その到着頂点も $S$ に属するはずです。したがって、外に出る残余辺の残余容量はすべて $0$ です。

+ $e in delta^+(S)$ の順方向残余辺は外向きです。その残余容量は $0$ なので、$f^ast(e)=c(e)$ です。
+ $e in delta^-(S)$ の逆方向残余辺は外向きです。その残余容量は $0$ なので、$f^ast(e)=0$ です。

@prop-equal より $abs(f^ast)=C(S)$ です。弱双対性と合わせると
$ abs(f^ast)<=min lr(size: #125%, {C(S') #h(0.42em) mid(|) #h(0.42em) S' in cal(C)})<=C(S)=abs(f^ast) $
となります。よって $S$ は最小カットであり、@thm-max が従います。
]
]

#intuition[正の残余容量をたどって $s$ から行ける範囲を囲むと、その境界では、外へ出る流量を増やすことも、内に入る流量を取り消すこともできません。]

#block(sticky: true)[
== 最大フローの特徴づけ

定理の証明で使った関係を、フローが最大かどうかを判定する条件としてまとめます。
]

#corollary[
フロー $f$ について次の3条件は同値です。

+ $f$ は最大フローです。
+ 残余グラフ $G_f$ に増加路がありません。
+ $abs(f)=C(S)$ を満たすカット $S$ があります。
]

#proof[
1から2は @prop-augment の対偶です。2から3は @thm-max の証明と同様に、到達可能集合からカットを構成すれば従います。3から1は @prop-weak より従います。
]

#block(breakable: false)[
== まとめ

定理までの議論では、上限を与える弱双対性と、その上限を達成するカットの構成が合流します。

#figure(roadmap, caption: [最大フロー・最小カット定理の論証])

#remark[
例で行ったように、増加路が見つかるたびに残余容量の最小値だけフローの値を増やす方法を *Ford–Fulkerson 法*（Ford–Fulkerson method）と呼びます。今回の定理は、この方法が有限回で止まるかどうかにかかわらず、有限の非負実数の容量に対して成り立ちます。
]
]
