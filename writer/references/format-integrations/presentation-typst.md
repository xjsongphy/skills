# Presentation decks + Typst

Load when a slide deck is authored in Typst. This integration owns canvas
geometry, projection typography, theme composition, and render review. It does
not own what the deck says: the primary type owns content, and
`../formats/typst.md` owns language syntax. For a classroom exercise deck, also
load `teaching-slides-typst.md`; its preset and code/state-trace rules win.
An explicit reference deck or house template wins over everything here.

Typst produces a PDF, not a native PPTX. Deliver the `.typ` source and the PDF.
When the user requires native PowerPoint, route to the presentation skill
instead of substituting a PDF.

## Canvas and projection scale

Use a fixed 16:9 page with zero margin: `960pt × 540pt` (13.333 × 7.5 in, 1:1
with PowerPoint points) or `1280pt × 720pt` for finer layout. At 1280 wide, one
Typst point renders as 0.75 PowerPoint point, so judge size after conversion,
not by the number in the source.

| Element | PPT pt | Typst pt @ 960×540 | Typst pt @ 1280×720 |
|---|---|---|---|
| Cover title | 54–72 | 54–72 | 72–96 |
| Section divider title | 40–48 | 40–48 | 54–64 |
| Page title | 30–36 | 30–36 | 40–48 |
| Lede / subtitle | 22–26 | 22–26 | 29–35 |
| Body prose | 22–26 | 22–26 | 29–35 |
| Dense table cell | 18–24 | 18–24 | 24–32 |
| Pull quote | 26–32 | 26–32 | 35–43 |
| Caption / source / footer | 12–14 | 12–14 | 16–19 |
| Page number | 14–16 | 14–16 | 19–21 |

Two rules override local taste:

- Nothing a viewer must read sits below 18 PPT pt. Captions, source lines,
  running footers, and page numbers are text, not furniture: 12–14 PPT pt is
  their floor. A footer set at 8–10pt in the source is a document footnote, not
  a slide element; make it quiet with color and weight, never by shrinking it.
- If content does not fit at the floor, cut text. Do not drop below the floor
  to preserve a paragraph. A projected slide is not a page.

At 1280×720, a 24pt body is only 18 PPT pt and reads as an electronic document
on a projector. Budget the scale before writing: at 30–34 actual pt, a body
block fits about six to eight lines of 18–26 CJK characters. Most frames carry
one headline and at most two short supporting blocks.

## One geometry for every frame

Define `W`, `H`, and a margin `M` once (about 5–7% of width), plus a header band
and a footer baseline. Every frame uses the same left/right anchors, content
top, and footer rule. A component may not introduce a private offset to look
right on one page; that is how a deck loses its grid.

- Use two columns or a 12-column grid with 24–32pt gutters and a spacing scale
  of 8/12/16/24/32/48.
- Put the title block top-left, start content on one shared baseline, and keep
  the footer rule on one y across the deck.
- Equal-role cards share height, padding, and a heading baseline. Comparison
  columns share width and put the divider on the exact midpoint. Align a
  document title and its body excerpt within one shared frame.
- Center single-line entries between horizontal rules by visible glyph bounds.
  In Typst, use an equal-height block with `align(horizon, ...)` and
  `top-edge: "bounds", bottom-edge: "bounds"` on the text. Compare the two
  visible gaps in the render.
- Keep body text left-aligned and ragged-right. Use a two-character first-line
  indent for continuous Chinese prose and block quotations set as paragraphs,
  subject to the active template. Keep headings, agenda entries, lists,
  timeline labels, table labels, and captions flush. Scope
  `par(first-line-indent: (amount: 2em, all: true), body)` to those prose
  paragraphs, including the first paragraph in a callout.
- Aim for a rendered baseline interval of about 1.15–1.30 times the font size.
  Typst's `leading` is the gap between line boxes. With a 1em line box, start
  at `0.25em` and verify the rendered spacing.
- Keep one reading path per frame. When a timeline wraps, keep the same
  direction on every row and continue the sequence in row order. Align the
  markers on each track, give date labels a shared baseline, and place each
  image with its event. Keep the source order consistent with the visual order.
  When two blocks compete for attention, split the frame instead of shrinking
  both.

## Theme as code

Keep colors, fonts, and the type scale as `#let` constants in one `theme.typ`.
Export a small set of content-taking components (`slide`, `header`, `divider`,
`quote`, `framed-image`) and let the entry file compose frames from them. Do
not repeat inline `#text(size: ...)` or per-frame `place(dx: ...)` offsets in
the content file; style drift is how a deck stops looking designed.

The `slide` wrapper owns the background, running header, footer, page number,
and the fixed content band. A frame body is placed once inside that band. Every
position derives from `W`/`H`/`M` or the spacing scale; a magic number is a
placement bug waiting for the next frame.

```typst
#let W = 1280pt
#let H = 720pt
#let M = 72pt

#set page(width: W, height: H, margin: 0pt, fill: PAPER)
#set text(font: (SONG, LAT), size: 30pt, lang: "zh", top-edge: 0.86em, bottom-edge: -0.14em)
#set par(leading: 0.25em, justify: false)

#let slide(sec: none, num: 1, body) = {
  background()
  running(sec: sec, num: num)
  place(dx: M, dy: 120pt, block(width: W - 2 * M, height: H - 192pt, body))
  pagebreak(weak: true)
}
```

## Color, contrast, and decoration

- Choose the palette for the subject and tone of the talk. A light visual
  brief calls for a light neutral canvas, dark text, and low-saturation panels
  even on section dividers. Preview the cover, a divider, and a dense frame
  together so a large color field does not change the mood of the deck.
- Use one main accent for rules, key dates, and selected phrases. A second
  color can help distinguish two roles in a comparison, with consistent
  assignments across the deck. Keep strong accent colors to small areas.
- Body text needs about 7:1 contrast against its background, large text at least
  4.5:1. Check the accent on the actual background, not on white.
- Keep backgrounds quiet: a flat tint, a subtle paper/fiber texture, or a
  halftone that never sits behind small text. Do not put body text on a
  photograph.
- Keep decoration subordinate: hairlines at 0.4–0.6pt, marks outside the text
  block, no ornament crossing a baseline or a caption. Use at most two text
  families plus one numeral face.
- Give the title area one clear hierarchy. Keep the title and any context the
  audience needs for orientation. Remove repeated labels and ornamental
  separators that add no navigational information.
- Pair color with a label, rule, weight, or consistent position. In dense
  comparisons, use bold and color on the exact terms, figures, or quoted
  phrases that readers need to find.
- Build timelines, highlights, and simple diagrams with native shapes and
  grids. Choose a callout treatment that suits its job. A key conclusion can
  use thin rules and a highlighted phrase, and an annotated excerpt can use a
  frame that ties the quotation to its source image. Reuse grid anchors and
  visual tokens across these variants.

## Images and scans

- Crop and straighten scans before they enter Typst. Preserve aspect ratio.
  Use `fit: "contain"` when the entire evidence image must remain visible, and
  `fit: "cover"` where cropping is safe. Trim excess margins on adjacent crops
  so the visible material aligns with the intended edges of the frame.
- Do not upscale a small scan beyond about 1.5× its native size. If it is too
  low-resolution for a large placement, show a smaller original alongside a
  faithful, typeset excerpt when viewers need to read its wording.
- For annotations on an image, use a stroke with enough weight and contrast
  to survive projection, with an optional translucent tint. Fit the outline to
  the relevant passage and keep its edges clear of neighboring glyphs. Match
  the marker to the adjacent excerpt or label.
- Give artifact images one consistent treatment across the deck: thin border or
  paper mount, caption at caption size, and a source line.
- For photographic assets, cap the long edge at 1600–2000px and JPEG quality at
  85–90. Keep the final PDF under about 10MB unless print quality is requested.

## Typst pitfalls specific to decks

- A `place` that follows flow content is offset by that content's height. Place
  every sibling at page level, or wrap the flow content in its own `place`; do
  not mix flow text and page-level `place` in one container.
- `#set page` and `#set text` inside an imported theme do not apply to the entry
  file. Repeat page size, margin, fill, font, and paragraph defaults in the
  entry `.typ` after the import.
- A line break written inside a string is not markup. Pass a content block with
  `\` or call `linebreak()`; do not expect `text("...")` to break lines.
- Images have no `opacity`: pre-composite a faded image or overlay a translucent
  rectangle. `line` has no arrow mark: draw the head as a `polygon`.
- Parameters with defaults are named-only. Call components in the declared
  order or pass every name.
- Use `pagebreak(weak: true)` between frames to avoid a trailing blank page.
- Follow the CJK font setup in `../formats/typst.md`. Check that the selected
  weight and fallback are clear at the intended projection size.
- Set `--root` when assets live outside the entry file's directory, or copy the
  assets into the project.

## Build and visual review

```sh
typst compile main.typ deck.pdf
mkdir -p preview
typst compile --format png --ppi 150 main.typ "preview/{p}.png"
```

Read the rendered PNGs, not the source and not extracted text. Check every
frame; then inspect a contact sheet or 25% thumbnails to test hierarchy at
projection distance, and open suspect frames at 100% for clipping, overflow,
orphan lines, and baseline drift. Measure what can be measured: page size and
count with `pdfinfo` or PyMuPDF, and footer, caption, and body sizes against the
table above.

A successful compile, a correct page count, and a text dump are not visual
verification. Track each requested visual correction by slide and element in
a revision checklist. Locate the exact element for screenshot feedback, then
inspect that area again in the new render. For a local edit, re-render the
changed frame and its neighbors. Refresh and inspect the full deck when its
palette or shared theme changes. Report the actual `.typ` source and the
compiled PDF. State the scope of the visual review.
