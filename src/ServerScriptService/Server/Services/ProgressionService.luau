-- ServerScriptService.Server.Services.ProgressionService (ModuleScript)
-- The +1 loop: every second each player gains Chi = 1 x multiplier stack (and the same XP).
-- Also levels, rebirth, training-ground detection, potions, surges and offline training.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local ProgressionService = {}

local S
local TeleportService = game:GetService("TeleportService")
local trainOf = {} -- [player] = training index currently stood in, "rest" in the Quiet Garden
local zones = {}
local garden

function ProgressionService.Init(services)
	S = services
end

local function collectZones()
	local map = workspace:FindFirstChild("Map")
	local folder = map and map:FindFirstChild("Training")
	local rest = map and map:FindFirstChild("Garden") and map.Garden:FindFirstChild("Zone")
	garden = rest and { pos = rest.Position, radius = rest.Size.X / 2 }
	if not folder then
		return
	end
	for index, def in ipairs(Config.Training) do
		local station = folder:FindFirstChild(def.id)
		local zone = station and station:FindFirstChild("Zone")
		if zone then
			table.insert(zones, { index = index, pos = zone.Position, radius = zone.Size.X / 2 })
		end
	end
end

-- one more circle that trains like the training stone `index` (the one on the training isle)
function ProgressionService.AddZone(zone, index)
	table.insert(zones, { index = index, pos = zone.Position, radius = zone.Size.X / 2 })
end

local function findZone(player)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end
	local pos = hrp.Position
	if garden and Vector2.new(pos.X - garden.pos.X, pos.Z - garden.pos.Z).Magnitude <= garden.radius and math.abs(pos.Y - garden.pos.Y) < 14 then
		return "rest"
	end
	for _, z in ipairs(zones) do
		local d = pos - z.pos
		if Vector2.new(d.X, d.Z).Magnitude <= z.radius and math.abs(d.Y) < 14 then
			return z.index
		end
	end
	return nil
end

function ProgressionService.GetTraining(player)
	return trainOf[player]
end

function ProgressionService.GetBreakdown(player, data)
	local mult = 1
	local index = trainOf[player]
	if index == "rest" then
		-- the Quiet Garden trains like the best ground you may use, without a hand raised
		for i, t in ipairs(Config.Training) do
			index = data.rebirths >= t.rebirths and i or index
		end
	end
	local def = index and Config.Training[index]
	if def and data.rebirths >= def.rebirths then
		mult = def.mult
	end
	local b = Formulas.breakdown(data, mult)
	b.friends = S.Friend.Mult(player)
	b.total *= b.friends * S.Abuse.Factor("chi")
	b.trainIndex = index
	return b
end

function ProgressionService.AddChi(player, data, amount)
	if amount ~= amount or amount <= 0 then
		return
	end
	data.chi = math.min(1e300, data.chi + amount)
	data.xp = math.min(1e300, data.xp + amount)
	data.stats.chiEarned = math.min(1e300, data.stats.chiEarned + amount)
	local need = Formulas.xpNeeded(data.level)
	local gained = 0
	while data.xp >= need and gained < 3000 do
		data.xp -= need
		data.level += 1
		gained += 1
		need = Formulas.xpNeeded(data.level)
	end
	if gained > 0 then
		data.stats.bestLevel = math.max(data.stats.bestLevel, data.level)
		S.Sync.Fx(player, "LevelUp", data.level)
	end
end

function ProgressionService.TryRebirth(player)
	local data = S.Data.Get(player)
	local req = Formulas.rebirthLevel(data.rebirths)
	if data.level < req then
		return false, "Reach level " .. req .. " to rebirth"
	end
	data.rebirths += 1
	data.chi = 0
	data.xp = 0
	data.level = 1
	data.stats.rebirths += 1
	S.Reward.AddProgress(player, "rebirth", 1)
	S.Sync.Fx(player, "Rebirth", data.rebirths)
	S.Sync.MarkDirty(player)
	return true
end

function ProgressionService.ClaimSurge(player, index)
	local data = S.Data.Get(player)
	local def = Config.Surges[index or 0]
	if not def then
		return false, "Invalid surge"
	end
	local now = os.time()
	if (data.surges[index] or 0) > now then
		return false, "Surge is recharging"
	end
	data.surges[index] = now + def.cooldown
	local amount = Formulas.breakdown(data, 1).total * def.seconds
	ProgressionService.AddChi(player, data, amount)
	S.Sync.Fx(player, "Surge", index, amount)
	S.Sync.MarkDirty(player)
	return true
end

local function tickPlayer(player)
	local data = S.Data.Get(player)
	local session = S.Session[player]
	if not data or not session then
		return
	end
	local previous = trainOf[player]
	local current = findZone(player)
	trainOf[player] = current
	if current ~= previous then
		player:SetAttribute("Training", current == "rest" and 0 or current or 0)
		player:SetAttribute("Resting", current == "rest" or nil)
		if current and current ~= "rest" then
			local def = Config.Training[current]
			if data.rebirths < def.rebirths then
				S.Sync.Toast(player, def.name .. " needs " .. def.rebirths .. " rebirths", "bad")
			end
		end
	end

	local b = ProgressionService.GetBreakdown(player, data)
	ProgressionService.AddChi(player, data, b.total)
	if current == "rest" then
		S.Gate.Rest(player, data)
	end
	local potionEnded = false
	for key, remaining in pairs(data.potions) do
		if remaining > 0 then
			data.potions[key] = math.max(0, remaining - 1)
			potionEnded = potionEnded or data.potions[key] == 0
		end
	end
	data.stats.playtime += 1
	session.playtime += 1
	S.Reward.AddProgress(player, "playtime", 1)
	if data.autoRebirth and data.level >= Formulas.rebirthLevel(data.rebirths) and not S.Stage.InRun(player) and not S.Duel.Busy(player) then
		ProgressionService.TryRebirth(player)
		b = ProgressionService.GetBreakdown(player, data)
	end
	if potionEnded then
		S.Loot.Changed(player) -- what it gave is gone
	end
	S.Sync.Fx(player, "Gain", b.total)
	S.Sync.SendStats(player, data, b)
end

-- Offline training --------------------------------------------------------------------------------
function ProgressionService.ComputeOffline(data)
	local cfg = Config.Offline
	local last = data.lastSeen or 0
	data.lastSeen = os.time()
	if last <= 0 then
		return
	end
	local away = os.time() - last
	if away < cfg.minSeconds then
		return
	end
	-- Long Rest from the store: a whole day, at full strength
	local long = Formulas.perk(data, "rest")
	local most, share = long and cfg.longSeconds or cfg.maxSeconds, long and 1 or cfg.efficiency
	away = math.min(away, most)
	local b = Formulas.breakdown(data, 1)
	data.offline.seconds = math.min(most, (data.offline.seconds or 0) + away)
	data.offline.amount = (data.offline.amount or 0) + b.total / b.potion * share * away
end

function ProgressionService.ClaimOffline(player)
	local data = S.Data.Get(player)
	local amount = data.offline.amount or 0
	if amount <= 0 then
		return false, "Nothing to claim"
	end
	data.offline = { seconds = 0, amount = 0 }
	ProgressionService.AddChi(player, data, amount)
	S.Sync.Fx(player, "Surge", 0, amount)
	S.Sync.MarkDirty(player)
	return true
end

-- Roblox sends idle players home after twenty minutes. Whoever rests in the garden may come straight back in instead.
local again = {}
function ProgressionService.Rejoin(player)
	if trainOf[player] ~= "rest" or RunService:IsStudio() or (again[player] or -1e9) > os.clock() - 60 then
		return false
	end
	again[player] = os.clock()
	local ok = pcall(function()
		local options = Instance.new("TeleportOptions")
		options:SetTeleportData({ rest = true })
		TeleportService:TeleportAsync(game.PlaceId, { player }, options)
	end)
	return ok
end
-- Came back from such a trip: set down in the garden again.
function ProgressionService.OnProfileLoaded(player)
	local ok, join = pcall(player.GetJoinData, player)
	if ok and type(join) == "table" and type(join.TeleportData) == "table" and join.TeleportData.rest == true and join.SourcePlaceId == game.PlaceId then
		task.delay(2, function()
			if player.Parent then
				S.Stage.ToRest(player)
			end
		end)
	end
end

function ProgressionService.Start()
	collectZones()
	Players.PlayerRemoving:Connect(function(player)
		trainOf[player], again[player] = nil, nil
	end)
	task.spawn(function()
		while true do
			local started = os.clock()
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(tickPlayer, player)
				if not ok then
					warn("[Progression] tick error:", err)
				end
			end
			task.wait(math.max(0.05, 1 - (os.clock() - started)))
		end
	end)
end

return ProgressionService
