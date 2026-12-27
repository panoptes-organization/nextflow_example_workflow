# Info

Nextflow example workflow to test [panoptes](https://github.com/panoptes-organization/panoptes).
It is the Nextflow counterpart of the
[Snakemake example workflow](https://github.com/panoptes-organization/snakemake_example_workflow):
the same pipeline on the same data, producing the same results.

This workflow targets **Nextflow 26.x** and needs **panoptes 2.0.0 or later**,
the first release that monitors Nextflow runs. Monitoring goes through
Nextflow's [`nf-weblog`](https://github.com/nextflow-io/nf-weblog) plugin,
which is enabled in `nextflow.config` and sends every event of the run to
panoptes' `/nextflow/weblog` endpoint. (Nextflow 26.x removed the old
`-with-weblog` command-line flag.)

![Metro map of the workflow](docs/images/metro_map.svg)

## What it does

Runs a small four-sample reference pipeline against the included chr14 GTF
and BAM data:

| Process | What it does |
| --- | --- |
| `SAMTOOLS_SORT` | Sort the input BAM per sample |
| `SAMTOOLS_INDEX` | Build the `.bai` index for each sorted BAM |
| `HTSEQ_COUNT` | Count reads per gene with HTSeq |
| `MERGE_RESULTS` | Paste the per-sample count tables into one matrix |

All 13 tasks (4 samples × 3 per-sample processes + 1 merge) and the overall
run status are streamed to panoptes in real time. The per-sample counts and
the merged matrix `counts.htseq.merged.tsv` are written to `results/`.

# Installation

As in the Snakemake example workflow, each process gets its tools from a
conda environment defined in `envs/` (`samtools.yaml`, `htseq.yaml`,
`coreutils.yaml`); Nextflow creates them on the first run. We recommend
installing miniconda first. Instructions:
https://docs.conda.io/en/latest/miniconda.html

Clone this example workflow and create its conda environment from
`environment.yml`, which has everything needed to run it (Nextflow, Java) and
to redraw its metro map (nf-metro):

```bash
git clone https://github.com/panoptes-organization/nextflow_example_workflow.git
cd nextflow_example_workflow
conda env create -f environment.yml
conda activate panoptes-nextflow-example
```

To use a Nextflow you already have instead, see the
[Nextflow installation guide](https://www.nextflow.io/docs/latest/install.html)
(Nextflow 26.x, Java 17 or later).

Nextflow downloads the `nf-weblog` plugin automatically on the first run.

# Run workflow

Start a panoptes server (see the [panoptes README](https://github.com/panoptes-organization/panoptes#run-the-server))
so it is listening on `http://127.0.0.1:5000`. (On macOS, port 5000 is often
taken by the AirPlay Receiver; start panoptes on another port and change the
address below to match.) Then run the workflow:

```bash
bash run_local.sh
```

The run reports to the panoptes server set in `nextflow.config`:

```groovy
plugins {
    id 'nf-weblog'
}

weblog {
    enabled = true
    url = 'http://127.0.0.1:5000/nextflow/weblog'
    includeCached = true
}
```

If your panoptes server runs on a different host or port, change `url` (keep
the `/nextflow/weblog` path). This is the same block you add to your own
pipelines' `nextflow.config` to monitor them with panoptes. To run without
reporting to panoptes, use `-profile ci`.

Arguments to `run_local.sh` are passed on to Nextflow, for example
`bash run_local.sh -resume` to resume the previous run. A resumed run keeps
its entry in panoptes, with cached tasks counted as done.

# Testing panoptes

Two switches make the run exercise panoptes' error handling. Both are off by
default and make one sample's `HTSEQ_COUNT` task fail (`control_rep2`; change
it with `--failing_sample`):

| Command | What happens | In panoptes |
| --- | --- | --- |
| `bash run_local.sh --simulate_retry` | the task fails on its first attempt and is retried | the run ends `Done` (13/13); the failed attempt is listed as an `Error` job |
| `bash run_local.sh --simulate_failure` | the task fails on every attempt | the run ends `Error` |

Interrupting a run with Ctrl+C also ends it as `Error` in panoptes.

To check the workflow's structure without running any tools, use a stub run;
it only creates empty output files:

```bash
nextflow run main.nf -stub-run -profile stub
```

# Metro map

The diagram at the top is a metro map rendered with
[nf-metro](https://pypi.org/project/nf-metro/) from
`docs/images/metro_map.mmd`. After changing the pipeline, update that file
and re-render the map:

```bash
bash create_metro_map.sh
```

(nf-metro is in `environment.yml`; otherwise `pip install nf-metro`.)

See the [panoptes README](https://github.com/panoptes-organization/panoptes#nextflow-support)
for how panoptes shows Nextflow runs.
