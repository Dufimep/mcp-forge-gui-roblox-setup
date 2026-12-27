-- ReplicatedStorage.Shared.Month (ModuleScript)
-- The quest of the month, the same for everybody: seven tasks, any five of them open the treasure. Each month of the year has a
-- treasure of its own that can only be won in that month; it follows the player's road, so it is as good for a beginner as later on.
-- Nothing has to be done when a month ends: the next one begins by itself (UTC).
local rgb = Color3.fromRGB
local M = {}

M.Need = 5
M.Task = { pearls = 25, flasks = 1 } -- for every task
M.Prize = { seals = 10, pearls = 500, again = 800 } -- on top of the treasure; again: Dust for one who has it from an earlier year
M.Grade = 96 -- a treasure is flawless work

-- kind: which mould it swings like; side: its second line; like: what it looks like until its own model is there
M.List = {
	{ name = "Hollow Winter", item = "Midwinter Fang", slot = "weapon", kind = "katana", side = "critdmg", like = "w3", c = rgb(150, 214, 255), title = "Winter Heart" },
	{ name = "Red Thread", item = "Red Thread Veil", slot = "crown", side = "luck", like = "k11", c = rgb(255, 96, 130), title = "Bound by Thread" },
	{ name = "Thawsong", item = "Thawsong Bow", slot = "weapon", kind = "bow", side = "summon", like = "w4", c = rgb(120, 236, 214), title = "Thaw Singer" },
	{ name = "Blossom Rain", item = "Blossom Rain Kasa", slot = "crown", side = "spirit", like = "k1", c = rgb(255, 170, 214), title = "Petal Walker" },
	{ name = "Green Thunder", item = "Green Thunder", slot = "weapon", kind = "hammer", side = "brk", like = "w10", c = rgb(120, 230, 110), title = "Thunderhand" },
	{ name = "Longest Day", item = "Longest Day", slot = "weapon", kind = "greatsword", side = "strike", like = "w8", c = rgb(255, 206, 84), title = "Sunkeeper" },
	{ name = "Star Festival", item = "Star Festival Pin", slot = "crown", side = "luck", like = "k14", c = rgb(140, 160, 255), title = "Wish Maker" },
	{ name = "Lantern Road", item = "Lantern Road", slot = "weapon", kind = "staff", side = "ult", like = "w14", c = rgb(255, 150, 70), title = "Lantern Bearer" },
	{ name = "Moonreaper", item = "Moonreaper", slot = "weapon", kind = "scythe", side = "luck", like = "w9", c = rgb(206, 190, 255), title = "Moon Harvester" },
	{ name = "Thousand Faces", item = "Thousand Faces", slot = "crown", side = "critdmg", like = "k2", c = rgb(255, 128, 60), title = "Nobody's Face" },
	{ name = "Ashwind", item = "Ashwind Fan", slot = "weapon", kind = "fan", side = "tech", like = "w_frost", c = rgb(200, 190, 180), title = "Ash Dancer" },
	{ name = "First Snow", item = "First Snow Antlers", slot = "crown", side = "health", like = "k6", c = rgb(226, 242, 255), title = "Snow Herald" },
}
-- what a month may ask for: four things always, three that change
local ALWAYS = {
	{ id = "kills", text = "Defeat %d enemies", goal = 1500, icon = "M1" },
	{ id = "stages", text = "Clear %d islands", goal = 150, icon = "Realms" },
	{ id = "bosses", text = "Defeat %d lords", goal = 50, icon = "Relic" },
	{ id = "playtime", text = "Play for %d minutes", goal = 420, unit = 60, icon = "Gifts" },
}
local TURNS = {
	{ id = "forge", text = "Forge %d pieces", goal = 10, icon = "Forge" },
	{ id = "elites", text = "Defeat %d elites", goal = 100, icon = "M1" },
	{ id = "titan", text = "Defeat %d world bosses", goal = 8, icon = "Relic" },
	{ id = "brew", text = "Brew %d potions", goal = 10, icon = "PotionPower" },
	{ id = "techs", text = "Use %d techniques", goal = 1500, icon = "Techniques" },
	{ id = "party", text = "Clear %d islands in a party", goal = 25, icon = "Party" },
	{ id = "waves", text = "Finish %d waves", goal = 500, icon = "Realms" },
	{ id = "duels", text = "Win %d duels", goal = 8, icon = "Duel" },
	{ id = "hatch", text = "Open %d scrolls", goal = 80, icon = "Summons" },
}

-- a month as one number that only grows: years * 12 + month
function M.Now(now)
	local t = os.date("!*t", now)
	return t.year * 12 + t.month - 1
end
function M.Of(n)
	return M.List[n % 12 + 1], n % 12 + 1
end
function M.Left(now) -- seconds until the next one
	local t = os.date("!*t", now)
	return os.time({ year = t.month == 12 and t.year + 1 or t.year, month = t.month % 12 + 1, day = 1, hour = 0, min = 0, sec = 0 }) - os.time({ year = t.year, month = t.month, day = t.day, hour = t.hour, min = t.min, sec = t.sec })
end
function M.Tasks(n)
	local list = table.clone(ALWAYS)
	for i = 0, 2 do
		table.insert(list, TURNS[(n * 3 + i) % #TURNS + 1])
	end
	return list
end
function M.Done(data, task)
	return (data.month.p[task.id] or 0) >= task.goal * (task.unit or 1)
end
function M.Count(data, n)
	local done = 0
	for _, t in ipairs(M.Tasks(n)) do
		if M.Done(data, t) then
			done += 1
		end
	end
	return done
end
for i, m in ipairs(M.List) do
	m.id, m.index = "mo" .. i, i
end
return M
