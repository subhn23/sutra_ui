package sutra

import (
	"fmt"
	"slices"
	"strings"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

// rows returns the window of n rows that keeps at visible.
func rows(at, n, height int) (from, to int) {
	if height <= 0 || n <= height {
		return 0, n
	}
	from = clamp(at-height/2, 0, n-height)
	return from, from + height
}

// Item is one row of a List.
type Item struct {
	Title, Detail string
	OnSelect      func()
}

// List is a scrolling list of selectable rows. It serves as list tiles and
// menus.
type List struct {
	Items  []Item
	At     int
	Height int
}

// Update implements Widget.
func (x *List) Update(k tea.KeyPressMsg) bool {
	switch k.String() {
	case "up":
		x.At = max(x.At-1, 0)
	case "down":
		x.At = max(min(x.At+1, len(x.Items)-1), 0)
	case "enter":
		if x.At < len(x.Items) && x.Items[x.At].OnSelect != nil {
			x.Items[x.At].OnSelect()
		}
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *List) View(c Context) string {
	from, to := rows(x.At, len(x.Items), x.Height)
	var out []string
	for i := from; i < to; i++ {
		it := x.Items[i]
		style, mark := text(c), " "
		if i == x.At {
			style, mark = strong(c), "›"
		}
		s := mark + " " + it.Title
		if it.Detail != "" {
			s += " · " + it.Detail
		}
		out = append(out, cursor(c, i == x.At)+style.Render(fit(less(c, 1), s)))
	}
	return lines(out...)
}

// MultiSelect toggles several options: the chip group and tag picker.
type MultiSelect struct {
	Label   string
	Options []string
	Chosen  map[string]bool
	at      int
}

// Update implements Widget.
func (x *MultiSelect) Update(k tea.KeyPressMsg) bool {
	switch {
	case step(k) != 0:
		x.at = clamp(x.at+step(k), 0, len(x.Options)-1)
	case activates(k) && len(x.Options) > 0:
		if x.Chosen == nil {
			x.Chosen = map[string]bool{}
		}
		o := x.Options[x.at]
		x.Chosen[o] = !x.Chosen[o]
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *MultiSelect) View(c Context) string {
	var out []string
	for i, o := range x.Options {
		s := " " + o + " "
		if x.Chosen[o] {
			s = "[✓" + o + "]"
		}
		switch {
		case i == x.at && c.Focused:
			out = append(out, inverse(c).Render(s))
		default:
			out = append(out, text(c).Render(s))
		}
	}
	wrap := lipgloss.NewStyle()
	if c.Width > 0 {
		wrap = wrap.Width(c.Width - 1)
	}
	return lines(subtle(c).Render(x.Label), cursor(c, true)+wrap.Render(strings.Join(out, " ")))
}

// Node is one entry in a Tree.
type Node struct {
	Label    string
	Children []*Node
	Open     bool
}

// Tree is an expandable hierarchy.
type Tree struct {
	Nodes []*Node
	at    int
}

type visible struct {
	n     *Node
	depth int
}

func flatten(nodes []*Node, depth int) (out []visible) {
	for _, n := range nodes {
		out = append(out, visible{n, depth})
		if n.Open {
			out = append(out, flatten(n.Children, depth+1)...)
		}
	}
	return out
}

// Selected returns the node under the cursor, or nil.
func (x *Tree) Selected() *Node {
	all := flatten(x.Nodes, 0)
	if x.at < len(all) {
		return all[x.at].n
	}
	return nil
}

// Update implements Widget.
func (x *Tree) Update(k tea.KeyPressMsg) bool {
	n := x.Selected()
	if n == nil {
		return false
	}
	switch k.String() {
	case "up":
		x.at = max(x.at-1, 0)
	case "down":
		x.at = min(x.at+1, len(flatten(x.Nodes, 0))-1)
	case "right":
		n.Open = len(n.Children) > 0
	case "left":
		n.Open = false
	case "enter", "space":
		n.Open = !n.Open && len(n.Children) > 0
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *Tree) View(c Context) string {
	var out []string
	for i, v := range flatten(x.Nodes, 0) {
		mark := "  "
		if len(v.n.Children) > 0 {
			mark = "▸ "
			if v.n.Open {
				mark = "▾ "
			}
		}
		style := text(c)
		if i == x.at {
			style = strong(c)
		}
		out = append(out, cursor(c, i == x.at)+style.Render(fit(less(c, 1), strings.Repeat("  ", v.depth)+mark+v.n.Label)))
	}
	return lines(out...)
}

// Table is a data table, paged when PageSize is set.
type Table struct {
	Columns  []string
	Rows     [][]string
	PageSize int
	page     int
}

func (x *Table) pages() int {
	if x.PageSize <= 0 || len(x.Rows) == 0 {
		return 1
	}
	return (len(x.Rows) + x.PageSize - 1) / x.PageSize
}

// Update implements Widget.
func (x *Table) Update(k tea.KeyPressMsg) bool {
	d := step(k)
	if d == 0 {
		return false
	}
	x.page = clamp(x.page+d, 0, x.pages()-1)
	return true
}

// View implements Widget.
func (x *Table) View(c Context) string {
	n := max(len(x.Columns), 1)
	w := max((c.Width-1)/n, 4)
	row := func(cells []string, style lipgloss.Style) string {
		var b strings.Builder
		for i := range n {
			cell := ""
			if i < len(cells) {
				cell = cells[i]
			}
			cell = fit(Context{Width: w - 1}, cell)
			b.WriteString(cell + strings.Repeat(" ", w-lipgloss.Width(cell)))
		}
		return style.Render(b.String())
	}
	out := []string{
		" " + row(x.Columns, strong(c)),
		" " + lipgloss.NewStyle().Foreground(c.P.Border).Render(strings.Repeat("─", w*n)),
	}
	from, to := 0, len(x.Rows)
	if x.PageSize > 0 {
		x.page = clamp(x.page, 0, x.pages()-1)
		from = x.page * x.PageSize
		to = min(from+x.PageSize, len(x.Rows))
	}
	for _, r := range x.Rows[from:to] {
		out = append(out, " "+row(r, text(c)))
	}
	if x.PageSize > 0 {
		out = append(out, cursor(c, true)+subtle(c).Render(fit(less(c, 1), fmt.Sprintf("‹ page %d of %d ›", x.page+1, x.pages()))))
	}
	return lines(out...)
}

// Section is one part of an Accordion or one step of a Stepper.
type Section struct {
	Title, Body string
}

// Accordion shows and hides sections.
type Accordion struct {
	Sections []Section
	Open     map[int]bool
	at       int
}

// Update implements Widget.
func (x *Accordion) Update(k tea.KeyPressMsg) bool {
	switch {
	case k.String() == "up":
		x.at = max(x.at-1, 0)
	case k.String() == "down":
		x.at = max(min(x.at+1, len(x.Sections)-1), 0)
	case activates(k):
		if x.Open == nil {
			x.Open = map[int]bool{}
		}
		x.Open[x.at] = !x.Open[x.at]
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *Accordion) View(c Context) string {
	var out []string
	for i, s := range x.Sections {
		mark := "▸ "
		if x.Open[i] {
			mark = "▾ "
		}
		out = append(out, cursor(c, i == x.at)+strong(c).Render(fit(less(c, 1), mark+s.Title)))
		if x.Open[i] {
			out = append(out, text(c).PaddingLeft(3).Width(max(c.Width, 8)).Render(s.Body))
		}
	}
	return lines(out...)
}

// Stepper is a numbered sequence; left and right move between steps.
type Stepper struct {
	Steps   []Section
	Current int
}

// Update implements Widget.
func (x *Stepper) Update(k tea.KeyPressMsg) bool {
	d := step(k)
	if d == 0 {
		return false
	}
	x.Current = clamp(x.Current+d, 0, len(x.Steps)-1)
	return true
}

// View implements Widget.
func (x *Stepper) View(c Context) string {
	var out []string
	for i, s := range x.Steps {
		mark, style := fmt.Sprintf("[%d] ", i+1), text(c)
		switch {
		case i < x.Current:
			mark = "[✓] "
		case i == x.Current:
			style = strong(c)
		}
		out = append(out, cursor(c, i == x.Current)+style.Render(fit(less(c, 1), mark+s.Title)))
		if i == x.Current {
			out = append(out, subtle(c).PaddingLeft(5).Width(max(c.Width, 8)).Render(s.Body))
		}
	}
	return lines(out...)
}

// Carousel shows one slide at a time and never advances on its own.
type Carousel struct {
	Slides []string
	At     int
}

// Update implements Widget.
func (x *Carousel) Update(k tea.KeyPressMsg) bool {
	d := step(k)
	if d == 0 {
		return false
	}
	x.At = max(min(x.At+d, len(x.Slides)-1), 0)
	return true
}

// View implements Widget.
func (x *Carousel) View(c Context) string {
	if len(x.Slides) == 0 {
		return ""
	}
	return lines(box(c, x.Slides[x.At]), subtle(c).Render(fmt.Sprintf(" ‹ %d / %d ›", x.At+1, len(x.Slides))))
}

// Reorderable moves rows: Space picks one up, arrows move it.
type Reorderable struct {
	Items   []string
	at      int
	holding bool
}

// Update implements Widget.
func (x *Reorderable) Update(k tea.KeyPressMsg) bool {
	s := k.String()
	switch {
	case activates(k):
		x.holding = !x.holding
	case s == "up" || s == "down":
		to := x.at + 1
		if s == "up" {
			to = x.at - 1
		}
		if to < 0 || to >= len(x.Items) {
			return true
		}
		if x.holding {
			x.Items = slices.Clone(x.Items)
			x.Items[x.at], x.Items[to] = x.Items[to], x.Items[x.at]
		}
		x.at = to
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *Reorderable) View(c Context) string {
	var out []string
	for i, it := range x.Items {
		mark, style := "≡ ", text(c)
		if i == x.at {
			style = strong(c)
			if x.holding {
				mark = "↕ "
			}
		}
		out = append(out, cursor(c, i == x.at)+style.Render(fit(less(c, 1), mark+it)))
	}
	return lines(out...)
}
