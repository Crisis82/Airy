# Airy

Airy is a family of LaTeX classes with a thin font, soft colours and plenty of white space:

| Class | Based on | For |
|---|---|---|
| `academica` | `book` | theses, lecture notes, reports |
| `presenta` | `beamer` | slides |
| `curricula` | `article` | a CV, designed for one page, that job portals can read |

The three classes share font, colours and commands, so a thesis, its slides and a CV look like they belong together.
Every class also has a dark version, for those who read on a dark screen.

![academica: title page, contents, a chapter and the coloured boxes](docs/images/academica.png)

## Install

Airy needs **LuaLaTeX**, which is part of every TeX distribution ([TeX Live](https://tug.org/texlive/), [MacTeX](https://tug.org/mactex/)).
Most editors pick it up from the first line of the examples, `% !TeX program = lualatex`; on Overleaf choose it in *Menu → Compiler*.

Airy also needs the font [Piuma](https://ctan.org/pkg/piuma), which is installed separately (see [Fonts](#fonts)).

**On your computer.**
Download `airy-<version>.zip` from the [latest release](https://github.com/Crisis82/airy/releases/latest) and unzip it into your personal TeX folder, which you find with:
```sh
kpsewhich -var-value TEXMFHOME      # usually ~/texmf
```
From now on `\documentclass{academica}` works in any folder.

**From this repository.**
We copy the classes and the banners into the same TeX folder:
```sh
TEXMF=$(kpsewhich -var-value TEXMFHOME)
mkdir -p "$TEXMF/tex/latex"
cp -r tex/latex/airy "$TEXMF/tex/latex/"
cp -r banners "$TEXMF/tex/latex/airy-banners"
```

**On Overleaf.**
Upload the files of `airy-<version>-overleaf.zip` to the project and choose LuaLaTeX.
Overleaf updates TeX Live once a year, so until it includes Piuma upload `piuma.sty` and the `.otf` files of Piuma too.

**Inside another repository**, for example a folder of university notes, we can add Airy as a git submodule pinned to a version:
```sh
git submodule add https://github.com/Crisis82/airy.git airy
git -C airy checkout v0.9.0
```
and tell latexmk where it is with a `latexmkrc` next to the notes:
```perl
$pdf_mode = 4;                                   # LuaLaTeX
ensure_path('TEXINPUTS', './airy/tex//', './airy/banners//');
```

## A first document

Each class has a full `example.tex` and an empty `template.tex` in [`examples/`](examples).
A thesis starts like this:
```latex
% !TeX program = lualatex
\documentclass[banner={uniud}]{academica}
\addbibresource{references.bib}

\title{My Thesis}
\author{Ada Lovelace}
\supervisor{Prof.\ Alan Turing}

\begin{document}
\frontmatter
\maketitle
\tableofcontents
\mainmatter
\chapter{Introduction}
\backmatter
\references
\end{document}
```
and is compiled with `latexmk thesis.tex`, which also runs biber for the bibliography.

The title-page fields are `\title`, `\subtitle`, `\overtitle` (a line above the title, e.g. the degree), `\author`, `\supervisor`, `\cosupervisor`, `\tutor`, `\institutecontacts`, `\authorcontacts`, `\rights` and `\date` (by default the academic year).
The slides use the same fields, except the contacts and the rights.
A field we don't use is simply not printed, and several names separated by commas get a plural label (*Supervisors*).

## Options

| Option | Classes | What it does |
|---|---|---|
| `banner={uniud,aau}` | academica, presenta | logos at the top of the title page, see [banners](banners/README.md) |
| `dark` | all | light text on a dark page |
| `pdfa` | academica | PDF/A-2b, the format universities ask for to archive a thesis |
| `public` | curricula | hides the links marked with a star, e.g. the phone number |
| `ats` | curricula | easier for job portals to read, see below |

Any other option goes to the class Airy is based on: `oneside` for a single-sided academica, `handout` or `aspectratio=43` for presenta (whose slides are 16:9 otherwise).

With `pdfa`, title and author of the PDF come from `\title` and `\author`, and its language from babel.
The official validator is [veraPDF](https://verapdf.org).

Job portals read a CV with automatic parsers before a person sees it, so curricula is made to be read correctly by them too.
The CV is a tagged PDF: besides the drawing of the page, it records the reading order, the role of each piece of text and a real space between words.
Items are separated by commas, skills and languages are written as `Label: value`, and each contact icon is read as a bar and as the start of its address, so a parser reads `e-mail | phone | https://site | github.com/name` while the page shows the icons.

For portals with older parsers, `ats` makes the CV plainer still: section titles on their own line, dates right after the role, links written in full, and no icons and no photo.
Both versions come from the same file, without changing it:
```sh
latexmk cv.tex                                                                  # cv.pdf
latexmk -jobname=cv-ats -usepretex='\PassOptionsToClass{ats}{curricula}' cv.tex   # cv-ats.pdf
```
The `ats` version takes more height, so a CV that just fits one page may need a line less.
In general we send the normal CV when a person reads it first, and the `ats` one to the forms of large job portals.

Airy writes its fixed words in English.
For another language we add babel after `\documentclass`, for example `\usepackage[italian]{babel}`, and the fixed words follow it (*Relatore*, *Ringraziamenti*, ...); Airy has them in Italian and German too.

## What's inside

**Coloured boxes**: `definition`, `theorem`, `postulate`, `lemma`, `proposition`, `corollary`, `proof`, `example`, `exercise` and `question` are numbered, and with a star (`theorem*`) they are not; `remark` and `note` are never numbered.
Each takes an optional name, `\begin{theorem}[Pythagoras]`, and a new kind of box is one line: `\airynewbox{claim}{Claim}{orange}`.

**Short commands** for text and maths, such as `\ie`, `\RR`, `\set{...}` and `\abs{...}`, are listed in [`airy-shorthands.sty`](tex/latex/airy/airy-shorthands.sty).

**Slides**: `\begin{frame}[right]{Title}` puts the title of that frame on the right, `\standout{Text}` makes a slide with a single sentence, and `\references` adds the bibliography only if something was cited.
`\note{...}` keeps its beamer meaning (speaker notes), while `\begin{note}` is the box.

**CV**: the header, the entries and the projects are written with keys, so their order doesn't matter and an empty field is left out.
`\cvlabelwidth` is the width of the section titles on the left, and `\renewcommand\gdprtext{}` removes the consent line at the bottom.
See [`examples/curricula/example.tex`](examples/curricula/example.tex).

**Bibliography**: biblatex with biber, numbered in order of citation.
[CryptoBib](https://cryptobib.di.ens.fr) works by adding both `abbrev3.bib` and `crypto.bib` with `\addbibresource`.

## Fonts

| Use | Font | Without it |
|---|---|---|
| text and formulas | [Piuma](https://ctan.org/pkg/piuma): ExtraLight for the text, Medium for bold | Latin Modern |
| code | [Google Sans Code](https://github.com/googlefonts/googlesans-code), Light | IBM Plex Mono Light, which comes with TeX Live |

Piuma is on CTAN, so the package manager of TeX Live or MiKTeX installs it; otherwise follow the [Piuma install instructions](https://github.com/Crisis82/piuma#install).
Google Sans Code is used when it is installed on the system or its `.ttf` files are next to the document.
When a font is missing the document still compiles with the fallback, and Airy says so in the log.

Piuma also has the weights between the text and bold, so `\textsb{...}` writes semibold, `\textsi{...}` semibold italic and `\textbi{...}` bold italic.
For another code font we write `\setmonofont{<font>}` after `\documentclass`.

## Colours and dark version

![The palette, light and dark](docs/images/palette.png)

Every colour has a name that works anywhere, e.g. `\textcolor{pink}{...}`.
With `dark` the lightest pastels (`lilla`, `blue`, `cyan`, `yellow`, `pink`, `redlight`) stay the same, while the stronger colours, the accent shades and the greys change so that they keep their contrast on the dark page.

![academica, dark](docs/images/academica-dark.png)
![presenta, light](docs/images/presenta.png)
![presenta, dark](docs/images/presenta-dark.png)
![curricula, light and dark](docs/images/curricula.png)

## The code

The code is in [`tex/latex/airy/`](tex/latex/airy): `airy.sty` holds what the classes share (colours, fonts, packages, boxes, title fields, words, bibliography), and each class only adds its own layout.
The complete reference is the manual, `airy-doc.pdf`, attached to every [release](https://github.com/Crisis82/airy/releases/latest).

## Credits and license

Airy started from the [Thud](https://github.com/miculan/thud) template by Marino Miculan.

The classes are released under the [LaTeX Project Public License 1.3c](LICENSE).
The university logos in [`banners/`](banners) belong to their owners and are not covered by this license: see [LICENSE-NOTICE.md](banners/LICENSE-NOTICE.md).
