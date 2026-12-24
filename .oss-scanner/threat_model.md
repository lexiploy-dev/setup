# Threat model: lexiploy-dev/setup

A composite GitHub Action (`action.yml`) that installs the Lexiploy CLI on a runner. One bash step picks the
release asset for the runner OS/arch, resolves the version (`gh release view` for `latest`), downloads the
asset and its `.sha256` file from `github.com/lexiploy-dev/cli/releases`, compares SHA-256, extracts only the
`lexiploy` binary into `$RUNNER_TOOL_CACHE/lexiploy/<version>`, and adds that folder to `GITHUB_PATH`.

## In scope

- `action.yml`: input handling, shell quoting, version validation, URL construction, checksum comparison,
  archive extraction, writes to `GITHUB_PATH` / `GITHUB_OUTPUT`, use of `github.token`.
- `.github/workflows/test.yml` and `tests/run.sh`.

## Adversarial inputs

- **The `version` input.** Workflows may set it from untrusted data (a PR title, a branch name, a
  `workflow_dispatch` field). It must never reach the shell as code (inputs are passed through `env`, not
  `${{ }}` in the script), never reach paths or URLs before validation, and never write extra lines to
  `GITHUB_PATH`/`GITHUB_OUTPUT`.
- **Release assets and checksum files** returned by GitHub (a tampered asset, a truncated or empty checksum
  file, an archive with extra members or links).
- **The `gh release view` result** for `latest`.

## Trusted

- The workflow author, the runner image and its environment variables (`RUNNER_*`, `GITHUB_*`).
- GitHub Releases of `lexiploy-dev/cli` as the publisher of the binaries (the checksum protects against
  corruption and partial downloads, not against a compromised release).

## Out of scope

- Self-hosted runners whose tool cache is writable by other jobs or users.
- Vulnerabilities in the CLI itself (report them to `lexiploy-dev/cli`).

## Severity rubric

- **Critical:** command injection through `version` or any other input; installing a binary whose checksum
  does not match; writing outside the tool cache.
- **High:** leaking `github.token` (logs, outputs, URLs to non-GitHub hosts); `GITHUB_PATH`/`GITHUB_OUTPUT`
  injection that changes later steps.
- **Medium:** installing a different version than requested without failing; following a version string to an
  unexpected release URL.
- **Low:** confusing errors, a failed install that leaves a partial folder in the tool cache.

## Useful proof-of-concept types

- A case in `tests/run.sh` (stubbed `curl`/`gh`, fake release folder) that shows the bad behaviour offline.
- A minimal workflow that sets `version` from an event field and shows the effect.
