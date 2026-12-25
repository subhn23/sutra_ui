package sutra

import (
	"regexp"
	"strings"
	"testing"
	"time"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

var keys = map[string]rune{
	"enter": tea.KeyEnter, "tab": tea.KeyTab, "esc": tea.KeyEscape, "backspace": tea.KeyBackspace,
	"up": tea.KeyUp, "down": tea.KeyDown, "left": tea.KeyLeft, "right": tea.KeyRight,
	"pgup": tea.KeyPgUp, "pgdown": tea.KeyPgDown,
}

// press builds the message Bubble Tea sends for a key.
func press(s string) tea.KeyPressMsg {
	if s == "space" {
		return tea.KeyPressMsg{Code: tea.KeySpace, Text: " "}
	}
	if s == "shift+tab" {
		return tea.KeyPressMsg{Code: tea.KeyTab, Mod: tea.ModShift}
	}
	if rest, ok := strings.CutPrefix(s, "ctrl+"); ok {
		code, named := keys[rest]
		if !named {
			code = []rune(rest)[0]
		}
		return tea.KeyPressMsg{Code: code, Mod: tea.ModCtrl}
	}
	if code, ok := keys[s]; ok {
		return tea.KeyPressMsg{Code: code}
	}
	return tea.KeyPressMsg{Code: []rune(s)[0], Text: s}
}

func send(w Widget, ks ...string) {
	for _, k := range ks {
		w.Update(press(k))
	}
}

var ansi = regexp.MustCompile("\x1b\\[[0-9;]*m")

// plain is what someone without colour sees.
func plain(s string) string { return ansi.ReplaceAllString(s, "") }

func ctx(width int) Context { return Context{P: Light, Width: width, Focused: true} }

func equal[T comparable](t *testing.T, got, want T) {
	t.Helper()
	if got != want {
		t.Errorf("got %v, want %v", got, want)
	}
}

func TestPressMatchesBubbleTea(t *testing.T) {
	for _, k := range []string{"enter", "space", "shift+tab", "ctrl+r", "ctrl+left", "pgup", "a"} {
		equal(t, press(k).String(), k)
	}
}

func TestToggles(t *testing.T) {
	n := 0
	b := &Button{Label: "Save", OnPress: func() { n++ }}
	send(b, "enter", "space", "a")
	equal(t, n, 2)
	b.Disabled = true
	send(b, "enter")
	equal(t, n, 2)
	box, sw := &Checkbox{Label: "Pin"}, &Switch{Label: "Sync"}
	send(box, "space")
	send(sw, "enter")
	equal(t, box.Checked, true)
	equal(t, sw.On, true)
}

func TestChoiceAndSliders(t *testing.T) {
	col := &Choice{Options: []string{"a", "b"}}
	send(col, "down", "down")
	equal(t, col.Selected, 1)
	row := &Choice{Options: []string{"a", "b"}, Inline: true}
	send(row, "right")
	equal(t, row.Selected, 1)

	s := &Slider{Value: 9, Max: 10, By: 5}
	send(s, "right")
	equal(t, s.Value, 10)
	r := &RangeSlider{Lo: 5, Hi: 5, Max: 10}
	send(r, "right")
	equal(t, r.Lo, 5) // bounds cannot cross
	send(r, "space", "right")
	equal(t, r.Hi, 6)
	stars := &Rating{Max: 5}
	send(stars, "right", "right", "left")
	equal(t, stars.Value, 1)
}

func TestInput(t *testing.T) {
	x := &Input{Label: "Key", Secret: true}
	send(x, "h", "é", "x", "backspace")
	equal(t, x.Value, "hé")
	if strings.Contains(plain(x.View(ctx(40))), "hé") {
		t.Error("secret is visible")
	}
	send(x, "ctrl+r")
	if !strings.Contains(plain(x.View(ctx(40))), "hé") {
		t.Error("Ctrl+R should reveal")
	}
	combo := &Input{Suggestions: []string{"Banana"}}
	send(combo, "b", "a", "right")
	equal(t, combo.Value, "Banana")
}

func TestCollections(t *testing.T) {
	picked := ""
	l := &List{Items: []Item{{Title: "a", OnSelect: func() { picked = "a" }}, {Title: "b", OnSelect: func() { picked = "b" }}}}
	send(l, "down", "down", "enter")
	equal(t, picked, "b")

	m := &MultiSelect{Options: []string{"Home", "Work"}}
	send(m, "right", "space")
	equal(t, m.Chosen["Work"], true)

	tree := &Tree{Nodes: []*Node{{Label: "dir", Children: []*Node{{Label: "file"}}}}}
	send(tree, "right", "down")
	equal(t, tree.Selected().Label, "file")

	table := &Table{Columns: []string{"N"}, Rows: [][]string{{"r1"}, {"r2"}, {"r3"}}, PageSize: 2}
	send(table, "right", "right")
	if v := plain(table.View(ctx(40))); !strings.Contains(v, "r3") || strings.Contains(v, "r1") {
		t.Errorf("wrong page:\n%s", v)
	}

	order := &Reorderable{Items: []string{"x", "y"}}
	send(order, "space", "down")
	equal(t, strings.Join(order.Items, ""), "yx")

	acc := &Accordion{Sections: []Section{{"T", "hidden"}}}
	send(acc, "enter")
	equal(t, acc.Open[0], true)
}

func TestDates(t *testing.T) {
	day := func(m time.Month, d int) time.Time { return time.Date(2024, m, d, 0, 0, 0, 0, time.UTC) }
	c := &Calendar{Selected: day(time.January, 31)}
	send(c, "pgdown")
	equal(t, c.Selected, day(time.February, 29))
	send(c, "right")
	equal(t, c.Selected, day(time.March, 1))
	tp := &TimePicker{}
	send(tp, "down", "right", "up")
	equal(t, tp.Hour, 23)
	equal(t, tp.Minute, 1)
}

func TestFormDialogPickerScaffold(t *testing.T) {
	a, b := &Checkbox{}, &Checkbox{}
	f := &Form{Widgets: []Widget{a, b}}
	send(f, "tab", "space", "shift+tab")
	equal(t, a.Checked, false)
	equal(t, b.Checked, true)
	equal(t, f.Focus, 0)

	got := 99
	d := &Dialog{Actions: []string{"Keep", "Delete"}, Open: true, OnClose: func(i int) { got = i }}
	send(d, "esc")
	equal(t, got, -1)
	d.Open = true
	send(d, "right", "enter")
	equal(t, got, 1)

	ran := ""
	p := &Picker{Open: true, Commands: []Command{{"New", func() { ran = "new" }}, {"Lock", func() { ran = "lock" }}}}
	send(p, "l", "o", "enter")
	equal(t, ran, "lock")
	equal(t, p.Open, false)

	s := &Scaffold{Destinations: []string{"A", "B"}}
	s.Update(press("ctrl+right"))
	s.Update(press("ctrl+right"))
	equal(t, s.Selected, 1)
	equal(t, s.BodyWidth(60), 60)
	equal(t, s.BodyWidth(100), 83)
}

func catalogue() map[string]Static {
	long := strings.Repeat("a long label ", 6)
	return map[string]Static{
		"button":      &Button{Label: long, Kind: Tertiary},
		"checkbox":    &Checkbox{Label: long, Checked: true},
		"switch":      &Switch{Label: long},
		"choice":      &Choice{Label: "L", Options: []string{long, "b"}},
		"segmented":   &Choice{Options: []string{"System", "Light", "Dark", "High contrast"}, Inline: true},
		"input":       &Input{Label: long, Value: long, Error: long},
		"slider":      &Slider{Label: long, Value: 3, Max: 10},
		"range":       &RangeSlider{Label: long, Lo: 1, Hi: 5, Max: 10},
		"rating":      &Rating{Label: long, Value: 3, Max: 5},
		"list":        &List{Items: []Item{{Title: long, Detail: long}}},
		"multiselect": &MultiSelect{Label: "L", Options: []string{"alpha", "bravo", "charlie", "delta", "echo"}},
		"tree":        &Tree{Nodes: []*Node{{Label: long, Open: true, Children: []*Node{{Label: long}}}}},
		"table":       &Table{Columns: []string{"Name", "Kind"}, Rows: [][]string{{long, long}}, PageSize: 5},
		"accordion":   &Accordion{Sections: []Section{{long, long}}, Open: map[int]bool{0: true}},
		"stepper":     &Stepper{Steps: []Section{{long, long}}},
		"carousel":    &Carousel{Slides: []string{long}},
		"reorderable": &Reorderable{Items: []string{long}},
		"calendar":    &Calendar{Selected: time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC)},
		"time":        &TimePicker{Label: long},
		"card":        Card{Title: long, Body: long},
		"notice":      Notice{Status: Error, Title: long, Message: long},
		"progress":    Progress{Label: long, Value: 0.5},
		"spinner":     Spinner{Label: long},
		"meter":       Meter{Segments: 4, Filled: 2},
		"tag":         Tag{Label: long},
		"badge":       Badge{Count: 120},
		"divider":     Divider{},
		"skeleton":    Skeleton{Lines: 2},
		"persona":     Persona{Name: "Asha Rao", Detail: long},
		"breadcrumb":  Breadcrumb{"Home", "Vault"},
		"header":      Header{Title: long, Subtitle: long},
		"dialog":      &Dialog{Title: "T", Body: long, Actions: []string{"OK"}, Open: true},
		"picker":      &Picker{Open: true, Commands: []Command{{Label: long}}},
		"form":        &Form{Widgets: []Widget{&Checkbox{Label: long}}},
		"daterange":   &DateRange{Cursor: time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC), Start: time.Date(2026, 12, 2, 0, 0, 0, 0, time.UTC)},
		"upload":      &FileUpload{Label: long, Files: []UploadFile{{Name: long, Size: 1 << 30, Error: long}}},
		"treetable":   sampleTree(),
		"empty":       EmptyState{Title: long, Message: long, Hint: long},
		"settings":    &ViewSettings{Open: true, Filters: []ViewField{{Key: "k", Label: long, Values: []string{long}}}},
		"wizard":      &Wizard{Steps: []WizardStep{{Title: long, Content: &Checkbox{Label: long}}}},
		"valuehelp":   &ValueHelp{Label: long, open: true, Columns: []string{long}, Rows: [][]string{{long, long}}},
		"select":      &SearchSelect{Label: long, Options: []Option{{Value: "1", Label: long, Group: long}}},
		"grid":        &DataGrid{Selectable: true, PageSize: 2, Columns: []GridColumn{{Title: long, Width: 30, Pinned: true, Sortable: true}, {Title: long, Width: 50}}, Rows: [][]string{{long, long}}},
		"month":       &EventCalendar{Date: time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC), Events: sample()},
		"week":        &EventCalendar{Date: time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC), Events: sample(), Shows: Week},
	}
}

func TestEveryComponentIsSquareAndFits(t *testing.T) {
	const width = 40
	for name, w := range catalogue() {
		for _, p := range []Palette{Light, Dark} {
			v := w.View(Context{P: p, Width: width, Focused: true})
			if v == "" {
				t.Errorf("%s: empty", name)
			}
			if strings.ContainsAny(v, "╭╮╰╯") {
				t.Errorf("%s: rounded corner", name)
			}
			for _, line := range strings.Split(v, "\n") {
				if n := lipgloss.Width(line); n > width {
					t.Errorf("%s: line is %d wide: %q", name, n, plain(line))
				}
			}
		}
	}
}

func TestRetroFitsAndRoundsBoxes(t *testing.T) {
	const width = 40
	for name, w := range catalogue() {
		for _, dark := range []bool{false, true} {
			v := w.View(Context{P: Retro.Palette(dark), Design: Retro, Width: width, Focused: true})
			if v == "" {
				t.Errorf("%s: empty", name)
			}
			for _, line := range strings.Split(v, "\n") {
				if n := lipgloss.Width(line); n > width {
					t.Errorf("%s: line is %d wide: %q", name, n, plain(line))
				}
			}
		}
	}
}

func TestRetroBoxes(t *testing.T) {
	c := Context{P: Retro.Light, Design: Retro, Width: 20}
	rest := plain(Card{Body: "hi"}.View(c))
	equal(t, rest, "╭─────────────────╮ \n│ hi              │▌\n╰─────────────────╯▌\n ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀")

	// Focus must still show without colour.
	c.Focused = true
	if v := plain(box(c, "hi")); !strings.Contains(v, "┏") {
		t.Errorf("focused box is not heavy: %q", v)
	}
	// A custom palette keeps its own accent for the primary action.
	fill, _ := Retro.primary(Light)
	if fill != Light.Accent {
		t.Error("custom palette lost its accent")
	}
}

// Selection must survive the loss of colour and text attributes.
func TestSelectionIsVisibleWithoutColour(t *testing.T) {
	opts := []string{"a", "b"}
	for name, w := range map[string]Widget{
		"choice":    &Choice{Options: opts},
		"segmented": &Choice{Options: opts, Inline: true},
		"list":      &List{Items: []Item{{Title: "a"}, {Title: "b"}}},
		"tree":      &Tree{Nodes: []*Node{{Label: "a"}, {Label: "b"}}},
		"dialog":    &Dialog{Actions: opts, Open: true},
		"calendar":  &Calendar{Selected: time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC)},
	} {
		c := ctx(40)
		c.Focused = name == "tree" // the tree marks its row with the focus bar
		before := plain(w.View(c))
		send(w, map[bool]string{true: "right", false: "down"}[name == "segmented" || name == "dialog" || name == "calendar"])
		if plain(w.View(c)) == before {
			t.Errorf("%s: moving the selection changed nothing visible", name)
		}
	}
}
