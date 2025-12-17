
/// Defines the two variants of a letter defined in the DIN-5008.
///
/// -> dict
#let letter-formats = (
  DIN-5008-A: (
    folding-mark-1-pos: 87mm,
    folding-mark-2-pos: 87mm + 105mm,
    header-size: 27mm,
  ),
  DIN-5008-B: (
    folding-mark-1-pos: 105mm,
    folding-mark-2-pos: 105mm + 105mm,
    header-size: 45mm,
  ),
)

/// Draws the folding marks to the left side of the page. Methode assumes to be
/// called as part of the page background setting.
///
/// -> content
#let _folding-marks(format) = {
  // Folding mark 1
  place(
    top + left,
    dx: 5mm,
    dy: letter-formats.at(format).folding-mark-1-pos,
    line(
      length: 2.5mm,
      stroke: 0.25pt + black,
    ),
  )

  // Folding mark 2
  place(
    top + left,
    dx: 5mm,
    dy: letter-formats.at(format).folding-mark-2-pos,
    line(
      length: 2.5mm,
      stroke: 0.25pt + black,
    ),
  )
}

/// Draws the hole mark to the left side of the page. Methode assumes to be
/// called as part of the page background setting.
///
/// -> content
#let _hole-mark() = place(
  left + top,
  dx: 5mm,
  dy: 148.5mm,
  line(
    length: 4mm,
    stroke: 0.25pt + black,
  ),
)

/// The footer for all non first pages.
///
/// -> content
#let _default_footer(first_page_footer, page-numbering) = context {
  show: pad.with(top: 12pt, bottom: 12pt)

  let current-page = counter(page).get().first()
  let page-count = counter(page).final().first()

  grid(
    columns: 1fr,
    rows: (0.65em, 1fr),
    row-gutter: 12pt,

    if page-count > 1 {
      if page-numbering == auto {
        if text.lang == "de" {
          align(right)[Seite #current-page von #page-count]
        } else {
          align(right)[Page #current-page of #page-count]
        }
      } else if type(page-numbering) == str {
        align(right, numbering(page-numbering, current-page, page-count))
      } else if type(page-numbering) == function {
        align(right, page-numbering(current-page, page-count))
      } else if page-numbering != none {
        panic("Unsupported option type!")
      }
    },

    if current-page == 1 {
      first_page_footer
    }
  )
}

/// Renders the first third of the first letter page; header, address box and
/// information box.
///
/// -> content
#let _letter_header(header, address-box, information-box, letter-format, margin) = pad(
  // Reverse the margin for the header, the address box and the information box
  top: -margin.top,
  left: -margin.left,
  right: -margin.right,
  {
    grid(
      columns: 100%,
      rows: (letter-formats.at(letter-format).header-size, 45mm),

      // Header box
      header,

      // Address / Information box
      pad(
        left: 20mm,
        right: 10mm,
        {
          grid(
            columns: (85mm, 75mm),
            rows: 45mm,
            column-gutter: 20mm,

            // Address box
            address-box,

            // Information box
            pad(top: 5mm, information-box)
          )
        },
      ),
    )
  },
)

/// Renders the reference signs.
///
/// -> content
#let _reference_signs(items) = grid(
  // Total width: 175mm
  // Delimiter: 4.23mm
  // Cell width: 50mm - 4.23mm = 45.77mm

  columns: (45.77mm, 45.77mm, 45.77mm, 25mm),
  rows: 12pt * 2,
  gutter: 12pt,

  ..items.map(sign => {
    let (key, value) = sign

    text(size: 8pt, key)
    linebreak()
    text(size: 10pt, value)
  })
)

)

/// The generic letter template provides the base for more complex or custom
/// letter templates.
///
/// -> content
#let letter-generic(
  /// The format of the letter, which decides the position of the folding marks
  /// and the size of the header.
  /// #table(
  ///   columns: (1fr, 1fr, 1fr),
  ///   stroke: 0.5pt + gray,
  ///
  ///   text(weight: "semibold")[Format],
  ///   text(weight: "semibold")[Folding marks],
  ///   text(weight: "semibold")[Header size],
  ///
  ///   [DIN-5008-A], [87mm, 192mm],  [27mm],
  ///   [DIN-5008-B], [105mm, 210mm], [45mm],
  /// )
  ///
  /// -> str
  format: "DIN-5008-B",
  /// The header that will be displayed at the top of the first page.
  ///
  /// -> content
  header: none,
  /// The footer that will be displayed at the bottom of the first page. It
  /// grows upwords depending on its body. Make sure to leave enough
  /// space in the page margins.
  ///
  /// -> content
  footer: none,
  /// Optional content for the page background. Please note that the given
  /// content is defined as the page background in *addition* to the folding and
  /// hole marks (if enabled). So you probably have to use the place command in
  /// order to position your background content.
  ///
  /// -> content | none
  background: none,
  /// Wether the folding marks will be displayed at the left side.
  ///
  /// -> bool
  folding-marks: true,
  /// Wether the hole marks should be displayed at the left side.
  ///
  /// -> bool
  hole-mark: true,
  /// The address box that will be displayed below the header on the left.
  ///
  /// content | none
  address-box: none,
  /// The information box that will be displayed below below the header on the
  /// right.
  ///
  /// content | none
  information-box: none,
  /// The reference signs that will be displayed below below the the address
  /// box. The array has to be a collection of tuples with 2 content elements.
  /// ```example
  /// (
  ///   ([Your Ref], [23-42]),
  ///   ([Payment Terms], [30 Das]),
  /// )
  /// ```
  ///
  /// array | none
  reference-signs: none,
  /// Defines the format of the page numbers.
  /// - `auto`: Automatically determines the document language and chooses an appropriate translation.
  /// - `string: A numbering pattern as specified by the official documentation of the #link("https://typst.app/docs/reference/model/numbering/")
  ///  - `function`: A function that returns the page number for each page. `fn(current-page, page-count) -> content`.
  ///
  /// auto | string | function | none
  page-numbering: auto,
  /// Set the margin of the letter. Allowed fields, defaults in parentheses:
  /// `left` (25mm), `right` (20mm), `top` (20mm), `bottom` (20mm).
  ///
  /// dict
  margin: (
    left: 25mm,
    right: 20mm,
    top: 20mm,
    bottom: 20mm,
  ),
  /// Content of the letter.
  ///
  /// -> content
  body,
) = {
  if not letter-formats.keys().contains(format) {
    panic("Invalid letter format! Options: " + letter-formats.keys().join(", "))
  }

  margin = (
    left: margin.at("left", default: 25mm),
    right: margin.at("right", default: 20mm),
    top: margin.at("top", default: 20mm),
    bottom: margin.at("bottom", default: 20mm),
  )

  set page(
    paper: "a4",
    flipped: false,

    margin: margin,

    background: {
      background

      if folding-marks {
        _folding-marks(format)
      }

      if hole-mark {
        _hole-mark()
      }
    },

    footer-descent: 0%,
    footer: _default_footer(footer, page-numbering),
  )

  _letter_header(header, address-box, information-box, format, margin)

  v(12pt)

  // Reference signs
  if (reference-signs != none) and (reference-signs.len() > 0) {
    _reference_signs(reference-signs)
  }

  // Add body.
  body
}
