-- ServerScriptService.Server.Services.GuideService (ModuleScript)
-- Everything that teaches a new player, judged here and never by the client.
--   The first steps (Shared.Tutorial.Steps): each pays once in a life. Whoever took steps before they paid anything gets it
--     all at the next visit.
--   The training isle (Shared.Tutorial.Lessons): an island of its own behind the lobby. Every pupil has a field of their own
--     (StageService), so many may learn there at once without disturbing each other. Nobody can fall on it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Tutorial = require(ReplicatedStorage.Shared.Tutorial)

local GuideService = {}
local S
local pupils = {} -- [player] = { n = lesson, a, b = how far, t0, rest = until when the praise lasts, run, ... }
local MID, SPOTS, IDS = Tutorial.Isle, Tutorial.Spots, Tutorial.Lessons
local REST = 1.5 -- between two lessons
local ready = false

function GuideService.Init(services)
	S = services
end

-- The first steps ------------------------------------------------------------------------------------------------------------
-- Coins are paid as written, however far somebody has come (Grant would let them grow with the islands).
local function give(player, data, def)
	local words = {}
	if def.coins then
		data.coins += def.coins
		data.stats.coinsEarned += def.coins
		table.insert(words, "+" .. def.coins .. " Coins")
	end
	local rest = S.Reward.Grant(player, { seals = def.seals, pearls = def.pearls })
	if rest ~= "" then
		table.insert(words, rest)
	end
	return table.concat(words, "  ")
end

local function pay(player, data, to)
	local sum, any = {}, false
	for i = data.guide.paid + 1, to do
		for key, n in pairs(Tutorial.Steps[i].pay) do
			sum[key] = (sum[key] or 0) + n
			any = true
		end
	end
	data.guide.paid = math.max(data.guide.paid, to)
	return any and give(player, data, sum) or nil
end

function GuideService.Step(player, step)
	local d = S.Data.Get(player)
	if type(step) ~= "number" or step ~= d.tutorial + 1 or not Tutorial.Steps[step] or not Tutorial.Done(d, step) then
		return false
	end
	d.tutorial = step
	local text = pay(player, d, step)
	S.Friend.Step(player, step + 1)
	S.Sync.Fx(player, "TutorialPaid", step, text)
	S.Sync.MarkDirty(player)
	return true
end

-- The film about the aim of the game has been shown (or skipped).
function GuideService.Film(player)
	S.Data.Get(player).guide.film = true
	S.Sync.MarkDirty(player)
	return true
end

-- What the coach has shown once and need not show again. Nothing hangs on it but his words.
function GuideService.Tip(player, id)
	if type(id) ~= "string" or not Tutorial.Tips[id] then
		return false
	end
	S.Data.Get(player).guide.tips[id] = true
	S.Sync.MarkDirty(player)
	return true
end

function GuideService.OnProfileLoaded(player, data)
	data.tutorial = math.clamp(math.floor(data.tutorial), 0, Tutorial.Count)
	if data.guide.paid < data.tutorial then
		local text = pay(player, data, data.tutorial)
		task.delay(9, function()
			if text and player.Parent then
				S.Sync.Toast(player, "For the quests you had already done: " .. text, "good")
			end
		end)
	end
end

-- The isle ---------------------------------------------------------------------------------------------------------------------
-- Put together from what already stands on the map: the first island, the straw men, the bell, the great gate.
local function yaw(v)
	return math.atan2(-v.X, -v.Z)
end
local function build()
	local map = workspace:WaitForChild("Map", 20)
	local stage, straw, bell, boss = map.Stages.Stage1, map.Training.dummy, map.AwakenArea, map.BossArea
	local isle = Instance.new("Folder")
	isle.Name = "Tutorial"
	-- a move that takes `from`, looking along `way`, to `spot` of the isle, looking along `to`
	local function mover(from, way, spot, to)
		return CFrame.new(MID + spot) * CFrame.Angles(0, yaw(to) - yaw(way), 0) * CFrame.new(-from)
	end
	local function take(src, move)
		local c = src:Clone()
		if c:IsA("Model") then
			c:PivotTo(move * c:GetPivot())
		elseif c:IsA("BasePart") then
			c.CFrame = move * c.CFrame
		end
		c.Parent = isle
		return c
	end
	local function spotOf(o)
		return (o:IsA("Model") and o:GetPivot() or o.CFrame).Position
	end
	local function flat(v)
		return Vector3.new(v.X, 0, v.Z)
	end
	-- the land: without its veil, its claim pad and the bridge that led to it; no bamboo where something stands
	local center = Config.StageCenter(1)
	local move = mover(center, Config.StageDir(1), Vector3.zero, Vector3.new(0, 0, -1))
	local SKIP = { Veil = true, Pad = true, PadRim = true, Deck = true, Planks = true, Rail = true }
	local KEEP = { { SPOTS.stones, 23 }, { SPOTS.altar - Vector3.new(21, 0, 0), 22 }, { SPOTS.gate - Vector3.new(0, 0, 16), 20 }, { SPOTS.arrive, 12 } }
	local function land(folder)
		for _, c in ipairs(folder:GetChildren()) do
			if c:IsA("Folder") then
				land(c)
			elseif (c:IsA("Model") or c:IsA("BasePart")) and not SKIP[c.Name] then
				local at = (move * CFrame.new(spotOf(c))).Position - MID
				local fits = at.Z < 63 or c.Name == "gate_bamboo"
				if c:IsA("Model") and (string.find(c.Name, "tree") or string.find(c.Name, "rocks")) then
					for _, k in ipairs(KEEP) do
						fits = fits and flat(at - k[1]).Magnitude > k[2]
					end
				end
				if fits then
					-- the two lamps beside the arrival stood right before the eye of who arrives
					local near = c.Name == "lamp" and at.Z > 44
					take(c, near and CFrame.new(0, 0, -21) * move or move)
				end
			end
		end
	end
	land(stage)
	for _, z in ipairs({ -62, 62 }) do -- where the bridges were
		local wall = Instance.new("Part")
		wall.Name, wall.Anchored, wall.Transparency, wall.Size = "Wall", true, 1, Vector3.new(44, 40, 2)
		wall.CFrame = CFrame.new(MID + Vector3.new(0, 16, z))
		wall.Parent = isle
	end
	-- the straw men and their circle
	local from = flat(straw.Zone.Position)
	move = mover(from, from, SPOTS.stones, Vector3.xAxis)
	local zone
	for _, c in ipairs(straw:GetChildren()) do
		if c:IsA("Model") or c:IsA("BasePart") then
			local n = take(c, move)
			zone = n.Name == "Zone" and n or zone
		end
	end
	local function words(pad, title, sub)
		local label = pad and pad:FindFirstChild("Label")
		if label then
			label.Title.Text = title
			label:FindFirstChild(label:FindFirstChild("Sub") and "Sub" or "Name").Text = sub
			local req = label:FindFirstChild("Req")
			if req then
				req.Text = ""
			end
		end
	end
	words(zone, "MORE CHI", "Straw Dummies")
	-- the bell that wakes guardians, and its pad; the great gate, and its pad
	local function house(folder, name, padName, spot, look, far, title, sub, newName)
		local it, pad = folder:FindFirstChild(name), folder:FindFirstChild(padName)
		local at = flat(it:GetPivot().Position)
		local go = mover(at, flat(pad.Position) - at, spot - look * far, look)
		take(it, go)
		for _, c in ipairs(folder:GetChildren()) do
			if c.Name == "Collider" and flat(c.Position - at).Magnitude < 3 then
				take(c, go)
			end
		end
		local p = take(pad, CFrame.new(MID + spot) * CFrame.new(-flat(pad.Position)))
		p.Name = newName
		words(p, title, sub)
		return p
	end
	house(bell, "awakenUp", "Pad", SPOTS.altar, Vector3.xAxis, 21, "AWAKENING BELL", "Coins make your Guardian stronger", "BellPad")
	house(boss, "portal", "PortalPad", SPOTS.gate, Vector3.zAxis, 17, "THE ROAD", "To the lobby, and to the Void Throne", "GatePad")
	isle.Parent = map
	S.Progression.AddZone(zone, 1)
	ready = true
end

function GuideService.On(player)
	return pupils[player] ~= nil
end

local function near(player, spot, r)
	local hrp = S.Stage.RootOf(player)
	local d = hrp and hrp.Position - MID - spot
	return d ~= nil and Vector3.new(d.X, 0, d.Z).Magnitude <= r and math.abs(d.Y) < 14
end
local function wipe(player, my)
	my.run.ground:clear()
	for id in pairs(my.run.enemies) do
		my.run.enemies[id] = nil
		S.Sync.Fx(player, "EnemyDie", { id = id })
	end
end
local STRAW = { Vector3.new(0, 0, -5), Vector3.new(-9, 0, 1), Vector3.new(9, 0, 1) }
local function strawMen(player, my)
	if next(my.run.enemies) == nil then
		for _, p in ipairs(STRAW) do
			S.Stage.SpawnDummy(player, my.run, MID + p)
		end
	end
end
-- foes step out of a rift, a moment after it opens
local function foes(player, my, n, r, chi, frozen)
	local lesson, mobs = my.n, Config.Zones[1].mobs
	for i = 1, n do
		local a = i / n * math.pi * 2 + 0.5
		local p = MID + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		S.Sync.Fx(player, "Rift", p)
		task.delay(0.65, function()
			if pupils[player] == my and my.n == lesson and S.Stage.RunOf(player) == my.run then
				local e = S.Stage.Foe(my.run, mobs[(i - 1) % #mobs + 1], p, chi)
				if frozen then
					e.frozen = os.clock() + 600
				end
			end
		end)
	end
end

-- begin(player, my, data); step(player, my, data, dt) -> how far, of how much
local LESSONS = {
	move = { step = function(player)
		return near(player, SPOTS.ring, 7) and 1 or 0, 1
	end },
	strike = { begin = strawMen, step = function(_, my)
		-- a blow counts when it lands
		if my.run.lastHit and my.run.lastHit ~= my.last then
			my.last = my.run.lastHit
			my.a += 1
		end
		return my.a, 8
	end },
	train = { begin = function(_, my, data)
		my.chi = data.chi
	end, step = function(player, my, _, dt)
		if near(player, SPOTS.stones, 16) then
			my.a += dt
		end
		return my.a, 6
	end },
	tech = { begin = function(player, my, data)
		strawMen(player, my)
		my.n0 = data.stats.techs
	end, step = function(_, my, data)
		return data.stats.techs - my.n0, 1
	end },
	dodge = { begin = function(player, my)
		wipe(player, my)
		my.next, my.lands = os.clock() + 2.2, nil
	end, step = function(player, my)
		-- the ground under the pupil's feet is marked, again and again, until three blows went past
		local now, hrp = os.clock(), S.Stage.RootOf(player)
		if my.lands and now > my.lands then
			my.lands = nil
			my.next = now + 1
			my.a += my.struck and 0 or 1
			S.Sync.Fx(player, "Dodged", not my.struck)
		elseif not my.lands and now >= my.next and my.a < 3 and hrp then
			local p = hrp.Position
			my.struck = false
			my.lands = now + 1.75
			my.run.ground:add({ k = "circle", p = Vector3.new(p.X, MID.Y, p.Z), r = 8.5, t = 1.6, flat = 9, fx = "fire" })
		end
		return my.a, 3
	end },
	fight = { begin = function(player, my, data)
		foes(player, my, 3, 21, math.max(20, data.chi * 0.6))
	end, step = function(_, my)
		return my.felled, 3
	end },
	wear = { begin = function(player, my, data)
		wipe(player, my)
		-- the foes leave a jewel behind: in the bag, not on the body (LootService.Give would put it on), worn by hand
		if next(data.talismans) == nil and not data.guide.jewel and not data.guide.isle then
			data.guide.jewel = true
			local f = Tutorial.FirstJewel
			local item = table.clone(f)
			item.a = { table.clone(f.a[1]) }
			data.talismans["t" .. data.nextTalisman] = item
			data.nextTalisman += 1
			data.stats.talismans += 1
			S.Sync.Fx(player, "Loot", item, MID + Vector3.new(0, 3, 0))
			S.Sync.MarkDirty(player)
		end
		my.can = next(data.talismans) ~= nil and next(data.worn) == nil
		my.gone = os.clock() + 5
	end, step = function(_, my, data)
		if my.can and next(data.talismans) == nil then
			my.can, my.gone = false, os.clock() + 2 -- (broken for its Dust instead)
		end
		local done
		if my.can then
			done = next(data.worn) ~= nil
			if done then
				data.guide.tips.status = true
			end
		else
			done = os.clock() > my.gone -- whoever wears something knows how
		end
		return done and 1 or 0, 1
	end },
	ult = { begin = function(player, my, data)
		foes(player, my, 6, 13, math.max(30, data.chi * 4), true)
		S.Ult.Fill(player)
	end, step = function(player, my)
		local now = os.clock()
		if S.Ult.IsCasting(player) then
			my.cast = now
		elseif not my.cast and S.Ult.Get(player) < Config.Ult.max and now > (my.fill or 0) then
			my.fill = now + 1
			S.Ult.Fill(player) -- (spent on something else)
		end
		return my.cast and now > my.cast + 0.6 and 1 or 0, 1
	end },
	awaken = { begin = function(player, my, data)
		wipe(player, my)
		local id = data.guardian
		my.level = Formulas.awakenLevel(data, id)
		local cost = Formulas.awakenCost(id, my.level, data)
		my.can = my.level < Config.Awaken.maxLevel and not Formulas.awakenGate(data, id) and data.souls >= Formulas.awakenSouls(id, my.level)
			and Formulas.bond(data, id) >= (Config.Bond.awaken[my.level + 1] or 1)
		if my.can and data.coins < cost then
			-- the first awakening is a gift of the isle, once in a life
			if data.guide.isle or cost > 400 then
				my.can = false
			else
				local gift = math.ceil(cost - data.coins)
				data.coins += gift
				S.Sync.Fx(player, "IsleGift", gift)
				S.Sync.MarkDirty(player)
			end
		end
	end, step = function(player, my, data)
		if my.can and data.guardian ~= my.id then
			my.id, my.level = data.guardian, Formulas.awakenLevel(data, data.guardian)
		end
		local done = my.can and Formulas.awakenLevel(data, data.guardian) > my.level or not my.can and near(player, SPOTS.altar, 8)
		return done and 1 or 0, 1
	end },
	road = { step = function(player, my)
		return (my.go or near(player, SPOTS.gate, 7)) and 1 or 0, 1
	end },
}

local function tell(player, my)
	S.Sync.Fx(player, "Lesson", my.n, my.a, my.b, my.can)
end
local function start(player, my, n)
	my.n, my.a, my.b, my.shown, my.rest, my.felled = n, 0, 1, nil, nil, 0
	S.Data.Get(player).guide.at = n
	local l = LESSONS[IDS[n]]
	if l.begin then
		l.begin(player, my, S.Data.Get(player))
	end
	tell(player, my)
end

-- Puts a pupil on the isle with a field of their own, at the lesson they had reached.
local function enter(player, my)
	local spot = my.n == 1 and SPOTS.arrive or SPOTS.ring
	local side = Vector3.new(math.random(-5, 5), 4, math.random(-3, 3)) -- not all on one spot
	S.Stage.Teleport(player, CFrame.lookAt(MID + spot + side, MID + Vector3.new(side.X, 4, -60)))
	local run = S.Stage.NewRun(player, MID)
	run.sandbox, run.gentle = true, true
	run.felled = function(e)
		my.felled += 1
		if e.passive then
			task.delay(2, function()
				if S.Stage.RunOf(player) == run and (IDS[my.n] == "strike" or IDS[my.n] == "tech") then
					S.Stage.SpawnDummy(player, run, e.home)
				end
			end)
		end
	end
	local hurt = run.ctx.hurt
	run.ctx.hurt = function(p, share, z)
		local _, hum = S.Stage.RootOf(p)
		local before = hum and hum.Health
		hurt(p, share, z)
		my.struck = my.struck or before ~= nil and hum.Health < before -- (a shield holds it off: that counts as well)
	end
	my.run = run
	start(player, my, my.n)
end

local function stop(player, home)
	local my = pupils[player]
	pupils[player] = nil
	if my and S.Stage.RunOf(player) == my.run then
		S.Stage.EndRun(player, "sandbox")
	end
	if home then
		S.Stage.ToHub(player)
	end
	S.Sync.Fx(player, "IsleEnd")
end

function GuideService.Begin(player)
	if pupils[player] or not ready then
		return false
	end
	if S.Titan.IsFighter(player) or S.Duel.Busy(player) or S.Stage.InRun(player) or not S.Stage.RootOf(player) then
		return false, "Finish what you are doing first"
	end
	local data = S.Data.Get(player)
	local my = { n = math.clamp(tonumber(data.guide.at) or 1, 1, #IDS) } -- (whoever left in the middle goes on there)
	pupils[player] = my
	S.Sync.Fx(player, "IsleBegin", #IDS)
	enter(player, my)
	return true
end

-- "Let's go!" on the last page
function GuideService.Go(player)
	local my = pupils[player]
	if my and IDS[my.n] == "road" then
		my.go = true
		return true
	end
	return false
end

-- Skipped: it does not come back by itself, and pays nothing.
function GuideService.Leave(player)
	if not pupils[player] then
		return false
	end
	local guide = S.Data.Get(player).guide
	guide.isle, guide.at = true, 1
	S.Sync.MarkDirty(player)
	stop(player, true)
	return true
end

local function finish(player)
	local data = S.Data.Get(player)
	data.guide.at = 1
	local text
	if not data.guide.isle then
		data.guide.isle = true
		text = give(player, data, Tutorial.IslePrize)
	end
	stop(player, true)
	S.Sync.Fx(player, "IsleDone", text)
	S.Sync.MarkDirty(player)
	task.spawn(S.Data.SaveNow, player)
end

local function teach(player, my, dt)
	local data = S.Data.Get(player)
	if not data then
		pupils[player] = nil
		return
	end
	if S.Stage.RunOf(player) ~= my.run then
		if S.Titan.IsFighter(player) or S.Duel.Busy(player) or S.Stage.InRun(player) then
			stop(player) -- somewhere else by now
		elseif S.Stage.RootOf(player) and os.clock() > (my.again or 0) then
			my.again = os.clock() + 1
			enter(player, my) -- fell off, or started over
		end
		return
	end
	local now = os.clock()
	if my.rest then
		if now >= my.rest then
			if my.n >= #IDS then
				finish(player)
			else
				start(player, my, my.n + 1)
			end
		end
		return
	end
	local a, b = LESSONS[IDS[my.n]].step(player, my, data, dt)
	my.b = b
	local shown = math.floor(math.min(a, b))
	if shown ~= my.shown then
		my.shown = shown
		S.Sync.Fx(player, "Lesson", my.n, shown, b, my.can)
	end
	if a >= b then
		my.rest = now + (my.n >= #IDS and 0.1 or REST)
		S.Sync.Fx(player, "LessonDone", my.n)
	end
end

function GuideService.Start()
	task.spawn(function()
		local ok, err = pcall(build)
		if not ok then
			warn("[Guide] the training isle could not be built:", err)
		end
	end)
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		pupils[player] = nil
	end)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.1 then
			return
		end
		local step = math.min(acc, 0.3)
		acc = 0
		for player, my in pairs(table.clone(pupils)) do
			local ok, err = pcall(teach, player, my, step)
			if not ok then
				warn("[Guide] lesson error:", err)
			end
		end
	end)
end

return GuideService
