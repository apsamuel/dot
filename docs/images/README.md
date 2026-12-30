# Visual house style

Use these conventions for repository-owned explanatory SVGs. They give the
documentation a consistent dark, hand-drawn comic-notebook appearance without
relying on external fonts or images.

- Use a dark `#101722` background, light `#edf3f7` text, muted `#adbbc8`
  secondary text, and cyan `#75d9e8` and yellow `#f6d37a` accents.
- Use slightly irregular outlines, rounded line ends and restrained hand-drawn
  arrows. Keep visual humor optional and the meaning explicit.
- Use system sans-serif fonts with local casual-font fallbacks. Avoid embedded
  fonts, scripts, filters and raster images.
- Use a roomy `viewBox`, selectable text, consistent stroke widths and enough
  margin for labels. Do not rely on color alone to communicate a relationship.
- Include a `<title>` and `<desc>`, link both with `aria-labelledby`, and add
  descriptive Markdown alt text. Keep the surrounding prose usable without the
  image.
- Check the source against the implementation when behavior changes; render
  diagrams at both full and narrow widths before publishing.

Current diagrams: [shell startup](shell-startup.svg) and [SBOM flow](sbom-flow.svg).
Return to the [documentation index](../README.md).
