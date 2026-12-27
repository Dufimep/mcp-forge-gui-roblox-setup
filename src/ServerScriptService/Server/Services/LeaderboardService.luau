-- ServerScriptService.Server.Services.LeaderboardService (ModuleScript)
-- Five global boards (OrderedDataStore). When DataStores are off the boards show this server's players.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)

local LeaderboardService = {}
local S
local REFRESH = 60
local SCALE = 1e9 -- big numbers are stored as log10 so they fit an integer

local BOARDS = {
	{ id = "Chi", get = function(d) return d.chi end, log = true, show = Format.num },
	{ id = "Coins", version = "_v2", get = function(d) return d.stats.coinsEarned end, log = true, show = Format.num },
	{ id = "Rebirths", get = function(d) return d.rebirths end, show = function(v) return tostring(v) end },
	{ id = "Duels", get = function(d) return d.duel.points end, show = function(v) return Config.DuelRank(v).name .. "  " .. v end },
	{ id = "Islands", get = function(d) return d.bestStage + (Formulas.worldMax(d) - 1) * 1000 end, show = function(v) return v >= 1000 and "World " .. v // 1000 + 1 .. "  island " .. v % 1000 or "Island " .. v end },
	{ id = "Playtime", get = function(d) return d.stats.playtime end, show = function(v) return math.floor(v / 60) .. "m" end },
}
local stores = {}
local names = {}

function LeaderboardService.Init(services)
	S = services
	for _, b in ipairs(BOARDS) do
		local ok, store = pcall(function()
			return DataStoreService:GetOrderedDataStore("GuardianRising_LB_" .. b.id .. (b.version or "_v1"))
		end)
		if ok then
			stores[b.id] = store
		end
	end
end

local function nameOf(id)
	if names[id] then
		return names[id]
	end
	local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, id)
	names[id] = ok and name or ("Player " .. id)
	return names[id]
end

local function render(board, rows)
	local folder = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Boards")
	local part = folder and folder:FindFirstChild(board.id)
	local gui = part and part:FindFirstChild("Gui")
	local list = gui and gui:FindFirstChild("List")
	if not list then
		return
	end
	for i = 1, 10 do
		local row = list:FindFirstChild("Row" .. i)
		if row then
			local r = rows[i]
			row.Visible = r ~= nil
			if r then
				row.Who.AutoLocalize, row.Value.AutoLocalize = false, false -- names and numbers are not translated
				row.Who.Text = r.name
				row.Value.Text = board.show(r.value)
			end
		end
	end
end

local function localRows(board)
	local rows = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local d = S.Data.Get(p)
		if d then
			table.insert(rows, { name = p.DisplayName, value = board.get(d) })
		end
	end
	table.sort(rows, function(a, b)
		return a.value > b.value
	end)
	return rows
end

local function refresh(board)
	local store = stores[board.id]
	local rows
	if store then
		pcall(function()
			for _, p in ipairs(Players:GetPlayers()) do
				local d = S.Data.Get(p)
				-- saves boosted from the admin panel stay off the global boards
				if d and p.UserId > 0 and not d.boosted and not S.Data.IsSessionOnly(p) and not S.Data.IsProtected(p) then
					local v = math.max(0, board.get(d))
					store:SetAsync(tostring(p.UserId), board.log and math.floor(math.log10(v + 1) * SCALE) or math.floor(v))
				end
			end
			local page = store:GetSortedAsync(false, 10):GetCurrentPage()
			rows = {}
			for _, entry in ipairs(page) do
				local v = entry.value
				if board.log then
					v = 10 ^ (v / SCALE) - 1
				end
				table.insert(rows, { name = nameOf(tonumber(entry.key)), value = v })
			end
		end)
	end
	if not rows or #rows == 0 then
		rows = localRows(board)
	end
	render(board, rows)
end

function LeaderboardService.Start()
	task.spawn(function()
		task.wait(4)
		while true do
			for _, board in ipairs(BOARDS) do
				refresh(board)
			end
			task.wait(REFRESH)
		end
	end)
end

return LeaderboardService
