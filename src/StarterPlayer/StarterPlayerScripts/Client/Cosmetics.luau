-- StarterPlayer.StarterPlayerScripts.Client.Cosmetics (ModuleScript)
-- Every player's look, built on each client from replicated attributes: the living guardian (five
-- manifestation stages, attacks, camera fade), Spirit Shield, beast cloak, following summons, title.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local CharAnim = require(script.Parent.CharAnim)
local BodyMoves = require(script.Parent.BodyMoves)
local Rig = require(script.Parent.Rig)
local Gear = require(script.Parent.Gear)
local Gait = require(script.Parent.Gait)
local Life = require(script.Parent.Life)
local Alive = require(script.Parent.Alive)
local Regalia = require(script.Parent.Regalia)
local Shapes = require(script.Parent.Shapes)
local Shine = require(script.Parent.Shine)
local V = Icons.Vfx

local Cosmetics = {}
local me = Players.LocalPlayer
local Assets = ReplicatedStorage:WaitForChild("Assets")
local folder = workspace:WaitForChild("ClientFx")
local looks = {} -- [player] = { char, g (guardian), cloak = {}, followers = {}, tag }
local WHITE = Color3.new(1, 1, 1)
local OWN = { 1, 0.94, 0.86, 0.77, 0.64 }
local SEEN = 170 -- other players' guardians further away than this are not drawn

local function emitter(parent, tex, c1, c2, props)
	local e = Instance.new("ParticleEmitter")
	e.Texture = tex
	e.Color = ColorSequence.new(c1, c2)
	e.LightEmission = 0.8
	e.LightInfluence = 0
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Parent = parent
	return e
end
Cosmetics.Emitter = emitter

function Cosmetics.GuardianDef(player)
	return Config.Form(player:GetAttribute("Guardian") or "monk", player:GetAttribute("GuardianStage"))
end

-- Guardian acts: keys = { t, p = { Joint = {x,y,z} }, fwd, up } (degrees; fwd / up in guardian heights) ---------
local IDLE = { ArmR = { 16, 0, 14 }, ForeR = { 58, 0, 0 }, Hand = { -66, 0, 0 }, ArmL = { 12, 0, -14 }, ForeL = { 44, 0, 0 }, Body = { 0, 0, 0 }, Head = { 0, 0, 0 },
	ArmR2 = { 40, 0, 44 }, ForeR2 = { 60, 0, 0 }, HandR2 = { -70, 0, 0 }, ArmL2 = { 40, 0, -44 }, ForeL2 = { 60, 0, 0 }, HandL2 = { -70, 0, 0 },
	ArmR3 = { 10, 0, 34 }, ForeR3 = { 50, 0, 0 }, HandR3 = { -60, 0, 0 }, ArmL3 = { 10, 0, -34 }, ForeL3 = { 50, 0, 0 }, HandL3 = { -60, 0, 0 } }
-- How each weapon is carried while nothing happens (added over IDLE).
local STANCE = {
	staff = { ArmR = { 24, -8, 16 }, ForeR = { 34, 0, 0 }, Hand = { -58, 0, 0 }, ArmL = { 50, -34, 0 }, ForeL = { 98, 0, 0 }, Head = { -4, 0, 0 } }, -- one hand in prayer
	spear = { ArmR = { 20, 12, 12 }, ForeR = { 52, 0, 0 }, Hand = { -138, 0, 0 }, ArmL = { 54, -30, 0 }, ForeL = { 48, 0, 0 }, Body = { -3, -20, 0 } }, -- levelled
	trident = { ArmR = { 40, -18, 20 }, ForeR = { 22, 0, 0 }, Hand = { -62, 0, 0 }, ArmL = { 6, 0, -34 }, ForeL = { 74, 0, 0 }, Body = { 0, 8, 0 } }, -- planted, hand on the hip
	odachi = { ArmR = { 22, 10, 10 }, ForeR = { 118, 0, 0 }, Hand = { -84, 0, 0 }, ArmL = { 8, 0, -30 }, ForeL = { 62, 0, 0 }, Body = { 0, 10, 0 } }, -- on the shoulder
	katana = { ArmR = { 22, 14, 10 }, ForeR = { 22, 0, 0 }, Hand = { -126, 0, 0 }, ArmL = { 26, -26, 0 }, ForeL = { 58, 0, 0 }, Body = { -4, -16, 0 } }, -- low, point ahead
	bow = { ArmR = { 36, -12, 10 }, ForeR = { 14, 0, 0 }, Hand = { -52, 0, 0 }, ArmL = { 12, 0, -20 }, ForeL = { 44, 0, 0 }, Body = { 0, -14, 0 } },
	club = { ArmR = { 14, 0, 32 }, ForeR = { 122, 0, 0 }, Hand = { -80, 0, 0 }, ArmL = { 4, 0, -42 }, ForeL = { 66, 0, 0 }, Body = { 3, 6, 0 } },
	ringstaff = { ArmR = { 30, -6, 18 }, ForeR = { 38, 0, 0 }, Hand = { -70, 0, 0 }, ArmL = { 46, -46, 0 }, ForeL = { 102, 0, 0 }, Head = { 4, 0, 0 } },
	hammer = { ArmR = { 18, 6, 20 }, ForeR = { 112, 0, 0 }, Hand = { -68, 0, 0 }, ArmL = { 14, 0, -36 }, ForeL = { 40, 0, 0 }, Body = { 4, 0, 0 } },
	sunblade = { ArmR = { 32, 26, 0 }, ForeR = { 94, 0, 0 }, Hand = { -126, 0, 0 }, ArmL = { 12, 0, -26 }, ForeL = { 60, 0, 0 }, Head = { 5, 0, 0 } }, -- a salute
	naginata = { ArmR = { -20, 0, 24 }, ForeR = { 20, 0, 0 }, Hand = { -76, 0, 0 }, ArmL = { 34, -8, -10 }, ForeL = { 30, 0, 0 }, Body = { 0, -22, 0 } }, -- along the side
	greatblade = { ArmR = { 24, -10, 18 }, ForeR = { 44, 0, 0 }, Hand = { -62, 0, 0 }, ArmL = { 58, -20, 0 }, ForeL = { 66, 0, 0 }, Head = { 6, 0, 0 } },
	sixblades = { ArmR = { 30, 10, 14 }, ForeR = { 62, 0, 0 }, Hand = { -96, 0, 0 }, ArmL = { 30, -10, -14 }, ForeL = { 62, 0, 0 } },
	eclipseblade = { ArmR = { 26, -14, 14 }, ForeR = { 40, 0, 0 }, Hand = { -62, 0, 0 }, ArmL = { 60, 40, 0 }, ForeL = { 104, 0, 0 }, Head = { 8, 0, 0 }, Body = { 2, 6, 0 } }, -- planted before it, the other hand behind its back
	-- the five of Varekh: hands hanging, a hand open for the ring, the sun held before him, the blade low behind, the wheel
	shade = { ArmR = { 6, 0, 16 }, ForeR = { 24, 0, 0 }, Hand = { -20, 0, 0 }, ArmL = { 4, 0, -16 }, ForeL = { 22, 0, 0 }, Body = { -4, 0, 0 }, Head = { -8, 0, 0 } },
	halo = { ArmR = { 26, 0, 40 }, ForeR = { 34, 0, 0 }, Hand = { -30, 0, 0 }, ArmL = { 26, 0, -40 }, ForeL = { 34, 0, 0 }, Head = { 6, 0, 0 } },
	bearer = { ArmR = { 58, -16, 0 }, ForeR = { 62, 0, 0 }, Hand = { -30, 0, 0 }, ArmL = { -8, 0, -22 }, ForeL = { 26, 0, 0 }, Body = { 0, 10, 0 }, Head = { -4, -8, 0 } },
	vowblade = { ArmR = { -14, 0, 26 }, ForeR = { 16, 0, 0 }, Hand = { -64, 0, 0 }, ArmL = { 44, 30, 0 }, ForeL = { 88, 0, 0 }, Body = { 0, -18, 0 }, Head = { 0, 14, 0 } },
	dawnblade = { ArmR = { 30, 0, 52 }, ForeR = { 22, 0, 0 }, Hand = { -72, 0, 0 }, ArmL = { 70, -10, -14 }, ForeL = { 70, 0, 0 }, Body = { 6, 0, 0 }, Head = { 10, 0, 0 } },
	-- the drowned knight: bent under his own shoulders, the point of the sword on the ground behind him, one arm dead
	tidesword = { ArmR = { -22, 0, 18 }, ForeR = { 14, 0, 0 }, Hand = { -224, 6, 16 }, ArmL = { 26, 0, -7 }, ForeL = { 9, 0, 0 }, Body = { -30, -18, 4 }, Tail = { -5, -12, 0 }, Head = { 20, 26, -6 },
		LegBR = { 4, 0, 10 }, ShinBR = { -36, 0, 0 }, LegBL = { 34, 0, -7 }, ShinBL = { -44, 0, 0 } },
	-- the same man on a page, where nobody walks: leaning on it, the point before his feet
	tideshown = { ArmR = { 26, 0, 20 }, ForeR = { 26, 0, 0 }, Hand = { -18, 152, -173 }, ArmL = { 8, 0, -9 }, ForeL = { 14, 0, 0 }, Body = { -13, -16, 3 }, Tail = { -3, -10, 0 }, Head = { 6, 20, -5 },
		LegBR = { 2, 0, 10 }, ShinBR = { -22, 0, 0 }, LegBL = { 22, 0, -7 }, ShinBL = { -28, 0, 0 } },
	-- the keeper of hours: straight as a clock hand, the blade low behind him; on a page it stands before him, both hands on it
	hourblade = { ArmR = { -14, 0, 20 }, ForeR = { 20, 0, 0 }, Hand = { -244, 0, 10 }, ArmL = { 28, -20, 0 }, ForeL = { 66, 0, 0 }, Body = { 2, -24, 0 }, Tail = { 0, -14, 0 }, Head = { 0, 26, 0 },
		LegBR = { -8, 0, 8 }, ShinBR = { -14, 0, 0 }, LegBL = { 14, 0, -6 }, ShinBL = { -16, 0, 0 } },
	hourbladeshown = { ArmR = { 20, 0, 26 }, ForeR = { 30, 0, 0 }, Hand = { -86, -30, 14 }, ArmL = { 34, -24, 0 }, ForeL = { 78, 0, 0 }, Body = { 3, -16, 0 }, Tail = { 0, -10, 0 }, Head = { 2, 20, -3 },
		LegBR = { -7, 0, 9 }, ShinBR = { -14, 0, 0 }, LegBL = { 14, 0, -6 }, ShinBL = { -16, 0, 0 } },
	glaive = { ArmR = { 16, -10, 26 }, ForeR = { 62, 0, 0 }, Hand = { -34, 0, 0 }, ArmL = { 18, 0, -32 }, ForeL = { 54, 0, 0 }, Body = { 0, 12, 0 } },
}
local ACTS = {
	strike1 = { len = 0.46, keys = {
		{ t = 0, p = { ArmR = { 96, -70, 0 }, ForeR = { 24, 0, 0 }, Hand = { -150, 0, 0 }, Body = { -6, -28, 0 } }, fwd = 0.05 },
		{ t = 0.12, p = { ArmR = { 84, 60, 0 }, ForeR = { 8, 0, 0 }, Hand = { -168, 0, 0 }, Body = { -12, 34, 0 } }, fwd = 0.34 },
		{ t = 0.24, p = { ArmR = { 74, 78, 0 }, ForeR = { 14, 0, 0 }, Hand = { -160, 0, 0 }, Body = { -10, 42, 0 } }, fwd = 0.3 }, { t = 0.46, p = IDLE, fwd = 0 } } },
	strike2 = { len = 0.46, keys = {
		{ t = 0, p = { ArmR = { 84, 70, 0 }, ForeR = { 40, 0, 0 }, Hand = { -150, 0, 0 }, Body = { -4, 34, 0 } }, fwd = 0.08 },
		{ t = 0.12, p = { ArmR = { 92, -52, 0 }, ForeR = { 6, 0, 0 }, Hand = { -172, 0, 0 }, Body = { -12, -34, 0 } }, fwd = 0.34 },
		{ t = 0.24, p = { ArmR = { 84, -66, 0 }, ForeR = { 12, 0, 0 }, Hand = { -160, 0, 0 }, Body = { -10, -40, 0 } }, fwd = 0.3 }, { t = 0.46, p = IDLE, fwd = 0 } } },
	strike3 = { len = 0.54, keys = {
		{ t = 0, p = { ArmR = { 190, 0, 0 }, ForeR = { 40, 0, 0 }, Hand = { -160, 0, 0 }, ArmL = { 176, 0, 0 }, ForeL = { 40, 0, 0 }, Body = { 14, 0, 0 } }, up = 0.1 },
		{ t = 0.15, p = { ArmR = { 52, 6, 0 }, ForeR = { 6, 0, 0 }, Hand = { -140, 0, 0 }, ArmL = { 50, -10, 0 }, ForeL = { 10, 0, 0 }, Body = { -32, 0, 0 } }, fwd = 0.36, up = -0.06 },
		{ t = 0.3, p = { ArmR = { 48, 6, 0 }, ForeR = { 8, 0, 0 }, Hand = { -136, 0, 0 }, ArmL = { 46, -10, 0 }, Body = { -28, 0, 0 } }, fwd = 0.3, up = -0.04 }, { t = 0.54, p = IDLE, fwd = 0 } } },
	-- the guardians' styles: spin = degrees the whole figure turns
	thrust = { len = 0.4, keys = {
		{ t = 0, p = { ArmR = { 40, -10, 20 }, ForeR = { 110, 0, 0 }, Hand = { -150, 0, 0 }, ArmL = { 70, 0, 0 }, Body = { 6, -30, 0 } }, fwd = -0.08 },
		{ t = 0.08, p = { ArmR = { 92, 4, 0 }, ForeR = { 2, 0, 0 }, Hand = { -178, 0, 0 }, ArmL = { -20, 0, -30 }, Body = { -18, 26, 0 } }, fwd = 0.46 },
		{ t = 0.22, p = { ArmR = { 90, 4, 0 }, ForeR = { 2, 0, 0 }, Hand = { -178, 0, 0 }, ArmL = { -20, 0, -30 }, Body = { -16, 26, 0 } }, fwd = 0.4 }, { t = 0.4, p = IDLE, fwd = 0 } } },
	whirl = { len = 0.5, spin = 360, keys = {
		{ t = 0, p = { ArmR = { 90, -70, 0 }, ForeR = { 6, 0, 0 }, Hand = { -170, 0, 0 }, ArmL = { 88, 70, 0 }, ForeL = { 6, 0, 0 }, Body = { -6, 0, 0 } }, fwd = 0.1 },
		{ t = 0.34, p = { ArmR = { 90, -74, 0 }, ForeR = { 4, 0, 0 }, Hand = { -172, 0, 0 }, ArmL = { 88, 74, 0 }, ForeL = { 4, 0, 0 }, Body = { -8, 0, 0 } }, fwd = 0.2, up = 0.04 }, { t = 0.5, p = IDLE, fwd = 0 } } },
	palm = { len = 0.52, keys = {
		{ t = 0, p = { ArmL = { 186, 0, -6 }, ForeL = { 20, 0, 0 }, ArmR = { 20, 0, 40 }, Body = { 16, 14, 0 } }, up = 0.1 },
		{ t = 0.13, p = { ArmL = { 62, 6, 0 }, ForeL = { 2, 0, 0 }, ArmR = { -10, 0, 40 }, Body = { -28, -18, 0 } }, fwd = 0.34, up = -0.06 },
		{ t = 0.34, p = { ArmL = { 58, 6, 0 }, ForeL = { 4, 0, 0 }, ArmR = { -10, 0, 40 }, Body = { -26, -18, 0 } }, fwd = 0.3, up = -0.05 }, { t = 0.52, p = IDLE, fwd = 0 } } },
	cross = { len = 0.46, keys = {
		{ t = 0, p = { ArmR = { 160, -50, 0 }, ForeR = { 10, 0, 0 }, Hand = { -170, 0, 0 }, ArmL = { 160, 50, 0 }, ForeL = { 10, 0, 0 }, Body = { 8, 0, 0 } }, fwd = 0.05 },
		{ t = 0.12, p = { ArmR = { 50, 60, 0 }, ForeR = { 6, 0, 0 }, Hand = { -160, 0, 0 }, ArmL = { 50, -60, 0 }, ForeL = { 6, 0, 0 }, Body = { -20, 10, 0 } }, fwd = 0.36 },
		{ t = 0.24, p = { ArmR = { 70, -70, 0 }, ForeR = { 6, 0, 0 }, Hand = { -168, 0, 0 }, ArmL = { 70, 70, 0 }, ForeL = { 6, 0, 0 }, Body = { -12, -10, 0 } }, fwd = 0.3 }, { t = 0.46, p = IDLE, fwd = 0 } } },
	throw = { len = 0.6, keys = {
		{ t = 0, p = { ArmR = { 170, 0, 20 }, ForeR = { 60, 0, 0 }, Hand = { -120, 0, 0 }, ArmL = { 80, 0, 0 }, Body = { 14, -34, 0 } }, fwd = -0.04 },
		{ t = 0.14, p = { ArmR = { 84, 14, 0 }, ForeR = { 2, 0, 0 }, Hand = { -178, 0, 0 }, ArmL = { -20, 0, -30 }, Body = { -24, 32, 0 } }, fwd = 0.32 },
		{ t = 0.38, p = { ArmR = { 78, 20, 0 }, ForeR = { 4, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { -20, 0, -30 }, Body = { -20, 34, 0 } }, fwd = 0.28 }, { t = 0.6, p = IDLE, fwd = 0 } } },
	iai = { len = 0.44, keys = { -- from the hip, one line
		{ t = 0, p = { ArmR = { 50, 70, 0 }, ForeR = { 60, 0, 0 }, Hand = { -60, 0, 60 }, ArmL = { 40, 20, 0 }, ForeL = { 60, 0, 0 }, Body = { -14, 34, 0 } }, fwd = 0.1 },
		{ t = 0.06, p = { ArmR = { 92, -58, 0 }, ForeR = { 2, 0, 0 }, Hand = { -178, 0, 0 }, ArmL = { 20, 0, -40 }, Body = { -10, -40, 0 } }, fwd = 0.5 },
		{ t = 0.26, p = { ArmR = { 90, -62, 0 }, ForeR = { 4, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { 18, 0, -42 }, Body = { -8, -42, 0 } }, fwd = 0.44 }, { t = 0.44, p = IDLE, fwd = 0 } } },
	shoot = { len = 0.44, keys = {
		{ t = 0, p = { ArmR = { 90, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 90, 0, 0 }, ForeL = { 100, 0, 0 }, Body = { 6, -28, 0 } } },
		{ t = 0.08, p = { ArmR = { 94, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 90, 24, 0 }, ForeL = { 122, 0, 0 }, Body = { 8, -32, 0 } } },
		{ t = 0.16, p = { ArmR = { 98, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 70, -60, 0 }, ForeL = { 20, 0, 0 }, Body = { 4, -28, 0 } } }, { t = 0.44, p = IDLE } } },
	shootUp = { len = 0.62, keys = {
		{ t = 0, p = { ArmR = { 120, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 120, 0, 0 }, ForeL = { 100, 0, 0 }, Body = { 14, -24, 0 }, Head = { 14, 0, 0 } } },
		{ t = 0.12, p = { ArmR = { 158, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 140, 20, 0 }, ForeL = { 122, 0, 0 }, Body = { 24, -28, 0 }, Head = { 24, 0, 0 } }, up = 0.05 },
		{ t = 0.34, p = { ArmR = { 160, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 100, -50, 0 }, ForeL = { 20, 0, 0 }, Body = { 22, -26, 0 }, Head = { 24, 0, 0 } }, up = 0.06 }, { t = 0.62, p = IDLE } } },
	stomp = { len = 0.56, keys = {
		{ t = 0, p = { ArmR = { 120, 0, 40 }, ForeR = { 60, 0, 0 }, ArmL = { 120, 0, -40 }, ForeL = { 60, 0, 0 }, Body = { 10, 0, 0 } }, up = 0.26 },
		{ t = 0.12, p = { ArmR = { 30, 0, 40 }, ForeR = { 20, 0, 0 }, ArmL = { 30, 0, -40 }, ForeL = { 20, 0, 0 }, Body = { -26, 0, 0 } }, fwd = 0.2, up = -0.12 },
		{ t = 0.34, p = { ArmR = { 28, 0, 40 }, ForeR = { 20, 0, 0 }, ArmL = { 28, 0, -40 }, ForeL = { 20, 0, 0 }, Body = { -22, 0, 0 } }, fwd = 0.18, up = -0.1 }, { t = 0.56, p = IDLE } } },
	drum2 = { len = 0.66, keys = {
		{ t = 0, p = { ArmR = { 170, 0, 20 }, ForeR = { 50, 0, 0 }, Hand = { -120, 0, 0 }, ArmL = { 60, 0, -10 }, ForeL = { 20, 0, 0 }, Body = { 6, -12, 0 } }, up = 0.06 },
		{ t = 0.1, p = { ArmR = { 56, 0, 6 }, ForeR = { 10, 0, 0 }, Hand = { -110, 0, 0 }, ArmL = { 170, 0, -20 }, ForeL = { 50, 0, 0 }, Body = { -18, 14, 0 } }, fwd = 0.24 },
		{ t = 0.3, p = { ArmR = { 140, 0, 20 }, ForeR = { 50, 0, 0 }, Hand = { -120, 0, 0 }, ArmL = { 56, 0, -6 }, ForeL = { 10, 0, 0 }, Body = { -22, -14, 0 } }, fwd = 0.26 }, { t = 0.66, p = IDLE, fwd = 0 } } },
	fan = { len = 0.46, keys = {
		{ t = 0, p = { ArmR = { 90, 90, 0 }, ForeR = { 90, 0, 0 }, Hand = { -140, 0, 0 }, ArmL = { 90, -90, 0 }, ForeL = { 90, 0, 0 }, Body = { -10, 0, 0 } }, fwd = 0.04 },
		{ t = 0.1, p = { ArmR = { 92, -60, 0 }, ForeR = { 2, 0, 0 }, Hand = { -170, 0, 0 }, ArmL = { 92, 60, 0 }, ForeL = { 2, 0, 0 }, Body = { 10, 0, 0 } }, fwd = 0.22, up = 0.06 },
		{ t = 0.26, p = { ArmR = { 88, -74, 0 }, ForeR = { 4, 0, 0 }, Hand = { -168, 0, 0 }, ArmL = { 88, 74, 0 }, ForeL = { 4, 0, 0 }, Body = { 10, 0, 0 } }, fwd = 0.18, up = 0.05 }, { t = 0.46, p = IDLE, fwd = 0 } } },
	claw = { len = 0.44, keys = {
		{ t = 0, p = { ArmL = { 150, 60, 0 }, ForeL = { 50, 0, 0 }, ArmR = { 10, 0, 30 }, Body = { 6, 28, 0 } }, fwd = 0.04 },
		{ t = 0.1, p = { ArmL = { 60, -50, 0 }, ForeL = { 14, 0, 0 }, ArmR = { -10, 0, 40 }, Body = { -20, -34, 0 } }, fwd = 0.44 },
		{ t = 0.24, p = { ArmL = { 50, -64, 0 }, ForeL = { 18, 0, 0 }, ArmR = { -10, 0, 40 }, Body = { -16, -38, 0 } }, fwd = 0.38 }, { t = 0.44, p = IDLE, fwd = 0 } } },
	heaven = { len = 0.84, keys = { -- both hands to the sky, then down
		{ t = 0, p = { ArmR = { 90, 0, 30 }, ArmL = { 90, 0, -30 }, Body = { -8, 0, 0 } } },
		{ t = 0.14, p = { ArmR = { 184, 0, 20 }, ForeR = { 6, 0, 0 }, Hand = { -184, 0, 0 }, ArmL = { 184, 0, -20 }, ForeL = { 6, 0, 0 }, Body = { 16, 0, 0 }, Head = { 18, 0, 0 } }, up = 0.14 },
		{ t = 0.32, p = { ArmR = { 190, 0, 18 }, ForeR = { 8, 0, 0 }, Hand = { -186, 0, 0 }, ArmL = { 190, 0, -18 }, ForeL = { 8, 0, 0 }, Body = { 18, 0, 0 }, Head = { 18, 0, 0 } }, up = 0.16 },
		{ t = 0.42, p = { ArmR = { 56, 0, 4 }, ForeR = { 4, 0, 0 }, Hand = { -140, 0, 0 }, ArmL = { 56, 0, -4 }, ForeL = { 4, 0, 0 }, Body = { -32, 0, 0 } }, fwd = 0.28, up = -0.08 }, { t = 0.84, p = IDLE, fwd = 0 } } },
	hundred = { len = 0.66, keys = {} },
	-- techniques: lunge with the caster, throw what the caster throws, or raise both arms
	lunge = { len = 0.8, keys = {
		{ t = 0, p = { ArmR = { -30, 0, 20 }, ForeR = { 80, 0, 0 }, Body = { 8, -20, 0 } }, fwd = -0.05 },
		{ t = 0.12, p = { ArmR = { 92, 6, 0 }, ForeR = { 4, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { -30, 0, -20 }, Body = { -20, 26, 0 } }, fwd = 0.6 },
		{ t = 0.5, p = { ArmR = { 90, 6, 0 }, ForeR = { 4, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { -30, 0, -20 }, Body = { -20, 26, 0 } }, fwd = 0.55 }, { t = 0.8, p = IDLE, fwd = 0 } } },
	hold = { len = 0.95, keys = { -- giant hand above the head, charging, then thrown forward
		{ t = 0, p = { ArmL = { 60, 0, -20 }, ForeL = { 60, 0, 0 } } },
		{ t = 0.16, p = { ArmL = { 178, 0, -8 }, ForeL = { 20, 0, 0 }, Body = { 12, 12, 0 }, Head = { 14, 0, 0 } }, up = 0.06 },
		{ t = 0.68, p = { ArmL = { 184, 0, -8 }, ForeL = { 30, 0, 0 }, Body = { 16, 16, 0 }, Head = { 16, 0, 0 } }, up = 0.08 },
		{ t = 0.8, p = { ArmL = { 70, 10, 0 }, ForeL = { 4, 0, 0 }, Body = { -22, -22, 0 } }, fwd = 0.3 }, { t = 0.95, p = IDLE, fwd = 0.1 } } },
	cast = { len = 1.3, keys = {
		{ t = 0, p = IDLE }, { t = 0.25, p = { ArmR = { 150, 0, 40 }, ForeR = { 20, 0, 0 }, Hand = { -160, 0, 0 }, ArmL = { 150, 0, -40 }, ForeL = { 20, 0, 0 }, Body = { 12, 0, 0 }, Head = { 12, 0, 0 } }, up = 0.1 },
		{ t = 0.6, p = { ArmR = { 158, 0, 46 }, ForeR = { 16, 0, 0 }, Hand = { -160, 0, 0 }, ArmL = { 158, 0, -46 }, ForeL = { 16, 0, 0 }, Body = { 14, 0, 0 }, Head = { 14, 0, 0 } }, up = 0.12 },
		{ t = 0.78, p = { ArmR = { 70, 0, 14 }, ForeR = { 10, 0, 0 }, Hand = { -150, 0, 0 }, ArmL = { 70, 0, -14 }, ForeL = { 10, 0, 0 }, Body = { -22, 0, 0 } }, fwd = 0.24 }, { t = 1.3, p = IDLE, fwd = 0 } } },
	raise = { len = 1.4, keys = {
		{ t = 0, p = IDLE }, { t = 0.3, p = { ArmR = { 186, 0, 6 }, ForeR = { 4, 0, 0 }, Hand = { -180, 0, 0 }, ArmL = { -10, 0, -40 }, Body = { 10, 0, 0 }, Head = { 16, 0, 0 } }, up = 0.12 },
		{ t = 1.1, p = { ArmR = { 188, 0, 4 }, ForeR = { 2, 0, 0 }, Hand = { -182, 0, 0 }, ArmL = { -14, 0, -44 }, Body = { 12, 0, 0 }, Head = { 18, 0, 0 } }, up = 0.14 }, { t = 1.4, p = IDLE, up = 0 } } },
	guard = { len = 0.5, keys = { { t = 0, p = IDLE }, { t = 0.1, p = { ArmR = { 80, 50, 0 }, ForeR = { 40, 0, 0 }, ArmL = { 80, -50, 0 }, ForeL = { 40, 0, 0 }, Body = { -14, 0, 0 } }, fwd = 0.2 }, { t = 0.5, p = IDLE } } },
	-- ultimates
	palms = { len = 1.5, keys = {} },
	drum = { len = 1.2, keys = {} },
	bow = { len = 1.8, keys = { -- left arm holds, right hand draws, then lets go
		{ t = 0, p = IDLE }, { t = 0.3, p = { ArmR = { 86, -10, 0 }, ForeR = { 6, 0, 0 }, Hand = { -92, 0, 0 }, ArmL = { 80, -44, 0 }, ForeL = { 96, 0, 0 }, Body = { 12, -22, 0 }, Head = { 14, 0, 0 } } },
		{ t = 0.6, p = { ArmR = { 92, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 92, 10, 0 }, ForeL = { 118, 0, 0 }, Body = { 16, -30, 0 }, Head = { 16, 0, 0 } } },
		{ t = 1.55, p = { ArmR = { 94, -10, 0 }, ForeR = { 2, 0, 0 }, Hand = { -94, 0, 0 }, ArmL = { 90, 20, 0 }, ForeL = { 122, 0, 0 }, Body = { 16, -32, 0 }, Head = { 16, 0, 0 } } }, { t = 1.8, p = IDLE } } },
	smash = { len = 1, keys = { -- both arms from the very top to the ground
		{ t = 0, p = { ArmR = { 200, 0, 8 }, ForeR = { 30, 0, 0 }, Hand = { -190, 0, 0 }, ArmL = { 200, 0, -8 }, ForeL = { 30, 0, 0 }, Body = { 22, 0, 0 }, Head = { 14, 0, 0 } }, up = 0.16 },
		{ t = 0.34, p = { ArmR = { 206, 0, 8 }, ForeR = { 36, 0, 0 }, Hand = { -190, 0, 0 }, ArmL = { 206, 0, -8 }, ForeL = { 36, 0, 0 }, Body = { 26, 0, 0 }, Head = { 16, 0, 0 } }, up = 0.24 },
		{ t = 0.5, p = { ArmR = { 44, 0, 4 }, ForeR = { 4, 0, 0 }, Hand = { -140, 0, 0 }, ArmL = { 44, 0, -4 }, ForeL = { 4, 0, 0 }, Body = { -40, 0, 0 } }, fwd = 0.3, up = -0.1 },
		{ t = 0.85, p = { ArmR = { 42, 0, 4 }, ForeR = { 4, 0, 0 }, Hand = { -138, 0, 0 }, ArmL = { 42, 0, -4 }, ForeL = { 4, 0, 0 }, Body = { -38, 0, 0 } }, fwd = 0.28, up = -0.08 }, { t = 1, p = IDLE } } },
	flurry = { len = 1.6, keys = {} },
	draw = { len = 1.6, keys = { -- a held breath, one cut, stillness
		{ t = 0, p = { ArmR = { 50, 70, 0 }, ForeR = { 70, 0, 0 }, Hand = { -60, 0, 60 }, ArmL = { 40, 20, 0 }, ForeL = { 60, 0, 0 }, Body = { -16, 34, 0 } } },
		{ t = 0.2, p = { ArmR = { 92, -56, 0 }, ForeR = { 4, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { 20, 0, -40 }, Body = { -10, -40, 0 } }, fwd = 0.2 },
		{ t = 1.3, p = { ArmR = { 88, -62, 0 }, ForeR = { 6, 0, 0 }, Hand = { -174, 0, 0 }, ArmL = { 18, 0, -42 }, Body = { -8, -44, 0 } }, fwd = 0.18 }, { t = 1.6, p = IDLE } } },
}
do
	for i = 0, 11 do
		local r = i % 2 == 0
		local hit, back = { 92, r and -6 or 6, 0 }, { 10, 0, r and -20 or 20 }
		ACTS.palms.keys[i + 1] = { t = i * 0.12, p = { ArmR = r and hit or back, ForeR = { r and 2 or 110, 0, 0 }, Hand = { r and -90 or -110, 0, 0 }, ArmL = r and back or hit, ForeL = { r and 110 or 2, 0, 0 }, Body = { -14, r and 24 or -24, 0 } }, fwd = 0.16 }
		ACTS.flurry.keys[i + 1] = { t = i * 0.13, p = { ArmR = { 70 + (i % 3) * 24, r and 58 or -56, 0 }, ForeR = { 8, 0, 0 }, Hand = { -165, 0, 0 }, ArmL = { 70 + (i % 4) * 18, r and -58 or 56, 0 }, ForeL = { 8, 0, 0 }, Body = { -14, r and 26 or -26, 0 } }, fwd = 0.2 }
	end
	for i = 0, 7 do
		local r = i % 2 == 0
		ACTS.hundred.keys[i + 1] = { t = i * 0.07, p = { ArmR = { 60 + (i % 3) * 30, r and 62 or -58, 0 }, ForeR = { 6, 0, 0 }, Hand = { -168, 0, 0 }, ArmL = { 60 + (i % 4) * 24, r and -62 or 58, 0 }, ForeL = { 6, 0, 0 }, Body = { -16, r and 28 or -28, 0 } }, fwd = 0.34 }
	end
	table.insert(ACTS.hundred.keys, { t = 0.66, p = IDLE, fwd = 0 })
	table.insert(ACTS.palms.keys, { t = 1.5, p = IDLE, fwd = 0 })
	table.insert(ACTS.flurry.keys, { t = 1.6, p = IDLE, fwd = 0 })
	for i = 0, 3 do
		table.insert(ACTS.drum.keys, { t = i * 0.28, p = { ArmR = { 150, 0, 20 }, ForeR = { 50, 0, 0 }, Hand = { -120, 0, 0 }, ArmL = { 60, 0, -10 }, ForeL = { 20, 0, 0 }, Body = { 6, -10, 0 } }, up = 0.04 })
		table.insert(ACTS.drum.keys, { t = i * 0.28 + 0.12, p = { ArmR = { 58, 0, 6 }, ForeR = { 16, 0, 0 }, Hand = { -100, 0, 0 }, ArmL = { 150, 0, -20 }, ForeL = { 50, 0, 0 }, Body = { -12, 10, 0 } }, fwd = 0.08 })
	end
	table.insert(ACTS.drum.keys, { t = 1.2, p = IDLE })
end
-- The knight fights as his bearer does (or the other way round): the same moves, on his own bones. turn, flip: degrees the
-- whole body goes round on the way
do
	local function sum(a, b)
		a, b = a or { 0, 0, 0 }, b or { 0, 0, 0 }
		return { a[1] + b[1], a[2] + b[2], a[3] + b[3] }
	end
	for name, m in pairs(BodyMoves.Moves) do
		local whose = string.sub(name, 1, 3)
		if whose == "cd_" or whose == "sv_" then
			local act = { len = m.len, own = true, plant = m.plant, beats = m.beats, calm = m.idle, keys = {} }
			for i, k in ipairs(m.keys) do
				local p, q = k.p, nil
				if p then
					q = { Body = sum(p.Root, p.Waist), Tail = p.Root, Head = p.Neck, ArmR = p.RightShoulder, ForeR = p.RightElbow, Hand = p.Grip and { p.Grip[1] - 90, p.Grip[2], p.Grip[3] },
						ArmL = p.LeftShoulder, ForeL = p.LeftElbow, LegBR = p.RightHip, ShinBR = p.RightKnee, LegBL = p.LeftHip, ShinBL = p.LeftKnee }
				end
				act.keys[i] = { t = k.t, p = q or {}, fwd = (k.z or 0) / 5.6, up = (k.y or 0) / 5.6, turn = k.yaw or 0, flip = k.flip or 0 }
			end
			ACTS[name] = act
		end
	end
end
Life.Teach(ACTS, IDLE)
for _, act in pairs(ACTS) do
	for _, k in ipairs(act.keys) do
		act.sword = act.sword or act.own and k.p.Hand ~= nil or nil
	end
end
Cosmetics.Acts = ACTS
-- What Shared.Moves calls a strike -> the guardian's act and the caster's own animation
local STRIKES = {
	thrust = { "thrust", "thrust" }, spin = { "whirl", "sweep" }, palm = { "palm", "palmDown" }, palms3 = { "hundred", "hundred" }, smash = { "strike3", "slash3" },
	slashR = { "strike1", "slash1" }, slashL = { "strike2", "slash2" }, cross = { "cross", "twin" }, throw = { "throw", "throw" }, drawR = { "iai", "slash2" },
	bow1 = { "shoot", "bow" }, bowUp = { "shootUp", "bowUp" }, stomp = { "stomp", "stomp" }, drum2 = { "drum2", "drumBeat" }, fan = { "fan", "fanOut" },
	cutR = { "cd_cutR", "slash1" }, cutL = { "cd_cutL", "slash2" }, heave = { "cd_heave", "slash3" }, lunge = { "cd_lunge", "thrust" }, wheel = { "cd_wheel", "sweep" }, somer = { "cd_somer", "slash3" }, somer2 = { "cd_somer2", "slash3" }, rise = { "cd_rise", "slash3" }, backcut = { "cd_backcut", "slash2" },
	cut = { "sv_cut", "slash1" }, part = { "sv_part", "slash2" }, snip = { "sv_snip", "twin" }, lance = { "sv_lance", "thrust" }, vault = { "sv_vault", "slash3" }, dance = { "sv_dance", "hundred" }, shear = { "sv_shear", "slash3" }, sweep = { "sv_sweep", "sweep" }, svrise = { "sv_rise", "slash3" }, svwheel = { "sv_wheel", "sweep" },
	claw = { "claw", "slash1" }, raise1 = { "heaven", "raiseSky" }, flurry3 = { "hundred", "hundred" },
}

local function smooth(a)
	return a * a * (3 - 2 * a)
end

-- Poses a guardian rig along an act; returns forward / up offsets. Missing joints hold the idle pose.
-- Between acts it carries its weapon its own way; hips, shoulders and gaze answer each other.
-- after: the act that follows; its first pose is where this one ends
-- the slope with which a line passes a point between two others: it flows through, and rests only where the way turns round
local function slope(p0, p1, p2, t0, t1, t2)
	local d0, d1 = (p1 - p0) / math.max(t1 - t0, 1e-3), (p2 - p1) / math.max(t2 - t1, 1e-3)
	return d0 * d1 > 0 and 2.2 * d0 * d1 / (d0 + d1) or 0
end
local RESTING = { p = IDLE, t = 0 }
local function pose(rig, act, t, blend, now, after)
	local a, b, k = RESTING, RESTING, 0
	local before, behind, d = nil, nil, 0
	if act then
		local keys = act.keys
		local i = 1
		while keys[i + 1] and keys[i + 1].t <= t do
			i += 1
		end
		a, b = keys[i], keys[i + 1] or keys[i]
		if b ~= a then
			d = b.t - a.t
			k = math.clamp((t - a.t) / d, 0, 1)
			before, behind = keys[i - 1], keys[i + 2]
		end
		if after and b == keys[#keys] then
			b = { p = after.keys[1].p, fwd = after.keys[1].fwd, up = after.keys[1].up, t = b.t }
		elseif after and behind and behind == keys[#keys] then
			behind = { p = after.keys[1].p, fwd = after.keys[1].fwd, up = after.keys[1].up, t = behind.t }
		end
	end
	local k2, k3 = k * k, k * k * k
	local h1, h2, h3 = 3 * k2 - 2 * k3, (k3 - 2 * k2 + k) * d, (k3 - k2) * d
	local function flow(v, w, u, z)
		local m0 = u and slope(u, v, w, before.t, a.t, b.t) or 0
		local m1 = z and slope(v, w, z, a.t, b.t, behind.t) or 0
		return v + (w - v) * h1 + m0 * h2 + m1 * h3
	end
	rig.busy = act ~= nil
	local walks = rig.def ~= nil and rig.def.walks == true
	local own = (not act or walks) and rig.def and STANCE[rig.def.weapon] or nil
	if walks and not act and not rig.gait then
		own = STANCE[rig.def.weapon .. "shown"] or STANCE.tideshown
	end
	local step = walks and rig.gait and rig.gait.pose or nil -- his own two feet say how he stands
	rig.swings = act ~= nil and act.sword == true -- the sword is up to the act now, not to his walk
	local calm = act and 0.6 or 0.5 -- how much it swings past
	for name in pairs(rig.joints) do
		local rest = step and step[name] or own and own[name] or IDLE[name]
		if step and step[name] and not act then
			local q = step[name]
			rig:ease(name, q[1], q[2], q[3], math.max(blend, step.quick or 0), nil, 0.85)
		elseif rest then
			local source = name
			-- extra arms copy the main pair, a beat late and higher
			local extra = act and string.match(name, "^(%a+)[23]$")
			if extra then
				source = extra == "HandR" and "Hand" or extra
			end
			local pa, pb = act and a.p[source] or rest, act and b.p[source] or rest
			local pu, pz = before and (before.p[source] or rest), behind and (behind.p[source] or rest)
			local x = flow(pa[1], pb[1], pu and pu[1], pz and pz[1])
			local y = flow(pa[2], pb[2], pu and pu[2], pz and pz[2])
			local z = flow(pa[3], pb[3], pu and pu[3], pz and pz[3])
			if extra then
				x, z = x * 0.85 + rest[1] * 0.3, z + rest[3] * 0.6
			end
			if act and name == "Head" and not act.own then
				-- the eyes stay on the target while the body turns under them
				local ba, bb = a.p.Body or IDLE.Body, b.p.Body or IDLE.Body
				x -= (ba[1] + (bb[1] - ba[1]) * h1) * 0.45
				y -= (ba[2] + (bb[2] - ba[2]) * h1) * 0.7
			end
			rig:ease(name, x, y, z, blend, nil, calm)
		end
	end
	if walks then
		local turn, flip = flow(a.turn or 0, b.turn or 0, before and (before.turn or 0), behind and (behind.turn or 0)), flow(a.flip or 0, b.flip or 0, before and (before.flip or 0), behind and (behind.flip or 0))
		local lift = flow(a.up or 0, b.up or 0, before and (before.up or 0), behind and (behind.up or 0))
		Life.Stand(rig, turn, flip, lift, act and act.plant and t < act.plant)
		return flow(a.fwd or 0, b.fwd or 0, before and (before.fwd or 0), behind and (behind.fwd or 0)), lift
	end
	local body = rig.joints.Body
	rig:ease("Tail", math.sin(now * 1.8) * 6, math.sin(now * 1.1) * 12 - (body and body.y or 0) * 0.5, math.sin(now * 1.4) * 8, 0.12, nil, 0.4)
	return flow(a.fwd or 0, b.fwd or 0, before and (before.fwd or 0), behind and (behind.fwd or 0)), flow(a.up or 0, b.up or 0, before and (before.up or 0), behind and (behind.up or 0))
end
Cosmetics.Pose = pose

-- Of a palette's two colours, the one that carries the hue, deep enough not to burn out to white.
local function hueOf(def)
	local _, s1, v1 = def.c1:ToHSV()
	local _, s2, v2 = def.c2:ToHSV()
	local h, s, v = (s2 + v2 * 0.8 > s1 + v1 * 0.8 + 0.05 and def.c2 or def.c1):ToHSV()
	return Color3.fromHSV(h, math.min(1, s * 1.25 + 0.1), math.min(0.95, v))
end

local WINGED = { kirin = true } -- the last form of the others carries something of its own on its back

-- Builds the figure for a stage. Shared with the menus' previews and the ultimates.
function Cosmetics.BuildGuardian(def, stage, height, parent)
	local s = Config.Awaken.stages[stage]
	def = Config.Form(def, stage)
	height = height or def.height or s.height
	local rig
	if def.look then
		-- five figures, one for each evolution, as they were sculpted
		rig = Rig.find("Guardians", def.look, height, parent)
	elseif stage <= 2 then
		rig = Rig.find("GuardianStages", stage == 1 and "ribcage" or "skeleton", height, parent)
		rig:tint(hueOf(def), stage == 1 and 0.6 or 0.8)
	else
		rig = Rig.find("Guardians", def.id, height, parent)
		if stage == 3 then
			rig:tint(hueOf(def), 0.6, Enum.Material.Neon)
		else
			rig:tint(hueOf(def), stage == 5 and 0.34 or 0.24, nil, 0.5) -- armour, but still a spirit
		end
		if stage == 5 and WINGED[def.id] then
			rig.wings = Rig.find("GuardianStages", "wings", height * 0.95, parent)
			-- pale colours would burn out to white on glowing feathers
			local hue, s, v = def.c1:ToHSV()
			if s < 0.05 then
				hue, s, v = def.c2:ToHSV()
			end
			rig.wings:tint(Color3.fromHSV(hue, math.min(1, s * 1.5 + 0.2), v * 0.82), 0.8)
		end
	end
	rig.stage, rig.def, rig.base = stage, def, def.look and 0 or s.alpha
	rig.steady = def.walks -- no twirls and hops for a man who can hardly stand
	if def.mist then
		Life.Mist(rig, def, stage, State.data and State.data.settings.lowVfx or (State.lite or 0) >= 1)
	end
	rig.regalia = Regalia.New(def, stage, height, hueOf(def), parent, State.data and State.data.settings.lowVfx)
	return rig
end

-- What it wears follows it, in one call per set.
function Cosmetics.WearFollow(rig, cf, now, alpha)
	local r = rig.regalia
	if r then
		r.put(cf, now)
		r.alpha(alpha)
	end
end

function Cosmetics.Undress(rig)
	if rig.regalia then
		rig.regalia.kill()
		rig.regalia = nil
	end
	if rig.wings then
		rig.wings:kill()
		rig.wings = nil
	end
end

-- fold: degrees the wings are swept back.
function Cosmetics.WingsFollow(rig, cf, now, alpha, fold)
	fold = fold or 0
	local w = rig.wings
	if w then
		w:put(cf * CFrame.new(0, rig.height * 0.16, rig.height * 0.16))
		local beat = now * 2.2
		local flap = math.sin(beat + 0.5 * math.sin(beat)) * 13
		w:turn("WingR", 0, -14 - flap - fold, flap * 0.5)
		w:turn("WingL", 0, 14 + flap + fold, -flap * 0.5)
		w:alpha(alpha)
	end
end

local function clearGuardian(look)
	local g = look.g
	if g then
		look.g = nil
		Cosmetics.Undress(g.rig)
		g.rig:kill()
		if g.halo then
			g.halo:Destroy()
		end
	end
end

local SIGN = {
	monk = V.seal, jade = V.vortex, tide = V.ripple, ember = V.burst, frost = V.snow, bloom = V.star, storm = V.boltsheet, tengu = V.disk,
	colossus = V.fissure, solar = V.rays, lunar = V.crescent, celestial = V.seal, asura = V.claw, kirin = V.star,
	reaper = V.disk, fan = V.vortex, prism = V.shatter, crimson = V.petal, wyrm = V.snow, chrono = V.seal, eclipse = V.rays,
}
local function hidden(player)
	return player == me and State.data ~= nil and State.data.settings.showGuardian == false
end

local function buildGuardian(player, look)
	local old = look.g
	clearGuardian(look)
	if not look.char or not look.char:FindFirstChild("HumanoidRootPart") then
		return
	end
	local def = Cosmetics.GuardianDef(player)
	local stage = player:GetAttribute("GuardianStage") or 1
	local own = player == me
	CharAnim.Carry(look.char, def.look or def.id) -- its bearer stands and walks the way it does
	-- your own stands beside you where you can see it, so it is built a little smaller than what others see
	local rig = Cosmetics.BuildGuardian(def, stage, (def.height or Config.Awaken.stages[stage].height) * (own and OWN[stage] or 1))
	local g = { rig = rig, stage = stage, def = def, h = rig.height, born = os.clock(), pos = old and old.pos, yaw = old and old.yaw, own = own, alpha = 1 }
	look.g = g
	-- spirit fire at its base, sparks round the body
	local at = Instance.new("Attachment")
	at.Position = Vector3.new(0, g.h * 0.1, 0)
	at.Parent = rig.root
	local k = own and 0.7 or 1
	emitter(at, V.flame, def.c1, def.c2, { Rate = (5 + stage * 2) * k, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(30, 30), Acceleration = Vector3.new(0, 6, 0), Rotation = NumberRange.new(-20, 20),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, g.h * 0.1), NumberSequenceKeypoint.new(0.4, g.h * 0.16), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(own and 0.72 or 0.5, 1) })
	if stage >= 3 then
		local mid = Instance.new("Attachment")
		mid.Position = Vector3.new(0, g.h * 0.55, 0)
		mid.Parent = rig.root
		emitter(mid, V.star, def.c1, WHITE, { Rate = (3 + stage) * k, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(g.h * 0.25, g.h * 0.45), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.7), NumberSequenceKeypoint.new(1, 0) }), Drag = 2 })
	end
	if stage >= 4 and not (State.data and State.data.settings.lowVfx) then
		if not def.look and (own or (State.lite or 0) == 0) then
			rig:glow(def.c1, def.c2, own and 0.55 or 0.25, 0.94)
		end
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = def.c1, 12 + stage, own and 0.25 or 1
		local up = Instance.new("Attachment")
		up.Position = Vector3.new(0, g.h * 0.6, 0)
		up.Parent = rig.root
		l.Parent = up
	end
	if stage == 5 and not def.look then
		-- the sign of its last form, turning behind the head
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Size = Vector3.new(g.h * 0.72, g.h * 0.72, 0.1)
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local s = Instance.new("SurfaceGui")
			s.Face, s.LightInfluence, s.Brightness, s.CanvasSize = face, 0, 1.6, Vector2.new(256, 256)
			local im = Instance.new("ImageLabel")
			im.BackgroundTransparency, im.Size, im.Image, im.ImageColor3 = 1, UDim2.fromScale(1, 1), SIGN[def.id] or V.seal, hueOf(def)
			im.ImageTransparency = own and 0.5 or 0.25
			im.Parent = s
			s.Parent = p
		end
		p.Parent = folder
		g.halo = p
	end
	-- the weapon leaves a ribbon from stage 4
	local hand = rig.joints.Hand
	if stage >= 4 and hand then
		local part = hand.w.Part1
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, g.h * 0.14, 0), Vector3.new(0, g.h * 0.6, 0)
		a0.Parent, a1.Parent = part, part
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Texture, t.TextureMode = a0, a1, V.streak, Enum.TextureMode.Stretch
		t.Color = ColorSequence.new(def.c1, def.c2)
		t.Transparency = NumberSequence.new(0.2, 1)
		t.Lifetime, t.LightEmission, t.LightInfluence, t.Enabled = 0.2, 0.9, 0, false
		t.Parent = part
		g.trail = t
	end
end

function Cosmetics.ActName(move)
	return (STRIKES[move.act] or STRIKES.slashR)[1]
end

-- A strike of Shared.Moves on both bodies: the blow falls when the server's hits do, and while the button stays down
-- it flows straight into the next one (after = that strike).
function Cosmetics.Strike(player, char, move, id, after)
	local act = ACTS[Cosmetics.ActName(move)]
	local hits = {}
	for i, h in ipairs(move.hits) do
		hits[i] = h.t
	end
	local total = math.max(move.cd * 1.25 + 0.06, hits[#hits] + 0.24)
	local first, beat = math.max(0.05, hits[1]), act.keys[2].t
	Gear.Draw(char, total + 0.45)
	local g = looks[player] and looks[player].g
	local away = g and g.hunt and os.clock() < g.hunt.till -- (in his wrath he has prey of his own)
	Cosmetics.Act(not away and player or nil, Cosmetics.ActName(move), 1, { hits = hits, hit = first, beat = beat, total = math.max(total, first + 0.24), follow = after and ACTS[Cosmetics.ActName(after)] })
	if not CharAnim.Busy(char) then
		-- with a forged weapon in the hand it is the weapon that says how
		local kind = Gear.Kind(char)
		local style = kind and BodyMoves.Arms[kind].blows or BodyMoves.Styles[id] or BodyMoves.Styles.monk
		CharAnim.Play(char, style[move.step] or style[1], 1, { hits = hits, total = total, style = kind and "w_" .. kind or id, follow = after and style[after.step] })
	end
end

-- The blow lands: guardian and bearer both hold still for a moment.
function Cosmetics.Stop(player, char, seconds)
	local g = looks[player] and looks[player].g
	if g and g.act then
		g.stop = math.max(g.stop or 0, os.clock() + seconds)
	end
	CharAnim.Stop(char, seconds)
end

-- He goes for somebody by himself (Wrath): springs to a place, strikes there after hit seconds, and comes back.
local HUNTS = { "cd_heave", "cd_cutR", "cd_lunge", "cd_cutL", "cd_somer" }
function Cosmetics.Hunt(player, pos, n, hit)
	local g = looks[player] and looks[player].g
	local name = HUNTS[(n - 1) % #HUNTS + 1]
	if g and ACTS[name] then
		Cosmetics.Act(player, name, 1, { hits = { hit }, hit = hit, beat = ACTS[name].keys[2].t, total = hit + 0.6, follow = ACTS[HUNTS[n % #HUNTS + 1]] })
		g.hunt = { pos = pos, at = os.clock(), till = os.clock() + hit + 0.64 }
		return name
	end
end

-- Plays an act on a player's guardian ("strike1", "lunge", "hold", "cast", "raise"...).
-- o: { hit = when its second key must come, beat = that key's time, total = seconds in all, follow = the next act }
function Cosmetics.Act(player, name, speed, o)
	local g = looks[player] and looks[player].g
	local act = ACTS[name]
	if g and act then
		if o and act.beats and o.hits then -- a move he shares with his bearer: both keep the same time
			o.map = BodyMoves.Map(o.hits, act.beats, o.total, act.len)
		end
		g.act, g.actAt, g.speed, g.time, g.stop = act, os.clock(), speed or 1, o, nil
		if g.trail and not act.calm then
			g.trail.Enabled = true
			g.trailUntil = os.clock() + (o and o.total or act.len / g.speed)
		end
	end
end

function Cosmetics.Trail(player, seconds)
	local g = looks[player] and looks[player].g
	if g and g.trail then
		g.trail.Enabled = true
		g.trailUntil = os.clock() + seconds
	end
end

function Cosmetics.Stage(player)
	return player:GetAttribute("GuardianStage") or 1
end

-- The guardian's rig and place right now (nil when it isn't drawn).
function Cosmetics.Guardian(player)
	return looks[player] and looks[player].g
end

-- Ultimates borrow the guardian: hide the follower for a while.
function Cosmetics.Hide(player, seconds)
	local look = looks[player]
	if look then
		look.hideUntil = os.clock() + seconds
	end
end

-- For the length of a technique the guardian's ornaments step back, so that the blow itself is seen.
function Cosmetics.Quiet(player, seconds)
	local look = looks[player]
	if look then
		look.quietUntil = math.max(look.quietUntil or 0, os.clock() + seconds)
	end
end

-- Beast cloak --------------------------------------------------------------------------------------------
local function clearCloak(look)
	for _, o in ipairs(look.cloak) do
		o:Destroy()
	end
	table.clear(look.cloak)
end

local CLOAK_TEX = { flame = V.flame, bolt = V.bolt, snow = V.snow, glow = V.glow, leaf = V.leaf, star = V.star }
local function buildCloak(player, look)
	clearCloak(look)
	local def = Config.BeastById[player:GetAttribute("Beast") or ""]
	local hrp = look.char and look.char:FindFirstChild("HumanoidRootPart")
	local hide = player == me and State.data and not State.data.settings.showBeast
	if not def or not hrp or hide then
		return
	end
	local own = player == me and 0.6 or 1
	local base = Instance.new("Attachment")
	base.Position = Vector3.new(0, -2.4, 0)
	base.Parent = hrp
	table.insert(look.cloak, base)
	local power = math.min(def.index, 8)
	local e = emitter(base, CLOAK_TEX[def.kind], def.c1, def.c2, { Rate = (9 + power * 2) * own, Lifetime = NumberRange.new(0.7, 1.2), Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(24, 24), Acceleration = Vector3.new(0, 4, 0), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.3, 1.1 + power * 0.06), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }), Rotation = NumberRange.new(-20, 20), RotSpeed = NumberRange.new(-40, 40) })
	e.Shape = Enum.ParticleEmitterShape.Cylinder
	-- a spirit ribbon trailing from the back, the first sign of the beast
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = Vector3.new(0, 0.9, 0.7), Vector3.new(0, -0.6, 0.9)
	a0.Parent, a1.Parent = hrp, hrp
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = a0, a1
	t.Color = ColorSequence.new(def.c1, def.c2)
	t.Transparency = NumberSequence.new(0.35, 1)
	t.WidthScale = NumberSequence.new(1, 0.1)
	t.Lifetime, t.LightEmission, t.LightInfluence = 0.5, 0.7, 0
	t.Parent = hrp
	table.insert(look.cloak, a0)
	table.insert(look.cloak, a1)
	table.insert(look.cloak, t)
	local l = Instance.new("PointLight")
	l.Color = def.c1
	l.Range = 9 + power
	l.Brightness = 0.7 * own
	l.Parent = hrp
	table.insert(look.cloak, l)
end

-- Following summons -------------------------------------------------------------------------------------------
local function clearFollowers(look)
	for _, p in ipairs(look.followers) do
		p.rig:kill()
	end
	table.clear(look.followers)
end

local GOLD = Color3.fromRGB(255, 206, 70)
local function buildFollowers(player, look)
	clearFollowers(look)
	local hide = State.data and not State.data.settings.showSummons
	if hide or not look.char then
		return
	end
	local list = player:GetAttribute("Summons") or ""
	local i = 0
	for entry in string.gmatch(list, "[^,]+") do
		local id, g = string.match(entry, "^([^:]+):?(g?)$")
		local def = id and Config.Summons[id]
		if def then
			i += 1
			local rig = Rig.find("Summons", id, 2.5)
			local spark
			if g == "g" then
				rig:tint(GOLD, 0.55)
				local a = Instance.new("Attachment")
				a.Position = Vector3.new(0, 1.2, 0)
				a.Parent = rig.root
				spark = emitter(a, V.star, Color3.fromRGB(255, 240, 160), GOLD, { Rate = 5, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.45, 0) })
			end
			table.insert(look.followers, { rig = rig, slot = i, fly = def.fly, def = def, spark = spark })
		end
	end
end

-- Leg, wing and tail motion shared by followers, giant summons and beasts.
Cosmetics.Walk = Alive.Walk

local function buildTag(player, look)
	if look.tag then
		look.tag:Destroy()
		look.tag = nil
	end
	local head = look.char and look.char:FindFirstChild("Head")
	local t = Config.TitleById[player:GetAttribute("Title") or ""]
	local rank, world = player:GetAttribute("Rank") or 1, player:GetAttribute("World") or 1
	if not head or not t and rank < 5 then
		return
	end
	local g = Instance.new("BillboardGui")
	g.Name = "TitleTag"
	g.Size = UDim2.new(1.4, 60, 0.4, 20)
	g.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
	g.MaxDistance = 70
	g.LightInfluence = 0
	local function line(text, color, y, high)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromScale(0, y)
		l.Size = UDim2.fromScale(1, high)
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.Text = text
		l.TextColor3 = color
		local s = Instance.new("UIStroke")
		s.Thickness = 2
		s.Color = Color3.fromRGB(24, 18, 46)
		s.Parent = l
		l.Parent = g
		return l
	end
	if t then
		Shine.Set(line(t.name, t.c, 0.45, 0.55), t)
	end
	if rank >= 5 then
		line("Rank " .. rank .. (world > 1 and "   World " .. world or ""), Color3.fromRGB(255, 224, 130), t and 0 or 0.5, t and 0.42 or 0.5)
	end
	g.Parent = head
	look.tag = g
end

-- Spirit Shield: the guardian's ribcage closes round you --------------------------------------------------------
local function setShield(player, look)
	local ends = player:GetAttribute("Shielding")
	if look.shield then
		look.shield.closing = os.clock()
		look.shield = nil
	end
	local hrp = look.char and look.char:FindFirstChild("HumanoidRootPart")
	if not ends or not hrp then
		return
	end
	local def = Cosmetics.GuardianDef(player)
	local rig = Rig.find("GuardianStages", "ribcage", 11)
	rig:tint(def.c1, 0.75)
	local bubble = Shapes.New("facet")
	bubble.Material, bubble.Color = Enum.Material.ForceField, def.c1
	bubble.Anchored, bubble.CanCollide, bubble.CanQuery, bubble.CanTouch, bubble.CastShadow = true, false, false, false, false
	bubble.Size = Vector3.new(11, 11, 11)
	bubble.Parent = folder
	local sh = { rig = rig, born = os.clock() }
	look.shield = sh
	Cosmetics.Act(player, "guard")
	task.spawn(function()
		while hrp.Parent do
			local now = os.clock()
			local a = math.min(1, (now - sh.born) / 0.18)
			local out = sh.closing and math.min(1, (now - sh.closing) / 0.25) or 0
			local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
			local at = CFrame.new(hrp.Position - Vector3.new(0, 6.4, 0)) * CFrame.Angles(0, yaw, 0)
			rig:scale(0.7 + 0.3 * a + out * 0.25)
			rig:put(at * CFrame.new(0, 0, 0.2))
			rig:turn("ArmR", 70, 34, 0)
			rig:turn("ForeR", 60, 30, 0)
			rig:alpha(0.35 + 0.65 * out)
			local d = 11.5 * (0.5 + 0.5 * a + out * 0.3)
			bubble.Size = Vector3.new(d, d, d)
			bubble.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, now, 0)
			bubble.Transparency = 0.1 + 0.9 * out
			if out >= 1 then
				break
			end
			RunService.RenderStepped:Wait()
		end
		rig:kill()
		bubble:Destroy()
	end)
end

local function rebuild(player)
	local look = looks[player]
	if look and look.char then
		buildGuardian(player, look)
		buildCloak(player, look)
		buildFollowers(player, look)
		buildTag(player, look)
	end
end

local function onCharacter(player, char)
	local look = looks[player]
	char:WaitForChild("HumanoidRootPart", 10)
	char:WaitForChild("RightHand", 6)
	if player:GetAttribute("Guardian") == nil then
		player:GetAttributeChangedSignal("Guardian"):Wait()
	end
	task.wait(0.1)
	if not char.Parent then
		return
	end
	if look.char and look.char ~= char then
		CharAnim.Detach(look.char)
	end
	look.char = char
	CharAnim.Attach(char)
	rebuild(player)
end

local function addPlayer(player)
	if looks[player] then
		return
	end
	looks[player] = { cloak = {}, followers = {} }
	local function watch(attr, fn)
		player:GetAttributeChangedSignal(attr):Connect(function()
			local look = looks[player]
			if look and look.char and look.char.Parent then
				fn(player, look)
			end
		end)
	end
	watch("Guardian", buildGuardian)
	watch("GuardianStage", buildGuardian)
	watch("Beast", buildCloak)
	watch("Summons", buildFollowers)
	watch("Title", buildTag)
	watch("Rank", buildTag)
	watch("World", buildTag)
	watch("Shielding", setShield)
	player.CharacterAdded:Connect(function(char)
		onCharacter(player, char)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
end

local function angle(from, to)
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

local function stepGuardian(player, look, dt, now, camPos)
	local g = look.g
	local hrp = look.char and look.char:FindFirstChild("HumanoidRootPart")
	if not g or not hrp then
		return
	end
	local rig = g.rig
	local gone = hidden(player) or now < (look.hideUntil or 0) or (player:GetAttribute("BeastUntil") or 0) > workspace:GetServerTimeNow()
	local far = (hrp.Position - camPos).Magnitude
	if far > SEEN and not g.own then
		gone = true
	end
	if gone then
		if g.alpha < 1 then
			g.alpha = math.min(1, g.alpha + dt * 5)
			g.arms = g.alpha
			rig:alpha(g.alpha)
			if rig.wings then
				rig.wings:alpha(g.alpha)
			end
			rig.regalia.alpha(g.alpha)
		elseif not g.parked then
			g.parked = true
			rig:put(CFrame.new(0, -4000, 0))
			if rig.wings then
				rig.wings:put(CFrame.new(0, -4000, 0))
			end
			rig.regalia.park()
			if g.halo then
				g.halo.CFrame = CFrame.new(0, -4000, 0)
			end
			g.pos = nil
		end
		return
	end
	g.parked = false
	local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
	g.yaw = g.yaw or yaw
	if not g.hunt then
		g.yaw += angle(g.yaw, yaw) * (1 - math.exp(-9 * dt))
	end
	local fwd, up, turn = 0, 0, 0
	local act = g.act
	if act then
		if g.stop then
			if now < g.stop then
				g.actAt += dt * 0.7 -- it slows down in the blow, it does not freeze
			else
				g.stop = nil
			end
		end
		local real, o = now - g.actAt, g.time
		local t = real * g.speed
		if o and o.map then
			t = BodyMoves.Time(o.map, real)
		elseif o then
			-- drawn back until the last moment, then through
			t = real < o.hit and (real / o.hit) ^ (o.hit > 0.12 and 3.2 or 1.6) * o.beat or o.beat + (real - o.hit) / (o.total - o.hit) * (act.len - o.beat)
		end
		if t >= act.len then
			g.act = nil
			act = nil
		else
			fwd, up = pose(rig, act, t, 1 - math.exp(-(act.calm and 7 + 21 * math.min(1, t / 0.45) or 28) * (g.stop and 0.55 or 1) * dt), now, o and o.follow)
			turn = act.spin and smooth(math.min(1, t / (act.len * 0.8))) * math.rad(act.spin) or 0
		end
	end
	if not act then
		pose(rig, nil, 0, 1 - math.exp(-9 * dt), now)
	end
	local h = g.h
	local face = CFrame.Angles(0, g.yaw, 0)
	local behind = 3.4 + h * 0.26
	local lift = 0.4 + h * 0.05 + (math.sin(now * 1.6) + math.sin(now * 0.73 + 1) * 0.6) * h * 0.024
	local walks = rig.def.walks
	if walks then
		lift = 0
	end
	local goal = hrp.Position - Vector3.new(0, 3, 0) + face * Vector3.new(0, lift, behind)
	local base = nil -- transparency of your own guardian's body
	if g.own then
		-- Resting, it floats at the right of the picture, a step further than you: always in sight, never in the way.
		-- In a fight it comes behind you and reaches over your head.
		if act and not act.calm and not g.hunt then
			g.fought = now
		end
		local fight = now - (g.fought or -9) < 0.7 and 1 or 0
		g.fight = (g.fight or 0) + (fight - (g.fight or 0)) * (1 - math.exp(-(fight > 0 and 14 or 3.5) * dt))
		local away = Vector3.new(hrp.Position.X - camPos.X, 0, hrp.Position.Z - camPos.Z)
		away = away.Magnitude > 0.5 and away.Unit or face * Vector3.new(0, 0, -1)
		local right = Vector3.new(-away.Z, 0, away.X)
		local rest = hrp.Position - Vector3.new(0, 3, 0) + right * (3 + h * 0.45) + away * (1 + h * 0.1) + Vector3.new(0, lift, 0)
		local beside = rig.def.beside
		goal = rest:Lerp(hrp.Position - Vector3.new(0, 3, 0) + face * (beside and Vector3.new(3.6 + h * 0.42, lift, -1.5 - h * 0.12) or Vector3.new(0, lift, 1.5 + h * 0.2)), g.fight)
		-- (the sculpted ones have a face and clothes: they stand there in the flesh)
		local rest0 = rig.def.look and 0 or math.max(rig.base, 0.22 + 0.08 * (5 - g.stage) * 0.5)
		base = rest0 + (beside and 0 or 0.8 - 0.22) * g.fight
	end
	local follow = 11
	if g.stage == 1 and not rig.def.look then
		-- the first spark of it is only ribs: they close round the body, and the arm strikes from there
		goal = hrp.Position - Vector3.new(0, h * 0.58, 0) + face * Vector3.new(0, math.sin(now * 1.6) * 0.12, 0.2)
		base = g.own and 0.5 + 0.2 * (g.fight or 0) or nil
		follow = 34
	end
	local prey = g.hunt
	if prey then
		if now < prey.till then
			local to = Vector3.new(prey.pos.X - (g.pos or goal).X, 0, prey.pos.Z - (g.pos or goal).Z)
			local dir = to.Magnitude > 0.5 and to.Unit or hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
			prey.dir = prey.dir or dir -- he does not turn round once he has passed them
			goal = Vector3.new(prey.pos.X, goal.Y, prey.pos.Z) - prey.dir * h * 0.42
			follow = 17
			g.yaw += angle(g.yaw, math.atan2(-prey.dir.X, -prey.dir.Z)) * (1 - math.exp(-20 * dt))
			-- a spring, not a walk: over the ground in an arc
			local a = math.clamp((now - prey.at) / 0.34, 0, 1)
			up += math.sin(a * math.pi) * math.clamp((g.pos and (g.pos - goal).Magnitude or 0) / h, 0, 1) * 0.35
		else
			g.hunt = nil
		end
	end
	g.pos = g.pos or goal
	if (g.pos - goal).Magnitude > 60 then
		g.pos = goal
	end
	-- it has weight: sets off and arrives softly instead of being pulled on a string
	do
		local w = follow * 1.9
		local x = g.pos - goal
		local v = g.vel or Vector3.zero
		if v.Magnitude > 400 then
			v = Vector3.zero
		end
		local q = (v + x * w) * dt
		local e = math.exp(-w * dt)
		g.vel = (v - q * w) * e
		g.pos = goal + (x + q) * e
	end
	local cf
	if walks then
		-- on the ground, on his own feet, and he looks where he is going
		cf = Life.Walk(g, hrp, dt, now, act ~= nil) * CFrame.new(0, up * h, -fwd * h)
	else
		cf = CFrame.new(g.pos) * face * CFrame.new(0, up * h, -fwd * h) * CFrame.Angles(0, turn, 0) * Alive.Lean(rig, act and 0.4 or 1)
	end
	Life.Mind(player, g, hrp, now, dt, camPos)
	rig.haste = (player:GetAttribute("OverUntil") or 0) > workspace:GetServerTimeNow() and -7 or nil -- out of time: his clock runs back
	local grow = math.min(1, (now - g.born) / 0.5)
	rig:scale((0.35 + 0.65 * (1 - (1 - grow) ^ 3)) * (1 + math.sin(now * 1.8) * 0.004))
	rig:put(cf)
	-- fade: your own guardian must never block the view
	local alpha = rig.base
	if g.own then
		local to = camPos - (cf.Position + Vector3.new(0, h * 0.5, 0))
		local inside = to.Magnitude < h * (g.stage == 1 and not rig.def.look and 0.36 or 0.5)
		alpha = inside and 1 or math.min(0.88, base)
		if act and fwd > 0.2 and not inside and not g.hunt and not rig.def.beside then
			alpha = 0.88 -- it has lunged in front of you: let the blow be seen through it
		end
	end
	g.alpha += (alpha - g.alpha) * (1 - math.exp(-7 * dt))
	-- in the blow its arms and weapon come out of the haze
	local arms = act and alpha < 1 and math.min(alpha, g.own and 0.34 or 0.1) or alpha
	g.arms = (g.arms or 1) + (arms - (g.arms or 1)) * (1 - math.exp(-(arms < (g.arms or 1) and 30 or 6) * dt))
	rig:alpha(g.alpha, g.arms)
	Cosmetics.WingsFollow(rig, cf, now, g.alpha)
	local worn = g.own and g.alpha * 0.92 or g.alpha
	if g.own and not rig.def.beside then
		g.hush = (g.hush or 0) + ((now < (look.quietUntil or 0) and 1 or 0) - (g.hush or 0)) * (1 - math.exp(-9 * dt))
		-- in a fight they step back, in a technique they are gone
		worn = math.max(worn, worn + (0.9 - worn) * (g.fight or 0))
		worn += (1 - worn) * g.hush
	end
	Cosmetics.WearFollow(rig, cf, now, worn)
	if g.halo then
		g.halo.CFrame = cf * CFrame.new(0, h * 0.74, h * 0.2) * CFrame.Angles(0, 0, now * 0.5)
	end
	if g.trail and g.trail.Enabled and now > (g.trailUntil or 0) then
		g.trail.Enabled = false
	end
end

-- Something happened that a guardian cares about: "tap", "win", "up", "hurt". Only what is calm: a fight has its own acts.
function Cosmetics.Tell(player, what)
	local g = looks[player] and looks[player].g
	if g then
		Life.Tell(player, g, what)
	end
end
Life.Act = function(player, name)
	Cosmetics.Act(player, name, 1)
end

-- The figure itself: { rig, pos, h, act, ... } (or nothing)
function Cosmetics.Figure(player)
	return looks[player] and looks[player].g
end

function Cosmetics.Start()
	-- touch it, and it answers
	UserInputService.TouchTap:Connect(function(points, busy)
		local g = looks[me] and looks[me].g
		if busy or not g or g.act or g.parked or not points[1] then
			return
		end
		local cam = workspace.CurrentCamera
		local mid = (g.rig.cf or g.rig.root.CFrame) * CFrame.new(0, g.h * 0.55, 0)
		local at, on = cam:WorldToScreenPoint(mid.Position)
		local top = cam:WorldToScreenPoint(mid.Position + cam.CFrame.UpVector * g.h * 0.5)
		local r = math.max(30, (Vector2.new(at.X, at.Y) - Vector2.new(top.X, top.Y)).Magnitude)
		if on and (points[1] - Vector2.new(at.X, at.Y)).Magnitude < r * 0.9 then
			Cosmetics.Tell(me, "tap")
		end
	end)
	for event, what in pairs({ ["Fx:LevelUp"] = "up", ["Fx:RunEnd"] = "win", ["Fx:TitanWin"] = "win", ["Fx:RealmUnlocked"] = "up", ["Fx:Hurt"] = "hurt" }) do
		State.On(event, function()
			Cosmetics.Tell(me, what)
		end)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(addPlayer, p)
	end
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(function(p)
		local look = looks[p]
		if look then
			clearFollowers(look)
			clearGuardian(look)
			looks[p] = nil
		end
	end)
	local lastSummons, lastBeast, lastLow
	State.On("Full", function(d)
		local s = d.settings
		if lastSummons ~= nil and s.showSummons ~= lastSummons then
			for player, look in pairs(looks) do
				buildFollowers(player, look)
			end
		end
		if lastBeast ~= nil and s.showBeast ~= lastBeast and looks[me] then
			buildCloak(me, looks[me])
		end
		if lastLow ~= nil and s.lowVfx ~= lastLow and looks[me] then
			buildGuardian(me, looks[me])
		end
		lastSummons, lastBeast, lastLow = s.showSummons, s.showBeast, s.lowVfx
	end)
	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		local camPos = workspace.CurrentCamera.CFrame.Position
		for player, look in pairs(looks) do
			stepGuardian(player, look, dt, now, camPos)
			-- no name tags across a scene
			if look.tag and look.tag.Enabled == (State.showing or State.casting or false) then
				look.tag.Enabled = not look.tag.Enabled
			end
			local hrp = look.char and look.char:FindFirstChild("HumanoidRootPart")
			if hrp and #look.followers > 0 then
				local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
				local base = CFrame.new(hrp.Position - Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, yaw, 0)
				local n = #look.followers
				-- a directed scene has no room for them
				local away = State.film ~= nil or State.showing == true
				for _, f in ipairs(look.followers) do
					-- beside you, clear of the guardian's place behind
					local side = f.slot % 2 == 1 and 1 or -1
					local row = math.ceil(f.slot / 2)
					local x = n == 1 and 4 or side * (3.6 + (row - 1) * 2.6)
					local goal = (base * CFrame.new(x, f.fly and 2.2 or 0, 1.4 + row * 1.5)).Position
					local before = f.pos or goal
					if (before - goal).Magnitude > 60 then
						before = goal
					end
					f.pos = before:Lerp(goal, 1 - math.exp(-7 * dt))
					local speed = (f.pos - before).Magnitude / math.max(dt, 1e-3)
					f.run = (f.run or 0) + (math.clamp(speed / 12, 0, 1) - (f.run or 0)) * math.min(1, dt * 8)
					local bob = f.fly and math.sin(now * 3 + f.slot) * 0.35 or math.abs(math.sin(now * 9 + f.slot)) * 0.7 * f.run
					f.rig.fly = f.fly
					Cosmetics.Walk(f.rig, now * 9 + f.slot, f.run, now + f.slot)
					f.yaw = (f.yaw or yaw) + angle(f.yaw or yaw, yaw) * (1 - math.exp(-8 * dt))
					if away and not f.away then
						f.away = f.rig.fade or 0
						f.rig:alpha(1)
					elseif not away and f.away then
						f.rig:alpha(f.away)
						f.away = nil
					end
					if f.spark and f.spark.Enabled == away then
						f.spark.Enabled = not away
					end
					f.rig:put(CFrame.new(f.pos + Vector3.new(0, bob, 0)) * CFrame.Angles(0, f.yaw, 0) * Alive.Lean(f.rig))
				end
			end
		end
	end)
end

return Cosmetics
