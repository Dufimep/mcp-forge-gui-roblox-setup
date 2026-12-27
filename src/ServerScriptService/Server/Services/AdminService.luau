-- ServerScriptService.Server.Services.AdminService (ModuleScript)
-- Admin panel backend. Every request re-checks the sender here; the client panel is only a view.
-- Admins: the place owner, the owner role of a group place, Config.Admins, and anyone in Studio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Talismans = require(ReplicatedStorage.Shared.Talismans)

local AdminService = {}
local S
local admins = {} -- [player] = bool

function AdminService.Init(services)
	S = services
end

local function check(player)
	if RunService:IsStudio() or table.find(Config.Admins, player.UserId) then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User then
		return game.CreatorId > 0 and player.UserId == game.CreatorId
	end
	local ok, rank = pcall(function()
		return player:GetRankInGroup(game.CreatorId)
	end)
	return ok and rank == 255
end

-- The owner of the game: of the place itself, or of the group it belongs to. In Studio, whoever is testing.
-- The helpers in Config.Admins are not owners.
local lowly = {} -- [player] = true: the test hook made an ordinary player of them
local owners = {} -- [player] = bool
function AdminService.IsOwner(player)
	if lowly[player] then
		return false
	end
	if owners[player] == nil then
		if RunService:IsStudio() then
			owners[player] = true
		elseif game.CreatorType == Enum.CreatorType.User then
			owners[player] = game.CreatorId > 0 and player.UserId == game.CreatorId
		else
			local ok, rank = pcall(function()
				return player:GetRankInGroup(game.CreatorId)
			end)
			if not ok then
				return false
			end
			owners[player] = rank == 255
		end
	end
	return owners[player]
end

-- Some guardians are the owner's (own = true): the owner has them, and whoever the owner gave them to. Nothing else in a
-- save counts: this decides it anew at every visit.
function AdminService.Crown(player, data)
	local king = AdminService.IsOwner(player)
	local chosen = false
	for _, g in ipairs(Config.Guardians) do
		if g.own then
			local may = king or data.entrusted[g.id] ~= nil
			chosen = chosen or not king and may
			data.relicGuardians[g.id] = may or nil
			if not may and data.guardian == g.id then
				data.guardian = Config.Guardians[math.clamp(data.guardianTier, 1, Config.MainGuardians)].id
			end
		end
	end
	player:SetAttribute("Owner", king or nil)
	player:SetAttribute("Entrusted", chosen or nil)
end
-- May this player hold this guardian at all?
function AdminService.MayHold(player, id)
	local def = Config.Guardians[Config.GuardianIndex[id] or 0]
	if not def then
		return false
	elseif not def.own or AdminService.IsOwner(player) then
		return true
	end
	local data = S.Data.Get(player)
	return data ~= nil and data.entrusted[id] ~= nil
end

-- Studio test hook: behave as an ordinary player for this session.
function AdminService.Revoke(player)
	lowly[player] = true
	admins[player] = false
	player:SetAttribute("Admin", nil)
end

function AdminService.IsAdmin(player)
	return admins[player] == true
end

function AdminService.IsGod(player)
	local session = S.Session[player]
	return session ~= nil and session.god == true
end

local function amountOf(v, max)
	v = tonumber(v)
	if not v or v ~= v or v <= 0 or v > (max or 1e60) then
		return nil
	end
	return v
end

-- Puts a guardian in hand without unlocking it. It lasts until another guardian is equipped or you leave.
local function try(target, data, id)
	if data.guardian ~= id then
		data.guardian = id
		S.Sync.Fx(target, "GuardianEquipped", id)
	end
end

local function unlock(data, id)
	local index = Config.GuardianIndex[id]
	if index <= Config.MainGuardians then
		data.guardianTier = math.max(data.guardianTier, index)
	else
		data.relicGuardians[id] = true
	end
end

-- A technique on trial can be used without owning it, until you leave.
local function trial(target, id)
	local session = S.Session[target]
	session.trial = session.trial or {}
	session.trial[id] = true
end

-- The two commands of the owner alone: other admins cannot hand it on, and nobody can hand it to themselves.
local function ownersGift(player, target, id)
	local def = type(id) == "string" and Config.Guardians[Config.GuardianIndex[id] or 0]
	if not AdminService.IsOwner(player) then
		return nil, "Only the owner of the game can do that"
	elseif not def or not def.own then
		return nil, "That one is not a gift"
	elseif AdminService.IsOwner(target) then
		return nil, target == player and "It is yours. Pick a player at the top first" or "They have it already"
	elseif S.Duel.Busy(target) then
		return nil, "They are in a duel. Try again in a moment"
	end
	return def
end

-- Another life for one player alone: the owner's to give, never by a slip (who it is for has to be named)
local function anew(player, target, name, back)
	if not AdminService.IsOwner(player) then
		return false, "Only the owner of the game can do that"
	elseif target == player then
		return false, "Pick a player at the top first"
	elseif name ~= target.Name then
		return false, "That is not the player you picked"
	elseif S.Duel.Busy(target) then
		return false, "They are in a duel. Try again in a moment"
	end
	local ok, why = S.Data.StartOver(target, back)
	if not ok then
		return false, why
	end
	task.defer(function()
		target:Kick(back and "Your earlier journey is back. Join again to go on!" or "Your journey starts again from zero. Join again to begin!")
	end)
	return true, back and "Earlier save is back. They join again" or "Starts from zero. They join again"
end

-- (admin, target, target's data, value) -> ok, message
local COMMANDS = {
	reset = function(player, target, _, name)
		return anew(player, target, name, false)
	end,
	unreset = function(player, target, _, name)
		return anew(player, target, name, true)
	end,
	give = function(player, target, data, id)
		local def, why = ownersGift(player, target, id)
		if not def then
			return false, why
		elseif data.entrusted[id] then
			return false, "They have it already"
		end
		data.entrusted[id] = player.UserId
		AdminService.Crown(target, data)
		data.guardian = id
		-- it comes the way the greatest prize of the Gate does
		S.Sync.Fx(target, "GateDraw", "sovereign", { { kind = "guardian", id = id, new = true, stars = 0, top = true, star = true, gift = true } })
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= target then
				S.Sync.Toast(p, def.name .. " now walks behind " .. target.DisplayName, "good")
			end
		end
		S.Sync.MarkDirty(target)
		S.Stage.Refresh(target)
		task.spawn(S.Data.SaveNow, target)
		return true
	end,
	takeBack = function(player, target, data, id)
		local def, why = ownersGift(player, target, id)
		if not def then
			return false, why
		elseif not data.entrusted[id] then
			return false, "They do not have it"
		end
		data.entrusted[id] = nil
		AdminService.Crown(target, data)
		S.Sync.Fx(target, "GuardianEquipped", data.guardian)
		S.Sync.MarkDirty(target)
		S.Stage.Refresh(target)
		task.spawn(S.Data.SaveNow, target)
		return true, def.name .. " went back to its master"
	end,
	try = function(_, target, data, id)
		if not Config.GuardianIndex[id] then
			return false, "Unknown guardian"
		elseif not AdminService.MayHold(target, id) then
			return false, "Only the owner of the game can give it"
		end
		try(target, data, id)
		return true, "Trying " .. Config.Guardians[Config.GuardianIndex[id]].name
	end,
	unlock = function(_, target, data, id)
		if not Config.GuardianIndex[id] then
			return false, "Unknown guardian"
		elseif not AdminService.MayHold(target, id) then
			return false, "Only the owner of the game can give it"
		end
		unlock(data, id)
		try(target, data, id)
		return true, "Unlocked " .. Config.Guardians[Config.GuardianIndex[id]].name
	end,
	unlockAll = function(_, target, data)
		local n = 0
		for _, s in ipairs(Config.Guardians) do
			if AdminService.MayHold(target, s.id) then
				unlock(data, s.id)
				n += 1
			end
		end
		return true, "All " .. n .. " guardians unlocked"
	end,
	awakenUp = function(_, target, data, id)
		if not Config.GuardianIndex[id] then
			return false, "Unknown guardian"
		end
		data.awaken[id] = Config.Awaken.maxLevel
		data.form[id], S.Session[target].stage = nil, nil
		return true, Config.Guardians[Config.GuardianIndex[id]].name .. " awakened to +" .. Config.Awaken.maxLevel
	end,
	-- shows the guardian at a manifestation stage; 0 goes back to its real one (nothing is saved)
	stage = function(_, target, data, v)
		v = tonumber(v)
		if not v or v ~= math.floor(v) or v < 0 or v > #Config.Awaken.stages then
			return false, "Stages go from 1 to 5"
		end
		S.Session[target].stage, S.Session[target].stageOf = v > 0 and v or nil, data.guardian
		return true, v > 0 and ("Stage " .. v .. ": " .. Config.Awaken.stages[v].name) or "Real stage"
	end,
	tryBeast = function(_, target, data, id)
		if type(id) ~= "string" or not Config.BeastById[id] then
			return false, "Unknown beast"
		end
		if S.Ult.InBeast(target) then
			S.Ult.EndBeast(target)
		end
		data.beast = id
		return true, "Trying " .. Config.BeastById[id].name
	end,
	beastNow = function(_, target, data, id)
		if S.Ult.InBeast(target) then
			S.Ult.EndBeast(target)
		end
		if type(id) == "string" and Config.BeastById[id] then
			data.beast = id
		elseif data.beast == "" then
			data.beast = Config.Beasts[1].id
		end
		S.Sync.SendFull(target)
		return S.Ult.BeastMode(target, true), "Beast Mode"
	end,
	summonNow = function(_, target, _, id)
		if type(id) ~= "string" or not Config.Summons[id] then
			return false, "Unknown summon"
		end
		local hrp = S.Stage.RootOf(target)
		if not hrp then
			return false, "No character right now"
		end
		S.Summon.Dismiss(target)
		local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
		return S.Summon.Call(target, look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1), id), Config.Summons[id].name .. " answers"
	end,
	-- "E:gale_star": puts a technique in a slot without learning it
	tryTech = function(_, target, data, v)
		local slot, id = string.match(tostring(v), "^(%u):([%w_]+)$")
		local tech = id and Config.TechById[id]
		if not tech or tech.swap or not Config.SlotRebirth[slot] then
			return false, "Unknown technique"
		end
		trial(target, id)
		S.Tech.Put(data, slot, id)
		return true, tech.name .. " on " .. slot
	end,
	tryEye = function(_, target, data, id)
		local eye = type(id) == "string" and Config.EyeById[id]
		if not eye then
			return false, "Unknown eye"
		end
		data.eye = id
		trial(target, eye.tech)
		return true, "Trying the " .. eye.name
	end,
	-- "gale_star:7"
	mastery = function(_, _, data, v)
		local id, level = string.match(tostring(v), "^([%w_]+):(%d+)$")
		level = tonumber(level)
		if not id or not Config.TechById[id] or not level or level > Config.Mastery.max then
			return false, "Mastery goes from 0 to " .. Config.Mastery.max
		end
		data.mastery[id] = level > 0 and { level = level, xp = 0 } or nil
		return true, Config.TechById[id].name .. " mastery " .. level
	end,
	techs = function(_, _, data)
		for _, tech in ipairs(Config.Techniques) do
			if tech.source == "dojo" then
				data.techs[tech.id] = true
			end
		end
		for _, e in ipairs(Config.Eyes) do
			data.eyes[e.id] = true
		end
		return true, "Every Dojo technique and Spirit Eye unlocked"
	end,
	noCooldown = function(_, target)
		local session = S.Session[target]
		session.noCooldown = not session.noCooldown
		target:SetAttribute("NoCooldown", session.noCooldown or nil)
		if session.noCooldown then
			S.Tech.ResetCooldowns(target)
			S.Summon.Reset(target)
			S.Wrath.Reset(target)
			S.Over.Reset(target)
		end
		return true, "No cooldowns " .. (session.noCooldown and "on" or "off")
	end,
	coins = function(_, _, data, v)
		v = amountOf(v)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.boosted = true
		data.coins = math.min(1e300, data.coins + math.floor(v))
		return true, "+" .. Format.num(v) .. " Coins"
	end,
	relics = function(_, _, data, v)
		v = amountOf(v, 1e12)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.relics += math.floor(v)
		return true, "+" .. Format.num(v) .. " Relics"
	end,
	chi = function(_, target, data, v)
		v = amountOf(v)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.boosted = true
		S.Progression.AddChi(target, data, v)
		return true, "+" .. Format.num(v) .. " Chi"
	end,
	rebirths = function(_, _, data, v)
		v = amountOf(v, 100000)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.boosted = true
		data.rebirths += math.floor(v)
		return true, "+" .. math.floor(v) .. " Rebirths"
	end,
	realms = function(_, _, data)
		data.bestStage = #Config.Stages
		return true, "All realms open"
	end,
	beasts = function(_, _, data)
		for _, a in ipairs(Config.Beasts) do
			data.beasts[a.id] = true
		end
		return true, "All beasts unlocked"
	end,
	-- a title only an admin can hand over; the same button takes it back
	honor = function(_, target, data, id)
		local t = type(id) == "string" and Config.TitleById[id]
		if not t or not t.given then
			return false, "That title cannot be given"
		end
		local has = data.honors[id]
		data.honors[id] = not has or nil
		if has and data.title == id then
			data.title = "auto"
		elseif not has then
			data.title = id
			S.Sync.Fx(target, "Honor", id)
		end
		task.spawn(S.Data.SaveNow, target)
		return true, has and t.name .. " taken back" or target.DisplayName .. " is now " .. t.name
	end,
	fillUlt = function(_, target)
		S.Ult.Fill(target)
		return true, "Spirit bar full"
	end,
	freeUlt = function(_, target)
		local session = S.Session[target]
		session.freeUlt = not session.freeUlt
		target:SetAttribute("FreeUlt", session.freeUlt or nil)
		if session.freeUlt then
			S.Ult.Fill(target)
		end
		return true, "Unlimited ultimates " .. (session.freeUlt and "on" or "off")
	end,
	god = function(_, target)
		local session = S.Session[target]
		session.god = not session.god
		target:SetAttribute("God", session.god or nil)
		return true, "God mode " .. (session.god and "on" or "off")
	end,
	speed = function(_, target, _, v)
		local session = S.Session[target]
		v = tonumber(v)
		if not v or v ~= v or v < 1 then
			session.speed = nil
		else
			session.speed = math.clamp(v, 8, 120)
		end
		S.Stage.Refresh(target)
		return true, session.speed and ("Walk speed " .. session.speed) or "Walk speed back to normal"
	end,
	heal = function(_, target)
		local _, hum = S.Stage.RootOf(target)
		if hum then
			hum.Health = hum.MaxHealth
		end
		return true, "Healed"
	end,
	dummies = function(_, target)
		local on = not S.Stage.InSandbox(target)
		local ok, why = S.Stage.Sandbox(target, on)
		if not ok then
			return false, why or "Not possible right now"
		end
		target:SetAttribute("Dummies", on or nil)
		return true, on and "Practice dummies placed" or "Practice dummies removed"
	end,
	island = function(_, target, _, v)
		v = tonumber(v)
		if not v or v ~= math.floor(v) or not Config.Stages[v] then
			return false, "Islands go from 1 to " .. #Config.Stages
		end
		local ok, why = S.Stage.AdminStart(target, v)
		if not ok then
			return false, why or "Not possible right now"
		end
		return true, "Island " .. v
	end,
	souls = function(_, _, data, v)
		v = amountOf(v, 1e6)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.souls += math.floor(v)
		return true, "+" .. Format.num(v) .. " Souls"
	end,
	dust = function(_, _, data, v)
		v = amountOf(v, 1e9)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.dust += math.floor(v)
		return true, "+" .. Format.num(v) .. " Dust"
	end,
	mats = function(_, target, _, v)
		v = amountOf(v, 5000)
		if not v then
			return false, "Enter an amount above 0"
		end
		for _, m in ipairs(Forge.Mats) do
			S.Forge.Give(target, m.id, math.floor(v))
		end
		return true, "+" .. Format.num(v) .. " of every material"
	end,
	seals = function(_, _, data, v)
		v = amountOf(v, 1e5)
		if not v then
			return false, "Enter an amount above 0"
		end
		data.seals += math.floor(v)
		return true, "+" .. math.floor(v) .. " Spirit Seals"
	end,
	pearls = function(_, _, data, v)
		v = amountOf(v, 1e6)
		if not v then
			return false, "Enter an amount above 0"
		end
		S.Gate.Give(data, v)
		return true, "+" .. Format.num(v) .. " Moon Pearls"
	end,
	-- the long road: Rank, Bond of the guardian at your side, season points, the next World Tier
	road = function(_, target, data, v)
		local what, n = string.match(tostring(v), "^(%a+) (%d+)$")
		n = tonumber(n)
		local most = { rank = 50, bond = 50, season = 100000, world = 1 }
		if not most[what] or not n or n < 1 or n > most[what] then
			return false, "That is not on the list"
		end
		data.boosted = true
		local text, why = S.Live.Give(target, what, n)
		return text ~= nil, text or why
	end,
	-- a talisman of at least this rarity, as strong as your best island gives
	loot = function(_, target, data, v)
		v = tonumber(v)
		if not v or v ~= math.floor(v) or v < 1 or v > #Talismans.Order then
			return false, "Rarities go from 1 to " .. #Talismans.Order
		end
		local hrp = S.Stage.RootOf(target)
		S.Loot.Drop(target, math.max(3, data.bestStage), hrp and hrp.Position + hrp.CFrame.LookVector * 7 - Vector3.new(0, 3, 0), 0, v)
		return true
	end,
	-- the boss you are fighting: next phase, or helpless at once
	bossPhase = function(_, target)
		local brain = S.Stage.BossBrain(target) or S.Titan.IsFighter(target) and S.Titan.Brain()
		if not brain or not brain.def.phases[brain.phase + 1] then
			return false, "No boss, or it is in its last phase"
		end
		brain:hurt(math.huge)
		if not S.Titan.IsFighter(target) then
			S.Sync.Fx(target, "EnemyHp", brain.e.id, brain.e.hp)
		end
		return true, "Phase " .. brain.phase
	end,
	bossMove = function(_, target, _, v)
		local brain = S.Stage.BossBrain(target) or S.Titan.IsFighter(target) and S.Titan.Brain()
		local hrp = S.Stage.RootOf(target)
		if not brain or type(v) ~= "string" or not hrp then
			return false, "No boss here"
		end
		return brain:cast(v, { pos = hrp.Position, vel = Vector3.zero })
	end,
	hub = function(_, target)
		if S.Titan.IsFighter(target) then
			S.Titan.Leave(target)
		else
			S.Stage.EndRun(target, "admin")
			S.Stage.ToHub(target)
		end
		return true
	end,
	-- "chi:10": an event for every server of the game, for so many minutes; 0 ends it
	event = function(player, _, _, v)
		local id, minutes = string.match(tostring(v), "^(%a+):(%d+)$")
		return S.Abuse.Set(player, id, tonumber(minutes) or -1)
	end,
	titan = function()
		local ok, why = S.Titan.Hurry()
		if not ok then
			return false, why
		end
		return true, "World boss arriving"
	end,
}

function AdminService.Run(player, command, value, targetId)
	if not AdminService.IsAdmin(player) then
		return false, "Not allowed"
	end
	local fn = type(command) == "string" and COMMANDS[command]
	if not fn then
		return false, "Unknown command"
	end
	local target = player
	if type(targetId) == "number" and targetId ~= player.UserId then
		target = Players:GetPlayerByUserId(targetId)
		if not target then
			return false, "That player left"
		end
	end
	local data = S.Data.Get(target)
	if not data or not S.Session[target] then
		return false, "Their save is still loading"
	end
	local ok, message = fn(player, target, data, value)
	if ok then
		S.Sync.MarkDirty(target)
		if target ~= player and message then
			S.Sync.Toast(target, "Admin: " .. message, "good")
			message = target.DisplayName .. ": " .. message
		end
	end
	return ok, message
end

local function add(player)
	admins[player] = check(player)
	player:SetAttribute("Admin", admins[player] or nil)
end

function AdminService.Start()
	Players.PlayerAdded:Connect(add)
	Players.PlayerRemoving:Connect(function(player)
		admins[player], owners[player], lowly[player] = nil, nil, nil
	end)
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(add, p)
	end
end

return AdminService
