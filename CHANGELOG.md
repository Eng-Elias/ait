# Changelog

All notable changes to AIT are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and releases use
[Semantic Versioning](https://semver.org/); the version lives once in the
root manifest's `[workspace.package]` (ADR-0015).

## [Unreleased]

## [2.0.1] - 2026-12-05

- fix(gui): keep egui keyboard focus off painted chrome — a `Tab`
  (shell completion) moved egui's focus onto the tab strip, and the
  following `Enter` activated the × chip, closing the last tab and
  exiting the app silently. All painted hit-regions now use the
  non-focusable `Sense::CLICK`/`DRAG` consts (#244, #245).
- release tooling: `verify-install.yml` gains `workflow_dispatch` for
  post-release asset verification; `.deb -2` fixes the
  `libxkbcommon-x11` runtime dependency; container/apt mirror
  hardening for the ubuntu-26.04 runners.

## [2.0.0] - 2026-12-01

The second release of AIT: the terminal gains a native desktop frontend
and Windows support, and ships branded installers for both platforms.
Four rounds (REQUIREMENTS.md §7) landed since 1.0.0:

- GUI frontend (R13): `ait-gui`, a native desktop terminal on
  eframe/egui + wgpu rendering the same frontend-agnostic `ait-app`
  session model — tabs, scrollback, blocks and the agent surface with
  no shell wrapper.
- GUI panels (R14): a file explorer and an embedded web browser as
  first-class GUI panels alongside the terminal.
- GUI automation testing (R15): the test-driver socket — structured
  screen dumps and input injection for the e2e scenario runner, with
  failure dumps under `target/e2e-failures/`.
- Windows support (R16): ConPTY sessions, `cmd`/PowerShell shell
  integration, Windows path seams and the msvc build leg.
- Installers & branding: a Windows MSI with Start Menu shortcut and
  branded exe, a Debian `.deb` with an app-menu entry, the app logo on
  the window/taskbar and README, and `TOUR.md` — the hands-on install
  + feature walkthrough.

## [1.0.0] - 2026-11-06

The first release of AIT: a local-first, provider-agnostic AI terminal —
a full TUI terminal emulator with an agent that reads your shell output,
suggests and runs commands, and works against any OpenAI-compatible
endpoint including local servers. Ships twelve rounds (REQUIREMENTS.md
§7):

- Terminal core (R01): a byte-fed VT emulator rendering into a styled
  cell grid, wrapped in a GPU-free ratatui TUI with tabs, scrollback and
  an input editor (R02).
- Configuration & providers (R03): `settings.toml` with layered config,
  endpoint schemas and model roles, secrets in env/keyring only, hot
  reload, `ait --init` and `ait --print-schema`.
- Natural language → command (R04): `# <task>` turns a sentence into a
  reviewed shell command against any configured provider.
- Shell integration & blocks (R05): OSC 7700 hooks for bash/zsh/fish
  give the terminal semantic command blocks and in-band agent execution.
- Agent mode (R06): a model↔tools loop that reads terminal output and
  runs commands under a permission engine (R07) of tunable execution
  profiles (`Alt+P` to switch).
- Persistence & planning (R08): a local-first SQLite store for agent
  conversations, transcripts, plans and replay.
- SSH & executor tiers (R09): `ssh()` snippet wrappers, remote sessions
  over ControlMaster and remote-aware agent tools.
- Depth features (R10–R11): an MCP client (`mcp.json`), a skills loader
  (`~/.config/ait/skills` + project `.ait/skills` roots), complete
  secret redaction, an input classifier, headless mode
  (`ait --headless "<task>"`) and the `ait ctl` control CLI.
- Packaging & release (R12): one workspace version, this changelog,
  cargo-dist release builds for Linux (gnu + musl, x86_64 + aarch64) and
  macOS (ARM + Intel), a checksum-verifying `ait-installer.sh`, and a
  man-page-style `ait --help`.

[Unreleased]: https://github.com/Eng-Elias/ait/compare/v2.0.0...HEAD
[2.0.0]: https://github.com/Eng-Elias/ait/releases/tag/v2.0.0
[1.0.0]: https://github.com/Eng-Elias/ait/releases/tag/v1.0.0
