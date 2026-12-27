-- ServerScriptService.Server.Services.StoreService (ModuleScript)
-- Everything sold for Robux. Products are found by name (Shared.Gate), so there are no ids to type in.
-- A purchase is handed out exactly once: the receipt is written into the same save as the goods, and Roblox is told
-- "granted" only after that save has really been stored. Until then Roblox keeps the receipt and asks again.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Gate = require(ReplicatedStorage.Shared.Gate)
local Updates = require(ReplicatedStorage.Shared.Updates)

local StoreService = {}
local S
local byKey, byId = {}, {} -- key -> { id, price }, product id -> definition
local restricted = {} -- [player] = true / false once Roblox has answered
local trading = {} -- [player] = true when Roblox allows them to trade
local lastLook = -1e9
local KEEP = 200 -- receipts remembered per save

function StoreService.Init(services)
	S = services
end

local function plain(name)
	return string.lower((string.gsub(tostring(name), "%s+", " "))):match("^%s*(.-)%s*$")
end

local function offer(def, id, price)
	byKey[def.key] = { id = id, price = price }
	byId[id] = def
end

-- Looks up what the game sells. Safe to call often: it asks Roblox at most once a minute.
function StoreService.Look()
	if os.clock() - lastLook < 60 then
		return
	end
	lastLook = os.clock()
	local names = {}
	for _, p in ipairs(Gate.Products) do
		names[plain(p.name)] = p
	end
	pcall(function()
		local pages = MarketplaceService:GetDeveloperProductsAsync()
		while true do
			for _, row in ipairs(pages:GetCurrentPage()) do
				local def = names[plain(row.Name or row.name or "")]
				local id = tonumber(row.ProductId or row.DeveloperProductId or row.productId)
				if def and id then
					local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, Enum.InfoType.Product)
					if ok and info and plain(info.Name) == plain(def.name) then
						if info.IsForSale ~= false then
							offer(def, id, info.PriceInRobux or row.PriceInRobux)
						end
					elseif not ok and row.PriceInRobux then
						offer(def, id, row.PriceInRobux)
					end
				end
			end
			if pages.IsFinished then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	-- ids written by hand in Shared.Updates, should Roblox ever change its list
	for key, id in pairs(Updates.Products or {}) do
		local def = Gate.ProductByKey[key]
		if def and not byKey[key] then
			local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, Enum.InfoType.Product)
			if ok and info and info.IsForSale ~= false then
				offer(def, id, info.PriceInRobux)
			end
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		S.Sync.MarkDirty(p)
	end
end

-- May this player trade? Moon Pearls can be bought, so what players own counts as paid for. Unknown counts as "may not".
function StoreService.MayTrade(player)
	return trading[player] == true
end

-- May this player not buy random items? Unknown counts as "may not".
function StoreService.Restricted(player)
	return restricted[player] ~= false
end

local function ask(player)
	for _ = 1, 3 do
		local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
		if not player.Parent then
			return
		end
		if ok and type(info) == "table" then
			restricted[player] = info.ArePaidRandomItemsRestricted == true
			trading[player] = info.IsPaidItemTradingAllowed == true
			S.Sync.MarkDirty(player)
			return
		end
		task.wait(5)
	end
end

-- Why something cannot be bought by this player right now; nil when it can.
local function blocked(player, data, def)
	if def.random and StoreService.Restricted(player) then
		return "Not available in your region"
	elseif def.perk and data.perks[def.perk] or def.once and data.bought[def.key] then
		return "Already yours"
	elseif def.contract and S.Gate.Full(data, def.contract == "LIMITED" and Gate.LimitedNow(os.time()) or def.contract) then
		return "It has every star already"
	end
	return nil
end

-- What the store window shows: only what can really be bought.
function StoreService.List(player)
	local data = S.Data.Get(player)
	local list = {}
	for _, def in ipairs(Gate.Products) do
		local o = byKey[def.key]
		local why = blocked(player, data, def)
		if o and (not why or why == "Already yours") then
			table.insert(list, { key = def.key, id = o.id, price = o.price, owned = why ~= nil or nil, double = def.double and (data.bought[def.key] or 0) == 0 or nil })
		end
	end
	return list
end

function StoreService.Buy(player, key)
	local data = S.Data.Get(player)
	local def = type(key) == "string" and Gate.ProductByKey[key]
	local o = def and byKey[def.key]
	if not o then
		return false, "Not on sale right now"
	end
	local why = blocked(player, data, def)
	if why then
		return false, why
	end
	if S.Data.IsSessionOnly(player) and not RunService:IsStudio() then
		return false, "Your save is not connected. Please rejoin first"
	end
	if def.contract == "LIMITED" then
		-- the one on offer now, even if the weeks change while the window is open
		data.wantLimited = Gate.LimitedNow(os.time())
	end
	local ok = pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, player, o.id)
	return ok, not ok and "The purchase window could not be opened" or nil
end

local function hand(player, data, def)
	if def.perk then
		if data.perks[def.perk] then
			data.dust += 5000 -- bought twice, from two servers at once
		end
		data.perks[def.perk] = true
	elseif def.contract == "LIMITED" then
		local id = data.wantLimited
		S.Gate.Contract(player, data, Config.GuardianIndex[id] and id or Gate.LimitedNow(os.time()))
	elseif def.contract then
		S.Gate.Contract(player, data, def.contract)
	elseif def.blessing then
		S.Gate.Bless(player, data)
	end
	if def.pearls then
		-- the first time a pack is bought it holds twice as many
		S.Gate.Give(data, def.pearls * (def.double and (data.bought[def.key] or 0) == 0 and 2 or 1), true)
	end
	for _, g in ipairs(def.gives or {}) do
		if g.sealsPaid then
			data.sealsPaid += g.sealsPaid
		else
			S.Reward.Grant(player, g)
		end
	end
	data.bought[def.key] = (data.bought[def.key] or 0) + 1
	S.Sync.Fx(player, "Bought", def.key)
	S.Sync.MarkDirty(player)
	S.Stage.Refresh(player)
end

local function forget(receipts)
	local n, oldest, at = 0, nil, math.huge
	for id, t in pairs(receipts) do
		n += 1
		if t < at then
			oldest, at = id, t
		end
	end
	if n > KEEP then
		receipts[oldest] = nil
	end
end

function StoreService.Receipt(info)
	local WAIT = Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local data = player and S.Data.Get(player)
	if not data or not S.Session[player] then
		return WAIT
	end
	local alone = S.Data.IsSessionOnly(player)
	if alone and not RunService:IsStudio() then
		return WAIT -- nothing can be stored right now; Roblox asks again next time they join
	end
	local id = tostring(info.PurchaseId)
	if not data.receipts[id] then
		if not byId[info.ProductId] then
			lastLook = -1e9
			StoreService.Look()
		end
		local def = byId[info.ProductId]
		if not def then
			return WAIT
		end
		-- both in the same breath: goods and receipt are stored together or not at all
		data.receipts[id] = os.time()
		hand(player, data, def)
		forget(data.receipts)
	end
	if alone or S.Data.SaveNow(player) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return WAIT
end

function StoreService.OnProfileLoaded(player)
	task.spawn(ask, player)
end

function StoreService.Start()
	MarketplaceService.ProcessReceipt = StoreService.Receipt
	Players.PlayerRemoving:Connect(function(player)
		restricted[player], trading[player] = nil, nil
	end)
	task.spawn(function()
		while true do
			StoreService.Look()
			task.wait(next(byKey) and 900 or 120)
		end
	end)
end

-- Tests and Studio only: pretends that Roblox sells these.
function StoreService.Fake(list)
	byKey, byId = {}, {}
	for key, id in pairs(list) do
		offer(Gate.ProductByKey[key], id, Gate.ProductByKey[key].robux)
	end
end

return StoreService
