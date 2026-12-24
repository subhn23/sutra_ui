// Command demo shows the Sutra terminal components.
package main

import (
	"fmt"
	"os"
	"time"

	tea "charm.land/bubbletea/v2"
	sutra "github.com/subhn23/sutra_ui/tui"
)

type model struct {
	palette sutra.Palette
	nav     *sutra.Scaffold
	pages   []*sutra.Form
	picker  *sutra.Picker
	width   int
	quit    bool
}

func newModel() *model {
	m := &model{
		palette: sutra.Dark,
		nav:     &sutra.Scaffold{Destinations: []string{"Controls", "Inputs", "Data"}},
		width:   80,
	}
	m.pages = []*sutra.Form{
		{Widgets: []sutra.Widget{
			&sutra.Button{Label: "Save"},
			&sutra.Checkbox{Label: "Pin"},
			&sutra.Switch{Label: "Sync"},
			&sutra.Choice{Options: []string{"System", "Light", "Dark"}, Inline: true},
			&sutra.Slider{Label: "Length", Value: 20, Max: 64},
			&sutra.Rating{Label: "Score", Value: 3, Max: 5},
		}},
		{Widgets: []sutra.Widget{
			&sutra.Input{Label: "Name", Placeholder: "Your name"},
			&sutra.Input{Label: "Password", Secret: true},
			&sutra.Calendar{Selected: time.Now()},
			&sutra.TimePicker{Label: "Time", Hour: 9, Minute: 30},
		}},
		{Widgets: []sutra.Widget{
			&sutra.Table{Columns: []string{"Name", "Kind"}, Rows: [][]string{{"Mail", "Login"}, {"Bank", "Card"}, {"Wi-Fi", "Note"}}, PageSize: 2},
			&sutra.Tree{Nodes: []*sutra.Node{{Label: "Vault", Open: true, Children: []*sutra.Node{{Label: "Logins"}, {Label: "Cards"}}}}},
			&sutra.Reorderable{Items: []string{"First", "Second", "Third"}},
		}},
	}
	m.picker = &sutra.Picker{Commands: []sutra.Command{
		{Label: "Light theme", Run: func() { m.palette = sutra.Light }},
		{Label: "Dark theme", Run: func() { m.palette = sutra.Dark }},
		{Label: "Quit", Run: func() { m.quit = true }},
	}}
	return m
}

func (m *model) Init() tea.Cmd { return tea.RequestBackgroundColor }

func (m *model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		m.width = msg.Width
	case tea.BackgroundColorMsg:
		if !msg.IsDark() {
			m.palette = sutra.Light
		}
	case tea.KeyPressMsg:
		switch {
		case msg.String() == "ctrl+c":
			return m, tea.Quit
		case m.picker.Update(msg):
		case msg.String() == "ctrl+k":
			m.picker.Open = true
		case m.nav.Update(msg):
		default:
			m.pages[m.nav.Selected].Update(msg)
		}
	}
	if m.quit {
		return m, tea.Quit
	}
	return m, nil
}

func (m *model) View() tea.View {
	c := sutra.Context{P: m.palette, Width: m.width, Focused: true}
	inner := c
	inner.Width = min(m.nav.BodyWidth(m.width), 60)
	body := m.pages[m.nav.Selected].View(inner)
	if m.picker.Open {
		body = m.picker.View(inner)
	}
	help := "Tab move · Ctrl+←/→ or Ctrl+P/N page · Ctrl+K commands · Ctrl+C quit"
	v := tea.NewView(m.nav.Frame(c, body) + "\n\n" + help)
	v.AltScreen = true
	return v
}

func main() {
	if _, err := tea.NewProgram(newModel()).Run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
