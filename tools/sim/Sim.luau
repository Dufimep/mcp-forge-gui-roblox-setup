-- Test-only: runs the whole game (server + client) inside the edit DataModel on a virtual clock.
-- Remotes, DataStores, players, tweens and frame signals are simulated; instances and maths are the engine's own.
local Sim = {}
local realTask, realOs = task, os
local TweenService = game:GetService("TweenService")
local Http = game:GetService("HttpService")
local root = script.Parent

local now, frame = 0, 0
local base = workspace:GetServerTimeNow()
local baseOs = realOs.time()
Sim.errors, Sim.warns, Sim.wire = {}, {}, {}
Sim.studio, Sim.touch, Sim.sent = true, false, {}
Sim.frameMax, Sim.frameSum, Sim.frames = 0, 0, 0

local function note(list, msg, trace)
	msg = tostring(msg)
	local e = list[msg]
	if e then
		e.n += 1
	else
		list[msg] = { n = 1, trace = trace, at = now }
	end
end
Sim.note = note

-- threads -------------------------------------------------------------------------------------------------
local queue, dead = {}, setmetatable({}, { __mode = "k" })
local function resume(co, ...)
	if dead[co] or coroutine.status(co) == "dead" then
		return
	end
	local r = table.pack(coroutine.resume(co, ...))
	if not r[1] then
		note(Sim.errors, r[2], debug.traceback(co))
	end
end
local function spawn(f, ...)
	local co = type(f) == "thread" and f or coroutine.create(f)
	resume(co, ...)
	return co
end
local seq = 0
local function at(t, co, ...)
	seq += 1
	table.insert(queue, { t = t, co = co, args = table.pack(...), seq = seq, born = now })
	return co
end
Sim.task = {
	wait = function(n)
		local co = coroutine.running()
		at(now + math.max(n or 0, 1e-6), co)
		return coroutine.yield()
	end,
	spawn = spawn,
	defer = function(f, ...)
		return at(now, type(f) == "thread" and f or coroutine.create(f), ...)
	end,
	delay = function(n, f, ...)
		return at(now + math.max(n or 0, 1e-6), type(f) == "thread" and f or coroutine.create(f), ...)
	end,
	cancel = function(co)
		dead[co] = true
	end,
	synchronize = function() end,
	desynchronize = function() end,
}
Sim.os = setmetatable({
	clock = function()
		return now
	end,
	time = function(t)
		return t and realOs.time(t) or baseOs + math.floor(now)
	end,
	date = realOs.date,
}, { __index = realOs })
function Sim.time()
	return base + now
end
function Sim.now()
	return now
end
function Sim.skip(seconds) -- jump the calendar without running frames
	baseOs += seconds
	base += seconds
end
Sim.warn = function(...)
	local t = {}
	for i = 1, select("#", ...) do
		t[i] = tostring((select(i, ...)))
	end
	note(Sim.warns, table.concat(t, " "))
end

-- signals ----------------------------------------------------------------------------------------------------
local Signal = {}
Signal.__index = Signal
local function signal()
	return setmetatable({ list = {} }, Signal)
end
function Signal:Connect(f)
	assert(type(f) == "function", "Connect needs a function")
	local c = { f = f, Connected = true }
	function c.Disconnect()
		c.Connected = false
	end
	table.insert(self.list, c)
	return c
end
function Signal:Once(f)
	local c
	c = self:Connect(function(...)
		c.Disconnect()
		f(...)
	end)
	return c
end
function Signal:Wait()
	local co = coroutine.running()
	local c
	c = self:Connect(function(...)
		c.Disconnect()
		resume(co, ...)
	end)
	return coroutine.yield()
end
function Signal:Fire(...)
	local live = {}
	for _, c in ipairs(self.list) do
		if c.Connected then
			table.insert(live, c)
		end
	end
	self.list = live
	for _, c in ipairs(table.clone(live)) do
		if c.Connected then
			spawn(c.f, ...)
		end
	end
end
Sim.signal = signal
local held = {}
function Sim.on(inst, name)
	if typeof(inst) ~= "Instance" then
		return inst[name]
	end
	local _ = (inst :: any)[name] -- must be a real event
	held[inst] = held[inst] or {}
	held[inst][name] = held[inst][name] or signal()
	return held[inst][name]
end
function Sim.fire(inst, name, ...)
	local s = held[inst] and held[inst][name]
	if s then
		s:Fire(...)
		return true
	end
	return false
end

-- remotes: arguments are copied the way the network does it ---------------------------------------------------
local function copy(v, path, seen)
	local ty = typeof(v)
	if ty == "table" then
		if getmetatable(v) and getmetatable(v).isPlayer then
			return v
		end
		seen = seen or {}
		if seen[v] then
			note(Sim.wire, "cyclic table in " .. path)
			return nil
		end
		seen[v] = true
		local c, strings, nums, max = {}, 0, 0, 0
		for k, x in pairs(v) do
			if type(k) == "number" then
				nums += 1
				max = math.max(max, k)
			else
				strings += 1
			end
			c[k] = copy(x, path .. "." .. tostring(k), seen)
		end
		if nums > 0 and strings > 0 then
			note(Sim.wire, "mixed keys in " .. path)
		elseif nums > 0 and max ~= nums then
			note(Sim.wire, "array with holes in " .. path)
		end
		seen[v] = nil
		return c
	elseif ty == "function" or ty == "thread" then
		note(Sim.wire, ty .. " sent in " .. path)
		return nil
	elseif ty == "number" and v ~= v then
		note(Sim.wire, "NaN sent in " .. path)
	end
	return v
end
local function pack(name, ...)
	local a = table.pack(...)
	for i = 1, a.n do
		a[i] = copy(a[i], name .. ":" .. (type(a[1]) == "string" and a[1] or "") .. "#" .. i)
	end
	return a
end
Sim.got = setmetatable({}, { __mode = "k" })
local function event(name)
	local r = { OnServerEvent = signal(), OnClientEvent = signal(), Name = name }
	function r:FireClient(player, ...)
		assert(player, "FireClient without a player")
		local a = pack(name, ...)
		local kind = name .. ":" .. tostring(a[1])
		Sim.sent[kind] = (Sim.sent[kind] or 0) + 1
		if player == Sim.me then
			at(now + 0.02, coroutine.create(function()
				r.OnClientEvent:Fire(table.unpack(a, 1, a.n))
			end))
		else -- what the others are told: Sim.got[player][kind] = { times, last arguments }
			local g = Sim.got[player] or {}
			Sim.got[player] = g
			local k = tostring(a[1])
			g[k] = { (g[k] and g[k][1] or 0) + 1, a }
		end
	end
	function r:FireAllClients(...)
		for _, p in ipairs(Sim.players) do
			r:FireClient(p, ...)
		end
	end
	function r:FireServer(...)
		local a = pack(name, ...)
		at(now + 0.02, coroutine.create(function()
			r.OnServerEvent:Fire(Sim.me, table.unpack(a, 1, a.n))
		end))
	end
	return r
end
local remotes = { Sync = event("Sync"), Fx = event("Fx"), Combat = event("Combat"), Motion = event("Motion"), Request = { Name = "Request" } }
function remotes.Request:InvokeServer(...)
	local a = pack("Request", ...)
	Sim.task.wait(0.02)
	local r = pack("Reply " .. tostring(a[1]), remotes.Request.OnServerInvoke(Sim.me, table.unpack(a, 1, a.n)))
	Sim.task.wait(0.02)
	return table.unpack(r, 1, r.n)
end
function remotes:WaitForChild(n)
	return remotes[n]
end
Sim.remotes = remotes

-- players -------------------------------------------------------------------------------------------------------
Sim.players = {}
local PlayerMethods = {}
local function character(player, pos)
	local m = Instance.new("Model")
	m.Name = player.Name
	local function limb(name, size, cf)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.CanCollide = name, size, cf, false
		p.Parent = m
		return p
	end
	local V = Vector3.new
	local o = CFrame.new(pos)
	local hrp = limb("HumanoidRootPart", V(2, 2, 1), o)
	hrp.Transparency = 1
	local P = { HumanoidRootPart = hrp }
	for _, d in ipairs({
		{ "LowerTorso", V(2, 0.4, 1), 0, -0.8, "HumanoidRootPart", "Root" }, { "UpperTorso", V(2, 1.6, 1), 0, 0.2, "LowerTorso", "Waist" }, { "Head", V(1.2, 1.2, 1.2), 0, 1.6, "UpperTorso", "Neck" },
		{ "RightUpperArm", V(1, 1.2, 1), 1.5, 0.4, "UpperTorso", "RightShoulder" }, { "RightLowerArm", V(1, 1, 1), 1.5, -0.4, "RightUpperArm", "RightElbow" }, { "RightHand", V(1, 0.3, 1), 1.5, -0.95, "RightLowerArm", "RightWrist" },
		{ "LeftUpperArm", V(1, 1.2, 1), -1.5, 0.4, "UpperTorso", "LeftShoulder" }, { "LeftLowerArm", V(1, 1, 1), -1.5, -0.4, "LeftUpperArm", "LeftElbow" }, { "LeftHand", V(1, 0.3, 1), -1.5, -0.95, "LeftLowerArm", "LeftWrist" },
		{ "RightUpperLeg", V(1, 1.2, 1), 0.5, -1.4, "LowerTorso", "RightHip" }, { "RightLowerLeg", V(1, 1.2, 1), 0.5, -2.2, "RightUpperLeg", "RightKnee" }, { "RightFoot", V(1, 0.3, 1), 0.5, -2.85, "RightLowerLeg", "RightAnkle" },
		{ "LeftUpperLeg", V(1, 1.2, 1), -0.5, -1.4, "LowerTorso", "LeftHip" }, { "LeftLowerLeg", V(1, 1.2, 1), -0.5, -2.2, "LeftUpperLeg", "LeftKnee" }, { "LeftFoot", V(1, 0.3, 1), -0.5, -2.85, "LeftLowerLeg", "LeftAnkle" },
	}) do
		local p = limb(d[1], d[2], o * CFrame.new(d[3], d[4], 0))
		P[d[1]] = p
		local j = Instance.new("Motor6D")
		j.Name, j.Part0, j.Part1 = d[6], P[d[5]], p
		local at = ({ Root = V(0, -1, 0), Waist = V(0, -0.6, 0), Neck = V(0, 1, 0), Shoulder = V(1.25, 0.8, 0), Elbow = V(1.5, 0, 0), Wrist = V(1.5, -0.8, 0), Hip = V(0.5, -0.9, 0), Knee = V(0.5, -1.8, 0), Ankle = V(0.5, -2.7, 0) })[(string.gsub(string.gsub(d[6], "^Right", ""), "^Left", ""))]
		at = V(d[3] < 0 and -at.X or at.X, at.Y, at.Z)
		j.C0, j.C1 = P[d[5]].CFrame:ToObjectSpace(o * CFrame.new(at)), p.CFrame:ToObjectSpace(o * CFrame.new(at))
		j.Parent = p
	end
	for _, n in ipairs({ { "RightHand", "RightGripAttachment" }, { "LeftHand", "LeftGripAttachment" }, { "UpperTorso", "BodyBackAttachment" } }) do
		local a = Instance.new("Attachment")
		a.Name = n[2]
		a.Parent = P[n[1]]
	end
	local h = Instance.new("Humanoid")
	h.RigType = Enum.HumanoidRigType.R15
	h.HipHeight = 2
	h.MaxHealth, h.Health = 100, 100
	h.Parent = m
	m.PrimaryPart = hrp
	m.Parent = workspace
	return m
end
local PM = { isPlayer = true }
function PM.__index(p, k)
	local d = rawget(p, "_d")
	if d[k] ~= nil then
		return d[k]
	end
	if PlayerMethods[k] then
		return PlayerMethods[k]
	end
	local c = d.host:FindFirstChild(k)
	if c then
		return c
	end
	if k == "Character" or k == "Parent" then
		return nil
	end
	error(k .. " is not a valid member of Player (simulated)", 2)
end
function PM.__newindex(p, k, v)
	rawget(p, "_d")[k] = v
end
function PM.__tostring(p)
	return rawget(p, "_d").Name
end
Sim.friends = {} -- "small id:large id" = true
function PlayerMethods:IsFriendsWithAsync(id)
	Sim.task.wait(0.05)
	local a = rawget(self, "_d").UserId
	return Sim.friends[math.min(a, id) .. ":" .. math.max(a, id)] == true
end
function PlayerMethods:GetJoinData()
	return rawget(self, "_d").join or {}
end
function PlayerMethods:GetAttribute(n)
	return self._d.attrs[n]
end
function PlayerMethods:SetAttribute(n, v)
	local d = self._d
	if d.attrs[n] ~= v then
		-- same type rules as the engine
		d.host:SetAttribute(n, v)
		d.attrs[n] = v
		if d.sig[n] then
			at(now, coroutine.create(function()
				d.sig[n]:Fire()
			end))
		end
	end
end
function PlayerMethods:GetAttributes()
	return table.clone(self._d.attrs)
end
function PlayerMethods:GetAttributeChangedSignal(n)
	local d = self._d
	d.sig[n] = d.sig[n] or signal()
	return d.sig[n]
end
function PlayerMethods:FindFirstChild(n)
	return self._d.host:FindFirstChild(n)
end
function PlayerMethods:WaitForChild(n)
	return self._d.host:FindFirstChild(n)
end
function PlayerMethods:IsA(c)
	return c == "Player" or c == "Instance"
end
function PlayerMethods:GetRankInGroup()
	return 0
end
function PlayerMethods:Kick(m)
	self._d.kicked = m
	Sim.leave(self)
end
function PlayerMethods:GetMouse()
	return { Hit = CFrame.new(), Move = signal() }
end
function Sim.host(p)
	return p._d.host
end

local Players = { PlayerAdded = signal(), PlayerRemoving = signal() }
function Players:GetPlayers()
	return table.clone(Sim.players)
end
function Players:GetPlayerByUserId(id)
	for _, p in ipairs(Sim.players) do
		if p.UserId == id then
			return p
		end
	end
	return nil
end
function Players:GetPlayerFromCharacter(c)
	for _, p in ipairs(Sim.players) do
		if p.Character == c then
			return p
		end
	end
	return nil
end
function Players:GetNameFromUserIdAsync(id)
	return "User" .. id
end
Sim.Players = Players
function Sim.make(name, id)
	local host = Instance.new("Folder")
	host.Name = "Player_" .. name
	host.Parent = root
	local gui = Instance.new("Folder")
	gui.Name = "PlayerGui"
	gui.Parent = host
	return setmetatable({ _d = { Name = name, DisplayName = name, UserId = id, LocaleId = SimArgs and table.find(SimArgs, "id-id") and "id-id" or "en-us", Parent = "Players", host = host, attrs = {}, sig = {}, CharacterAdded = signal(), CharacterRemoving = signal(), Idled = signal(), CameraMinZoomDistance = 0.5, CameraMaxZoomDistance = 128 } }, PM)
end
function Sim.click(b)
	assert(b, "no such button")
	return Sim.fire(b, "Activated")
end
function Sim.join(p, pos)
	table.insert(Sim.players, p)
	Players.PlayerAdded:Fire(p)
	Sim.spawnChar(p, pos)
end
function Sim.spawnChar(p, pos)
	local old = p.Character
	if old then
		p._d.CharacterRemoving:Fire(old)
		old:Destroy()
	end
	p._d.Character = character(p, pos or Vector3.new(0, 4, 0))
	p._d.CharacterAdded:Fire(p.Character)
end
function Sim.leave(p)
	local i = table.find(Sim.players, p)
	if i then
		Players.PlayerRemoving:Fire(p)
		table.remove(Sim.players, i)
		p._d.Parent = nil
		if p.Character then
			p.Character:Destroy()
			p._d.Character = nil
		end
	end
end

-- services --------------------------------------------------------------------------------------------------------
local Run = { RenderStepped = signal(), Heartbeat = signal(), PreSimulation = signal(), Stepped = signal(), PostSimulation = signal(), PreRender = signal() }
local binds = {}
function Run:BindToRenderStep(name, order, f)
	binds[name] = { order = order, f = f }
end
function Run:UnbindFromRenderStep(name)
	binds[name] = nil
end
function Run:IsStudio()
	return Sim.studio
end
function Run:IsServer()
	return true
end
function Run:IsClient()
	return true
end
function Run:IsRunning()
	return true
end

local tweens = {}
local Tween = {}
function Tween:Create(obj, info, goals)
	assert(typeof(obj) == "Instance", "TweenService:Create needs an Instance")
	local tw = { Completed = signal(), PlaybackState = Enum.PlaybackState.Begin, Instance = obj }
	for k, v in pairs(goals) do
		local cur = (obj :: any)[k] -- errors on a wrong property name
		assert(typeof(cur) == typeof(v), "tween " .. k .. ": " .. typeof(cur) .. " to " .. typeof(v))
	end
	function tw:Play()
		tw.from = {}
		for k in pairs(goals) do
			tw.from[k] = (obj :: any)[k]
		end
		tw.t0 = now + info.DelayTime
		tw.PlaybackState = Enum.PlaybackState.Playing
		tweens[tw] = true
	end
	function tw:Cancel()
		if tweens[tw] then
			tweens[tw] = nil
			tw.PlaybackState = Enum.PlaybackState.Cancelled
			tw.Completed:Fire(tw.PlaybackState)
		end
	end
	tw.Pause, tw.Destroy = tw.Cancel, tw.Cancel
	function tw.step()
		local a = info.Time <= 0 and 1 or math.clamp((now - tw.t0) / info.Time, 0, 1)
		local loops = info.RepeatCount
		if loops ~= 0 and now > tw.t0 then
			local raw = (now - tw.t0) / math.max(1e-3, info.Time)
			if loops < 0 or raw < loops + 1 then
				a = raw % 1
				if info.Reverses and math.floor(raw) % 2 == 1 then
					a = 1 - a
				end
			end
		end
		local e = TweenService:GetValue(a, info.EasingStyle, info.EasingDirection)
		for k, g in pairs(goals) do
			local f = tw.from[k]
			local ty = typeof(g)
			local v = g
			if ty == "number" then
				v = f + (g - f) * e
			elseif ty == "Color3" or ty == "Vector3" or ty == "Vector2" or ty == "UDim2" or ty == "CFrame" then
				v = f:Lerp(g, e)
			end
			local ok, err = pcall(function()
				(obj :: any)[k] = v
			end)
			if not ok then
				note(Sim.errors, "tween: " .. tostring(err))
			end
		end
		if a >= 1 and loops == 0 then
			tweens[tw] = nil
			tw.PlaybackState = Enum.PlaybackState.Completed
			tw.Completed:Fire(tw.PlaybackState)
		end
	end
	return tw
end
function Tween:GetValue(...)
	return TweenService:GetValue(...)
end

-- DataStores: kept as JSON, the way the real ones do
Sim.disk, Sim.failStore = {}, false
local Data = {}
function Data:GetDataStore(name)
	if Sim.noStore then
		error("You must publish this place to the web to access DataStore.")
	end
	Sim.disk[name] = Sim.disk[name] or {}
	local d = Sim.disk[name]
	local s = {}
	local function check()
		Sim.task.wait(0.05)
		if Sim.failStore then
			error("502: API Services rejected request with error (simulated outage)")
		end
	end
	function s:GetAsync(k)
		check()
		return d[k] and Http:JSONDecode(d[k])
	end
	function s:SetAsync(k, v)
		check()
		d[k] = Http:JSONEncode(v)
	end
	function s:UpdateAsync(k, f)
		check()
		local v = f(d[k] and Http:JSONDecode(d[k]) or nil)
		if v ~= nil then
			d[k] = Http:JSONEncode(v)
		end
		return v
	end
	return s
end
function Data:GetOrderedDataStore(name)
	Sim.disk["o_" .. name] = Sim.disk["o_" .. name] or {}
	local d = Sim.disk["o_" .. name]
	local s = {}
	function s:SetAsync(k, v)
		assert(type(v) == "number" and v % 1 == 0 and math.abs(v) < 2 ^ 63, "ordered store needs an integer, got " .. tostring(v))
		d[k] = v
	end
	function s:UpdateAsync(k, f)
		local v = f(d[k])
		if v ~= nil then
			s:SetAsync(k, v)
		end
	end
	function s:GetSortedAsync(asc, size)
		local l = {}
		for k, v in pairs(d) do
			table.insert(l, { key = k, value = v })
		end
		table.sort(l, function(a, b)
			return (a.value < b.value) == asc
		end)
		return { IsFinished = true, GetCurrentPage = function()
			return table.move(l, 1, math.min(size, #l), 1, {})
		end }
	end
	return s
end

local UIS = { TouchTap = signal(), InputBegan = signal(), InputEnded = signal(), InputChanged = signal(), KeyboardEnabled = true, TouchEnabled = false, MouseEnabled = true, GamepadEnabled = false, PreferredInput = Enum.PreferredInput and Enum.PreferredInput.KeyboardAndMouse, MouseBehavior = Enum.MouseBehavior.Default, last = Enum.UserInputType.Keyboard }
function UIS:GetFocusedTextBox()
	return nil
end
function UIS:GetLastInputType()
	return UIS.last
end
function UIS:GetMouseLocation()
	return Vector2.new(400, 200)
end
function UIS:IsKeyDown()
	return false
end
Sim.UIS = UIS
function Sim.key(name, up)
	local i = { KeyCode = Enum.KeyCode[name], UserInputType = Enum.UserInputType.Keyboard, UserInputState = up and Enum.UserInputState.End or Enum.UserInputState.Begin }
	UIS[up and "InputEnded" or "InputBegan"]:Fire(i, false)
end
function Sim.mouse(up)
	UIS[up and "InputEnded" or "InputBegan"]:Fire({ KeyCode = "none", UserInputType = Enum.UserInputType.MouseButton1, UserInputState = Enum.UserInputState.Begin, Position = Vector3.new(400, 200, 0) }, false)
end

local RS = game:GetService("ReplicatedStorage")
local rsProxy = setmetatable({}, { __index = function(_, k)
	if k == "Shared" then
		return root.Shared
	elseif k == "Remotes" then
		return remotes
	elseif k == "WaitForChild" or k == "FindFirstChild" then
		return function(_, n)
			return n == "Shared" and root.Shared or n == "Remotes" and remotes or RS:FindFirstChild(n)
		end
	end
	return (RS :: any)[k]
end })
local quiet = setmetatable({}, { __index = function()
	return function() end
end })
-- Roblox's shop: what it sells (Sim.shop.items), what players were asked (asked), and how a paid receipt arrives (pay)
local Shop = { items = {}, asked = {}, moved = {}, serial = 0, policy = {}, fail = false }
Sim.shop = Shop
local Market = {}
function Market:GetDeveloperProductsAsync()
	assert(not Shop.fail, "HTTP 503")
	local rows = {}
	for _, i in ipairs(Shop.items) do
		table.insert(rows, { Name = i.name, ProductId = i.id, PriceInRobux = i.price })
	end
	local at = 0
	local pages = { IsFinished = false }
	function pages:GetCurrentPage()
		return table.move(rows, at + 1, math.min(#rows, at + 5), 1, {})
	end
	function pages:AdvanceToNextPageAsync()
		at += 5
		pages.IsFinished = at + 5 >= #rows
	end
	pages.IsFinished = #rows <= 5
	return pages
end
function Market:GetProductInfoAsync(id)
	for _, i in ipairs(Shop.items) do
		if i.id == id then
			return { Name = i.name, PriceInRobux = i.price, IsForSale = i.sale ~= false }
		end
	end
	error("no such product")
end
function Market:PromptProductPurchase(player, id)
	table.insert(Shop.asked, { player = player, id = id })
end
function Shop.pay(player, id, purchase)
	Shop.serial += 1
	return Market.ProcessReceipt({ PlayerId = player.UserId, PurchaseId = purchase or "p" .. Shop.serial, ProductId = id, CurrencySpent = 1, PlaceIdWherePurchased = 0 })
end
local Policy = {}
function Policy:GetPolicyInfoForPlayerAsync(player)
	local r = Shop.policy[player.Name]
	assert(r ~= "error", "HTTP 500")
	return { ArePaidRandomItemsRestricted = r == true, IsPaidItemTradingAllowed = Shop.noTrade ~= player.Name }
end
local Travel = {}
function Travel:TeleportAsync(place, list, options)
	table.insert(Shop.moved, { place = place, list = list, options = options })
end
local services = { MarketplaceService = Market, PolicyService = Policy, TeleportService = Travel, Players = Players, RunService = Run, TweenService = Tween, DataStoreService = Data, UserInputService = UIS, ReplicatedStorage = rsProxy, ContentProvider = setmetatable({ PreloadAsync = function(_, list, done) -- everything is there at once
	for _, x in ipairs(done and list or {}) do done(typeof(x) == "Instance" and x.Image or x, Enum.AssetFetchStatus.Success) end
end }, { __index = quiet }), StarterGui = quiet, SocialService = quiet, ContextActionService = quiet, GuiService = { TouchControlsEnabled = true, GetGuiInset = function() return Vector2.new(0, 36), Vector2.zero end, IsTenFootInterface = function() return false end } }
Sim.closers = {}
Sim.game = setmetatable({ JobId = "sim-1", CreatorId = 0, CreatorType = Enum.CreatorType.User, PlaceId = 0 }, { __index = function(t, k)
	if k == "GetService" then
		return function(_, n)
			return services[n] or game:GetService(n)
		end
	elseif k == "BindToClose" then
		return function(_, f)
			table.insert(Sim.closers, f)
		end
	elseif k == "IsLoaded" then
		return function()
			return true
		end
	end
	return services[k] or (game :: any)[k]
end })
Sim.named = {}
Sim.Instance = setmetatable({ new = function(class, parent)
	if class == "TeleportOptions" then
		return { SetTeleportData = function(self, data)
			self.data = data
		end }
	end
	if class == "BindableEvent" then
		local s = signal()
		return { Event = s, Fire = function(_, ...)
			s:Fire(...)
		end }
	elseif class == "BindableFunction" then
		return setmetatable({}, { __newindex = function(t, k, v)
			rawset(t, k, v)
			if k == "Name" then
				Sim.named[v] = t
			end
		end })
	end
	return Instance.new(class, parent)
end }, { __index = Instance })
function Sim.debug(...)
	return Sim.named.StudioDebug.OnInvoke(...)
end

-- frames ------------------------------------------------------------------------------------------------------------
function Sim.step(dt)
	local c0 = realOs.clock()
	now += dt
	frame += 1
	for tw in pairs(table.clone(tweens)) do
		tw.step()
	end
	Run.PreRender:Fire(dt)
	local order = {}
	for _, b in pairs(binds) do
		table.insert(order, b)
	end
	table.sort(order, function(a, b)
		return a.order < b.order
	end)
	for _, b in ipairs(order) do
		spawn(b.f, dt)
	end
	Run.RenderStepped:Fire(dt)
	for _ = 1, 4 do
		local due, later = {}, {}
		for _, e in ipairs(queue) do
			table.insert(e.t <= now and due or later, e)
		end
		if #due == 0 then
			break
		end
		queue = later
		table.sort(due, function(a, b)
			return a.t < b.t or (a.t == b.t and a.seq < b.seq)
		end)
		for _, e in ipairs(due) do
			if e.args.n > 0 then
				resume(e.co, table.unpack(e.args, 1, e.args.n))
			else
				resume(e.co, now - e.born)
			end
		end
	end
	Run.Stepped:Fire(now, dt)
	Run.PreSimulation:Fire(dt)
	Run.PostSimulation:Fire(dt)
	Run.Heartbeat:Fire(dt)
	local cost = realOs.clock() - c0
	Sim.frameMax = math.max(Sim.frameMax, cost)
	Sim.frameSum += cost
	Sim.frames += 1
end
-- runs `seconds` of game time; stops early when the real-time budget is spent. Returns the time actually run.
function Sim.run(seconds, budget, dt)
	local c0, stop, t0 = realOs.clock(), now + seconds, now
	dt = dt or 1 / 30
	while now < stop - 1e-4 do
		Sim.step(dt)
		if budget and realOs.clock() - c0 > budget then
			break
		end
	end
	return now - t0
end
-- run a function as a game thread until it returns (or `max` seconds pass)
function Sim.go(f, max, budget)
	local done, res = false, nil
	spawn(function()
		res = table.pack(f())
		done = true
	end)
	local c0, stop = realOs.clock(), now + (max or 10)
	while not done and now < stop do
		Sim.step(1 / 30)
		if budget and realOs.clock() - c0 > budget then
			return "budget"
		end
	end
	if not done then
		return "timeout"
	end
	return table.unpack(res, 1, res.n)
end

function Sim.report(clear)
	local out = {}
	for title, l in pairs({ ERROR = Sim.errors, WARN = Sim.warns, WIRE = Sim.wire }) do
		for m, e in pairs(l) do
			local tr = e.trace and tostring(e.trace):gsub("ServerStorage%.SimRun%.", ""):gsub("\n", " < ") or ""
			table.insert(out, string.format("%s x%d @%.1f %s %s", title, e.n, e.at, (m:gsub("ServerStorage%.SimRun%.", "")), tr:sub(1, 420)))
		end
		if clear then
			table.clear(l)
		end
	end
	return out
end

-- place clean-up: remember what existed, remove everything the run added
local WATCH = { workspace, game:GetService("Lighting"), game:GetService("SoundService"), RS }
local LIGHT = { "ClockTime", "Brightness", "OutdoorAmbient", "Ambient", "ExposureCompensation", "FogEnd", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ColorShift_Top", "ColorShift_Bottom", "GeographicLatitude" }
function Sim.snapshot()
	local set = {}
	for _, w in ipairs(WATCH) do
		for _, d in ipairs(w:GetDescendants()) do
			set[d] = true
		end
	end
	local L = game:GetService("Lighting")
	local light, fx = {}, {}
	for _, k in ipairs(LIGHT) do
		light[k] = (L :: any)[k]
	end
	for _, c in ipairs(L:GetChildren()) do
		fx[c] = {}
		for _, k in ipairs({ "Enabled", "TintColor", "Brightness", "Contrast", "Saturation", "Color", "Decay", "Density", "Intensity", "Size", "Threshold", "Haze", "Glare" }) do
			local ok, v = pcall(function()
				return (c :: any)[k]
			end)
			if ok then
				fx[c][k] = v
			end
		end
	end
	Sim.snap = { set = set, light = light, fx = fx, attrs = workspace:GetAttributes(), cam = workspace.CurrentCamera.CFrame, camType = workspace.CurrentCamera.CameraType, fov = workspace.CurrentCamera.FieldOfView }
end
function Sim.leftovers()
	local n, names = 0, {}
	for _, w in ipairs(WATCH) do
		for _, d in ipairs(w:GetDescendants()) do
			if not Sim.snap.set[d] then
				n += 1
				local p = d.Parent
				if p and Sim.snap.set[p] or p == w then
					local k = d.ClassName .. " " .. d.Name .. " in " .. p.Name
					names[k] = (names[k] or 0) + 1
				end
			end
		end
	end
	return n, names
end
function Sim.clean()
	local s = Sim.snap
	for _, w in ipairs(WATCH) do
		for _, d in ipairs(w:GetDescendants()) do
			if not s.set[d] then
				pcall(d.Destroy, d)
			end
		end
	end
	local L = game:GetService("Lighting")
	for k, v in pairs(s.light) do
		(L :: any)[k] = v
	end
	for c, props in pairs(s.fx) do
		for k, v in pairs(props) do
			pcall(function()
				(c :: any)[k] = v
			end)
		end
	end
	for k in pairs(workspace:GetAttributes()) do
		workspace:SetAttribute(k, s.attrs[k])
	end
	local cam = workspace.CurrentCamera
	cam.CameraType, cam.CFrame, cam.FieldOfView = s.camType, s.cam, s.fov
end

return Sim
