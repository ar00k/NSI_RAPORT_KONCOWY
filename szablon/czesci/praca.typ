// Marginesy, czcionka, numeracja i reguły całego dokumentu.

#import "wspolne.typ": font-mono, font-serif, knobs-domyslne, polacz, stan-knobs, z-priorytetem
#import "strona.typ": bez-pustych, jako-tekst, naglowek, w-linii
#import "strona.typ": stopka as zloz-stopke
#import "strona.typ": strona-tytulowa as zloz-strone
#import "kod.typ": kod-w-akapicie
#import "obiekty.typ": numer-w-sekcji, pokaz-figure

#let praca(
  uczelnia: ([AKADEMIA NAUK STOSOWANYCH], [W NOWYM SĄCZU]),
  wydzial: [Wydział Nauk Inżynieryjnych],
  katedra: [Katedra Informatyki],
  rodzaj: [SPRAWOZDANIE],
  dokument: [SPRAWOZDANIE],
  przedmiot: [ZESPOŁOWE PRZEDSIĘWZIĘCIE INŻYNIERSKIE],
  tytul: [Tytul projektu\ z zastosowaniem GitHub...],
  autorzy: (
    "Imie Nazwisko",
    "Imie2 Nazwisko2",
    "Imie3 Nazwisko",
    "Imie4 Nazwisko3",
    "Imie5 Nazwisko4",
  ),
  prowadzacy: [mgr inż. Nikodem Bulanda],
  miejscowosc: [Nowy Sącz],
  rok: auto,
  draft: false,
  strona-tytulowa: "rich",
  tabela-tytulowa: auto,
  przedmiot-zapis: "pierwsza",
  stopka: true,
  nazwa-rysunku: [Rys.],
  nazwa-tabeli: [Tab.],
  nazwa-listingu: [Listing],
  knobs: (:),
  body,
) = {
  let ustawienia = polacz(knobs-domyslne, knobs)
  stan-knobs.update(ustawienia)
  let kolor-linku = ustawienia.kolor-linku
  let rozmiar = ustawienia.tekst.rozmiar
  let interlinia = ustawienia.tekst.interlinia * rozmiar
  // Jeden odstęp między blokami: akapitami, listami, wzorami, rysunkami, tabelami i kodem.
  let odstep = 1.5 * interlinia
  let czcionka = z-priorytetem(ustawienia.tekst.czcionka, font-serif)
  let osoby = bez-pustych(autorzy)

  let tytul-pdf = jako-tekst(tytul).trim()
  let przedmiot-pdf = jako-tekst(przedmiot).trim()
  let rodzaj-pdf = jako-tekst(rodzaj).trim()
  let slowa = (rodzaj-pdf, przedmiot-pdf, jako-tekst(dokument).trim()).filter(s => s != "").dedup()
  set document(
    title: if tytul-pdf == "" { "Sprawozdanie" } else { tytul-pdf },
    author: osoby,
    description: if przedmiot-pdf == "" { none } else { przedmiot-pdf },
    keywords: slowa,
    date: auto,
  )
  set text(lang: "pl", region: "pl", font: czcionka, size: rozmiar, fill: black, hyphenate: true)
  // Spacja po sierocie staje się niełamiąca, więc spójnik schodzi do następnej linii.
  show regex("\\b[aAiIoOuUwWzZ] "): it => {
    if ustawienia.tekst.sieroty {
      it.text.slice(0, -1) + sym.space.nobreak
    } else {
      it
    }
  }

  set page(
    paper: "a4",
    margin: (x: 2.5cm, y: 2.5cm),
    header: none,
    footer: none,
    numbering: none,
  )

  zloz-strone(
    uczelnia: uczelnia,
    wydzial: wydzial,
    katedra: katedra,
    rodzaj: rodzaj,
    przedmiot: przedmiot,
    tytul: tytul,
    autorzy: autorzy,
    prowadzacy: prowadzacy,
    miejscowosc: miejscowosc,
    rok: rok,
    draft: draft,
    dokument: dokument,
    sposob: strona-tytulowa,
    tabela: tabela-tytulowa,
    przedmiot-zapis: przedmiot-zapis,
  )
  pagebreak()

  set page(
    header: naglowek(w-linii(uczelnia)),
    footer: if stopka {
      zloz-stopke(
        [#dokument - #przedmiot],
        stronnicowanie: ustawienia.stronnicowanie,
      )
    } else {
      none
    },
  )

  set par(
    leading: interlinia,
    spacing: odstep,
    justify: ustawienia.tekst.justowanie,
    first-line-indent: 0pt,
    linebreaks: "optimized",
  )
  set heading(numbering: "1.1.1.1.")
  set outline(depth: 4, indent: auto)
  set figure(numbering: numer-w-sekcji, gap: 0.65em)
  set math.equation(numbering: n => {
    let rozdzial = counter(heading).get().first()
    numbering("(1.1)", rozdzial, n)
  })
  set table(stroke: 0.5pt, inset: (x: 6pt, y: 4pt), align: center)
  set list(indent: 1.5em, body-indent: 0.5em, spacing: interlinia)
  set enum(indent: 1.5em, body-indent: 0.5em, spacing: interlinia, numbering: "1)")
  set footnote.entry(separator: line(length: 4cm, stroke: 0.4pt))
  set bibliography(title: none, style: "ieee")
  set smartquote(quotes: "„”", alternative: true)

  show link: it => if kolor-linku == none { it } else { text(fill: kolor-linku, it) }
  show ref: it => if kolor-linku == none { it } else { text(fill: kolor-linku, it) }
  show cite: it => if kolor-linku == none { it } else { text(fill: kolor-linku, it) }

  show heading: set text(font: czcionka, weight: "bold", hyphenate: false)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 1.44 * rozmiar)
  show heading.where(level: 1): set block(above: 2 * odstep, below: odstep, sticky: true)
  show heading.where(level: 2): set text(size: 1.2 * rozmiar)
  show heading.where(level: 2): set block(above: 1.5 * odstep, below: odstep, sticky: true)
  show heading.where(level: 3): set text(size: rozmiar)
  show heading.where(level: 3): set block(above: 1.5 * odstep, below: odstep, sticky: true)
  show heading.where(level: 4): set text(size: rozmiar)
  show heading.where(level: 4): set block(above: 1.5 * odstep, below: odstep, sticky: true)
  show heading.where(level: 1): it => {
    if it.numbering != none {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: "listing")).update(0)
      counter(math.equation).update(0)
    }
    it
  }

  show outline: set text(size: rozmiar, font: czcionka)
  show outline.entry: set par(first-line-indent: 0pt, justify: false, leading: interlinia, spacing: 0pt)
  show outline.entry: set block(above: 0.5 * interlinia, below: 0.5 * interlinia)
  show outline.entry: it => {
    let naglowek-rozdzialu = it.element.func() == heading and it.level == 1
    let figura = it.element.func() == figure
    set text(weight: if naglowek-rozdzialu { "bold" } else { "regular" })
    let prefix = if figura {
      context {
        let loc = it.element.location()
        let rodzaj = it.element.kind
        let roz = counter(heading).at(loc).first()
        let n = counter(figure.where(kind: rodzaj)).at(loc).first()
        let nazwa = if rodzaj == image {
          nazwa-rysunku
        } else if rodzaj == table {
          nazwa-tabeli
        } else {
          nazwa-listingu
        }
        [#nazwa #roz.#n]
      }
    } else {
      it.prefix()
    }
    if naglowek-rozdzialu { v(0.75 * interlinia) }
    link(it.element.location(), it.indented(prefix, it.inner()))
  }

  show footnote.entry: set text(size: 0.83 * rozmiar)
  show footnote.entry: set par(leading: interlinia, spacing: 0.5 * interlinia, first-line-indent: 0pt, justify: false)

  show raw.where(block: true): set text(font: z-priorytetem(ustawienia.tekst.czcionka-kodu, font-mono), size: 1em)
  show raw.where(block: false): it => kod-w-akapicie(it.text)
  show math.equation: set text(weight: "regular")
  show math.equation.where(block: true): set block(above: odstep, below: odstep)

  show figure: set block(breakable: true)
  show figure.where(kind: image): it => pokaz-figure(it, nazwa-rysunku, podpis-nad: false)
  show figure.where(kind: table): it => {
    show table.cell.where(y: 0): set text(weight: "bold")
    pokaz-figure(it, nazwa-tabeli, podpis-nad: true)
  }
  show figure.where(kind: "listing"): it => pokaz-figure(it, nazwa-listingu, podpis-nad: false)

  show bibliography: set par(justify: false, first-line-indent: 0pt, leading: interlinia, spacing: odstep)
  show bibliography: set text(size: rozmiar, fill: black)
  show list: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)

  body
}
