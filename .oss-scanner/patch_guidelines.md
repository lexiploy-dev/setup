# Patch guidelines

- Keep fixes narrow and keep the action's interface (`version` input, `version` output, `v1` tag semantics).
- Keep inputs flowing through `env:`; never interpolate `${{ inputs.* }}` into `run:` scripts.
- Add a regression case to `tests/run.sh` that fails before the fix.
- Run the tests (no network needed):

  ```sh
  bash tests/run.sh
  ```

  or `docker build -f .oss-scanner/Dockerfile -t oss-setup . && docker run --rm --network none oss-setup`.
- Pin any new action to a full commit SHA with a version comment.
