# Stress, aversive memory and voluntary suppression

Analysis code for *Brain network reconfiguration during voluntary suppression of persistent aversive memories under long-term stress*.

Participants learned aversive associations at two delays and later tried to suppress retrieval of some items during fMRI. The analyses compare subsequent recall, changes in activation, and changes in functional connectivity between the long-term stress and control groups.

## Start here

| Question | Entry point | Verification |
| --- | --- | --- |
| How well were baseline and suppressed items recalled at each delay? | [Behavioral analysis](analysis/behavior.py) | Run on the 61-participant workbook |
| How much did activation change during suppression of overnight versus recent memories? | [Activation analysis](analysis/activation.py) | Run on 59 paired contrast images in two mask modes |
| How does change in the connectivity pattern relate to overnight suppression-induced forgetting? | [Network analysis](analysis/network_change.py) | Tested on synthetic matrices. Study gPPI matrices and participant mapping are needed for the empirical analysis. |
| Which MATLAB scripts relate to Figures 1–6? | [Figure guide](docs/figure-guide.md) | Historical source mapped to the relevant analyses |

The Python programs are implementations prepared for this release. The figure guide identifies their MATLAB counterparts, additional source scripts and required intermediate files. Participant records and imaging data are held separately.

## Run the example

The commands below start at the repository root. The Python analysis was tested with Python 3.13.12. Install the recorded versions in a Python environment of your choice.

```shell
python -m pip install -r requirements.txt
python examples/network_demo.py
```

The example builds two temporary connectivity files, reverses the participant order in one file, and checks the resulting correlations against known values. It runs without study data.

## Run with study inputs

**Recall.** Supply the 61-participant behavioral workbook. The program reads the first sheet and uses the named group and recall columns. Suppression-induced forgetting (SIF) is baseline recall minus NoThink recall, computed separately for each participant and delay. The output includes group means, one-sample tests, and the group comparison of overnight-minus-recent SIF. With two delay levels, the squared independent-groups t statistic on these differences is the mixed-ANOVA interaction F. If the raw SCL-90 total column is present, the program also reports the Welch group comparison.

```shell
python analysis/behavior.py "private/behavior_ allscale_61original.xlsx"
```

**Activation.** Each group directory must contain `con_0003/` (overnight NoThink) and `con_0004/` (recent NoThink). Pairing uses identical participant filenames across the two directories. Use disjoint participant filename sets for the two groups. The binary mask is the study's 43-ROI union. Each command returns aggregate statistics as JSON.

```shell
python analysis/activation.py --mask private/WholeMask.nii --stress private/con39 --control private/con20 --mask-mode index
python analysis/activation.py --mask private/WholeMask.nii --stress private/con39 --control private/con20 --mask-mode world
```

The historical MATLAB code used array indices. The mask and contrast files supplied with the study have opposite left–right storage directions. The two commands make that choice explicit. See the [validation results](docs/validation.md) before interpreting the positive activation index.

**Connectivity.** Supply one MATLAB v5-format `matrices.mat` per delay (`roi_stats_matrix`, 43 × 43 × participants, symmetric). Provide a CSV with one row per participant and these headers:

```csv
participant,group,recent_index,overnight_index,sif_overnight
```

Use an anonymous key, the group label `stress` or `control`, the **1-based** third-axis index in each file, and overnight SIF as a proportion. Verify those indices against the acquisition and behavioral records. Both matrix files must use the same ROI order. An analyst with differently ordered ROI axes must align them before running the analysis.

```shell
python analysis/network_change.py --recent private/con4/matrices.mat --overnight private/con3/matrices.mat --mapping private/mapping.csv
```

This command uses the individual-level calculation in `Connectivity_cor_cross_condition.m`: cosine distance between the two patterns of 903 unique edges, followed by a two-sided Pearson correlation with overnight SIF within each group. The NBS component in the earlier, group-average section of that MATLAB script is not applied to these individual distances. The exact provenance of the reported brain–behavior coefficient still requires the study derivatives.

## MATLAB source

The [figure guide](docs/figure-guide.md) lists inputs, dependencies and analysis-specific limitations. In MATLAB, start at the repository root and point the scripts at a writable copy of the historical analysis tree:

```matlab
addpath(genpath(fullfile(pwd, 'matlab')));
setenv('STRESS_MEMORY_ROOT', fullfile(pwd, 'private', 'study_tree'));
```

The shared `study_path` function resolves former workstation paths. The scripts retain the historical subdirectory names, intermediate-file expectations and, in some sections, row-order assumptions. Some sections write derived files into the working tree. Use the Python entry points above for the documented, paired-input analyses. The [source manifest](docs/source_manifest.tsv) gives the original paths and file hashes for the 17 curated MATLAB files.
