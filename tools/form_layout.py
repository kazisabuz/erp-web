"""Oracle Forms .fmb: for every block, its items in form order and whether each is SHOWN (placed on a canvas).
An item record is NAME\\0.. NAME\\0.. <strings...>; a shown item names its canvas (e.g. CANVAS2) among them."""
import re, sys, json

REC = re.compile(rb"(?<=\x00)([A-Z][A-Z0-9_#$]{0,29})\x00+\1\x00+([A-Za-z0-9_ .]{0,60})\x00")
STR = re.compile(rb"[A-Za-z][A-Za-z0-9_ .#$/()-]{0,60}")


def layout(path):
    d = open(path, "rb").read()
    recs = []
    for m in REC.finditer(d):
        s = m.start(); e = s - 1
        while e > 0 and d[e] == 0:
            e -= 1
        win = d[max(0, e - 300): e + 1]
        it = re.findall(rb"\x00\x8b\x00\x00\x00([\x00-\x20])", win)
        recs.append({"name": m.group(1).decode(), "third": m.group(2).decode(), "start": s, "end": m.end(),
                     "marker": d[e - 1:e + 1], "itype": it[-1][0] if it else None})
    canvases = {r["name"] for r in recs if r["marker"] == b"\x00\x20"}
    canvases |= {r["name"] for r in recs if re.match(r"WINDOW|WIN_|ROOT_WINDOW", r["third"] or "")}
    canvases |= {r["name"] for r in recs if re.fullmatch(r"CANVAS\d*|CNV\w*|CAN_\w+|TAB\w*|STACK\w*", r["name"])}
    blocks, cur = [], None
    for i, r in enumerate(recs):
        if r["marker"] == b"\x00\x1b":                 # block
            cur = {"block": r["name"], "items": []}
            blocks.append(cur)
            continue
        if r["marker"] in (b"\x00\x20", b"\x00\x1e") or r["name"] in canvases:
            cur = None                                    # canvases / frames: the blocks are over
        if cur is None:
            continue
        nxt = recs[i + 1]["start"] if i + 1 < len(recs) else len(d)
        tail = d[r["end"]: min(nxt, r["end"] + 3000)]
        strs = [x.decode() for x in STR.findall(tail)]
        canvas = next((x for x in strs if x in canvases or re.fullmatch(r"CANVAS\d+", x)), None)
        if r["marker"] == b"\x00\x9f":                 # radio button: the radio group item is shown if a button is
            if canvas and cur["items"]:
                cur["items"][-1].update(shown=True, canvas=canvas)
            continue
        if any(x["item"] == r["name"] for x in cur["items"]):
            continue
        cur["items"].append({"item": r["name"], "shown": canvas is not None, "canvas": canvas,
                             "button": r["itype"] == 7})
    return blocks


if __name__ == "__main__":
    for b in layout(sys.argv[1]):
        print("BLOCK", b["block"])
        for it in b["items"]:
            print("   ", "SHOWN " if it["shown"] else "hidden", it["item"], it["canvas"] or "", "(button)" if it["button"] else "")
