package sutra

import (
	"cmp"
	"fmt"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"time"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

// DateRange picks a first and a last day. Arrows and PgUp/PgDn move as in
// Calendar; Enter marks the first day and then the last.
type DateRange struct {
	Cursor     time.Time
	Start, End time.Time // zero until chosen
	OnChange   func(start, end time.Time)
}

func day(t time.Time) time.Time {
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, t.Location())
}

// Update implements Widget.
func (x *DateRange) Update(k tea.KeyPressMsg) bool {
	switch k.String() {
	case "enter", "space":
		d := day(x.Cursor)
		if x.Start.IsZero() || !x.End.IsZero() {
			x.Start, x.End = d, time.Time{}
			return true
		}
		x.End = d
		if x.End.Before(x.Start) {
			x.Start, x.End = x.End, x.Start
		}
		if x.OnChange != nil {
			x.OnChange(x.Start, x.End)
		}
		return true
	}
	c := Calendar{Selected: x.Cursor}
	used := c.Update(k)
	x.Cursor = c.Selected
	return used
}

// View implements Widget. Chosen days are marked with *, days between with ·.
func (x *DateRange) View(c Context) string {
	d := x.Cursor
	first := time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, d.Location())
	blanks := (int(first.Weekday()) + 6) % 7
	days := first.AddDate(0, 1, -1).Day()
	var grid strings.Builder
	grid.WriteString(strings.Repeat("    ", blanks))
	for n := 1; n <= days; n++ {
		at := first.AddDate(0, 0, n-1)
		mark := " "
		switch {
		case at.Equal(x.Start) || at.Equal(x.End):
			mark = "*"
		case !x.End.IsZero() && at.After(x.Start) && at.Before(x.End):
			mark = "·"
		}
		s := fmt.Sprintf(" %2d%s", n, mark)
		if n == d.Day() {
			s = inverse(c).Render(fmt.Sprintf("[%2d%s", n, mark))
		}
		grid.WriteString(s)
		if (blanks+n)%7 == 0 && n < days {
			grid.WriteString("\n")
		}
	}
	status := "Enter marks the first day"
	switch {
	case !x.End.IsZero():
		status = x.Start.Format("2 Jan 2006") + " to " + x.End.Format("2 Jan 2006")
	case !x.Start.IsZero():
		status = "From " + x.Start.Format("2 Jan 2006") + ", choose the last"
	}
	return lines(
		cursor(c, true)+strong(c).Render(d.Format("January 2006")),
		subtle(c).Render(" Mo  Tu  We  Th  Fr  Sa  Su"),
		text(c).Render(grid.String()),
		subtle(c).Render(fit(c, status)),
	)
}

// UploadFile is a file chosen in a FileUpload.
type UploadFile struct {
	Path, Name string
	Size       int64
	Progress   float64 // 0 to 1
	Error      string
}

// FormatBytes renders a size such as "1.5 MB".
func FormatBytes(n int64) string {
	if n < 1024 {
		return fmt.Sprintf("%d B", n)
	}
	size, unit := float64(n)/1024, "KB"
	for _, next := range []string{"MB", "GB"} {
		if size < 1024 {
			break
		}
		size, unit = size/1024, next
	}
	places := 0
	if size < 10 {
		places = 1
	}
	return strconv.FormatFloat(size, 'f', places, 64) + " " + unit
}

// FileUpload takes file paths, typed or pasted. Enter adds the path, up and
// down choose a file and Ctrl+D removes it.
//
// Dragging a file onto a terminal pastes its path: pass tea.PasteMsg content
// to Add. The program does the upload, reporting through SetProgress and Fail.
type FileUpload struct {
	Label      string
	Extensions []string // lower case, without the dot; empty accepts all
	MaxBytes   int64
	Files      []UploadFile
	OnAdd      func(UploadFile)

	path  Input
	at    int
	error string
}

// unquote undoes the quoting terminals apply to dropped paths.
func unquote(s string) string {
	s = strings.TrimSpace(s)
	if len(s) > 1 && (s[0] == '\'' || s[0] == '"') && s[len(s)-1] == s[0] {
		return s[1 : len(s)-1]
	}
	return strings.ReplaceAll(s, `\ `, " ")
}

// Add checks the file at path and lists it. It reports whether it was added.
func (x *FileUpload) Add(path string) bool {
	path = unquote(path)
	if rest, ok := strings.CutPrefix(path, "~/"); ok {
		if home, err := os.UserHomeDir(); err == nil {
			path = filepath.Join(home, rest)
		}
	}
	x.error = ""
	info, err := os.Stat(path)
	ext := strings.ToLower(strings.TrimPrefix(filepath.Ext(path), "."))
	switch {
	case err != nil:
		x.error = "No such file"
	case !info.Mode().IsRegular():
		x.error = "Not a file"
	case len(x.Extensions) > 0 && !slices.Contains(x.Extensions, ext):
		x.error = "Only " + strings.Join(x.Extensions, ", ") + " files are accepted"
	case x.MaxBytes > 0 && info.Size() > x.MaxBytes:
		x.error = "Larger than " + FormatBytes(x.MaxBytes)
	case slices.ContainsFunc(x.Files, func(f UploadFile) bool { return f.Path == path }):
		x.error = "Already added"
	}
	if x.error != "" {
		return false
	}
	f := UploadFile{Path: path, Name: filepath.Base(path), Size: info.Size()}
	x.Files = append(x.Files, f)
	if x.OnAdd != nil {
		x.OnAdd(f)
	}
	return true
}

// SetProgress records how much of the file at path has been sent.
func (x *FileUpload) SetProgress(path string, p float64) {
	for i := range x.Files {
		if x.Files[i].Path == path {
			x.Files[i].Progress, x.Files[i].Error = max(0, min(p, 1)), ""
		}
	}
}

// Fail marks the upload of the file at path as failed.
func (x *FileUpload) Fail(path, reason string) {
	for i := range x.Files {
		if x.Files[i].Path == path {
			x.Files[i].Error = reason
		}
	}
}

// Update implements Widget.
func (x *FileUpload) Update(k tea.KeyPressMsg) bool {
	switch k.String() {
	case "enter":
		if x.path.Value != "" && x.Add(x.path.Value) {
			x.path.Value = ""
		}
	case "up":
		x.at = max(x.at-1, 0)
	case "down":
		x.at = max(min(x.at+1, len(x.Files)-1), 0)
	case "ctrl+d":
		if x.at < len(x.Files) {
			x.Files = slices.Delete(x.Files, x.at, x.at+1)
			x.at = max(min(x.at, len(x.Files)-1), 0)
		}
	default:
		x.error = ""
		return x.path.Update(k)
	}
	return true
}

// View implements Widget.
func (x *FileUpload) View(c Context) string {
	x.path.Label, x.path.Error = x.Label, x.error
	x.path.Placeholder = " Type or drop a path, then Enter"
	out := []string{x.path.View(c)}
	for i, f := range x.Files {
		state := "Ready"
		switch {
		case f.Error != "":
			state = "✗ " + f.Error
		case f.Progress >= 1:
			state = "✓ Uploaded"
		case f.Progress > 0:
			state = fmt.Sprintf("%.0f%%", f.Progress*100)
		}
		mark, style := "  ", text(c)
		if i == x.at {
			mark, style = "› ", strong(c)
		}
		// The state comes first, so that a long name cannot push it off.
		s := fmt.Sprintf("%s%s · %s · %s", mark, state, FormatBytes(f.Size), f.Name)
		out = append(out, cursor(c, i == x.at)+style.Render(fit(less(c, 1), s)))
	}
	if len(x.Files) > 0 {
		out = append(out, subtle(c).Render(fit(c, " Ctrl+D removes")))
	}
	return lines(out...)
}

// TreeRow is a row of a TreeTable and the rows under it.
type TreeRow struct {
	Cells    []string
	Children []*TreeRow
	Open     bool
}

// TreeTable is a table of nested rows. Up/down move, right and left open and
// close, < and > choose a column, s sorts siblings by it.
type TreeTable struct {
	Columns []GridColumn // Pinned is not used
	Rows    []*TreeRow

	col, at int
	sorted  int // column + 1; 0 is the original order
	down    bool
}

type treeLine struct {
	row   *TreeRow
	depth int
}

func (x *TreeTable) flatten(rows []*TreeRow, depth int) (out []treeLine) {
	ordered := slices.Clone(rows)
	if x.sorted > 0 {
		c := x.sorted - 1
		slices.SortStableFunc(ordered, func(a, b *TreeRow) int {
			l, r := cell(a.Cells, c), cell(b.Cells, c)
			n := cmp.Compare(strings.ToLower(l), strings.ToLower(r))
			if x.Columns[c].Numeric {
				lv, _ := strconv.ParseFloat(l, 64)
				rv, _ := strconv.ParseFloat(r, 64)
				n = cmp.Compare(lv, rv)
			}
			if x.down {
				return -n
			}
			return n
		})
	}
	for _, r := range ordered {
		out = append(out, treeLine{r, depth})
		if r.Open {
			out = append(out, x.flatten(r.Children, depth+1)...)
		}
	}
	return out
}

// Selected returns the row under the cursor, or nil.
func (x *TreeTable) Selected() *TreeRow {
	all := x.flatten(x.Rows, 0)
	if x.at < len(all) {
		return all[x.at].row
	}
	return nil
}

// Update implements Widget.
func (x *TreeTable) Update(k tea.KeyPressMsg) bool {
	r := x.Selected()
	switch k.String() {
	case "up":
		x.at = max(x.at-1, 0)
	case "down":
		x.at = max(min(x.at+1, len(x.flatten(x.Rows, 0))-1), 0)
	case "right":
		if r != nil {
			r.Open = len(r.Children) > 0
		}
	case "left":
		if r != nil {
			r.Open = false
		}
	case "<", ",":
		x.col = max(x.col-1, 0)
	case ">", ".":
		x.col = max(min(x.col+1, len(x.Columns)-1), 0)
	case "s":
		if x.col < len(x.Columns) && x.Columns[x.col].Sortable {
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
	default:
		return false
	}
	return true
}

// View implements Widget.
func (x *TreeTable) View(c Context) string {
	line := func(value func(int) string, style lipgloss.Style) string {
		room := c.Width - 1
		if c.Width <= 0 {
			room = 1 << 20
		}
		// The other columns keep their width; the first takes what is left.
		rest := 0
		for _, col := range x.Columns[min(1, len(x.Columns)):] {
			rest += max(col.Width, 6)
		}
		var b strings.Builder
		for i, col := range x.Columns {
			w := max(col.Width, 6)
			if i == 0 {
				w = min(w, max(room-rest, 12))
			}
			w = min(w, room)
			room -= w
			if w < 2 {
				continue
			}
			s := fit(Context{Width: w - 1}, value(i))
			pad := strings.Repeat(" ", max(w-1-lipgloss.Width(s), 0))
			if col.Numeric {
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
	out := []string{" " + line(title, strong(c))}
	all := x.flatten(x.Rows, 0)
	x.at = max(min(x.at, len(all)-1), 0)
	for n, l := range all {
		style := text(c)
		if n == x.at {
			style = strong(c)
		}
		out = append(out, cursor(c, n == x.at)+line(func(i int) string {
			s := cell(l.row.Cells, i)
			if i > 0 {
				return s
			}
			mark := "  "
			if len(l.row.Children) > 0 {
				mark = "▸ "
				if l.row.Open {
					mark = "▾ "
				}
			}
			return strings.Repeat("  ", l.depth) + mark + s
		}, style))
	}
	return lines(out...)
}
