#!/usr/bin/env bash
# Run from this folder:  bash setup.sh   (needs git, Node.js and GitHub CLI "gh")
set -euo pipefail
for t in git node npm gh openssl; do command -v $t >/dev/null || { echo "Please install $t first."; exit 1; }; done
command -v vercel >/dev/null || npm install -g vercel

gh auth status >/dev/null 2>&1 || gh auth login      # opens your browser
vercel whoami >/dev/null 2>&1 || vercel login

printf '.env*\n!.env.example\n.vercel\n__pycache__/\n' > .gitignore
[ -d .git ] || git init -b main
git add -A; git diff --cached --quiet || git commit -m "People's Digital Library"
if git remote get-url origin >/dev/null 2>&1; then git push -u origin HEAD
else gh repo create peoples-library --private --source=. --push; fi

vercel link --yes
echo "Adding the free Neon database (accept the terms if asked)..."
vercel install neon --billing-plan free -e production -e preview || {
  echo "Add Neon from your project's Storage tab on vercel.com, then press Enter."; read -r; }

put() { printf '%s' "$2" | vercel env add "$1" production --force >/dev/null; echo "saved $1"; }
read -rp  "Gmail address that sends activation emails: " GU
read -rsp "Gmail app password (hidden): " GP; echo
read -rp  "Your admin email: " AE
read -rsp "Gemini API key (hidden): " GK; echo
CS=$(openssl rand -hex 32)
put GMAIL_USER "$GU"; put GMAIL_APP_PASSWORD "${GP// /}"; put ADMIN_EMAIL "$AE"
put GEMINI_API_KEY "$GK"; put CRON_SECRET "$CS"

vercel deploy --prod
read -rp "Paste your site's main address from the Vercel dashboard (https://...): " URL
gh secret set APP_URL --body "${URL%/}"
gh secret set CRON_SECRET --body "$CS"
echo "Done. Open ${URL%/} and register with $AE."
