#!/usr/bin/env python3
"""
Pre-tool-use hook: blocks Write/Edit calls that contain hardcoded secrets.
Exit 2 = block the tool and surface the warning to Claude.
Exit 0 = allow.

How it works:
  1. Loads all meaningful values from .env (the right home for secrets).
  2. Scans the content being written for those literal values.
  3. Also checks for common API key patterns (catches secrets not yet in .env).
  4. Skips .env files themselves, comment lines, and env-var reference lines.
"""

import json
import os
import re
import sys

# Resolve .env relative to this script's location (tools/ -> project root)
ENV_FILE = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".env"))

# Patterns whose presence on a line means the secret is referenced safely
SAFE_INDICATORS = [
    r"process\.env\.",
    r"requireEnv\(",
    r"os\.environ",
    r"getenv\(",
    r"\$\{[A-Z_]+\}",   # JS template literal: ${VAR}
    r"<[A-Z_]+>",        # placeholder: <SECRET_KEY>
    r"YOUR_[A-Z_]+",
]

# Generic secret patterns (catches things that may not be in .env yet)
PATTERN_CHECKS = [
    (r"\btr_(?:dev|prod)_[a-zA-Z0-9]{15,}", "Trigger.dev secret key"),
    (r"\bntn_[a-zA-Z0-9]{30,}", "Notion integration token"),
    (r"\bsecret_[a-zA-Z0-9]{40,}", "Notion integration token (older format)"),
    (r"\bsk-ant-[A-Za-z0-9_\-]{30,}", "Anthropic API key"),
    (r"\bAIza[0-9A-Za-z_\-]{35}", "Google API key"),
    (r"\bGOCSPX-[A-Za-z0-9_\-]{20,}", "Google OAuth client secret"),
    (r"\bya29\.[A-Za-z0-9_\-]{20,}", "Google OAuth access token"),
    (r"\bgithub_pat_[A-Za-z0-9_]{30,}", "GitHub fine-grained token"),
    (r"\bfc-[a-f0-9]{25,}", "Firecrawl API key"),
    (r"\bAKIA[0-9A-Z]{16}\b", "AWS Access Key ID"),
    (r"\bsk-[a-zA-Z0-9]{30,}", "OpenAI / Stripe secret key"),
    (r"\bghp_[a-zA-Z0-9]{36}", "GitHub personal access token"),
    (r"\bxoxb-[0-9]+-[0-9]+-[a-zA-Z0-9]+", "Slack bot token"),
]

# UUID formats that are identifiers, not secrets (Notion page/db IDs etc.)
_UUID_RE = re.compile(
    r"^[0-9a-f]{8}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{12}$", re.I
)
_EMAIL_RE = re.compile(r"^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$")
_URL_RE = re.compile(r"^https?://")


def _looks_like_uuid(val: str) -> bool:
    return bool(_UUID_RE.match(val))


def _looks_like_email(val: str) -> bool:
    return bool(_EMAIL_RE.match(val))


def _looks_like_url(val: str) -> bool:
    return bool(_URL_RE.match(val))


def load_env_secrets(env_path: str) -> list:
    """Return actual secret values from .env that should never appear raw in code."""
    secrets = []
    try:
        with open(env_path) as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                _, _, val = line.partition("=")
                val = val.strip().strip("\"'")
                # Skip: empty, short, placeholder, env-var reference, UUID
                if (
                    len(val) < 12
                    or val.startswith("$")
                    or val in ("", "YOUR_VALUE_HERE", "true", "false")
                    or _looks_like_uuid(val)
                    or _looks_like_email(val)
                    or _looks_like_url(val)
                    or "@" in val  # email addresses and account specs are identifiers
                ):
                    continue
                secrets.append(val)
    except FileNotFoundError:
        pass
    return secrets


def is_safe_line(line: str) -> bool:
    stripped = line.strip()
    # Comments
    if stripped.startswith(("#", "//", "*", "<!--", "'")):
        return True
    for pat in SAFE_INDICATORS:
        if re.search(pat, line):
            return True
    return False


def scan(content: str, secrets: list) -> list:
    """Return list of (line_number, description, truncated_line) for any findings."""
    findings = []
    for i, line in enumerate(content.splitlines(), 1):
        if is_safe_line(line):
            continue

        # Check against known .env values first
        matched = False
        for secret in secrets:
            if secret in line:
                findings.append((i, "Hardcoded secret (matches .env value)", line.strip()[:100]))
                matched = True
                break

        if not matched:
            # Check generic patterns
            for pattern, desc in PATTERN_CHECKS:
                if re.search(pattern, line):
                    findings.append((i, desc, line.strip()[:100]))
                    break

    return findings


def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    tool_name = event.get("tool_name", "")
    tool_input = event.get("tool_input", {})
    file_path = tool_input.get("file_path", "")

    if tool_name not in ("Write", "Edit"):
        sys.exit(0)

    # .env and gitignored local config files are the correct home for secrets — never scan them
    base = os.path.basename(file_path)
    GITIGNORED_CONFIGS = {".env", ".mcp.json"}
    if base in GITIGNORED_CONFIGS or base.startswith(".env."):
        sys.exit(0)

    content = tool_input.get("content", "") if tool_name == "Write" else tool_input.get("new_string", "")
    if not content:
        sys.exit(0)

    secrets = load_env_secrets(ENV_FILE)
    findings = scan(content, secrets)

    if findings:
        label = file_path or "content"
        print(f"SECRET SCAN — {len(findings)} potential secret(s) found in {label}:")
        for line_num, desc, snippet in findings:
            print(f"  Line {line_num} [{desc}]: {snippet}")
        print()
        print("Fix: move these values to .env and read them in code with os.environ (Python) or process.env (JS). See the secrets skill.")
        sys.exit(2)

    sys.exit(0)


if __name__ == "__main__":
    main()
