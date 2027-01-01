# Personal Cloud

A private cloud for one household, running on a single laptop. Files, photos, databases, S3 storage, an OpenAI-style AI API and AI workflows, all stored in an encrypted vault on an external SSD and reachable only over Tailscale.

[![CI](https://github.com/pathetic-soul/open-cloud/actions/workflows/ci.yml/badge.svg)](https://github.com/pathetic-soul/open-cloud/actions/workflows/ci.yml)
[![License: AGPL v3](https://img.shields.io/badge/license-AGPL--3.0-blue.svg)](LICENSE)

> **Status: under construction, in public.** Built in 60 days from 29 December 2026, one day at a time. Each day's work lands as one pull request that closes that day's issue. Nothing here is ready for anyone else's data yet.

## What it does (when finished)

| Area | What you get | Release |
|---|---|---|
| Foundation | Encrypted vault (LUKS2) that services refuse to start without, Tailscale-only access, firewall, monitor that works while the vault is locked | v0.1 |
| Files | Accounts and family invites, checksummed file store, resumable uploads, versions, trash, WebDAV, sharing, quotas | v0.2 |
| Backup | Nightly compressed, encrypted, versioned backup with restic, proven by a full restore drill | v0.2 |
| Photos | [Immich](https://immich.app) for every family member, with imports checked file by file | v0.3 |
| Developer cloud | Postgres per project, S3-compatible storage, scoped API keys, OpenAI-style AI API on the local GPU (models chosen to fit the card), app hosting without exposing the Docker socket | v0.4 |
| Operations | Health history, phone alerts, an outside watchdog, heat and battery care, a security review, a rebuild-from-nothing drill | v1.0 |
| AI workflows | Ask your files with sources, private chat, voice notes to text, document sorting with approval, daily digest, read-only MCP access for coding tools | v1.1 |

## Architecture

```
 Phones and laptops
        |  Tailscale (WireGuard), HTTPS
        v
+----------------------------- host laptop ------------------------------+
|  Caddy: the only entry point                                           |
|    |              |                  |                                 |
|  Web app      Cloud API          Monitor  <- runs while vault is locked|
|  Immich       (FastAPI)          (FastAPI + SQLite)                    |
|                  |                                                     |
|  ===== external USB SSD: encrypted vault (LUKS2, ext4) =====           |
|  | Postgres | files | S3 | Immich library and database |              |
|  ===========================================================          |
|                  |                                                     |
|          GPU and CPU workers (photo AI, embeddings, speech)            |
+------------------------------------------------------------------------+
        |  restic: compressed, encrypted, deduplicated
        v
   Local backup repository (and a second drive kept elsewhere)
```

## Security model, in short

- Nothing listens on the public internet. Every container port binds to `127.0.0.1`, and a test fails the build if one doesn't.
- All personal data lives in the encrypted vault. Services are bound to the vault mount and stop within seconds if the drive disappears.
- The web API never gets the Docker socket or root. A tiny helper accepts a fixed list of named actions, and logs each one.
- Secrets never enter the repo. Pre-commit and CI scan the full history with gitleaks.
- AI workflows cannot delete, move or send anything without an approval, so text hidden in a file cannot trigger an action.

Report vulnerabilities privately: see [SECURITY.md](SECURITY.md).

## Hardware it is built and tested on

A laptop with an i5-13420H, 64 GB RAM and an RTX 4050 (6 GB), running Ubuntu, with a 512 GB NVMe SSD in a USB enclosure as the vault. Anything similar with Docker, systemd and a spare drive should work. [docs/hardware.md](docs/hardware.md) records the exact drive, its health baseline and the quirks found on the way.

Other graphics cards, or none: `pc-hw` (from v0.3) detects NVIDIA, AMD and Intel cards and picks Immich's backend and the AI models that fit the card's memory. From v1.0, [docs/hardware.md](docs/hardware.md) also lists what is tested on real hardware and what is only checked in CI.

## Repository layout

| Path | What |
|---|---|
| `apps/` | Python services in one uv workspace (`api`, `monitor` so far) and, later, the Next.js web app |
| `deploy/` | systemd units, Caddyfile, Compose stacks, host scripts |
| `docs/` | Decisions, runbooks and release notes |
| `examples/` | Sample apps and API examples, run by CI |
| `scripts/` | Deploy, backup, restore and test helpers |
| `tests/` | Repo-wide tests, such as the rule that every container port binds to `127.0.0.1` |

## License

[AGPL-3.0](LICENSE). If you run a modified version as a service for other people, you must offer them its source.
