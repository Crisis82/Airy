# Changelog

## 0.9.0 (not released yet)

First version of Airy as one bundle.

- Three classes, `academica`, `presenta` and `curricula`, on a shared package `airy.sty` and the short commands of `airy-shorthands.sty`.
- Options: `banner` and `dark`, `pdfa` (PDF/A-2b) for academica, `public` and `ats` for curricula; every other option goes to the base class.
- Text and maths in Piuma, through its package `piuma`, installed separately; without it Latin Modern. Code in Google Sans Code when available, otherwise IBM Plex Mono.
- A dark version of every class, with a hand-picked palette and dark banners.
- The language comes from babel in the document; fixed words in English, Italian and German.
- curricula makes a tagged PDF that job portals read correctly, with real spaces between words, commas between items, skills and languages as `Label: value`, and contact icons read as bars and addresses. `ats` gives a plainer version, with titles above the sections, dates after the role and no icons or photo.
- academica: new table of contents, with boxes of equal width for parts, chapters and appendices, followed by the lists of figures, tables and listings on one page.
- presenta: `\overtitle`, `\note` both as box and as speaker note, frame titles on the left or, for one frame, on the right.
- curricula: key-value commands, private links hidden by `public`, a consent line at the bottom.
- A manual, attached as a PDF to every release.
