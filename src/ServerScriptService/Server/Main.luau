-- ServerScriptService.Server.Main (Script)
-- Server bootstrap: wires the services together and routes client requests.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Services = script.Parent:WaitForChild("Services")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Config = require(ReplicatedStorage.Shared.Config)

local S = {
	Data = require(Services.DataService),
	Sync = require(Services.SyncService),
	Progression = require(Services.ProgressionService),
	Shop = require(Services.ShopService),
	Kit = require(Services.BossKit),
	Loot = require(Services.LootService),
	Forge = require(Services.ForgeService),
	Stage = require(Services.StageService),
	Hit = require(Services.HitKit),
	Tech = require(Services.TechniqueService),
	Summon = require(Services.SummonService),
	Ult = require(Services.UltService),
	Wrath = require(Services.WrathService),
	Over = require(Services.OverService),
	Admin = require(Services.AdminService),
	Combat = require(Services.CombatService),
	Titan = require(Services.TitanService),
	Party = require(Services.PartyService),
	Duel = require(Services.DuelService),
	Reward = require(Services.RewardService),
	Live = require(Services.LiveService),
	Abuse = require(Services.AbuseService),
	Trade = require(Services.TradeService),
	Gate = require(Services.GateService),
	Store = require(Services.StoreService),
	Friend = require(Services.FriendService),
	Guide = require(Services.GuideService),
	Leaderboard = require(Services.LeaderboardService),
	Session = {}, -- [player] = { joined, playtime, gifts } (not saved)
}
local ORDER = { "Data", "Sync", "Abuse", "Progression", "Shop", "Kit", "Loot", "Forge", "Stage", "Hit", "Tech", "Summon", "Ult", "Wrath", "Over", "Admin", "Combat", "Titan", "Party", "Duel", "Reward", "Live", "Gate", "Store", "Friend", "Guide", "Trade", "Leaderboard" }

for _, name in ipairs(ORDER) do
	if S[name].Init then
		S[name].Init(S)
	end
end

S.Data.Loaded:Connect(function(player)
	-- read the live profile: BindableEvents hand over copies of tables
	local data = S.Data.Get(player)
	if not data then
		return
	end
	local now = os.time()
	local gifts = {}
	for i, g in ipairs(Config.Gifts) do
		gifts[i] = now + g.seconds
	end
	S.Session[player] = { joined = now, playtime = 0, gifts = gifts }
	S.Admin.Crown(player, data)
	S.Sync.CreateLeaderstats(player)
	S.Reward.OnProfileLoaded(player, data)
	S.Live.OnProfileLoaded(player, data)
	S.Forge.OnProfileLoaded(player, data)
	S.Store.OnProfileLoaded(player)
	S.Friend.OnProfileLoaded(player, data)
	S.Guide.OnProfileLoaded(player, data)
	S.Progression.ComputeOffline(data)
	S.Progression.OnProfileLoaded(player)
	S.Stage.OnProfileLoaded(player)
	player.CharacterAdded:Connect(function()
		if S.Titan.IsFighter(player) then
			S.Titan.Leave(player)
		end
		S.Duel.Died(player)
	end)
	S.Sync.SendFull(player)
	if S.Data.IsSessionOnly(player) then
		S.Sync.Toast(player, "Saving is off here: publish the game and enable API access to save", "info")
	end
end)

Players.PlayerRemoving:Connect(function(player)
	task.defer(function()
		S.Session[player] = nil
	end)
end)

-- Request routing -----------------------------------------------------------------------------------
local BOOL = { showSummons = true, showBeast = true, showGuardian = true, damageNumbers = true, lowVfx = true, ultCam = true, duelAsk = true, partyAsk = true, tradeAsk = true, autoGfx = true, showGear = true, partyOpen = true }
local SLIDER = { music = true, sfx = true, btnSize = true }

local handlers = {
	Ready = function(p) S.Sync.SendFull(p) return true end,
	BuyGuardian = function(p, id) return S.Shop.BuyGuardian(p, id) end,
	EquipGuardian = function(p, id) return S.Shop.EquipGuardian(p, id) end,
	UnequipGuardian = function(p) return S.Shop.UnequipGuardian(p) end,
	Awaken = function(p, id) return S.Shop.Awaken(p, id) end,
	SetForm = function(p, id, stage) return S.Shop.SetForm(p, id, stage) end,
	Upgrade = function(p, id) return S.Shop.Upgrade(p, id) end,
	BuyBeast = function(p, id) return S.Shop.BuyBeast(p, id) end,
	EquipBeast = function(p, id) return S.Shop.EquipBeast(p, id) end,
	Hatch = function(p, scroll, count) return S.Shop.Hatch(p, scroll, count) end,
	EquipSummon = function(p, key) return S.Shop.EquipSummon(p, key) end,
	EquipBest = function(p) return S.Shop.EquipBest(p) end,
	UnequipAll = function(p) return S.Shop.UnequipAll(p) end,
	DeleteSummon = function(p, key) return S.Shop.DeleteSummon(p, key) end,
	DeleteUnequipped = function(p) return S.Shop.DeleteUnequipped(p) end,
	GateDraw = function(p, id, n) return S.Gate.Draw(p, id, n) end,
	BuySeal = function(p) return S.Gate.BuySeal(p) end,
	PearlShop = function(p, key) return S.Gate.Shop(p, key) end,
	GateLog = function(p) return S.Gate.Log(p) end,
	BuyRobux = function(p, key) return S.Store.Buy(p, key) end,
	Rest = function(p) return S.Stage.ToRest(p) end,
	RestAgain = function(p) return S.Progression.Rejoin(p) end,
	Fuse = function(p, id) return S.Shop.Fuse(p, id) end,
	AutoDelete = function(p, id) return S.Shop.ToggleAutoDelete(p, id) end,
	LearnTech = function(p, id) return S.Tech.Learn(p, id) end,
	EquipTech = function(p, slot, id) return S.Tech.Equip(p, slot, id) end,
	RollEye = function(p) return S.Tech.RollEye(p) end,
	EquipEye = function(p, id) return S.Tech.EquipEye(p, id) end,
	BuyRelic = function(p, id) return S.Shop.BuyRelic(p, id) end,
	Rebirth = function(p)
		if S.Duel.Busy(p) then
			return false, "Finish your duel first"
		end
		return S.Progression.TryRebirth(p)
	end,
	AutoRebirth = function(p, on)
		S.Data.Get(p).autoRebirth = on == true
		S.Sync.MarkDirty(p)
		return true
	end,
	AutoJoin = function(p, on)
		S.Data.Get(p).autoJoin = on == true
		S.Sync.MarkDirty(p)
		return true
	end,
	Surge = function(p, i) return S.Progression.ClaimSurge(p, tonumber(i)) end,
	ClaimOffline = function(p) return S.Progression.ClaimOffline(p) end,
	ClaimQuest = function(p, kind, id) return S.Reward.ClaimQuest(p, kind, id) end,
	RedeemCode = function(p, code) return S.Reward.RedeemCode(p, code) end,
	ClaimDaily = function(p) return S.Reward.ClaimDaily(p) end,
	ChooseGuardian = function(p, id) return S.Reward.ChooseGuardian(p, id) end,
	ClaimGift = function(p, i) return S.Reward.ClaimGift(p, tonumber(i)) end,
	ClaimGoal = function(p) return S.Reward.ClaimGoal(p) end,
	Wear = function(p, key) return S.Loot.Wear(p, key) end,
	WearBest = function(p) return S.Loot.WearBest(p) end,
	TalismanUp = function(p, key) return S.Loot.Upgrade(p, key) end,
	Salvage = function(p, key) return S.Loot.Salvage(p, key) end,
	SalvageAll = function(p, upTo) return S.Loot.SalvageAll(p, upTo) end,
	ForgeCraft = function(p, id) return S.Forge.Craft(p, id) end,
	ForgeBegin = function(p, what, ores, heart) return S.Forge.Begin(p, what, ores, heart) end,
	ForgeFinish = function(p, scores) return S.Forge.Finish(p, scores) end,
	ForgeStop = function(p) return S.Forge.Stop(p) end,
	ForgeBreak = function(p, id) return S.Forge.Break(p, id) end,
	Brew = function(p, key) return S.Forge.Brew(p, key) end,
	Drink = function(p, key) return S.Forge.Drink(p, key) end,
	ForgeUp = function(p, id) return S.Forge.Up(p, id) end,
	ForgeWear = function(p, id) return S.Forge.Wear(p, id) end,
	ForgeRefine = function(p, realm) return S.Forge.Refine(p, realm) end,
	ForgeMelt = function(p, id) return S.Forge.Melt(p, id) end,
	ForgeSeal = function(p) return S.Forge.Seal(p) end,
	ClaimSeason = function(p) return S.Live.ClaimSeason(p) end,
	SetWorld = function(p, tier) return S.Live.SetWorld(p, tier) end,
	SeenNews = function(p) return S.Live.SeenNews(p) end,
	DuelTrial = function(p, id) return S.Duel.Trial(p, id) end,
	EquipTitle = function(p, id) return S.Reward.EquipTitle(p, id) end,
	Vote = function(p, id) return S.Titan.Vote(p, id) end,
	JoinTitan = function(p) return S.Titan.Join(p) end,
	LeaveTitan = function(p) return S.Titan.Leave(p) end,
	PartyInvite = function(p, userId) return S.Party.Invite(p, userId) end,
	PartyAnswer = function(p, userId, yes) return S.Party.Answer(p, userId, yes == true) end,
	PartyLeave = function(p) return S.Party.Leave(p) end,
	PartyKick = function(p, userId) return S.Party.Kick(p, userId) end,
	PartyFollow = function(p, userId) return S.Party.Follow(p, userId) end,
	DuelAsk = function(p, userId) return S.Duel.Ask(p, userId) end,
	DuelAnswer = function(p, userId, yes) return S.Duel.Answer(p, userId, yes == true) end,
	TradeAsk = function(p, userId) return S.Trade.Ask(p, userId) end,
	TradeAnswer = function(p, userId, yes) return S.Trade.Answer(p, userId, yes == true) end,
	TradePut = function(p, key, count) return S.Trade.Put(p, key, count) end,
	TradeReady = function(p, on, v) return S.Trade.Ready(p, on == true, v) end,
	TradeSeal = function(p, v) return S.Trade.Seal(p, v) end,
	TradeLeave = function(p) return S.Trade.Leave(p) end,
	DuelQueue = function(p, on) return S.Duel.Queue(p, on == true) end,
	DuelEcho = function(p, i) return S.Duel.Echo(p, i) end,
	DuelLeave = function(p) return S.Duel.Leave(p) end,
	DuelAgain = function(p) return S.Duel.Again(p) end,
	DuelWatch = function(p, i) return S.Duel.Watch(p, i) end,
	Travel = function(p, zone) return S.Stage.Travel(p, tonumber(zone)) end,
	KnockChoice = function(p, choice) return S.Stage.KnockChoice(p, choice) end,
	Admin = function(p, command, value, targetId) return S.Admin.Run(p, command, value, targetId) end,
	Tutorial = function(p, step) return S.Guide.Step(p, step) end,
	FilmSeen = function(p) return S.Guide.Film(p) end,
	Tip = function(p, id) return S.Guide.Tip(p, id) end,
	IsleStart = function(p) return S.Guide.Begin(p) end,
	IsleGo = function(p) return S.Guide.Go(p) end,
	IsleLeave = function(p) return S.Guide.Leave(p) end,
	FavAsked = function(p) return S.Friend.FavAsked(p) end,
	Setting = function(p, key, value)
		local d = S.Data.Get(p)
		if BOOL[key] and type(value) == "boolean" then
			d.settings[key] = value
		elseif SLIDER[key] and type(value) == "number" and value == value then
			d.settings[key] = math.clamp(value, 0, 1)
		else
			return false
		end
		S.Sync.MarkDirty(p)
		return true
	end,
}

local budgets = {}
local AWAY = { JoinTitan = true, DuelQueue = true, DuelWatch = true, DuelAnswer = true, Travel = true } -- what would tear a pupil off the training isle
Remotes.Request.OnServerInvoke = function(player, action, ...)
	local handler = type(action) == "string" and handlers[action]
	if not handler then
		return false, "Unknown action"
	end
	if not S.Data.Get(player) then
		return false, "Still loading your save..."
	end
	local now = os.clock()
	local budget = budgets[player]
	if not budget or now - budget.t > 1 then
		budget = { t = now, n = 0 }
		budgets[player] = budget
	end
	budget.n += 1
	if budget.n > 12 then
		return false, "Slow down!"
	end
	if AWAY[action] and S.Guide.On(player) then
		return false, "Finish the training first, or tap Skip"
	end
	local ok, a, b = pcall(handler, player, ...)
	if not ok then
		warn("[Request] " .. action .. " failed: " .. tostring(a))
		return false, "Something went wrong"
	end
	return a, b
end
Players.PlayerRemoving:Connect(function(player)
	budgets[player] = nil
end)

-- Studio-only test hook: a server-side BindableFunction clients can never reach.
if RunService:IsStudio() then
	local hook = Instance.new("BindableFunction")
	hook.Name = "StudioDebug"
	hook.OnInvoke = function(command, player, amount)
		local data = player and S.Data.Get(player)
		if not data then
			return "no profile"
		end
		if command == "coins" then
			data.coins += amount
		elseif command == "relics" then
			data.relics += amount
		elseif command == "chi" then
			S.Progression.AddChi(player, data, amount)
		elseif command == "rebirths" then
			data.rebirths += amount
		elseif command == "best" then
			data.bestStage = amount
		elseif command == "titan" then
			S.Titan.Debug(amount)
		elseif command == "souls" then
			data.souls += amount
		elseif command == "seals" then
			data.seals += amount
		elseif command == "pearls" then
			data.pearls += amount
		elseif command == "dust" then
			data.dust += amount
		elseif command == "mats" then
			for _, m in ipairs(require(ReplicatedStorage.Shared.Forge).Mats) do
				S.Forge.Give(player, m.id, amount)
			end
		elseif command == "loot" then
			S.Loot.Drop(player, amount or 5, nil, 0, amount and amount > 20 and 5 or nil)
		elseif command == "gifts" then
			for i in ipairs(S.Session[player].gifts) do
				S.Session[player].gifts[i] = os.time()
			end
		elseif command == "protect" then
			-- tests from here on can never reach the real save
			return S.Data.Protect(player)
		elseif command == "demote" then
			S.Admin.Revoke(player)
			S.Admin.Crown(player, data)
		elseif command == "ult" then
			S.Ult.Fill(player)
		elseif command == "dump" then
			return game:GetService("HttpService"):JSONEncode(data)
		end
		S.Sync.MarkDirty(player)
		return "ok"
	end
	hook.Parent = script.Parent
end

for _, name in ipairs(ORDER) do
	if name ~= "Data" and S[name].Start then
		S[name].Start()
	end
end
S.Data.Start()
