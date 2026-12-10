#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/check-project.py
python3 scripts/community-distribution.py config
python3 scripts/test-community-distribution.py
bash -n scripts/swift.sh scripts/swift-testing-paths.sh scripts/build-app.sh scripts/verify-source.sh scripts/release.sh scripts/community-release.sh scripts/check-automatic-vault.sh scripts/draft-community-release.sh
python3 scripts/test-swift-testing-paths.py
make build
probe_bin_directory="$(./scripts/swift.sh build --show-bin-path)"
python3 scripts/check-keychain-probe.py "$probe_bin_directory/CopySaverKeychainProbe"
make test
