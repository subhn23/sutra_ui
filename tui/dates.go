package sutra

import (
	"fmt"
	"strings"
	"time"

	tea "charm.land/bubbletea/v2"
)

// Calendar picks a date: arrows move by day and week, PgUp/PgDn by month.
type Calendar struct {
	Selected time.Time
}

// Update implements Widget.
func (x *Calendar) Update(k tea.KeyPressMsg) bool {
	d := x.Selected
	switch k.String() {
	case "left":
		x.Selected = d.AddDate(0, 0, -1)
	case "right":
		x.Selected = d.AddDate(0, 0, 1)
	case "up":
		x.Selected = d.AddDate(0, 0, -7)
	case "down":
		x.Selected = d.AddDate(0, 0, 7)
	case "pgup", "pgdown":
		by := 1
		if k.String() == "pgup" {
			by = -1
		}
		// Stay in the target month: 31 January goes to the end of February.
		first := time.Date(d.Year(), d.Month()+time.Month(by), 1, 0, 0, 0, 0, d.Location())
		last := first.AddDate(0, 1, -1).Day()
		x.Selected = first.AddDate(0, 0, min(d.Day(), last)-1)
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *Calendar) View(c Context) string {
	d := x.Selected
	first := time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, d.Location())
	blanks := (int(first.Weekday()) + 6) % 7 // Weeks start on Monday.
	days := first.AddDate(0, 1, -1).Day()
	var grid strings.Builder
	grid.WriteString(strings.Repeat("    ", blanks))
	for n := 1; n <= days; n++ {
		cell := fmt.Sprintf(" %2d ", n)
		if n == d.Day() {
			cell = inverse(c).Render(fmt.Sprintf("[%2d]", n))
		}
		grid.WriteString(cell)
		if (blanks+n)%7 == 0 && n < days {
			grid.WriteString("\n")
		}
	}
	return lines(
		cursor(c, true)+strong(c).Render(d.Format("January 2006")),
		subtle(c).Render(" Mo  Tu  We  Th  Fr  Sa  Su"),
		text(c).Render(grid.String()),
	)
}

// TimePicker edits a 24-hour time. Left/right choose the field, up/down change it.
type TimePicker struct {
	Label        string
	Hour, Minute int
	minutes      bool
}

// Update implements Widget.
func (x *TimePicker) Update(k tea.KeyPressMsg) bool {
	d := 0
	switch k.String() {
	case "left", "right":
		x.minutes = k.String() == "right"
		return true
	case "up":
		d = 1
	case "down":
		d = -1
	default:
		return false
	}
	if x.minutes {
		x.Minute = (x.Minute + d + 60) % 60
	} else {
		x.Hour = (x.Hour + d + 24) % 24
	}
	return true
}

// View implements Widget.
func (x *TimePicker) View(c Context) string {
	h, m := fmt.Sprintf(" %02d ", x.Hour), fmt.Sprintf(" %02d ", x.Minute)
	switch {
	case x.minutes:
		m = inverse(c).Render(fmt.Sprintf("[%02d]", x.Minute))
	default:
		h = inverse(c).Render(fmt.Sprintf("[%02d]", x.Hour))
	}
	return lines(subtle(c).Render(fit(less(c, 1), x.Label)), cursor(c, true)+h+":"+m)
}
