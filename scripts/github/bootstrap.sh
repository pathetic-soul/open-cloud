#!/usr/bin/env bash
# scripts/github/bootstrap.sh: milestones, labels and one issue per day. Run once.
set -euo pipefail
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
GUIDE=${GUIDE:?set GUIDE to the private guide README, e.g. GUIDE=~/"Personal Cloud/planning/guide/README.md"}

milestone() {  # title, due date (YYYY-MM-DD), description
  gh api "repos/$REPO/milestones" -f title="$1" -f due_on="$2T18:00:00Z" -f description="$3" >/dev/null
  echo "milestone $1"
}
milestone v0.1.0 2027-01-11 "Phase 1: foundation, vault, API, monitor, Immich"
milestone v0.2.0 2027-01-22 "Phase 2: accounts, files, WebDAV, backup and restore"
milestone v0.3.0 2027-01-29 "Phase 3: Immich in production and photo import"
milestone v0.4.0 2027-02-07 "Phase 4: object storage, API keys, AI API, app hosting"
milestone v1.0.0 2027-02-17 "Phase 5: monitoring, security, disaster recovery"
milestone v1.1.0 2027-02-26 "Phase 6: AI workflows"

for p in 1 2 3 4 5 6; do gh label create "phase-$p" --color "1d76db" --force >/dev/null; done
gh label create review  --color "c5def5" --description "Review day, no new features" --force >/dev/null
gh label create release --color "0e8a16" --description "Ships a tagged release" --force >/dev/null

release_for() {  # day -> milestone
  local d=$1
  if   [ "$d" -le 14 ]; then echo v0.1.0
  elif [ "$d" -le 25 ]; then echo v0.2.0
  elif [ "$d" -le 32 ]; then echo v0.3.0
  elif [ "$d" -le 41 ]; then echo v0.4.0
  elif [ "$d" -le 51 ]; then echo v1.0.0
  else echo v1.1.0; fi
}

# Rows look like: | [7](days/day-07.md) | Mon 4 Jan | 1 | The database, and a drive that disappears | |
grep -E '^\| \[[0-9]+\]' "$GUIDE" | while IFS='|' read -r _ day date phase title release _; do
  n=$(echo "$day" | sed -E 's/.*\[([0-9]+)\].*/\1/')
  nn=$(printf '%02d' "$n")
  title=$(echo "$title" | xargs)
  date=$(echo "$date" | xargs)
  labels="phase-$(echo "$phase" | xargs)"
  [[ "$title" == Review* ]] && labels="$labels,review"
  [[ "$release" == *v* ]] && labels="$labels,release"
  gh issue create \
    --title "Day $nn: $title" \
    --milestone "$(release_for "$n")" \
    --label "$labels" \
    --body "Planned for $date. Close this with the day's PR once every Prove it box is ticked." \
    </dev/null >/dev/null   # </dev/null stops gh from eating the loop's input
  echo "issue day $nn"
  sleep 1   # stay well under GitHub's rate limit for creating content
done
