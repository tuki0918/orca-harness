#!/usr/bin/env python3
"""Token/time usage per workspace from local Claude Code and Codex logs (read-only).
usage.py --since 2026-12-05T09:00 [--until ...] --path <dir> [--path <dir> ...] [--json]
Times are UTC ISO. Paths: worker worktrees, bot homes, Manta's home.
Claude input excludes cache; Codex input includes cache. Active = log time minus gaps >5 min.
ctx_last = tokens in the latest call's context (Claude) — use it to decide reuse vs fresh session."""
import argparse, collections, datetime as dt, glob, json, os, re
ap = argparse.ArgumentParser()
ap.add_argument('--since', required=True); ap.add_argument('--until', default='9999')
ap.add_argument('--path', action='append', required=True); ap.add_argument('--json', action='store_true')
a = ap.parse_args()
def t(s): return dt.datetime.fromisoformat(s.replace('Z', '+00:00')).replace(tzinfo=None)
lo, hi = t(a.since), (t(a.until) if a.until != '9999' else dt.datetime.max)
def active(ts):
    ts.sort(); return sum((y - x).total_seconds() for x, y in zip(ts, ts[1:]) if (y - x).total_seconds() < 300) / 3600
out = []
for p in a.path:
    p = os.path.realpath(os.path.expanduser(p))
    proj = os.path.expanduser('~/.claude/projects/' + re.sub(r'[/.]', '-', p))
    for f in glob.glob(proj + '/**/*.jsonl', recursive=True):
        seen, u, ts, last = set(), collections.Counter(), [], 0
        for line in open(f, errors='ignore'):
            try: o = json.loads(line)
            except Exception: continue
            if not o.get('timestamp') or not (lo <= t(o['timestamp']) <= hi): continue
            ts.append(t(o['timestamp'])); m = o.get('message')
            if o.get('type') == 'assistant' and isinstance(m, dict) and m.get('usage') and m.get('id') not in seen:
                seen.add(m.get('id')); us = m['usage']; u['calls'] += 1
                for k in ('input_tokens', 'output_tokens', 'cache_creation_input_tokens', 'cache_read_input_tokens'): u[k] += us.get(k) or 0
                last = (us.get('input_tokens') or 0) + (us.get('cache_read_input_tokens') or 0) + (us.get('cache_creation_input_tokens') or 0)
        if u['calls']: out.append(dict(path=p, agent='claude', session=os.path.basename(f)[:13], active_h=round(active(ts), 2), ctx_last=last, **u))
    for f in glob.glob(os.path.expanduser('~/.codex/sessions/*/*/*/*.jsonl')):
        if os.path.getmtime(f) < lo.timestamp() - 86400: continue
        cwd, tot, ts, turns = None, None, [], 0
        for line in open(f, errors='ignore'):
            try: o = json.loads(line)
            except Exception: continue
            pl = o.get('payload') or {}
            if o.get('type') == 'session_meta': cwd = pl.get('cwd')
            if not o.get('timestamp') or not (lo <= t(o['timestamp']) <= hi): continue
            ts.append(t(o['timestamp']))
            if o.get('type') == 'turn_context': turns += 1
            if pl.get('type') == 'token_count' and pl.get('info'): tot = pl['info'].get('total_token_usage')
        if cwd and os.path.realpath(cwd) == p and tot:
            out.append(dict(path=p, agent='codex', session=os.path.basename(f)[-20:-6], active_h=round(active(ts), 2), turns=turns,
                            input=tot.get('input_tokens'), cached=tot.get('cached_input_tokens'), output=tot.get('output_tokens')))
if a.json: print(json.dumps(out, indent=1))
else:
    for r in out: print(' '.join(f'{k}={v}' for k, v in r.items()))
    if not out: print('no sessions found in range (unavailable, not zero)')
