#!/usr/bin/env python3
"""Build prompt packets and score recorded Hegel Benchmark responses."""
import argparse
from collections import Counter, defaultdict
from hashlib import sha256
from itertools import combinations
import json
from math import comb
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent
LABELS = "ABCD"
PACKETS = "AB"
CHOICE = re.compile(
    r"^[ \t]*(?:[-*][ \t]+)?[*`]*(H\d{2})[ \t]*(?:[:=][ \t]*([A-D])\b|\.[ \t]*([A-D])(?=[.)]|[ \t]*$))",
    re.IGNORECASE | re.MULTILINE,
)
PROMPT = """Answer this packet of 12 independent problems in Hegelian interpretation and reasoning. Use only the presented facts. Some questions concern an interpretation or analogy, rather than a claim about Hegel's entire system. Choose the single most defensible option for each question. Do not use search or external tools. Output one line per question in the format H00: A (with the actual question ID and answer letter). Do not include explanations or examples in your output."""


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def digest(data):
    return sha256(data).hexdigest()


def write(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def checked_items(benchmark):
    items = benchmark["items"]
    ids = {item["id"] for item in items}
    pairs = defaultdict(list)
    for item in items:
        if (not re.fullmatch(r"H\d{2}", item["id"]) or item["answer"] not in tuple(LABELS)
                or len(set(item["options"])) != 4 or len(item["options"]) != 4
                or item["source"] not in benchmark["sources"]):
            raise ValueError(f"Invalid item {item['id']}")
        pairs[item["pair"]].append(item)
    if len(items) != 24 or len(ids) != len(items):
        raise ValueError("Expected 24 unique items")
    if Counter(item["answer"] for item in items) != Counter({letter: 6 for letter in LABELS}):
        raise ValueError("Expected six correct answers at each option position")
    for key, members in pairs.items():
        if sorted(item["packet"] for item in members) != list(PACKETS) or len({item["domain"] for item in members}) != 1:
            raise ValueError(f"Invalid pair {key}")
    return sorted(items, key=lambda item: item["id"])


def make_packet(items, packet):
    entries = [PROMPT]
    for item in items:
        if item["packet"] == packet:
            options = "\n".join(f"{letter}. {option}" for letter, option in zip(LABELS, item["options"]))
            entries.append(f"{item['id']}. {item['prompt']}\n{options}")
    return "\n\n".join(entries) + "\n"


def parse_answers(raw_response, expected):
    choices = defaultdict(list)
    for item_id, explicit, enumerated in CHOICE.findall(raw_response):
        choices[item_id.upper()].append((explicit or enumerated).upper())
    wrong_packet = sorted(choices.keys() - expected)
    ambiguous = sorted(item_id for item_id in expected if len(set(choices[item_id])) > 1)
    missing = sorted(item_id for item_id in expected if not choices[item_id])
    answers = {item_id: choices[item_id][0] for item_id in sorted(expected) if item_id not in ambiguous + missing}
    return answers, {"missing": missing, "ambiguous": ambiguous, "wrong_packet": wrong_packet}


def model_result(entry, items, submissions, prompts):
    answers, issues, replay = {}, {}, {}
    for packet in PACKETS:
        path = submissions.parent / entry["responses"][packet]
        raw = path.read_bytes()
        expected = {item["id"] for item in items if item["packet"] == packet}
        parsed, issues[packet] = parse_answers(raw.decode("utf-8"), expected)
        answers.update(parsed)
        replay[packet] = {"path": entry["responses"][packet], "sha256": digest(raw)}
    pairs, domains = defaultdict(list), defaultdict(list)
    item_results = {}
    for item in items:
        item_id = item["id"]
        correct = answers.get(item_id) == item["answer"]
        pairs[item["pair"]].append(correct)
        domains[item["domain"]].append(correct)
        item_results[item_id] = {"selected": answers.get(item_id), "correct": correct}
    pair_results = {key: all(values) for key, values in pairs.items()}
    return {
        "id": entry["id"],
        "model": entry["model"],
        "track": entry["track"],
        "settings": entry["settings"],
        "run_date": entry["run_date"],
        "pairs_correct": sum(pair_results.values()),
        "items_correct": sum(value["correct"] for value in item_results.values()),
        "domains": {key: {"correct": sum(values), "total": len(values)} for key, values in domains.items()},
        "pairs": pair_results,
        "items": item_results,
        "issues": issues,
        "responses": replay,
        "prompt_sha256": {key: digest(value.encode()) for key, value in prompts.items()},
    }


def pairwise(left, right):
    left_only = sum(value and not right["pairs"][key] for key, value in left["pairs"].items())
    right_only = sum(value and not left["pairs"][key] for key, value in right["pairs"].items())
    discordant = left_only + right_only
    p_value = min(1.0, 2 * sum(comb(discordant, k) for k in range(min(left_only, right_only) + 1)) / 2 ** discordant)
    return {
        "a": left["id"], "b": right["id"], "a_only": left_only, "b_only": right_only,
        "agreement": len(left["pairs"]) - discordant, "descriptive_exact_p": p_value,
    }


def length_controls(items):
    controls = {}
    for name, select in (("shortest", min), ("longest", max)):
        pairs = defaultdict(list)
        for item in items:
            chosen = select(range(4), key=lambda index: len(item["options"][index]))
            pairs[item["pair"]].append(LABELS[chosen] == item["answer"])
        controls[name] = {
            "items_correct": sum(sum(values) for values in pairs.values()),
            "pairs_correct": sum(all(values) for values in pairs.values()),
        }
    return controls


def report(benchmark, items, submissions):
    manifest = load(submissions)
    entries = manifest["runs"]
    prompts = {packet: make_packet(items, packet) for packet in PACKETS}
    if len({entry["id"] for entry in entries}) != len(entries):
        raise ValueError("Duplicate model run IDs")
    if manifest["benchmark_sha256"] != digest((ROOT / "benchmark.json").read_bytes()):
        raise ValueError("The manifest does not identify this benchmark file")
    if manifest["prompt_sha256"] != {key: digest(value.encode()) for key, value in prompts.items()}:
        raise ValueError("The manifest does not identify these prompts")
    tracks = defaultdict(list)
    for entry in entries:
        if entry["track"] not in {"hosted-chat", "local-reference"} or set(entry["responses"]) != set(PACKETS):
            raise ValueError(f"Invalid submission {entry['id']}")
        result = model_result(entry, items, submissions, prompts)
        tracks[result["track"]].append(result)
    comparisons = {}
    for track, rows in tracks.items():
        rows.sort(key=lambda row: (-row["pairs_correct"], row["model"].casefold()))
        rank, previous = 0, None
        for position, row in enumerate(rows, start=1):
            if row["pairs_correct"] != previous:
                rank, previous = position, row["pairs_correct"]
            row["rank"] = rank
        comparisons[track] = [pairwise(left, right) for left, right in combinations(rows, 2)]
    return {
        "version": benchmark["version"],
        "benchmark_sha256": manifest["benchmark_sha256"],
        "items": len(items),
        "pairs": len({item["pair"] for item in items}),
        "tracks": tracks,
        "comparisons": comparisons,
        "option_length_controls": length_controls(items),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subcommands = parser.add_subparsers(dest="command", required=True)
    packets = subcommands.add_parser("packets", help="Write both packets without the answer key")
    packets.add_argument("directory", type=Path)
    score = subcommands.add_parser("score", help="Score a public run manifest")
    score.add_argument("manifest", type=Path)
    score.add_argument("output", type=Path)
    subcommands.add_parser("validate", help="Check the benchmark item structure")
    args = parser.parse_args()
    benchmark = load(ROOT / "benchmark.json")
    items = checked_items(benchmark)
    if args.command == "packets":
        args.directory.mkdir(parents=True, exist_ok=True)
        for packet in PACKETS:
            (args.directory / f"packet-{packet}.txt").write_text(make_packet(items, packet), encoding="utf-8")
    elif args.command == "score":
        write(args.output, report(benchmark, items, args.manifest))
    else:
        print(f"{benchmark['version']}: {len(items)} items in {len(items) // 2} pairs")


if __name__ == "__main__":
    main()
