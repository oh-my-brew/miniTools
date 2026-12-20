#!/usr/bin/env bash
# Shared macOS Actions validation for source PRs and immutable release candidates.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

swift --version
xcodebuild -version
git diff --check
plutil -lint Support/Info.plist
for key in SentryDSN SentryEnvironment; do
    if /usr/libexec/PlistBuddy -c "Print :$key" Support/Info.plist >/dev/null 2>&1; then
        echo "Sentry runtime configuration must stay in the launching process environment: $key" >&2
        exit 1
    fi
done
for script in Scripts/*.sh; do
    bash -n "$script"
done
python3 -m unittest discover -s Tests/ReleaseWorkflow
swift test
