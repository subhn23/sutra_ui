# Sutra UI

A small, adaptive design language for Flutter apps. **No Material, Fluent or
Cupertino dependency**: it is built directly on Flutter's `widgets` layer.

**Website:** <https://subhn23.github.io/sutra_ui/> — try the designs, the web
components and the Flutter gallery in a browser.

## Screenshots

From the gallery app in [`example/`](example/).

**Foundations**

<img src="docs/screenshots/foundations.png" width="800" alt="Foundations">

**Controls, dark theme**

<img src="docs/screenshots/controls-dark.png" width="800" alt="Controls, dark theme">

**Content components**

<img src="docs/screenshots/content.png" width="800" alt="Content components">

<p>
  <img src="docs/screenshots/phone.png" width="260" alt="Foundations on a phone">
</p>

<sub>Foundations on a phone</sub>

## Designs
| Design | Look | Flutter | Web | Terminal |
|---|---|---|---|---|
| `sharp` (default) | square, flat, bordered | `SuApp(...)` | nothing to set | nothing to set |
| `retro` | paper surfaces, rounded corners, thick outlines, hard shadows | `SuApp(style: SuStyle.retro, ...)` | `<html data-style="retro">` | `Context{Design: sutra.Retro, P: sutra.Retro.Palette(dark)}` |
| `khata` | paper ledger: ruled rows and a margin line | `SuApp(style: SuStyle.khata, ...)` | not yet | not yet |
| `angan` | calm sage and terracotta, soft cards | `SuApp(style: SuStyle.angan, ...)` | not yet | not yet |
| `chhaap` | indigo and madder block print, dotted rules | `SuApp(style: SuStyle.chhaap, ...)` | not yet | not yet |
| `ank` | flat olive blocks and big figures | `SuApp(style: SuStyle.ank, ...)` | not yet | not yet |

A terminal cannot choose fonts, so `retro` there is colour, corners and shadow.

To add a design:
1. Add a light and dark palette to `lib/src/tokens.dart`, list it in
   `tool/gen_tokens.mjs` and run that script.
2. Flutter: add a `SuStyle` constant in `lib/src/style.dart` and list it in
   `SuStyle.all`. The tests and the gallery pick it up from there.
3. Terminal: add a `Design` in `tui/design.go`.
4. Web: add `webcomponents/src/styles/<name>.css`, import it in `sutra.css`, and
   add the name to `designs` in `test/sweep.spec.js` and the menu in `demo.html`.

In your own widgets, `SuTheme.styleOf(context)` gives the current design, for
example `style.panel(colors)` for a card-like box.

## Colour schemes

`SuScheme` builds a light and dark palette from seed colours, using Google's
`material_color_utilities`. `SuSchemePicker` offers the ready-made
`SuSchemes.all`:

```dart
SuSchemePicker(value: scheme, onChanged: (s) => setState(() => scheme = s))
// then
SuApp(style: SuStyle.khata, scheme: scheme, home: ...)
```

Records and headline numbers: `SuScreenTitle`, `SuFigureCard`, `SuRecordList`.
Sources and font candidates: [docs/design-references.md](docs/design-references.md).

## Design language
This describes `sharp`.

Sharp, flat and bordered. The structure follows IBM Carbon's principles; type is
IBM Plex Sans and Plex Mono (SIL OFL, bundled in the package).

* **Rectangles only.** There is one radius: none (`SuRadius.none`).
* **No shadows.** Depth is a tonal layer step plus a 1 px hairline.
* **Buttons** are 48 px rectangles: label on the left, optional icon on the far
  right. Four kinds: primary, secondary, tertiary, ghost.
* **Selection is a bar**, not a highlighted pill: on the leading edge in the
  sidebar and rail, on the top edge in the bottom bar.
* **Controls:** square-thumb toggle with an On/Off label, thin slider with a
  bar thumb, boxed content switcher with an inverted selection.
* **Colour carries meaning.** Blue is for action; green, amber and red are status.

These rules are enforced by `test/design/flat_sharp_test.dart`, which fails if
any widget gains a rounded corner, a shadow or a non-rectangular shape.

## Use
```yaml
dependencies:
  sutra_ui:
    path: ../sutra_ui
```
```dart
import 'package:sutra_ui/sutra_ui.dart';

void main() => runApp(
  SuApp(
    home: SuAdaptiveScaffold(
      destinations: const [
        SuDestination(label: 'Home', icon: IconData(0xe000)),
        SuDestination(label: 'Settings', icon: IconData(0xe001)),
      ],
      selectedIndex: 0,
      onSelected: (_) {},
      body: const Center(child: Text('Hello')),
    ),
  ),
);
```

## Three editions
| Edition | Where | Test |
|---|---|---|
| Flutter widgets | `lib/` | `flutter test` |
| Web components (HTML custom elements) | [`webcomponents/`](webcomponents/README.md) | `npm test` |
| Terminal components (Go, Bubble Tea) | [`tui/`](tui/README.md) | `go test ./...` |

Colours come from `lib/src/tokens.dart`. After changing them, run
`node tool/gen_tokens.mjs` to update the web and terminal copies.

## What is inside the Flutter package
| Area | API |
|---|---|
| App root and tokens | `SuApp`, `SuColors`, `SuType`, `SuSpace`, `SuTheme`, `SuAccents`, `SuAccentPicker` |
| Layout | `WindowSize`, `SuAdaptiveScaffold`, `SuTwoPane`, `SuPageHeader`, `SuToolbar`, `SuCard`, `SuDivider`, `SuScrollbar` |
| Actions and navigation | `SuButton`, `SuIconButton`, `SuLink`, `SuBreadcrumb`, `SuTabs`, `SuTree`, `SuMenu`, `showSuCommandPalette`, `SuStepper` |
| Inputs | `SuTextField`, `SuTextFormField`, `SuSearchField`, `SuComboBox`, `SuCheckbox`, `SuSwitchTile`, `SuRadioGroup`, `SuDropdown`, `SuSegmented`, `SuSlider`, `SuRangeSlider`, `SuSpinButton`, `SuRating`, `SuChip`, `SuTagPicker`, `SuSearchSelect`, `SuValueHelp`, `SuWizard`, `SuColorPicker`, `SuCalendar`, `SuDatePicker`, `SuDateRangePicker`, `SuTimePicker`, `SuFileUpload`, `SuField`, `SuInfoLabel` |
| Display | `SuListTile`, `SuTag`, `SuBadge`, `SuAvatar`, `SuAvatarGroup`, `SuPersona`, `SuImage`, `SuAccordion`, `SuCarousel`, `SuReorderableList`, `SuDataTable`, `SuPaginatedTable`, `SuDataGrid`, `SuTreeTable`, `showSuViewSettings`, `SuEventCalendar`, `SuMeter`, `SuSelectableText` |
| Feedback and overlays | `SuNotification`, `SuEmptyState`, `showSuToast`, `SuProgressBar`, `SuSpinner`, `SuSkeleton`, `SuRefresh`, `showSuDialog` + `SuDialog`, `showSuSheet`, `showSuDrawer`, `SuTooltip`, `SuPopover`, `SuTeachingPopover` |

## Terminal (TUI) guidelines
The terminal edition follows the same design language with what a character
grid offers. The full rules are in [`tui/GUIDELINES.md`](tui/GUIDELINES.md).

### Adaptive behaviour
| Window | Navigation | List/detail |
|---|---|---|
| compact (phone) | bottom bar, top selection bar | one pane at a time |
| medium (tablet portrait) | icon rail with labels, leading selection bar | one pane at a time |
| expanded (tablet landscape, desktop) | full sidebar + optional header | list and detail side by side |

## Principles
- Tokens, not magic numbers. Use `SuSpace`, `SuType`, `SuColors`.
- Accessibility is tested: text pairs meet 4.5:1 and graphics 3:1 contrast in
  both themes (see `test/widgets/widgets_test.dart`).
- Every interactive widget works with mouse, touch, keyboard and screen readers.
- Colour carries meaning (status), never decoration.

## Gallery
`example/` is a gallery app: foundations (colour, type, spacing, radius),
interactive controls, and a list/detail layout demo. It shows the live window
size class and has a System / Light / Dark switch.
```bash
cd example
flutter run -d macos      # or an Android device id, or chrome
flutter test              # renders every page at phone, tablet and desktop sizes, both themes
```

## Develop
```bash
flutter pub get && flutter analyze && flutter test
```
Golden images live in `test/golden/images`. They differ between operating
systems, so they run on macOS only and are skipped in CI. After an intended
visual change: `flutter test --update-goldens test/golden`, then review the diff.

## Author
[Subhendra Kumar Satapathy](https://subhendra.com) ·
[source repository](https://github.com/subhn23/sutra_ui)

The website's [privacy policy](https://subhn23.github.io/sutra_ui/privacy.html) and
[terms of use](https://subhn23.github.io/sutra_ui/terms.html).

## License
MIT. Bundled fonts are under the SIL Open Font License (`assets/fonts/OFL-IBMPlex.txt`).
