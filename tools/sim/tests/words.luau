-- every text the game shows: words <out.json> [touch]. All windows, all their pages, signs in the world, quests, the isle, news
local Menus = require(root.Client.Menus) local T = require(root.Shared.Tutorial) local C2 = require(root.Shared.Config)
local gui, seen, list = me.PlayerGui, {}, {}
local function take(from) for _, top in ipairs(from) do for _, o in ipairs(top:GetDescendants()) do if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and not seen[o.Text] then seen[o.Text] = true table.insert(list, { t = o.Text, w = tostring(top.Name) .. "/" .. tostring(o.Parent and o.Parent.Parent and o.Parent.Parent.Name) .. "/" .. tostring(o.Parent and o.Parent.Name) }) end end end end
local function all() take({ gui, workspace }) end
all()
local d = Data.Get(me) local Sync = require(root.Services.SyncService)
for round = 1, 2 do
	if round == 2 then dbg("coins", 1e6) dbg("best", 12) dbg("rebirths", 3) d.dust = 500 for i = 1, 12 do d.mats["o" .. i] = 60 d.mats["m" .. math.min(i, 6)] = 60 d.mats["c" .. math.min(i, 6)] = 9 end for i = 1, 6 do require(root.Services.LootService).Drop(me, i * 2, nil, i) end Sync.MarkDirty(me) Sim.run(1) all() end
	local names = {} for n in pairs(Menus.windows) do table.insert(names, n) end table.sort(names)
	for _, n in ipairs(names) do local w = Menus.windows[n] pcall(Menus.Open, n, n == "Scroll" and "bamboo" or nil) Sim.run(0.3) all() if w.pick then for i = 1, 6 do pcall(w.pick, i) Sim.run(0.15) all() end end Menus.Close() Sim.run(0.3) end
end
for i = 0, T.Count do d.tutorial = i Sync.MarkDirty(me) Sim.run(0.6) all() end
-- texts of the tables that are only shown at their moment
local function from(where, t, depth) if depth > 5 then return end for k, v in pairs(t) do if type(v) == "string" and #v > 2 and v:find("%a%a") and v:find("[%u ]") and not v:find("rbxasset") and not seen[v] then seen[v] = true table.insert(list, { t = v, w = "@" .. where .. "." .. tostring(k) }) elseif type(v) == "table" and getmetatable(v) == nil then from(where, v, depth + 1) end end end
for _, m in ipairs({ "Tutorial", "Config", "Forge", "Potions", "Talismans", "Updates", "Voice" }) do local ok, t = pcall(require, root.Shared:FindFirstChild(m)) if ok and type(t) == "table" then from(m, t, 0) end end
Host.write(SimArgs[2], list) say(#list) finish("words")
