# Banners

A banner is the strip with a university logo at the top of a title page or a title slide.
Instead of placing the logo by hand, we write one option:
```latex
\documentclass[banner={uniud}]{academica}
\documentclass[banner={uniud,aau}]{presenta}   % two universities: two banners, side by side
```

The ready banners are `uniud` and `aau`, each in these versions:

| Name | Background | Use |
|---|---|---|
| `uniud` | white | any document, also PDF/A |
| `uniud-colored` | white, logo in the Airy accent colour | any document, also PDF/A |
| `uniud-transparent` | none | light pages, not PDF/A |
| `uniud-dark`, `uniud-colored-dark` | the dark page | chosen by itself with the `dark` option |

PDF/A forbids transparency, which is why the plain and dark versions are laid on a solid background.

## A new banner

Any PDF works as a banner: we put `<name>.pdf` next to the document and write `banner={<name>}`.
If we also make `airy-banner-<name>-dark.pdf`, the `dark` option picks it instead.
For PDF/A the banner needs a solid background, for the same reason as above.

The logos belong to their universities: see [LICENSE-NOTICE.md](LICENSE-NOTICE.md) before sharing them.
