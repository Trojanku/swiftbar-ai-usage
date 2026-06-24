#!/bin/bash
#
# <bitbar.title>Claude Code Usage</bitbar.title>
# <bitbar.version>1.0.0</bitbar.version>
# <bitbar.author>kuba</bitbar.author>
# <bitbar.desc>Claude Code usage in the macOS menu bar: % of the current 5-hour session used, time left, tokens, burn rate and cost — read locally via ccusage. Inspired by waybar-ai-usage.</bitbar.desc>
# <bitbar.dependencies>node,ccusage</bitbar.dependencies>
# <swiftbar.hideAbout>false</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>false</swiftbar.hideRunInTerminal>
#
# Equivalent of https://github.com/NihilDigit/waybar-ai-usage for the macOS
# menu bar via SwiftBar. Reads local ~/.claude usage logs through `ccusage`.

# Make sure homebrew + global npm bins are on PATH (SwiftBar runs with a minimal env)
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

# Claude logomark — official clay (#d97757) 28px transparent PNG, base64. Menu bar.
LOGO="$(cat <<'B64'
iVBORw0KGgoAAAANSUhEUgAAABwAAAAcCAYAAAByDd+UAAABh0lEQVR42t1Wy40DIQydEiiBEihhSuC2V0qY217pgBIoYUqgBM57ogRKmM1KRnqyTAYitIpysJTYwOM9/Jnt5/tr+0/b3g1QPaySaSFuH3asBPw77CILQrxSbBmgBsBKjFvMgJ+rsrO1U28YABTl28mXGFgmfxwFPNjBCqQrAiBKneFyQ4Ao4QmyOPA78nn2PzL5zSjDBBsLbCzgUwBo2IUuyt6ppPHstgdIeFH8BMDrJpuHkmYHVk1iZJmgRtuavKLwPWOAzLlPs3ywtN/NtjbDMlCyRIcnIVYkwEyLmwU6wMMb3oEi+3YBi02A98XUsRGQSNLpVdNCTzBElonUGQZUUNSVZS4ebsmCoEodAWwZWiEpHKS/xMoJpeVR5mdZWVjhK2DooAGgfBLo7RvaTj/N0Fk8zMEC4BF+TwEm1g8DG08n1Ba2PANDO76apQ7YbsAK52BkrW2Hp5gCNLQxg7SqM3gLU0FJU/8O8GRgvcH7zD/dvFVndPlOc1j+XdrGlv2ID+Hl9gu36PXOs9BUhAAAAABJRU5ErkJggg==
B64
)"

CCUSAGE="$(command -v ccusage)"

if [ -z "$CCUSAGE" ]; then
  echo "Claude: ccusage missing"
  echo "---"
  echo "Install with: npm install -g ccusage | bash=true terminal=true"
  exit 0
fi

JSON="$("$CCUSAGE" blocks --json 2>/dev/null)"

if [ -z "$JSON" ]; then
  echo "Claude: --"
  echo "---"
  echo "No active session block"
  exit 0
fi

python3 - "$JSON" "$LOGO" <<'PY'
import sys, json
from datetime import datetime, timezone

LOGO = sys.argv[2] if len(sys.argv) > 2 else ""
IMG = f" | image={LOGO}" if LOGO else ""

try:
    data = json.loads(sys.argv[1])
    blocks = data.get("blocks", [])
except Exception:
    print("Claude: parse error")
    sys.exit(0)

# Session limit estimate = your largest completed 5h block (self-calibrating,
# same idea as ccusage's --token-limit max). Used to compute "% used".
active = next((x for x in blocks if x.get("isActive")), None)
limit = max((x.get("totalTokens", 0) or 0)
            for x in blocks
            if not x.get("isActive") and not x.get("isGap")) if blocks else 0

if not active:
    # No active 5-hour block -> idle
    print(f"Claude idle{IMG}")
    print("---")
    print("No active 5-hour usage block")
    print("Refresh | refresh=true")
    sys.exit(0)

b = active
cost = b.get("costUSD", 0) or 0
tokens = b.get("totalTokens", 0) or 0
models = b.get("models", []) or []
proj = b.get("projection", {}) or {}
burn = b.get("burnRate", {}) or {}
remaining = proj.get("remainingMinutes", 0) or 0
proj_cost = proj.get("totalCost", 0) or 0

# % of session usage already consumed vs. estimated limit
if limit > 0:
    pct_used = max(0, min(100, round(tokens / limit * 100)))
else:
    pct_used = None
pct_str = f"{pct_used}%" if pct_used is not None else "—"

# Color the text by how much is used up
if pct_used is None:
    color = "#888888"
elif pct_used < 60:
    color = "#3fb950"   # green
elif pct_used < 85:
    color = "#d29922"   # yellow
else:
    color = "#f85149"   # red

# Time left in the 5-hour block
hrs, mins = divmod(int(remaining), 60)
left = f"{hrs}h{mins:02d}m" if hrs > 0 else f"{mins}m"

tpm = (burn.get("tokensPerMinuteForIndicator") or 0)

def fmt_tok(n):
    if n >= 1_000_000:
        return f"{n/1_000_000:.1f}M"
    if n >= 1_000:
        return f"{n/1_000:.0f}k"
    return str(n)

# ---- Menu bar line ----
print(f"{pct_str} used · {left}{IMG}")

print("---")
print("Claude Code — active 5h block | size=13")

# Times
def parse(ts):
    try:
        return datetime.fromisoformat(ts.replace("Z", "+00:00")).astimezone()
    except Exception:
        return None

start = parse(b.get("startTime", ""))
end = parse(b.get("endTime", ""))
if start and end:
    print(f"Window: {start.strftime('%H:%M')} – {end.strftime('%H:%M')} | size=12")

print("---")
print(f"Session used: {pct_str} | color={color}")
print(f"Used: {fmt_tok(tokens)}" + (f" / ~{fmt_tok(limit)} est. limit" if limit else ""))
print(f"Time left: {left}")
print(f"Burn rate: {fmt_tok(int(tpm))} tok/min")
print(f"Cost so far: ${cost:.2f}")
print(f"Projected (block): ${proj_cost:.2f}")
if models:
    print("---")
    print("Models | size=12")
    for m in models:
        print(f"{m} | size=12")

print("---")
print("Daily report | bash=ccusage param1=daily terminal=true")
print("Live monitor | bash=ccusage param1=blocks param2=--live terminal=true")
print("Refresh | refresh=true")
PY
