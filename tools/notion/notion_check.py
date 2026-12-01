#!/usr/bin/env python3
"""Check the Notion connection: the token works, and which pages the integration can see.

Usage (from the folder root):
    python3 tools/notion/notion_check.py

Reads NOTION_TOKEN and NOTION_ROOT_PAGE from .env. Never prints the token.
NOTION_ROOT_PAGE may be the page's id or its whole link: the id is pulled out of the link.
Exit 0 = connected. Exit 1 = something to fix (the message says what).
Standard library only, so it runs on a fresh Mac with no installs.
"""

import json
import os
import re
import sys
import urllib.error
import urllib.request

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
ENV_FILE = os.path.join(ROOT, ".env")
API = "https://api.notion.com/v1"
VERSION = "2022-06-28"


def load_env(path):
    env = {}
    try:
        with open(path) as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                key, _, val = line.partition("=")
                env[key.strip()] = val.strip().strip("\"'")
    except FileNotFoundError:
        pass
    return env


def call(token, method, path, body=None) -> "tuple[int, dict]":
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(API + path, data=data, method=method)
    req.add_header("Authorization", f"Bearer {token}")
    req.add_header("Notion-Version", VERSION)
    req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e:
        try:
            return e.code, json.loads(e.read())
        except Exception:
            return e.code, {}
    except urllib.error.URLError as e:
        return 0, {"message": str(e.reason)}


UUID = r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"


def page_id_from(value):
    """The 32-character page id from an id or a whole Notion link ('' when none is found).

    Notion links end in the id: notion.so/Page-Name-<32 characters>?pvs=4. A link to a page opened
    in a side peek carries the open page as ?p=<id>, which wins.
    """
    v = value.strip().strip("\"'")
    peek = re.search(r"[?&]p=([0-9a-fA-F]{32})", v)
    if peek:
        return peek.group(1).lower()
    last = v.split("?")[0].split("#")[0].rstrip("/").rsplit("/", 1)[-1]
    m = re.search(r"(" + UUID + r"|[0-9a-fA-F]{32})$", last)
    return m.group(1).replace("-", "").lower() if m else ""


def title_of(obj):
    if obj.get("object") == "database":
        parts = obj.get("title", [])
    else:
        parts = []
        for prop in obj.get("properties", {}).values():
            if prop.get("type") == "title":
                parts = prop.get("title", [])
                break
    return "".join(p.get("plain_text", "") for p in parts) or "(untitled)"


def main():
    if not os.path.exists(ENV_FILE):
        print("✗ No .env file. Run: cp .env.example .env  (then add NOTION_TOKEN with the secrets skill)")
        return 1
    env = load_env(ENV_FILE)
    token = env.get("NOTION_TOKEN", "")
    if not token:
        print("✗ NOTION_TOKEN is empty in .env. Add it with the secrets skill.")
        return 1

    status, me = call(token, "GET", "/users/me")
    if status == 0:
        print(f"✗ Could not reach Notion: {me.get('message')}. Check the internet connection.")
        return 1
    if status == 401:
        print("✗ Notion rejected the token (401). Copy the Internal Integration Secret again and re-paste it in .env.")
        return 1
    if status != 200:
        print(f"✗ Notion answered {status}: {me.get('message', '')}")
        return 1
    bot = me.get("name") or "integration"
    workspace = (me.get("bot") or {}).get("workspace_name") or "your workspace"
    print(f"✓ Token works: integration '{bot}' in '{workspace}'")

    status, found = call(token, "POST", "/search", {"page_size": 20})
    results = found.get("results", []) if status == 200 else []
    if not results:
        print("✗ The integration can see no pages yet. In Notion: open your top page → ••• → More → Connections → Add connection → pick your integration.")
        return 1
    print(f"✓ It can see {len(results)}{'+' if found.get('has_more') else ''} pages and databases, including:")
    for obj in results[:10]:
        kind = "database" if obj.get("object") == "database" else "page"
        print(f"   - {title_of(obj)} ({kind})")

    raw = env.get("NOTION_ROOT_PAGE", "")
    if not raw:
        print("✗ NOTION_ROOT_PAGE is empty in .env. Paste your top page's link there (Share → Copy link).")
        return 1
    root = page_id_from(raw)
    if not root:
        print("✗ NOTION_ROOT_PAGE doesn't hold a Notion page link or id. Copy the link again: on the page, Share → Copy link.")
        return 1
    status, page = call(token, "GET", f"/pages/{root}")
    if status != 200:
        print(f"✗ NOTION_ROOT_PAGE is set but the integration can't open it ({status}). Share that page with the integration.")
        return 1
    print(f"✓ Root page: {title_of(page)}")
    print("Connected.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
