-- StarterPlayer.StarterPlayerScripts.Client.State (ModuleScript)
-- Last synced player state plus simple change signals. Every other client module reads from here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local State = { data = nil, mult = nil, gifts = nil, playtime = 0, sessionOnly = false, stage = nil, clock = 0, store = {}, restricted = true }

local listeners = {} -- [name] = { fn }
function State.On(name, fn)
	listeners[name] = listeners[name] or {}
	table.insert(listeners[name], fn)
end
function State.Emit(name, ...)
	for _, fn in ipairs(listeners[name] or {}) do
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[State] " .. name .. " listener:", err)
		end
	end
end

-- Server time estimate in seconds (os.time based).
function State.Now()
	return os.time() + State.clock
end

-- Calls the server; failures come back as a toast.
function State.Request(...)
	local ok, a, b = pcall(function(...)
		return Remotes.Request:InvokeServer(...)
	end, ...)
	if not ok then
		State.Emit("Toast", "Connection problem, try again", "bad")
		return false
	end
	if a == false and b then
		State.Emit("Toast", b, "bad")
	elseif a and type(b) == "string" then
		State.Emit("Toast", b, "good")
	end
	return a, b
end

function State.Start()
	Remotes.Sync.OnClientEvent:Connect(function(kind, packet)
		if kind == "full" then
			State.data = packet.data
			State.gifts = packet.gifts
			State.playtime = packet.playtime
			State.sessionOnly = packet.sessionOnly
			State.clock = packet.serverTime - os.time()
			State.store = packet.store or {} -- what can really be bought for Robux right now
			State.restricted = packet.restricted ~= false -- no paid random items where this player lives
			State.Emit("Full", State.data)
		elseif kind == "stats" and State.data then
			local d = State.data
			for _, key in ipairs({ "chi", "xp", "level", "coins", "relics", "rebirths", "potions", "quests", "stats", "souls", "dust", "mats", "forgeDay", "goal", "rank", "rankXp", "bond", "season", "world", "seals", "sealsPaid", "pearls", "pearlsPaid", "rest" }) do
				d[key] = packet[key]
			end
			State.mult = packet.mult
			State.playtime = packet.playtime
			State.Emit("Stats", d, packet.mult)
		end
	end)
	task.spawn(function()
		while not State.data do
			pcall(function()
				Remotes.Request:InvokeServer("Ready")
			end)
			task.wait(0.6)
		end
	end)
end

return State
