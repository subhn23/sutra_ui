# Sutra UI for the terminal

Components for [Bubble Tea v2](https://charm.land/bubbletea). Read
[GUIDELINES.md](GUIDELINES.md) before building a screen.

```bash
go run ./cmd/demo          # add -retro, or switch with Ctrl+K
go test ./...
```

Interactive components implement `Widget`:

```go
type Widget interface {
	Update(tea.KeyPressMsg) bool // true if the key was used
	View(Context) string
}
```

```go
form := &sutra.Form{Widgets: []sutra.Widget{
	&sutra.Input{Label: "Name"},
	&sutra.Switch{Label: "Sync"},
}}
// In your model's Update:  form.Update(msg)
// In View:  form.View(sutra.Context{P: sutra.Dark, Width: 60, Focused: true})
```
