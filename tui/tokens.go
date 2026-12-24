// Generated from lib/src/tokens.dart by tool/gen_tokens.mjs. Do not edit.

package sutra

import (
	"image/color"

	"charm.land/lipgloss/v2"
)

// Palette holds the colours of one theme.
type Palette struct {
	Background   color.Color
	Layer        color.Color
	LayerRaised  color.Color
	Border       color.Color
	BorderStrong color.Color
	Text         color.Color
	TextSubtle   color.Color
	Accent       color.Color
	OnAccent     color.Color
	AccentText   color.Color
	Focus        color.Color
	Secondary    color.Color
	OnSecondary  color.Color
	Positive     color.Color
	Notice       color.Color
	Negative     color.Color
}

// Light and Dark are the two Sutra themes.
var (
	Light = Palette{
		Background:   lipgloss.Color("#F4F4F4"),
		Layer:        lipgloss.Color("#FFFFFF"),
		LayerRaised:  lipgloss.Color("#E8E8E8"),
		Border:       lipgloss.Color("#C6C6C6"),
		BorderStrong: lipgloss.Color("#8D8D8D"),
		Text:         lipgloss.Color("#161616"),
		TextSubtle:   lipgloss.Color("#525252"),
		Accent:       lipgloss.Color("#0F62FE"),
		OnAccent:     lipgloss.Color("#FFFFFF"),
		AccentText:   lipgloss.Color("#0043CE"),
		Focus:        lipgloss.Color("#0F62FE"),
		Secondary:    lipgloss.Color("#393939"),
		OnSecondary:  lipgloss.Color("#FFFFFF"),
		Positive:     lipgloss.Color("#198038"),
		Notice:       lipgloss.Color("#8E6A00"),
		Negative:     lipgloss.Color("#DA1E28"),
	}
	Dark = Palette{
		Background:   lipgloss.Color("#161616"),
		Layer:        lipgloss.Color("#262626"),
		LayerRaised:  lipgloss.Color("#393939"),
		Border:       lipgloss.Color("#525252"),
		BorderStrong: lipgloss.Color("#8D8D8D"),
		Text:         lipgloss.Color("#F4F4F4"),
		TextSubtle:   lipgloss.Color("#C6C6C6"),
		Accent:       lipgloss.Color("#0F62FE"),
		OnAccent:     lipgloss.Color("#FFFFFF"),
		AccentText:   lipgloss.Color("#78A9FF"),
		Focus:        lipgloss.Color("#FFFFFF"),
		Secondary:    lipgloss.Color("#6F6F6F"),
		OnSecondary:  lipgloss.Color("#FFFFFF"),
		Positive:     lipgloss.Color("#42BE65"),
		Notice:       lipgloss.Color("#F1C21B"),
		Negative:     lipgloss.Color("#FF8389"),
	}
)
