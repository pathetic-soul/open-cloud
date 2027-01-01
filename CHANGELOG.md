# Changelog

All notable changes to this project are recorded here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Public repository with the AGPL-3.0 license, security policy, contributing guide and code of conduct.
- Secret scanning with gitleaks before every commit and in CI.
- `docs/hardware.md`: the vault drive's model, link, SMART health baseline and a full read test, plus how to read SMART through the JMS583 enclosure.
- uv workspace on Python 3.12 with the `pc-api` and `pc-monitor` packages and one lockfile.
- ruff lint and format in pre-commit and CI.
- Test that fails the build if any Compose stack publishes a port on anything but `127.0.0.1`.
- CI `checks` job (locked sync, ruff, pytest) beside the `secrets` job, and Dependabot for uv and GitHub Actions.
