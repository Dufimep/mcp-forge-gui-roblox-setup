-- ServerScriptService.Server.Services.RewardService (ModuleScript)
-- Quests, codes, daily streak, timed gifts and titles.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Live = require(ReplicatedStorage.Shared.Live)
local Month = require(ReplicatedStorage.Shared.Month)
local Potions = require(ReplicatedStorage.Shared.Potions)

local RewardService = {}
local S
local rng = Random.new()

function RewardService.Init(services)
	S = services
end

local function day()
	return math.floor(os.time() / 86400)
end

local function week()
	return math.floor((os.time() / 86400 + 3) / 7)
end

-- Quests reset on a new UTC day / week.
local function rollQuests(data)
	local q = data.quests
	if q.day ~= day() then
		q.day = day()
		q.daily = {}
		q.dailyClaimed = {}
	end
	if q.week ~= week() then
		q.week = week()
		q.weekly = {}
		q.weeklyClaimed = {}
	end
	local n = Month.Now(os.time())
	if data.month.n ~= n then
		data.month = { n = n, p = {}, got = {}, open = false }
	end
end

function RewardService.AddProgress(player, id, amount)
	local data = S.Data.Get(player)
	if not data then
		return
	end
	rollQuests(data)
	local q = data.quests
	q.daily[id] = (q.daily[id] or 0) + amount
	q.weekly[id] = (q.weekly[id] or 0) + amount
	data.month.p[id] = (data.month.p[id] or 0) + amount
	S.Live.Deed(player, id, amount)
end

-- Gives any reward table: coins (scaled), relics, potion, scroll, summon; Seals and Moon Pearls may come on top of any of them.
local function grant(player, def)
	local data = S.Data.Get(player)
	if def.coins then
		local amount = Formulas.scaledCoins(def, data.bestStage)
		data.coins += amount
		data.stats.coinsEarned += amount
		return "+" .. Format.num(amount) .. " Coins"
	elseif def.scale then
		local amount = math.max(25, Formulas.scaledCoins(def, math.max(1, data.bestStage)))
		data.coins += amount
		data.stats.coinsEarned += amount
		return "+" .. Format.num(amount) .. " Coins"
	elseif def.relics then
		data.relics += def.relics
		return "+" .. def.relics .. " Relics"
	elseif def.souls then
		data.souls += def.souls
		return "+" .. def.souls .. (def.souls == 1 and " Soul" or " Souls")
	elseif def.dust then
		data.dust += def.dust
		return "+" .. def.dust .. " Dust"
	elseif def.potion then
		data.potions[def.potion] += def.seconds
		return "x2 " .. (def.potion == "chi" and "Chi " or "Coins ") .. Format.time(def.seconds)
	elseif def.flask then
		return "+" .. def.count .. " " .. S.Forge.Flask(player, def.flask, def.count)
	elseif def.scroll then
		task.delay(def.delay or 0, S.Shop.HatchFree, player, def.scroll, def.count)
		return def.count .. "x " .. Config.ScrollById[def.scroll].name
	elseif def.summon then
		S.Shop.AddSummon(data, def.summon)
		return Config.Summons[def.summon].name
	end
	return ""
end
-- A potion by chance; returns its key.
function RewardService.Flask(player)
	local key = Potions.List[rng:NextInteger(1, #Potions.List)].key
	S.Forge.Flask(player, key, 1)
	return key
end

function RewardService.Grant(player, def)
	local text = grant(player, def)
	local function more(words)
		text = (text ~= "" and text .. "  " or "") .. words
	end
	if def.flasks then
		local got = {}
		for _ = 1, def.flasks do
			local name = Potions.ById[RewardService.Flask(player)].name
			got[name] = (got[name] or 0) + 1
		end
		for name, n in pairs(got) do
			more("+" .. n .. " " .. name)
		end
	end
	if def.ores then
		local id = "o" .. math.clamp(S.Data.Get(player).bestStage, 1, #Config.Stages)
		S.Forge.Give(player, id, def.ores)
		more("+" .. def.ores .. " " .. Forge.MatById[id].name)
	end
	if def.seals then
		S.Data.Get(player).seals += def.seals
		text = (text ~= "" and text .. "  " or "") .. "+" .. def.seals .. (def.seals == 1 and " Spirit Seal" or " Spirit Seals")
	end
	if def.pearls then
		S.Gate.Give(S.Data.Get(player), def.pearls)
		text = (text ~= "" and text .. "  " or "") .. "+" .. def.pearls .. " Moon Pearls"
	end
	return text
end

-- The quest of the month: a task, or ("open") the treasure once enough of them are done.
local function claimMonth(player, data, id)
	local m = data.month
	local def = Month.Of(m.n)
	if id == "open" then
		if m.open then
			return false, "Already yours"
		elseif Month.Count(data, m.n) < Month.Need then
			return false, "Finish any " .. Month.Need .. " of the tasks first"
		end
		m.open = true
		local text = RewardService.Grant(player, { seals = Month.Prize.seals, pearls = Month.Prize.pearls })
		if data.gear.own[def.id] then
			data.dust += Month.Prize.again
			text = "+" .. Month.Prize.again .. " Dust  " .. text
		else
			data.gear.own[def.id] = 0
			data.gear.q[def.id] = Month.Grade
			if data.gear[def.slot] == "" then
				data.gear[def.slot] = def.id
			end
		end
		data.honors[def.id] = true
		S.Loot.Changed(player)
		S.Sync.Fx(player, "MonthPrize", def.index, text)
		task.spawn(S.Data.SaveNow, player)
		S.Sync.MarkDirty(player)
		return true
	end
	for _, t in ipairs(Month.Tasks(m.n)) do
		if t.id == id then
			if m.got[id] then
				return false, "Already claimed"
			elseif not Month.Done(data, t) then
				return false, "Not finished yet"
			end
			m.got[id] = true
			S.Sync.Fx(player, "Reward", RewardService.Grant(player, Month.Task))
			S.Sync.MarkDirty(player)
			return true
		end
	end
	return false
end

-- An island more on the road: every so many of them a traveller leaves a chest.
function RewardService.Road(player)
	local data = S.Data.Get(player)
	local r, c = data.road, Config.Road
	r.n += 1
	if r.n < c.every then
		return
	end
	r.n = 0
	if r.day ~= day() then
		r.day, r.paid = day(), 0
	end
	r.paid += 1
	S.Sync.Fx(player, "RoadChest", RewardService.Grant(player, { flasks = c.flasks, ores = c.ores, pearls = r.paid <= c.perDay and c.pearls or nil }))
end

function RewardService.ClaimQuest(player, kind, id)
	local data = S.Data.Get(player)
	if kind == "monthly" then
		rollQuests(data)
		return claimMonth(player, data, id)
	end
	local list = kind == "daily" and Config.Today(day()) or Config.Quests[kind]
	if not list then
		return false
	end
	rollQuests(data)
	local progress = kind == "daily" and data.quests.daily or data.quests.weekly
	local claimed = kind == "daily" and data.quests.dailyClaimed or data.quests.weeklyClaimed
	if id == "all" and kind == "daily" then
		-- every chest the bar has reached and that is still shut
		local sum = {}
		for i = 1, Config.Active(day(), claimed) do
			if not claimed["c" .. i] then
				claimed["c" .. i] = true
				for k, n in pairs(Config.Activity[i]) do
					sum[k] = (sum[k] or 0) + n
				end
			end
		end
		if not next(sum) then
			return false, claimed["c" .. #Config.Activity] and "Already opened" or "Claim another quest first"
		end
		S.Sync.Fx(player, "Reward", RewardService.Grant(player, sum))
		S.Sync.MarkDirty(player)
		return true
	elseif id == "all" then
		if claimed.all then
			return false, "Already opened"
		end
		for _, q in ipairs(list) do
			if not claimed[q.id] then
				return false, "Claim the others first"
			end
		end
		claimed.all = true
		S.Sync.Fx(player, "Reward", RewardService.Grant(player, Config.QuestChest[kind]))
		S.Sync.MarkDirty(player)
		return true
	end
	for _, q in ipairs(list) do
		if q.id == id then
			if claimed[id] then
				return false, "Already claimed"
			end
			if (progress[id] or 0) < q.goal * (q.unit or 1) then
				return false, "Not finished yet"
			end
			claimed[id] = true
			local text = RewardService.Grant(player, q)
			S.Live.Deed(player, kind, 1)
			S.Sync.Fx(player, "Reward", text)
			S.Sync.MarkDirty(player)
			return true
		end
	end
	return false
end

function RewardService.RedeemCode(player, code)
	local data = S.Data.Get(player)
	if type(code) ~= "string" or #code > 40 then
		return false, "Invalid code"
	end
	code = string.upper((string.gsub(code, "%s", "")))
	local def = Config.Codes[code]
	if not def or def.off then
		return false, "That code doesn't exist"
	end
	if data.codes[code] then
		return false, "Already redeemed"
	end
	data.codes[code] = true
	RewardService.Grant(player, def)
	S.Sync.Fx(player, "Reward", def.text)
	S.Sync.MarkDirty(player)
	return true, def.text
end

-- One tap signs in everywhere: the seven days in a row, the festival, the newcomer's days.
function RewardService.ClaimDaily(player)
	local data = S.Data.Get(player)
	local now, today = os.time(), day()
	if not Live.CanSign(data, now) then
		return false, "Come back tomorrow"
	end
	local gift = {}
	if data.daily.last ~= today then
		if data.daily.last ~= today - 1 then
			data.daily.streak = 0
		end
		local index = data.daily.streak % #Config.Daily + 1
		data.daily.streak += 1
		data.daily.last = today
		gift = table.clone(Config.Daily[index])
	end
	local f = Live.Festival(now)
	if f then
		local n, open = Live.Signed(data, f, now)
		if open then
			data.fest = { id = f.id, n = n + 1, day = today }
			for k, v in pairs(f.gifts[n + 1]) do
				gift[k] = (gift[k] or 0) + v
			end
		end
	end
	local new = data.newcomer
	if new.n < Config.Newcomer.days and new.day ~= today then
		new.n += 1
		new.day = today
	end
	local text = RewardService.Grant(player, gift)
	S.Sync.Fx(player, "Reward", text ~= "" and text or "Day " .. new.n .. " of " .. Config.Newcomer.days)
	S.Sync.MarkDirty(player)
	return true
end

-- The newcomer's guardian, chosen once.
function RewardService.ChooseGuardian(player, id)
	local data = S.Data.Get(player)
	local new = data.newcomer
	if not table.find(Config.Newcomer.guardians, id) then
		return false
	elseif new.got ~= "" then
		return false, "Already yours"
	elseif new.n < Config.Newcomer.days then
		return false, "Sign in on more days first"
	elseif S.Duel.Busy(player) or S.Stage.InRun(player) then
		return false, "Return to the hub first"
	end
	new.got = id
	S.Gate.Contract(player, data, id)
	S.Sync.MarkDirty(player)
	task.spawn(S.Data.SaveNow, player)
	return true
end

-- Gifts: server rolls, client plays the reel on the returned index.
function RewardService.ClaimGift(player, index)
	local session = S.Session[player]
	local def = Config.Gifts[index or 0]
	if not def or not session then
		return false
	end
	local now = os.time()
	if now < session.gifts[index] then
		return false, "Ready in " .. Format.time(session.gifts[index] - now)
	end
	session.gifts[index] = now + def.seconds
	local total = 0
	for _, r in ipairs(def.rolls) do
		total += r.w
	end
	local pick, r = 1, rng:NextNumber() * total
	for i, roll in ipairs(def.rolls) do
		r -= roll.w
		if r <= 0 then
			pick = i
			break
		end
	end
	local reward = table.clone(def.rolls[pick])
	reward.delay = 4.2 -- scrolls open after the reel stops
	local text = RewardService.Grant(player, reward)
	S.Sync.Fx(player, "GiftReel", index, pick, text)
	S.Sync.MarkDirty(player)
	return true
end

-- The next goal on the long road.
function RewardService.ClaimGoal(player)
	local data = S.Data.Get(player)
	local goal = Config.Goal(data.goal + 1)
	if Formulas.progress(data, goal.need[1]) < goal.need[2] then
		return false, "Not finished yet"
	end
	data.goal += 1
	local text
	if goal.talisman then
		local item = S.Loot.Drop(player, Formulas.lootPower(data), nil, 0.5, goal.talisman)
		text = "A " .. require(ReplicatedStorage.Shared.Talismans).Order[item.r] .. " jewel"
	else
		text = RewardService.Grant(player, goal)
	end
	S.Sync.Fx(player, "Reward", text)
	S.Sync.MarkDirty(player)
	return true
end

function RewardService.EquipTitle(player, id)
	local data = S.Data.Get(player)
	if id ~= "auto" and id ~= "none" then
		local t = Config.TitleById[id]
		if not t or not Formulas.hasTitle(data, t) then
			return false, "Title is locked"
		end
	end
	data.title = id
	S.Sync.MarkDirty(player)
	return true
end

function RewardService.OnProfileLoaded(_, data)
	if data.stats.playtime == 0 then
		-- brand new player: bigger surges warm up first
		for i, s in ipairs(Config.Surges) do
			data.surges[i] = s.first > 0 and os.time() + s.first or 0
		end
	end
	rollQuests(data)
end

return RewardService
