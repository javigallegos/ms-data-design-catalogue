# Schema

One row per dataset in [`catalog.tsv`](catalog.tsv), tab-separated, UTF-8, Unix line endings.

| Field | Values | Notes |
|---|---|---|
| `id` | accession or short slug | GEO/EGA accession where one exists, otherwise a stable slug |
| `name` | free text | Title or common name |
| `modality` | `single-cell RNA`, `single-nucleus RNA`, `MRI`, ... | Add values as needed; keep them few |
| `disease` | free text | Say explicitly what the comparison group is. "Controls" that are other patients must be named as such |
| `tissue` | free text | |
| `donors` | integer or range | **Real donors, not samples.** Where a paper's donor count differs from the files, the files win and the discrepancy goes in `notes` |
| `size` | free text | Cells, nuclei, scans |
| `multiplexed` | `yes (genotype, <tool>)`, `yes (antibody hashing)`, `no`, `unknown`, `n/a` | |
| `cases_controls_same_library` | `YES - <detail>`, `NO - <why>`, `unknown`, `n/a` | **The decisive field.** Antibody hashing within one donor does not count: hashtags that separate brain regions of the same person leave the between-group comparison fully confounded |
| `confounding_measured` | measured values with the variable pair, or `not measured` | Standardized Pearson contingency coefficient, `C = sqrt(chi2/(chi2+n))` normalized by `sqrt((k-1)/k)`, reported 0-100%, computed at the stated unit of analysis. State the unit: sample level and cell level give different numbers. **The coefficient does not travel without its validity check.** It is built on a chi-squared, so where expected counts are small it is not interpretable — report the count of cells below 5 and the coefficient loses the right to stand alone. Complete separation is the exception: a table whose every library is pure is a description, not an inference, and small counts do not weaken it. Where the chi-squared does not hold, report the predictive lift instead — how much better than the base rate the batch variable predicts the diagnosis — because that is defined at any table size and is what a reader actually wants to know |
| `records_treatment` | `no`, `yes - <where>`, `unknown` | Machine-readable metadata only. "In the paper text" is not the same as recorded, and is written out as such |
| `access` | `open`, `open (<license>)`, `registration + <agreement>`, `restricted`, `CONTROLLED (<archive>)`, `DEAD - <what failed>` | |
| `access_verified` | `YYYY-MM-DD` | **Mandatory.** The date the access claim was actually tested |
| `evidence` | free text | The exact file, field, API or HTTP response. Where the source is a search result rather than a direct check, it must say `SECONDARY SOURCE, not verified at origin` |
| `reference` | DOI, PubMed ID, accession, URL | A DOI must resolve before it goes in a manuscript |
| `notes` | free text | Including, where relevant, that a design is appropriate for the paper's own purpose and only a problem on reuse |

## Conventions

- **Negative findings are entries too.** A dead gateway, a controlled-access wall or an absent treatment field is information, and omitting it is what makes catalogues misleading.
- **A dataset is never called bad.** The question is always whether a *specific claim* survives its design.
- **A confounding figure without a direction is not a figure.** The contingency coefficient is symmetric, so a high value has two readings that mean opposite things: the technical variable predicts the diagnosis, which is confounding, or the diagnosis predicts the technical variable, which is usually ordinary medicine. `GSE204702` is the worked example — diagnosis predicts sample type at 100.0%, sample type predicts diagnosis at 18.2%, because surgery comes from epilepsy and tumours while autopsy comes from neurodegeneration. Report both uncertainty coefficients, and where the reverse direction dominates, say so in the field rather than leaving the reader to infer a batch effect that is not there.
- **A figure that changes between runs is not a figure.** Before anything goes in a field, run the audit at least twice under different hash seeds and compare the output byte for byte. This is not hypothetical. A modal-value collapse written as `max(set(values), key=values.count)` breaks ties by the iteration order of a set, which Python randomizes per process; on `GSE204702`, where 27 donors have no repeated brain region and every tie is therefore total, that produced five different answers in five runs — a coefficient wandering between 95.4% and 97.1% and a lift between 20.3 and 29.7 points, each of which would have looked like a measurement. Resolve ties by an explicit rule, and where a figure rests on a collapse, state the rule in `evidence`.
- **Report the lift next to the coefficient.** A coefficient answers "is there an association"; the lift answers "how much does knowing the batch variable tell me about the diagnosis", which is the question a reuser has. Four of the five figures first published for `GSE204702` had lifts of 1.4 points or less.
- **The lift protects against too few levels, not too many — bin continuous variables before believing them.** A two-level variable crossed with many diagnoses inflates the coefficient while the lift stays near zero, which is the `GSE204702` case and the one the lift catches. A variable with nearly one level per unit inflates *both*, because each level contains a single unit and predicting within it is free. Age, RIN and post-mortem interval all looked like strong confounders this way. The test is to bin and re-measure: `lermamartin`'s RIN fell from 84.5% with an 18.8-point lift to 9.4% with 0.0 at two bins, and its age held at 83.6% with 25.0 — one was an artefact and one was real, and only binning told them apart. Report the ratio of levels to units, and treat anything above about 0.5 as unmeasured until binned.
- **Numbers carry their unit of analysis.** `100.0%` at sample level over 134 sequencing runs is not the same statement as `100.0%` at cell level. "Sample" is rarely one thing: a study can have vials, patient-timepoints and individuals all at once, and `GSE347634` has 52, 42 and 36 of them respectively. A diagnosis belongs to a person, so a diagnosis-versus-batch figure counted per vial counts some people more than once and reports a larger `n` than the design earned. Where the levels differ, say which one the number is at, and prefer the individual.
