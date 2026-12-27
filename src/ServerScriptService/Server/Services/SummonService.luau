-- ServerScriptService.Server.Services.SummonService (ModuleScript)
-- Z: the strongest equipped summon arrives as a giant and fights beside you. The server keeps it as
-- plain data (where it stands, when it strikes); clients draw it from "Summon" / "SummonAct".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local SummonService = {}
local S, Hit
local C = Config.Summon
local ready = {} -- [player] = os.clock when it can be called again
local active = {} -- [player] = token
local SHAPES = {
	stomp = { r = 12, launch = 8, knock = 4 }, dash = { r = 9, knock = 8 }, projectile = { r = 8, knock = 4 },
	beam = { line = 44, w = 5, knock = 3 }, storm = { r = 13, stun = 0.4 },
}

function SummonService.Init(services)
	S = services
	Hit = services.Hit
end

function SummonService.IsActive(player)
	return active[player] ~= nil
end

local function best(data)
	local top, value
	for _, key in ipairs(data.equipped) do
		local s = data.summons[key]
		local v = s and Formulas.summonValue(s, data)
		if v and (not value or v > value) then
			top, value = s, v
		end
	end
	return top
end

local function setReady(player, seconds)
	ready[player] = os.clock() + seconds
	player:SetAttribute("SummonAt", workspace:GetServerTimeNow() + seconds)
end

function SummonService.Reset(player)
	setReady(player, 0)
end

-- forced: a summon id from the admin panel
function SummonService.Call(player, dir, forced)
	local data = S.Data.Get(player)
	local hrp = S.Stage.RootOf(player)
	local session = S.Session[player]
	if not data or not hrp or not session or active[player] then
		return false
	end
	if not forced and (ready[player] or 0) > os.clock() and not session.noCooldown then
		return false
	end
	local s = forced and { id = forced } or best(data)
	if not s then
		S.Sync.Toast(player, "Open a Summoning Scroll and equip a summon first", "bad")
		return false
	end
	local def = Config.Summons[s.id]
	setReady(player, C.cooldown)
	local token = {}
	active[player] = token
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local y = Hit.Floor(player.Character, hrp.Position)
	local pos = Vector3.new(hrp.Position.X, y, hrp.Position.Z) + side * 11 + dir * 6
	player:SetAttribute("SummonUntil", workspace:GetServerTimeNow() + C.seconds)
	S.Sync.FxAllNear(hrp.Position, 300, "Summon", player.UserId, s.id, pos, dir, C.seconds, s.gilded == true)
	local factor = C.factor * (1 + C.perRarity * (Config.Rarities[def.rarity].order - 1)) * (s.gilded and 1.3 or 1)
	local shape = SHAPES[def.attack]

	task.spawn(function()
		local ends = os.clock() + C.seconds
		task.wait(1.1)
		while active[player] == token and os.clock() < ends and player.Parent do
			local ok, err = pcall(function()
				local root = S.Stage.RootOf(player)
				if not root or S.Ult.IsCasting(player) then
					return
				end
				local t = Hit.Nearest(player, root.Position, C.range)
				if not t then
					return
				end
				local at = Vector3.new(t.e.pos.X, y, t.e.pos.Z)
				local to = Hit.Flat(at - pos)
				local d = to.Magnitude > 0.5 and to.Unit or dir
				if def.attack == "stomp" or def.attack == "dash" then
					pos = at - d * (t.e.radius + 5)
				elseif to.Magnitude > 34 then
					pos = at - d * 26
				end
				S.Sync.FxAllNear(root.Position, 300, "SummonAct", player.UserId, def.attack, pos, at)
				local base = math.max(1, data.chi) * factor * Hit.Boost(player)
				task.delay(0.35, function()
					pcall(function()
						local struck = Hit.Hit(player, shape, { origin = shape.line and pos or at, dir = d, center = at }, base, "Summon", { share = 0.2, id = s.id })
						if #struck > 0 then
							S.Ult.Add(player, 0.8)
						end
					end)
				end)
			end)
			if not ok then
				warn("[Summon] error:", err)
			end
			task.wait(C.every)
		end
		if active[player] == token then
			active[player] = nil
			if player.Parent then
				player:SetAttribute("SummonUntil", nil)
				S.Sync.FxAllNear(pos, 400, "SummonEnd", player.UserId)
			end
		end
	end)
	return true
end

function SummonService.Dismiss(player)
	if active[player] then
		active[player] = nil
		player:SetAttribute("SummonUntil", nil)
		local hrp = S.Stage.RootOf(player)
		if hrp then
			S.Sync.FxAllNear(hrp.Position, 400, "SummonEnd", player.UserId)
		end
	end
end

function SummonService.Start()
	Players.PlayerRemoving:Connect(function(player)
		ready[player] = nil
		active[player] = nil
	end)
end

return SummonService
