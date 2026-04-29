#!/usr/bin/env python3
"""Create a compact Markdown summary from an exported MetaTrader 5 report.

The script is intentionally dependency-free. It accepts MT5 HTML, XML-like HTML,
or plain-text exports and extracts common Strategy Tester metrics when labels are
present in the report.
"""

from __future__ import annotations

import argparse
import html
import re
from pathlib import Path


METRIC_LABELS = [
    "Total Net Profit",
    "Gross Profit",
    "Gross Loss",
    "Profit Factor",
    "Expected Payoff",
    "Recovery Factor",
    "Sharpe Ratio",
    "Balance Drawdown Maximal",
    "Equity Drawdown Maximal",
    "Total Trades",
    "Short Trades",
    "Long Trades",
    "Profit Trades",
    "Loss Trades",
    "Largest profit trade",
    "Largest loss trade",
    "Average profit trade",
    "Average loss trade",
]


def normalize_report_text(raw: str) -> str:
    text = html.unescape(raw)
    text = re.sub(r"<br\s*/?>", "\n", text, flags=re.IGNORECASE)
    text = re.sub(r"</tr\s*>", "\n", text, flags=re.IGNORECASE)
    text = re.sub(r"</td\s*>", " ", text, flags=re.IGNORECASE)
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"[ \t\r\f\v]+", " ", text)
    text = re.sub(r"\n\s+", "\n", text)
    return text.strip()


def extract_metric(text: str, label: str) -> str | None:
    escaped = re.escape(label)
    pattern = re.compile(
        rf"{escaped}\s*[:=]?\s*([-+]?\d[\d\s,]*(?:\.\d+)?(?:\s*%)?)",
        flags=re.IGNORECASE,
    )
    match = pattern.search(text)
    if not match:
        return None
    return " ".join(match.group(1).split())


def build_markdown(source: Path, text: str) -> str:
    rows: list[tuple[str, str]] = []
    for label in METRIC_LABELS:
        value = extract_metric(text, label)
        if value is not None:
            rows.append((label, value))

    lines = [
        "# MT5 Backtest Summary",
        "",
        f"Source: `{source.name}`",
        "",
        "| Metric | Value |",
        "| --- | ---: |",
    ]

    if rows:
        for label, value in rows:
            lines.append(f"| {label} | {value} |")
    else:
        lines.append("| No known metrics found | Review the exported report manually |")

    lines.extend(
        [
            "",
            "## Notes",
            "",
            "- Validate the full Strategy Tester report before using these figures in documentation.",
            "- Add equity curve and drawdown screenshots to the final project report.",
        ]
    )
    return "\n".join(lines) + "\n"


def read_report(path: Path) -> str:
    data = path.read_bytes()
    if data.startswith((b"\xff\xfe", b"\xfe\xff")):
        return data.decode("utf-16", errors="ignore")
    if data.startswith(b"\xef\xbb\xbf"):
        return data.decode("utf-8-sig", errors="ignore")

    for encoding in ("utf-8", "utf-16"):
        try:
            return data.decode(encoding)
        except UnicodeDecodeError:
            continue
    return data.decode("utf-8", errors="ignore")


def main() -> int:
    parser = argparse.ArgumentParser(description="Parse a MetaTrader 5 report into Markdown.")
    parser.add_argument("report", type=Path, help="Path to exported MT5 report file.")
    parser.add_argument("-o", "--output", type=Path, help="Optional Markdown output path.")
    args = parser.parse_args()

    raw = read_report(args.report)
    text = normalize_report_text(raw)
    markdown = build_markdown(args.report, text)

    if args.output:
        args.output.write_text(markdown, encoding="utf-8")
    else:
        print(markdown, end="")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
