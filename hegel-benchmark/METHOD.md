# Hegel Benchmark v0.1.1

This public pilot tests whether a model can follow the development of a Hegelian argument, distinguish a substantive change from a change in vocabulary, and reason about the preservation of commitments when conditions change. It combines primary-text interpretation with stipulated transfer cases. Its scope is the texts and cases listed below.

## Learn evals by reproducing a run

1. **Define the construct.** “Knows Hegel” is too broad to score. Try a narrower claim: a model distinguishes the preservation of every earlier comparison from the preservation of a *least adequate* revision under a new test. Knowing what *Aufhebung* means is helpful, but repeating the word cannot solve this case.
2. **Turn it into observable behavior.** In the two checklist cases, a newly admitted condition changes the minimum in both. In one case, both earlier tests still pass for the earlier minimum. In the other, the earlier report was wrong. A good answer distinguishes what is still established about the old minimum. Select your own answers before checking the key. [Try the worked pair](./#example)
3. **Keep the unit of evidence straight.** A model could answer many single items through general competence or a plausible guess. The headline counts a pair only when both responses match the key. Four equally likely choices per item would yield 25% per item and 6.25% per pair if independent. This is the theoretical chance baseline.
4. **Write down the protocol before you collect responses.** Freeze the questions, answer key, scorer, model and settings, output format, and retry rule. Send packet A and B in fresh contexts, with tools off when possible. Capture the exact output. Use one completion per packet in this pilot.
5. **Look at misses and disagreements.** Did the model preserve the old scope? Did it read the changed condition? Can you defend the answer key from the text or stipulations? A disagreement is worth reading before you expand the item set. Try grading a short written response for comparison. [Open-response worksheet](rubric.md)

## Instrument

| Area | Pairs | What counts as evidence |
| --- | ---: | --- |
| Logic | 4 | Track the direction of a transition, the role of particularity, and the work of a criterion in a judgment. |
| Phenomenology | 2 | Follow the claims of sense-certainty and distinguish recognition from compelled assent. |
| Freedom | 3 | Distinguish moments of willing and test how institutional procedures realize their own commitments. |
| Transfer | 3 | Distinguish preservation, recovery, warranted extension, and revision of earlier evidence. |

Each pair has one version in each packet. Options are frozen, with six correct answers at each letter across the set. Item IDs obscure the pair mapping. Packet items share an invocation, so order, earlier prompts, and within-packet interference can affect results. Isolated per-item invocations and controlled order randomization are part of the next validation round.

One point is awarded for each exact match after extracting an item ID and a letter. The parser also accepts an explicitly enumerated choice such as `H01. D.` and preserves any extra prose in the raw record. Repeated identical choices count once. Conflicting or missing choices are incorrect, with diagnostics in the result. Models are sorted by complete pairs within each track and share a rank at equal scores. Item totals and domain scores are diagnostic and do not break ties. The pilot also scores shortest-option and longest-option controls using character count and the first listed option to break ties. These detect shortcuts an item author can inadvertently write into the answer set. The longest-option control dropped from 21/24 on a discarded draft to 5/24 on the released items. The shortest-option control scored 6/24. Each solved 1/12 pairs. A paired model comparison reports pairs solved by only one of the two and the two-sided exact sign test on those discordant pairs. With 12 authored pairs and multiple pairwise comparisons, the p-value is descriptive. Benchmark validity and across-run stability require additional evidence.

## Run and audit

Download this folder from the repository to run these commands with Python 3.9 or later. The scorer uses the Python standard library.

```sh
python3 evaluate.py validate
python3 evaluate.py packets ./replay-prompts
python3 evaluate.py score submissions.json replay-results.json
```

The manifest identifies both prompt hashes and the benchmark hash. Each model row identifies the response files, model configuration, track and run date. Raw response files and their checksums let readers reproduce the score and review parsing. The pilot uses a fresh context for each packet. A failed transport or model load before a response may be retried. A completed model response is kept, including formatting errors. A run unable to produce two completed responses stays out of the ranking.

### Reading the two tracks

- **Hosted chat pilot** records the model label explicitly shown by the provider. The chat product may apply undocumented system instructions or serving changes. Use the same prompts across providers and list any settings the product exposes. A response from an interface that does not identify the model may be an integration check, but it cannot support a model-labelled ranking.
- **Local reference models** record the GGUF digest, runtime and exact generation parameters. Small quantized models help reveal whether an item is too easy or badly formatted. They are a distinct run configuration.

## Validation beyond the pilot

A larger release needs a fresh private holdout, balanced coverage of the four areas and an independent adjudication of the keys. Public items can be practiced or appear in later training data. Set aside whole families before tuning so near-duplicate variants remain on the same side of the split.

Give two Hegel-literate raters the same criteria and the same anonymized answers in randomized order. Ask each rater to score independently, record the evidence behind each criterion, and document disagreement before adjudication. Validate any proposed LLM judge against human scores and deliberately polished-but-wrong controls before allowing it to affect the ranking. Report agreement by criterion, alongside aggregate agreement. Run short answers as well as choices to find models that recognize an argument but cannot produce it.

Rerun the same models with the exact provider IDs and settings locked, record cost and latency when available, and resample whole pairs for intervals. Analyze stability across repeated runs and compare performance with a subject-matter human baseline. Write the analysis and ranking rules before opening holdout answers.

## Sources

- G. W. F. Hegel, *Science of Logic*, [Being, Nothing, Becoming](https://www.marxists.org/reference/archive/hegel/works/hl/hl083.htm) and [the table of contents for the Subjective Logic](https://www.marxists.org/reference/archive/hegel/works/hl/hl000.htm).
- G. W. F. Hegel, *Phenomenology of Spirit*, [Sense-Certainty](https://www.marxists.org/reference/archive/hegel/works/ph/phaa.htm) and [Lordship and Bondage](https://www.marxists.org/reference/archive/hegel/works/ph/phba.htm).
- G. W. F. Hegel, *Philosophy of Right*, [Introduction and Ethical Life](https://www.marxists.org/reference/archive/hegel/works/pr/).
- Julie E. Maybee, [Hegel’s Dialectics](https://plato.stanford.edu/entries/hegel-dialectics/). Thom Brooks, [Hegel’s Social and Political Philosophy](https://plato.stanford.edu/entries/hegel-social-political/).
- Petri Mikael Autio, [Determinate Preservation](https://autio.github.io/ai-science/determinate-preservation/).
- [PhilBench](https://www.philbench.com/) compares model and philosopher responses to questions from the PhilPapers Survey. This project makes changed premises and paired reasoning the unit of interest.
- Zheng et al., [Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena](https://proceedings.neurips.cc/paper_files/paper/2023/hash/91f18a1287b398d378ef22505bf41832-Abstract-Datasets_and_Benchmarks.html), documents several potential biases of model judges.
