# Sutra UI in the terminal

The same design language as the Flutter and web editions, on a character grid.

## Designs
Set `Context.Design` and take the palette from it:
`Context{Design: sutra.Retro, P: sutra.Retro.Palette(dark)}`. The rules below
describe `Sharp`. `Retro` differs in three ways: resting boxes have round
corners (`╭╮╰╯`), boxes cast a hard shadow (`▌▀`) and the primary button is
mustard. Selection, focus and keys are the same in both.

## Shape
* Square borders only: `lipgloss.NormalBorder()`. Never the rounded set (`╭╮╰╯`).
* The focused box uses `ThickBorder()` in the focus colour.
* No drop shadows, including simulated ones made from `░` offsets.
* One blank line separates groups. Do not box every widget.

## Selection and focus
* **Focus is a bar** (`▌`) on the leading edge, as in the sidebar.
* The selected option also has a character mark: `▣`, `›`, `[ ]` brackets or `▌`.
* Never signal state with colour or bold alone. Output must still read with
  `NO_COLOR` set, in a monochrome terminal or through a screen reader.

## Colour
* Use a design's palettes from `tokens.go`, which is generated from the Flutter
  tokens. Do not hard-code colours.
* Ask for the terminal background (`tea.RequestBackgroundColor`) and pick the
  matching palette.
* Blue is for action. Green, amber and red mean status, and always come with a
  symbol: `✓`, `!`, `✗`, `i`.
* Leave the page background to the terminal.

## Keyboard
| Key | Action |
|---|---|
| Tab / Shift+Tab | next / previous widget |
| Arrows | move within a widget, or change its value |
| Enter, Space | activate or toggle |
| Esc | close a dialog or palette without acting |
| Ctrl+K | command palette |
| Ctrl+Left/Right, or Ctrl+P/N | previous / next destination |
| Ctrl+C | quit |

Every action must be reachable without a mouse. Show the keys on screen.
Some terminals and macOS itself take Ctrl+Left/Right, hence the second binding.

## Layout
| Columns | Navigation | List and detail |
|---|---|---|
| under 80 | top bar | one at a time |
| 80 to 119 | sidebar | one at a time |
| 120 and up | wider sidebar | side by side |

Never let a line exceed the terminal width. Cut labels with `…`.

## Motion
No animation except a spinner while work is in progress.

## Components with no terminal form
| Flutter | In the terminal |
|---|---|
| Icon button | `Button` with a text label |
| Link | `Button{Kind: Ghost}` |
| Radio group, segmented, tabs, dropdown | `Choice` (`Inline` for a row) |
| Text, search, password, combo box | `Input` |
| Spin button | `Slider` |
| Chips, tag picker | `MultiSelect` |
| Menu, list tile | `List` |
| Searchable select | `SearchSelect` |
| Date range picker | `DateRange`; chosen days are marked `*`, days between `·` |
| File upload | `FileUpload`; a path is typed, or pasted by dropping a file |
| Tree table | `TreeTable` |
| Empty state | `EmptyState` |
| View settings dialog | `ViewSettings` |
| Wizard | `Wizard`; Ctrl+F next, Ctrl+B back |
| Value help | `ValueHelp`; Ctrl+O searches |
| Data grid | `DataGrid` |
| Event calendar | `EventCalendar`; week and day are agenda lists, not time grids |
| Toolbar, form | `Form` |
| Sheet, drawer, popover, teaching popover | `Card` or `Dialog` |
| Toast | a `Notice` the program removes after a few seconds |
| Tooltip, info label | a help line under the focused widget |
| Image, colour picker, pull to refresh, scrollbar | not provided |
