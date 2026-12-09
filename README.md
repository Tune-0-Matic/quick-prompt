# Quick Prompt

A small dark-mode prompt manager for Windows, built in Godot 4.7 (GDScript only, no plugins).
Save the prompts you reuse, search them, and copy one with a single click.

It is meant to stay open all day. The app uses low-processor mode, so it only redraws when something changes. It sleeps 33 ms between idle checks, or 100 ms while unfocused, and it uses the GL Compatibility renderer.

## Run

1. Open `project.godot` in Godot 4.7.
2. Press F5.

## Keyboard shortcuts

| Keys | Action |
|------|--------|
| `Ctrl+N` | New prompt |
| `Ctrl+F` | Focus search |

## Where prompts are stored

All prompts live in `user://prompts.json`, which is plain readable JSON. On Windows that is:

```
%APPDATA%\Godot\app_userdata\Quick Prompt\prompts.json
```

Copy that file to back up your prompts. Each save writes a temp file first and then renames it over the old one, so a crash can't leave a half-written file. If the file ever stops parsing, the app moves it aside as `prompts.json.bad-<time>` and doesn't overwrite it.

Each entry looks like this:

```json
{ "id": "...", "title": "...", "category": "...", "content": "...", "created_at": "...", "updated_at": "..." }
```

## Build a standalone .exe

You need the Godot 4.7 export templates installed (in the editor: **Editor → Manage Export Templates**). Then run:

```
godot --headless --path . --export-release "Windows Desktop" build/QuickPrompt.exe
```

The `Windows Desktop` preset in `export_presets.cfg` builds a release exe with no console window. It embeds the game data in the exe, ships no D3D12 or ANGLE DLLs, and leaves out `tests/`. The result is a single `build/QuickPrompt.exe` with nothing else to copy. `build/` is git-ignored.

## Tests

```
godot --headless --path . -s res://tests/test_storage.gd   # JSON save/load/delete, corrupt-file handling
godot --path . -s res://tests/test_ui.gd                   # drives the real UI with throwaway data
```

Both tests print `OK` and exit with 0 when they pass. They never touch your real `prompts.json`.

## Layout

```
scenes/   main.tscn, prompt_card.tscn, prompt_modal.tscn
scripts/  main.gd, prompt_card.gd, prompt_modal.gd, storage_manager.gd (autoload "Storage")
theme/    dark_theme.tres (project-wide theme)
tests/    test_storage.gd, test_ui.gd
```
