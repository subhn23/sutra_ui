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

// One light and dark palette for each design. See design.go.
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
	RetroLight = Palette{
		Background:   lipgloss.Color("#EFE7D6"),
		Layer:        lipgloss.Color("#F8F2E5"),
		LayerRaised:  lipgloss.Color("#E8DFCB"),
		Border:       lipgloss.Color("#C9BDA3"),
		BorderStrong: lipgloss.Color("#5C5249"),
		Text:         lipgloss.Color("#4A4239"),
		TextSubtle:   lipgloss.Color("#635A4F"),
		Accent:       lipgloss.Color("#7A5A14"),
		OnAccent:     lipgloss.Color("#F8F2E5"),
		AccentText:   lipgloss.Color("#6B4E0F"),
		Focus:        lipgloss.Color("#5C5249"),
		Secondary:    lipgloss.Color("#E8DFCB"),
		OnSecondary:  lipgloss.Color("#4A4239"),
		Positive:     lipgloss.Color("#3F6B4D"),
		Notice:       lipgloss.Color("#7A5A14"),
		Negative:     lipgloss.Color("#9C4438"),
	}
	RetroDark = Palette{
		Background:   lipgloss.Color("#25221E"),
		Layer:        lipgloss.Color("#2F2B26"),
		LayerRaised:  lipgloss.Color("#3A352F"),
		Border:       lipgloss.Color("#4A443B"),
		BorderStrong: lipgloss.Color("#8A8071"),
		Text:         lipgloss.Color("#E0D6C4"),
		TextSubtle:   lipgloss.Color("#B9AF9F"),
		Accent:       lipgloss.Color("#C9A95F"),
		OnAccent:     lipgloss.Color("#1F1C18"),
		AccentText:   lipgloss.Color("#D9BC76"),
		Focus:        lipgloss.Color("#E0D6C4"),
		Secondary:    lipgloss.Color("#3A352F"),
		OnSecondary:  lipgloss.Color("#E0D6C4"),
		Positive:     lipgloss.Color("#8FC09B"),
		Notice:       lipgloss.Color("#D9B066"),
		Negative:     lipgloss.Color("#E59585"),
	}
)
