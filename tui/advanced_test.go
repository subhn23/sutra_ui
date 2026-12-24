package sutra

import (
	"slices"
	"strings"
	"testing"
	"time"
)

func sample() []Event {
	at := func(h int) time.Time { return time.Date(2026, 12, 24, h, 0, 0, 0, time.UTC) }
	return []Event{{Title: "Review of " + strings.Repeat("a long title ", 4), Start: at(11), End: at(12)}, {Title: "Standup", Start: at(9), End: at(10)}}
}

var people = []Option{{"1", "Asha", "Admin"}, {"2", "Ravi", "Staff"}, {"3", "Meena", "Admin"}}

func TestSearchSelect(t *testing.T) {
	x := &SearchSelect{Label: "Owner", Options: people}
	v := plain(x.View(ctx(40)))
	if strings.Index(v, "Meena") > strings.Index(v, "Ravi") {
		t.Errorf("groups are not kept together:\n%s", v)
	}
	send(x, "z", "z", "enter")
	equal(t, len(x.Chosen()), 0) // unlisted text selects nothing
	send(x, "backspace", "backspace", "a", "down", "enter")
	equal(t, x.Chosen()[0].Label, "Meena")

	m := &SearchSelect{Options: people, Multiple: true}
	send(m, "enter", "down", "enter")
	equal(t, len(m.Chosen()), 2)
	send(m, "enter")
	equal(t, len(m.Chosen()), 1)
}

func TestSearchSelectIgnoresStaleResults(t *testing.T) {
	var asked []string
	x := &SearchSelect{OnQuery: func(q string) { asked = append(asked, q) }}
	send(x, "a", "b")
	equal(t, strings.Join(asked, ","), "a,ab")
	x.SetResults("a", []Option{{Value: "1", Label: "old"}})
	send(x, "enter")
	equal(t, len(x.Chosen()), 0) // still loading
	x.SetResults("ab", []Option{{Value: "2", Label: "new"}})
	send(x, "enter")
	equal(t, x.Chosen()[0].Label, "new")
}

func grid() *DataGrid {
	return &DataGrid{
		Selectable: true,
		Columns:    []GridColumn{{Title: "Name", Width: 10, Pinned: true, Sortable: true}, {Title: "Uses", Width: 10, Numeric: true, Sortable: true}},
		Rows:       [][]string{{"Mail", "30"}, {"Bank", "9"}, {"Wifi", "100"}},
	}
}

func names(x *DataGrid) string {
	var out []string
	for _, i := range x.visible() {
		out = append(out, x.Rows[i][0])
	}
	return strings.Join(out, " ")
}

func TestDataGridSortsFiltersAndSelects(t *testing.T) {
	x := grid()
	send(x, "right", "s")
	equal(t, names(x), "Bank Mail Wifi") // 9 before 30: numbers, not text
	send(x, "s")
	equal(t, names(x), "Wifi Mail Bank")
	send(x, "space")
	send(x, "s")
	equal(t, names(x), "Mail Bank Wifi")
	equal(t, slices.Equal(x.Selected(), []int{2}), true) // selection follows the row
	send(x, "/", "b", "a", "enter")
	equal(t, names(x), "Bank")
	send(x, "a")
	equal(t, len(x.Selected()), 2)
	send(x, "/", "esc")
	equal(t, names(x), "Mail Bank Wifi")
}

func TestDataGridKeepsPinnedColumn(t *testing.T) {
	x := &DataGrid{
		Columns: []GridColumn{{Title: "Name", Width: 10, Pinned: true}, {Title: "Alpha", Width: 20}, {Title: "Bravo", Width: 20}},
		Rows:    [][]string{{"n", "a", "b"}},
	}
	before := plain(x.View(ctx(36)))
	send(x, "right", "right")
	after := plain(x.View(ctx(36)))
	if !strings.Contains(before, "Alpha") || strings.Contains(before, "Bravo") {
		t.Errorf("before:\n%s", before)
	}
	if !strings.Contains(after, "Name") || !strings.Contains(after, "Bravo") {
		t.Errorf("after:\n%s", after)
	}
}

func TestEventCalendar(t *testing.T) {
	x := &EventCalendar{Date: time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC), Events: sample()}
	v := plain(x.View(ctx(60)))
	if !strings.Contains(v, "[24•]") || strings.Index(v, "Standup") > strings.Index(v, "Review") {
		t.Errorf("month view:\n%s", v)
	}
	send(x, "right")
	if !strings.Contains(plain(x.View(ctx(60))), "No events") {
		t.Error("25 December should be empty")
	}
	send(x, "v")
	equal(t, x.Shows, Week)
	send(x, "v", "v")
	equal(t, x.Shows, Month)

	night := Event{Start: time.Date(2026, 12, 24, 23, 0, 0, 0, time.UTC), End: time.Date(2026, 12, 25, 1, 0, 0, 0, time.UTC)}
	equal(t, night.On(time.Date(2026, 12, 25, 0, 0, 0, 0, time.UTC)), true)
	equal(t, night.On(time.Date(2026, 12, 26, 0, 0, 0, 0, time.UTC)), false)
}
