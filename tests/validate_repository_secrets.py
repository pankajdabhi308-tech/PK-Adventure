#!/usr/bin/env python3
"""Fail CI if private signing material or recognizable live credentials are tracked."""
from pathlib import Path
import re
import subprocess
import sys

FORBIDDEN_EXTENSIONS = {".jks", ".keystore", ".p12", ".pfx", ".key"}
SECRET_PATTERNS = (
    re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    re.compile(r"\bgh[pousr]_[A-Za-z0-9]{30,}\b"),
    re.compile(r"\bgithub_pat_[A-Za-z0-9_]{30,}\b"),
    re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    re.compile(r"\bsk-(?:proj-|live-)[A-Za-z0-9_-]{20,}\b"),
    re.compile(r"\bsk-or-v1-[A-Fa-f0-9]{40,}\b"),
)


def audit_tracked_files(files: dict[str, bytes]) -> list[str]:
    """Return actionable findings for committed secret material or known token forms."""
    findings = []
    for name, content in files.items():
        path = Path(name)
        if path.suffix.lower() in FORBIDDEN_EXTENSIONS:
            findings.append(f"{name}: signing/credential file extension is not allowed")
            continue
        sample = content[:2_000_000].decode("utf-8", errors="ignore")
        for pattern in SECRET_PATTERNS:
            if pattern.search(sample):
                findings.append(f"{name}: matched a private-key or credential signature")
                break
    return findings


def main() -> None:
    tracked = subprocess.run(
        ["git", "ls-files", "-z"], check=True, capture_output=True
    ).stdout.split(b"\0")
    files = {}
    for raw in tracked:
        if not raw:
            continue
        name = raw.decode("utf-8", errors="surrogateescape")
        path = Path(name)
        if path.is_file():
            files[name] = path.read_bytes()
    findings = audit_tracked_files(files)
    if findings:
        print("Repository secret-material audit failed:")
        print("\n".join(f"- {item}" for item in findings))
        raise SystemExit(1)
    print(f"Repository secret-material audit passed ({len(files)} tracked files scanned).")


if __name__ == "__main__":
    main()
