#!/usr/bin/env bash

set -e

# Render the workflow's metro map from its Mermaid source with nf-metro
# (pip install nf-metro). Edit docs/images/metro_map.mmd when the pipeline
# changes, then re-run this script.
cd "$(dirname "$0")"
nf-metro render docs/images/metro_map.mmd -o docs/images/metro_map.svg
