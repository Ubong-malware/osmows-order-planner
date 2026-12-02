# Instructions for Claude

1. At the start of every session, read `doc.md` before exploring code. Trust its file map; only open files you need.
2. Deliver changes as patch files (one per feature commit) — the user applies them with `git apply` and commits from their own GitHub account. Don't push.
3. No GitHub Actions workflows in this repo.
4. When I say "wrap up": update `doc.md` (date, status, file map, decisions, known issues, one session-log line, keep last 5, under ~150 lines) and tell me in 3–4 lines what got done and what's next.
5. Don't commit secrets.
