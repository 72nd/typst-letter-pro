#import "base.typ": letter-generic

/// Creates a header for the default letter with a name, an address and extra
/// information.
///
/// -> content
#let _default_header(
  /// Sender dict (name, address, extra). -> dict
  sender,
  /// An optional logo as content or provide a path to the logo file as string.
  ///
  /// -> content | none
  logo,
  /// Page margins. -> dict
  margin,
) = pad(
  left: margin.left,
  right: margin.right,
  top: margin.top,
  bottom: 5mm,

  grid(
    columns: (1fr, auto),
    if type(logo) == str and logo != "" {
      image(
        width: 18mm,
        logo,
      )
    } else if type(logo) == content {
      logo
    } else {
      []
    },
    align(right)[
      #set text(size: 10pt)
      *#sender.name*\
      #if sender.address != none [
        #sender.address.split(", ").join(linebreak())\
      ]
      #if sender.extra != none {
        sender.extra
      }
    ],
  ),
)


/// Creates the default sender box with a name and an address.
///
/// -> content
#let _sender-box(
  /// Name of the sender -> content | none
  name: none,
  /// Address of the sender -> content | none
  address,
) = rect(
  width: 85mm,
  height: 5mm,
  stroke: none,
  inset: 0pt,
  {
    set text(size: 7pt)
    set align(horizon)

    pad(
      left: 5mm,
      underline(
        offset: 2pt,
        {
          if name != none {
            name
          }

          if (name != none) and (address != none) {
            ", "
          }

          if address != none {
            address
          }
        },
      ),
    )
  },
)

/// Creates a simple annotations box.
///
/// -> content
#let _annotations-box(
  /// The content -> content | none
  content,
) = {
  set text(size: 7pt)
  set align(bottom)

  pad(left: 5mm, bottom: 2mm, content)
}

/// Creates the recipient box.
///
/// -> content
#let _recipient-box(
  /// The content -> content | none
  content,
) = {
  set text(size: 10pt)
  set align(top)

  pad(left: 5mm, content)
}

/// Creates the default address box with 2 fields. When three fields are needed
/// (stamp and/or annotations) `_address-tri-box()` is used. The width is is
/// determined automatically. Row heights:
/// - sender: 17.7mm
/// - recipient: 27.3mm
///
/// -> content
#let _address-duo-box(
  /// The sender box. -> content | none
  sender,
  /// The recipient box. -> content | none
  recipient,
) = {
  grid(
    columns: 1,
    rows: (17.7mm, 27.3mm),
    sender,
    recipient,
  )
}

/// Creates a simple address box with 3 fields and optional repartitioning for a stamp.
///
/// The width is is determined automatically. Row heights:
/// - Without stamp
///   - Sender: 5mm
///   - Annotations: 12.7mm
///   - Recipient: 27.3mm
/// - With stamp
///   - Sender: 5mm
///   - Stamp + Annotations: 21.16mm
///   - Recipient: 18.84mm
///
/// -> content
#let _address-tri-box(
  /// The sender box -> content | none
  sender,
  /// The annotations box -> content | none
  annotations,
  /// The recipient box -> content | none
  recipient,
  /// Enable stamp repartitioning. If enabled, the annotations box and the
  /// recipient box divider is moved 8.46mm (about 2 lines) down.
  ///
  /// -> bool
  stamp,
) = {
  if stamp {
    grid(
      columns: 1,
      rows: (5mm, 12.7mm + (4.23mm * 2), 27.3mm - (4.23mm * 2)),
      sender,
      annotations,
      recipient,
    )
  } else {
    grid(
      columns: 1,
      rows: (5mm, 12.7mm, 27.3mm),
      sender,
      annotations,
      recipient,
    )
  }
}

/// Renders the default information based on a array of tuples. Will be
/// displayed on the right side in the letter header.
///
/// ```example
/// (
///   ([Invoice Nr.], [23-42]),
///   ([Payment terms], [30 days]),
/// )
/// ```
///
/// array | none
#let _default_information_box(
  items,
) = {
  set text(size: 9pt)
  grid(
    inset: 1.8mm,
    columns: 2,
    ..for item in items {
      (
        [#text(weight: "light", item.at(0))],
        [#item.at(1)],
      )
    },
  )
}

#let _embed-stamp(
  stamp-file-path,
  mask-stamp-address,
) = {
  image(stamp-file-path)
  if mask-stamp-address {
    // Sender.
    place(
      top + left,
      dx: 22.5mm,
      dy: 50.4mm,
      rect(
        width: 80mm,
        height: 2.5mm,
        fill: white,
        stroke: none,
      ),
    )
    // Recipient.
    place(
      top + left,
      dx: 25.5mm,
      dy: 74.5mm,
      rect(
        width: 80mm,
        height: 18.5mm,
        fill: white,
        stroke: none,
      ),
    )
  }
}

/// This function takes your whole document as its `body` and formats it as a
/// simple letter.
///
/// -> content
#let letter(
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
  /// The header that will be displayed at the top of the first page. If header
  /// is set to `auto`, a default header will be generated instead.
  ///
  /// -> auto | content | none
  header: auto,
  /// The footer that will be displayed at the bottom of the first page. It automatically
  /// grows upwards depending on its body. Make sure to leave enough space
  /// in the page margins.
  ///
  /// -> content | none
  footer: none,
  /// Wether the folding marks will be displayed at the left side.
  ///
  /// -> bool
  folding-marks: true,
  /// Wether the hole marks should be displayed at the left side.
  ///
  /// -> bool
  hole-mark: true,
  /// The sender that will be displayed below the header on the left.
  ///
  /// -> dict
  sender: (
    name: none,
    address: none,
    extra: none,
  ),
  /// An optional logo for the header on the first page. Will be displayed on
  /// the top left corner. You can either provide the path to a image file on your
  /// system as a string. If you want more control you also can provide arbitrary
  /// `content`.
  ///
  /// -> str | content | none
  logo: none,
  /// The full address of the receiver to be printed in the address are of the
  /// letter header.
  ///
  /// -> content | none
  recipient: none,
  /// Can be used to embed a A4 digital PDF stamp by Deutsche Post.
  ///
  /// One can either provide the path to the stamp pdf file or set the value to `true`
  /// if you want to embed the stamp PDF later using external tooling. In both cases
  /// the size of the annotation box will be increased in order to provide space
  /// for the stamp.
  ///
  /// The stamp can also be enabled by setting the input value `auto_stamp` to the path
  /// of the desired stamp PDF. This can be done using the `--input` parameter of the
  /// typst compiler. Note that the input argument takes precedence over any other
  /// given stamp option.
  ///
  /// -> str | bool | none
  stamp: none,
  /// The online stamp of Deutsche Post enables the user to enter a recipient address
  /// which then will be part of the PDF-stamp. If enabled the template masks this
  /// portions with a white box.
  ///
  /// -> bool
  mask-stamp-address: false,
  /// The annotations box that will be displayed below the sender (or the stamp
  /// if enabled).
  ///
  /// -> content | none
  annotations: none,
  /// The information box that will be displayed below below the header on the right.
  ///
  /// You can control it's content manually by providing some content or supply a array
  /// of tuples. In the later the template will take care of the rendering.
  /// ```example
  /// (
  ///   ([Your Ref], [23-42]),
  ///   ([Payment Terms], [30 Das]),
  /// )
  /// ```
  ///
  /// -> array | content | none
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
  /// The date that will be displayed on the right below the subject.
  ///
  /// Not implemented: Can be either a datetime instance, none, or a
  /// ISO-formatted date-string (`YYYY-MM-DD`). For example `2025-10-23`.
  ///
  /// -> content | none
  date: none,
  /// The subject line -> str | none
  subject: none,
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
  /// Font used throughout the letter. -> str
  font: "Source Sans Pro",
  /// Content of the letter -> content
  body,
) = {
  margin = (
    left: margin.at("left", default: 25mm),
    right: margin.at("right", default: 20mm),
    top: margin.at("top", default: 20mm),
    bottom: margin.at("bottom", default: 20mm),
  )

  // Configure page and text properties.
  if sender.name != none {
    set document(
      title: subject,
      author: sender.name,
    )
  } else {
    set document(title: subject)
  }

  set text(font: font, hyphenate: false)

  // Create a simple header if there is none
  if header == auto {
    header = _default_header(sender, logo, margin)
  }

  let sender-box = _sender-box(name: sender.name, sender.address)
  let annotations-box = _annotations-box(annotations)
  let recipient-box = _recipient-box(recipient)

  let address-box = if annotations == none and stamp == false {
    _address-duo-box(align(bottom, pad(bottom: 0.65em, sender-box)), recipient-box)
  } else {
    let stamp_enabled = stamp == true or (type(stamp) == str and stamp != "")
    _address-tri-box(sender-box, annotations-box, recipient-box, stamp_enabled)
  }

  if "auto_stamp" in sys.inputs {
    stamp = sys.inputs.auto_stamp
  }

  // FORMATTING
  set list(marker: ([--], [•], [‣]))

  show figure.where(kind: table): set block(breakable: true)

  let header_top = stroke(1.0pt)
  let header_bottom = stroke(1.0pt)
  let content_top = stroke(0.5pt)
  set table(
    stroke: (_, y) => (
      left: { 0pt },
      right: { 0pt },
      // First row --- Second row -- third to last row.
      top: if y < 1 { header_top } else if y == 1 { none } else { content_top },
      // First row -- Last row
      bottom: if y < 1 { header_bottom } else { stroke(1.0pt) },
    ),
    align: auto,
    inset: 5.4pt,
  )
  show table.cell.where(y: 0): strong

  // show heading.where(level: 1): it => underline(it)
  show heading.where(level: 1): set text(size: 11pt, weight: "medium")

  letter-generic(
    format: format,

    header: header,
    footer: footer,
    background: if type(stamp) == str and stamp != "" {
      _embed-stamp(stamp, mask-stamp-address)
    },

    folding-marks: folding-marks,
    hole-mark: hole-mark,

    address-box: address-box,
    information-box: if type(information-box) == array {
      _default_information_box(information-box)
    } else {
      information-box()
    },

    reference-signs: reference-signs,

    page-numbering: page-numbering,

    {
      // Add the date line, if any.
      if date != none {
        align(right, date)
        v(0.65em)
      }

      // Add the subject line, if any.
      if subject != none {
        pad(right: 10%, strong(subject))
        v(0.65em)
      }

      set par(justify: true)
      body
    },

    margin: margin,
  )
}
