# AIT tour — install it, then try every feature

A hands-on walkthrough: install AIT, point it at a model, and exercise
each feature in both frontends. Everything below is a "do this, see
that" step — work top to bottom or jump to a section.

The two binaries:

- **`ait`** — the TUI. Runs in any terminal emulator (also inside tmux
  or over SSH).
- **`ait-gui`** — the desktop app. Same session model plus panes
  (explorer, browser), a find bar, and mouse-friendly tabs.

## 1. Install

### Linux

Debian/Ubuntu — grab `ait-gui_<ver>_amd64.deb` from the release page
and install it; AIT lands in your app menu with its icon:

```sh
sudo dpkg -i ait-gui_*_amd64.deb        # or: sudo apt install ./ait-gui_*_amd64.deb
```

Any Linux or macOS — the shell installer puts the TUI binary under
`$HOME`, no sudo, and verifies the `.sha256` before running anything:

```sh
curl --proto '=https' --tlsv1.2 -LsSf https://github.com/Eng-Elias/ait/releases/latest/download/ait-installer.sh | sh
```

Windows — download `ait-gui-x86_64-pc-windows-msvc.msi` from the
release and double-click it; "AIT" appears in the Start Menu. (The
`.deb` and `.msi` ship starting with the first tagged release — until
then, build from source.)

From a Rust toolchain:

```sh
cargo install --git https://github.com/Eng-Elias/ait ait
cargo install --git https://github.com/Eng-Elias/ait ait-gui   # desktop app
```

## 2. Configure a provider

```sh
ait --init        # writes a commented settings.toml (won't overwrite; --force does)
```

Edit `$XDG_CONFIG_HOME/ait/settings.toml` (usually
`~/.config/ait/settings.toml`): point `base_model` under
`[agents.execution_profiles.default]` at the `config_key` of a model
declared under `[[agents.custom_endpoints.*.models]]`. The generated
file ships a working **local-Ollama** example — if you have
`ollama serve` running with a model pulled, it works with zero edits.
Any OpenAI- or Anthropic-compatible endpoint works; API keys come from
the environment or your keyring, never the file (details:
[docs/user-guide.md](docs/user-guide.md#providers)).

Sanity check: `ait --version`, `ait --print-schema`.

## 3. The TUI tour (`ait`)

Run `ait`. You land in a real shell — everything below happens inside it.

### 3.1 It's a real terminal first

- Run commands: `ls -la`, `top` (quit with `q`), `man bash` — full-screen
  apps work.
- Scroll history: `Shift+PageUp`/`Shift+PageDown`, `Shift+Home` (top),
  `Shift+End` (bottom). The status line shows the scroll offset.
- Select with the mouse, then `Ctrl+C` copies (watch for the `copied`
  toast). `Ctrl+Shift+C` always copies regardless of selection state.
  `Shift+Insert` pastes.
- Click anywhere — a live selection clears.

### 3.2 Tabs

- `Alt+T` new tab, `Alt+W` close, `Ctrl+PageUp`/`Ctrl+PageDown` move
  between them, `Alt+1..9` jumps straight to a tab.
- `Ctrl+Shift+←/→` reorders the active tab.

### 3.3 Natural language → command (needs a provider)

- Type `# list files larger than 10MB` and press **Enter** — a
  suggested command appears for review before anything runs.
- Alternative trigger: type a command-shaped line and press `Alt+Enter`.
- Don't like `#`? Set `input.suggest_trigger` in settings.toml —
  `## ` is a good alternative.

### 3.4 Semantic blocks & navigation

Shell integration is injected automatically (bash/zsh/fish), so every
command you run becomes a sealed *block* with its own boundaries.

- `Alt+↑` / `Alt+↓` — jump the view between block starts.
- `Alt+B` — select the current block's whole range, then `Ctrl+C` to
  copy it.

### 3.5 The agent panel

- `Alt+A` opens the agent panel on the right and focuses its input.
- Type a task — e.g. `find the largest file under /var/log` — and the
  agent runs commands against your real shell under the active
  execution profile's permission rules. Commands needing approval
  pause for a yes/no.
- `Esc` (while the panel is idle) hands typing back to the shell while
  the panel stays open; `Alt+A` refocuses or closes it.
- `Alt+P` — execution-profile picker (`↑/↓`, Enter). A profile decides
  what the agent may run without asking.
- `Alt+R` — the conversation picker: every past agent conversation,
  newest first. Enter resumes it into the panel; `Ctrl+D` deletes
  behind a one-key confirm.

### 3.6 Leaving

`Alt+Q` exits and restores your host terminal.

## 4. The GUI tour (`ait-gui`)

Run `ait-gui` (or find "AIT" in your app menu on a packaged install).
Everything from §3 works — same keymap — plus mouse affordances and
the panes below.

### 4.1 The same session, nicer chrome

- Tabs are chips: click to switch, **drag to reorder**, `×` to close.
- Scrollback scrolls with the wheel; a right-edge **scrollbar** appears
  once there's history — drag its thumb.
- Ctrl+click a **file path** printed in output → opens it in the
  explorer pane; Ctrl+click a **URL** → opens it in the browser pane.
- The status strip shows the cwd — hover it when the window is narrow
  to see the full path.

### 4.2 Panes (GUI-only)

- `Ctrl+Shift+E` — **explorer**: a file tree of the session's cwd;
  select a file for a preview, scroll the preview with the wheel.
- `Ctrl+Shift+B` — **browser**: an embedded webview (needs webkit2gtk,
  part of the packaged builds). Type a URL in its address bar.
- Focus model: clicking a pane gives it the keyboard — a border marks
  the focused pane. Click the grid (or `Esc`) to hand input back to
  the shell while the pane stays open.

### 4.3 Find

`Ctrl+Shift+F` (`⌘F` on macOS) opens the find bar; search output,
Enter hops between matches, `Esc` closes.

## 5. Beyond the window

### 5.1 SSH with integration

From inside a session, plain `ssh <host>` is quietly wrapped: the
remote shell gets the same integration (blocks, status, agent tools)
bootstrapped over a throwaway script — no remote dotfiles touched. The
status line marks the tab `ssh:<host>`. Policy lives in `[ssh]`
(allowlist/denylist, `AIT_SSH_OFF=1` to opt out per session;
[user guide](docs/user-guide.md#ssh)).

### 5.2 Headless agent runs

```sh
ait --headless "show disk usage of the top 5 directories under ~" --profile default
```

Assistant text streams to stdout (pipe it), tool calls go to stderr,
prompts auto-deny so it can never park. Exit `0` done / `2` step
budget / `130` Ctrl+C.

### 5.3 Drive a running instance — `ait ctl`

```sh
ait ctl open-tab                          # new tab, prints its JSON id
ait ctl send "htop"                       # type+Enter into the active tab
ait ctl send --no-enter "echo half"       # leaves text on the input line
ait ctl last-block --exit                 # exit code of the newest block
```

Multiple aits running? `AIT_CTL_SOCKET` picks the instance.

## 6. Quick checks if something's off

- `ait --version` — did you get the version you installed?
- Config not applying? Confirm the path —
  `~/.config/ait/settings.toml` — and run `ait --print-schema` to see
  the resolved config.
- Suggest/agent silent? Check `base_model` → a model whose endpoint's
  `base_url` + `schema` actually reach your provider
  (`curl <base_url>/models` is a fast probe).
- GUI browser pane empty on Wayland? The webview needs X11/XWayland —
  the packaged builds handle this; a source build may need the `web`
  feature's system deps (webkit2gtk-4.1 dev packages).
- Deep reference: [docs/user-guide.md](docs/user-guide.md) covers
  every settings.toml table, secrets, MCP, skills, and the ctl
  protocol.
