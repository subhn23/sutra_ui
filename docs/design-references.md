# Design references

## Khata, Angan, Chhaap and Ank
[design-directions.html](design-directions.html) shows the first mockups. Their
fonts are not the ones bundled in the package.

Mood came from browsing these Pinterest searches. No artwork was copied.

- [Calm planners](https://in.pinterest.com/search/pins/?q=calm%20reminder%20planner%20app%20ui%20design)
- [Earthy finance](https://in.pinterest.com/search/pins/?q=warm%20minimal%20earthy%20finance%20app%20ui)
- [Paper journals](https://in.pinterest.com/search/pins/?q=paper%20journal%20ledger%20style%20mobile%20app%20ui)
- [Indian block prints](https://in.pinterest.com/search/pins/?q=indian%20block%20print%20inspired%20app%20ui%20design)

## Colour schemes
- [flex_color_scheme](https://pub.dev/packages/flex_color_scheme): the idea of
  named, ready-made schemes to pick from. It is built on Material, so it is not
  a dependency, and none of its code or colour values are used.
- [material_color_utilities](https://pub.dev/packages/material_color_utilities):
  the tonal palettes behind `SuScheme`.

## Font candidates (not bundled yet)
All are in the [Google Fonts repository](https://github.com/google/fonts/tree/main/ofl)
under the SIL Open Font License. Sizes are for the upright files listed.

| Use | Font | Scripts | Size |
|---|---|---|---|
| Khata headings and text | Eczar (variable) | Latin, Devanagari | 397 KB |
| Chhaap headings | Rozha One | Latin, Devanagari | 315 KB |
| Chhaap text | Mukta (Regular, SemiBold) | Latin, Devanagari | 823 KB |
| Ank | Space Grotesk (variable) | Latin | 133 KB |
| Angan | DM Sans (variable) | Latin | 234 KB |
| Odia text | Noto Serif Oriya (variable) | Latin, Odia | 235 KB |
| Odia text, sans | Anek Odia (variable) | Latin, Odia | 838 KB |

Check that the rupee sign renders in each before adopting it.
