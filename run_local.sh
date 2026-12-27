#!/usr/bin/env bash

set -e

# Run the workflow and report it to a panoptes server. Any extra arguments are
# passed on to Nextflow, e.g. `bash run_local.sh -resume` or
# `bash run_local.sh --simulate_retry`.
nextflow run main.nf \
--panoptes_url "${PANOPTES_URL:-http://127.0.0.1:5000/nextflow/weblog}" \
"$@"
