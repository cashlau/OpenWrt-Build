"""Resolve one immutable mt76 snapshot and verify both Wi-Fi blobs."""
import hashlib
import json
import os
import sys
import time
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import URLError

API = "https://api.github.com/repos/openwrt/mt76"
DIR = "firmware/mt7925"
FILES = ("WIFI_MT7925_PATCH_MCU_1_1_hdr.bin", "WIFI_RAM_CODE_MT7925_1_1.bin")
KNOWN = {
    "0bf841464150f7140e31d09352760a08ef54e015": "c880a125a2928087fe3ac8a57798aff22a26ea2c57cf55f8c8cea4f1410354e5",
    "16149f99a68ccb51f4435e0f7714d4c7a5b6c301": "968a760775503fdc695b8e62b8a82251feb3fa791b9feda38486b6c6a6c24a07",
}


def fetch(url):
    headers = {"User-Agent": "OpenWrt-Build"}
    if url.startswith(API + "/") and os.getenv("GH_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GH_TOKEN"]
    for attempt in range(3):
        try:
            with urlopen(Request(url, headers=headers), timeout=40) as resp:
                return resp.read()
        except (URLError, TimeoutError):
            if attempt == 2:
                raise
            time.sleep(3 * (attempt + 1))


def resolve():
    import re
    rev = json.loads(fetch(f"{API}/commits?path={DIR}&per_page=1"))[0]["sha"]
    if not re.fullmatch("[0-9a-f]{40}", rev):
        raise ValueError("Invalid mt76 revision")
    entries = {e["name"]: e for e in json.loads(fetch(f"{API}/contents/{DIR}?ref={rev}"))}
    result = {}
    for name in FILES:
        e = entries[name]
        data = fetch(f"https://raw.githubusercontent.com/openwrt/mt76/{rev}/{DIR}/{name}")
        oid = hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()
        digest = hashlib.sha256(data).hexdigest()
        if not data or len(data) != e["size"] or oid != e["sha"] or KNOWN.get(oid, digest) != digest:
            raise ValueError(f"Invalid upstream firmware: {name}")
        print(digest, name, file=sys.stderr)
        result[name] = data
    return rev, result


if __name__ == "__main__":
    revision, blobs = resolve()
    dest = Path(sys.argv[1])
    dest.mkdir(parents=True, exist_ok=True)
    for name, data in blobs.items():
        (dest / name).write_bytes(data)
    (dest / "sha256sums").write_text("".join(
        f"{hashlib.sha256(data).hexdigest()}  {name}\n" for name, data in blobs.items()
    ), encoding="ascii")
    print(revision)
