#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys

TAIL_BYTES = 1_048_576
GLYPHS = {"ctx_warn": "⚠", "ctx_crit": "✕"}
OWNED_LABEL = re.compile(r"^\S+ [{}] \d+k$".format("".join(GLYPHS.values())))


def extract_total_tokens(entry):
    # Claude Code: {"message": {"usage": {...}}, "isSidechain": false}
    if not entry.get("isSidechain"):
        message = entry.get("message")
        if isinstance(message, dict):
            usage = message.get("usage")
            if isinstance(usage, dict):
                total = sum(
                    usage.get(k, 0) or 0
                    for k in (
                        "input_tokens",
                        "cache_creation_input_tokens",
                        "cache_read_input_tokens",
                        "output_tokens",
                    )
                )
                if total > 0:
                    return int(total)

    # Antigravity (agy): {"type": "PLANNER_RESPONSE", "input_tokens": ..., "cache_read_tokens": ..., "output_tokens": ...}
    if isinstance(entry.get("input_tokens"), (int, float)):
        total = sum(
            entry.get(k, 0) or 0
            for k in ("input_tokens", "cache_read_tokens", "output_tokens")
        )
        if total > 0:
            return int(total)

    # Codex: {"type": "event_msg", "payload": {"type": "token_count", "info": {"last_token_usage": {...}}}}
    if entry.get("type") == "event_msg":
        payload = entry.get("payload")
        if isinstance(payload, dict) and payload.get("type") == "token_count":
            info = payload.get("info")
            if isinstance(info, dict):
                usage = info.get("last_token_usage") or info.get("total_token_usage")
                if isinstance(usage, dict):
                    total = usage.get("total_tokens") or sum(
                        usage.get(k, 0) or 0
                        for k in ("input_tokens", "cached_input_tokens", "output_tokens")
                    )
                    if total > 0:
                        return int(total)

    return None


def latest_total_tokens(path):
    with open(path, "rb") as fh:
        fh.seek(0, os.SEEK_END)
        size = fh.tell()
        fh.seek(max(0, size - TAIL_BYTES))
        chunk = fh.read()
    lines = chunk.split(b"\n")
    if size > TAIL_BYTES:
        lines = lines[1:]
    for line in reversed(lines):
        if not line.strip():
            continue
        try:
            entry = json.loads(line)
        except ValueError:
            continue
        if not isinstance(entry, dict):
            continue
        total = extract_total_tokens(entry)
        if total is not None:
            return total
    return None


def sync_label(pane, active, kilos):
    proc = subprocess.run(
        ["herdr", "pane", "get", pane], capture_output=True, text=True
    )
    if proc.returncode != 0:
        return
    try:
        info = json.loads(proc.stdout)["result"]["pane"]
    except (ValueError, KeyError):
        return
    current = info.get("label", "")
    if current and not OWNED_LABEL.match(current):
        return
    glyph = GLYPHS.get(active)
    desired = "{} {} {}k".format(info.get("agent", "agent"), glyph, kilos) if glyph else ""
    if desired == current:
        return
    args = ["herdr", "pane", "rename", pane]
    args += [desired] if desired else ["--clear"]
    subprocess.run(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def run(payload):
    pane = os.environ.get("HERDR_PANE_ID")
    if not pane:
        return
    path = payload.get("transcript_path") or payload.get("transcriptPath")
    if not path or not os.path.exists(path):
        return
    total = latest_total_tokens(path)
    if total is None:
        return
    if total > 400_000:
        active = "ctx_crit"
    elif total > 250_000:
        active = "ctx_warn"
    else:
        active = "ctx"
    args = ["herdr", "pane", "report-metadata", pane, "--source", "agent-context"]
    for key in ("ctx", "ctx_warn", "ctx_crit"):
        if key == active:
            args += ["--token", f"{key}={total // 1000}k"]
        else:
            args += ["--clear-token", key]
    subprocess.run(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    sync_label(pane, active, total // 1000)


def main():
    try:
        payload = json.load(sys.stdin)
    except ValueError:
        payload = {}
    if not isinstance(payload, dict):
        payload = {}
    is_agy = "hookEventName" in payload or "transcriptPath" in payload
    try:
        run(payload)
    finally:
        if is_agy:
            print("{}")


main()
