// Command demo shows the Sutra terminal components.
package main

import (
	"flag"
	"fmt"
	"os"
	"time"

	tea "charm.land/bubbletea/v2"
	sutra "github.com/subhn23/sutra_ui/tui"
)

type model struct {
	design sutra.Design
	dark   bool
	nav    *sutra.Scaffold
	pages  []*sutra.Form
	picker *sutra.Picker
	upload *sutra.FileUpload
	width  int
	quit   bool
}

func newModel() *model {
	m := &model{
		design: sutra.Sharp,
		dark:   true,
		nav:    &sutra.Scaffold{Destinations: []string{"Controls", "Inputs", "Data", "Calendar", "Files", "Forms"}},
		width:  80,
	}
	upload := &sutra.FileUpload{Label: "Attachments"}
	m.upload = upload
	name := &sutra.Input{Label: "Name"}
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
			&sutra.SearchSelect{Label: "Owner", Multiple: true, Options: []sutra.Option{
				{Value: "1", Label: "Asha", Group: "Admin"}, {Value: "2", Label: "Ravi", Group: "Staff"},
			}},
			&sutra.DataGrid{Selectable: true, PageSize: 2, Columns: []sutra.GridColumn{
				{Title: "Name", Width: 14, Pinned: true, Sortable: true},
				{Title: "Uses", Width: 8, Numeric: true, Sortable: true},
				{Title: "Kind", Width: 12, Sortable: true},
			}, Rows: [][]string{{"Mail", "30", "Login"}, {"Bank", "9", "Card"}, {"Wi-Fi", "100", "Note"}}},
			&sutra.Tree{Nodes: []*sutra.Node{{Label: "Vault", Open: true, Children: []*sutra.Node{{Label: "Logins"}, {Label: "Cards"}}}}},
			&sutra.Reorderable{Items: []string{"First", "Second", "Third"}},
		}},
		{Widgets: []sutra.Widget{
			&sutra.EventCalendar{Date: time.Now(), Events: []sutra.Event{
				{Title: "Standup", Start: time.Now(), End: time.Now().Add(time.Hour)},
			}},
		}},
		{Widgets: []sutra.Widget{
			upload,
			&sutra.DateRange{Cursor: time.Now()},
			&sutra.TreeTable{Columns: []sutra.GridColumn{
				{Title: "Account", Width: 24, Sortable: true},
				{Title: "Total", Width: 10, Numeric: true, Sortable: true},
			}, Rows: []*sutra.TreeRow{
				{Cells: []string{"Assets", "30"}, Open: true, Children: []*sutra.TreeRow{{Cells: []string{"Cash", "20"}}}},
				{Cells: []string{"Debts", "5"}},
			}},
		}},
		{Widgets: []sutra.Widget{
			&sutra.ValueHelp{Label: "Supplier", Columns: []string{"Code", "Name"}, Rows: [][]string{{"S01", "Acme"}, {"S02", "Bharat"}}},
			&sutra.Wizard{Steps: []sutra.WizardStep{
				{Title: "Account", Content: name, Validate: func() string {
					if name.Value == "" {
						return "Name is required"
					}
					return ""
				}},
				{Title: "Confirm", Content: &sutra.Checkbox{Label: "I agree"}},
			}},
		}},
	}
	m.picker = &sutra.Picker{Commands: []sutra.Command{
		{Label: "Light theme", Run: func() { m.dark = false }},
		{Label: "Dark theme", Run: func() { m.dark = true }},
		{Label: "Sharp design", Run: func() { m.design = sutra.Sharp }},
		{Label: "Retro design", Run: func() { m.design = sutra.Retro }},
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
		m.dark = msg.IsDark()
	case tea.PasteMsg:
		// A file dropped onto the terminal arrives as a paste of its path.
		if m.nav.Selected == 4 {
			m.upload.Add(msg.Content)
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
	c := sutra.Context{P: m.design.Palette(m.dark), Design: m.design, Width: m.width, Focused: true}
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
	retro := flag.Bool("retro", false, "start in the retro design")
	flag.Parse()
	m := newModel()
	if *retro {
		m.design = sutra.Retro
	}
	if _, err := tea.NewProgram(m).Run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
