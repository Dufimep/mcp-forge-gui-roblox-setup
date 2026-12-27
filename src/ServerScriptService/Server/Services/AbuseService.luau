-- ServerScriptService.Server.Services.AbuseService (ModuleScript)
-- Events an admin starts for every server. The server that hears the admin checks who is asking (AdminService.Run), then tells the
-- others: a message for those that run, a record for those that start later. Studio keeps everything to itself.
-- What is on stands on the Workspace as attributes "Abuse_<id>" = when it ends (os.time), so every player sees it, newcomers too.
local MessagingService = game:GetService("MessagingService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Abuse = require(ReplicatedStorage.Shared.Abuse)

local AbuseService = {}
local S
local TOPIC, STORE = "GuardianRising_Abuse", "GuardianRising_Abuse"
local on = {} -- [id] = when it ends
local lastGift, turn = 0, 0
local lonely = RunService:IsStudio()

AbuseService.Version = 0 -- grows whenever something begins or ends (LiveService.Event)

function AbuseService.Init(services)
	S = services
end

function AbuseService.Factor(kind)
	local f = 1
	for id in pairs(on) do
		f *= Abuse.ById[id][kind] or 1
	end
	return f
end
function AbuseService.Active()
	return next(on) ~= nil
end

local function put(id, ends, by)
	local def = Abuse.ById[id]
	local now = os.time()
	if not def or type(ends) ~= "number" or ends ~= ends then
		return
	end
	ends = math.min(math.floor(ends), now + Abuse.Minutes[#Abuse.Minutes] * 60)
	if ends > now then
		local fresh = not on[id]
		on[id] = ends
		workspace:SetAttribute("Abuse_" .. id, ends)
		if fresh then
			lastGift = os.clock() - (def.gift or 0) + 5
			S.Sync.FxAll("Abuse", id, ends, type(by) == "string" and string.sub(by, 1, 30) or nil)
		end
	elseif on[id] then
		on[id] = nil
		workspace:SetAttribute("Abuse_" .. id, nil)
		S.Sync.FxAll("AbuseOver", id)
	else
		return
	end
	AbuseService.Version += 1
	for _, p in ipairs(Players:GetPlayers()) do
		S.Sync.MarkDirty(p)
	end
end

-- What another server says. Nothing in it is trusted: only known events, never longer than they may last.
function AbuseService.Hear(data)
	if type(data) == "table" and type(data.id) == "string" then
		put(data.id, data.ends, data.by)
	end
end

local function tell(message)
	if lonely then
		return
	end
	task.spawn(function()
		pcall(function()
			MessagingService:PublishAsync(TOPIC, message)
		end)
	end)
	task.spawn(function()
		pcall(function()
			local map = MemoryStoreService:GetHashMap(STORE)
			if message.ends > os.time() then
				map:SetAsync(message.id, message, message.ends - os.time())
			else
				map:RemoveAsync(message.id)
			end
		end)
	end)
end

-- From AdminService alone, which has checked who asks. minutes: 0 ends it.
function AbuseService.Set(player, id, minutes)
	local def = type(id) == "string" and Abuse.ById[id]
	if not def then
		return false, "Unknown event"
	elseif minutes ~= 0 and not table.find(Abuse.Minutes, minutes) then
		return false, "Pick 5, 10 or 30 minutes"
	end
	local n = 0
	for other in pairs(on) do
		n += other ~= id and 1 or 0
	end
	if minutes > 0 and n >= Abuse.Most then
		return false, "Only " .. Abuse.Most .. " at the same time. Stop one first"
	elseif minutes == 0 and not on[id] then
		return false, "It is not running"
	end
	local message = { id = id, ends = minutes > 0 and os.time() + minutes * 60 or 0, by = player.DisplayName }
	put(id, message.ends, message.by)
	tell(message)
	return true, minutes > 0 and def.name .. " for " .. minutes .. " minutes" .. (lonely and " (Studio: only here)" or " on every server") or def.name .. " stopped"
end

local function rain()
	turn = turn % #Abuse.Rain + 1
	for _, p in ipairs(Players:GetPlayers()) do
		if S.Data.Get(p) and S.Session[p] then
			S.Sync.Fx(p, "Rain", S.Reward.Grant(p, Abuse.Rain[turn]))
			S.Sync.MarkDirty(p)
		end
	end
end

function AbuseService.Start()
	if not lonely then
		task.spawn(function()
			pcall(function()
				MessagingService:SubscribeAsync(TOPIC, function(m)
					AbuseService.Hear(m.Data)
				end)
			end)
			-- a server that starts in the middle of it reads what is on; looked at again now and then, should a message be lost
			while true do
				pcall(function()
					local map = MemoryStoreService:GetHashMap(STORE)
					for _, def in ipairs(Abuse.List) do
						local x = map:GetAsync(def.id)
						if x then
							AbuseService.Hear(x)
						end
					end
				end)
				task.wait(120)
			end
		end)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.time()
			for id, ends in pairs(table.clone(on)) do
				local def = Abuse.ById[id]
				if now >= ends then
					put(id, 0)
				elseif def.gift and os.clock() - lastGift >= def.gift then
					lastGift = os.clock()
					local ok, err = pcall(rain)
					if not ok then
						warn("[Abuse] rain: " .. tostring(err))
					end
				elseif def.call and now % 10 == 0 then
					pcall(S.Titan.Hurry)
				end
			end
		end
	end)
end

return AbuseService
