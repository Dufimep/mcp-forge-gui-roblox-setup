-- ServerScriptService.Server.Services.UltService (ModuleScript)
-- Ultimates. The server owns the charge bar, spends it, freezes the fight during the cast, keeps the
-- caster safe, and deals the damage on the timeline in Config.Ults. Clients only ask with "R".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Moves = require(ReplicatedStorage.Shared.Moves)

local UltService = {}
local S, Hit
local U = Config.Ult
local meter = {} -- [player] = 0..max, kept for the session
local casting = {} -- [player] = os.clock when the cast ends
local beasts = {} -- [player] = os.clock when Beast Mode ends

function UltService.Init(services)
	S = services
	Hit = services.Hit
end

local function publish(player)
	local v = math.floor((meter[player] or 0) * 2) / 2
	if player:GetAttribute("Ult") ~= v then
		player:SetAttribute("Ult", v)
	end
end

function UltService.IsCasting(player)
	local t = casting[player]
	return t ~= nil and os.clock() < t
end

function UltService.Add(player, amount)
	if amount <= 0 or UltService.IsCasting(player) or UltService.InBeast(player) then
		return
	end
	local data = S.Data.Get(player)
	if data then
		amount *= 1 + Formulas.passive(data, "spirit")
		if not S.Duel.Busy(player) then
			amount *= (1 + S.Loot.Mods(player).spirit) * S.Abuse.Factor("spirit")
		end
	end
	local before = meter[player] or 0
	local now = math.min(U.max, before + amount)
	meter[player] = now
	publish(player)
	if now >= U.max and before < U.max then
		S.Sync.Fx(player, "UltReady")
	elseif data then
		local half = S.Over.Cost(player, data)
		if now >= half and before < half then
			S.Sync.Fx(player, "UltHalf")
		end
	end
end

-- Duels lend everybody the same bar and give yours back afterwards.
function UltService.Get(player)
	return meter[player] or 0
end
function UltService.Set(player, amount)
	meter[player] = math.clamp(amount, 0, U.max)
	publish(player)
end

function UltService.Fill(player)
	meter[player] = nil
	UltService.Add(player, U.max)
end

-- Beast Mode: F at a full bar. You become the bonded beast; your keys become its moves.
function UltService.InBeast(player)
	local t = beasts[player]
	return t ~= nil and os.clock() < t
end

function UltService.EndBeast(player)
	if beasts[player] then
		beasts[player] = nil
		player:SetAttribute("BeastUntil", nil)
		S.Stage.Refresh(player)
	end
end

function UltService.BeastMode(player, forced)
	local data = S.Data.Get(player)
	local hrp = S.Stage.RootOf(player)
	local session = S.Session[player]
	if not data or not hrp or not session or hrp.Anchored or UltService.IsCasting(player) or UltService.InBeast(player) then
		return false
	end
	local free = forced or session.freeUlt
	if (meter[player] or 0) < U.max and not free then
		return false
	end
	local def = Config.BeastById[data.beast]
	if not def then
		S.Sync.Toast(player, "Bond with a Spirit Beast first (Beasts menu)", "bad")
		return false
	end
	local seconds = Config.BeastMode.seconds + Formulas.passive(data, "beast")
	if not forced then
		meter[player] = session.freeUlt and U.max or 0
		publish(player)
	end
	local ends = os.clock() + seconds
	beasts[player] = ends
	player:SetAttribute("BeastUntil", workspace:GetServerTimeNow() + seconds)
	S.Stage.Safe(player, 1.2)
	S.Titan.Safe(player, 1.2)
	S.Duel.Safe(player, 1.2)
	S.Stage.Refresh(player)
	S.Sync.FxAllNear(hrp.Position, 360, "BeastMode", player.UserId, def.id, seconds)
	-- the transformation itself shoves everything back
	task.delay(0.75, function()
		pcall(function()
			local root = S.Stage.RootOf(player)
			if root then
				Hit.Hit(player, { r = 22, knock = 14, launch = 7, stun = 0.6 }, { origin = root.Position, dir = root.CFrame.LookVector, center = root.Position }, math.max(1, data.chi), "Beast", { share = 0.3 })
			end
		end)
	end)
	task.delay(seconds, function()
		if beasts[player] == ends then
			UltService.EndBeast(player)
		end
	end)
	return true
end

local function resolve(player, ult, h, cast)
	Hit.Hit(player, { r = h.r or ult.radius, line = h.line, w = h.w, pull = h.pull, knock = h.knock, launch = h.launch }, cast, cast.base * h.share, "R", { share = h.share })
end

function UltService.Cast(player, dir)
	if UltService.IsCasting(player) then
		return false
	end
	local data = S.Data.Get(player)
	local hrp = S.Stage.RootOf(player)
	if not data or not hrp or hrp.Anchored then
		return false
	end
	local session = S.Session[player]
	local free = session and session.freeUlt
	-- out of time (Time Over) the ultimate is the greater one: it takes all that is left of that time, and costs nothing more
	local over = S.Over.Is(player)
	local cost = over and 0 or S.Over.Cost(player, data)
	if (meter[player] or 0) < cost and not free then
		return false
	end
	local def = Config.Guardians[Config.GuardianIndex[data.guardian] or 1]
	-- from the fourth form on, the ultimate answers itself once more, unless it has an end of its own
	local stage = player:GetAttribute("GuardianStage") or 1
	def = Config.Form(def, stage)
	local ult = Config.UltOf(def.id, stage, over)
	local encore = ult.solo and 0 or Moves.Encore(stage)
	local length = U.intro + ult.time + (encore > 0 and Moves.EncoreTime or 0)
	casting[player] = os.clock() + length
	meter[player] = free and U.max or math.max((meter[player] or 0) - cost, not S.Duel.Busy(player) and S.Loot.Soul(player, "unsealed") and 30 or 0)
	publish(player)
	if over then
		S.Over.Spend(player)
	end

	local y = Hit.Floor(player.Character, hrp.Position)
	local origin = Vector3.new(hrp.Position.X, y, hrp.Position.Z)
	local cast = {
		origin = origin, dir = dir, center = origin + dir * ult.reach,
		base = math.max(1, data.chi) * Formulas.ultFactor(def) * (ult.k or 1) * (1 + Formulas.passive(data, "ult")) * Hit.Boost(player),
	}
	-- the fight holds its breath while the ultimate plays
	S.Stage.Freeze(player, length)
	S.Stage.Safe(player, length + 0.5)
	S.Titan.Safe(player, length + 0.5)
	S.Duel.Freeze(player, length)
	S.Duel.Big(player, length + 0.6)
	S.Duel.Safe(player, length + 0.5)
	S.Sync.Fx(player, "Ult", player.UserId, def.id, origin, dir, stage, over or nil)
	S.Sync.FxNear(hrp.Position, 320, player, "Ult", player.UserId, def.id, origin, dir, stage, over or nil)
	local hits = ult.hits
	if encore > 0 then
		hits = table.clone(hits)
		table.insert(hits, { t = ult.time + Moves.EncoreAt, share = encore, r = ult.radius * 1.2, launch = 10, knock = 8 })
	end
	for _, h in ipairs(hits) do
		task.delay(U.intro + h.t, function()
			local ok, err = pcall(resolve, player, ult, h, cast)
			if not ok then
				warn("[Ult] hit error:", err)
			end
		end)
	end
	return true
end

function UltService.Start()
	Players.PlayerAdded:Connect(publish)
	for _, p in ipairs(Players:GetPlayers()) do
		publish(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		meter[player] = nil
		casting[player] = nil
		beasts[player] = nil
	end)
end

return UltService
