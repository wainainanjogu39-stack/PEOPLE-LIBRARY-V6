# The People's Digital Library + PIE Agent

## Quick setup
Create GitHub and Vercel accounts, get a Gmail app password and a Gemini key, then run `bash setup.sh`.

## Manual setup (free plans)
1. GitHub: create a repository and upload everything, including the `.github` folder.
2. Vercel: Add New > Project > import the repository.
3. In the project, open Storage and add **Neon** (free plan). It sets DATABASE_URL for you.
4. Add GMAIL_USER, GMAIL_APP_PASSWORD (needs 2-Step Verification), ADMIN_EMAIL, GEMINI_API_KEY (aistudio.google.com)
   and CRON_SECRET (any long random string). Redeploy.
5. APP_URL is detected automatically. Set it only for a custom address.
6. Open the site. It lists anything still missing. Register with ADMIN_EMAIL, then open Admin & Agent to fetch the first books.
7. Optional, to run the agent about every 30 minutes: in GitHub > Settings > Secrets and variables > Actions,
   add APP_URL (no trailing slash) and CRON_SECRET.

## How the agent runs by itself
- Vercel Cron calls /api/cron daily (free plan limit). Vercel sends CRON_SECRET automatically.
- `.github/workflows/agent.yml` calls it more often once the two GitHub secrets are set (GitHub may run it late).
- Or open Admin & Agent and press Autopilot.

Each run: discover public-domain books (Project Gutenberg) -> rights gate -> download text -> index ->
generate notes and questions -> check evidence exists in the book -> independent second-pass answer check -> publish.
Failed jobs retry 3 times and show in the console.
