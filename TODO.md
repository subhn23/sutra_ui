# Sutra UI TODO

## Done
- [x] Package extracted from Kavach, no Material dependency
- [x] Tokens: colours (light/dark), type scale, 4-pt spacing, radii
- [x] `WindowSize` classes and `SuAdaptiveScaffold` (bottom bar / rail / sidebar)
- [x] `SuTwoPane` list/detail
- [x] Button, card, switch, slider, segmented, meter, selectable text
- [x] WCAG contrast tests (found and fixed 2 dark-theme failures)
- [x] Gallery app in `example/` (foundations, controls, adaptive layout, theme switch) with 27 widget tests
- [x] Nav rail label truncation fixed (found via the gallery), covered by a real-font test

- [x] Redesign: sharp, flat, bordered language (Carbon-style structure, IBM Plex); old rounded/pill style removed
- [x] Design guard test: no rounded corners, shadows or circles in any widget, in both themes and all window sizes

## Next
- [ ] Decide final palette/accent after reviewing on real devices (current: blue 0F62FE on gray layers)
- [ ] Gallery: add a page per new component as they land, and a keyboard-focus demo
- [ ] Gallery: web deployment (GitHub Pages) so the design can be reviewed from a link
- [x] Text field, checkbox, radio, dropdown, icon button, dialog, toast, list tile, tag, badge, tooltip, tabs, progress bar, spinner, notification, accordion, data table, avatar
- [x] Menu, bottom sheet, page header, search field, combo box, date/time pickers, stepper, range slider, form, chips, reorderable list, scrollbar, pull-to-refresh, command palette
- [ ] Keyboard focus ring audit and tab-order tests
- [x] Golden tests (macOS only), 200% text, RTL and accessibility sweeps for the components added on 2026-12-24
- [ ] Extend those sweeps to the older components
- [ ] Collapsing page header
- [ ] Localisation (dates and built-in labels are English only)
- [ ] Density option (comfortable / compact) for desktop
- [x] Accent colour: `SuApp(accent:)`, contrast-safe derivation, 8 presets, `SuAccentPicker` with custom hex/HSB
- [ ] Theme overrides: font family
- [ ] Reduced-motion support for progress bar and spinner
- [ ] Decide final visual direction after reviewing reference designs
- [ ] Publish (pub.dev or git dependency) and version it

## Gaps vs Material 3 and Fluent 2 (checked 2026-12-24)
- [x] Breadcrumb, link, toolbar, tree, overlay drawer
- [x] Field wrapper and info label, spin button, tag picker, rating, colour picker, calendar
- [x] Popover, teaching popover, skeleton, avatar group, persona, image, carousel
- [ ] Split button and button group (not in the fetched lists; verify first)

## Web components and TUI (added 2026-12-24)
- [x] HTML custom elements in `webcomponents/`, tokens generated from Dart
- [x] Bubble Tea v2 library in `tui/` with guidelines
- [ ] Web: screen reader pass by hand, and test in Firefox and Safari
- [ ] Web: own pop-ups for date, time and combo box; accent derivation
- [ ] TUI: try in several real terminals; mouse support
- [ ] Publish the npm package and tag the Go module

## Advanced components
- [x] Searchable select, data grid, event calendar (all three editions)
- [x] Date range picker, file upload, tree table (all three editions)
- [ ] Range picker: preset ranges ("last 7 days") and two months side by side
- [ ] File upload: a gallery example wired to real file dialog and drop plugins
- [ ] Tree table: row selection with checkboxes, pinned first column
- [ ] Data grid: per-column filters, resizable columns, row virtualisation, editing
- [ ] Event calendar: drag to move and resize, recurring events, all-day events spanning a row
- [ ] Search select: keep the list on screen near the bottom edge

## From SAP's UI5 components (listed 2026-12-24)
- [x] Empty state, view settings dialog, wizard, value help (all three editions)
- [ ] Multi-value input, date and time picker, split and toggle buttons, busy overlay
- [ ] Shell bar, grouped side navigation, notification centre, user menu and settings
- [ ] Three-column layout, timeline
- [ ] List Report and Object Page templates
- [ ] Value help: multiple selection

