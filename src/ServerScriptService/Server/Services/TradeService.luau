-- ServerScriptService.Server.Services.TradeService (ModuleScript)
-- Two players on one server swap things. The client only ever says "put this in", "ready" and "seal it"; what is there, what may
-- go and what it becomes is looked up here. Every change of either side takes both back to the start, and a "ready" counts only
-- for the very deal it was given to (its number travels with it). Nothing moves until every check has passed, and between the
-- first thing taken and the last one given nothing waits, so no thing can be in two bags or in none.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Trade = require(ReplicatedStorage.Shared.Trade)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local Potions = require(ReplicatedStorage.Shared.Potions)

local TradeService = {}
local S
local trades = {} -- [player] = { a, b, offer = { [player] = { { key, count } } }, ready = {}, sure = {}, v, at, both }
local asks = {} -- [player] = { [who asked] = until when }
local rest = {} -- [who asked] = { [player] = when they may ask again }

local function other(t, player)
	return t.a == player and t.b or t.a
end
function TradeService.With(player)
	local t = trades[player]
	return t and other(t, player) or nil
end

-- Why this player cannot trade at the moment; nil when they can. you: the sentence is for themselves
local function stops(player, you)
	local data = S.Data.Get(player)
	local name = you and "You" or player.DisplayName
	if not data or not S.Session[player] then
		return (you and "Your save is" or name .. "'s save is") .. " still loading"
	elseif not S.Data.CanTrade(player) then
		return you and "Saving is not possible right now, so trading rests" or name .. " can't trade right now"
	elseif not S.Store.MayTrade(player) then
		return you and "Trading is not available for your account or region" or name .. " can't trade"
	elseif data.bestStage < Trade.Need then
		return (you and "Clear" or name .. " has to clear") .. " Island " .. Trade.Need .. " first"
	elseif S.Stage.InRun(player) or S.Duel.Busy(player) then
		return you and "Finish the fight first" or name .. " is in a fight"
	end
	return nil
end

-- What one side has put in, looked up afresh in their save.
local function offerOf(t, player)
	local data = S.Data.Get(player)
	local list = {}
	for _, e in ipairs(t.offer[player]) do
		local x = data and Trade.Look(data, e.key)
		if x and x.n >= e.count then
			x.count = e.count
			table.insert(list, x)
		end
	end
	return list
end

local function publish(t)
	local a, b = offerOf(t, t.a), offerOf(t, t.b)
	for _, p in ipairs({ t.a, t.b }) do
		local o = other(t, p)
		S.Sync.Fx(p, "Trade", {
			id = o.UserId, name = o.DisplayName, v = t.v, mine = p == t.a and a or b, theirs = p == t.a and b or a,
			ready = t.ready[p] == true, theirReady = t.ready[o] == true, sure = t.sure[p] == true, theirSure = t.sure[o] == true,
			wait = math.max(0, Trade.Cool - (os.clock() - t.at)), last = t.both and math.max(0, Trade.Last - (os.clock() - t.both)) or nil,
		})
	end
end

-- Something is different now: whoever was ready has to look again.
local function changed(t)
	t.v += 1
	t.at, t.both = os.clock(), nil
	table.clear(t.ready)
	table.clear(t.sure)
	publish(t)
end

local function over(t, why, by)
	trades[t.a], trades[t.b] = nil, nil
	for _, p in ipairs({ t.a, t.b }) do
		if p.Parent then
			p:SetAttribute("Trading", nil)
			S.Sync.Fx(p, "Trade", nil)
			if why and p ~= by then
				S.Sync.Toast(p, why, "info")
			end
		end
	end
end

local function playerById(userId)
	return type(userId) == "number" and userId == userId and Players:GetPlayerByUserId(userId) or nil
end

local function begin(a, b)
	local t = { a = a, b = b, offer = { [a] = {}, [b] = {} }, ready = {}, sure = {}, v = 1, at = os.clock() }
	trades[a], trades[b] = t, t
	a:SetAttribute("Trading", true)
	b:SetAttribute("Trading", true)
	publish(t)
end

function TradeService.Ask(player, userId)
	local target = playerById(userId)
	if not target or target == player then
		return false, "That player is not here any more"
	end
	local why = stops(player, true) or stops(target)
	if why then
		return false, why
	elseif trades[player] then
		return false, "Finish your trade first"
	elseif trades[target] then
		return false, target.DisplayName .. " is trading with somebody"
	elseif S.Data.Get(target).settings.tradeAsk == false then
		return false, target.DisplayName .. " is not taking trades"
	end
	local now = os.clock()
	if asks[player] and (asks[player][target] or 0) > now then
		return TradeService.Answer(player, target.UserId, true)
	end
	rest[player] = rest[player] or {}
	if (rest[player][target] or 0) > now then
		return false, "You just asked " .. target.DisplayName .. ". Give them a moment"
	end
	rest[player][target] = now + Trade.Again
	asks[target] = asks[target] or {}
	asks[target][player] = now + Trade.Ask
	S.Sync.Fx(target, "TradeAsk", { id = player.UserId, name = player.DisplayName, seconds = Trade.Ask })
	return true, "Trade offered to " .. target.DisplayName
end

function TradeService.Answer(player, userId, yes)
	local from = playerById(userId)
	local list = asks[player]
	local till = from and list and list[from]
	if not till then
		return false, "That invitation is over"
	end
	list[from] = nil
	if till < os.clock() then
		return false, "Too late: the invitation ran out"
	elseif not yes then
		rest[from] = rest[from] or {}
		rest[from][player] = os.clock() + Trade.No
		S.Sync.Toast(from, player.DisplayName .. " would rather not trade now", "info")
		return true
	end
	local why = stops(player, true) or stops(from)
	if why then
		return false, why
	elseif trades[player] or trades[from] then
		return false, trades[player] and "Finish your trade first" or from.DisplayName .. " is trading with somebody"
	end
	begin(from, player)
	return true
end

-- How many of something are on your side from now on; 0 takes it back.
function TradeService.Put(player, key, count)
	local t = trades[player]
	if not t then
		return false, "You are not trading"
	elseif type(key) ~= "string" or type(count) ~= "number" or count ~= count or count < 0 or count > 1e9 then
		return false, "Not possible"
	end
	count = math.floor(count)
	local mine = t.offer[player]
	local at
	for i, e in ipairs(mine) do
		at = e.key == key and i or at
	end
	if count == 0 then
		if not at then
			return false, "It is not in there"
		end
		table.remove(mine, at)
		changed(t)
		return true
	end
	local x, why = Trade.Look(S.Data.Get(player), key)
	if not x then
		return false, why
	elseif count > x.n then
		return false, "You only have " .. x.n
	elseif not Trade.Fits(S.Data.Get(other(t, player)), x) then
		return false, other(t, player).DisplayName .. " has not come far enough to use it"
	elseif not at and #mine >= Trade.Most then
		return false, "Only " .. Trade.Most .. " things at once"
	end
	if at then
		if mine[at].count == count then
			return true
		end
		mine[at].count = count
	else
		table.insert(mine, { key = key, count = count })
	end
	changed(t)
	return true
end

-- v: the number of the deal they are looking at
function TradeService.Ready(player, on, v)
	local t = trades[player]
	if not t then
		return false, "You are not trading"
	elseif not on then
		if t.ready[player] or t.both then
			t.both = nil
			table.clear(t.ready)
			table.clear(t.sure)
			publish(t)
		end
		return true
	elseif v ~= t.v then
		return false, "The deal just changed. Look again"
	elseif os.clock() - t.at < Trade.Cool - 0.35 then
		return false, "Take a moment to look at it"
	elseif #t.offer[t.a] + #t.offer[t.b] == 0 then
		return false, "Nothing has been put in yet"
	end
	t.ready[player] = true
	if t.ready[t.a] and t.ready[t.b] and not t.both then
		t.both = os.clock()
	end
	publish(t)
	return true
end

local function size(list)
	local n = 0
	for _ in pairs(list) do
		n += 1
	end
	return n
end
-- Room for what comes, after what goes has gone. nil when there is; otherwise what is full.
local function room(data, gives, gets)
	local n = { gear = size(data.gear.made), jewel = size(data.talismans) }
	for _, x in ipairs(gives) do
		n[x.kind] = (n[x.kind] or 0) - 1
	end
	for _, x in ipairs(gets) do
		n[x.kind] = (n[x.kind] or 0) + 1
		if x.kind == "flask" then
			local have = data.flasks[x.id] or 0
			for _, y in ipairs(gives) do
				have -= y.key == x.key and y.count or 0
			end
			if have + x.count > Potions.Most then
				return "flasks"
			end
		end
	end
	return n.gear > Forge.MostMade and "rack" or n.jewel > Talismans.Bag and "jewel bag" or nil
end

local function take(data, x)
	if x.kind == "gear" then
		data.gear.made[x.id] = nil
	elseif x.kind == "jewel" then
		data.talismans[x.id] = nil
	elseif x.kind == "mat" then
		data.mats[x.id] -= x.count
	else
		data.flasks[x.id] -= x.count
	end
end
local function give(data, x)
	if x.kind == "gear" then
		data.gear.made["x" .. data.gear.next] = x.item
		data.gear.next += 1
	elseif x.kind == "jewel" then
		data.talismans["t" .. data.nextTalisman] = x.item
		data.nextTalisman += 1
	elseif x.kind == "mat" then
		S.Forge.Add(data, x.id, x.count)
	else
		data.flasks[x.id] = (data.flasks[x.id] or 0) + x.count
	end
end

local function swap(t)
	local a, b = t.a, t.b
	local why = stops(a) or stops(b)
	if why then
		over(t, why)
		return false, why
	end
	local da, db = S.Data.Get(a), S.Data.Get(b)
	local ga, gb = offerOf(t, a), offerOf(t, b)
	if #ga ~= #t.offer[a] or #gb ~= #t.offer[b] then -- something was used up or put on in the meantime
		changed(t)
		return false, "Something in it is gone"
	end
	for _, side in ipairs({ { ga, db, b }, { gb, da, a } }) do
		for _, x in ipairs(side[1]) do
			if not Trade.Fits(side[2], x) then
				changed(t)
				return false, side[3].DisplayName .. " can't use all of it yet"
			end
		end
	end
	local full = room(da, ga, gb)
	local who = full and a or b
	full = full or room(db, gb, ga)
	if full then
		changed(t)
		S.Sync.Toast(a, who.DisplayName .. "'s " .. full .. " is full", "bad")
		S.Sync.Toast(b, who.DisplayName .. "'s " .. full .. " is full", "bad")
		return false
	end
	for _, x in ipairs(ga) do
		take(da, x)
	end
	for _, x in ipairs(gb) do
		take(db, x)
	end
	for _, x in ipairs(ga) do
		give(db, x)
	end
	for _, x in ipairs(gb) do
		give(da, x)
	end
	da.stats.trades += 1
	db.stats.trades += 1
	over(t)
	S.Sync.Fx(a, "TradeDone", b.DisplayName, gb)
	S.Sync.Fx(b, "TradeDone", a.DisplayName, ga)
	for _, p in ipairs({ a, b }) do
		S.Loot.Changed(p)
		task.spawn(S.Data.SaveNow, p)
	end
	return true
end

function TradeService.Seal(player, v)
	local t = trades[player]
	if not t then
		return false, "You are not trading"
	elseif not t.both or v ~= t.v then
		return false, "The deal just changed. Look again"
	elseif os.clock() - t.both < Trade.Last - 0.35 then
		return false, "Take a moment to look at it"
	end
	t.sure[player] = true
	if t.sure[t.a] and t.sure[t.b] then
		return swap(t)
	end
	publish(t)
	return true
end

function TradeService.Leave(player)
	local t = trades[player]
	if not t then
		return false
	end
	over(t, player.DisplayName .. " ended the trade", player)
	return true
end

function TradeService.Init(services)
	S = services
end

function TradeService.Start()
	Players.PlayerRemoving:Connect(function(player)
		if trades[player] then
			over(trades[player], player.DisplayName .. " left the game", player)
		end
		asks[player], rest[player] = nil, nil
		for _, list in pairs({ asks, rest }) do
			for _, x in pairs(list) do
				x[player] = nil
			end
		end
	end)
	-- a fight, a lost save or a thing that is no longer there
	task.spawn(function()
		while true do
			task.wait(0.5)
			local seen = {}
			for _, t in pairs(table.clone(trades)) do
				if not seen[t] then
					seen[t] = true
					local why = stops(t.a) or stops(t.b)
					if why then
						over(t, why)
					else
						local gone = false
						for _, p in ipairs({ t.a, t.b }) do
							local mine, data = t.offer[p], S.Data.Get(p)
							for i = #mine, 1, -1 do
								local x = Trade.Look(data, mine[i].key)
								if not x or x.n < mine[i].count then
									table.remove(mine, i)
									gone = true
								end
							end
						end
						if gone then
							changed(t)
						end
					end
				end
			end
		end
	end)
end

return TradeService
