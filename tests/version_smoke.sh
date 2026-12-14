#!/usr/bin/env bash
set -Eeuo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PIPELINE="${REPO_ROOT}/hic_chunk_pipeline.sh"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

MINIMAL_BIN="${TMPDIR}/bin"
EMPTY_WORKDIR="${TMPDIR}/work"
mkdir -p "$MINIMAL_BIN" "$EMPTY_WORKDIR"
ln -s "$(command -v bash)" "${MINIMAL_BIN}/bash"

set +e
VERSION_OUTPUT="$(cd "$EMPTY_WORKDIR" && PATH="$MINIMAL_BIN" "$PIPELINE" --version 2>"${TMPDIR}/version.err")"
VERSION_STATUS=$?
set -e

[[ "$VERSION_STATUS" -eq 0 ]]
[[ "$VERSION_OUTPUT" == "HiC-Nap 0.3.2" ]]
[[ ! -s "${TMPDIR}/version.err" ]]

if find "$EMPTY_WORKDIR" -mindepth 1 -print -quit | grep -q .; then
  printf '%s\n' '--version created an unexpected pipeline artifact' >&2
  exit 1
fi
