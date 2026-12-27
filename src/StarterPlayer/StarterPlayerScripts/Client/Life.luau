-- StarterPlayer.StarterPlayerScripts.Client.Life (ModuleScript)
-- What makes a guardian somebody instead of something: it watches its bearer, the camera and its foes, has little things
-- to do when nothing happens, answers when it is touched, and is glad about a victory. And one of them, who has feet, walks:
-- the same gait as a player's (Client/Gait), on the ground, with the point of his sword scraping along behind him.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Icons = require(ReplicatedStorage.Shared.Icons)
local Gait = require(script.Parent.Gait)
local Fx = require(script.Parent.Fx)
local V = Icons.Vfx
local Life = {}
local me = Players.LocalPlayer
local dice = Random.new()
local deg, clamp, exp = math.deg, math.clamp, math.exp
local WHITE = Color3.new(1, 1, 1)

-- Set by Cosmetics: plays an act on a player's guardian
Life.Act = function() end

-- Small deeds. calm: it does not count as fighting ---------------------------------------------------------------------------
local MOODS = { "nod", "salute", "cheer", "beckon", "stretch", "lookback" } -- for those who float
local KNIGHT = { "cd_rest", "cd_salute", "cd_growl", "cd_twitch", "cd_lookback" }
local KEEPER = { "sv_watch", "sv_sit", "sv_twirl", "sv_lookback", "sv_bow" }
function Life.Teach(ACTS, IDLE)
	local function add(name, len, keys, o)
		local a = o or {}
		a.len, a.keys, a.calm = len, keys, true
		table.insert(keys, { t = len, p = a.own and {} or IDLE, fwd = 0 })
		ACTS[name] = a
	end
	add("nod", 1.3, {
		{ t = 0, p = IDLE }, { t = 0.3, p = { Body = { -9, 0, 0 }, Head = { -22, 0, 0 } } }, { t = 0.55, p = { Body = { 2, 0, 0 }, Head = { 12, 0, 0 } } }, { t = 0.85, p = { Body = { -5, 0, 0 }, Head = { -10, 0, 0 } } },
	})
	add("salute", 2, { -- the weapon before the chest, and a bow
		{ t = 0, p = IDLE },
		{ t = 0.4, p = { ArmR = { 52, 44, 0 }, ForeR = { 104, 0, 0 }, Hand = { -152, 0, 0 }, ArmL = { 10, 0, -24 }, Body = { 6, 0, 0 }, Head = { 8, 0, 0 } }, up = 0.03 },
		{ t = 0.95, p = { ArmR = { 50, 48, 0 }, ForeR = { 108, 0, 0 }, Hand = { -156, 0, 0 }, ArmL = { -14, 0, -26 }, Body = { -26, 0, 0 }, Head = { -20, 0, 0 } }, up = -0.04 },
		{ t = 1.45, p = { ArmR = { 50, 48, 0 }, ForeR = { 108, 0, 0 }, Hand = { -156, 0, 0 }, ArmL = { -14, 0, -26 }, Body = { -24, 0, 0 }, Head = { -18, 0, 0 } }, up = -0.04 },
	})
	add("cheer", 1.7, { -- fists to the sky, twice
		{ t = 0, p = IDLE }, { t = 0.22, p = { ArmR = { 40, 0, 26 }, ForeR = { 120, 0, 0 }, ArmL = { 40, 0, -26 }, ForeL = { 120, 0, 0 }, Body = { -12, 0, 0 } }, up = -0.05 },
		{ t = 0.46, p = { ArmR = { 176, 0, 18 }, ForeR = { 10, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { 176, 0, -18 }, ForeL = { 10, 0, 0 }, Body = { 12, 0, 0 }, Head = { 20, 0, 0 } }, up = 0.12 },
		{ t = 0.74, p = { ArmR = { 120, 0, 24 }, ForeR = { 70, 0, 0 }, Hand = { -150, 0, 0 }, ArmL = { 120, 0, -24 }, ForeL = { 70, 0, 0 }, Body = { 0, 0, 0 }, Head = { 8, 0, 0 } }, up = 0 },
		{ t = 1.0, p = { ArmR = { 182, 0, 14 }, ForeR = { 6, 0, 0 }, Hand = { -180, 0, 0 }, ArmL = { 182, 0, -14 }, ForeL = { 6, 0, 0 }, Body = { 15, 0, 0 }, Head = { 24, 0, 0 } }, up = 0.15 },
		{ t = 1.3, p = { ArmR = { 178, 0, 16 }, ForeR = { 10, 0, 0 }, Hand = { -176, 0, 0 }, ArmL = { 178, 0, -16 }, ForeL = { 10, 0, 0 }, Body = { 12, 0, 0 }, Head = { 20, 0, 0 } }, up = 0.12 },
	})
	add("beckon", 1.8, { -- come on, then
		{ t = 0, p = IDLE }, { t = 0.35, p = { ArmL = { 88, 14, 0 }, ForeL = { 20, 0, 0 }, Body = { 0, -22, 0 }, Head = { -6, 14, 0 } } },
		{ t = 0.6, p = { ArmL = { 84, 14, 0 }, ForeL = { 78, 0, 0 }, Body = { 2, -22, 0 }, Head = { 4, 14, 0 } } }, { t = 0.85, p = { ArmL = { 88, 14, 0 }, ForeL = { 22, 0, 0 }, Body = { 0, -22, 0 }, Head = { -4, 14, 0 } } },
		{ t = 1.1, p = { ArmL = { 84, 14, 0 }, ForeL = { 82, 0, 0 }, Body = { 3, -24, 0 }, Head = { 6, 14, 0 } } },
	})
	add("stretch", 2.4, {
		{ t = 0, p = IDLE }, { t = 0.5, p = { ArmR = { 70, 40, 0 }, ForeR = { 100, 0, 0 }, ArmL = { 70, -40, 0 }, ForeL = { 100, 0, 0 }, Body = { -18, 0, 0 }, Head = { -14, 0, 0 } }, up = -0.05 },
		{ t = 1.1, p = { ArmR = { 96, -76, 0 }, ForeR = { 16, 0, 0 }, ArmL = { 96, 76, 0 }, ForeL = { 16, 0, 0 }, Body = { 18, 0, 0 }, Head = { 26, 0, 0 } }, up = 0.07 },
		{ t = 1.7, p = { ArmR = { 92, -84, 0 }, ForeR = { 10, 0, 0 }, ArmL = { 92, 84, 0 }, ForeL = { 10, 0, 0 }, Body = { 21, 0, 4 }, Head = { 28, 0, -8 } }, up = 0.08 },
	})
	add("lookback", 2.6, { -- over one shoulder, then over the other
		{ t = 0, p = IDLE }, { t = 0.45, p = { Body = { 0, 26, 0 }, Head = { 2, 44, -4 }, ArmL = { 4, 0, -26 } } }, { t = 1.0, p = { Body = { 0, 30, 0 }, Head = { 4, 50, -5 }, ArmL = { 4, 0, -26 } } },
		{ t = 1.55, p = { Body = { 0, -26, 0 }, Head = { 2, -46, 4 }, ArmL = { 18, 0, -10 } } }, { t = 2.05, p = { Body = { 0, -30, 0 }, Head = { 6, -52, 5 }, ArmL = { 18, 0, -10 } } },
	})
	-- the knight: on one knee over his planted sword, as they found him. A long time nothing; then the head comes up
	local SHOULDER = { ArmR = { 46, -4, 18 }, ForeR = { 118, 0, 0 }, Hand = { -98, 12, 0 }, Body = { -20, -6, 0 }, Tail = { -4, -4, 0 }, Head = { 14, 4, 0 }, ArmL = { 20, 0, -8 }, ForeL = { 8, 0, 0 } } -- how the blade gets from behind him to before him: over the shoulder
	local KNEEL = { Tail = { -10, 0, 0 }, Body = { -46, 0, 0 }, Head = { -30, 0, 0 }, ArmR = { 150, 10, 0 }, ForeR = { 20, 0, 0 }, Hand = { -262, 0, 0 }, ArmL = { 44, 0, -4 }, ForeL = { 8, 0, 0 }, LegBL = { 88, 0, -10 }, ShinBL = { -92, 0, 0 }, LegBR = { 6, 0, 8 }, ShinBR = { -102, 0, 0 } }
	local function kneel(o)
		local p = table.clone(KNEEL)
		for k, v in pairs(o) do
			p[k] = v
		end
		return p
	end
	add("cd_rest", 9.5, {
		{ t = 0, p = {} }, { t = 0.5, p = SHOULDER }, { t = 0.95, p = kneel({ Body = { -6, 0, 0 }, Tail = { 0, 0, 0 }, Head = { 6, 0, 0 }, ArmR = { 168, 6, 0 }, ForeR = { 40, 0, 0 }, Hand = { -236, 0, 0 }, LegBL = { 30, 0, -8 }, ShinBL = { -36, 0, 0 }, LegBR = { 2, 0, 8 }, ShinBR = { -30, 0, 0 } }) },
		{ t = 1.25, p = kneel({ Body = { -38, 0, 0 }, Head = { -10, 0, 0 } }) }, { t = 1.7, p = KNEEL }, { t = 4.4, p = kneel({ Body = { -48, 0, 2 }, Head = { -33, 0, 3 } }) },
		{ t = 5.6, p = kneel({ Body = { -44, 0, 0 }, Head = { 22, 0, -4 } }) }, { t = 6.0, p = kneel({ Body = { -44, 0, 0 }, Head = { 24, 4, -26 } }) }, { t = 6.7, p = kneel({ Body = { -43, 0, 0 }, Head = { 26, 6, -28 } }) },
		{ t = 6.82, p = kneel({ Body = { -43, 0, 0 }, Head = { 20, -10, 12 } }) }, { t = 7.6, p = kneel({ Body = { -42, 0, 0 }, Head = { 24, -6, 8 } }) },
		{ t = 8.5, p = { Tail = { -8, -8, 0 }, Body = { -40, -14, 4 }, Head = { 26, 20, -4 }, ArmR = { 60, 0, 10 }, ForeR = { 96, 0, 0 }, Hand = { -110, 8, 0 }, LegBL = { 56, 0, -8 }, ShinBL = { -70, 0, 0 }, LegBR = { 0, 0, 10 }, ShinBR = { -64, 0, 0 } } },
	}, { own = true, plant = 7.9, thud = 1.2 })
	-- for his films: the same waking up, cut into pieces that a scene can time by itself
	local HUNCH = { Tail = { -8, -6, 0 }, Body = { -40, -12, 4 }, Head = { -8, 10, 0 }, ArmR = { 50, -4, 16 }, ForeR = { 116, 0, 0 }, Hand = { -96, 12, 0 }, ArmL = { 46, 0, -6 }, ForeL = { 8, 0, 0 }, LegBL = { 50, 0, -10 }, ShinBL = { -64, 0, 0 }, LegBR = { 4, 0, 12 }, ShinBR = { -58, 0, 0 } }
	local function hunch(o)
		local p = table.clone(HUNCH)
		for k, v in pairs(o) do
			p[k] = v
		end
		return p
	end
	local COIL = hunch({ Tail = { -14, -10, 0 }, Body = { -58, -16, 4 }, Head = { 40, 14, 0 }, ArmL = { 60, 10, -14 }, ForeL = { 30, 0, 0 }, LegBL = { 92, 0, -14 }, ShinBL = { -112, 0, 0 }, LegBR = { 38, 0, 14 }, ShinBR = { -110, 0, 0 } })
	local ARCH = { Tail = { 12, 0, 0 }, Body = { 26, 0, 0 }, Head = { 6, 0, 0 }, ArmR = { 186, 0, 8 }, ForeR = { 26, 0, 0 }, Hand = { -262, 0, 0 }, ArmL = { 178, 0, -8 }, ForeL = { 34, 0, 0 }, LegBL = { -14, 0, -6 }, ShinBL = { -58, 0, 0 }, LegBR = { -34, 0, 6 }, ShinBR = { -84, 0, 0 } }
	local PLUNGE = { Tail = { -6, 0, 0 }, Body = { -22, 0, 0 }, Head = { -6, 0, 0 }, ArmR = { 136, 4, 2 }, ForeR = { 18, 0, 0 }, Hand = { -244, 0, 0 }, ArmL = { 128, -10, 0 }, ForeL = { 30, 0, 0 }, LegBL = { 46, 0, -8 }, ShinBL = { -96, 0, 0 }, LegBR = { -10, 0, 8 }, ShinBR = { -92, 0, 0 } }
	local LANDED = kneel({ Tail = { -16, 0, 0 }, Body = { -56, 0, 0 }, Head = { -26, 0, 0 }, ArmL = { 70, -10, -20 }, ForeL = { 30, 0, 0 } })
	add("cd_slump", 30, { { t = 0, p = KNEEL }, { t = 3, p = kneel({ Body = { -48, 0, 2 }, Head = { -34, 0, 3 } }) }, { t = 6, p = KNEEL }, { t = 9, p = kneel({ Body = { -48, 0, 2 }, Head = { -34, 0, 3 } }) }, { t = 29, p = KNEEL } }, { own = true, plant = 99 })
	add("cd_lift", 3, {
		{ t = 0, p = KNEEL }, { t = 0.5, p = kneel({ Body = { -43, 0, 0 }, Head = { 18, 0, -4 } }) }, { t = 0.74, p = kneel({ Body = { -43, 0, 0 }, Head = { 24, 4, -27 } }) }, { t = 1.02, p = kneel({ Body = { -42, 0, 0 }, Head = { 26, 6, -30 } }) },
		{ t = 1.09, p = kneel({ Body = { -42, 0, 0 }, Head = { 18, -12, 14 } }) }, { t = 1.2, p = kneel({ Body = { -42, 0, 0 }, Head = { 27, 8, -10 } }) }, { t = 2.9, p = kneel({ Body = { -41, 0, 0 }, Head = { 28, 6, -8 } }) },
	}, { own = true, plant = 99 })
	add("cd_raise", 4, { -- up, the sword on his shoulder, the other arm hanging. And then he sees you
		{ t = 0, p = kneel({ Head = { 24, 4, -6 } }) }, { t = 0.3, p = kneel({ Body = { -24, 0, 0 }, Head = { -6, 0, 0 }, ArmR = { 172, 6, 0 }, ForeR = { 48, 0, 0 }, LegBL = { 52, 0, -8 }, ShinBL = { -64, 0, 0 }, LegBR = { 4, 0, 8 }, ShinBR = { -54, 0, 0 } }) },
		{ t = 0.62, p = hunch({ Body = { -20, -8, 0 }, Head = { -14, 0, 0 } }) }, { t = 0.95, p = HUNCH }, { t = 1.3, p = hunch({ Head = { -12, 8, 6 } }) },
		{ t = 1.38, p = hunch({ Body = { -41, -10, 4 }, Head = { 44, 14, -10 } }) }, { t = 2.2, p = hunch({ Body = { -42, -10, 4 }, Head = { 46, 15, -16 } }) }, { t = 3.9, p = hunch({ Body = { -42, -10, 4 }, Head = { 46, 15, -16 } }) },
	}, { own = true, plant = 0.3 })
	add("cd_vault", 2, { -- as high as it goes, over himself, and then sword first. The scene moves him; at 1.5 he is down
		{ t = 0, p = hunch({ Head = { 44, 14, -12 } }) }, { t = 0.24, p = COIL }, { t = 0.36, p = COIL }, { t = 0.5, p = { Tail = { 4, 0, 0 }, Body = { 10, 0, 0 }, Head = { 20, 0, 0 }, ArmR = { 150, 0, 20 }, ForeR = { 20, 0, 0 }, Hand = { -170, 0, 0 }, ArmL = { 100, 20, -50 }, ForeL = { 10, 0, 0 }, LegBL = { 10, 0, -8 }, ShinBL = { -30, 0, 0 }, LegBR = { -30, 0, 8 }, ShinBR = { -20, 0, 0 } } },
		{ t = 0.72, p = kneel({ Body = { -50, 0, 0 }, Head = { 0, 0, 0 }, ArmR = { 120, 0, 10 }, ForeR = { 60, 0, 0 }, Hand = { -200, 0, 0 }, LegBL = { 100, 0, -8 }, ShinBL = { -120, 0, 0 }, LegBR = { 90, 0, 8 }, ShinBR = { -120, 0, 0 } }), flip = -200 },
		{ t = 0.94, p = ARCH, flip = -360 }, { t = 1.26, p = ARCH, flip = -360 }, { t = 1.38, p = PLUNGE, flip = -360 }, { t = 1.5, p = LANDED, flip = -360 }, { t = 1.95, p = LANDED, flip = -360 },
	}, { own = true, plant = 99 })
	add("cd_plunge", 3, { { t = 0, p = ARCH }, { t = 0.24, p = PLUNGE }, { t = 0.4, p = LANDED }, { t = 2.9, p = LANDED } }, { own = true, plant = 99 })
	add("cd_down", 30, { { t = 0, p = LANDED }, { t = 0.5, p = kneel({ Tail = { -14, 0, 0 }, Body = { -54, 0, 0 }, Head = { -34, 0, 0 } }) }, { t = 2, p = KNEEL }, { t = 29, p = KNEEL } }, { own = true, plant = 99 })
	add("cd_aloft", 30, { -- the sword to the sky, and what is up there listens
		{ t = 0, p = HUNCH }, { t = 0.3, p = hunch({ Body = { -48, -14, 4 } }) }, { t = 0.65, p = { Tail = { 4, 0, 0 }, Body = { 8, -6, 0 }, Head = { 30, 4, -8 }, ArmR = { 178, 0, 8 }, ForeR = { 6, 0, 0 }, Hand = { -178, 0, 0 }, ArmL = { 10, 0, -22 }, ForeL = { 12, 0, 0 }, LegBL = { 26, 0, -10 }, ShinBL = { -34, 0, 0 }, LegBR = { -8, 0, 12 }, ShinBR = { -20, 0, 0 } } },
		{ t = 3, p = { Tail = { 5, 0, 0 }, Body = { 14, -6, 0 }, Head = { 36, 4, -10 }, ArmR = { 182, 0, 8 }, ForeR = { 6, 0, 0 }, Hand = { -180, 0, 0 }, ArmL = { 8, 0, -28 }, ForeL = { 14, 0, 0 }, LegBL = { 26, 0, -10 }, ShinBL = { -34, 0, 0 }, LegBR = { -8, 0, 12 }, ShinBR = { -20, 0, 0 } } },
		{ t = 29, p = { Tail = { 5, 0, 0 }, Body = { 14, -6, 0 }, Head = { 36, 4, -10 }, ArmR = { 182, 0, 8 }, ForeR = { 6, 0, 0 }, Hand = { -180, 0, 0 } } },
	}, { own = true })
	add("cd_salute", 3, { -- the blade upright before the visor
		{ t = 0, p = {} }, { t = 0.45, p = SHOULDER }, { t = 0.85, p = { Tail = { 0, 0, 0 }, Body = { -12, 0, 0 }, Head = { 8, 0, 0 }, ArmR = { 64, 40, 0 }, ForeR = { 96, 0, 0 }, Hand = { -152, 0, 0 }, ArmL = { 14, 0, -8 }, LegBL = { 14, 0, -6 }, ShinBL = { -18, 0, 0 }, LegBR = { 4, 0, 6 }, ShinBR = { -16, 0, 0 } } },
		{ t = 1.5, p = { Tail = { -4, 0, 0 }, Body = { -30, 0, 0 }, Head = { -14, 0, 0 }, ArmR = { 66, 42, 0 }, ForeR = { 98, 0, 0 }, Hand = { -144, 0, 0 }, ArmL = { 28, 0, -6 }, LegBL = { 24, 0, -6 }, ShinBL = { -30, 0, 0 }, LegBR = { 0, 0, 6 }, ShinBR = { -28, 0, 0 } } },
		{ t = 2.1, p = { Tail = { -4, 0, 0 }, Body = { -28, 0, 0 }, Head = { -10, 0, 0 }, ArmR = { 66, 42, 0 }, ForeR = { 98, 0, 0 }, Hand = { -146, 0, 0 }, ArmL = { 26, 0, -6 }, LegBL = { 24, 0, -6 }, ShinBL = { -30, 0, 0 }, LegBR = { 0, 0, 6 }, ShinBR = { -28, 0, 0 } } },
		{ t = 2.6, p = SHOULDER },
	}, { own = true })
	add("cd_rage", 1.9, { -- wrath: it bends him double, he shakes with it, and then it is out
		{ t = 0, p = hunch({}) },
		{ t = 0.28, p = kneel({ Tail = { -14, 0, 0 }, Body = { -60, 6, 4 }, Head = { -34, -8, 6 }, ArmR = { 118, 10, 0 }, ForeR = { 40, 0, 0 }, Hand = { -250, 0, 0 }, ArmL = { 100, 30, 0 }, ForeL = { 116, 0, 0 } }) },
		{ t = 0.46, p = kneel({ Tail = { -15, 0, 0 }, Body = { -64, -7, -5 }, Head = { -30, 10, -8 }, ArmR = { 118, 10, 0 }, ForeR = { 42, 0, 0 }, Hand = { -250, 0, 0 }, ArmL = { 104, 32, 0 }, ForeL = { 122, 0, 0 } }) },
		{ t = 0.6, p = { Tail = { 8, 0, 0 }, Body = { 34, 0, 0 }, Head = { 40, 0, 0 }, ArmR = { 20, -20, 74 }, ForeR = { 22, 0, 0 }, Hand = { -130, 0, 0 }, ArmL = { 14, 20, -84 }, ForeL = { 34, 0, 0 }, LegBL = { 40, 0, -20 }, ShinBL = { -54, 0, 0 }, LegBR = { 6, 0, 22 }, ShinBR = { -46, 0, 0 } } },
		{ t = 0.88, p = { Tail = { 9, 0, 0 }, Body = { 40, 6, 0 }, Head = { 46, 0, 10 }, ArmR = { 12, -24, 82 }, ForeR = { 18, 0, 0 }, Hand = { -128, 0, 0 }, ArmL = { 6, 24, -92 }, ForeL = { 28, 0, 0 }, LegBL = { 42, 0, -20 }, ShinBL = { -58, 0, 0 }, LegBR = { 6, 0, 22 }, ShinBR = { -50, 0, 0 } } },
		{ t = 1.18, p = { Tail = { 8, 0, 0 }, Body = { 36, -6, 0 }, Head = { 42, 0, -10 }, ArmR = { 16, -22, 78 }, ForeR = { 22, 0, 0 }, Hand = { -130, 0, 0 }, ArmL = { 10, 22, -88 }, ForeL = { 32, 0, 0 }, LegBL = { 41, 0, -20 }, ShinBL = { -56, 0, 0 }, LegBR = { 6, 0, 22 }, ShinBR = { -48, 0, 0 } } },
		{ t = 1.55, p = hunch({ Head = { 44, 14, -12 } }) },
	}, { own = true })
	add("cd_growl", 2.6, { -- it gathers in him, and gets out
		{ t = 0, p = {} }, { t = 0.6, p = { Tail = { -10, 0, 0 }, Body = { -56, 0, 0 }, Head = { -8, 0, 0 }, ArmR = { -10, 0, 30 }, ForeR = { 40, 0, 0 }, Hand = { -220, 0, 0 }, ArmL = { 40, 20, 0 }, ForeL = { 40, 0, 0 }, LegBL = { 62, 0, -14 }, ShinBL = { -84, 0, 0 }, LegBR = { 20, 0, 16 }, ShinBR = { -76, 0, 0 } } },
		{ t = 0.95, p = { Tail = { 6, 0, 0 }, Body = { 22, 0, 0 }, Head = { 34, 0, 0 }, ArmR = { 20, -20, 64 }, ForeR = { 20, 0, 0 }, Hand = { -120, 0, 0 }, ArmL = { 10, 20, -50 }, ForeL = { 10, 0, 0 }, LegBL = { 24, 0, -16 }, ShinBL = { -30, 0, 0 }, LegBR = { 8, 0, 18 }, ShinBR = { -32, 0, 0 } }, up = 0.02 },
		{ t = 1.7, p = { Tail = { 6, 0, 0 }, Body = { 18, 0, 3 }, Head = { 36, 0, -12 }, ArmR = { 18, -20, 60 }, ForeR = { 24, 0, 0 }, Hand = { -122, 0, 0 }, ArmL = { 8, 20, -46 }, ForeL = { 14, 0, 0 }, LegBL = { 26, 0, -16 }, ShinBL = { -34, 0, 0 }, LegBR = { 10, 0, 18 }, ShinBR = { -36, 0, 0 } } },
	}, { own = true, burst = 0.95 })
	add("cd_twitch", 1.7, { -- a head that is not quite his any more
		{ t = 0, p = {} }, { t = 0.35, p = { Head = { 14, 10, -30 } } }, { t = 0.75, p = { Head = { 16, 8, -33 } } }, { t = 0.83, p = { Head = { 8, -16, 18 } } }, { t = 0.98, p = { Head = { 18, 22, -14 } } }, { t = 1.35, p = { Head = { 20, 26, -8 } } },
	}, { own = true })
	add("cd_lookback", 2.8, {
		{ t = 0, p = {} }, { t = 0.6, p = { Tail = { -5, 14, 0 }, Body = { -24, 34, -4 }, Head = { 20, 46, -8 } } }, { t = 1.4, p = { Tail = { -5, 16, 0 }, Body = { -22, 38, -4 }, Head = { 24, 50, -14 } } }, { t = 2.1, p = { Tail = { -5, -20, 0 }, Body = { -26, -34, 4 }, Head = { 18, -6, 0 } } },
	}, { own = true })
end

-- On his own feet ------------------------------------------------------------------------------------------------------------
local BLADE = { tidesword = { 13.1, 13.5, 14.1, 14.7, 15.9 }, hourblade = { 10.6, 11.1, 11.6, 12.3, 13.1 } } -- from the hand to the point, in 14ths of his height, by form
local UP = { Hand = "ForeR", ForeR = "ArmR", ArmR = "Body", ShinBR = "LegBR", LegBR = "Tail", ShinBL = "LegBL", LegBL = "Tail" }
local function at(rig, name) -- as posed, seen from the root
	local cf = CFrame.identity
	while name do
		local j = rig.joints[name]
		if not j then
			return nil
		end
		cf = j.w.C0 * j.w.C1:Inverse() * cf
		name = UP[name]
	end
	return cf
end
local function near(a) -- the short way round
	return (a + 180) % 360 - 180
end

-- Called after a pose: puts the lower foot on the ground, turns the body for a somersault, and lays the sword down.
function Life.Stand(rig, turn, flip, lift, planted)
	local now = os.clock()
	local s = rig.stand
	if not s then
		s = { turn = 0, flip = 0, ct = 0, cf = 0, sink = 0, sag = 0 }
		rig.stand = s
	end
	local dt = clamp(now - (s.t or now), 0, 0.1)
	s.t = now
	-- a move cut short finishes its turn
	if math.abs(turn - s.turn) > 110 then
		s.ct = near(s.ct + s.turn - turn)
	end
	if math.abs(flip - s.flip) > 110 then
		s.cf = near(s.cf + s.flip - flip)
	end
	s.turn, s.flip = turn, flip
	s.ct, s.cf = s.ct * exp(-9 * dt), s.cf * exp(-9 * dt)
	local J = rig.joints
	if not (J.ShinBR and J.ShinBL and J.Hand and J.Tail) then
		return
	end
	local u = rig.height * rig.k / 14
	local lowest = 9e9
	for _, side in ipairs({ "R", "L" }) do
		local knee = J["ShinB" .. side]
		local rest = J.Tail.c0.Position.Y + J["LegB" .. side].c0.Position.Y + knee.c0.Position.Y
		local cf = at(rig, "ShinB" .. side)
		lowest = math.min(lowest, (cf * Vector3.new(0, -rest, -0.75 * u)).Y, (cf * Vector3.new(0, -rest, 0.45 * u)).Y)
	end
	local gait = rig.gait
	local walk = gait and not rig.swings
	local air = clamp(lift / 0.12, 0, 1)
	local want = -lowest * (1 - air)
	if walk then
		want += (gait.low or 0) * u * 1.0
	end
	s.sink = want > s.sink and want or s.sink + (want - s.sink) * (1 - exp(-26 * dt))
	if dt == 0 then
		s.sink = want
	end
	local mid = CFrame.new(0, rig.height * rig.k * 0.46, 0)
	local side = walk and gait.side or Vector3.zero
	rig.bend = CFrame.new(side.X, s.sink, side.Z) * mid * CFrame.Angles(0, math.rad(turn + s.ct), 0) * CFrame.Angles(math.rad(flip + s.cf), 0, 0) * mid:Inverse()
	-- the sword: nothing holds it up but his arm, and his arm is tired. Never through the floor (unless it is planted)
	local h = rig.bend * at(rig, "Hand")
	local ahead = ((BLADE[rig.def and rig.def.weapon] or BLADE.tidesword)[rig.stage] or 13) * u
	local dir = h.UpVector
	local floor = -lift * rig.height
	local y = h.Position.Y + dir.Y * ahead - floor
	local sag = walk and gait.drags and (1 - clamp((gait.shoulder or 0) * 1.6, 0, 1)) * clamp((ahead * 0.95 - math.abs(y)) / (ahead * 0.25), 0, 1) or 0
	s.sag += (sag - s.sag) * (1 - exp(-(rig.busy and 26 or 9) * dt))
	local goalY = planted and y or y < 0 and 0 or y * (1 - s.sag)
	s.down = not planted and air < 0.5 and goalY < 0.1 * u
	local r = Gait.Lay(s, CFrame.identity, h.Rotation, Vector3.yAxis, ahead, h.Position.Y - floor, y, goalY, dt, rig.swings, planted and true or air > 0.5 and "air" or false)
	if r ~= h.Rotation then
		local j = J.Hand
		h = CFrame.new(h.Position) * r
		j.w.C0 = (rig.bend * at(rig, "ForeR")):Inverse() * h * j.w.C1
	end
	s.tip = h * Vector3.new(0, ahead * 0.97, 0)
end

local NAMES = { Root = "Tail", Neck = "Head", RightShoulder = "ArmR", RightElbow = "ForeR", LeftShoulder = "ArmL", LeftElbow = "ForeL", RightHip = "LegBR", RightKnee = "ShinBR", LeftHip = "LegBL", LeftKnee = "ShinBL" }
-- Walks him to where he should be (g.pos). Returns his place: feet on the ground, facing where he goes.
function Life.Walk(g, hrp, dt, now, busy)
	local rig = g.rig
	local J = rig.joints
	local w = g.walk
	if not w then
		w = { yaw = g.yaw, v = Vector3.zero, floor = hrp.Position.Y - 3, hop = 0, at = 0 }
		g.walk = w
		local tail = J.Tail and J.Tail.c0.Position
		if tail and J.LegBR and J.ShinBR then
			-- his bones as Gait wants to have them, in the size of a player
			w.legs = tail.Y + J.LegBR.c0.Position.Y -- from the hip to the sole
			w.s0 = rig.k
			local f = 1.8 / w.legs
			local function limb(hip, knee)
				local a = (tail + J[hip].c0.Position) * f
				return { a = a, upper = J[knee].c0.Position * f, lower = Vector3.new(0, -(a.Y + J[knee].c0.Position.Y * f), 0), rest = 0 }
			end
			local r, l = limb("LegBR", "ShinBR"), limb("LegBL", "ShinBL")
			w.gait = Gait.New({ RightHip = r, LeftHip = l, RightKnee = {}, LeftKnee = {}, Root = { b = tail * f }, Waist = {}, RightAnkle = {}, LeftAnkle = {} })
			rig.gait = { pose = {}, low = 0 }
		end
	end
	local pos = g.pos
	-- the ground under him, not under his bearer
	if now > w.at then
		w.at = now + 0.12
		local hit = Fx.Floor and Fx.Floor(Vector3.new(pos.X, hrp.Position.Y, pos.Z), 5, 30)
		w.goal = hit and hit.Position.Y or hrp.Position.Y - 3
	end
	w.floor += ((w.goal or w.floor) - w.floor) * (1 - exp(-12 * dt))
	if math.abs(w.floor - (w.goal or w.floor)) > 14 then
		w.floor = w.goal
	end
	-- his bearer jumps: so does he, heavily
	local above = hrp.Position.Y - 3 - w.floor
	local hop = math.abs(hrp.AssemblyLinearVelocity.Y) > 5 and clamp(above, 0, 30) or 0
	w.hop += (hop * 0.8 - w.hop) * (1 - exp(-(hop > w.hop and 9 or 16) * dt))
	local flat = Vector3.new(pos.X, 0, pos.Z)
	local v = w.last and (flat - w.last) / math.max(dt, 1 / 240) or Vector3.zero
	w.last = flat
	if v.Magnitude > 120 then
		v = Vector3.zero
	end
	w.v = w.v:Lerp(v, 1 - exp(-12 * dt))
	v = w.v
	local fight = (g.fight or 0) > 0.4 or busy
	local want = not fight and v.Magnitude > 3.5 and math.atan2(-v.X, -v.Z) or g.yaw
	local d = (want - w.yaw + math.pi) % (2 * math.pi) - math.pi
	w.yaw += d * (1 - exp(-(fight and 13 or 5.5) * dt))
	local facing = CFrame.Angles(0, w.yaw, 0)
	local gait = w.gait
	if gait then
		local u = w.legs * rig.k / w.s0 / 1.8
		Gait.Step(gait, { root = CFrame.new(flat / u) * facing, yaw = w.yaw, v = v / u, dt = dt, now = now, style = Gait.Styles[rig.def.look] or Gait.Styles.default,
			pitch = 0, roll = clamp(d * 14, -9, 9), air = w.hop > 0.06 * g.h, busy = fight and not (g.act and g.act.calm) })
		local out, n = rig.gait.pose, gait.num
		for from, to in pairs(NAMES) do
			out[to] = n[from]
		end
		local r, t, q = n.Root, n.Waist, n.Grip
		out.Body = { r[1] + t[1], r[2] + t[2], r[3] + t[3] }
		out.Hand = q and { q[1] - 90, q[2], 0 } or nil
		out.quick = 0.2 + 0.25 * gait.loc
		rig.gait.low, rig.gait.shoulder, rig.gait.loc = gait.low * u / (rig.height * rig.k / 14), gait.shoulder, gait.loc
		rig.gait.drags = gait.effort ~= nil -- (only who carries it too big for him lets it lie)
		rig.gait.side = Vector3.new(gait.off.X, 0, gait.off.Z) * u
	end
	-- the point of the sword on the stones
	local s, sparks = rig.stand, rig.sparks
	if sparks and s and s.tip then
		local tip = (rig.cf or rig.root.CFrame) * s.tip
		local fast = w.tip and (tip - w.tip).Magnitude / math.max(dt, 1 / 240) or 0
		w.tip = tip
		sparks.Rate = s.down and fast > 7 and fast < 260 and (rig.fade or 0) < 0.7 and math.min(26, fast) or 0
	end
	return CFrame.new(pos.X, w.floor + w.hop, pos.Z) * facing
end

-- The abyss about him: black smoke with a rim of light, more of it with every form -----------------------------------------------
local function emit(where, texture, o)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.LightInfluence, e.Name = texture, 0, "Abyss"
	for k, v in pairs(o) do
		e[k] = v
	end
	e.Parent = where
	return e
end
local function curve(...)
	local list = {}
	for _, p in ipairs({ ... }) do
		table.insert(list, NumberSequenceKeypoint.new(p[1], p[2]))
	end
	return NumberSequence.new(list)
end
local DEEP = Color3.fromRGB(20, 10, 42)
-- part: what it comes from; h: how tall the wearer is; form 1..5. Returns the emitters.
function Life.Abyss(part, where, h, form, c1, c2, low)
	local a = Instance.new("Attachment")
	a.Position = where
	a.Parent = part
	local k = low and 0.45 or 1
	local ink = c2:Lerp(DEEP, 0.62)
	local list = {}
	-- the dark: it boils up and thins out
	table.insert(list, emit(a, V.smoke, { Rate = (3 + form * 1.6) * k, Lifetime = NumberRange.new(0.9, 1.7), Speed = NumberRange.new(h * 0.05, h * 0.14), SpreadAngle = Vector2.new(50, 50), Acceleration = Vector3.new(0, h * 0.16, 0), Drag = 0.8,
		LightEmission = 0.1, Color = ColorSequence.new(ink, DEEP), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), Size = curve({ 0, h * 0.05 }, { 0.45, h * (0.13 + form * 0.012) }, { 1, h * 0.04 }), Transparency = curve({ 0, 1 }, { 0.2, 0.5 }, { 0.6, 0.66 }, { 1, 1 }) }))
	-- its edge: thin tongues of light inside the dark
	table.insert(list, emit(a, V.flame, { Rate = (3 + form * 1.4) * k, Lifetime = NumberRange.new(0.45, 0.9), Speed = NumberRange.new(h * 0.1, h * 0.24), SpreadAngle = Vector2.new(38, 38), Acceleration = Vector3.new(0, h * 0.2, 0),
		LightEmission = 0.9, Color = ColorSequence.new(c1:Lerp(c2, 0.35), c2), Rotation = NumberRange.new(-24, 24), Size = curve({ 0, 0 }, { 0.3, h * (0.055 + form * 0.006) }, { 1, 0 }), Transparency = curve({ 0, 0.5 }, { 0.5, 0.45 }, { 1, 1 }) }))
	if form >= 3 then
		table.insert(list, emit(a, V.gleam, { Rate = (2 + form) * k, Lifetime = NumberRange.new(0.8, 1.5), Speed = NumberRange.new(h * 0.06, h * 0.16), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, h * 0.07, 0),
			LightEmission = 1, Color = ColorSequence.new(WHITE, c1), Size = curve({ 0, 0 }, { 0.3, h * 0.022 }, { 1, 0 }) }))
	end
	return list, a
end
function Life.Mist(rig, def, stage, low)
	local h = rig.height
	local u = h / 14
	local list = {}
	local function from(name, where)
		local part = name and rig.joints[name] and rig.joints[name].w.Part1 or rig.root
		for _, e in ipairs((Life.Abyss(part, where, h * (name == "Hand" and 0.7 or 1), stage, def.c1, def.c2, low))) do
			table.insert(list, e)
		end
	end
	from("Body", Vector3.new(0, 3.6 * u, 0.8 * u))
	from("Hand", Vector3.new(0, 6 * u, 0))
	if not low then
		from("ArmL", Vector3.new(0, -2.6 * u, 0))
		from(nil, Vector3.new(0, 0.5 * u, 0))
	end
	rig.mist = list
	local hand = rig.joints.Hand and rig.joints.Hand.w.Part1
	if hand then
		local tip = Instance.new("Attachment")
		tip.Position = Vector3.new(0, (BLADE[stage] or 13) * u * 0.97, 0)
		tip.Parent = hand
		rig.sparks = emit(tip, V.gleam, { Rate = 0, LightEmission = 1, Color = ColorSequence.new(WHITE, def.c1), Lifetime = NumberRange.new(0.14, 0.36), Speed = NumberRange.new(h * 0.6, h * 1.3), SpreadAngle = Vector2.new(48, 48), Acceleration = Vector3.new(0, -40, 0), Size = NumberSequence.new(h * 0.03, 0), Rotation = NumberRange.new(0, 360) })
	end
end

-- A mind of its own ------------------------------------------------------------------------------------------------------------
local Enemies
local function foeOf(pos)
	Enemies = Enemies or require(script.Parent.Enemies)
	local e = Enemies.Nearest(pos, 55)
	return e
end

function Life.Mind(player, g, hrp, now, dt, camPos)
	local rig = g.rig
	local m = g.mind
	if not m then
		m = { ask = 0, look = 0, what = "bearer", since = now, next = now + dice:NextNumber(5, 9), deed = dice:NextInteger(1, 6) }
		g.mind = m
	end
	local mine = player == me
	if now > m.ask then
		m.ask = now + 0.25
		m.foe = foeOf(hrp.Position)
	end
	local moving = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude > 2
	if m.foe or moving or g.act and not g.act.calm then
		if m.foe or moving then
			m.next = math.max(m.next, now + 3.5)
		end
		-- interrupted: whoever kneels gets up and comes along
		if g.act and g.act.calm and (moving and g.act.len > 2.5 or m.foe) then
			g.act = nil
		end
	end
	local head = g.pos and g.pos + Vector3.new(0, g.h * 0.8, 0)
	if m.foe and m.foe.pos then
		rig.eyes = m.foe.pos + Vector3.new(0, (m.foe.def and m.foe.def.height or 5) * 0.55, 0)
	elseif now < (m.glad or 0) then
		rig.eyes = mine and camPos or hrp.Position + Vector3.new(0, 1.5, 0)
	else
		if now > m.look then
			-- its bearer most of the time; now and then you, behind the camera; now and then nothing at all
			m.look = now + dice:NextNumber(1.8, 4.6)
			local x = dice:NextNumber()
			m.what = moving and "ahead" or x < 0.42 and "bearer" or x < 0.68 and mine and "you" or "ahead"
		end
		rig.eyes = m.what == "bearer" and hrp.Position + Vector3.new(0, 1.5, 0) or m.what == "you" and head and camPos or nil
	end
	if not g.act and not m.foe and not moving and now > m.next and (rig.fade or 0) < 0.7 then
		local list = rig.def.dress and KEEPER or rig.def.walks and KNIGHT or MOODS
		m.next = now + dice:NextNumber(8, 15)
		m.deed = m.deed % #list + 1
		if g.stage >= 2 or rig.def.look then -- ribs have nothing to salute with
			Life.Act(player, list[m.deed])
		end
	end
	-- the growl: what gathered comes out of him
	local act = g.act
	if act and act.burst and rig.mist and g.actAt ~= m.burst and now - g.actAt > act.burst then
		m.burst = g.actAt
		for _, e in ipairs(rig.mist) do
			e:Emit(10)
		end
		if rig.cloth then
			require(script.Parent.Cloth).Push(rig.cloth, Vector3.new(0, 14, 0), 26)
		end
	end
end

-- what: "tap" its bearer touched it, "win", "up" (a level, a new realm), "hurt"
local ANSWER = { tap = { "salute", "beckon", "cheer", "nod" }, win = { "cheer" }, up = { "cheer", "salute" } }
local KNIGHTS = { tap = { "cd_growl", "cd_salute", "cd_twitch", "cd_rest" }, win = { "cd_growl", "cd_salute" }, up = { "cd_salute" } }
local KEEPERS = { tap = { "sv_bow", "sv_watch", "sv_twirl", "sv_sit" }, win = { "sv_twirl", "sv_bow" }, up = { "sv_bow" } }
function Life.Tell(player, g, what)
	local m = g.mind
	if not m then
		return
	end
	if what == "hurt" then
		g.rig:jolt(0.5)
		return
	end
	local now = os.clock()
	if g.act or m.foe and what == "tap" then
		return
	end
	local list = (g.rig.def.dress and KEEPERS or g.rig.def.walks and KNIGHTS or ANSWER)[what]
	m[what] = (m[what] or 0) % #list + 1
	m.glad, m.next = now + 3.5, now + dice:NextNumber(9, 15)
	Life.Act(player, list[m[what]])
	if what == "tap" and g.rig.soft and not g.rig.def.walks and g.rig.joints.Hand and m[what] == 1 then
		g.rig.soft.deed, g.rig.soft.deedAt, g.rig.soft.side = "twirl", now, 1
	end
end

return Life
