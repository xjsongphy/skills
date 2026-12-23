// Adapted from SimplePaper by jinhao-huang (https://github.com/jinhao-huang/SimplePaper).
// MIT License
//
// Copyright (c) 2024 1bitbool
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

// Edit the metadata and body below. This starter needs no external package.
#let title = "报告标题"
#let author = "作者姓名"
#let course = "课程名称"
#let abstract = none // Or [摘要内容]
#let keywords = () // Or ("关键词一", "关键词二")

#set document(title: title, author: author)
#set page(paper: "a4", margin: 2.5cm, numbering: "1")
#set text(
  font: ("Times New Roman", "Songti SC", "Noto Serif CJK SC", "Libertinus Serif"),
  size: 11pt, lang: "zh", region: "cn",
)
#set par(justify: true, leading: 0.8em, spacing: 0.8em,
  first-line-indent: (amount: 2em, all: true))
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#show heading: set text(
  font: ("Times New Roman", "PingFang SC", "Noto Sans CJK SC", "Libertinus Sans"),
  weight: "bold",
)
#show figure: set block(above: 1em, below: 1em)
#show figure.caption: set text(size: 9pt)
#show figure.caption: set par(first-line-indent: 0pt)
#show bibliography: set par(first-line-indent: 0pt)

// Horizontal rules only. Each row must have the same number of cells as header.
#let paper-table(header, rows, columns: auto) = {
  let n = header.len()
  assert(n > 0 and rows.len() > 0, message: "表格需要表头和至少一行数据")
  assert(rows.all(row => row.len() == n), message: "每行列数须与表头一致")
  let cols = if columns == auto { (1fr,) * n } else { columns }
  table(
    columns: cols,
    stroke: none,
    inset: (x: 8pt, y: 5pt),
    table.hline(y: 0, stroke: 1.2pt),
    table.hline(y: 1, stroke: 0.5pt),
    ..range(2, rows.len() + 1).map(y => table.hline(y: y, stroke: 0.5pt)),
    table.hline(y: rows.len() + 1, stroke: 1.2pt),
    table.header(..header),
    ..rows.flatten(),
  )
}

#align(center)[
  #set par(first-line-indent: 0pt)
  #text(size: 18pt, weight: "bold")[#title]
  #v(0.5em)
  #author
  #if course != "" [ · #course]
]
#v(1em)

#if abstract != none [
  #set par(first-line-indent: 0pt)
  *摘要* #h(0.5em) #abstract
  #if keywords.len() > 0 [
    *关键词* #h(0.5em) #keywords.join("；")
  ]
  #v(0.5em)
]

= 引言

在这里说明问题和报告的目的。

= 方法与结果

用正文、公式和图表说明方法及结果。例如，动能为

$ E = 1/2 m v^2 $ <eq:energy>

如 @eq:energy 所示，动能与速率的平方成正比。

// Add a figure file before uncommenting.
// #figure(image("figure.png", width: 75%), caption: [图示说明。]) <fig:example>

// Example table. Replace or remove it as needed.
#figure(
  paper-table(
    ([量], [数值], [单位]),
    (
      ([质量], [2], [kg]),
      ([速率], [3], [m/s]),
    ),
    columns: (1fr, 1fr, 1fr),
  ),
  kind: table,
  caption: [示例数据。],
) <tab:example>

= 结论

总结主要发现和局限。

// Add refs.bib before uncommenting. Cite entries with @key.
// #bibliography("refs.bib", style: "ieee")
