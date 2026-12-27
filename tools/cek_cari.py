# Is the game in Roblox's search yet (seen without signing in)? cek_cari.py [query] [universe id]
import json, sys, time, urllib.parse, urllib.request, uuid
query, ours = (sys.argv[1:] + ["Guardian Rising", "10793158529"][len(sys.argv) - 1:])[:2]
session, token, seen, place = str(uuid.uuid4()), "", 0, None
for page in range(4):
    q = {"searchQuery": query, "sessionId": session, "pageType": "all", **({"pageToken": token} if token else {})}
    for wait in (0, 8, 15):
        time.sleep(wait or 2)
        try:
            data = json.load(urllib.request.urlopen("https://apis.roblox.com/search-api/omni-search?" + urllib.parse.urlencode(q), timeout=12))
            break
        except urllib.error.HTTPError as e:
            if e.code != 429: raise
    else:
        break
    for c in (c for g in data.get("searchResults", []) for c in g.get("contents", []) if "universeId" in c):
        seen += 1
        if str(c["universeId"]) == ours and not place:
            place = seen
            print("FOUND at", place, "| rating", c.get("contentMaturity"), "| playing", c.get("playerCount"), "| likes", c.get("totalUpVotes"))
    token = data.get("nextPageToken") or ""
    if place or not token: break
if not seen: print("NO ANSWER from the search: says nothing about the game")
elif not place: print("NOT FOUND in", seen, "results")
