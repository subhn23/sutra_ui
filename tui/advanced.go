package sutra

import (
	"cmp"
	"fmt"
	"slices"
	"strconv"
	"strings"
	"time"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

// Option is one choice in a SearchSelect.
type Option struct {
	Value, Label, Group string
}

// SearchSelect is a searchable list that accepts only listed values. Type to
// filter, Enter to choose.
//
// For results fetched elsewhere, set OnQuery, start the fetch from it, and
// hand the answer to SetResults with the query it belongs to.
type SearchSelect struct {
	Label    string
	Options  []Option
	Multiple bool
	OnQuery  func(string)
	OnChange func([]Option)

	chosen  []Option
	query   Input
	at      int
	loading bool
}

// Chosen returns the selected options.
func (x *SearchSelect) Chosen() []Option { return slices.Clone(x.chosen) }

// SetResults replaces the options. An answer to an old query is ignored.
func (x *SearchSelect) SetResults(query string, found []Option) {
	if query != x.query.Value {
		return
	}
	x.Options, x.at, x.loading = found, 0, false
}

func (x *SearchSelect) matches() []Option {
	q := strings.ToLower(x.query.Value)
	var groups []string
	by := map[string][]Option{}
	for _, o := range x.Options {
		if x.OnQuery == nil && !strings.Contains(strings.ToLower(o.Label), q) {
			continue
		}
		if _, seen := by[o.Group]; !seen {
			groups = append(groups, o.Group)
		}
		by[o.Group] = append(by[o.Group], o)
	}
	var out []Option
	for _, g := range groups {
		out = append(out, by[g]...)
	}
	return out
}

func (x *SearchSelect) index(o Option) int {
	return slices.IndexFunc(x.chosen, func(c Option) bool { return c.Value == o.Value })
}

// Update implements Widget.
func (x *SearchSelect) Update(k tea.KeyPressMsg) bool {
	m := x.matches()
	switch k.String() {
	case "up":
		x.at = max(x.at-1, 0)
	case "down":
		x.at = max(min(x.at+1, len(m)-1), 0)
	case "enter":
		if x.loading || x.at >= len(m) {
			return true
		}
		switch i := x.index(m[x.at]); {
		case !x.Multiple:
			x.chosen = []Option{m[x.at]}
		case i >= 0:
			x.chosen = slices.Delete(x.chosen, i, i+1)
		default:
			x.chosen = append(x.chosen, m[x.at])
		}
		if x.OnChange != nil {
			x.OnChange(x.Chosen())
		}
	default:
		before := x.query.Value
		used := x.query.Update(k)
		if x.query.Value != before {
			x.at = 0
			if x.OnQuery != nil {
				x.loading = true
				x.OnQuery(x.query.Value)
			}
		}
		return used
	}
	return true
}

// View implements Widget.
func (x *SearchSelect) View(c Context) string {
	var names []string
	for _, o := range x.chosen {
		names = append(names, o.Label)
	}
	x.query.Label = x.Label
	if len(names) > 0 {
		x.query.Label += ": " + strings.Join(names, ", ")
	}
	out := []string{x.query.View(c)}
	if !c.Focused {
		return out[0]
	}
	m := x.matches()
	switch {
	case x.loading:
		return lines(out[0], subtle(c).Render(" Loading…"))
	case len(m) == 0:
		return lines(out[0], subtle(c).Render(" No results"))
	}
	from, to := rows(x.at, len(m), 8)
	for i := from; i < to; i++ {
		o := m[i]
		if o.Group != "" && (i == from || m[i-1].Group != o.Group) {
			out = append(out, subtle(c).Render(" "+fit(less(c, 1), o.Group)))
		}
		mark := "  "
		if x.index(o) >= 0 {
			mark = "✓ "
		}
		style := text(c)
		if i == x.at {
			mark, style = "›"+string([]rune(mark)[0]), strong(c)
		}
		out = append(out, cursor(c, i == x.at)+style.Render(fit(less(c, 1), mark+o.Label)))
	}
	return lines(out...)
}

// GridColumn is a column of a DataGrid.
type GridColumn struct {
	Title    string
	Width    int
	Numeric  bool // sorts and aligns as a number
	Pinned   bool // stays while other columns scroll
	Sortable bool
}

// DataGrid is a table with sorting, filtering, selection, pinned columns and
// paging.
//
// Keys: up/down move, left/right choose a column, s sorts by it, space selects
// the row, a selects the page, / filters, pgup/pgdown change page.
type DataGrid struct {
	Columns    []GridColumn
	Rows       [][]string
	PageSize   int
	Selectable bool

	selected  map[int]bool // by position in Rows
	filter    Input
	filtering bool
	sorted    int // column + 1; 0 is the original order
	down      bool
	col, at   int
}

func cell(row []string, i int) string {
	if i < len(row) {
		return row[i]
	}
	return ""
}

// Selected returns the positions in Rows of the selected rows.
func (x *DataGrid) Selected() []int {
	var out []int
	for i := range x.Rows {
		if x.selected[i] {
			out = append(out, i)
		}
	}
	return out
}

// visible returns row positions after filtering and sorting.
func (x *DataGrid) visible() []int {
	q := strings.ToLower(x.filter.Value)
	var out []int
	for i, r := range x.Rows {
		if q == "" || slices.ContainsFunc(r, func(s string) bool { return strings.Contains(strings.ToLower(s), q) }) {
			out = append(out, i)
		}
	}
	if x.sorted > 0 {
		c := x.sorted - 1
		slices.SortStableFunc(out, func(a, b int) int {
			l, r := cell(x.Rows[a], c), cell(x.Rows[b], c)
			var n int
			if x.Columns[c].Numeric {
				lv, _ := strconv.ParseFloat(l, 64)
				rv, _ := strconv.ParseFloat(r, 64)
				n = cmp.Compare(lv, rv)
			} else {
				n = cmp.Compare(strings.ToLower(l), strings.ToLower(r))
			}
			if x.down {
				return -n
			}
			return n
		})
	}
	return out
}

func (x *DataGrid) size(n int) int {
	if x.PageSize > 0 {
		return x.PageSize
	}
	return max(n, 1)
}

func (x *DataGrid) mark(i int, on bool) {
	if x.selected == nil {
		x.selected = map[int]bool{}
	}
	x.selected[i] = on
}

// Update implements Widget.
func (x *DataGrid) Update(k tea.KeyPressMsg) bool {
	if x.filtering {
		switch k.String() {
		case "enter":
			x.filtering = false
		case "esc":
			x.filtering, x.filter.Value = false, ""
		default:
			x.filter.Update(k)
		}
		x.at = 0
		return true
	}
	v := x.visible()
	size := x.size(len(v))
	switch k.String() {
	case "/":
		x.filtering = true
	case "up":
		x.at = max(x.at-1, 0)
	case "down":
		x.at = max(min(x.at+1, len(v)-1), 0)
	case "pgup":
		x.at = max(x.at/size-1, 0) * size
	case "pgdown":
		if next := (x.at/size + 1) * size; next < len(v) {
			x.at = next
		}
	case "left":
		x.col = max(x.col-1, 0)
	case "right":
		x.col = max(min(x.col+1, len(x.Columns)-1), 0)
	case "s":
		if x.col < len(x.Columns) && x.Columns[x.col].Sortable {
			// Ascending, then descending, then the original order.
			switch {
			case x.sorted != x.col+1:
				x.sorted, x.down = x.col+1, false
			case !x.down:
				x.down = true
			default:
				x.sorted = 0
			}
			x.at = 0
		}
	case "space":
		if x.Selectable && x.at < len(v) {
			x.mark(v[x.at], !x.selected[v[x.at]])
		}
	case "a":
		if x.Selectable && len(v) > 0 {
			from := x.at / size * size
			page := v[from:min(from+size, len(v))]
			all := !slices.ContainsFunc(page, func(i int) bool { return !x.selected[i] })
			for _, i := range page {
				x.mark(i, !all)
			}
		}
	default:
		return false
	}
	return true
}

// shown picks the columns that fit: the pinned ones, then others from far
// enough right to include the current column.
func (x *DataGrid) shown(room int) []int {
	var pinned, free []int
	for i, c := range x.Columns {
		if c.Pinned {
			pinned = append(pinned, i)
		} else {
			free = append(free, i)
		}
	}
	width := func(i int) int { return max(x.Columns[i].Width, 6) }
	for _, i := range pinned {
		room -= width(i)
	}
	start := 0
	if current := slices.Index(free, x.col); current >= 0 {
		used := 0
		start = current
		for start >= 0 && used+width(free[start]) <= room {
			used += width(free[start])
			start--
		}
		start = min(start+1, current)
	}
	out := pinned
	for _, i := range free[start:] {
		if width(i) > room && len(out) > 0 {
			break
		}
		room -= width(i)
		out = append(out, i)
	}
	return out
}

// View implements Widget.
func (x *DataGrid) View(c Context) string {
	v := x.visible()
	size := x.size(len(v))
	x.at = max(min(x.at, len(v)-1), 0)
	from := x.at / size * size
	lead := 2
	if x.Selectable {
		lead = 6
	}
	room := c.Width - lead
	if c.Width <= 0 {
		room = 1 << 20
	}
	cols := x.shown(room)
	line := func(value func(int) string, style lipgloss.Style) string {
		var b strings.Builder
		left := room
		for _, i := range cols {
			w := min(max(x.Columns[i].Width, 6), max(left, 0))
			left -= w
			if w < 2 {
				continue
			}
			s := fit(Context{Width: w - 1}, value(i))
			pad := strings.Repeat(" ", w-1-lipgloss.Width(s))
			if x.Columns[i].Numeric {
				s = pad + s + " "
			} else {
				s += pad + " "
			}
			b.WriteString(s)
		}
		return style.Render(b.String())
	}
	title := func(i int) string {
		s := x.Columns[i].Title
		if x.sorted == i+1 {
			if x.down {
				s += " ↓"
			} else {
				s += " ↑"
			}
		}
		if c.Focused && i == x.col {
			s = "[" + s + "]"
		}
		return s
	}
	var out []string
	if x.filtering || x.filter.Value != "" {
		s := "Filter: " + x.filter.Value
		if x.filtering {
			s += "█"
		}
		out = append(out, " "+accent(c).Render(fit(less(c, 1), s)))
	}
	out = append(out, strings.Repeat(" ", lead)+line(title, strong(c)))
	for n := from; n < min(from+size, len(v)); n++ {
		r := x.Rows[v[n]]
		mark, style := " ", text(c)
		if n == x.at {
			mark, style = "›", strong(c)
		}
		if x.Selectable {
			if x.selected[v[n]] {
				mark += "[✓] "
			} else {
				mark += "[ ] "
			}
		} else {
			mark += " "
		}
		out = append(out, cursor(c, n == x.at)+style.Render(mark)+line(func(i int) string { return cell(r, i) }, style))
	}
	if len(v) == 0 {
		out = append(out, subtle(c).Render(" No matching rows"))
	}
	status := fmt.Sprintf("%d rows · page %d of %d", len(v), from/size+1, max(len(v)-1, 0)/size+1)
	if n := len(x.Selected()); n > 0 {
		status = fmt.Sprintf("%d selected · %s", n, status)
	}
	return lines(append(out, subtle(c).Render(" "+fit(less(c, 1), status)))...)
}

// Event is an appointment from Start up to, not including, End.
type Event struct {
	Title      string
	Start, End time.Time
	AllDay     bool
}

// On reports whether any part of the event falls on day.
func (e Event) On(day time.Time) bool {
	from := time.Date(day.Year(), day.Month(), day.Day(), 0, 0, 0, 0, day.Location())
	to := from.AddDate(0, 0, 1)
	return e.Start.Before(to) && (e.End.After(from) || e.Start.Equal(from))
}

// EventCalendar shows events by month, week or day. Arrows and PgUp/PgDn move
// as in Calendar; v changes the view.
type EventCalendar struct {
	Events []Event
	Date   time.Time
	Shows  CalendarView
}

// CalendarView is the span an EventCalendar shows.
type CalendarView int

// The three views.
const (
	Month CalendarView = iota
	Week
	Day
)

// Update implements Widget.
func (x *EventCalendar) Update(k tea.KeyPressMsg) bool {
	if k.String() == "v" {
		x.Shows = (x.Shows + 1) % 3
		return true
	}
	c := Calendar{Selected: x.Date}
	used := c.Update(k)
	x.Date = c.Selected
	return used
}

func (x *EventCalendar) on(day time.Time) []Event {
	var out []Event
	for _, e := range x.Events {
		if e.On(day) {
			out = append(out, e)
		}
	}
	slices.SortStableFunc(out, func(a, b Event) int { return a.Start.Compare(b.Start) })
	return out
}

func (x *EventCalendar) agenda(c Context, day time.Time) string {
	style := subtle(c)
	mark := " "
	if day.Day() == x.Date.Day() {
		style, mark = strong(c), "›"
	}
	out := []string{style.Render(fit(c, mark+day.Format("Mon 2 January 2006")))}
	events := x.on(day)
	if len(events) == 0 {
		out = append(out, subtle(c).Render("   No events"))
	}
	for _, e := range events {
		when := "all day    "
		if !e.AllDay {
			when = e.Start.Format("15:04") + "-" + e.End.Format("15:04")
		}
		out = append(out, text(c).Render(fit(c, "   "+when+"  "+e.Title)))
	}
	return lines(out...)
}

// View implements Widget.
func (x *EventCalendar) View(c Context) string {
	head := cursor(c, true) + subtle(c).Render(fit(less(c, 1), "View: "+[]string{"Month", "Week", "Day"}[x.Shows]+" (v)"))
	d := x.Date
	switch x.Shows {
	case Week:
		monday := d.AddDate(0, 0, -((int(d.Weekday()) + 6) % 7))
		out := []string{head}
		for i := range 7 {
			out = append(out, x.agenda(c, monday.AddDate(0, 0, i)))
		}
		return lines(out...)
	case Day:
		return lines(head, x.agenda(c, d))
	}
	first := time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, d.Location())
	blanks := (int(first.Weekday()) + 6) % 7
	days := first.AddDate(0, 1, -1).Day()
	var grid strings.Builder
	grid.WriteString(strings.Repeat("     ", blanks))
	for n := 1; n <= days; n++ {
		mark := " "
		if len(x.on(first.AddDate(0, 0, n-1))) > 0 {
			mark = "•"
		}
		s := fmt.Sprintf(" %2d%s ", n, mark)
		if n == d.Day() {
			s = inverse(c).Render(fmt.Sprintf("[%2d%s]", n, mark))
		}
		grid.WriteString(s)
		if (blanks+n)%7 == 0 && n < days {
			grid.WriteString("\n")
		}
	}
	return lines(head,
		strong(c).Render(d.Format("January 2006")),
		subtle(c).Render(" Mo   Tu   We   Th   Fr   Sa   Su"),
		text(c).Render(grid.String()),
		x.agenda(c, d))
}
