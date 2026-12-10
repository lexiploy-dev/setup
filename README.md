# Set up Lexiploy CLI

GitHub Action that installs the [Lexiploy CLI](https://github.com/lexiploy-dev/cli) on Linux, macOS and Windows
runners. The binary is downloaded from the CLI's GitHub Releases and checked against its SHA-256 checksum.

```yaml
name: Translations
on:
  push:
    branches: [main]
jobs:
  push:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: lexiploy-dev/setup@v1
      - run: lexiploy push
        env:
          LEXIPLOY_TOKEN: ${{ secrets.LEXIPLOY_TOKEN }}
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `latest` | CLI version, for example `0.4.0`. |

## Outputs

| Output | Description |
|---|---|
| `version` | The installed version. |

## License

MIT, see [LICENSE](LICENSE).
