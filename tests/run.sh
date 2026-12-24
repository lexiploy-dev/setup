#!/usr/bin/env bash
# Offline tests for the install step of action.yml. `curl` and `gh` are replaced by stubs that
# serve a fake release from a temporary folder, so no network is needed:
#   bash tests/run.sh
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# The script of the only `run: |` block in action.yml, without its indentation.
awk '/^      run: \|/ { on = 1; next } on { sub(/^        /, ""); print }' "$root/action.yml" > "$work/install.sh"
[ -s "$work/install.sh" ] || { echo "FAIL could not extract the run block"; exit 1; }

# Fake release: v1.2.3 with a Linux x64 tarball and its .sha256 file.
release="$work/release/v1.2.3"
mkdir -p "$release" "$work/pkg" "$work/bin"
printf '#!/bin/sh\necho 1.2.3\n' > "$work/pkg/lexiploy"
chmod 755 "$work/pkg/lexiploy"
asset=lexiploy-x86_64-unknown-linux-musl.tar.gz
tar -czf "$release/$asset" -C "$work/pkg" lexiploy
(cd "$release" && sha256sum "$asset" > "$asset.sha256" 2>/dev/null || shasum -a 256 "$asset" > "$asset.sha256")

cat > "$work/bin/curl" <<STUB
#!/bin/sh
# curl -sSfL --retry 3 -o <file> <url>: copy from the fake release, fail like -f when missing.
while [ \$# -gt 0 ]; do case "\$1" in -o) out="\$2"; shift 2 ;; -*) shift ;; *) url="\$1"; shift ;; esac; done
echo "\$url" >> "$work/urls"
src="$work/release/\${url#https://github.com/lexiploy-dev/cli/releases/download/}"
[ -f "\$src" ] || exit 22
cp "\$src" "\$out"
STUB
printf '#!/bin/sh\necho v1.2.3\n' > "$work/bin/gh"
chmod 755 "$work/bin/curl" "$work/bin/gh"

failures=0
run_install() { # $1 = version input; runs in a fresh tool cache, output in $work/out
  rm -rf "$work/cache" "$work/tmp" && mkdir -p "$work/cache" "$work/tmp"
  : > "$work/path"; : > "$work/output"; : > "$work/urls"
  env PATH="$work/bin:$PATH" RUNNER_OS=Linux RUNNER_ARCH=X64 RUNNER_TOOL_CACHE="$work/cache" \
    RUNNER_TEMP="$work/tmp" GITHUB_PATH="$work/path" GITHUB_OUTPUT="$work/output" \
    INPUT_VERSION="$1" GH_TOKEN=test bash "$work/install.sh" > "$work/out" 2>&1
}
check() { # $1 = name, $2 = command that must succeed
  if eval "$2"; then echo "ok   $1"; else failures=$((failures + 1)); echo "FAIL $1"; sed 's/^/     /' "$work/out"; fi
}

run_install 1.2.3 && status=0 || status=$?
check "installs a pinned version" '[ $status -eq 0 ] && [ -x "$work/cache/lexiploy/1.2.3/lexiploy" ]'
check "adds the folder to PATH" 'grep -qx "$work/cache/lexiploy/1.2.3" "$work/path"'
check "sets the version output" 'grep -qx "version=1.2.3" "$work/output"'

run_install v1.2.3 && status=0 || status=$?
check "accepts a leading v" '[ $status -eq 0 ] && grep -qx "version=1.2.3" "$work/output"'

run_install latest && status=0 || status=$?
check "resolves latest with gh" '[ $status -eq 0 ] && grep -qx "version=1.2.3" "$work/output"'

for bad in '1.2' '1.2.3; touch /tmp/pwned' '../1.2.3' '1.2.3/../../x' '$(id)'; do
  run_install "$bad" && status=0 || status=$?
  check "rejects version $bad before any download" '[ $status -ne 0 ] && [ ! -s "$work/urls" ] && grep -q "Invalid version" "$work/out"'
done

# Tampered asset: the checksum no longer matches.
cp "$release/$asset" "$work/good.tar.gz"
printf 'x' >> "$release/$asset"
run_install 1.2.3 && status=0 || status=$?
check "refuses an asset with a wrong checksum" '[ $status -ne 0 ] && [ ! -e "$work/cache/lexiploy/1.2.3/lexiploy" ] && grep -q "Checksum mismatch" "$work/out"'
cp "$work/good.tar.gz" "$release/$asset"

# Missing checksum file: curl -f fails, nothing is installed.
mv "$release/$asset.sha256" "$work/sum"
run_install 1.2.3 && status=0 || status=$?
check "fails without a checksum file" '[ $status -ne 0 ] && [ ! -e "$work/cache/lexiploy/1.2.3/lexiploy" ]'
mv "$work/sum" "$release/$asset.sha256"

if [ "$failures" -eq 0 ]; then echo "all passed"; else echo "$failures failed"; exit 1; fi
