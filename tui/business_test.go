package sutra

import (
	"strings"
	"testing"
)

func TestViewSettings(t *testing.T) {
	x := &ViewSettings{
		Open:    true,
		Sorts:   []ViewField{{Key: "uses", Label: "Uses"}},
		Filters: []ViewField{{Key: "kind", Label: "Kind", Values: []string{"card"}}},
	}
	// Original order, Uses, Descending, card.
	send(x, "down", "space", "down", "space", "down", "space", "enter")
	equal(t, x.Open, false)
	equal(t, x.Value.SortBy, "uses")
	equal(t, x.Value.Descending, true)
	equal(t, strings.Join(x.Value.Filters["kind"], ","), "card")

	x.Open = true
	send(x, "r", "esc")
	equal(t, x.Value.SortBy, "uses") // cancelled, so unchanged

	got := Settings{SortBy: "uses", GroupBy: "kind"}.Apply([]map[string]string{
		{"n": "a", "uses": "30", "kind": "x"}, {"n": "b", "uses": "9", "kind": "y"}, {"n": "c", "uses": "100", "kind": "x"},
	})
	equal(t, got[0].Name+got[1].Name, "yx") // 9 sorts first, as a number
	equal(t, got[1].Rows[0]["n"]+got[1].Rows[1]["n"], "ac")
}

func TestWizard(t *testing.T) {
	name := &Input{Label: "Name"}
	finished := false
	x := &Wizard{OnFinish: func() { finished = true }, Steps: []WizardStep{
		{Title: "Account", Content: name, Validate: func() string {
			if name.Value == "" {
				return "Name is required"
			}
			return ""
		}},
		{Title: "Confirm"},
	}}
	send(x, "ctrl+f")
	equal(t, x.At, 0)
	if !strings.Contains(plain(x.View(ctx(40))), "Name is required") {
		t.Error("error not shown")
	}
	send(x, "a", "ctrl+f")
	equal(t, x.At, 1)
	send(x, "ctrl+b")
	equal(t, x.At, 0)
	equal(t, name.Value, "a")
	send(x, "ctrl+f", "ctrl+f")
	equal(t, finished, true)
}

func suppliers() *ValueHelp {
	return &ValueHelp{Label: "Supplier", Columns: []string{"Code", "Name"}, Rows: [][]string{{"S01", "Acme"}, {"S02", "Bharat"}}}
}

func TestValueHelp(t *testing.T) {
	x := suppliers()
	send(x, "s", "0", "2", "enter")
	equal(t, x.Chosen()[1], "Bharat")
	send(x, "backspace")
	equal(t, x.Chosen() == nil, true)
	send(x, "enter")
	equal(t, x.code.Error, "No Supplier with code S0")
	x.Update(press("ctrl+o"))
	send(x, "a", "c", "enter")
	equal(t, x.Chosen()[0], "S01")
	equal(t, x.code.Error, "")
}

func TestEmptyState(t *testing.T) {
	v := plain(EmptyState{Status: Error, Title: "Could not load", Hint: "r: retry"}.View(ctx(30)))
	if !strings.Contains(v, "[✗]") || !strings.Contains(v, "r: retry") {
		t.Errorf("got:\n%s", v)
	}
}
