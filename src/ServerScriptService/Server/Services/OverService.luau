-- ServerScriptService.Server.Services.OverService (ModuleScript)
-- Time Over (X, at a full bar) and Second Chance: what a guardian that owns time can do for his bearer (Shared.Salvation, V.Over
-- and V.Undo). The server alone decides whether it may begin, how long it lasts, what it is worth, and what it gives back.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)

local OverService = {}
local S, Hit
local active = {} -- [player] = { def, id, stage, from, ends }
local undoAt = {} -- [player] = os.clock when Second Chance is there again

function OverService.Init(services)
	S = services
	Hit = services.Hit
end

local function now(player)
	local w = active[player]
	if not w then
		return nil
	end
	local data = S.Data.Get(player)
	if os.clock() >= w.ends or not data or data.guardian ~= w.id then
		OverService.End(player)
		return nil
	end
	return w
end
function OverService.Is(player)
	return now(player) ~= nil
end
function OverService.Damage(player)
	local w = now(player)
	return w and w.def.damage[w.stage] or 1
end
function OverService.Taken(player)
	local w = now(player)
	return w and w.def.taken or 1
end
function OverService.Speed(player)
	local w = now(player)
	return w and w.def.speed or 0
end
function OverService.Pace(player)
	local w = now(player)
	return w and w.def.pace or 1
end
-- What the ultimate costs this player right now: half a bar for whoever has the two halves, the whole bar for everybody else
function OverService.Cost(player, data)
	local def = Moves.Over(data.guardian)
	return def and not now(player) and def.half or Config.Ult.max
end

function OverService.End(player)
	if not active[player] then
		return
	end
	active[player] = nil
	player:SetAttribute("OverUntil", nil)
	S.Stage.Refresh(player)
end

-- A clean slate (a duel's rounds, coming back from one)
function OverService.Reset(player)
	OverService.End(player)
	undoAt[player] = nil
	player:SetAttribute("UndoAt", nil)
end

function OverService.Begin(player, forced)
	local data = S.Data.Get(player)
	local root = S.Stage.RootOf(player)
	local session = S.Session[player]
	local def = data and Moves.Over(data.guardian)
	if not def or not root or not session or root.Anchored or now(player) or S.Ult.IsCasting(player) or S.Ult.InBeast(player) then
		return false
	end
	local free = forced or session.freeUlt
	if S.Ult.Get(player) < Config.Ult.max and not free then
		return false
	end
	local stage = math.clamp(player:GetAttribute("GuardianStage") or 1, 1, #def.seconds)
	if stage < def.form then
		return false
	end
	local seconds = def.seconds[stage]
	S.Ult.Set(player, session.freeUlt and Config.Ult.max or 0)
	local w = { def = def, id = data.guardian, stage = stage, ends = os.clock() + seconds }
	active[player] = w
	player:SetAttribute("OverUntil", workspace:GetServerTimeNow() + seconds)
	S.Stage.Safe(player, 1.6)
	S.Titan.Safe(player, 1.6)
	S.Duel.Safe(player, 1.6)
	S.Stage.Refresh(player)
	S.Sync.FxAllNear(root.Position, 360, "Over", player.UserId, data.guardian, seconds, stage)
	-- the clock breaks, and whatever stands near is thrown back
	task.delay(1.15, function()
		pcall(function()
			local at = S.Stage.RootOf(player)
			if at and active[player] == w then
				Hit.Hit(player, { r = def.burst, knock = 12, launch = 6, stun = 1 }, { origin = at.Position, dir = at.CFrame.LookVector, center = at.Position }, math.max(1, data.chi) * Config.Strike.factor * 2 * Hit.Boost(player), "Tech", { share = 0.5, id = "over" })
			end
		end)
	end)
	task.delay(seconds, function()
		if active[player] == w then
			OverService.End(player)
		end
	end)
	return true
end

-- The greater ultimate takes everything that is left of it.
function OverService.Spend(player)
	OverService.End(player)
end

-- Second Chance: called with the blow that is about to land. True when it never happened.
function OverService.Undo(player, amount)
	local data = S.Data.Get(player)
	local root, hum = S.Stage.RootOf(player)
	local def = data and root and hum and Moves.Undo(data.guardian, player:GetAttribute("GuardianStage"))
	if not def or hum.Health - amount > 0 or os.clock() < (undoAt[player] or 0) or S.Duel.Busy(player) then
		return false
	end
	undoAt[player] = os.clock() + def.cooldown
	player:SetAttribute("UndoAt", workspace:GetServerTimeNow() + def.cooldown)
	hum.Health = math.max(hum.Health, hum.MaxHealth * def.heal)
	S.Stage.Freeze(player, def.still)
	S.Stage.Safe(player, def.safe)
	S.Titan.Safe(player, def.safe)
	S.Sync.FxAllNear(root.Position, 320, "Undo", player.UserId, root.Position)
	return true
end

function OverService.Start()
	Players.PlayerRemoving:Connect(function(player)
		active[player] = nil
		undoAt[player] = nil
	end)
end

return OverService
