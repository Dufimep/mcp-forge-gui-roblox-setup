-- StarterPlayer.StarterPlayerScripts.Client.Menus3 (ModuleScript)
-- Techniques (Dojo, Spirit Eye and body arts, with a looping preview and slot buttons), the Eye Shrine,
-- and the reveals for a new technique, a new eye and a guardian stage-up.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Menus = require(script.Parent.Menus)
local Menus2 = require(script.Parent.Menus2)
local Cosmetics = require(script.Parent.Cosmetics)
local FormView = require(script.Parent.FormView)
local Ultimate = require(script.Parent.Ultimate)
local Moves = require(ReplicatedStorage.Shared.Moves)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local Vfx = K.Icons.Vfx
local me = Players.LocalPlayer

local Menus3 = {}
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- Looping preview: a little stage with you on the left, a dummy on the right and the technique between -------
local HOME, FOE, FLOOR = 0.17, 0.76, 0.72
local sin, pi = math.sin, math.pi
local function clamp01(x)
	return math.clamp(x, 0, 1)
end
local function out(a)
	return 1 - (1 - a) ^ 3
end

local SHOW = {}
-- d(sprite, x, y, size, rotation, colour index 1/2/3 = c1/c2/white, alpha, stretch)
function SHOW.cone(d, t, x)
	for i = 0, 4 do
		local a = (t - i * 0.09) / 0.42
		if a > 0 and a < 1 then
			d(x.art[1], HOME + 0.1 + out(a) * 0.52, 0.56 + (i - 2) * 0.09 * a, 0.42 + a * 0.3, -10 + i * 9, i % 2 + 1, a)
		end
	end
	return t > 0.2 and t < 0.65
end
function SHOW.dash(d, t, x)
	local a = clamp01(t / 0.16)
	x.move(HOME + (FOE - 0.16 - HOME) * a)
	if a < 1 then
		d("streak", HOME + (FOE - HOME) * a * 0.5, 0.6, 0.5, 0, 1, 0.1, 2.4)
	end
	if t < 0.6 then
		d(x.art[1], FOE - 0.05, 0.56, 0.4 + 0.2 * clamp01(t / 0.5), t * 900, 1, 0)
	end
	local b = (t - 0.55) / 0.4
	if b > 0 and b < 1 then
		d("ring", FOE, 0.56, 0.3 + b * 0.9, 0, 1, b)
		d("burst", FOE, 0.56, 0.4 + b * 0.5, 30, 3, b)
	end
	return t > 0.16 and t < 0.9
end
function SHOW.projectile(d, t, x)
	local a = t / 0.7
	if a < 1 then
		for i = 1, 3 do
			d("glow", HOME + 0.1 + (FOE - HOME - 0.1) * clamp01(a - i * 0.05), 0.5, 0.34 - i * 0.07, 0, 2, 0.3 + i * 0.2)
		end
		d(x.art[1], HOME + 0.1 + (FOE - HOME - 0.1) * a, 0.5, 0.36 + a * 0.24, t * 1100, 1, 0)
	else
		local b = clamp01((t - 0.7) / 1)
		if b < 1 then
			d(x.art[2] or "disk", FOE, 0.5, 0.7 + b * 0.5, t * 500, 2, b * b)
			for i = 1, 5 do
				d("slash", FOE + sin(i * 2 + t * 20) * 0.05, 0.5 + sin(i * 3 + t * 14) * 0.1, 0.5, i * 71 + t * 300, i % 2 + 1, b)
			end
		end
	end
	return t > 0.7 and t < 1.5
end
function SHOW.fan(d, t, x)
	for i = 0, 5 do
		local a = (t - i * 0.06) / 0.45
		local tx, ty = FOE - 0.2 + (i % 3) * 0.12, FLOOR - 0.02 - (i % 2) * 0.06
		if a > 0 and a < 1 then
			d(x.art[1], HOME + 0.08 + (tx - HOME - 0.08) * a, 0.55 + (ty - 0.55) * a - sin(a * pi) * (0.12 + i * 0.05), 0.24, 90 * a, i % 2 + 1, 0)
		elseif a >= 1 and a < 2 then
			d("burst", tx, ty, 0.2 + (a - 1) * 0.25, 0, 1, a - 1)
		end
	end
	return t > 0.45 and t < 1.1
end
function SHOW.sweep(d, t, x)
	for i = 0, 7 do
		local at = i / 8 * 0.75
		local a = (t - at) / 0.5
		if a > 0 and a < 1 then
			local h = sin(math.min(1, a * 2) * pi / 2) * (1 - math.max(0, a - 0.6) / 0.4)
			d(x.art[1], HOME + 0.12 + i / 7 * (0.94 - HOME - 0.12), FLOOR - 0.16 * h, 0.44 * h + 0.05, x.art.rot or 0, i % 2 + 1, a * a)
			d(x.art[2] or "glow", HOME + 0.12 + i / 7 * (0.94 - HOME - 0.12), FLOOR, 0.3, 0, 2, 0.3 + a * 0.7)
		end
	end
	return t > 0.5 and t < 1.1
end
function SHOW.area(d, t, x)
	local k = clamp01(t / 0.25)
	local e = clamp01((t - 1.25) / 0.45)
	if e < 1 then
		d(x.art[2] or "ring", FOE, 0.5, 0.95 * out(k), t * 120, 2, 0.15 + e)
		d(x.art[1], FOE, 0.5 - (x.lift or 0) * k, 0.6 * out(k) + e * 0.5, t * -200, 1, e)
	end
	if e > 0 and e < 1 then
		d("shatter", FOE, 0.5, 0.5 + e * 0.8, 20, 3, e)
	end
	return t > 0.2 and t < 1.6
end
function SHOW.bolt(d, t, x)
	if t < 1.1 then
		d("cloud", FOE, 0.12, 0.6, 0, 2, math.max(0, 0.6 - t * 2), 1.6)
	end
	for i = 0, 2 do
		local a = (t - 0.1 - i * 0.18) / 0.22
		if a > 0 and a < 1 then
			d("boltsheet", FOE + (i - 1) * 0.07, 0.4, 0.8, 0, i % 2 * 2 + 1, a)
		end
	end
	local b = (t - 0.12) / 0.6
	if b > 0 and b < 1 then
		d("ring", FOE, FLOOR, 0.3 + b, 0, 1, b, 1, 0.4)
	end
	return t > 0.1 and t < 0.8
end
function SHOW.nova(d, t, x)
	for i = 0, 2 do
		local a = (t - i * 0.12) / 0.7
		if a > 0 and a < 1 then
			d(i == 1 and "ripple" or "ring", HOME, 0.6, 0.3 + out(a) * 2.6, i * 40, i == 1 and 2 or 1, a)
		end
	end
	return t > 0.15 and t < 1, clamp01(t / 0.5) * 0.12
end
function SHOW.chain(d, t)
	local spots = { { HOME + 0.08, 0.55 }, { 0.45, 0.45 }, { FOE, 0.55 }, { 0.93, 0.4 } }
	for i = 1, 3 do
		local a = (t - (i - 1) * 0.12) / 0.3
		if a > 0 and a < 1 then
			local p, q = spots[i], spots[i + 1]
			d("bolt", (p[1] + q[1]) / 2, (p[2] + q[2]) / 2, 0.5, 90 + (i % 2 == 0 and 14 or -14), i % 2 + 1, a, 1.2)
			d("burst", q[1], q[2], 0.3, i * 40, 3, a)
		end
	end
	return t > 0.2 and t < 0.6
end
function SHOW.prison(d, t)
	if t < 1.7 then
		local k = out(clamp01(t / 0.25))
		d("glow", FOE, 0.5, 0.7 * k, 0, 2, 0.35)
		d("ring", FOE, 0.5, 0.68 * k + sin(t * 9) * 0.01, 0, 1, 0)
		d("vortex", FOE, 0.5, 0.6 * k, t * 300, 3, 0.6)
	else
		local b = clamp01((t - 1.7) / 0.35)
		d("ripple", FOE, 0.55, 0.7 + b * 0.5, 0, 1, b)
	end
	return t > 0.2 and t < 1.7, 0, t < 1.7 and 0.1 or 0
end
function SHOW.buff(d, t, x)
	d("rays", HOME, 0.55, 0.9, t * 60, 2, 0.35)
	for i = 0, 5 do
		local a = i / 6 * pi * 2 + t * 3
		d(x.art[1], HOME + math.cos(a) * 0.09, 0.56 + sin(a) * 0.2, 0.2, i * 60, i % 2 + 1, 0.05)
	end
	for i = 0, 2 do
		local b = (t - 0.6 - i * 0.35) / 0.28
		if b > 0 and b < 1 then
			d("slash", FOE - 0.06, 0.54, 0.5, i * 60, i % 2 + 1, b)
		end
	end
	return t > 0.6 and t < 1.6
end
function SHOW.wall(d, t, x)
	local k = out(clamp01(t / 0.2))
	for i = 0, 2 do
		d("shard", HOME + 0.13 + i * 0.035, FLOOR - 0.14 * k, 0.42 * k, (i - 1) * 8, i % 2 + 1, t > 1.5 and clamp01((t - 1.5) / 0.3) or 0)
	end
	local b = (t % 0.6) / 0.4
	if b < 1 and t < 1.6 then
		d("streak", FOE - 0.05 - b * 0.4, 0.55, 0.3, 0, 3, b)
	end
	return false
end
function SHOW.clones(d, t, x)
	x.clones = t < 1.8 and 3 or 0
	if t < 0.3 then
		for i = 1, 3 do
			d("smoke", HOME + 0.02 + i * 0.09, 0.6, 0.3 + t, i * 50, 3, t / 0.3)
		end
	end
	for i = 0, 5 do
		local b = (t - 0.5 - i * 0.2) / 0.22
		if b > 0 and b < 1 then
			d("slash", FOE - 0.03, 0.5 + (i % 3) * 0.05, 0.42, i * 55, i % 2 + 1, b)
		end
	end
	return t > 0.5 and t < 1.7
end
function SHOW.palms(d, t, x)
	for i = 0, 11 do
		local b = (t - i * 0.07) / 0.18
		if b > 0 and b < 1 then
			d("claw", FOE - 0.1 + b * 0.06 + sin(i * 5) * 0.04, 0.52 + sin(i * 3) * 0.13, 0.3, i * 24, i % 2 + 1, b)
		end
	end
	local e = (t - 0.95) / 0.35
	if e > 0 and e < 1 then
		d("burst", FOE, 0.52, 0.6 + e * 0.6, 0, 3, e)
	end
	return t < 1.2, t > 0.95 and 0.1 or 0
end
function SHOW.swap(d, t, x)
	x.move(t < 0.1 and HOME + 0.2 or HOME)
	if t < 0.5 then
		d("smoke", HOME + 0.2, 0.6, 0.35 + t * 0.4, 0, 3, t * 2)
	end
	d("leaf", HOME + 0.2, 0.66, 0.3, 30 + t * 40, 1, clamp01(t - 0.8))
	return false
end

local KIND = {
	gust_barrage = "cone", moon_illusion = "area", hundred_palm = "palms", heaven_bolt = "bolt", heaven_repulsion = "nova", arc_chain = "chain", bubble_prison = "prison",
	stone_bulwark = "wall", mirror_clones = "clones", log_swap = "swap", tidal_serpent = "sweep", flame_dragon = "sweep", grand_spiral = "area",
}
local function kindOf(tech)
	return KIND[tech.id] or tech.dash and "dash" or tech.buff and "buff" or tech.projectile and "projectile" or tech.fan and "fan" or tech.sweep and "sweep" or "area"
end

local function ninja(parent, color, band)
	local f = new("Frame", { BackgroundTransparency = 1, Size = u2(0, 34, 0, 62), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 3, Parent = parent })
	local body = new("Frame", { BackgroundColor3 = color, Size = UDim2.fromOffset(24, 32), Position = u2(0.5, 0, 1, 0), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 3, Parent = f })
	K.corner(body, 9)
	local head = new("Frame", { BackgroundColor3 = rgb(255, 214, 176), Size = UDim2.fromOffset(26, 26), Position = u2(0.5, 0, 0, 6), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 4, Parent = f })
	K.corner(head, 13)
	K.stroke(head, C.ink, 1.5)
	local b = new("Frame", { BackgroundColor3 = band, Size = u2(1, 2, 0, 7), Position = u2(0, -1, 0, 5), BorderSizePixel = 0, ZIndex = 5, Parent = head })
	K.corner(b, 3)
	return f
end

function Menus3.Preview(parent, size, pos)
	local tallPx = size.Y.Offset -- sprites are sized by the stage's own height
	local f = new("Frame", { BackgroundColor3 = rgb(18, 14, 44), Size = size, Position = pos, ClipsDescendants = true, Parent = parent })
	K.corner(f, 14)
	K.stroke(f, C.ink, 3)
	local grad = new("UIGradient", { Rotation = 90, Parent = f })
	new("Frame", { BackgroundColor3 = rgb(60, 50, 96), Size = u2(1, 0, 1 - FLOOR - 0.06, 0), Position = u2(0, 0, FLOOR + 0.06, 0), BorderSizePixel = 0, Parent = f })
	local you = ninja(f, rgb(52, 74, 160), rgb(230, 70, 80))
	local copies = {}
	for i = 1, 3 do
		copies[i] = ninja(f, rgb(80, 110, 210), rgb(230, 70, 80))
	end
	local foe = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(40, 66), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 3, Parent = f })
	local straw = new("Frame", { BackgroundColor3 = rgb(230, 190, 110), Size = UDim2.fromOffset(28, 46), Position = u2(0.5, 0, 0, 6), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 3, Parent = foe })
	K.corner(straw, 12)
	K.stroke(straw, C.ink, 1.5)
	local dot = new("Frame", { BackgroundColor3 = C.red, Size = UDim2.fromOffset(14, 14), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4, Parent = straw })
	K.corner(dot, 7)
	new("Frame", { BackgroundColor3 = rgb(126, 84, 56), Size = UDim2.fromOffset(5, 18), Position = u2(0.5, 0, 1, 0), AnchorPoint = Vector2.new(0.5, 1), BorderSizePixel = 0, ZIndex = 2, Parent = foe })
	local pool = {}
	for i = 1, 16 do
		pool[i] = new("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Visible = false, Parent = f })
	end
	local api = { frame = f }
	local tech, kind, x, t = nil, nil, nil, 0
	function api.set(def)
		tech, kind, t = def, kindOf(def), -math.min(0.7, def.charge or 0.2)
		local at = HOME
		x = { art = K.Icons.Tech[def.id], lift = def.id == "gravity_star" and 0.22 or 0, move = function(v)
			at = v
		end, at = function()
			return at
		end }
		grad.Color = ColorSequence.new(Color3.new(1, 1, 1):Lerp(def.c2, 0.35), Color3.new(1, 1, 1))
	end
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not f.Parent then
			conn:Disconnect()
			return
		end
		if not tech or not Menus.current or not f:IsDescendantOf(Menus.current.frame) then
			return
		end
		t += dt
		if t > 2.4 then
			t = -math.min(0.7, tech.charge or 0.2)
			x.move(HOME)
		end
		local n = 0
		local cols = { tech.c1, tech.c2:Lerp(tech.c1, 0.35), Color3.new(1, 1, 1) }
		local function d(sprite, px, py, s, rot, c, alpha, wide, tall)
			n += 1
			local im = pool[n]
			if im then
				im.Visible = true
				im.Image = Vfx[sprite] or ""
				im.Position = UDim2.fromScale(px, py)
				im.Size = UDim2.fromOffset(tallPx * s * (wide or 1), tallPx * s * (tall or 1))
				im.Rotation = rot or 0
				im.ImageColor3 = cols[c or 1]
				im.ImageTransparency = clamp01(alpha or 0)
			end
		end
		local hurt, push, lift = false, 0, 0
		x.clones = 0
		if t < 0 then
			-- the charge: light gathers in the hands
			local k = 1 + t / math.max(0.05, math.min(0.7, tech.charge or 0.2))
			d("glow", HOME + 0.05, 0.56, 0.1 + 0.3 * k, 0, 1, 0.2)
			d("gleam", HOME + 0.05, 0.56, 0.12 + 0.24 * k, t * 300, 3, 0.1)
		else
			hurt, push, lift = SHOW[kind](d, t, x)
		end
		for i = n + 1, #pool do
			pool[i].Visible = false
		end
		you.Position = u2(x.at(), 0, FLOOR + 0.08, 0)
		for i, c in ipairs(copies) do
			c.Visible = i <= x.clones
			c.Position = u2(HOME + 0.02 + i * 0.09, 0, FLOOR + 0.08 - (i % 2) * 0.05, 0)
		end
		local jig = hurt and math.sin(t * 70) * 0.012 or 0
		foe.Position = u2(FOE + jig + (push or 0), 0, FLOOR + 0.08 - (lift or 0), 0)
		foe.Rotation = hurt and jig * 500 or 0
	end)
	return api
end

-- Techniques ------------------------------------------------------------------------------------------------
local function buildTechniques()
	local w = Menus.Window("Techniques", "Techniques", "Techniques", rgb(232, 84, 132), UDim2.fromOffset(980, 580))
	local count = K.label(w.head, "", 20, u2(0, 300, 0, 0), u2(1, -384, 1, 0), C.ivory, Enum.TextXAlignment.Right, 2)
	local list = Menus.Scroll(w.body, u2(0.58, 0, 1, -54), u2(0, 0, 0, 54))
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0.42, -14, 1, -2), Position = u2(0.58, 14, 0, 1), Parent = w.body })
	K.corner(side, 18)
	local stroke = K.stroke(side, C.gold, 3)
	local preview = Menus3.Preview(side, u2(1, -20, 0, 168), u2(0, 10, 0, 10))
	local name = K.label(side, "", 25, u2(0, 12, 0, 182), u2(1, -24, 0, 30), nil, nil, 3)
	local el = K.label(side, "", 15, u2(0, 12, 0, 212), u2(1, -24, 0, 20), nil, nil, 1.5)
	local desc = K.label(side, "", 15, u2(0, 14, 0, 234), u2(1, -28, 0, 40), C.soft, nil, 0, K.Body)
	local stats = K.label(side, "", 17, u2(0, 12, 0, 276), u2(1, -24, 0, 24), C.gold, nil, 2)
	local bar = K.bar(side, u2(1, -40, 0, 26), u2(0, 20, 0, 304), C.gold, nil, 12)
	local barL = K.label(bar.back, "", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
	local req = K.label(side, "", 16, u2(0, 12, 0, 336), u2(1, -24, 0, 38), C.orange, nil, 2)
	local learn = K.button({ Parent = side, Size = u2(1, -32, 0, 56), Position = u2(0, 16, 1, -70), Color = C.gold, Text = "", TextSize = 24 })
	learn.frame.Name = "Learn"
	local slots = {}
	local picked = "gust_barrage"
	for i, slot in ipairs(Config.TechSlots) do
		local b = K.button({ Parent = side, Size = u2(1 / 3, -14, 0, 56), Position = u2((i - 1) / 3, 8, 1, -70), Color = C.green, Text = slot, TextSize = 20, OnClick = function()
			local on = State.data.techSlots[slot] == picked
			State.Request("EquipTech", slot, on and "" or picked)
		end })
		b.frame.Name = "Slot" .. slot
		slots[slot] = b
	end
	K.press(learn.frame, function()
		local tech = Config.TechById[picked]
		if tech.source == "eye" then
			Menus.Open("Eyes")
		else
			State.Request("LearnTech", picked)
		end
	end)
	-- pages: one per source; the Dojo page shows its five paths as rows
	local pages, cards = {}, {}
	local function card(parent, tech, order)
		local b = new("TextButton", { Name = tech.id, Text = "", AutoButtonColor = false, BackgroundColor3 = tech.c2:Lerp(C.deep, 0.5), Size = UDim2.fromOffset(122, 118), LayoutOrder = order, Parent = parent })
		K.corner(b, 14)
		local st = K.stroke(b, C.ink, 3)
		local em = K.emblem(b, K.Icons.Tech[tech.id], tech.c1, tech.c2, 58, u2(0.5, 0, 0, 6), Vector2.new(0.5, 0))
		K.label(b, tech.name, 14, u2(0, 4, 0, 65), u2(1, -8, 0, 32), nil, nil, 2)
		local tag = K.label(b, "", 13, u2(0, 4, 1, -21), u2(1, -8, 0, 18), C.gold, nil, 1.5)
		local slot = new("Frame", { BackgroundColor3 = C.green, Size = UDim2.fromOffset(24, 22), Position = UDim2.fromOffset(4, 4), Visible = false, Parent = b })
		K.corner(slot, 8)
		K.stroke(slot, C.ink, 2)
		local sl = K.label(slot, "", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 0)
		local lock = K.icon(b, "Lock", UDim2.fromOffset(28, 28), u2(1, -4, 0, 4), Vector2.new(1, 0))
		K.press(b, function()
			picked = tech.id
			w.refresh(State.data)
		end)
		cards[tech.id] = { st = st, em = em, tag = tag, slot = slot, sl = sl, lock = lock }
	end
	K.list(list, nil, 10)
	local function page(i)
		local f = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, Parent = list })
		K.list(f, nil, 10)
		pages[i] = f
		return f
	end
	local function row(parent, title, color, order, techs)
		local f = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.35, Size = u2(1, 0, 0, 152), LayoutOrder = order, Parent = parent })
		K.corner(f, 16)
		K.stroke(f, color:Lerp(C.ink, 0.4), 2)
		K.label(f, title, 16, u2(0, 14, 0, 2), u2(1, -28, 0, 22), color, Enum.TextXAlignment.Left, 2)
		local r = new("Frame", { BackgroundTransparency = 1, Size = u2(1, -12, 0, 120), Position = UDim2.fromOffset(8, 26), Parent = f })
		K.list(r, Enum.FillDirection.Horizontal, 7, Enum.HorizontalAlignment.Left)
		for i, tech in ipairs(techs) do
			card(r, tech, i)
		end
	end
	local dojo = page(1)
	for elId, e in pairs(Config.Elements) do
		local path = Config.TechPaths[elId]
		if path and #path > 0 then
			local techs = {}
			for i, id in ipairs(path) do
				techs[i] = Config.TechById[id]
			end
			row(dojo, e.name:upper() .. " PATH", e.c1, e.order, techs)
		end
	end
	local function chunk(parent, title, color, source)
		local all, n = {}, 0
		for _, tech in ipairs(Config.Techniques) do
			if tech.source == source or (source == "body" and tech.swap) then
				table.insert(all, tech)
			end
		end
		for i = 1, #all, 4 do
			n += 1
			row(parent, n == 1 and title or "", color, n, { all[i], all[i + 1], all[i + 2], all[i + 3] })
		end
	end
	chunk(page(2), "SPIRIT EYE ARTS: each comes with its eye", Config.Elements.eye.c1, "eye")
	chunk(page(3), "BODY ARTS: opened by rebirths", Config.Elements.body.c1, "body")
	Menus.Tabs(w, { "Dojo", "Spirit Eyes", "Body Arts" }, { rgb(232, 84, 132), rgb(150, 70, 214), C.orange }, function(i)
		for k, p in ipairs(pages) do
			p.Visible = k == i
		end
	end)
	local shown
	function w.refresh(d)
		if not w.tab then
			w.pick(1)
		end
		if w.arg then
			picked = Config.TechById[w.arg] and w.arg or picked
			w.arg = nil
		end
		count.Text = "Learned " .. Formulas.techCount(d) .. " / " .. #Config.Techniques
		for id, c in pairs(cards) do
			local tech = Config.TechById[id]
			local owned = Formulas.ownsTech(d, id)
			c.lock.Visible = not owned
			c.em.set(K.Icons.Tech[id], tech.c1, tech.c2, not owned)
			c.st.Color = id == picked and Color3.new(1, 1, 1) or (owned and tech.c1 or C.ink)
			local lv = Formulas.mastery(d, id)
			c.tag.Text = tech.swap and "Key C" or owned and (lv >= Config.Mastery.max and "MASTERED" or "Mastery " .. lv) or (tech.source == "dojo" and Format.num(tech.cost) .. " Coins") or (tech.source == "eye" and Config.EyeById[tech.eye].name) or (tech.needRebirths .. " Rebirths")
			c.slot.Visible = false
			for slot, on in pairs(d.techSlots) do
				if on == id then
					c.slot.Visible = true
					c.sl.Text = slot
				end
			end
		end
		local tech = Config.TechById[picked]
		local e = Config.Elements[tech.element]
		if shown ~= picked then
			shown = picked
			preview.set(tech)
		end
		stroke.Color = tech.c1
		name.Text = tech.name
		el.Text = e.name:upper() .. (tech.big and "   GREAT TECHNIQUE" or "") .. (tech.seals and "   " .. tech.seals .. (tech.seals == 1 and " SEAL" or " SEALS") or "")
		el.TextColor3 = e.c1
		desc.Text = tech.desc
		local cd = Formulas.techCooldown(d, tech)
		stats.Text = (tech.factor and tech.factor > 0 and string.format("x%.1f Chi damage    ", Formulas.techFactor(d, tech)) or "") .. string.format("%.1f s cooldown", cd)
		local m = d.mastery[picked]
		local lv = m and m.level or 0
		local owned = Formulas.ownsTech(d, picked)
		bar.back.Visible = owned and not tech.swap
		if lv >= Config.Mastery.max then
			bar.set(1)
			barL.Text = "MASTERED  +60% damage, -30% cooldown"
		else
			local need = Formulas.masteryNeed(lv)
			bar.set((m and m.xp or 0) / need)
			barL.Text = "Mastery " .. lv .. "    " .. (m and m.xp or 0) .. " / " .. need .. " uses"
		end
		req.Text = ""
		learn.frame.Visible = not owned
		for slot, b in pairs(slots) do
			b.frame.Visible = owned and not tech.swap
			local need = Config.SlotRebirth[slot]
			if d.rebirths < need then
				b.set(slot .. ": Rebirth " .. need, C.grey)
			else
				b.set((d.techSlots[slot] == picked and "ON " or "EQUIP ") .. slot, d.techSlots[slot] == picked and C.blue or C.green)
			end
		end
		if tech.swap then
			req.Text = "Always ready on C"
		elseif not owned then
			if tech.source == "dojo" then
				local before = Formulas.techBefore(tech)
				if before and not d.techs[before.id] then
					req.Text = "Learn " .. before.name .. " first"
				elseif d.bestStage < tech.needBest then
					req.Text = "Clear Island " .. tech.needBest .. " first"
				end
				local ok = req.Text == "" and d.coins >= tech.cost
				learn.set("LEARN  " .. Format.num(tech.cost) .. " Coins", ok and C.gold or C.grey)
			elseif tech.source == "eye" then
				req.Text = "Awaken the " .. Config.EyeById[tech.eye].name
				learn.set("EYE SHRINE", rgb(150, 70, 214))
			else
				req.Text = "Opens at " .. tech.needRebirths .. " rebirths (you have " .. d.rebirths .. ")"
				learn.set("LOCKED", C.grey)
			end
		end
	end
end

-- Eye Shrine -------------------------------------------------------------------------------------------------
local function eyeArt(parent, e, px, pos, anchor)
	local f = K.emblem(parent, { "disk" }, e.c1, e.c2, px, pos, anchor)
	f.set({ e.motif, "disk" }, e.c1, e.c2)
	local pupil = new("Frame", { BackgroundColor3 = rgb(10, 4, 18), Size = UDim2.fromScale(0.24, 0.24), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = f.frame })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = pupil })
	return f
end
local function buildEyes()
	local w = Menus.Window("Eyes", "Eye Shrine", "Eyes", rgb(150, 70, 214), UDim2.fromOffset(820, 520))
	local have = K.label(w.head, "", 22, u2(0, 300, 0, 0), u2(1, -384, 1, 0), rgb(150, 255, 214), Enum.TextXAlignment.Right, 2.5)
	local total = 0
	for _, e in ipairs(Config.Eyes) do
		total += e.weight
	end
	local cards = {}
	for i, e in ipairs(Config.Eyes) do
		local r = Config.Rarities[e.rarity]
		local col, rowI = (i - 1) % 3, math.floor((i - 1) / 3)
		local f = new("Frame", { Name = e.id, BackgroundColor3 = e.c2:Lerp(C.deep, 0.5), Size = UDim2.fromOffset(254, 160), Position = UDim2.fromOffset(col * 264, rowI * 170), Parent = w.body })
		K.corner(f, 16)
		K.stroke(f, r.color, 3)
		local art = eyeArt(f, e, 84, UDim2.fromOffset(10, 10))
		K.label(f, e.name, 19, u2(0, 100, 0, 6), u2(1, -106, 0, 40), nil, Enum.TextXAlignment.Left, 2.5)
		K.label(f, e.rarity .. "   " .. string.format("%g%%", math.floor(e.weight / total * 1000 + 0.5) / 10), 14, u2(0, 100, 0, 46), u2(1, -106, 0, 20), r.color, Enum.TextXAlignment.Left, 1.5)
		K.label(f, "x" .. e.mult .. " Chi", 17, u2(0, 100, 0, 66), u2(1, -106, 0, 24), C.gold, Enum.TextXAlignment.Left, 2)
		K.label(f, Config.TechById[e.tech].name, 14, u2(0, 100, 0, 88), u2(1, -106, 0, 20), C.soft, Enum.TextXAlignment.Left, 1.5)
		local b = K.button({ Parent = f, Size = u2(1, -20, 0, 38), Position = u2(0, 10, 1, -46), Color = C.grey, Text = "", TextSize = 18, OnClick = function()
			State.Request("EquipEye", e.id)
		end })
		cards[e.id] = { b = b, art = art, e = e }
	end
	local roll = K.button({ Parent = w.body, Size = UDim2.fromOffset(380, 60), Position = u2(0.5, 0, 1, -62), AnchorPoint = Vector2.new(0.5, 0), Color = rgb(40, 180, 140), Text = "", TextSize = 25, OnClick = function()
		State.Request("RollEye")
	end })
	roll.frame.Name = "Roll"
	K.label(w.body, "A repeat gives " .. Config.EyeRoll.refund .. " Relics back", 14, u2(0.5, 200, 1, -46), UDim2.fromOffset(190, 30), C.soft, Enum.TextXAlignment.Left, 1.5)
	function w.refresh(d)
		have.Text = Format.num(d.relics) .. " Relics"
		for id, c in pairs(cards) do
			local own = d.eyes[id] == true
			c.art.set({ c.e.motif, "disk" }, c.e.c1, c.e.c2, not own and d.eye ~= id)
			if d.eye == id then
				c.b.set(own and "UNEQUIP" or "ON TRIAL", own and C.red or C.blue)
			else
				c.b.set(own and "EQUIP" or "NOT AWAKENED", own and C.green or C.grey)
			end
		end
		roll.set("AWAKEN AN EYE   " .. Config.EyeRoll.cost .. " Relics", d.relics >= Config.EyeRoll.cost and rgb(40, 180, 140) or C.grey)
	end
end

-- Reveals --------------------------------------------------------------------------------------------------------
local function lines(layer, list)
	for _, l in ipairs(list) do
		local t = K.label(layer, l[1], l[3], u2(0.5, 0, l[2], 0), UDim2.fromOffset(1000, l[3] + 18), l[4], nil, 4.5)
		t.AnchorPoint = Vector2.new(0.5, 0.5)
	end
end
local function open(alpha)
	local layer = Menus2.Layer()
	layer.Visible = true
	layer.BackgroundTransparency = 1
	K.tween(layer, 0.2, { BackgroundTransparency = alpha or 0.3 })
	return layer
end

local function techReveal(id)
	local tech = Config.TechById[id]
	local layer = open()
	Sound.Play("unlock", 1.05)
	Menus2.Rays(layer, tech.c1, 620, UDim2.fromScale(0.5, 0.42))
	local em = K.emblem(layer, K.Icons.Tech[id], tech.c1, tech.c2, 210, UDim2.fromScale(0.5, 0.42), Vector2.new(0.5, 0.5))
	K.stroke(em.frame, C.gold, 5)
	local sc = new("UIScale", { Scale = 0.1, Parent = em.frame })
	K.tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	lines(layer, { { "NEW TECHNIQUE!", 0.12, 44, C.gold }, { tech.name, 0.72, 48, Color3.new(1, 1, 1) }, { tech.desc, 0.8, 22, tech.c1 } })
	task.wait(0.3)
	Menus2.WaitClick(2.2)
end

-- The roll: eyes flick past inside one great eye, then yours opens
local function eyeReveal(id, isNew)
	local e = Config.EyeById[id]
	local r = Config.Rarities[e.rarity]
	local layer = open(0.12)
	local head = K.label(layer, "THE SHRINE OPENS...", 40, u2(0.5, 0, 0.12, 0), UDim2.fromOffset(900, 56), rgb(230, 160, 255), nil, 5)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	local lid = new("Frame", { BackgroundColor3 = rgb(250, 240, 255), Size = UDim2.fromOffset(620, 20), Position = UDim2.fromScale(0.5, 0.44), AnchorPoint = Vector2.new(0.5, 0.5), ClipsDescendants = true, Parent = layer })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = lid })
	K.stroke(lid, rgb(196, 60, 220), 6)
	local art
	local t0, T, last = os.clock(), 1.9, 0
	while os.clock() - t0 < T do
		local a = (os.clock() - t0) / T
		lid.Size = UDim2.fromOffset(620, 20 + 280 * math.min(1, a * 2.4) * (0.94 + 0.06 * math.sin(a * 60)))
		local n = math.floor((1 - (1 - a) ^ 2) * 22)
		if n ~= last then
			last = n
			if art then
				art.frame:Destroy()
			end
			art = eyeArt(lid, Config.Eyes[n % #Config.Eyes + 1], 240, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			Sound.Play("click", 1 + a * 0.6, 0.3)
		end
		task.wait()
	end
	if art then
		art.frame:Destroy()
	end
	Menus2.Rays(layer, e.c1, 760, UDim2.fromScale(0.5, 0.44))
	art = eyeArt(lid, e, 270, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	lid.ZIndex = 3
	local sc = new("UIScale", { Scale = 0.4, Parent = art.frame })
	K.tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	Sound.Play("unlock", isNew and 0.9 or 1.2)
	head.Text = isNew and "SPIRIT EYE AWAKENED!" or "YOU ALREADY HAVE THIS EYE"
	head.TextColor3 = isNew and C.gold or C.soft
	lines(layer, { { e.name, 0.74, 48, Color3.new(1, 1, 1) }, { isNew and (e.rarity .. "   x" .. e.mult .. " Chi   +   " .. Config.TechById[e.tech].name) or ("+" .. Config.EyeRoll.refund .. " Relics back"), 0.82, 26, r.color } })
	task.wait(0.4)
	Menus2.WaitClick(3)
end

-- A guardian reaching a new form: the old one trembles and breaks, the new one steps out in what it now wears,
-- strikes once with the blow it has learned, and says what is new.
local function stageReveal(id, stage)
	local def = Config.Form(id, stage)
	local gain = def.gain or Moves.Stages[stage].gain
	local form = Moves.Form(id, stage) or def.name
	Menus.Close()
	local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	Sound.Play("awakenRise", 1, 0.7)
	if hrp then
		Fx.Column(hrp, def.c1, def.c2, true)
		Fx.Shake(1 + stage * 0.3)
	end
	local layer = open(0.1)
	Menus2.Rays(layer, def.c1, 820 + stage * 60, UDim2.fromScale(0.5, 0.45))
	local host = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(700, 540), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2, Parent = layer })
	local view = FormView.New(host, { Size = UDim2.fromScale(1, 1), ZIndex = 2 }, { height = 14, turn = false })
	view.set(id, stage - 1)
	local head = K.label(layer, "AWAKENING", 40, u2(0.5, 0, 0.08, 0), UDim2.fromOffset(900, 56), C.gold, nil, 5)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	local flash = new("Frame", { BackgroundColor3 = def.c1, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = layer })
	Fx.Run(1.2, function(a)
		view.base = CFrame.new(math.sin(a * 80) * 0.3 * a, 0, 0)
	end, function()
		if not layer.Parent then
			return
		end
		view.base = CFrame.new()
		view.set(id, stage)
		flash.BackgroundTransparency = 0.1
		K.tween(flash, 0.8, { BackgroundTransparency = 1 })
		Sound.Play("awakenUp", 1.15 - stage * 0.06, 0.8)
		head.Text = "STAGE " .. stage .. "  -  " .. Config.Awaken.stages[stage].name
		lines(layer, { { form, 0.8, 50, Color3.new(1, 1, 1) }, { "NEW:  " .. gain, 0.875, 26, C.gold } })
	end)
	Fx.After(2, function()
		if layer.Parent then
			view.strike()
			Sound.Play("fin_" .. (def.voice or id), 1, 0.8)
		end
	end)
	task.wait(1.7)
	Menus2.WaitClick(3.2)
	view.kill()
end

-- A guardian with figures of its own evolves in the world itself: a film. Where there can be none, the page above.
local RISES = { varekh = "VarekhRise", caldrith = "CaldrithRise", salvation = "SalvRise" }
local filmed = {}
local function evolve(id, stage)
	local def = Config.Form(id, stage)
	if not def.look then
		return stageReveal(id, stage)
	end
	-- asked for twice (the admin button and the server's answer): once is enough
	local key = id .. stage
	if os.clock() - (filmed[key] or -99) < 6 then
		return
	end
	filmed[key] = os.clock()
	Menus.Close()
	local t0 = os.clock()
	while (State.casting or State.showing) and os.clock() - t0 < 10 do
		task.wait(0.1)
	end
	local Rise = require(script.Parent[RISES[id] or "VarekhRise"])
	local x = Ultimate.Scene(def, stage, Rise.Time[stage], Rise.Play)
	if not x then
		return stageReveal(id, stage)
	end
	t0 = os.clock()
	while not x.over and os.clock() - t0 < 12 do
		task.wait(0.1)
	end
	filmed[key] = os.clock()
end

function Menus3.Start()
	State.On("Evolve", function(id, stage)
		Menus2.Enqueue(function()
			evolve(id, stage)
		end)
	end)
	buildTechniques()
	buildEyes()
	State.On("Fx:TechLearned", function(id)
		Menus2.Enqueue(function()
			techReveal(id)
		end)
	end)
	State.On("Fx:EyeRoll", function(id, isNew)
		Menus2.Enqueue(function()
			eyeReveal(id, isNew)
		end)
	end)
	State.On("Fx:Awakened", function(id, level)
		local now, before = Formulas.stage(level), Formulas.stage(level - 1)
		if now > before then
			Menus2.Enqueue(function()
				evolve(id, now)
			end)
		end
	end)
end

return Menus3
