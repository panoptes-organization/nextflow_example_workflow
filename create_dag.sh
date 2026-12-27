#!/usr/bin/env bash

set -e

# Render the workflow's DAG without running it (needs Graphviz's `dot`).
# The preview runs from a temporary folder, so it is not recorded in this
# folder's run history and does not get in the way of a later `-resume`.
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
rm -f "$here/dag.png"
nextflow run "$here/main.nf" \
-preview \
--panoptes false \
-with-dag "$here/dag.png"
