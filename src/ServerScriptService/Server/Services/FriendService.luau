-- ServerScriptService.Server.Services.FriendService (ModuleScript)
-- Playing with friends. Each Roblox friend on the same server adds Chi; and whoever brings somebody new gets Seals, the
-- newcomer too, once the newcomer has cleared the first island. Who sent an invitation Roblox itself says (GetJoinData);
-- the client is never asked. One reward per newcomer, a fixed number per host, only for a save that has never been played.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local AnalyticsService = game:GetService("AnalyticsService")

local Config = require(ReplicatedStorage.Shared.Config)
local F = Config.Friends

local FriendService = {}
local S, store
local near = {} -- [player] = { [player] = true }: friends on this server
local busy = {} -- [player] = true while a reward is on its way to the store

-- Friends on this server ------------------------------------------------------------------------------------------
function FriendService.Count(player)
	local n = 0
	for other in pairs(near[player] or {}) do
		n += other.Parent and 1 or 0
	end
	return math.min(F.most, n)
end
function FriendService.Mult(player)
	return 1 + F.bonus * FriendService.Count(player)
end
local function show(player)
	if player.Parent then
		player:SetAttribute("Friends", FriendService.Count(player))
	end
end
local function friends(a, b)
	local ok, yes = pcall(function()
		return a:IsFriendsWithAsync(b.UserId)
	end)
	if not ok then
		ok, yes = pcall(function()
			return a:IsFriendsWith(b.UserId)
		end)
	end
	return ok and yes == true
end
local function meet(player)
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and near[player] and near[other] and not near[player][other] and friends(player, other) and near[player] and near[other] and not near[player][other] then
			near[player][other], near[other][player] = true, true
			for _, pair in ipairs({ { player, other }, { other, player } }) do
				show(pair[1])
				S.Sync.Toast(pair[1], pair[2].DisplayName .. " is here: +" .. math.floor(F.bonus * 100 + 0.5) .. "% Chi", "good")
			end
		end
	end
end

-- Bringing somebody new -------------------------------------------------------------------------------------------
local function reward(player, data, seals)
	S.Sync.Fx(player, "Reward", S.Reward.Grant(player, { seals = seals }))
	S.Sync.MarkDirty(player)
end
-- how many newcomers a host has brought stands in the store: the host may be on another server, or asleep
local function claim(player, n)
	local data = S.Data.Get(player)
	if not data or type(n) ~= "number" then
		return
	end
	n = math.clamp(math.floor(n), 0, F.invites)
	local more = n - data.friends.got
	if more > 0 then
		data.friends.got = n
		S.Sync.Toast(player, more == 1 and "A friend you invited cleared Island 1!" or more .. " friends you invited cleared Island 1!", "good")
		reward(player, data, more * F.seals)
	end
end
local function look(player)
	if store and not S.Data.IsProtected(player) then
		local ok, n = pcall(store.GetAsync, store, tostring(player.UserId))
		if ok and n then
			claim(player, n)
		end
	end
end
local function arrived(player, data)
	if busy[player] or not store or S.Data.IsProtected(player) or S.Data.IsSessionOnly(player) then
		return
	end
	busy[player] = true
	local host = data.friends.by
	local ok, n = pcall(store.UpdateAsync, store, tostring(host), function(old)
		return math.min(F.invites, (tonumber(old) or 0) + 1)
	end)
	busy[player] = nil
	if not ok or S.Data.Get(player) ~= data then
		return -- the store is asleep: the next round tries again
	end
	data.friends.paid = true
	reward(player, data, F.seals)
	local there = Players:GetPlayerByUserId(host)
	if there then
		claim(there, n)
	end
end

-- Where newcomers stop: a row of steps on the Creator Dashboard (Analytics, Funnel)
local STEPS = { "Joined", "Struck 10 times", "Trained", "Used a technique", "Cleared Island 1", "Woke the Jade Sentinel", "Opened a scroll", "Second technique", "Forged a weapon" }
function FriendService.Step(player, n)
	if STEPS[n] then
		pcall(function()
			AnalyticsService:LogOnboardingFunnelStepEvent(player, n, STEPS[n])
		end)
	end
end

-- "Add to favorites?" is asked once in a life
function FriendService.FavAsked(player)
	S.Data.Get(player).friends.fav = true
	S.Sync.MarkDirty(player)
	return true
end

function FriendService.OnProfileLoaded(player, data)
	near[player] = {}
	show(player)
	local fresh = data.stats.playtime < F.fresh and data.bestStage == 0 and data.tutorial == 0
	if fresh then
		FriendService.Step(player, 1)
		if data.friends.by == 0 then
			local ok, join = pcall(player.GetJoinData, player)
			local by = ok and type(join) == "table" and join.ReferredByPlayerId
			if type(by) == "number" and by > 0 and by % 1 == 0 and by ~= player.UserId then
				data.friends.by = by
				S.Sync.Toast(player, "Invited! Clear Island 1: " .. F.seals .. " Spirit Seals for you and your friend", "good")
			end
		end
	end
	task.spawn(meet, player)
	task.spawn(look, player)
end

function FriendService.Init(services)
	S = services
	pcall(function()
		store = DataStoreService:GetDataStore("GuardianRising_Friends_v1")
	end)
end

function FriendService.Start()
	Players.PlayerRemoving:Connect(function(player)
		near[player], busy[player] = nil, nil
		for other, list in pairs(near) do
			if list[player] then
				list[player] = nil
				show(other)
			end
		end
	end)
	task.spawn(function()
		local round = 0
		while true do
			task.wait(5)
			round += 1
			for player in pairs(table.clone(near)) do
				local data = S.Data.Get(player)
				if data and data.friends.by > 0 and not data.friends.paid and data.bestStage >= F.island then
					task.spawn(arrived, player, data)
				end
				if data and round % 18 == 0 then -- somebody may have become a friend in the meantime
					task.spawn(meet, player)
				end
				if data and round % 60 == 0 and data.friends.got < F.invites then
					task.spawn(look, player)
				end
			end
		end
	end)
end

return FriendService
