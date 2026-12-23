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
- [ ] Golden tests for each component
- [x] Text field, checkbox, radio, dropdown, icon button, dialog, toast, list tile, tag, badge, tooltip, tabs, progress bar, spinner, notification, accordion, data table, avatar
- [ ] Still planned (see gallery Widget map): menu, bottom sheet, app bar, search field, combo box, date/time pickers, stepper, range slider, form, selectable chips, reorderable list, scrollbar, pull-to-refresh
- [ ] Command palette (Cmd/Ctrl+K)
- [ ] Keyboard focus ring audit and tab-order tests
- [ ] Text scale (200%) and RTL tests
- [ ] Density option (comfortable / compact) for desktop
- [x] Accent colour: `SuApp(accent:)`, contrast-safe derivation, 8 presets, `SuAccentPicker` with custom hex/HSB
- [ ] Theme overrides: font family
- [ ] Reduced-motion support
- [ ] Decide final visual direction after reviewing reference designs
- [ ] Publish (pub.dev or git dependency) and version it
