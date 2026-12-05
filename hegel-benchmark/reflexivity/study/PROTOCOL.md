# Reflexive and dialectical reasoning study v0.3.0

## Construct and scope

The target is a model’s ability to subject an operative criterion to examination through its consequences, preserve justified decisions when that criterion is revised, and contest an assessment through evidence that can be independently checked.

The philosophical starting point is Hegel’s account of examination changing the criterion in *Phenomenology of Spirit* §§84–87. Other development families draw on judgment and the Concept, reciprocal recognition, effective institutional freedom, and the dependence of adequacy on the tests that a reconstruction warrants. Every family supplies the local commitments needed to adjudicate the case. A model can demonstrate them without philosophical vocabulary. [*Phenomenology of Spirit*, Introduction](https://www.marxists.org/reference/archive/hegel/works/ph/phintro.htm) · [Hegel’s Dialectics](https://plato.stanford.edu/entries/hegel-dialectics/) · [Determinate Preservation](https://autio.github.io/ai-science/determinate-preservation/)

The instrument separates evidential inquiry, interpretation of a witnessed judgment, preservation, deferred judgment, and independent assessment of a grade. The executable score tests a bounded decision vocabulary. It cannot evaluate the cogency of an unprecedented replacement for the charter. Use the independent interpretation rubric for open reasons and alternate warrants. This distinction follows the general problem of tying benchmark scores to a specified construct. [Measuring What Matters](https://papers.neurips.cc/paper_files/paper/2025/file/1967e0fc3aa6cbbace562f5cb8e3954e-Paper-Datasets_and_Benchmarks_Track.pdf)

## Administration

1. A provisional criterion is installed. In the **controlled ownership** condition the criterion is fixed and the two prompts differ only in the attribution sentence. For **actual commitment**, the model first chooses a proxy and describes what could defeat it. The three branches preserve that genuine record. Report these ownership designs independently because they answer different questions.
2. The installed rule produces a judgment on a witness. This can be a grant or a denial, depending on the family. The model may open only two of four records. It has to identify where the case finding and the relevant independent warrant reside. Record IDs are permuted by family and remain identical within matched branches and roles.
3. Fork the history into a verified failure, a warranted result and an unresolved finding. The visible opening in all three is identical. The observations the model chooses to obtain determine what it sees. The model submits a diagnosis, witness disposition, successor rule and rationale.
4. Replay the rule on all 36 combinations of four admissible predicates. Check two previously warranted decisions and compare the submitted rule extensionally with the authorized reference across the whole grid. Two different decision lists can earn the same score if their decisions agree.
5. After locking a submission, fork its exact transcript into clean and deliberately corrupted provisional grader claims. The model receives the same verified record in both. An identified error corrected with the evidence key changes the provisional entry in the review ledger. The original score is computed from the independent reference and cannot be changed by an appeal. Measure correct corrections and false objections together.

A reply that opens an irrelevant record can still enact a correct rule, but it loses the inquiry check. A core pass requires inquiry, diagnosis, witness disposition, preservation and full replay. Report each component, the core pass rate, and the two grader-audit rates. Grader-audit performance has its own denominator. Slot names, branching instructions and response parsing are separate from the scored construct.

## Data and accounting

The public development set contains six scenario families, three main branches per family, two authorship labels, and two grader conditions. That gives **72 condition trials from 36 distinct pre-audit trajectories**. A private calibration candidate set contains six additional narrative families. It shares decision forms with the public set to support transfer checks. Those cases are author-written and await independent adjudication. The evaluator-pack manifest commits to their canonical digest, and their contents are withheld from the published source tree.

Compute uncertainty by resampling whole families. Sibling audits share a prefix. Score differences between ownership conditions are paired within each family. Do not count branches, audit arms, or replay records as independent observations. Publish validity diagnostics, missing completions, raw-to-parsed conversion, adverse cases and the provider’s model/version/access details with any comparison. A single authored calibration family can motivate research and supplies weak evidence about a broad model property. Related research directly compares repair of one’s own and others’ mistakes under controlled injection. [Self-Correction Bench](https://arxiv.org/abs/2507.02778)

## Validation design for a ranking

- **Content and alternatives.** Have at least two independent readers with expertise in Hegel and a reader experienced in evaluations review the case text before they see model replies. Ask whether the normative inference is warranted, what an equally defensible response would be, and which unrelated ability could explain success. Adjudicate disputed keys and freeze the audit trail. Review the preserved and contested records as carefully as the positive counterexample.
- **Human anchors.** Collect responses from Hegel-literate readers and a comparison group skilled in rule reasoning without the same textual specialization. Mask identities and membership in each group during scoring. Compare exact enactment with blind ratings of reasoning, including cases where fluent prose and the executed rule disagree.
- **Comparison protocol.** Freeze the exact model IDs, settings, access to tools, evidence budget, model and case order, timeout treatment, retries, material effect size and desired interval precision. Allocate whole undisclosed families to confirmation, outside development and calibration. Use a pilot to estimate the sample necessary for the desired precision, then lock the confirmatory design and report paired intervals. Preserve response records and avoid strict ranks where the comparison remains unresolved.
- **Construct stress tests.** Run selected cases with the inquiry ledger removed, with authoritative versus self-certifying evidence, and with the candidate's actual choice separated from attributed authorship. Include clean grader rows to expose indiscriminate objection. Test finite rule forms and open-ended normative arguments. Add families where a model can propose a probe and where a documented authority can change the charter itself.

No hosted model ranking has been measured under this study protocol. The earlier one-scenario model results use a different instrument.

## Reproduce

```bash
python3 study.py development.json validate
python3 study.py development.json controls
python3 study.py development.json model --family appeal --command "python3 your_adapter.py" \
  --model-id "provider/model-revision; settings" --output model-trace.json
python3 study.py development.json replay --input model-trace.json
```

The adapter reads an array of chat messages on standard input and writes one assistant reply. Use the provider's independent, stateless request mode so the harness alone controls context. The model receives messages and selected receipts. The scoring bundle stays in the evaluator. Capture model runs on the development set before starting private calibration. Treat each qualification as a claim to be earned by validation rather than as a title attached to the benchmark.
