-- ServerScriptService.Server.Services.SyncService (ModuleScript)
-- Pushes player state to the owning client: a light "stats" packet every tick and a throttled
-- "full" snapshot whenever inventory-style data changes. Also owns leaderstats.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local Forge = require(ReplicatedStorage.Shared.Forge)

local SyncService = {}

local S
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local dirty = {}

function SyncService.Init(services)
	S = services
end

function SyncService.MarkDirty(player)
	dirty[player] = true
end

function SyncService.Fx(player, kind, ...)
	if player and player.Parent then
		Remotes.Fx:FireClient(player, kind, ...)
	end
end

function SyncService.FxAll(kind, ...)
	Remotes.Fx:FireAllClients(kind, ...)
end

-- Everyone near a position except one player (used for other players' swings).
function SyncService.FxNear(position, radius, except, kind, ...)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= except then
			local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - position).Magnitude < radius then
				Remotes.Fx:FireClient(p, kind, ...)
			end
		end
	end
end

-- Everyone near a position, the player included.
function SyncService.FxAllNear(position, radius, kind, ...)
	SyncService.FxNear(position, radius, nil, kind, ...)
end

function SyncService.Toast(player, text, kind)
	SyncService.Fx(player, "Toast", text, kind or "info")
end

function SyncService.SendFull(player)
	local data = S.Data.Get(player)
	if not data then
		return
	end
	dirty[player] = nil
	local session = S.Session[player]
	local shown = table.clone(data)
	shown.draws = nil -- the History page asks for them
	shown.receipts = nil -- nobody's business but the server's
	Remotes.Sync:FireClient(player, "full", {
		data = shown, store = S.Store.List(player), restricted = S.Store.Restricted(player),
		gifts = session and session.gifts,
		playtime = session and session.playtime or 0,
		sessionOnly = S.Data.IsSessionOnly(player),
		serverTime = os.time(),
	})
	SyncService.UpdatePublic(player, data)
end

function SyncService.SendStats(player, data, breakdown)
	local session = S.Session[player]
	Remotes.Sync:FireClient(player, "stats", {
		chi = data.chi, xp = data.xp, level = data.level,
		coins = data.coins, relics = data.relics, rebirths = data.rebirths, souls = data.souls, dust = data.dust, mats = data.mats, forgeDay = data.forgeDay, goal = data.goal,
		rank = data.rank, rankXp = data.rankXp, bond = data.bond, season = data.season, world = data.world, seals = data.seals, sealsPaid = data.sealsPaid, pearls = data.pearls, pearlsPaid = data.pearlsPaid, rest = data.rest,
		potions = data.potions, quests = data.quests, stats = data.stats, friends = data.friends, mult = breakdown,
		playtime = session and session.playtime or 0, serverTime = os.time(),
	})
	SyncService.UpdateLeaderstats(player, data)
end

-- Attributes every client reads to draw this player's guardian, beast, summons and title.
function SyncService.UpdatePublic(player, data)
	local summons = {}
	for _, key in ipairs(data.equipped) do
		local summon = data.summons[key]
		if summon then
			table.insert(summons, summon.id .. (summon.gilded and ":g" or ""))
		end
	end
	local Formulas = require(ReplicatedStorage.Shared.Formulas)
	local Config = require(ReplicatedStorage.Shared.Config)
	local title
	if data.title == "auto" then
		title = Formulas.bestTitle(data)
	elseif data.title ~= "none" then
		title = Config.TitleById[data.title]
	end
	local function set(name, value)
		if player:GetAttribute(name) ~= value then
			player:SetAttribute(name, value)
		end
	end
	set("Guardian", data.guardian)
	set("AwakenLevel", Formulas.awakenLevel(data, data.guardian))
	-- (a stage an admin tries on belongs to the guardian it was tried on, and to nobody else)
	local trial = S.Session[player]
	set("GuardianStage", trial and trial.stage and trial.stageOf == data.guardian and trial.stage or Formulas.form(data, data.guardian))
	set("Beast", data.beast)
	set("Eye", data.eye)
	local bare = data.settings.showGear == false
	for slot, name in pairs({ weapon = "Weapon", crown = "Crown" }) do
		set(name, bare and "" or Forge.Text(data, slot))
	end
	set("Summons", table.concat(summons, ","))
	set("Title", title and title.id or "")
	set("Level", data.level)
	set("Rebirths", data.rebirths)
	set("Rank", data.rank)
	set("World", Formulas.worldMax(data))
	set("DuelPoints", data.duel.points)
end

function SyncService.UpdateLeaderstats(player, data)
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Chi.Value = Format.num(data.chi)
		ls.Coins.Value = Format.num(data.coins)
		ls.Rebirths.Value = data.rebirths
	end
end

function SyncService.CreateLeaderstats(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, def in ipairs({ { "StringValue", "Chi" }, { "StringValue", "Coins" }, { "IntValue", "Rebirths" } }) do
		local v = Instance.new(def[1])
		v.Name = def[2]
		v.Parent = ls
	end
	ls.Parent = player
end

function SyncService.Start()
	Players.PlayerRemoving:Connect(function(player)
		dirty[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.2)
			for player in pairs(dirty) do
				if player.Parent then
					SyncService.SendFull(player)
				else
					dirty[player] = nil
				end
			end
		end
	end)
end

return SyncService
