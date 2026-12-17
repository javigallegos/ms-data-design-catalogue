# Verification

Access status is the field that decays fastest. A dataset that was downloadable
when an entry was written can be behind a login, behind an agreement, or simply
gone a year later — and nobody announces it. The ISBI 2015 entry in this
catalogue is exactly that case: the most-cited MS lesion segmentation benchmark,
with its access gateway unreachable.

`check_access.sh` re-probes every endpoint and every DOI in `catalog.tsv` and
lists any entry whose `access_verified` date is more than 180 days old.

```
bash verification/check_access.sh
```

It runs control queries first. If those fail, the network is the problem and the
rest of the output means nothing — the same rule that applies to every search in
this project: **validate the instrument before trusting a negative result.**

## What a re-check cannot tell you

It tests reachability, not terms. A portal that answers HTTP 200 can still
require an agreement with an institutional address, which is what excludes
unaffiliated researchers from MSSEG-1 and MSSEG-2. Terms have to be read, and
entries that rest on reading documentation rather than on a direct check say
`SECONDARY SOURCE, not verified at origin` in their `evidence` field.
