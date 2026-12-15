#!/usr/bin/env bash
pane="${HERDR_PANE_ID:-}"
if [ -n "$pane" ]; then
  line=$(herdr pane get "$pane" 2>/dev/null | python3 -c '
import json,sys
try:
    r=json.load(sys.stdin)["result"]; p=r.get("pane",r); t=p.get("tokens") or {}
except Exception: sys.exit()
name=t.get("stack")
if not name: sys.exit()
state=t.get("stack_state","")
icon={"up":"●","stopped":"○","stopped-auto":"◌"}.get(state,"·")
out=f"{icon} {name} {state}"
stop=t.get("stack_stop")
if stop: out+=" · stops "+stop
u=t.get("stack_url","")
if u: out+=" · :"+u.rsplit(":",1)[-1].rstrip("/")
print(out)')
  [ -n "$line" ] && { echo "$line"; exit 0; }
fi
python3 - <<'PY'
import json,glob,os
up=down=0
for f in glob.glob(os.path.expanduser("~/.local/share/devstack/*/stacks.json")):
    try: d=json.load(open(f))
    except Exception: continue
    recs=d if isinstance(d,list) else d.get("stacks",d)
    recs=recs.values() if isinstance(recs,dict) else recs
    for r in recs:
        if isinstance(r,dict):
            if r.get("active"): up+=1
            else: down+=1
print(f"devstack {up} up · {down} down")
PY
