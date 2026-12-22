# MS Data Design Catalogue

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25362229.svg)](https://doi.org/10.5281/zenodo.25362229)

**What public multiple sclerosis datasets exist, what their experimental design actually permits, and whether you can get them today.**

A catalogue of public single-cell and MRI datasets of multiple sclerosis, with amyotrophic lateral sclerosis as a methodological comparator. It records three things per public dataset that the repositories themselves do not.

| Column | What it answers | Why it is missing elsewhere |
|---|---|---|
| **What the design permits** | Measured confounding, real donor count, whether cases and controls share a sequencing library | Repositories store the data; they do not evaluate it. The metric is not new — BatchQC (`doi:10.1093/bioinformatics/btw538`) has computed it from a sample sheet since 2016. Applying it to each public dataset and publishing the result is the work |
| **Real access, with a date** | What the server answers today, not what the paper says | Nobody records that a gateway went down. The ISBI 2015 one is down |
| **Whether treatment is recorded** | Yes or no, in machine-readable metadata | The dominant metadata standard has no field for it |

The data is in [`catalog.tsv`](catalog.tsv), which GitHub renders as a sortable table. Field definitions are in [`SCHEMA.md`](SCHEMA.md).

## Why this exists

If disease labels are perfectly confounded with batch, donor and library preparation, no statistical method recovers biological signal from that dataset. Hicks et al. (2018, `doi:10.1093/biostatistics/kxx053`) showed this for a handful of studies. This catalogue measures it, per dataset, across what is publicly available in one disease.

The first pass found, among other things:

- **A positive control exists and is open.** `GSE347634` kept MS patients and healthy controls in entirely separate Chromium wells in one batch, 12 of 12 libraries pure, and pooled them in the same well in 7 of 16 libraries of the other. Same lab, same tissue, same chemistry, two designs: a within-study A/B on the thing this catalogue measures. Counting people rather than vials, which is the unit a diagnosis belongs to, knowing the library predicts diagnosis 30.0 points better than the base rate in the separated batch and 3.8 points better in the pooled one — and that 3.8 is one person out of 26, the smallest non-zero lift 26 people can produce, so the pooled batch is not slightly confounded but indistinguishable from unconfounded, while the separated batch’s 30.0 is three people out of 10. Not confounded versus clean, though — the pooled batch still has 9 pure libraries out of 16, and the separated batch's entire control group is three people in two libraries. **And it is open and partly inert at the same time:** 245,036 of its 704,593 cells, 34.8%, sit in the libraries where a case and a control share a well, and no cell there can be assigned to a person without a genotype-demultiplexing table that was never deposited. Counting donor identity rather than diagnosis label, 64.2% of cells need that table. The most useful thing anyone could add to this entry is a file the authors still have.
- **Treatment is not auditable at scale.** Zero treatment *fields* across six sources, including CELLxGENE’s entire schema over 2,308 datasets. That is a statement about metadata standards, not about investigators: Macnair et al. 2025 (`doi:10.1016/j.neuron.2024.11.016`) recorded previous medications and tested them as a covariate, reporting that the glial phenotypes "do not group with any patient metadata including age, sex, type of progressive MS, duration of disease, previous medications, post mortem delay or quality measures of the samples". Individual studies do record it, in supplementary tables, in their own formats. What does not exist is a field a machine can read across studies. MS disease-modifying therapies deplete B cells and change which cells cross the blood-brain barrier, so "MS versus control" is partly "on immunomodulators versus not" - and it is not auditable, because the field does not exist.
- **The best-designed datasets tend to be the ones behind access walls**, in single-cell and in MRI alike.
- **Sometimes the batch is not the problem, and that is worth recording too.** In `lermamartin` and `straeten2022`, knowing which batch a sample came from improves prediction of its diagnosis by exactly 0.0 points. Those entries say so in the same words the bad cases get. What limits them is elsewhere: age, which tracks diagnosis because MS donors die younger, and group composition — one batch of `straeten2022` holds 11 cases against 2 controls, so it is unconfounded and still cannot carry a contrast.
- **One dataset shows the fix, and it costs nothing.** `gittings2023` is the best-designed entry here on the batch axis, and not because it has few batches: 5 of its 11 frontal chips and 5 of its 9 occipital chips carry a control alongside a case. Interleaving cases and controls across batches is the whole technique, it needs no extra sequencing, and it is why knowing the chip buys one sample out of 26 worth of prediction in one tissue — 3.8 points, which is exactly the floor — and 0.0 in the other. This is established practice rather than a suggestion of ours: Macnair et al. 2025 randomized samples during library preparation "including 1 sample of each lesion type and 1 control in each batch". The catalogue’s contribution is showing which deposited datasets did it and which did not, not telling the field something it does not know. Set against `GSE347634`'s separated batch at 30.0 points, that is the difference a loading decision makes.
- **A dataset can be two files of the same people.** `takeuchi2025` and `gittings2023` each arrive as separate per-tissue datasets with separate identifiers, and in both cases the donor sets across tissues are *identical* — the same 12 people and the same 21 people. Counting the four files as four ALS datasets would double-count every donor, and nothing in any file says the others exist.
- **Some access walls are jurisdictional, not institutional.** The Cambridge half of Jacobs, Gasperi et al. 2025 is shareable, under its EGA policy, only with researchers "from countries that are covered by UK adequacy regulations", under a data transfer agreement that "will be non-negotiable". No affiliation overcomes that if the country is not on the list. The MSSEG agreement, separately, requires a professional email address and an institution to name, and grants the data for three years only — so a reuse published later rests on data its author was obliged to delete.

## House rules

These are what make a catalogue worth more than a list. They are not negotiable.

1. **Every entry carries a verification date.** No date, no entry. A catalogue without dates rots, and people trust dead entries.
2. **Every entry carries reproducible evidence**: the exact file, the exact field, the exact command. A reader redoes the check and the author's name stops mattering.
3. **"Not found", never "does not exist."** A negative search is not evidence of absence. Entries say what was searched, how, and on what date. This rule caught this file: the treatment finding above was headed "Treatment is recorded nowhere" until 2026-12-18, a universal negative the measurement beneath it never supported, and Macnair et al. 2025 refutes it in one sentence. The rule applies to the README, not only to the entries.
4. **What the original paper intended is kept distinct from what reuse intends.** A dataset can be excellent for its stated purpose and still be unable to support a claim someone else makes with it. Tuddenham et al. 2024 is the worked example: a microglia heterogeneity resource, not a case-control study.

## Verifying this yourself

Access status decays. [`verification/check_access.sh`](verification/check_access.sh) re-checks every URL in the catalogue and reports what changed. Run it before trusting any `access` value older than a few months.

## Scope

First version: public single-cell and MRI datasets of multiple sclerosis, plus ALS as a comparator. Target 30-60 entries. Deliberately not "all MS data", which never ends.

**Known gap, named rather than hidden:** Macnair et al. 2025 (`doi:10.1016/j.neuron.2024.11.016`), 632,000 nuclei from 156 brain samples of 55 MS and 30 control donors, is the largest MS white-matter snRNA-seq study and is **not yet an entry**. It is absent because it has not been audited to the standard the other entries meet, not because it was judged out of scope. An entry asserting a confounding figure we had not measured ourselves would be worse than the gap.

## How this is made

The maintainer works with Claude (Anthropic) as an AI copilot. The audit code, the measurements and most of the text in this repository were produced with it, under the maintainer's direction and checks, and every commit records it as co-author.

## Limitations

Stated here so that what this catalogue does not do is read as a boundary, not discovered as a flaw.

- **What was not deposited is recorded as missing, not requested.** The catalogue does not contact authors and does not wait for them. When a figure would need a file that was never deposited — the genotype-demultiplexing table of `GSE347634` is the example — the entry says so and says what the absence prevents. If the file appears later, an issue is the way in.
- **It audits metadata, not expression.** Every figure comes from the sample sheet: donor, library, batch, age, sex, diagnosis. That measures whether a design can separate disease from how the samples were processed. It does not test whether any published result was changed by that confounding: a confounded design is a reason to doubt a contrast, not proof that one is wrong.
- **No external review.** Entries are not peer-reviewed. What stands in for review is house rule 2: every figure carries the file, the field and the command that reproduce it, so checking it does not require trusting the author.
- **One maintainer, in spare time.** The catalogue grows when an entry has been audited, not on a schedule. Issues are checked periodically and answered as soon as possible, without a fixed deadline.

## Contributing

Corrections are the most valuable contribution, especially to an `access` field or a `confounding_measured` value. Open an issue with the evidence - the file, the field, the command - and the date you checked.

## Citation

Cite the catalogue by its concept DOI, [`10.5281/zenodo.25362229`](https://doi.org/10.5281/zenodo.25362229), which always resolves to the newest version. Cite a specific version only when the claim depends on what the catalogue said on a given date — an `access` value, say, since those are the fields that decay. Version 1.3.0 is [`10.5281/zenodo.25539934`](https://doi.org/10.5281/zenodo.25539934), version 1.2.0 is [`10.5281/zenodo.25402953`](https://doi.org/10.5281/zenodo.25402953), version 1.1.0 is [`10.5281/zenodo.25365159`](https://doi.org/10.5281/zenodo.25365159), and version 1.0.0 is [`10.5281/zenodo.25362230`](https://doi.org/10.5281/zenodo.25362230). Each was checked, 1.3.0 on 2026-12-22 and the others on 2026-12-18, by resolving it and confirming that an adjacent fabricated DOI on the same prefix returned 404 at the time, so a successful resolution carries information.

> Gallegos, Javier. *MS Data Design Catalogue*. Zenodo. doi:10.5281/zenodo.25362229

Machine-readable metadata is in [`CITATION.cff`](CITATION.cff).

## License

[CC BY 4.0](LICENSE). The catalogue describes other people's datasets; each dataset keeps its own license, recorded per entry.

---

## En español

Catálogo de conjuntos públicos de datos de esclerosis múltiple, con ELA como comparador metodológico. Registra, conjunto por conjunto, tres cosas que los repositorios no registran: **qué permite el diseño experimental**, **cuál es su acceso real verificado con fecha**, y **si registra el tratamiento** del paciente en metadatos legibles por máquina. La métrica no es nueva — BatchQC la calcula desde 2016 —; el trabajo es aplicarla a cada conjunto público y publicar el resultado.

El contenido del catálogo está en inglés porque su público es la comunidad internacional de investigación en EM. El documento de diseño del proyecto, del que este catálogo es el entregable, está en español.

Las cuatro reglas de la casa, que son lo que hace que esto valga más que una lista: **fecha de verificación obligatoria** en cada entrada; **evidencia reproducible** en cada entrada, con el archivo, el campo y el comando exactos; **"no encontramos", nunca "no existe"**; y **distinguir lo que el artículo original pretendía de lo que pretende quien lo reutiliza**.

Sus límites están declarados en la sección *Limitations*: no se contacta a los autores ni se espera por ellos, se auditan metadatos y no expresión, no hay revisión externa, y lo mantiene una persona en su tiempo libre. El trabajo se hace con Claude (Anthropic) como copiloto de IA, y cada commit lo registra como coautor.
