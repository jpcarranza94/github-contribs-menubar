# GitHub Contributions Menu Bar

A tiny macOS **menu bar widget** that tracks your GitHub contributions — today, this week, this year — and your pace toward an annual goal.

```
⚡8 · 2100/4k
```

Click it for the full breakdown:

```
GitHub Contributions — jpcarranza94
──────────────────────────────
Today: 8
This week (since Sun): 59
──────────────────────────────
Year: 2100 / 4000  (52%)
Remaining: 1900
Days left in 2026: 182
Need: 10.4/day to hit 4000
🟢 Projected: 4189 by Dec 31 (on pace)
──────────────────────────────
Open GitHub profile
Refresh now
```

## How it works

Three pieces, no server, no secrets stored:

1. **[SwiftBar](https://github.com/swiftbar/SwiftBar)** — a menu bar host that runs any script on a timer and renders its stdout. The refresh interval lives in the filename (`.10m.` = every 10 minutes).
2. **GitHub GraphQL API** — the script calls `gh api graphql` against `user.contributionsCollection.contributionCalendar`. Auth is handled by your existing `gh` login, so **no token is written into the script**.
3. **`jq` + `awk`** — parse the contribution calendar (today / week / year) and compute pace (percent, remaining, needed-per-day, projected year-end total).

```
SwiftBar ──runs .sh every 10m──▶ gh graphql ──▶ jq / awk ──▶ SwiftBar text ──▶ menu bar
```

## Requirements

- macOS
- [`gh`](https://cli.github.com) (GitHub CLI), authenticated: `gh auth login`
- `jq` (`brew install jq`)
- [SwiftBar](https://github.com/swiftbar/SwiftBar): `brew install --cask swiftbar`

## Install

```bash
# 1. install deps
brew install --cask swiftbar
brew install jq gh
gh auth login          # if not already logged in

# 2. drop the plugin into your SwiftBar plugin folder
mkdir -p ~/.swiftbar/plugins
cp plugins/github-contribs.10m.sh ~/.swiftbar/plugins/
chmod +x ~/.swiftbar/plugins/github-contribs.10m.sh

# 3. point SwiftBar at that folder and launch
defaults write com.ameba.SwiftBar PluginDirectory "$HOME/.swiftbar/plugins"
open -a SwiftBar
```

## Configure

Edit the top of `plugins/github-contribs.10m.sh`:

```bash
USER="jpcarranza94"   # your GitHub username
GOAL=4000             # your annual contributions goal
```

- **Change refresh interval** → rename the file: `.5m.`, `.30m.`, `.1h.`
- **Force a refresh** → click the menu → *Refresh now*

## Notes

- "This week" starts Sunday, matching GitHub's contribution graph.
- `Projected` extrapolates your current daily average across the whole year; `Need/day` is what it takes from here to hit the goal.
- The GraphQL contribution total matches exactly the number on your GitHub profile graph.

## License

MIT — see [LICENSE](LICENSE).
