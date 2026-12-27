local F2 = require(root.Shared.Forge) local C2 = require(root.Shared.Config) local P2 = require(root.Shared.Potions) local T2 = require(root.Shared.Talismans)
for _, k in F2.Kinds do local def = F2.MadeDef("new", { k = k.id, g = k.id == "crown" and 3 or 1, q = 55, l = 0, t = {}, o = {} }) local s = "" for _, x in F2.Lines(def, def.realm, 0, 55) do s ..= x[1] .. " " .. string.format("%.1f", x[2]) .. ", " end say(k.id, k.slot, k.from, k.ores, s) end
for i, p in P2.List or P2 do if type(p) == "table" and p.text then say(p.key, p.name, p.text, p.minutes or p.time) end end
for i, s in T2.Slots do say(i, s.name or s.n, s.main and s.main[1] or s.key) end
finish("where")
