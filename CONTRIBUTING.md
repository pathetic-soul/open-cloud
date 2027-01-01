# Contributing

Thanks for looking. This project is being built in public, one day at a time, one pull request per day. Issues and small pull requests are welcome.

## Before you start

- Open an issue first for anything bigger than a typo, so we can agree on the approach.
- Never include real data, hostnames, addresses, keys or passwords in an issue, a commit or a test.

## Set up

```bash
git clone https://github.com/pathetic-soul/open-cloud
cd open-cloud
uv sync --all-packages        # Python 3.12 is pinned in .python-version
uv tool install pre-commit && pre-commit install
uv run pytest
```

Some tests need Docker. Tests that need the real encrypted vault or a GPU are skipped automatically on other machines.

## Making a change

1. Branch from `main`.
2. Write the test first, then the code.
3. Commit with [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), for example `fix(files): keep etag on range responses`.
4. Add a line to `CHANGELOG.md` under `[Unreleased]`.
5. Run what CI runs before you push:

   ```bash
   uv sync --all-packages --frozen
   uv run ruff check . && uv run ruff format --check .
   uv run pytest
   ```

6. Open a pull request. Both CI jobs must be green before it can merge: `checks` (ruff and tests) and `secrets` (gitleaks).

## License

By contributing you agree that your contribution is licensed under the [AGPL-3.0](LICENSE).
