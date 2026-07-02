#!/bin/bash
#
# <xbar.title>GitHub Contributions Tracker</xbar.title>
# <xbar.version>v1.0</xbar.version>
# <xbar.author>jpcarranza</xbar.author>
# <xbar.desc>Tracks today's / this week's / this year's GitHub contributions and progress toward an annual goal.</xbar.desc>
# <xbar.dependencies>gh,jq</xbar.dependencies>
#
# SwiftBar metadata
# <swiftbar.hideAbout>false</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>false</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>false</swiftbar.hideLastUpdated>

# ---- config ----
USER="jpcarranza94"
GOAL=4000
# ----------------

export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

YEAR=$(date +%Y)
TODAY=$(date +%F)
NOW=$(date -u +%FT%TZ)
DOW=$(date +%w)                         # 0=Sun .. 6=Sat
WEEK_START=$(date -v-"${DOW}"d +%F)     # Sunday of current week
DOY=$(date +%j | sed 's/^0*//')         # day-of-year, no leading zero
DAYS_IN_YEAR=$(date -v1y -v1m -v1d -v-1d +%j 2>/dev/null); DAYS_IN_YEAR=${DAYS_IN_YEAR:-365}
# robust days-in-year: Dec 31 day-of-year
DAYS_IN_YEAR=$(date -j -f "%Y-%m-%d" "${YEAR}-12-31" +%j 2>/dev/null | sed 's/^0*//')
DAYS_LEFT=$(( DAYS_IN_YEAR - DOY ))

RESP=$(gh api graphql \
  -f query='query($login:String!,$from:DateTime!,$to:DateTime!){user(login:$login){contributionsCollection(from:$from,to:$to){contributionCalendar{totalContributions weeks{contributionDays{date contributionCount}}}}}}' \
  -f login="$USER" \
  -f from="${YEAR}-01-01T00:00:00Z" \
  -f to="$NOW" 2>/dev/null)

if [ -z "$RESP" ] || echo "$RESP" | jq -e '.errors' >/dev/null 2>&1; then
  echo "⚠️ GH"
  echo "---"
  echo "Failed to fetch contributions"
  echo "Check: gh auth status | refresh=true"
  echo "Refresh | refresh=true"
  exit 0
fi

read TODAY_N WEEK_N YEAR_N < <(echo "$RESP" | jq -r --arg today "$TODAY" --arg ws "$WEEK_START" '
  .data.user.contributionsCollection.contributionCalendar as $c
  | ([$c.weeks[].contributionDays[] | select(.date==$today) | .contributionCount] | add // 0) as $t
  | ([$c.weeks[].contributionDays[] | select(.date>=$ws)   | .contributionCount] | add // 0) as $w
  | "\($t)\t\($w)\t\($c.totalContributions)"')

# ---- pace math (awk for floats) ----
read PCT REMAIN NEED PROJ ONPACE < <(awk -v y="$YEAR_N" -v g="$GOAL" -v doy="$DOY" -v dleft="$DAYS_LEFT" -v diy="$DAYS_IN_YEAR" 'BEGIN{
  pct = (y/g)*100;
  remain = g - y;
  need = (dleft>0)? remain/dleft : 0;
  proj = (doy>0)? (y/doy)*diy : y;
  onpace = (proj>=g)?1:0;
  printf "%.0f %d %.1f %.0f %d", pct, remain, need, proj, onpace;
}')

if [ "$ONPACE" = "1" ]; then PACE_ICON="🟢"; PACE_TXT="on pace"; PACE_COLOR="#2ea043"; else PACE_ICON="🔴"; PACE_TXT="behind"; PACE_COLOR="#f85149"; fi

# ---- menu bar line ----
echo "⚡${TODAY_N} · ${YEAR_N}/$((GOAL/1000))k | font=Menlo"
echo "---"
echo "GitHub Contributions — $USER | href=https://github.com/$USER"
echo "---"
echo "Today: ${TODAY_N} | font=Menlo"
echo "This week (since Sun): ${WEEK_N} | font=Menlo"
echo "---"
echo "Year: ${YEAR_N} / ${GOAL}  (${PCT}%) | font=Menlo"
echo "Remaining: ${REMAIN} | font=Menlo"
echo "Days left in ${YEAR}: ${DAYS_LEFT} | font=Menlo"
echo "Need: ${NEED}/day to hit ${GOAL} | font=Menlo"
echo "${PACE_ICON} Projected: ${PROJ} by Dec 31 (${PACE_TXT}) | font=Menlo color=${PACE_COLOR}"
echo "---"
echo "Open GitHub profile | href=https://github.com/$USER"
echo "Refresh now | refresh=true"
