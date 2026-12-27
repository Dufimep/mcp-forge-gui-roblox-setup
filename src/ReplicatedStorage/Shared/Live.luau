-- ReplicatedStorage.Shared.Live (ModuleScript)
-- What the calendar decides: season, event of the week, season rewards. Pure functions of the time, so server and
-- client always agree and nothing has to be switched by hand. The content is in Shared.Updates.
local Config = require(script.Parent.Config)
local Month = require(script.Parent.Month)
local Trials = require(script.Parent.Trials)
local Updates = require(script.Parent.Updates)
local Live = { Updates = Updates, Tiers = 50 }
local DAY = 86400

-- days since 1970 of "2026-12-21"
local function dayOf(text)
	local y, m, d = string.match(text, "(%d+)-(%d+)-(%d+)")
	y, m, d = tonumber(y), tonumber(m), tonumber(d)
	if m <= 2 then
		y -= 1
	end
	local era = math.floor(y / 400)
	local yoe = y - era * 400
	local doy = math.floor((153 * (m + (m > 2 and -3 or 9)) + 2) / 5) + d - 1
	return era * 146097 + yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy - 719468
end

function Live.Week(t)
	return math.floor((t / DAY + 3) / 7)
end
function Live.WeekEnds(t)
	return (((Live.Week(t) + 1) * 7) - 3) * DAY
end
function Live.Weekend(t)
	return (math.floor(t / DAY) + 3) % 7 >= 5
end

function Live.Season(t)
	local s = Updates.Season
	local long = math.max(1, s.weeks) * 7
	local first = dayOf(s.start)
	local n = math.max(0, math.floor((t / DAY - first) / long))
	local look = s.names[n % #s.names + 1]
	return { n = n + 1, name = look.name, c = look.c, ends = (first + (n + 1) * long) * DAY }
end

function Live.Event(t, ahead)
	local list = Updates.Events
	if not ahead and Updates.force then
		for _, e in ipairs(list) do
			if e.id == Updates.force then
				return e
			end
		end
	end
	return list[(Live.Week(t) + (ahead or 0)) % #list + 1]
end

-- The festival of these days, and when it ends; nil when there is none.
function Live.Festival(t)
	local today = math.floor(t / DAY)
	for _, f in ipairs(Updates.Festivals) do
		if today >= dayOf(f.from) and today <= dayOf(f.to) then
			return f, (dayOf(f.to) + 1) * DAY
		end
	end
	return nil
end
-- How often this save has signed in at a festival, and whether it still can today.
function Live.Signed(data, f, t)
	local mine = data.fest.id == f.id and data.fest or { n = 0, day = 0 }
	return mine.n, mine.n < #f.gifts and mine.day ~= math.floor(t / DAY)
end
-- Is there anything to sign in for today? One tap does all of it (RewardService.ClaimDaily).
function Live.CanSign(data, t)
	local today, f = math.floor(t / DAY), Live.Festival(t)
	return data.daily.last ~= today or data.newcomer.n < Config.Newcomer.days and data.newcomer.day ~= today or f ~= nil and select(2, Live.Signed(data, f, t))
end

-- Season points a step asks for, and what it pays. Steps past the last one go on for ever.
function Live.Need(tier)
	return 200 + 36 * math.min(tier, Live.Tiers)
end
local PATTERN = {
	function(k) return { scale = 1.5 + k, text = "Coins" } end,
	function(k) return { dust = 20 + 25 * k, text = 20 + 25 * k .. " Dust" } end,
	function(k) return { relics = 15 + 5 * k, text = 15 + 5 * k .. " Relics" } end,
	function(k) return { souls = 1 + k, text = 1 + k .. (k > 0 and " Souls" or " Soul") } end,
	function(k) return { talisman = k >= 4 and 5 or k >= 2 and 4 or 3, text = "Jewel" } end,
	function(k) return { scale = 3 + 2 * k, text = "Coins" } end,
	function(k) return { potion = k % 2 == 0 and "chi" or "coins", seconds = 600, text = k % 2 == 0 and "x2 Chi" or "x2 Coins" } end,
	function(k) return { dust = 40 + 40 * k, text = 40 + 40 * k .. " Dust" } end,
	function(k) return { relics = 30 + 10 * k, text = 30 + 10 * k .. " Relics" } end,
}
local BIG = {
	{ pearls = 150, text = "150 Pearls" }, { talisman = 4, text = "Epic Talisman" }, { pearls = 300, text = "300 Pearls" }, { talisman = 5, text = "Legendary Talisman" }, { pearls = 800, text = "800 Pearls" },
}
function Live.Reward(tier)
	if tier > Live.Tiers then
		return tier % 5 == 0 and { pearls = 60, text = "60 Pearls" } or { souls = 2, text = "2 Souls" }
	elseif tier % 10 == 0 then
		return BIG[tier / 10]
	end
	return PATTERN[tier % 10](math.floor(tier / 10))
end

-- The Moon Pearls this save can still have without paying, place by place, for the page that shows them.
-- today: comes back every day (UTC).
function Live.Free(d, t)
	local day, list = math.floor(t / DAY), {}
	local function add(key, left, today)
		table.insert(list, { key = key, left = left, today = today })
	end
	local sum = 0
	if d.daily.last ~= day then
		local streak = d.daily.last == day - 1 and d.daily.streak or 0
		sum += Config.Daily[streak % #Config.Daily + 1].pearls
	end
	local f = Live.Festival(t)
	if f then
		local n, open = Live.Signed(d, f, t)
		sum += open and f.gifts[n + 1].pearls or 0
	end
	add("sign", sum, true)
	local function quests(quest, chests, claimed)
		local n = 0
		for _, q in ipairs(quest) do
			n += claimed[q.id] and 0 or q.pearls
		end
		for key, c in pairs(chests) do
			n += claimed[key] and 0 or c.pearls
		end
		return n
	end
	local chests = {}
	for i, c in ipairs(Config.Activity) do
		chests["c" .. i] = c
	end
	add("daily", quests(Config.Today(day), chests, d.quests.day == day and d.quests.dailyClaimed or {}), true)
	local road, rest = Config.Road, Config.Gate.rest
	add("road", math.max(0, road.perDay - (d.road.day == day and d.road.paid or 0)) * road.pearls, true)
	add("rest", math.max(0, rest.perDay - (d.rest.day == day and d.rest.n or 0)) * rest.pearls, true)
	add("weekly", quests(Config.Quests.weekly, { all = Config.QuestChest.weekly }, d.quests.week == Live.Week(t) and d.quests.weeklyClaimed or {}))
	local n = Month.Now(t)
	local m = d.month.n == n and d.month or { got = {}, open = false }
	sum = m.open and 0 or Month.Prize.pearls
	for _, task in ipairs(Month.Tasks(n)) do
		sum += m.got[task.id] and 0 or Month.Task.pearls
	end
	add("month", sum)
	sum = 0
	for tier = (d.season.n == Live.Season(t).n and d.season.got or 0) + 1, Live.Tiers do
		sum += Live.Reward(tier).pearls or 0
	end
	add("season", sum)
	add("rank", Config.RankPearls.pearls)
	sum = 0
	for stage = d.bestStage + 1, #Config.Stages do
		sum += Config.Gate.island + (stage % 3 == 0 and Config.Gate.lord or 0)
	end
	add("islands", sum)
	sum = 0
	for i = d.goal + 1, #Trials.Goals do
		sum += Trials.Goals[i].pearls or 0
	end
	add("goals", sum)
	return list
end

-- Which step a number of points stands on, and how far into the next one.
function Live.TierOf(points)
	local tier = 0
	while points >= Live.Need(tier + 1) and tier < 5000 do
		tier += 1
		points -= Live.Need(tier)
	end
	return tier, points, Live.Need(tier + 1)
end

return Live
