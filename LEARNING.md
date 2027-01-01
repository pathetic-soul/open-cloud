# Learning log

Three lines a day, written before the day's last commit:

1. **Built:** what works now that didn't this morning.
2. **Surprised:** what behaved differently from what I expected, and why.
3. **Explain:** one idea from today, in words a friend would understand.

Newest day at the top.

---

## Day 3 · Thu 31 Dec 2026

- **Built:** A uv workspace with two packages and one lockfile, ruff and gitleaks in pre-commit, a test that fails the build if any container port listens beyond `127.0.0.1`, and a two-job CI with Dependabot watching dependencies and actions.
- **Surprised:** `pre-commit autoupdate` moved gitleaks backwards, from v8.30.1 to v8.30.0, because it only follows annotated release tags; "update" doesn't always mean newer, so I read the diff. Also, pytest with no tests exits with code 5, which CI counts as a failure, while "1 skipped" passes.
- **Explain:** A lockfile is a shopping list with exact brands and sizes instead of "some milk", so anyone who follows it, including CI, ends up with exactly the same setup as my laptop.

## Day 2 · Wed 30 Dec 2026

- **Built:** The vault drive has a permanent name that survives re-plugging, a recorded health baseline (PASSED, 0 media errors, 24% worn), and a full read of all 512 GB with zero errors.
- **Surprised:** The "new" drive is a second-hand OEM laptop SSD with 97.6 TB already written, and its health was invisible until I turned off UAS for the enclosure. Also, Ubuntu 26.04's `dd` is a Rust rewrite that fails with direct I/O here; `gnudd` worked.
- **Explain:** `/dev/sda` is like a seat number given out in arrival order, so the same drive can sit elsewhere tomorrow; `/dev/disk/by-id/` is its name tag, built from model and serial, so scripts always find the right drive.

## Day 1 · Tue 29 Dec 2026

- **Built:** A public AGPL-3.0 repo where a gitleaks pre-commit hook refuses secrets before they become commits, `main` can't be deleted or force-pushed, and the 60-day plan is tracked as 6 release milestones and 60 issues.
- **Surprised:** `pre-commit run --all-files` said "Passed" while scanning only `LICENSE`, because it checks tracked files only; `gitleaks dir .` was needed to scan the new, untracked ones. Also, a `git push` from the wrong folder targets whatever remote that folder has, so I check `git remote -v` before pushing.
- **Explain:** A program listening on `127.0.0.1` is like a phone that only takes calls from inside the house; one on `0.0.0.0` takes calls from anyone on the Wi-Fi. That's why port 3000 is open to my network today and Postgres on 5432 isn't.
