#!/usr/bin/env python3
"""Wandelt die Ausgaben von db_list (as_file) in die JSON-Dateien der App um.

Aufruf: python3 -I tools/export.py ORDNER_MIT_DUMPS
Erwartet dort releases.txt, upcoming.txt, deals.txt, sources.txt und meta.txt
(je ein JSON-Objekt pro Zeile, mit id und data). Schreibt nach data/.
Der Bestand (inventory) wird nie exportiert.
"""
import json, os, re, sys
COLS = ["releases", "upcoming", "deals", "sources", "meta"]
SAFE = re.compile(r"[<>]")

def read(path):
    out = []
    for line in open(path, encoding="utf-8"):
        i = line.find("{")
        if i < 0:
            continue
        try:
            o = json.loads(line[i:])
        except ValueError:
            continue
        if isinstance(o, dict) and "id" in o and isinstance(o.get("data"), dict):
            out.append({**o["data"], "id": o["id"]})
    return out

def clean(v):
    if isinstance(v, str):
        return SAFE.sub("", v)
    if isinstance(v, list):
        return [clean(x) for x in v]
    if isinstance(v, dict):
        return {k: clean(x) for k, x in v.items()}
    return v

def main(src):
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    d = os.path.join(root, "data")
    os.makedirs(d, exist_ok=True)
    got = {c: read(os.path.join(src, c + ".txt")) for c in COLS}
    if not got["releases"] or not got["sources"]:
        sys.exit("Abbruch: releases oder sources leer, nichts geschrieben.")
    got["releases"] = sorted([r for r in got["releases"] if r.get("date")], key=lambda r: r["date"], reverse=True)[:500]
    meta = {m["id"]: {k: v for k, v in m.items() if k != "id"} for m in got.pop("meta")}
    for c, rows in got.items():
        json.dump(clean(rows), open(os.path.join(d, c + ".json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    json.dump(clean({"status": meta.get("status", {}), "vat": meta.get("vat", {})}), open(os.path.join(d, "meta.json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print({c: len(r) for c, r in got.items()}, "lastRun", meta.get("status", {}).get("lastRun"))

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "dump")
