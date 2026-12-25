package sutra

import (
	"image/color"
	"strings"

	"charm.land/lipgloss/v2"
)

// Design is what a look varies in a terminal: its palettes, the corners of
// boxes, their shadow and the fill of the primary action. Fonts and movement
// belong to the terminal, so no design can set them.
type Design struct {
	Name        string
	Light, Dark Palette

	// Rounded draws resting boxes with round corners.
	Rounded bool
	// Shadow draws a hard shadow below and to the right of boxes.
	Shadow bool

	primaryLight, onPrimaryLight color.Color
	primaryDark, onPrimaryDark   color.Color
}

// The designs. A Context with no Design is drawn as Sharp.
var (
	Sharp = Design{Name: "sharp", Light: Light, Dark: Dark}
	Retro = Design{
		Name: "retro", Light: RetroLight, Dark: RetroDark,
		Rounded: true, Shadow: true,
		primaryLight: lipgloss.Color("#E3C27A"), onPrimaryLight: lipgloss.Color("#3F3831"),
		primaryDark: lipgloss.Color("#B99A55"), onPrimaryDark: lipgloss.Color("#1F1C18"),
	}
)

// Palette picks the light or dark colours.
func (d Design) Palette(dark bool) Palette {
	if dark {
		return d.Dark
	}
	return d.Light
}

// primary is the fill and text of the main action. A palette that is not one of
// the design's own uses its accent.
func (d Design) primary(p Palette) (fill, on color.Color) {
	switch {
	case d.primaryLight != nil && p == d.Light:
		return d.primaryLight, d.onPrimaryLight
	case d.primaryDark != nil && p == d.Dark:
		return d.primaryDark, d.onPrimaryDark
	}
	return p.Accent, p.OnAccent
}

// shadow adds a hard shadow to a drawn box, one column right and one row down.
func shadow(p Palette, box string) string {
	ink := lipgloss.NewStyle().Foreground(p.BorderStrong)
	rows := strings.Split(box, "\n")
	width := lipgloss.Width(box)
	for i := 1; i < len(rows); i++ {
		rows[i] += ink.Render("▌")
	}
	// The first row has no shadow beside it, which is what offsets it.
	rows[0] += " "
	return lines(append(rows, " "+ink.Render(strings.Repeat("▀", width)))...)
}
