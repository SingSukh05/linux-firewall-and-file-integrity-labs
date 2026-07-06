#!/usr/bin/env bash
#
# file_integrity_check.sh
# A tiny host-based intrusion / tamper detector, reconstructed from the File-Integrity
# lab (CIT 20300). It baselines a directory with SHA-256, then re-verifies later and
# flags any file that was added, removed, or modified.
#
# Usage:
#   ./file_integrity_check.sh baseline <dir>   # record known-good hashes
#   ./file_integrity_check.sh verify   <dir>   # check current state vs baseline
#
set -euo pipefail

SUMS_FILE="baseline.sums"
HASH_CMD="$(command -v sha256sum || echo 'shasum -a 256')"

baseline() {
    local dir="$1"
    ( cd "$dir" && $HASH_CMD * ) > "$SUMS_FILE"
    echo "[+] Baseline recorded for $(wc -l < "$SUMS_FILE") files -> $SUMS_FILE"
}

verify() {
    local dir="$1"
    echo "[*] Verifying against $SUMS_FILE ..."
    if ( cd "$dir" && $HASH_CMD -c "$OLDPWD/$SUMS_FILE" ); then
        echo "[+] All files intact. No tampering detected."
    else
        echo "[!] INTEGRITY VIOLATION: one or more files were modified/removed."
        exit 1
    fi
}

case "${1:-}" in
    baseline) baseline "${2:?usage: baseline <dir>}" ;;
    verify)   verify   "${2:?usage: verify <dir>}"   ;;
    *) echo "Usage: $0 {baseline|verify} <dir>"; exit 2 ;;
esac
