-- ServerScriptService.Server.Services.WrathService (ModuleScript)
-- Wrath (X): a guardian that can lose its temper does, and takes its bearer along (Shared.Caldrith, V.Wrath). The server
-- alone decides whether it may begin, how long it lasts, what it is worth, and whom the guardian goes for by himself.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)

local WrathService = {}
local S, Hit
local active = {} -- [player] = { def, id, stage, ends }
local readyAt = {} -- [player] = os.clock

function WrathService.Init(services)
	S = services
	Hit = services.Hit
end

-- It ends with its time, and at once when he is put away.
local function now(player)
	local w = active[player]
	if not w then
		return nil
	end
	local data = S.Data.Get(player)
	if os.clock() >= w.ends or not data or data.guardian ~= w.id then
		WrathService.End(player)
		return nil
	end
	return w
end
function WrathService.Is(player)
	return now(player) ~= nil
end
function WrathService.Damage(player)
	local w = now(player)
	return w and w.def.damage[w.stage] or 1
end
function WrathService.Taken(player)
	local w = now(player)
	return w and w.def.taken or 1
end
function WrathService.Speed(player)
	local w = now(player)
	return w and w.def.speed or 0
end
function WrathService.Pace(player)
	local w = now(player)
	return w and w.def.pace or 1
end

function WrathService.End(player)
	local w = active[player]
	if not w then
		return
	end
	active[player] = nil
	local session = S.Session[player]
	local wait = session and session.noCooldown and 0 or w.def.cooldown
	readyAt[player] = os.clock() + wait
	player:SetAttribute("WrathUntil", nil)
	player:SetAttribute("WrathAt", workspace:GetServerTimeNow() + wait)
	S.Stage.Refresh(player)
end

-- A clean slate (a duel's rounds, coming back from one)
function WrathService.Reset(player)
	WrathService.End(player)
	readyAt[player] = nil
	player:SetAttribute("WrathAt", nil)
end

-- He goes for the nearest foe by himself, blow after blow. Where he strikes is the server's choice.
local function hunt(player, w)
	local n = 0
	task.wait(w.def.first or 1.25)
	while active[player] == w and now(player) do
		local root = S.Stage.RootOf(player)
		local data = S.Data.Get(player)
		if root and not root.Anchored and data and not S.Ult.IsCasting(player) and not S.Ult.InBeast(player) and not S.Tech.IsBusy(player) then
			local t = Hit.Nearest(player, root.Position, w.def.reach)
			if t then
				n += 1
				local floor = Hit.Floor(player.Character, root.Position)
				local at = Vector3.new(t.e.pos.X, floor, t.e.pos.Z)
				local r = w.def.r[w.stage]
				S.Sync.FxAllNear(root.Position, 320, "WrathBlow", player.UserId, n, at, w.stage)
				task.delay(w.def.wind, function()
					local ok, err = pcall(function()
						if active[player] == w and S.Stage.RootOf(player) and not S.Ult.IsCasting(player) then
							local own = S.Data.Get(player)
							local base = math.max(1, own.chi) * Config.Strike.factor * w.def.factor * Hit.Boost(player)
							local dir = Hit.Flat(at - root.Position)
							Hit.Hit(player, { r = r, knock = n % 3 == 0 and 5 or 1, launch = n % 3 == 0 and 7 or 2 }, { origin = at, dir = dir.Magnitude > 0.1 and dir.Unit or root.CFrame.LookVector, center = at }, base, "Tech", { share = 0.3, id = "wrath" })
						end
					end)
					if not ok then
						warn("[Wrath] blow error:", err)
					end
				end)
			end
		end
		task.wait(w.def.every)
	end
end

function WrathService.Begin(player, forced)
	local data = S.Data.Get(player)
	local root = S.Stage.RootOf(player)
	local session = S.Session[player]
	local def = data and Moves.Wrath(data.guardian)
	if not def or not root or not session or root.Anchored or now(player) or S.Ult.IsCasting(player) or S.Ult.InBeast(player) then
		return false
	end
	if os.clock() < (readyAt[player] or 0) and not session.noCooldown and not forced then
		return false
	end
	local stage = math.clamp(player:GetAttribute("GuardianStage") or 1, 1, #def.seconds)
	local seconds = def.seconds[stage]
	local w = { def = def, id = data.guardian, stage = stage, ends = os.clock() + seconds }
	active[player] = w
	player:SetAttribute("WrathAt", nil)
	player:SetAttribute("WrathUntil", workspace:GetServerTimeNow() + seconds)
	S.Stage.Safe(player, 1)
	S.Titan.Safe(player, 1)
	S.Duel.Safe(player, 1)
	S.Stage.Refresh(player)
	S.Sync.FxAllNear(root.Position, 360, "Wrath", player.UserId, data.guardian, seconds, stage)
	-- the roar throws back whatever stands near
	task.delay(0.6, function()
		pcall(function()
			local at = S.Stage.RootOf(player)
			if at and active[player] == w then
				Hit.Hit(player, { r = def.burst, knock = 12, launch = 6, stun = 0.7 }, { origin = at.Position, dir = at.CFrame.LookVector, center = at.Position }, math.max(1, data.chi) * Config.Strike.factor * 2 * Hit.Boost(player), "Tech", { share = 0.5, id = "wrath" })
			end
		end)
	end)
	task.spawn(function()
		local ok, err = pcall(hunt, player, w)
		if not ok then
			warn("[Wrath] error:", err)
		end
	end)
	task.delay(seconds, function()
		if active[player] == w then
			WrathService.End(player)
		end
	end)
	return true
end

function WrathService.Start()
	Players.PlayerRemoving:Connect(function(player)
		active[player] = nil
		readyAt[player] = nil
	end)
end

return WrathService
