package sutra

import (
	"cmp"
	"fmt"
	"slices"
	"strconv"
	"strings"

	tea "charm.land/bubbletea/v2"
)

// EmptyState says why there is nothing to show and what to do next.
type EmptyState struct {
	Status         Status
	Title, Message string
	Hint           string // the key to press, such as "n: new invoice"
}

// View implements Static.
func (x EmptyState) View(c Context) string {
	centre := func(s string) string {
		if c.Width <= 0 {
			return s
		}
		pad := max((c.Width-len([]rune(s)))/2, 0)
		return strings.Repeat(" ", pad) + s
	}
	out := []string{
		x.Status.style(c.P).Render(centre("[" + x.Status.symbol() + "]")),
		strong(c).Render(centre(fit(c, x.Title))),
	}
	if x.Message != "" {
		out = append(out, subtle(c).Render(centre(fit(c, x.Message))))
	}
	if x.Hint != "" {
		out = append(out, accent(c).Render(centre(fit(c, x.Hint))))
	}
	return lines(out...)
}

// ViewField is a field that can be sorted, grouped or filtered by.
type ViewField struct {
	Key, Label string
	Values     []string // offered as filters
}

// Settings says how a list is sorted, grouped and filtered.
type Settings struct {
	SortBy, GroupBy string
	Descending      bool
	Filters         map[string][]string // values to keep; none keeps all
}

func (s Settings) clone() Settings {
	f := map[string][]string{}
	for k, v := range s.Filters {
		f[k] = slices.Clone(v)
	}
	s.Filters = f
	return s
}

// Group is one named run of rows. The name is empty without grouping.
type Group struct {
	Name string
	Rows []map[string]string
}

// Apply filters, sorts and groups rows. Values that are all numbers sort as
// numbers.
func (s Settings) Apply(rows []map[string]string) []Group {
	var kept []map[string]string
next:
	for _, r := range rows {
		for k, values := range s.Filters {
			if len(values) > 0 && !slices.Contains(values, r[k]) {
				continue next
			}
		}
		kept = append(kept, r)
	}
	if s.SortBy != "" {
		slices.SortStableFunc(kept, func(a, b map[string]string) int {
			l, r := a[s.SortBy], b[s.SortBy]
			n := cmp.Compare(strings.ToLower(l), strings.ToLower(r))
			lv, le := strconv.ParseFloat(l, 64)
			rv, re := strconv.ParseFloat(r, 64)
			if le == nil && re == nil {
				n = cmp.Compare(lv, rv)
			}
			if s.Descending {
				return -n
			}
			return n
		})
	}
	var out []Group
	at := map[string]int{}
	for _, r := range kept {
		name := ""
		if s.GroupBy != "" {
			name = r[s.GroupBy]
		}
		i, seen := at[name]
		if !seen {
			i = len(out)
			at[name] = i
			out = append(out, Group{Name: name})
		}
		out[i].Rows = append(out[i].Rows, r)
	}
	return out
}

// ViewSettings is the sort, group and filter dialog. Up/down move, Space
// chooses, Enter applies, Esc cancels and r resets.
type ViewSettings struct {
	Sorts, Groups, Filters []ViewField
	Value                  Settings
	Open                   bool
	OnApply                func(Settings)

	draft   Settings
	started bool
	at      int
}

type choice struct {
	head, label string
	on          bool
	pick        func()
}

func (x *ViewSettings) start() {
	if !x.started {
		x.draft, x.started, x.at = x.Value.clone(), true, 0
	}
}

func (x *ViewSettings) choices() (out []choice) {
	d := &x.draft
	radio := func(head, none string, fields []ViewField, target *string) {
		if len(fields) == 0 {
			return
		}
		for _, f := range append([]ViewField{{Key: "", Label: none}}, fields...) {
			out = append(out, choice{head, f.Label, *target == f.Key, func() { *target = f.Key }})
		}
	}
	radio("Sort by", "Original order", x.Sorts, &d.SortBy)
	if len(x.Sorts) > 0 {
		out = append(out, choice{"Sort by", "Descending", d.Descending, func() { d.Descending = !d.Descending }})
	}
	radio("Group by", "No grouping", x.Groups, &d.GroupBy)
	for _, f := range x.Filters {
		for _, v := range f.Values {
			on := slices.Contains(d.Filters[f.Key], v)
			out = append(out, choice{"Filter by " + f.Label, v, on, func() {
				if i := slices.Index(d.Filters[f.Key], v); i >= 0 {
					d.Filters[f.Key] = slices.Delete(d.Filters[f.Key], i, i+1)
				} else {
					d.Filters[f.Key] = append(d.Filters[f.Key], v)
				}
			}})
		}
	}
	return out
}

// Update implements Widget. An open dialog takes every key.
func (x *ViewSettings) Update(k tea.KeyPressMsg) bool {
	if !x.Open {
		return false
	}
	x.start()
	all := x.choices()
	switch k.String() {
	case "up":
		x.at = max(x.at-1, 0)
	case "down":
		x.at = max(min(x.at+1, len(all)-1), 0)
	case "space":
		if x.at < len(all) {
			all[x.at].pick()
		}
	case "r":
		x.draft = Settings{}.clone()
	case "enter":
		x.Value, x.Open, x.started = x.draft.clone(), false, false
		if x.OnApply != nil {
			x.OnApply(x.Value)
		}
	case "esc":
		x.Open, x.started = false, false
	}
	return true
}

// View implements Widget.
func (x *ViewSettings) View(c Context) string {
	if !x.Open {
		return ""
	}
	x.start()
	c.Focused = true
	out := []string{strong(c).Render("View settings")}
	all := x.choices()
	for i, o := range all {
		if i == 0 || all[i-1].head != o.head {
			out = append(out, subtle(c).Render(fit(c, o.head)))
		}
		mark, style := "[ ] ", text(c)
		if o.on {
			mark = "[✓] "
		}
		if i == x.at {
			style = strong(c)
		}
		out = append(out, cursor(c, i == x.at)+style.Render(fit(less(c, 1), mark+o.label)))
	}
	return lines(append(out, subtle(c).Render(fit(c, "Space choose · Enter apply · Esc cancel · r reset")))...)
}

// WizardStep is one page of a Wizard.
type WizardStep struct {
	Title    string
	Content  Widget
	Validate func() string // what is wrong, or "" to move on
}

// Wizard is a multi-step form. Ctrl+F validates and goes forward, Ctrl+B goes
// back. Other keys go to the step's content.
type Wizard struct {
	Steps    []WizardStep
	At       int
	Done     bool
	OnFinish func()
	error    string
}

// Update implements Widget.
func (x *Wizard) Update(k tea.KeyPressMsg) bool {
	if len(x.Steps) == 0 || x.Done {
		return false
	}
	step := x.Steps[x.At]
	switch k.String() {
	case "ctrl+b":
		x.At, x.error = max(x.At-1, 0), ""
	case "ctrl+f":
		x.error = ""
		if step.Validate != nil {
			x.error = step.Validate()
		}
		switch {
		case x.error != "":
		case x.At < len(x.Steps)-1:
			x.At++
		default:
			x.Done = true
			if x.OnFinish != nil {
				x.OnFinish()
			}
		}
	default:
		return step.Content != nil && step.Content.Update(k)
	}
	return true
}

// View implements Widget.
func (x *Wizard) View(c Context) string {
	if len(x.Steps) == 0 {
		return ""
	}
	step := x.Steps[x.At]
	mark := strings.Repeat("✓", x.At) + "●" + strings.Repeat("○", len(x.Steps)-x.At-1)
	out := []string{
		strong(c).Render(fit(c, fmt.Sprintf("Step %d of %d: %s", x.At+1, len(x.Steps), step.Title))),
		accent(c).Render(mark),
	}
	if step.Content != nil {
		out = append(out, step.Content.View(c))
	}
	if x.error != "" {
		out = append(out, Error.style(c.P).Render(fit(c, "✗ "+x.error)))
	}
	if x.Done {
		out = append(out, Success.style(c.P).Render("✓ Finished"))
	} else {
		out = append(out, subtle(c).Render(fit(c, "Ctrl+F next · Ctrl+B back")))
	}
	return lines(out...)
}

// ValueHelp picks a record by its code: type it and press Enter, or press
// Ctrl+O to search. The first cell of each row is the code.
type ValueHelp struct {
	Label    string
	Columns  []string
	Rows     [][]string
	OnChange func(row []string) // nil when nothing valid is chosen

	chosen      []string
	code, query Input
	open        bool
	at          int
}

// Chosen returns the selected row, or nil.
func (x *ValueHelp) Chosen() []string { return slices.Clone(x.chosen) }

func (x *ValueHelp) choose(row []string) {
	x.chosen = row
	if x.OnChange != nil {
		x.OnChange(x.Chosen())
	}
}

func (x *ValueHelp) matches() (out [][]string) {
	q := strings.ToLower(x.query.Value)
	for _, r := range x.Rows {
		if strings.Contains(strings.ToLower(strings.Join(r, "\x00")), q) {
			out = append(out, r)
		}
	}
	return out
}

// Update implements Widget. While the list is open it takes every key.
func (x *ValueHelp) Update(k tea.KeyPressMsg) bool {
	if x.open {
		m := x.matches()
		switch k.String() {
		case "esc":
			x.open = false
		case "up":
			x.at = max(x.at-1, 0)
		case "down":
			x.at = max(min(x.at+1, len(m)-1), 0)
		case "enter":
			if x.at < len(m) {
				x.open, x.code.Error, x.code.Value = false, "", cell(m[x.at], 0)
				x.choose(m[x.at])
			}
		default:
			if x.query.Update(k) {
				x.at = 0
			}
		}
		return true
	}
	switch k.String() {
	case "ctrl+o":
		x.open, x.at, x.query.Value = true, 0, ""
	case "enter":
		x.code.Error = ""
		typed := strings.TrimSpace(x.code.Value)
		i := slices.IndexFunc(x.Rows, func(r []string) bool { return strings.EqualFold(cell(r, 0), typed) })
		if i >= 0 {
			x.code.Value = cell(x.Rows[i], 0)
			x.choose(x.Rows[i])
			return true
		}
		if typed != "" {
			x.code.Error = "No " + x.Label + " with code " + typed
		}
		x.choose(nil)
	default:
		before := x.code.Value
		used := x.code.Update(k)
		// An edited code no longer stands for the chosen record.
		if x.code.Value != before && x.chosen != nil {
			x.choose(nil)
		}
		return used
	}
	return true
}

// View implements Widget.
func (x *ValueHelp) View(c Context) string {
	x.code.Label = x.Label + " (Ctrl+O searches)"
	x.code.Helper = ""
	if len(x.chosen) > 1 {
		x.code.Helper = strings.Join(x.chosen[1:], " · ")
	}
	if !x.open {
		return x.code.View(c)
	}
	c.Focused = true
	x.query.Label = x.Label + ": search (Esc closes)"
	out := []string{x.query.View(c), strong(c).Render(fit(c, "  "+strings.Join(x.Columns, " · ")))}
	m := x.matches()
	if len(m) == 0 {
		out = append(out, subtle(c).Render(" No results"))
	}
	from, to := rows(x.at, len(m), 8)
	for i := from; i < to; i++ {
		mark := "  "
		if i == x.at {
			mark = "› "
		}
		out = append(out, cursor(c, i == x.at)+text(c).Render(fit(less(c, 1), mark+strings.Join(m[i], " · "))))
	}
	return lines(out...)
}
