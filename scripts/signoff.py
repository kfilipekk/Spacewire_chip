#!/usr/bin/env python3
#signoff gate for tt builds
import json,sys,os
#corners required for full signoff
CORNERS=["nom_fast_1p32V_m40C","nom_typ_1p20V_25C","nom_slow_1p08V_125C"]
#load json or return none
def load(p):
    try:return json.load(open(p))
    except Exception:return None
#format metric value for table
def fmt(v):
    if isinstance(v,float):return f"{v:.4f}"
    return str(v)
def main():
    if len(sys.argv)!=2:print(f"usage: {sys.argv[0]} <build>");return 2
    b=sys.argv[1]
    m=load(os.path.join(b,"runs/wokwi/final/metrics.json")) or {}
    rows=[]
    #append a check row
    def add(name,val,ok):
        rows.append((name,"missing" if val is None else fmt(val),bool(ok)))
    #zero-count checks
    def zero(name,key):
        v=m.get(key)
        add(name,v,v==0)
    zero("magic drc","magic__drc_error__count")
    if "klayout__drc_error__count" in m:zero("klayout drc","klayout__drc_error__count")
    zero("lvs","design__lvs_error__count")
    zero("routing drc","route__drc_errors")
    #antenna needs both counters at zero
    a1=m.get("antenna__violating__nets")
    a2=m.get("route__antenna_violation__count")
    if a1 is None or a2 is None:add("antenna",None,False)
    else:add("antenna",f"{a1}/{a2}",a1==0 and a2==0)
    #worst slack per corner must be >=0
    for c in CORNERS:
        k=f"timing__setup__ws__corner:{c}"
        v=m.get(k)
        add(f"setup ws {c}",v,v is not None and v>=0)
        k=f"timing__hold__ws__corner:{c}"
        v=m.get(k)
        add(f"hold ws {c}",v,v is not None and v>=0)
    zero("setup vio count","timing__setup_vio__count")
    zero("hold vio count","timing__hold_vio__count")
    zero("power grid","design__power_grid_violation__count")
    #informational rows always pass
    u=m.get("design__instance__utilization")
    rows.append(("utilization","missing" if u is None else f"{u*100:.2f}%",True))
    for n,k in [("instances","design__instance__count"),("max slew vio","design__max_slew_violation__count"),("max cap vio","design__max_cap_violation__count"),("max fanout vio","design__max_fanout_violation__count")]:
        v=m.get(k)
        rows.append((n,"missing" if v is None else fmt(v),True))
    #waiver if any corner list is narrower than all three
    def narrow(v):
        if v is None:return False
        if v=="*":return False
        if isinstance(v,str):v=[v]
        if not isinstance(v,list):return False
        if "*" in v:return False
        return not set(CORNERS)<=set(v)
    bad=[]
    for p in [os.path.join(b,"runs/wokwi/resolved.json"),os.path.join(b,"src/config.json")]:
        d=load(p)
        if not isinstance(d,dict):continue
        for k in ["PNR_CORNERS","SETUP_VIOLATION_CORNERS","HOLD_VIOLATION_CORNERS"]:
            s=f"{k}={d.get(k)}"
            if narrow(d.get(k)) and s not in bad:bad.append(s)
    if bad:add("waivers",", ".join(bad),False)
    print("| check | value | pass |")
    print("|---|---|---|")
    fails=[]
    for n,v,ok in rows:
        print(f"| {n} | {v} | {'pass' if ok else 'fail'} |")
        if not ok:fails.append(n)
    if fails:print(f"SIGNOFF FAIL: {', '.join(fails)}");return 1
    print("SIGNOFF CLEAN");return 0
if __name__=="__main__":sys.exit(main())
