package sutra

import (
	"fmt"
	"strconv"
	"strings"

	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

func activates(k tea.KeyPressMsg) bool {
	s := k.String()
	return s == "enter" || s == "space"
}

// step reads left/down as -1 and right/up as +1.
func step(k tea.KeyPressMsg) int {
	switch k.String() {
	case "left", "down":
		return -1
	case "right", "up":
		return 1
	}
	return 0
}

// ButtonKind sets a button's emphasis.
type ButtonKind int

// Button kinds, from most to least emphasis.
const (
	Primary ButtonKind = iota
	Secondary
	Tertiary
	Ghost
)

// Button runs OnPress on Enter or Space. It also serves as a link.
type Button struct {
	Label    string
	Kind     ButtonKind
	Disabled bool
	OnPress  func()
}

// Update implements Widget.
func (b *Button) Update(k tea.KeyPressMsg) bool {
	if b.Disabled || !activates(k) {
		return false
	}
	if b.OnPress != nil {
		b.OnPress()
	}
	return true
}

// View implements Widget.
func (b *Button) View(c Context) string {
	s := lipgloss.NewStyle().Padding(0, 2)
	switch b.Kind {
	case Primary:
		fill, on := c.Design.primary(c.P)
		s = s.Background(fill).Foreground(on)
	case Secondary:
		s = s.Background(c.P.Secondary).Foreground(c.P.OnSecondary)
	default:
		s = s.Foreground(c.P.AccentText)
	}
	label := b.Label
	switch {
	case b.Disabled:
		s, label = subtle(c).Padding(0, 2).Faint(true), label+" (off)"
	case b.Kind == Tertiary:
		label = "[" + label + "]"
	}
	c.Width -= 5
	return cursor(c, true) + s.Render(fit(less(c, 1), label))
}

// Checkbox is a square tick box.
type Checkbox struct {
	Label    string
	Checked  bool
	OnChange func(bool)
}

// Update implements Widget.
func (x *Checkbox) Update(k tea.KeyPressMsg) bool {
	if !activates(k) {
		return false
	}
	x.Checked = !x.Checked
	if x.OnChange != nil {
		x.OnChange(x.Checked)
	}
	return true
}

// View implements Widget.
func (x *Checkbox) View(c Context) string {
	mark := "[ ] "
	if x.Checked {
		mark = "[✓] "
	}
	return cursor(c, true) + text(c).Render(fit(less(c, 1), mark+x.Label))
}

// Switch is an on/off toggle that always says which it is.
type Switch struct {
	Label    string
	On       bool
	OnChange func(bool)
}

// Update implements Widget.
func (x *Switch) Update(k tea.KeyPressMsg) bool {
	if !activates(k) {
		return false
	}
	x.On = !x.On
	if x.OnChange != nil {
		x.OnChange(x.On)
	}
	return true
}

// View implements Widget.
func (x *Switch) View(c Context) string {
	state := "Off [■   ]"
	if x.On {
		state = "On  [   ■]"
	}
	return cursor(c, true) + text(c).Render(fit(less(c, 1), x.Label+"  "+state))
}

// Choice picks one option: a radio group, or a row when Inline (the
// segmented control and tabs).
type Choice struct {
	Label    string
	Options  []string
	Selected int
	Inline   bool
	OnChange func(int)
}

// Update implements Widget.
func (x *Choice) Update(k tea.KeyPressMsg) bool {
	d := step(k)
	if !x.Inline {
		d = -d // In a column, down moves to the next option.
	}
	if d == 0 {
		return false
	}
	x.Selected = clamp(x.Selected+d, 0, len(x.Options)-1)
	if x.OnChange != nil {
		x.OnChange(x.Selected)
	}
	return true
}

// View implements Widget.
func (x *Choice) View(c Context) string {
	var out []string
	for i, o := range x.Options {
		switch {
		case x.Inline && i == x.Selected:
			out = append(out, inverse(c).Render("["+o+"]"))
		case x.Inline:
			out = append(out, subtle(c).Render(" "+o+" "))
		case i == x.Selected:
			out = append(out, cursor(c, true)+strong(c).Render(fit(less(c, 1), "▣ "+o)))
		default:
			out = append(out, " "+text(c).Render(fit(c, "□ "+o)))
		}
	}
	head := ""
	if x.Label != "" {
		head = subtle(c).Render(x.Label) + "\n"
	}
	if !x.Inline {
		return head + lines(out...)
	}
	wrap := lipgloss.NewStyle()
	if c.Width > 0 {
		wrap = wrap.Width(c.Width - 1)
	}
	return head + cursor(c, true) + wrap.Render(strings.Join(out, ""))
}

// Input is a single line of text. Secret hides it; Ctrl+R reveals it.
// Suggestions make it a combo box, accepted with the right arrow.
type Input struct {
	Label       string
	Value       string
	Placeholder string
	Error       string
	Helper      string
	Secret      bool
	Suggestions []string
	OnChange    func(string)
	reveal      bool
}

func (x *Input) suggestion() string {
	if x.Value == "" {
		return ""
	}
	for _, s := range x.Suggestions {
		if strings.HasPrefix(strings.ToLower(s), strings.ToLower(x.Value)) && s != x.Value {
			return s
		}
	}
	return ""
}

// Update implements Widget.
func (x *Input) Update(k tea.KeyPressMsg) bool {
	before := x.Value
	switch s := k.String(); {
	case s == "backspace":
		if r := []rune(x.Value); len(r) > 0 {
			x.Value = string(r[:len(r)-1])
		}
	case s == "ctrl+u":
		x.Value = ""
	case s == "ctrl+r" && x.Secret:
		x.reveal = !x.reveal
	case s == "right" && x.suggestion() != "":
		x.Value = x.suggestion()
	case k.Text != "":
		x.Value += k.Text
	default:
		return false
	}
	if x.Value != before && x.OnChange != nil {
		x.OnChange(x.Value)
	}
	return true
}

// View implements Widget.
func (x *Input) View(c Context) string {
	shown := x.Value
	if x.Secret && !x.reveal {
		shown = strings.Repeat("•", len([]rune(x.Value)))
	}
	// Keep the end of a long value in view.
	if r := []rune(shown); c.Width > 8 && len(r) > c.Width-6 {
		shown = "…" + string(r[len(r)-(c.Width-7):])
	}
	body := text(c).Render(shown)
	if c.Focused {
		body += accent(c).Render("█")
		if s := x.suggestion(); s != "" {
			body += subtle(c).Render(" → " + s)
		}
	}
	if x.Value == "" && x.Placeholder != "" {
		body += subtle(c).Render(x.Placeholder)
	}
	label := x.Label
	if x.Secret {
		label += " (Ctrl+R shows)"
	}
	out := []string{subtle(c).Render(fit(c, label)), box(c, body)}
	switch {
	case x.Error != "":
		out = append(out, Error.style(c.P).Render(fit(c, "✗ "+x.Error)))
	case x.Helper != "":
		out = append(out, subtle(c).Render(fit(c, x.Helper)))
	}
	return lines(out...)
}

// Slider picks a number with the arrow keys. It also serves as a spin button.
type Slider struct {
	Label               string
	Value, Min, Max, By int
	OnChange            func(int)
}

// Update implements Widget.
func (x *Slider) Update(k tea.KeyPressMsg) bool {
	d := step(k)
	if d == 0 {
		return false
	}
	v := clamp(x.Value+d*max(x.By, 1), x.Min, x.Max)
	if v != x.Value {
		x.Value = v
		if x.OnChange != nil {
			x.OnChange(v)
		}
	}
	return true
}

func track(width, pos int) string {
	return strings.Repeat("━", pos) + "█" + strings.Repeat("─", width-pos)
}

// View implements Widget.
func (x *Slider) View(c Context) string {
	w := max(c.Width-14, 4)
	pos := 0
	if x.Max > x.Min {
		pos = (x.Value - x.Min) * w / (x.Max - x.Min)
	}
	return lines(
		subtle(c).Render(fit(c, x.Label)),
		cursor(c, true)+accent(c).Render(track(w, pos))+" "+strong(c).Render(strconv.Itoa(x.Value)),
	)
}

// RangeSlider picks two bounds that cannot cross. Space switches between them.
type RangeSlider struct {
	Label            string
	Lo, Hi, Min, Max int
	high             bool
}

// Update implements Widget.
func (x *RangeSlider) Update(k tea.KeyPressMsg) bool {
	if k.String() == "space" {
		x.high = !x.high
		return true
	}
	d := step(k)
	if d == 0 {
		return false
	}
	if x.high {
		x.Hi = clamp(x.Hi+d, x.Lo, x.Max)
	} else {
		x.Lo = clamp(x.Lo+d, x.Min, x.Hi)
	}
	return true
}

// View implements Widget.
func (x *RangeSlider) View(c Context) string {
	end := "lower"
	if x.high {
		end = "upper"
	}
	s := fmt.Sprintf("%d to %d (%s, Space switches)", x.Lo, x.Hi, end)
	return lines(subtle(c).Render(fit(less(c, 1), x.Label)), cursor(c, true)+strong(c).Render(fit(less(c, 1), s)))
}

// Rating is a row of stars; filled and empty differ by shape.
type Rating struct {
	Label      string
	Value, Max int
}

// Update implements Widget.
func (x *Rating) Update(k tea.KeyPressMsg) bool {
	d := step(k)
	if d == 0 {
		return false
	}
	x.Value = clamp(x.Value+d, 0, x.Max)
	return true
}

// View implements Widget.
func (x *Rating) View(c Context) string {
	stars := strings.Repeat("★", x.Value) + strings.Repeat("☆", x.Max-x.Value)
	s := fmt.Sprintf("%s  %s %d/%d", x.Label, stars, x.Value, x.Max)
	return cursor(c, true) + text(c).Render(fit(less(c, 1), s))
}
