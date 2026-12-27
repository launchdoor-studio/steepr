# Steepr waitlist

A Cloudflare Worker that saves signups from https://steepr.launchdoor.studio/android/ to a D1 database. It stores the email, the date, and the page on the site they came from.

## Run it locally

```sh
npm install
npm run migrate:local
npm run dev -- --var ALLOWED_ORIGIN:http://127.0.0.1:5173
```

Then run the website with `npm run dev` in `Website/`. In development the form posts to port 8787. The origin must match the website's address.

## Read the list

```sh
npx wrangler d1 execute steepr-waitlist --remote --command "SELECT count(*) FROM signups"
npx wrangler d1 execute steepr-waitlist --remote --command "SELECT source, count(*) AS signups FROM signups GROUP BY source ORDER BY signups DESC"
```

## Remove someone

```sh
npx wrangler d1 execute steepr-waitlist --remote --command "DELETE FROM signups WHERE email = 'name@example.com'"
```

Emails are stored in lowercase.
