#!/usr/bin/env python3
"""Print a SAST findings summary from --output-sast-json.

Used by the GitHub Actions workflow so the report is in the job log and in
the run summary. Does not print credentials.
"""

import json
import os
import sys
from pathlib import Path


def note_for(finding: dict) -> str:
    if finding.get("verdict") == "likely_false_positive":
        reasons = finding.get("verdictReasons") or []
        if reasons:
            return "Likely false positive (" + ", ".join(reasons) + ")"
        return "Likely false positive"
    return ""


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: print-sast-summary.py scan-output/sast-results.json", file=sys.stderr)
        return 2

    path = Path(sys.argv[1])
    if not path.is_file():
        print(f"SAST JSON not found: {path}", file=sys.stderr)
        return 1

    data = json.loads(path.read_text())
    findings = data.get("findings") or []
    counts = data.get("counts") or {}
    lines = [
        "SAST report",
        f"Repository: {data.get('repository', '')}",
        f"Branch: {data.get('branch', '')}",
        f"Commit: {data.get('commitSha', '')}",
        f"Complete scan: {data.get('complete')}",
        f"Findings: {counts.get('total', len(findings))}",
        f"Likely false positives: {counts.get('likelyFalsePositives', 0)}",
        "",
        "| Severity | Location | Rule | CWE | Note |",
        "| --- | --- | --- | --- | --- |",
    ]
    for finding in findings:
        location = f"{finding.get('filePath', '')}:{finding.get('startLine', '')}"
        cwe = finding.get("cwe") or []
        cwe_text = ", ".join(f"CWE-{item}" for item in cwe)
        lines.append(
            "| {severity} | {location} | {rule} | {cwe} | {note} |".format(
                severity=finding.get("severity", ""),
                location=location,
                rule=finding.get("ruleId", ""),
                cwe=cwe_text,
                note=note_for(finding),
            )
        )

    report = "\n".join(lines) + "\n"
    print(report, end="")

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a", encoding="utf-8") as handle:
            handle.write("## SAST report\n\n")
            handle.write(report)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
