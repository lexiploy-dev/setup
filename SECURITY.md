# Security policy

## Supported versions

Security fixes go into the latest release of the action, published under the moving `v1` tag. Pin
`lexiploy-dev/setup@v1` (or a full commit SHA of the latest release) and update before reporting.

## Reporting a vulnerability

Please do not open a public issue for security problems. Report them privately:

- GitHub private vulnerability reporting: https://github.com/lexiploy-dev/setup/security/advisories/new
- Email: security@lexiploy.com

Include the runner OS and architecture, the `version` input, and a workflow that reproduces the problem.
Never include real secrets such as `LEXIPLOY_TOKEN`.

## What to expect

- We acknowledge reports within 3 working days.
- We confirm or reject the report and share a plan within 10 working days.
- Fixes ship as a new release and the `v1` tag moves to it; we credit reporters in the advisory unless you
  ask us not to.

Vulnerabilities in the CLI itself belong to https://github.com/lexiploy-dev/cli/security/advisories/new.
