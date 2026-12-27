import json,os,sys,urllib.request,base64
U=os.environ["RUSTUDIO_URL"]  # the MCP address RuStudio shows; never write it or the token in here
H={"Authorization":"Bearer "+os.environ["RUSTUDIO_TOKEN"],"Content-Type":"application/json","Accept":"application/json, text/event-stream","User-Agent":"claude-code/1.0"}
def post(b,h=H):
    r=urllib.request.urlopen(urllib.request.Request(U,json.dumps(b).encode(),h),timeout=55);return r,r.read()
r,_=post({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"claude-code","version":"1.0"}}})
H["Mcp-Session-Id"]=r.headers.get("Mcp-Session-Id","")
def call(n,a={},img=None):
    r_,b=post({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":n,"arguments":a}})
    t=b.decode()
    if not t.lstrip().startswith("{"): t=[l[5:].strip() for l in t.splitlines() if l.startswith("data:") and '"id":2' in l][-1]
    d=json.loads(t)
    if "error" in d: print("ERR",d["error"]);return
    for c in d["result"]["content"]:
        if c["type"]=="image": open(img or "shot.png","wb").write(base64.b64decode(c["data"]));print("image saved")
        else: print(n,c.get("text","")[:5000])
