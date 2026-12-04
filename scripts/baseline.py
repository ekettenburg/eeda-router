#!/usr/bin/env python3
"""Make or update boards/<board>/baseline.json from a reference router's session and log.

  scripts/baseline.py BOARD_DIR weave  SESSION.ses LOG.txt [seconds]
  scripts/baseline.py BOARD_DIR hand   ROUTED.kicad_pcb
  scripts/baseline.py BOARD_DIR freerouting SESSION.ses [seconds]

The figures are the reference router's own: connections routed as it reports them (WeaveEngine prints "311/311 connections routed (... 95 vias)"),
length and vias counted from the session / board by this script. They do not depend on eeda's connectivity reader, so a reference is not
marked down for how eeda reads its copper. See docs/scoring.md.
"""
import json, math, os, re, sys

def ses_stats(path):
    t = open(path).read()
    m = re.search(r'\(resolution (\w+) (\d+)\)', t[t.index('(routes'):])
    unit, per = m.group(1), int(m.group(2))
    mm = per if unit == 'mm' else per * 1000.0   # session units per mm
    length = 0.0
    for p in re.finditer(r'\(path (\S+) (\d+) ([-\d\. ]+)\)', t):
        c = [float(x) for x in p.group(3).split()]
        for i in range(0, len(c) - 3, 2):
            length += math.hypot(c[i + 2] - c[i], c[i + 3] - c[i + 1])
    vias = len(re.findall(r'\(via ', t))
    return length / mm, vias

def hand_stats(path):
    t = open(path).read()
    length = 0.0
    for s in re.finditer(r'\(segment \(start ([-\d\.]+) ([-\d\.]+)\) \(end ([-\d\.]+) ([-\d\.]+)\)', t):
        a, b, c, d = map(float, s.groups())
        length += math.hypot(c - a, d - b)
    for s in re.finditer(r'\(arc \(start ([-\d\.]+) ([-\d\.]+)\) \(mid ([-\d\.]+) ([-\d\.]+)\) \(end ([-\d\.]+) ([-\d\.]+)\)', t):
        a, b, c, d, e, f = map(float, s.groups())
        length += math.hypot(c - a, d - b) + math.hypot(e - c, f - d)
    return length, len(re.findall(r'\(via ', t))

def main():
    board, who = sys.argv[1], sys.argv[2]
    path = os.path.join(board, 'baseline.json')
    bl = json.load(open(path)) if os.path.exists(path) else {}
    if who == 'weave':
        ses, log = sys.argv[3], sys.argv[4]
        txt = open(log).read()
        m = re.findall(r'(\d+)/(\d+) connections routed', txt)[-1]
        length, vias = ses_stats(ses)
        e = {'total': int(m[1]), 'open': int(m[1]) - int(m[0]), 'vias': vias, 'length': round(length, 1), 'complete': int(m[0]) == int(m[1]),
             'source': 'WeaveEngine, --no-teardrops --no-ses-arcs, as it reports; length and vias counted from the session'}
        pl = re.findall(r'estimate: (\d+) items left unconnected', txt)
        if pl: e['unjoined_plane_pads'] = int(pl[-1])
        if len(sys.argv) > 5: e['seconds'] = float(sys.argv[5])
        bl['weave'] = e
    elif who == 'hand':
        length, vias = hand_stats(sys.argv[3])
        bl['hand'] = {'open': 0, 'complete': True, 'vias': vias, 'length': round(length, 1), 'source': os.path.basename(sys.argv[3])}
    elif who == 'freerouting':
        length, vias = ses_stats(sys.argv[3])
        bl['freerouting'] = {'open': 0, 'complete': True, 'vias': vias, 'length': round(length, 1), 'source': os.path.basename(sys.argv[3])}
    json.dump(bl, open(path, 'w'), indent=2)
    print(path, json.dumps(bl))

main()
