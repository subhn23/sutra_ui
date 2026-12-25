// Package sutra is the terminal edition of Sutra UI: bordered, in one of several
// designs, keyboard first, and never dependent on colour alone.
//
// Widgets hold their own state, take key presses through Update and draw
// themselves with View. They plug into any Bubble Tea v2 model.
package sutra

import (
	"strings"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

// Context is what a widget needs to draw itself.
type Context struct {
	P       Palette
	Width   int
	Focused bool
	// Design is the look. The zero value draws as Sharp; set P to match it.
	Design Design
}

// Widget is a focusable component. Update reports whether it used the key.
type Widget interface {
	Update(tea.KeyPressMsg) bool
	View(Context) string
}

// Static is a component that only draws.
type Static interface {
	View(Context) string
}

// Status gives colour its meaning. Each also has a symbol, for terminals and
// people without colour.
type Status int

// The four statuses.
const (
	Info Status = iota
	Success
	Warning
	Error
)

func (s Status) symbol() string { return [...]string{"i", "✓", "!", "✗"}[s] }

func (s Status) style(p Palette) lipgloss.Style {
	c := p.AccentText
	switch s {
	case Success:
		c = p.Positive
	case Warning:
		c = p.Notice
	case Error:
		c = p.Negative
	}
	return lipgloss.NewStyle().Foreground(c)
}

func text(c Context) lipgloss.Style    { return lipgloss.NewStyle().Foreground(c.P.Text) }
func subtle(c Context) lipgloss.Style  { return lipgloss.NewStyle().Foreground(c.P.TextSubtle) }
func accent(c Context) lipgloss.Style  { return lipgloss.NewStyle().Foreground(c.P.AccentText) }
func strong(c Context) lipgloss.Style  { return text(c).Bold(true) }
func inverse(c Context) lipgloss.Style { return lipgloss.NewStyle().Reverse(true).Bold(true) }

// fit cuts s to the context width, ending with an ellipsis.
func fit(c Context, s string) string {
	if c.Width <= 0 || lipgloss.Width(s) <= c.Width {
		return s
	}
	r := []rune(s)
	for len(r) > 0 && lipgloss.Width(string(r))+1 > c.Width {
		r = r[:len(r)-1]
	}
	return string(r) + "…"
}

// less narrows the context by n columns, for a prefix drawn beside the text.
func less(c Context, n int) Context {
	if c.Width > 0 {
		c.Width = max(c.Width-n, 1)
	}
	return c
}

// cursor marks the focused row with a bar, the terminal form of the
// selection bar.
func cursor(c Context, here bool) string {
	if here && c.Focused {
		return accent(c).Render("▌")
	}
	return " "
}

// box draws a border, heavier when focused, in the shape of the design.
func box(c Context, body string) string {
	border, colour := lipgloss.NormalBorder(), c.P.Border
	if c.Design.Rounded {
		border, colour = lipgloss.RoundedBorder(), c.P.BorderStrong
	}
	if c.Focused {
		border, colour = lipgloss.ThickBorder(), c.P.Focus
	}
	s := lipgloss.NewStyle().Border(border).BorderForeground(colour).Padding(0, 1)
	width := c.Width
	if c.Design.Shadow && width > 0 {
		width = max(width-1, 1)
	}
	if width > 0 {
		s = s.Width(width)
	}
	if c.Design.Shadow {
		return shadow(c.P, s.Render(body))
	}
	return s.Render(body)
}

func lines(s ...string) string { return strings.Join(s, "\n") }

func clamp(v, lo, hi int) int { return max(lo, min(v, hi)) }
