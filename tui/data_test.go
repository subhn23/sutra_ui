package sutra

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

func TestDateRange(t *testing.T) {
	at := func(d int) time.Time { return time.Date(2026, 12, d, 0, 0, 0, 0, time.UTC) }
	var got []time.Time
	x := &DateRange{Cursor: at(20), OnChange: func(a, b time.Time) { got = []time.Time{a, b} }}
	send(x, "enter", "up", "enter") // the later day first
	equal(t, got[0], at(13))
	equal(t, got[1], at(20))
	v := plain(x.View(ctx(40)))
	for _, want := range []string{"[13*", " 16·", " 20*", "13 Dec 2026 to 20 Dec 2026"} {
		if !strings.Contains(v, want) {
			t.Errorf("missing %q in\n%s", want, v)
		}
	}
	send(x, "enter") // a third press starts again
	equal(t, x.End.IsZero(), true)
}

func TestFileUpload(t *testing.T) {
	dir := t.TempDir()
	write := func(name string, n int) string {
		p := filepath.Join(dir, name)
		if err := os.WriteFile(p, make([]byte, n), 0o600); err != nil {
			t.Fatal(err)
		}
		return p
	}
	ok, big, txt := write("a report.pdf", 4), write("big.pdf", 20), write("no.txt", 1)
	x := &FileUpload{Extensions: []string{"pdf"}, MaxBytes: 10}
	equal(t, x.Add("'"+ok+"'\n"), true) // as a terminal pastes it
	equal(t, x.Add(ok), false)
	equal(t, x.Add(big), false)
	equal(t, x.error, "Larger than 10 B")
	equal(t, x.Add(txt), false)
	equal(t, x.Add(dir), false)
	equal(t, x.Add(filepath.Join(dir, "none.pdf")), false)
	equal(t, len(x.Files), 1)

	x.SetProgress(ok, 0.5)
	if v := plain(x.View(ctx(60))); !strings.Contains(v, "50% · 4 B · a report.pdf") {
		t.Errorf("progress:\n%s", v)
	}
	x.Fail(ok, "Upload failed")
	if !strings.Contains(plain(x.View(ctx(60))), "✗ Upload failed") {
		t.Error("failure not shown")
	}
	send(x, "n", "o", "enter")
	equal(t, x.error, "No such file")
	equal(t, x.path.Value, "no") // kept for correction
	x.Update(press("ctrl+d"))
	equal(t, len(x.Files), 0)

	equal(t, FormatBytes(1536), "1.5 KB")
	equal(t, FormatBytes(20<<20), "20 MB")
}

func sampleTree() *TreeTable {
	return &TreeTable{
		Columns: []GridColumn{{Title: "Account", Width: 20, Sortable: true}, {Title: "Total", Width: 8, Numeric: true, Sortable: true}},
		Rows: []*TreeRow{
			{Cells: []string{"Assets", "30"}, Children: []*TreeRow{{Cells: []string{"Cash", "20"}}, {Cells: []string{"Bank", "10"}}}},
			{Cells: []string{"Debts", "5"}},
		},
	}
}

func TestTreeTable(t *testing.T) {
	x := sampleTree()
	send(x, "right", ">", "s")
	var order []string
	for _, l := range x.flatten(x.Rows, 0) {
		order = append(order, l.row.Cells[0])
	}
	equal(t, strings.Join(order, " "), "Debts Assets Bank Cash")
	send(x, "down")
	equal(t, x.Selected().Cells[0], "Assets")
	send(x, "left", "down", "down")
	equal(t, x.Selected().Cells[0], "Assets")
}
