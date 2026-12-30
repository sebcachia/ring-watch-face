"""Write docs/WATCHES.md from manifest.xml and the device files of Garmin's SDK Manager (macOS).
Run: python3 tools/list_watches.py"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEVICES = Path.home() / "Library/Application Support/Garmin/ConnectIQ/Devices"

rows = []
for device in re.findall(r'<iq:product id="([^"]+)"', (ROOT / "manifest.xml").read_text()):
    info = json.loads((DEVICES / device / "compiler.json").read_text())
    width, kind = info["resolution"]["width"], info["displayType"].upper()
    name = re.sub(r"\s+", " ", re.sub(r"[®™]", " ", info["displayName"])).replace(" ,", ",").strip()
    rows.append((name, f"Ring-{device}.prg", f"{width} x {width} {kind}"))
rows.sort(key=lambda row: [int(p) if p.isdigit() else p for p in re.split(r"(\d+)", row[0].lower())])
text = ["# Which file is for which watch", "",
        "Download the file for exactly your model. Some rows are several watches that share a file, and some differ only in the size of the case.", "",
        "| Watch | File | Screen |", "|---|---|---|"]
text += [f"| {name} | `{file}` | {screen} |" for name, file, screen in rows]
(ROOT / "docs/WATCHES.md").write_text("\n".join(text) + "\n")
print(len(rows), "watches")
