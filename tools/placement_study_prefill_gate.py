#!/usr/bin/env python3
"""Read Strata placement-study logs and classify effective prefill without hiding downgrades."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

_STARTUP_CHUNK = re.compile(
    r"a\s+(?P<requested>\d+)-token\s+chunk['’]s\s+prompt\s+buffers\s+need.*?:\s*"
    r"(?P<effective>\d+)-token\s+chunks\b",
    re.IGNORECASE,
)
_ARG_PREFILL = re.compile(r"--prefill(?:\s+|=)(?P<value>\S+)", re.IGNORECASE)
_LATE_FALLBACKS = (
    re.compile(r"device buffers for a chunk of \d+ tokens do not fit", re.IGNORECASE),
    re.compile(r"verify: the device arena .* does not fit", re.IGNORECASE),
    re.compile(r"reducing .*prefill", re.IGNORECASE),
    re.compile(r"(?:prefill|prompt).*(?:fallback|downgrad|retry)", re.IGNORECASE),
    re.compile(r"(?:fallback|downgrad|retry).*?(?:prefill|prompt)", re.IGNORECASE),
    re.compile(r"CUDA\S*.*out of memory", re.IGNORECASE),
)


def parse_logs(logs: dict[str, str], requested_prefill: int = 2048) -> dict:
    """Classify one cell from its engine startup and later request logs.

    A startup buffer-allocation line can explicitly report the selected chunk.
    Otherwise numeric --prefill is accepted only if every supplied log is free
    of later allocation/fallback diagnostics. A downgraded or ambiguous cell
    is unmatched, never a p2048 speed comparison.
    """
    argv_values = []
    diagnostics = []
    startup_effective = []

    for name, text in logs.items():
        for number, line in enumerate(text.splitlines(), 1):
            if "engine started:" in line.lower():
                match = _ARG_PREFILL.search(line)
                if match:
                    argv_values.append(match.group("value"))

            match = _STARTUP_CHUNK.search(line)
            if match:
                value = int(match.group("effective"))
                startup_effective.append(value)
                diagnostics.append({
                    "source": name,
                    "line": number,
                    "kind": "startup-prefill-chunk",
                    "requested_chunk": int(match.group("requested")),
                    "effective_chunk": value,
                    "text": line,
                })

            for pattern in _LATE_FALLBACKS:
                if pattern.search(line):
                    diagnostics.append({"source": name, "line": number, "kind": "late-fallback", "text": line})
                    break

    configured = None
    if argv_values:
        value = argv_values[-1]
        configured = int(value) if value.isdigit() else 0
        if configured != requested_prefill:
            diagnostics.append({
                "line": None,
                "kind": "configured-prefill-mismatch",
                "text": f"Engine argv configured --prefill {value}, expected {requested_prefill}.",
            })

    effective = min(startup_effective) if startup_effective else (configured or 0)
    late_fallback = any(item["kind"] == "late-fallback" for item in diagnostics)
    matched = (
        effective > 0
        and effective == requested_prefill
        and configured == requested_prefill
        and not late_fallback
    )
    if effective <= 0:
        diagnostics.append({
            "line": None,
            "kind": "missing-positive-effective-prefill",
            "text": "No numeric configured prefill or positive effective chunk was found.",
        })

    if matched:
        source = "startup-chunk" if startup_effective else "numeric-argv-without-fallback"
    elif startup_effective and effective != requested_prefill:
        source = "startup-downgrade"
    else:
        source = "unmatched"

    return {
        "requested_prefill": requested_prefill,
        "configured_prefill": configured or 0,
        "effective_prefill": effective if effective > 0 else 0,
        "effective_source": source,
        "status": "matched" if matched else "unmatched",
        "diagnostics": diagnostics,
    }


def parse_log(text: str, requested_prefill: int = 2048) -> dict:
    """Compatibility wrapper for callers with one combined log."""
    return parse_logs({"engine.log": text}, requested_prefill)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("logs", nargs="+", type=Path, help="engine log plus any later Control/request logs")
    parser.add_argument("--requested-prefill", type=int, default=2048)
    args = parser.parse_args()
    logs = {str(path): path.read_text(encoding="utf-8", errors="replace") for path in args.logs}
    result = parse_logs(logs, args.requested_prefill)
    print(json.dumps(result, indent=2))
    return 0 if result["status"] == "matched" else 2


if __name__ == "__main__":
    raise SystemExit(main())
