package sutra

import (
	"strings"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

// Form moves focus between widgets with Tab and Shift+Tab, and passes every
// other key to the focused one. It also serves as a toolbar.
type Form struct {
	Widgets []Widget
	Focus   int
}

// Update implements Widget.
func (f *Form) Update(k tea.KeyPressMsg) bool {
	n := len(f.Widgets)
	if n == 0 {
		return false
	}
	switch k.String() {
	case "tab":
		f.Focus = (f.Focus + 1) % n
		return true
	case "shift+tab":
		f.Focus = (f.Focus + n - 1) % n
		return true
	}
	return f.Widgets[f.Focus].Update(k)
}

// View implements Widget.
func (f *Form) View(c Context) string {
	var out []string
	for i, w := range f.Widgets {
		inner := c
		inner.Focused = c.Focused && i == f.Focus
		out = append(out, w.View(inner))
	}
	return lines(out...)
}

// Dialog is a titled question. Escape cancels; arrows choose an action.
type Dialog struct {
	Title, Body string
	Actions     []string
	Selected    int
	Open        bool
	// OnClose receives the chosen action, or -1 when cancelled.
	OnClose func(int)
}

func (d *Dialog) close(i int) {
	d.Open = false
	if d.OnClose != nil {
		d.OnClose(i)
	}
}

// Update implements Widget. An open dialog takes every key.
func (d *Dialog) Update(k tea.KeyPressMsg) bool {
	if !d.Open {
		return false
	}
	switch k.String() {
	case "esc":
		d.close(-1)
	case "enter":
		d.close(d.Selected)
	case "left", "shift+tab":
		d.Selected = max(d.Selected-1, 0)
	case "right", "tab":
		d.Selected = max(min(d.Selected+1, len(d.Actions)-1), 0)
	}
	return true
}

// View implements Widget.
func (d *Dialog) View(c Context) string {
	if !d.Open {
		return ""
	}
	var actions []string
	for i, a := range d.Actions {
		if i == d.Selected {
			actions = append(actions, inverse(c).Render("["+a+"]"))
		} else {
			actions = append(actions, text(c).Render(" "+a+" "))
		}
	}
	c.Focused = true
	return box(c, lines(strong(c).Render(d.Title), "", text(c).Render(d.Body), "", strings.Join(actions, " ")))
}

// Command is an entry in a Palette.
type Command struct {
	Label string
	Run   func()
}

// Picker is a filterable command palette: type to filter, Enter to run.
type Picker struct {
	Commands []Command
	Open     bool
	query    Input
	at       int
}

func (p *Picker) matches() (out []Command) {
	q := strings.ToLower(p.query.Value)
	for _, c := range p.Commands {
		if strings.Contains(strings.ToLower(c.Label), q) {
			out = append(out, c)
		}
	}
	return out
}

// Update implements Widget. An open palette takes every key.
func (p *Picker) Update(k tea.KeyPressMsg) bool {
	if !p.Open {
		return false
	}
	switch k.String() {
	case "esc":
		p.close()
	case "up":
		p.at = max(p.at-1, 0)
	case "down":
		p.at = max(min(p.at+1, len(p.matches())-1), 0)
	case "enter":
		if m := p.matches(); p.at < len(m) {
			p.close()
			if m[p.at].Run != nil {
				m[p.at].Run()
			}
		}
	default:
		if p.query.Update(k) {
			p.at = 0
		}
	}
	return true
}

func (p *Picker) close() {
	p.Open, p.query.Value, p.at = false, "", 0
}

// View implements Widget.
func (p *Picker) View(c Context) string {
	if !p.Open {
		return ""
	}
	c.Focused = true
	p.query.Label = "Commands (Esc closes)"
	out := []string{p.query.View(c)}
	m := p.matches()
	if len(m) == 0 {
		out = append(out, subtle(c).Render(" No matching commands"))
	}
	for i, cmd := range m {
		mark := "  "
		if i == p.at {
			mark = "› "
		}
		out = append(out, cursor(c, i == p.at)+text(c).Render(fit(less(c, 1), mark+cmd.Label)))
	}
	return lines(out...)
}

// Size classes, the terminal counterparts of compact, medium and expanded.
const (
	MediumColumns   = 80
	ExpandedColumns = 120
)

// Scaffold adapts navigation to the terminal width: a top bar when narrow and
// a sidebar otherwise. Ctrl+Left and Ctrl+Right change destination.
type Scaffold struct {
	Destinations []string
	Selected     int
}

// Update implements Widget.
func (s *Scaffold) Update(k tea.KeyPressMsg) bool {
	switch k.String() {
	case "ctrl+left", "ctrl+p":
		s.Selected = max(s.Selected-1, 0)
	case "ctrl+right", "ctrl+n":
		s.Selected = max(min(s.Selected+1, len(s.Destinations)-1), 0)
	default:
		return false
	}
	return true
}

// BodyWidth is the space left for content at a terminal width.
func (s *Scaffold) BodyWidth(width int) int {
	switch {
	case width >= ExpandedColumns:
		return width - 27
	case width >= MediumColumns:
		return width - 17
	}
	return width
}

// Frame places body beside or below the navigation.
func (s *Scaffold) Frame(c Context, body string) string {
	side := c.Width - s.BodyWidth(c.Width)
	var nav []string
	for i, d := range s.Destinations {
		style, mark := subtle(c), " "
		if i == s.Selected {
			style, mark = strong(c), "▌"
		}
		label := d
		if side > 0 {
			label = fit(Context{Width: side - 3}, d)
		}
		nav = append(nav, accent(c).Render(mark)+style.Render(label))
	}
	if side == 0 {
		bar := lipgloss.NewStyle().Width(c.Width).Render(strings.Join(nav, "  "))
		return lines(bar, Divider{}.View(c), body)
	}
	left := lipgloss.NewStyle().Width(side-1).Height(lipgloss.Height(body)).
		Border(lipgloss.NormalBorder(), false, true, false, false).
		BorderForeground(c.P.Border).Render(lines(nav...))
	return lipgloss.JoinHorizontal(lipgloss.Top, left, " ", body)
}

// TwoPane shows list and detail side by side when wide, otherwise one.
func TwoPane(c Context, list, detail string, showDetail bool) string {
	if c.Width < ExpandedColumns {
		if showDetail {
			return detail
		}
		return list
	}
	left := lipgloss.NewStyle().Width(40).
		Border(lipgloss.NormalBorder(), false, true, false, false).
		BorderForeground(c.P.Border).Render(list)
	return lipgloss.JoinHorizontal(lipgloss.Top, left, " ", detail)
}
