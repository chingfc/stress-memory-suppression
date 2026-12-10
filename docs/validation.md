# Validation against study inputs

These checks used the supplied behavioral workbook, group-specific contrast folders and 43-ROI union mask. Only aggregate results are reported. All p-values below are two-sided.

## Recall

The workbook contains 40 stress-group and 21 control participants. The stress group recalled 0.64550 of suppressed overnight items and 0.72175 of baseline overnight items. Their mean paired difference was 0.07625, t(39) = 2.38140, p = .022224. Across participants and delays, mean SIF was 0.051967, t(60) = 3.00284, p = .003896. The manuscript reports t = 3.008 for the latter test. The archived recall proportions are rounded; higher precision observations would be needed to resolve the small discrepancy. The group-by-delay SIF interaction from the workbook was F(1, 59) = 0.84544, p = .36159.

The raw SCL-90 total in the same workbook averaged 57.40 in the stress group and 34.67 in controls (Welch t = 2.95702, df = 55.06350, p = .004568).

## Activation and the mask coordinate system

The two contrast volumes and the mask all have shape 91 × 109 × 91. The mask contains 4,905 voxels. Its first affine column maps voxel indices to increasing world x (+2 mm per voxel); the contrast images run in the opposite direction (−2 mm). The respective x translations are −90 and +90 mm. Applying the mask at the same array indices therefore selects a left–right-reflected set of locations compared with applying it after coordinate alignment. The two selections overlap at 1,321 voxels.

The original activation script flattens the volumes and indexes them directly. The `index` command reconstructs this calculation. The `world` command reorients each volume to canonical axes, checks the affines and then applies the mask. No interpolation is performed. Effects below are stress minus control (39 and 20 participants, df = 57). Positive and negative ARI retain the signed voxel differences above and below zero, respectively.

| Mask application | Outcome | t | p | Cohen's d |
| --- | --- | ---: | ---: | ---: |
| Historical array indices | ARI | −2.34650 | .02245 | −0.64535 |
| Historical array indices | Positive ARI | −2.22273 | .03022 | −0.61132 |
| Historical array indices | Negative ARI | −1.92940 | .05866 | −0.53064 |
| Aligned world coordinates | ARI | −2.19969 | .03190 | −0.60498 |
| Aligned world coordinates | Positive ARI | −1.98311 | .05218 | −0.54541 |
| Aligned world coordinates | Negative ARI | −1.93438 | .05804 | −0.53201 |

Coordinate handling changes the inference for positive ARI at .05. The mask provenance and intended anatomical selection should be checked against the original analysis before finalizing Fig. 2.

## Connectivity

The synthetic example runs the network CLI on two symmetric 43-node matrix sets, with distinct participant orders, and checks two known correlations. It verifies indexing, distance calculation and the within-group correlation step. Reproducing the empirical r = −.48 requires the original condition-specific gPPI matrices, verified ROI order, aligned participant indices, behavioral scores and confirmation of the final feature definition. Those matrices and the final NBS model were unavailable in the handover. No empirical connectivity or classification result has been regenerated for this release.
