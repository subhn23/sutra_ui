package sutra

import (
	"fmt"
	"strings"

	"charm.land/lipgloss/v2"
)

// Card is a bordered panel. It also serves as sheet and drawer content.
type Card struct{ Title, Body string }

// View implements Static.
func (x Card) View(c Context) string {
	body := text(c).Render(x.Body)
	if x.Title != "" {
		body = lines(strong(c).Render(x.Title), body)
	}
	return box(c, body)
}

// Notice is an inline message with a status bar on its leading edge.
type Notice struct {
	Status         Status
	Title, Message string
}

// View implements Static.
func (x Notice) View(c Context) string {
	body := x.Status.symbol() + " " + x.Title
	body = lipgloss.NewStyle().Bold(true).Foreground(c.P.Text).Render(body)
	if x.Message != "" {
		body = lines(body, text(c).Render(x.Message))
	}
	s := lipgloss.NewStyle().Border(lipgloss.ThickBorder(), false, false, false, true).
		BorderForeground(x.Status.style(c.P).GetForeground()).PaddingLeft(1)
	if c.Width > 0 {
		s = s.Width(c.Width)
	}
	return s.Render(body)
}

// Progress is a bar; a negative Value means the amount is unknown.
type Progress struct {
	Label string
	Value float64
}

// View implements Static.
func (x Progress) View(c Context) string {
	w := max(c.Width-6, 4)
	if x.Value < 0 {
		return lines(subtle(c).Render(fit(c, x.Label)), accent(c).Render(strings.Repeat("▒", w))+" …")
	}
	v := min(x.Value, 1)
	n := int(v * float64(w))
	return lines(
		subtle(c).Render(fit(c, x.Label)),
		accent(c).Render(strings.Repeat("█", n))+subtle(c).Render(strings.Repeat("░", w-n))+fmt.Sprintf(" %3.0f%%", v*100),
	)
}

// Spinner turns when the caller advances Frame.
type Spinner struct {
	Label string
	Frame int
}

// View implements Static.
func (x Spinner) View(c Context) string {
	f := []string{"▖", "▘", "▝", "▗"}
	return accent(c).Render(f[x.Frame%len(f)]) + " " + text(c).Render(fit(less(c, 2), x.Label))
}

// Meter is a segmented strength bar.
type Meter struct {
	Segments, Filled int
	Status           Status
}

// View implements Static.
func (x Meter) View(c Context) string {
	filled := clamp(x.Filled, 0, x.Segments)
	return x.Status.style(c.P).Render(strings.Repeat("■ ", filled)) +
		subtle(c).Render(strings.Repeat("□ ", x.Segments-filled)) +
		fmt.Sprintf("%d/%d", filled, x.Segments)
}

// Tag is a small label.
type Tag struct {
	Label  string
	Status Status
}

// View implements Static.
func (x Tag) View(c Context) string {
	return x.Status.style(c.P).Render("[" + fit(less(c, 2), x.Status.symbol()+" "+x.Label) + "]")
}

// Badge is a count.
type Badge struct{ Count int }

// View implements Static.
func (x Badge) View(c Context) string {
	if x.Count <= 0 {
		return ""
	}
	s := fmt.Sprint(x.Count)
	if x.Count > 99 {
		s = "99+"
	}
	return lipgloss.NewStyle().Background(c.P.Negative).Foreground(c.P.Background).Bold(true).Render(" " + s + " ")
}

// Divider is a horizontal rule.
type Divider struct{}

// View implements Static.
func (Divider) View(c Context) string {
	return lipgloss.NewStyle().Foreground(c.P.Border).Render(strings.Repeat("─", max(c.Width, 1)))
}

// Skeleton stands in for content that is loading.
type Skeleton struct{ Lines int }

// View implements Static.
func (x Skeleton) View(c Context) string {
	var out []string
	for range max(x.Lines, 1) {
		out = append(out, subtle(c).Render(strings.Repeat("░", max(c.Width, 4))))
	}
	return lines(out...)
}

// Persona is initials, a name and a line of detail.
type Persona struct{ Name, Detail string }

// Initials returns up to two initials, or "?".
func Initials(name string) string {
	var out []rune
	for _, part := range strings.Fields(name) {
		out = append(out, []rune(strings.ToUpper(part))[0])
		if len(out) == 2 {
			break
		}
	}
	if len(out) == 0 {
		return "?"
	}
	return string(out)
}

// View implements Static.
func (x Persona) View(c Context) string {
	s := "[" + Initials(x.Name) + "] " + x.Name
	if x.Detail != "" {
		s += " · " + x.Detail
	}
	return text(c).Render(fit(c, s))
}

// Breadcrumb is the path to the current page.
type Breadcrumb []string

// View implements Static.
func (x Breadcrumb) View(c Context) string {
	if len(x) == 0 {
		return ""
	}
	s := strings.Join(x[:len(x)-1], " / ")
	if s != "" {
		s += " / "
	}
	last := x[len(x)-1]
	return accent(c).Render(s) + strong(c).Render(last)
}

// Header is a page title with a rule below.
type Header struct{ Title, Subtitle string }

// View implements Static.
func (x Header) View(c Context) string {
	out := []string{strong(c).Render(fit(c, x.Title))}
	if x.Subtitle != "" {
		out = append(out, subtle(c).Render(fit(c, x.Subtitle)))
	}
	return lines(append(out, Divider{}.View(c))...)
}
