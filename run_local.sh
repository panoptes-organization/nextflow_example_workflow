#!/usr/bin/env bash

set -e

# Run the workflow; it reports to the panoptes server set in nextflow.config
# (weblog.url). Any extra arguments are passed on to Nextflow, e.g.
# `bash run_local.sh -resume` or `bash run_local.sh --simulate_retry`.
nextflow run main.nf "$@"
