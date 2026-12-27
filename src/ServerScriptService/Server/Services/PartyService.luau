-- ServerScriptService.Server.Services.PartyService (ModuleScript)
-- Parties of up to three on one server: asking, answering, leaving, sending somebody away, and following a friend to
-- their island. Who is in a party is decided here; StageService asks this list who may share a field.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local PartyService = {}
local S
local P = Config.Party
local parties = {} -- [player] = { members = { player, ... } }, the first one leads
local asks = {} -- [player] = { [who asked] = until when }
local rest = {} -- [who asked] = { [player] = when they may ask again }

local function playerById(userId)
	if type(userId) ~= "number" then
		return nil
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.UserId == userId then
			return p
		end
	end
	return nil
end

function PartyService.Members(player)
	local party = parties[player]
	return party and party.members or { player }
end
function PartyService.Same(a, b)
	return a ~= b and parties[a] ~= nil and parties[a] == parties[b]
end
function PartyService.Leads(player)
	return parties[player] ~= nil and parties[player].members[1] == player
end

-- Everyone in it learns who is in it.
local function publish(party)
	local lead = party.members[1]
	local list = {}
	for _, m in ipairs(party.members) do
		table.insert(list, { id = m.UserId, name = m.DisplayName, user = m.Name })
	end
	for _, m in ipairs(party.members) do
		m:SetAttribute("Party", lead.UserId)
		m:SetAttribute("PartySize", #party.members)
		S.Sync.Fx(m, "Party", { leader = lead.UserId, members = list })
	end
end
local function off(player)
	parties[player] = nil
	player:SetAttribute("Party", nil)
	player:SetAttribute("PartySize", nil)
	S.Sync.Fx(player, "Party", nil)
end

-- Takes somebody out. A party of one is no party.
local function remove(player, gone)
	local party = parties[player]
	if not party then
		return
	end
	-- first off the shared island, while the others still count as friends
	if not gone then
		S.Stage.Part(player)
	end
	table.remove(party.members, table.find(party.members, player))
	if gone then
		parties[player] = nil
	else
		off(player)
	end
	if #party.members < 2 then
		for _, m in ipairs(party.members) do
			off(m)
			S.Sync.Toast(m, "The party is over", "info")
		end
	else
		publish(party)
		for _, m in ipairs(party.members) do
			S.Sync.Toast(m, player.DisplayName .. " left the party", "info")
		end
	end
end

function PartyService.Invite(player, userId)
	local target = playerById(userId)
	if not target or target == player then
		return false, "That player is not here any more"
	end
	local mine = parties[player]
	if mine and mine == parties[target] then
		return false, target.DisplayName .. " is already in your party"
	elseif mine and #mine.members >= P.most then
		return false, "Your party is full"
	end
	local data = S.Data.Get(target)
	if not data then
		return false, target.DisplayName .. " is still loading"
	elseif data.settings.partyAsk == false then
		return false, target.DisplayName .. " is not taking invitations"
	end
	local now = os.clock()
	-- they already asked you: that is a yes
	if asks[player] and (asks[player][target] or 0) > now then
		return PartyService.Answer(player, target.UserId, true)
	elseif parties[target] then
		return false, target.DisplayName .. " is already in a party"
	end
	rest[player] = rest[player] or {}
	if (rest[player][target] or 0) > now then
		return false, "You just asked " .. target.DisplayName .. ". Give them a moment"
	end
	rest[player][target] = now + P.cool
	asks[target] = asks[target] or {}
	asks[target][player] = now + P.ask
	S.Sync.Fx(target, "PartyAsk", { id = player.UserId, name = player.DisplayName, user = player.Name, size = mine and #mine.members or 1, seconds = P.ask })
	return true, "Invitation sent to " .. target.DisplayName
end

function PartyService.Answer(player, userId, yes)
	local from = playerById(userId)
	local list = asks[player]
	local till = from and list and list[from]
	if not till then
		return false, "That invitation is over"
	end
	list[from] = nil
	if till < os.clock() then
		return false, "Too late: the invitation ran out"
	end
	if not yes then
		-- a no is a no for a while
		rest[from] = rest[from] or {}
		rest[from][player] = os.clock() + P.no
		S.Sync.Toast(from, player.DisplayName .. " would rather not join now", "info")
		return true
	end
	local party = parties[from]
	if parties[player] and parties[player] == party then
		return true
	elseif parties[player] then
		return false, "Leave your party first"
	elseif party and #party.members >= P.most then
		return false, "That party is full by now"
	end
	if not party then
		party = { members = { from } }
		parties[from] = party
	end
	table.insert(party.members, player)
	parties[player] = party
	publish(party)
	for _, m in ipairs(party.members) do
		S.Sync.Fx(m, "PartyJoined", m == player and from.DisplayName or player.DisplayName, m == player)
	end
	return true
end

function PartyService.Leave(player)
	if not parties[player] then
		return false, "You are not in a party"
	end
	remove(player)
	S.Sync.Toast(player, "You left the party", "info")
	return true
end

function PartyService.Kick(player, userId)
	local target = playerById(userId)
	if not PartyService.Leads(player) then
		return false, "Only the leader can do that"
	elseif not target or not PartyService.Same(player, target) then
		return false, "That player is not in your party"
	end
	remove(target)
	S.Sync.Toast(target, "You were taken out of the party", "info")
	rest[target] = rest[target] or {}
	rest[target][player] = os.clock() + P.no
	return true
end

-- To a friend's island.
function PartyService.Follow(player, userId)
	local target = playerById(userId)
	if not target or not PartyService.Same(player, target) then
		return false, "That player is not in your party"
	end
	return S.Stage.Join(player, target)
end

-- Somebody set out: the others who are not fighting hear of it.
function PartyService.SetOut(player, island)
	for _, m in ipairs(PartyService.Members(player)) do
		if m ~= player and not S.Stage.InRun(m) and not S.Titan.IsFighter(m) and not S.Duel.Busy(m) then
			S.Sync.Fx(m, "PartyCall", { id = player.UserId, name = player.DisplayName, user = player.Name, island = island, seconds = P.call })
		end
	end
end

function PartyService.OnProfileLoaded(player)
	if parties[player] then
		publish(parties[player])
	end
end

function PartyService.Init(services)
	S = services
	Players.PlayerRemoving:Connect(function(player)
		remove(player, true)
		asks[player], rest[player] = nil, nil
		for _, list in pairs(asks) do
			list[player] = nil
		end
		for _, list in pairs(rest) do
			list[player] = nil
		end
	end)
end

return PartyService
