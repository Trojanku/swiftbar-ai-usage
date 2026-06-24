<div align="center">
  <img src="assets/logo.png" width="48" alt="Claude logo" />
  <h1>swiftbar-ai-usage</h1>
  <p>Claude Code usage in your macOS menu bar.</p>
</div>

A tiny [SwiftBar](https://github.com/swiftbar/SwiftBar) plugin that shows how much of your
current Claude Code **5‑hour session** you've used, right in the menu bar — with the official
Claude logomark. It's the macOS counterpart to
[NihilDigit/waybar-ai-usage](https://github.com/NihilDigit/waybar-ai-usage) (Linux/Waybar).

```
✳ 8% used · 4h34m
```

Click it for a breakdown: session window, % used, tokens vs. estimated limit, time left,
burn rate, cost so far, projected cost, and active models.

## How it works

All data is read **locally** from `~/.claude/projects/**/*.jsonl` via
[`ccusage`](https://github.com/ryoppippi/ccusage) — no login, no cookies, no network.

Every 30 seconds the plugin runs `ccusage blocks --json`, then:

- finds the active 5‑hour block,
- estimates your session limit as your **largest completed block** (the same idea as
  ccusage's `--token-limit max`),
- shows `tokens_used / limit` as **% used**, color‑coded green → yellow → red.

> ⚠️ The limit is an **estimate** from your own usage history, not Claude's published quota.
> It's a good relative gauge and self‑calibrates over time. (The Waybar project gets the
> *real* limit by authenticating to claude.ai; this stays fully local instead.)

## Requirements

- macOS with [SwiftBar](https://github.com/swiftbar/SwiftBar) — `brew install --cask swiftbar`
- [Node.js](https://nodejs.org/) (for `ccusage`)
- [Claude Code](https://claude.com/claude-code) (so there are usage logs to read)

## Install

### One‑liner

```bash
git clone https://github.com/<you>/swiftbar-ai-usage.git
cd swiftbar-ai-usage
./install.sh
```

The script installs `ccusage` if missing, copies the plugin into your SwiftBar plugin
directory, and refreshes SwiftBar.

### Manual

```bash
npm install -g ccusage
cp claude_usage.30s.sh "$(defaults read com.ameba.SwiftBar PluginDirectory)/"
chmod +x "$(defaults read com.ameba.SwiftBar PluginDirectory)/claude_usage.30s.sh"
open "swiftbar://refreshallplugins"
```

## Configuration

- **Refresh rate** — change the `30s` in the filename (`claude_usage.30s.sh`).
  e.g. `claude_usage.10s.sh` for every 10 seconds, `1m` for every minute.
- **Thresholds / colors** — edit the `pct_used` color blocks in the script.
- **Logo** — the Claude logomark is embedded as a base64 PNG. Regenerate it at a different
  size with [`scripts/render_claude_logo.py`](scripts/render_claude_logo.py).

## Why no menu flicker?

This plugin deliberately does **not** set `refreshOnOpen`, so opening the dropdown shows the
last result instantly instead of re‑running the (~1.5s) script and blanking the menu‑bar item.

## Credits

- Inspired by [NihilDigit/waybar-ai-usage](https://github.com/NihilDigit/waybar-ai-usage).
- Usage data via [ryoppippi/ccusage](https://github.com/ryoppippi/ccusage).
- The Claude logomark is a trademark of Anthropic; included here for identification only.

## License

[MIT](LICENSE)
