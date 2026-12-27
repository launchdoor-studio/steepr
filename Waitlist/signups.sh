#!/bin/sh
# Shows how many people joined the Android waitlist, and which page they came from.
cd "$(dirname "$0")" || exit 1
export WRANGLER_HIDE_BANNER=true

result=$(npx wrangler d1 execute steepr-waitlist --remote --json \
  --command "SELECT source, count(*) AS signups, max(joined_on) AS latest FROM signups GROUP BY source ORDER BY signups DESC") || {
  echo "$result"
  echo "Couldn't read the waitlist. If you're logged out, run: npx wrangler login"
  exit 1
}

printf '%s' "$result" | node -e '
  const rows = JSON.parse(require("fs").readFileSync(0, "utf8"))[0].results
  const total = rows.reduce((sum, row) => sum + row.signups, 0)
  console.log(`Android waitlist: ${total} ${total === 1 ? "signup" : "signups"}`)
  if (total) console.table(rows)
'
