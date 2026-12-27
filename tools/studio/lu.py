import rs,json
def lu(code,timeout=50):
    r_,b=rs.post({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"run_luau","arguments":{"code":code,"timeout":timeout}}})
    t=b.decode()
    if not t.lstrip().startswith("{"): t=[l[5:].strip() for l in t.splitlines() if l.startswith("data:") and '"id":2' in l][-1]
    d=json.loads(t)
    if "error" in d: raise SystemExit(str(d["error"])[:800])
    x="".join(c.get("text","") for c in d["result"]["content"])
    if d["result"].get("isError"): raise SystemExit("LUAU ERROR "+x[:1500])
    j=json.loads(x[x.index("{"):]);
    if j.get("output"): print("output:",str(j["output"])[:800])
    return j.get("returned")
