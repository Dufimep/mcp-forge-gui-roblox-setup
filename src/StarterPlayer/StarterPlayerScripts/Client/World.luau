-- StarterPlayer.StarterPlayerScripts.Client.World (ModuleScript)
-- Client side of the map: walk-on pads, spinning displays, labels that follow your progress,
-- island veils, per-realm lighting, ambient particles, music and the guide arrow.
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Alive = require(script.Parent.Alive)
local Cloth = require(script.Parent.Cloth)
local Air = require(script.Parent.Air)
local Scenery = require(script.Parent.Scenery)
local Rig = require(script.Parent.Rig)
local Cosmetics = require(script.Parent.Cosmetics)
local K = require(script.Parent.UIKit)
local V = Icons.Vfx
local V3 = Vector3.new
local rgb = Color3.fromRGB

local World = {}
local me = Players.LocalPlayer
local map
local displays = {} -- { root, cf, speed, bob, phase }
local pads = {} -- { pos, radius, enter }

local function rootPos()
	local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	return hrp and hrp.Position, hrp
end

-- Labels ----------------------------------------------------------------------------------------------
local function refreshLabels(d)
	for i = 1, Config.MainGuardians do
		local def = Config.Guardians[i]
		local st = map.Shrine:FindFirstChild(def.id)
		local label = st and st:FindFirstChild("Anchor") and st.Anchor:FindFirstChild("Label")
		if label then
			local t = label.State
			if d.guardian == def.id then
				t.Text, t.TextColor3 = "EQUIPPED", rgb(130, 220, 255)
			elseif i <= d.guardianTier then
				t.Text, t.TextColor3 = "OWNED", rgb(140, 255, 140)
			elseif i == d.guardianTier + 1 then
				local gate = Formulas.guardianGate(d, def)
				t.Text, t.TextColor3 = gate or Format.num(def.cost) .. " Coins", not gate and d.coins >= def.cost and rgb(140, 255, 140) or rgb(255, 150, 150)
			else
				t.Text, t.TextColor3 = Format.num(def.cost) .. " Coins", rgb(190, 196, 214)
			end
		end
	end
	local bestOpen
	for i, def in ipairs(Config.Training) do
		if d.rebirths >= def.rebirths then
			bestOpen = i
		end
	end
	for i, def in ipairs(Config.Training) do
		local st = map.Training:FindFirstChild(def.id)
		local label = st and st.Zone:FindFirstChild("Label")
		if label then
			if d.rebirths >= def.rebirths then
				label.Req.Text = i == bestOpen and "BEST FOR YOU" or "UNLOCKED"
				label.Req.TextColor3 = i == bestOpen and rgb(255, 230, 110) or rgb(140, 255, 140)
			else
				label.Req.Text = def.rebirths .. " Rebirths"
				label.Req.TextColor3 = rgb(255, 150, 150)
			end
		end
	end
	World.best = bestOpen
end

-- Island veils and claim pads -----------------------------------------------------------------------------
local function refreshStages()
	local d = State.data
	local run = State.stage
	if not d then
		return
	end
	local mult = Formulas.coinMult(d)
	for i, stage in ipairs(Config.Stages) do
		local f = map.Stages:FindFirstChild("Stage" .. i)
		if f then
			local zone = Config.Zones[stage.zone]
			local rec = Formulas.advised(Formulas.world(d), i)
			local open
			if run then
				open = i <= run.stage or (run.state == "cleared" and i == run.stage + 1) or (run.first and i < run.first)
			else
				open = i == zone.first and Formulas.zoneUnlocked(d, stage.zone)
			end
			local veil = f:FindFirstChild("Veil")
			if veil then
				veil.CanCollide = not open
				veil.Transparency = open and 0.85 or 0.1
				for _, g in ipairs(veil:GetChildren()) do
					if g:IsA("SurfaceGui") then
						g.Tint.BackgroundTransparency = open and 0.9 or 0.45
						g.Rec.Text = "Recommended Chi " .. Format.num(rec)
						g.Rec.TextColor3 = d.chi >= rec and rgb(150, 255, 160) or rgb(255, 160, 150)
					end
				end
			end
			local pad = f:FindFirstChild("Pad")
			if pad then
				-- with a party on ahead, what you have won so far can still be brought home
				local ready = run and (run.stage == i and run.state == "cleared" or run.party and run.state == "fight" and run.best == i and run.best < run.stage)
				pad.Transparency = ready and 0 or 0.65
				pad.Material = ready and Enum.Material.Neon or Enum.Material.SmoothPlastic
				pad.Label.Enabled = ready or not run
				pad.Label.Coins.Text = "+" .. Format.num(math.floor(Formulas.stageCoins(Formulas.world(d), i) * mult)) .. " Coins"
			end
		end
	end
end

-- Pads ----------------------------------------------------------------------------------------------------
local duelLabel
local function addPad(part, radius, enter, leave)
	if part then
		table.insert(pads, { pos = part.Position, radius = radius, enter = enter, leave = leave, inside = false })
	end
end

local function menuPad(part, radius, name, arg)
	addPad(part, radius, function()
		State.Emit("OpenMenu", name, arg, true)
	end, function()
		State.Emit("PadLeft", name)
	end)
end

local function setupPads()
	for i = 1, Config.MainGuardians do
		local def = Config.Guardians[i]
		local st = map.Shrine:FindFirstChild(def.id)
		if st then
			addPad(st:FindFirstChild("Pad"), 4.6, function()
				local d = State.data
				if d.guardian ~= def.id then
					State.Request(i <= d.guardianTier and "EquipGuardian" or "BuyGuardian", def.id)
				end
			end)
			local disp = st:FindFirstChild("Display")
			if disp then
				table.insert(displays, { root = disp:IsA("Model") and disp.PrimaryPart or disp, cf = (disp:IsA("Model") and disp.PrimaryPart or disp).CFrame, speed = 0, bob = 0.25, phase = i, rig = disp:IsA("Model") and disp:FindFirstChild("Body") and Rig.adopt(disp) or nil })
				local shown = displays[#displays].rig
				if shown then
					shown.def = def -- it carries its weapon its own way
				end
			end
		end
	end
	menuPad(map.AwakenArea:FindFirstChild("Pad"), 8, "Awaken")
	for i, def in ipairs(Config.Scrolls) do
		local st = map.Scrolls:FindFirstChild(def.id)
		if st then
			menuPad(st:FindFirstChild("Pad"), 6, "Scroll", def.id)
			local disp = st:FindFirstChild("Display")
			if disp then
				table.insert(displays, { root = disp:IsA("Model") and disp.PrimaryPart or disp, cf = (disp:IsA("Model") and disp.PrimaryPart or disp).CFrame, speed = 0.5, bob = 0.3, phase = i * 2 })
			end
		end
	end
	menuPad(map.Scrolls:FindFirstChild("FusePad"), 6.5, "Fuse")
	menuPad(map.Dojo:FindFirstChild("Pad"), 7.5, "Techniques")
	menuPad(map.EyeShrine:FindFirstChild("Pad"), 7, "Eyes")
	menuPad(map.BossArea:FindFirstChild("RelicPad"), 7, "Forge")
	menuPad(map.RewardArea:FindFirstChild("GiftPad"), 7, "Gifts")
	menuPad(map.RewardArea:FindFirstChild("RealmPad"), 7, "Realms")
	local camp = map:FindFirstChild("PartyCamp")
	menuPad(camp and camp:FindFirstChild("Pad"), 7, "Party")
	local garden = map:FindFirstChild("Garden")
	local words = garden and garden:FindFirstChild("Seal", true)
	if words and words:IsA("TextLabel") then
		words.Text = "+" .. Config.Gate.rest.pearls .. " Moon Pearls every " .. Config.Gate.rest.seconds // 60 .. " minutes"
	end
	addPad(garden and garden:FindFirstChild("Zone"), 17, function()
		State.Emit("Toast", "Resting: you train by yourself, and find Moon Pearls every 30 minutes", "good")
	end)
	local gate = map:FindFirstChild("SpiritGate")
	menuPad(gate and gate:FindFirstChild("Pad"), 7, "Banner")
	local court = map:FindFirstChild("DuelCourt")
	local pad = court and court:FindFirstChild("Pad")
	menuPad(pad, 8, "Duel")
	duelLabel = pad and pad:FindFirstChild("Label")
	-- the training isle has a bell of its own (the server puts it up)
	task.spawn(function()
		local isle = map:WaitForChild("Tutorial", 60)
		menuPad(isle and isle:WaitForChild("BellPad", 5), 8, "Awaken")
	end)
	addPad(map.BossArea:FindFirstChild("PortalPad"), 7, function()
		local s = workspace:GetAttribute("TitanState")
		if s == "join" or s == "fight" then
			State.Request("JoinTitan")
		else
			local left = (workspace:GetAttribute("TitanEnd") or 0) - workspace:GetServerTimeNow()
			State.Emit("Toast", "The next world boss lands in " .. Format.time(math.max(0, left) + (s == "countdown" and Config.Titan.join or 0)), "info")
		end
	end)
end

-- Atmosphere ------------------------------------------------------------------------------------------------
-- air: the colour things take on far away, that of the painted horizon; fog: how far you can see
-- the clock is a daytime one even where the sky shows a moon: from about 17.5 to 6 the engine darkens the painted sky, at night to black, so a night is a weak light
-- top / low: colour the sun adds to lit faces and the sky to shaded ones; bloom: { strength, threshold }
local LOOKS = {
	hub = { clock = 16.1, tint = rgb(255, 250, 242), air = rgb(255, 220, 189), fog = 1400, bright = 2.15, amb = rgb(126, 128, 160), top = rgb(46, 30, 8), low = rgb(8, 10, 30), sat = 0.12, con = 0.1, bloom = { 0.35, 1.8 }, music = "music_hub" },
	bamboo = { clock = 15.6, tint = rgb(252, 255, 246), air = rgb(226, 243, 216), fog = 1240, bright = 2.1, amb = rgb(118, 138, 140), top = rgb(34, 34, 4), low = rgb(0, 10, 18), sat = 0.08, con = 0.1, bloom = { 0.35, 1.8 }, sight = 34 },
	ember = { clock = 17.2, tint = rgb(255, 234, 222), air = rgb(255, 154, 76), fog = 870, bright = 1.95, amb = rgb(150, 116, 130), top = rgb(64, 22, 0), low = rgb(30, 4, 16), sat = 0.08, con = 0.1, bloom = { 0.5, 1.6 }, sight = 24 },
	storm = { clock = 9.2, tint = rgb(232, 242, 255), air = rgb(207, 228, 234), fog = 900, bright = 1.7, amb = rgb(116, 130, 172), top = rgb(16, 22, 32), low = rgb(0, 14, 34), sat = 0.06, con = 0.13, bloom = { 0.45, 1.65 }, sight = 16 },
	moon = { clock = 10.2, tint = rgb(240, 232, 255), air = rgb(171, 134, 222), fog = 1120, bright = 1.05, amb = rgb(150, 132, 188), top = rgb(34, 26, 48), low = rgb(16, 4, 30), sat = 0.04, con = 0.1, bloom = { 0.65, 1.45 }, sight = 20 },
	celestial = { clock = 7.1, tint = rgb(255, 249, 236), air = rgb(255, 240, 198), fog = 1180, bright = 2.2, amb = rgb(150, 136, 146), top = rgb(60, 40, 8), low = rgb(28, 10, 30), sat = 0.1, con = 0.1, bloom = { 0.45, 1.75 }, sight = 0 },
	-- beyond the Gate: every realm has a sky of its own
	frost = { clock = 9.4, tint = rgb(238, 247, 255), air = rgb(238, 232, 246), fog = 900, bright = 2, amb = rgb(146, 162, 194), top = rgb(14, 22, 34), low = rgb(8, 20, 44), sat = 0.04, con = 0.1, bloom = { 0.45, 1.75 }, sight = 0 },
	abyss = { clock = 12.6, tint = rgb(226, 252, 255), air = rgb(15, 118, 148), fog = 760, bright = 1.2, amb = rgb(96, 156, 178), top = rgb(4, 40, 46), low = rgb(0, 16, 50), sat = 0.1, con = 0.1, bloom = { 0.7, 1.4 }, sight = 0 },
	dune = { clock = 15.1, tint = rgb(255, 246, 226), air = rgb(255, 230, 176), fog = 900, bright = 2.3, amb = rgb(158, 138, 122), top = rgb(60, 40, 4), low = rgb(40, 16, 4), sat = 0.1, con = 0.12, bloom = { 0.4, 1.8 }, sight = 26 },
	fungal = { clock = 9.6, tint = rgb(240, 238, 255), air = rgb(62, 168, 176), fog = 870, bright = 1.0, amb = rgb(130, 126, 172), top = rgb(10, 34, 30), low = rgb(26, 4, 42), sat = 0.12, con = 0.1, bloom = { 0.8, 1.35 }, sight = -24 },
	iron = { clock = 16.9, tint = rgb(255, 240, 226), air = rgb(244, 172, 96), fog = 760, bright = 1.9, amb = rgb(150, 130, 126), top = rgb(62, 30, 2), low = rgb(18, 12, 20), sat = 0.02, con = 0.13, bloom = { 0.55, 1.55 }, sight = -18 },
	blood = { clock = 16.6, tint = rgb(255, 230, 234), air = rgb(218, 72, 82), fog = 840, bright = 1.5, amb = rgb(158, 108, 126), top = rgb(60, 10, 18), low = rgb(28, 0, 18), sat = 0.06, con = 0.13, bloom = { 0.65, 1.45 }, sight = -14 },
	prism = { clock = 7.6, tint = rgb(252, 240, 255), air = rgb(255, 224, 244), fog = 1070, bright = 2.05, amb = rgb(156, 142, 190), top = rgb(36, 14, 44), low = rgb(4, 24, 48), sat = 0.14, con = 0.1, bloom = { 0.65, 1.5 }, sight = 0 },
	grave = { clock = 8.9, tint = rgb(236, 250, 242), air = rgb(168, 204, 178), fog = 690, bright = 1.35, amb = rgb(118, 140, 136), top = rgb(8, 34, 22), low = rgb(8, 12, 24), sat = -0.02, con = 0.12, bloom = { 0.65, 1.45 }, sight = 16 },
	astral = { clock = 13.6, tint = rgb(238, 242, 255), air = rgb(62, 66, 176), fog = 1380, bright = 1.15, amb = rgb(142, 148, 206), top = rgb(24, 24, 60), low = rgb(10, 4, 44), sat = 0.12, con = 0.1, bloom = { 0.75, 1.4 }, sight = 27 },
	void = { clock = 14.6, tint = rgb(246, 232, 255), air = rgb(122, 34, 184), fog = 810, bright = 1.0, amb = rgb(142, 108, 186), top = rgb(44, 6, 64), low = rgb(18, 0, 40), sat = 0.1, con = 0.15, bloom = { 0.85, 1.3 }, sight = 0 },
	titan = { clock = 16.9, tint = rgb(255, 230, 224), air = rgb(250, 148, 88), fog = 870, bright = 2.05, amb = rgb(158, 124, 140), top = rgb(56, 22, 8), low = rgb(28, 2, 24), sat = 0.06, con = 0.1, bloom = { 0.5, 1.6 }, music = "music_battle" },
	duel = { clock = 17.1, tint = rgb(255, 242, 234), air = rgb(255, 184, 152), fog = 1310, bright = 2.05, amb = rgb(136, 118, 148), top = rgb(60, 28, 10), low = rgb(18, 4, 34), sat = 0.1, con = 0.11, bloom = { 0.45, 1.7 } },
}
World.Looks = LOOKS
local PARTICLES = {
	hub = { tex = V.petal or V.leaf, c1 = rgb(255, 196, 216), c2 = rgb(255, 226, 236), rate = 7, size = 0.5, speed = 2.5, acc = Vector3.new(2.5, -1.6, 0.6), life = 6, emit = 0.15 },
	bamboo = { tex = V.leaf, c1 = rgb(180, 240, 130), c2 = rgb(120, 210, 110), rate = 8, size = 0.5, speed = 3, acc = Vector3.new(3, -1.5, 0), life = 6, emit = 0.1 },
	ember = { tex = V.glow, c1 = rgb(255, 190, 80), c2 = rgb(255, 80, 30), rate = 22, size = 0.36, speed = 5, acc = Vector3.new(0, 4, 0), life = 5, emit = 1 },
	storm = { tex = V.streak, c1 = rgb(220, 236, 255), c2 = rgb(150, 190, 240), rate = 26, size = 0.5, speed = 9, acc = Vector3.new(12, -8, 3), life = 3, emit = 0.4 },
	moon = { tex = V.glow, c1 = rgb(255, 240, 180), c2 = rgb(190, 150, 255), rate = 16, size = 0.34, speed = 1.6, acc = Vector3.new(0.6, 0.6, 0), life = 6, emit = 1 },
	celestial = { tex = V.star, c1 = rgb(255, 246, 190), c2 = rgb(255, 210, 120), rate = 18, size = 0.7, speed = 1.5, acc = Vector3.new(0, 0.8, 0), life = 6, emit = 1 },
	frost = { tex = V.glow, c1 = rgb(255, 255, 255), c2 = rgb(206, 232, 255), rate = 34, size = 0.3, speed = 4, acc = Vector3.new(5, -4.5, 2), life = 5, emit = 0.7 },
	abyss = { tex = V.glow, c1 = rgb(170, 255, 246), c2 = rgb(80, 190, 255), rate = 18, size = 0.36, speed = 1.6, acc = Vector3.new(0, 2, 0), life = 6, emit = 0.9 },
	dune = { tex = V.streak, c1 = rgb(255, 226, 160), c2 = rgb(240, 190, 120), rate = 24, size = 0.45, speed = 10, acc = Vector3.new(16, 0.4, 5), life = 3, emit = 0.2 },
	fungal = { tex = V.glow, c1 = rgb(150, 255, 214), c2 = rgb(220, 150, 255), rate = 24, size = 0.42, speed = 1.4, acc = Vector3.new(0.4, 0.8, 0), life = 7, emit = 1 },
	iron = { tex = V.glow, c1 = rgb(255, 200, 110), c2 = rgb(255, 110, 40), rate = 18, size = 0.26, speed = 7, acc = Vector3.new(2, 5, 0), life = 3.4, emit = 1 },
	blood = { tex = V.petal, c1 = rgb(255, 80, 100), c2 = rgb(150, 10, 40), rate = 13, size = 0.55, speed = 3, acc = Vector3.new(3, -2, 1), life = 6, emit = 0.35 },
	prism = { tex = V.shard, c1 = rgb(170, 246, 255), c2 = rgb(240, 130, 255), rate = 14, size = 0.42, speed = 1.4, acc = Vector3.new(0, 0.9, 0), life = 6, emit = 1 },
	grave = { tex = V.smoke, c1 = rgb(170, 226, 200), c2 = rgb(120, 150, 150), rate = 7, size = 3.4, speed = 1.6, acc = Vector3.new(1.4, 0.2, 0.5), life = 7, emit = 0.12 },
	astral = { tex = V.star, c1 = rgb(255, 246, 200), c2 = rgb(150, 170, 255), rate = 20, size = 0.55, speed = 1.2, acc = Vector3.new(0, -0.6, 0), life = 7, emit = 1 },
	void = { tex = V.shard, c1 = rgb(230, 150, 255), c2 = rgb(110, 30, 200), rate = 20, size = 0.5, speed = 2, acc = Vector3.new(0, 2.6, 0), life = 5, emit = 1 },
}
PARTICLES.titan = PARTICLES.ember
PARTICLES.duel = PARTICLES.hub
-- The painted skies. A realm's three islands see theirs from other sides: its great sight (sight: where it is painted) stands to
-- the right of the road, then to the left, and on the last island straight ahead, over the one who waits there.
local FACES = { "SkyboxFt", "SkyboxLf", "SkyboxBk", "SkyboxRt", "SkyboxUp", "SkyboxDn" } -- seen from inside, Lf hangs on the right
local fetched = {}
local function fetch(name) -- has the pictures of a sky ready before you get there
	local faces = Icons.Skies[name]
	if faces and not fetched[name] then
		fetched[name] = "coming"
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(faces)
			end)
			fetched[name] = "here"
		end)
	end
end
local function hang(sky, name)
	local faces = Icons.Skies[name]
	pcall(function()
		sky.CelestialBodiesShown = faces == nil
		for i, face in ipairs(FACES) do
			if faces then
				sky[face] = faces[i]
			end
		end
	end)
end

-- the first island of a realm shows it as it is, the second is thicker and richer, the third belongs to its lord: darker, sharper, wilder
local ACTS = {
	{ amb = 1, sun = 1, far = 1, con = 0, sat = 0, bloom = 0, rate = 1 },
	{ amb = 0.98, sun = 1.04, far = 0.92, con = 0.02, sat = 0.04, bloom = 0.05, rate = 1.3 },
	{ amb = 0.97, sun = 1.12, far = 0.84, con = 0.06, sat = 0.06, bloom = 0.15, rate = 1.8 },
}
-- on a phone held in daylight the darker realms are hard to read: the weaker the sun, the more it is helped up. The bright
-- ones (the lobby's pale paving) stay as they are, more light would only bleach them
for _, l in LOOKS do
	local need = math.clamp((2.1 - l.bright) / 1.1, 0, 1)
	l.bright += 0.55 * need
	l.amb = l.amb:Lerp(Color3.new(1, 1, 1), 0.24 * need)
	-- warm where the sun falls, cool and full of colour where it does not
	local h, s, v = l.amb:ToHSV()
	l.amb = Color3.fromHSV(h, math.min(1, s * 1.6 + 0.04), v * 0.72)
	l.top = Color3.new(math.min(1, l.top.R * 1.5 + 0.05), math.min(1, l.top.G * 1.35 + 0.02), l.top.B)
	l.bright *= 0.84 -- it used to bleach every pale floor
	l.sat += 0.12
	l.con += 0.03
end
local ambient, ambientPart
local currentLook, currentAct, hung
local ASIDE = { 21, -23, 0 }
local swaps = 0

local function setLook(name, stage)
	local act = stage and (stage - 1) % 3 + 1 or 1
	if currentLook == name and currentAct == act then
		return
	end
	local fresh = currentLook ~= name
	currentLook, currentAct = name, act
	local l, by = LOOKS[name], ACTS[act]
	local info = TweenInfo.new(fresh and 1.6 or 4, Enum.EasingStyle.Sine)
	Scenery.Set({ id = name, clock = l.clock, air = l.air }, stage)
	-- ultimates dim the light and sky and come back to this
	State.look = {
		name = name, Brightness = l.bright * by.sun, OutdoorAmbient = l.amb:Lerp(Color3.new(), 1 - by.amb), bloom = { Intensity = l.bloom[1] + by.bloom, Threshold = l.bloom[2] },
		air = l.air, fog = l.fog * by.far,
	}
	TweenService:Create(Lighting, info, { ClockTime = l.clock, Brightness = State.look.Brightness, OutdoorAmbient = State.look.OutdoorAmbient, ColorShift_Top = l.top, ColorShift_Bottom = l.low, FogColor = l.air, FogStart = 50, FogEnd = State.look.fog }):Play()
	local grade = Lighting:FindFirstChild("Grade")
	local bloom, sky = Lighting:FindFirstChildOfClass("BloomEffect"), Lighting:FindFirstChildOfClass("Sky")
	if grade then
		TweenService:Create(grade, info, { TintColor = l.tint, Saturation = l.sat + by.sat, Contrast = l.con + by.con }):Play()
	end
	if bloom then
		TweenService:Create(bloom, info, State.look.bloom):Play()
	end
	local side = Vector3.zero
	if stage and l.sight then
		local way = Config.StageDir(stage)
		side = Vector3.new(0, l.sight - ASIDE[act] - math.deg(math.atan2(way.X, -way.Z)), 0) -- turns against the clock
	end
	if sky and hung ~= name then
		-- mist rises, the sky behind it is changed, the mist lifts
		swaps += 1
		local mine, first = swaps, hung == nil
		hung = name
		fetch(name)
		if not first then
			Air.Cover(0.4, { Color = l.air, Decay = l.air, Density = 0.55, Haze = 10 })
		end
		task.spawn(function()
			local t0 = os.clock()
			if not first then
				task.wait(0.4)
				while fetched[name] ~= "here" and os.clock() - t0 < 2.5 do
					task.wait(0.1)
				end
			end
			if mine ~= swaps then
				return
			end
			hang(sky, name)
			pcall(function()
				sky.StarCount = 0
				sky.SkyboxOrientation = side
			end)
			if not first then
				Air.Clear(1.3)
			end
		end)
	elseif sky then
		pcall(function()
			TweenService:Create(sky, TweenInfo.new(9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { SkyboxOrientation = side }):Play()
		end)
	end
	local p = PARTICLES[name]
	if ambient then
		ambient.Enabled = p ~= nil and not (State.data and State.data.settings.lowVfx)
		if p then
			ambient.Texture = p.tex
			ambient.Color = ColorSequence.new(p.c1, p.c2)
			ambient.Rate = p.rate * by.rate
			ambient.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, p.size), NumberSequenceKeypoint.new(0.8, p.size), NumberSequenceKeypoint.new(1, 0) })
			ambient.Speed = NumberRange.new(p.speed * 0.5, p.speed)
			ambient.Acceleration = p.acc
			ambient.Lifetime = NumberRange.new(p.life * 0.7, p.life)
			ambient.LightEmission = p.emit
		end
	end
	if fresh then
		Sound.Music(name)
	end
end

-- Guide arrow: a beam of arrows from you to the current goal -----------------------------------------------------
-- With a name, a pillar of light and a sign stand over the goal as well: what it is, and how far.
local guide = {}
function World.Guide(pos, name)
	guide.target, guide.name = pos, pos and name or nil
end
local function mark(pos, now)
	local g = guide.target
	local on = g ~= nil and guide.name ~= nil and not State.casting
	local far = on and pos and (V3(g.X, pos.Y, g.Z) - pos).Magnitude or 0
	guide.sign.Enabled = on
	guide.pillar.Enabled = on and far > 5
	if not on then
		return
	end
	local foot = g
	guide.foot.WorldPosition = foot
	guide.head.WorldPosition = foot + V3(0, 46, 0)
	guide.at.WorldPosition = foot + V3(0, 9 + math.min(7, far * 0.03) + math.sin(now * 4.2) * 0.7, 0)
	guide.pillar.Width0 = 5 + math.sin(now * 3) * 0.6
	if guide.words ~= guide.name then
		guide.words = guide.name
		guide.title.Text = guide.name
	end
	local m = math.floor(far / 3.5 + 0.5)
	if guide.meters ~= m then
		guide.meters = m
		guide.dist.Text = m > 2 and m .. " m" or "here"
	end
end

local function setupGuide()
	local a = Instance.new("Attachment")
	local b = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	b.Parent = workspace.Terrain
	local beam = Instance.new("Beam")
	beam.Attachment0 = a
	beam.Attachment1 = b
	beam.Texture = V.shard
	beam.TextureMode = Enum.TextureMode.Static
	beam.TextureLength = 5
	beam.TextureSpeed = 1.6
	beam.Width0 = 2.2
	beam.Width1 = 2.2
	beam.FaceCamera = false
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Color = ColorSequence.new(rgb(255, 236, 140), rgb(255, 190, 60))
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.25), NumberSequenceKeypoint.new(0.9, 0.25), NumberSequenceKeypoint.new(1, 1) })
	beam.Enabled = false
	beam.Parent = workspace.Terrain
	guide.beam, guide.a, guide.b = beam, a, b
	-- the pillar and the sign
	local foot, head, at = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Attachment")
	foot.Parent, head.Parent, at.Parent = workspace.Terrain, workspace.Terrain, workspace.Terrain
	local pillar = Instance.new("Beam")
	pillar.Attachment0, pillar.Attachment1 = foot, head
	pillar.Texture = V.glow
	pillar.Width0, pillar.Width1 = 5, 3
	pillar.FaceCamera, pillar.LightEmission, pillar.LightInfluence = true, 1, 0
	pillar.Color = ColorSequence.new(rgb(255, 226, 120), rgb(255, 246, 214))
	pillar.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.35, 0.5), NumberSequenceKeypoint.new(1, 1) })
	pillar.Enabled = false
	pillar.Parent = workspace.Terrain
	local sign = K.new("BillboardGui", { Name = "GuideSign", Adornee = at, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(158, 62), ResetOnSpawn = false, Enabled = false, Parent = me:WaitForChild("PlayerGui") })
	local tip = K.new("Frame", { BackgroundColor3 = K.C.gold, Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0.5, 0, 0, 44), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, Parent = sign })
	K.stroke(tip, K.C.ink, 2)
	local plate = K.new("Frame", { BackgroundColor3 = K.C.gold, Size = UDim2.new(1, -6, 0, 42), Position = UDim2.fromOffset(3, 3), Parent = sign })
	K.corner(plate, 14)
	K.stroke(plate, K.C.ink, 2)
	guide.title = K.text({ Parent = plate, Text = "", Size = UDim2.new(1, -14, 0, 22), Position = UDim2.fromOffset(7, 2), MaxSize = 19 }, 2)
	guide.dist = K.text({ Parent = plate, Text = "", Size = UDim2.new(1, -14, 0, 16), Position = UDim2.fromOffset(7, 23), MaxSize = 15, TextColor3 = K.C.ink, Font = K.Body }, 0)
	guide.foot, guide.head, guide.at, guide.pillar, guide.sign = foot, head, at, pillar, sign
end

function World.Start()
	map = workspace:WaitForChild("Map")
	for _, n in ipairs({ "Shrine", "Training", "Stages", "AwakenArea", "Scrolls", "BossArea", "RewardArea", "Dojo", "EyeShrine" }) do
		map:WaitForChild(n)
	end
	setupPads()
	setupGuide()
	ambientPart = Instance.new("Part")
	ambientPart.Size = Vector3.new(70, 34, 70)
	ambientPart.Transparency = 1
	ambientPart.Anchored = true
	ambientPart.CanCollide = false
	ambientPart.CanQuery = false
	ambientPart.CanTouch = false
	ambient = Instance.new("ParticleEmitter")
	ambient.Enabled = false
	ambient.LightInfluence = 0
	ambient.SpreadAngle = Vector2.new(180, 180)
	ambient.Rotation = NumberRange.new(0, 360)
	ambient.RotSpeed = NumberRange.new(-60, 60)
	ambient.Shape = Enum.ParticleEmitterShape.Box
	ambient.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	ambient.Parent = ambientPart
	ambientPart.Parent = workspace.ClientFx
	setLook("hub")

	State.On("Full", function(d)
		refreshLabels(d)
		refreshStages()
	end)
	State.On("Islands", refreshStages) -- some of them are back in the world
	local statTick = 0
	State.On("Stats", function(d)
		statTick += 1
		if statTick % 3 == 0 then
			refreshLabels(d)
			refreshStages()
		end
	end)
	State.On("Fx:Stage", function(info)
		State.stage = info
		refreshStages()
		State.Emit("Stage", info)
	end)
	State.On("Fx:RunEnd", function(info)
		State.stage = nil
		refreshStages()
		State.Emit("RunEnd", info)
	end)

	local bossLabel = map.BossArea:FindFirstChild("PortalPad") and map.BossArea.PortalPad:FindFirstChild("Label")
	local acc, turn = 0, 0
	-- wind, lanterns, bells, the gate's swirl; what you strike near trembles
	Alive.Map(map)
	State.On("Strike", function()
		local at = rootPos()
		if at then
			Alive.Bump(at, 17, 1)
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		local pos, hrp = rootPos()
		Alive.Low = (State.lite or 0) > 0
		Cloth.Low = Alive.Low
		turn += 1
		local view = workspace.CurrentCamera.CFrame
		Alive.StepMap(now, pos)
		if pos then
			ambientPart.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position:Lerp(pos, 0.7) + Vector3.new(0, 6, 0))
			if pos.Z > -260 and pos.Z < 700 then
				local near = Alive.Low and 14 or 28
				for i, d in ipairs(displays) do
					-- only what is close enough to notice and in view, the further the less often; welded parts follow the root
					local off = (d.cf.Position - (State.eye or pos)).Magnitude
					if off < 60 and (d.cf.Position - view.Position):Dot(view.LookVector) > -4 and (turn + i) % (off < near and 1 or off < near * 1.7 and 2 or 4) == 0 then
						local cf = d.cf * CFrame.new(0, 0.5 + math.sin(now * 1.6 + d.phase) * d.bob, 0) * CFrame.Angles(0, d.speed > 0 and now * d.speed + d.phase or 0, 0)
						if d.rig then
							Cosmetics.Pose(d.rig, nil, 0, 1 - math.exp(-8 * dt), now + d.phase * 3)
							d.rig:put(cf)
						else
							d.root.CFrame = cf
						end
					end
				end
			end
			local g = guide.target
			if g and (g - pos).Magnitude > 14 then
				local from = pos - Vector3.new(0, 2.2, 0)
				local flat = Vector3.new(g.X - from.X, 0, g.Z - from.Z)
				local dir = flat.Magnitude > 0.1 and flat.Unit or Vector3.zAxis
				local len = math.min(flat.Magnitude - 4, 42)
				local right = dir:Cross(Vector3.yAxis)
				local dest = from + dir * len
				guide.a.WorldCFrame = CFrame.fromMatrix(from + dir * 4, dir, Vector3.yAxis:Cross(dir) * -1, Vector3.yAxis)
				guide.b.WorldCFrame = CFrame.fromMatrix(dest, dir, Vector3.yAxis:Cross(dir) * -1, Vector3.yAxis)
				guide.beam.Enabled = len > 6
			else
				guide.beam.Enabled = false
			end
			mark(pos, now)
		end
		acc += dt
		if acc < 0.15 or not pos then
			return
		end
		acc = 0
		Scenery.Step(now)
		if State.data then
			for _, pad in ipairs(pads) do
				local d = pos - pad.pos
				local inside = Vector3.new(d.X, 0, d.Z).Magnitude < pad.radius and math.abs(d.Y) < 9
				if inside and not pad.inside then
					pad.inside = true
					task.spawn(pad.enter)
				elseif not inside and pad.inside and Vector3.new(d.X, 0, d.Z).Magnitude > pad.radius + 1.5 then
					pad.inside = false
					if pad.leave then
						pad.leave()
					end
				end
			end
		end
		if State.eyeLook then
			setLook(State.eyeLook[1], State.eyeLook[2])
		elseif me:GetAttribute("InTitan") then
			setLook("titan")
		elseif me:GetAttribute("InDuel") or me:GetAttribute("Watching") then
			setLook("duel")
		elseif State.stage then
			local at = State.stage.stage
			local zone = Config.Stages[at].zone
			setLook(Config.Zones[zone].id, at)
			if at % 3 == 0 and Config.Zones[zone + 1] then
				fetch(Config.Zones[zone + 1].id) -- the next realm is close
			end
		elseif State.isle then
			setLook(Config.Zones[1].id, 1) -- the training isle lies under the sky of the first realm
		else
			setLook("hub")
		end
		if duelLabel then
			local n = 0
			for i = 1, #Config.Duel.arenas do
				n += workspace:GetAttribute("Duel" .. i) and 1 or 0
			end
			duelLabel.Sub.Text = n == 0 and "One against one" or n == 1 and "A duel is on: step in!" or n .. " duels are on: step in!"
		end
		if bossLabel then
			local s = workspace:GetAttribute("TitanState")
			local left = math.max(0, (workspace:GetAttribute("TitanEnd") or 0) - workspace:GetServerTimeNow())
			if s == "join" then
				bossLabel.Sub.Text = "Step in! Lands in " .. Format.time(left)
			elseif s == "fight" then
				bossLabel.Sub.Text = "FIGHT ON! Step in to join"
			elseif s == "after" then
				bossLabel.Sub.Text = "Defeated!"
			else
				bossLabel.Sub.Text = "Opens in " .. Format.time(left)
			end
		end
	end)
end

return World
