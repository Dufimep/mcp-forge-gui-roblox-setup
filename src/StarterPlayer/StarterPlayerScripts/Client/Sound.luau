-- StarterPlayer.StarterPlayerScripts.Client.Sound (ModuleScript)
-- Plays the mixes of Shared.Sounds: every effect is a few recordings laid over each other, with pitch, a late start or
-- an early end. Big blows go through a group with echo. Music takes turns per place and steps back for an ultimate.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Book = require(ReplicatedStorage.Shared.Sounds)
local Pack = require(ReplicatedStorage.Shared.SoundPack)
local Pack2 = require(ReplicatedStorage.Shared.SoundPack2)
local Pack3 = require(ReplicatedStorage.Shared.SoundPack3)
local Updates = require(ReplicatedStorage.Shared.Updates)
local State = require(script.Parent.State)
local Sound = {}

local folder = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds")
local groups = {} -- sfx, big, voice, music, air
local pools = {} -- [asset] = { voices }: { s, name, ends, fade, volume }
local live = {} -- voices that sound now
local queue = {} -- layers that start later
local lastPlayed, lastTake, takes = {}, {}, {}
local songs = {} -- playing music and air: { s, volume, target, speed, list, index }

local VOICES, SAME = 34, 4 -- at once in all, and of one recording
local OWN = 20 -- voices of one of the game's own files, which hold nearly every sound
local LOUD = 1 -- the whole mix against the music
local VOLUME = { swing = 0.45, hit = 0.6, crit = 0.75, defeat = 0.45, click = 0.4, open = 0.4, page = 0.4, tab = 0.35, card = 0.35, guard = 0.4, shut = 0.35, coin = 0.35, levelup = 0.45, hurt = 0.5, error = 0.4 }
-- the sounds of the buttons; the last one is remembered, so that a press is never heard twice (UIKit.press)
local PRESS = { click = true, open = true, page = true, tab = true, card = true, guard = true, shut = true }
local GAP = { riser = 0.3, ult_open = 0.3, hit = 0.05, defeat = 0.06, levelup = 0.6, coin = 0.1, click = 0.04, slam = 0.05, ult_boom = 0.08, swing = 0.04 }
-- the music flinches when one of these lands: that gap is what makes a blow feel heavy
local HEAVY = { crit = 0.12, slam = 0.16, parry = 0.2, shatter = 0.22, burst_out = 0.4, ult_boom = 0.45, ult_open = 0.5, boss_fall = 0.6, blow = 0.24, fin = 0.2, ulti = 0.3, wish = 0.3, gate = 0.3, bs = 0.14 }
local DUCK = { ult_cast = 4.2, boss = 2.6, awakenUp = 3, rebirth = 4, hatch = 2, boss_fall = 3.5 }
-- how a place answers a big blow: seconds of echo, and how loud it is
local ROOM = {
	hub = { 1.7, -12 }, bamboo = { 1.4, -12 }, ember = { 2.4, -9 }, storm = { 2.8, -9 }, moon = { 3, -8 }, celestial = { 3.6, -7 },
	frost = { 2.8, -8 }, abyss = { 4.4, -6 }, dune = { 1.6, -11 }, fungal = { 3, -8 }, iron = { 3.4, -7 }, blood = { 2.6, -8 },
	prism = { 3.8, -6 }, grave = { 3.2, -7 }, astral = { 4.6, -6 }, void = { 5, -5 }, titan = { 3, -8 }, duel = { 2.6, -8 },
}
-- (Forgotten Salvation: his works are the heaviest things in the game)
HEAVY.sv_nova, HEAVY.sv_crash, HEAVY.sv_glass, HEAVY.sv_open, HEAVY.sv_over, HEAVY.sv_slash = 0.6, 0.6, 0.35, 0.5, 0.5, 0.4
local LIVELY = { swing = true, hit = true, crit = true, st = true, touch = true, bs = true, defeat = true, whirl = true }
local MUSIC_VOLUME = 0.38
local FADE = 1.6

local function asset(ref)
	return type(ref) == "number" and "rbxassetid://" .. string.format("%.0f", ref) or "rbxasset://sounds/" .. ref
end

-- "hit" has more takes (hit_2, hit_3...): never the same one twice in a row
local function take(name)
	local list = takes[name]
	if not list then
		list = { name }
		while Book.Fx[name .. "_" .. #list + 1] do
			table.insert(list, name .. "_" .. #list + 1)
		end
		takes[name] = list
	end
	if #list == 1 then
		return name
	end
	local i = math.random(1, #list - 1)
	if i >= (lastTake[name] or #list) then
		i += 1
	end
	lastTake[name] = i
	return list[i]
end

local function voice(key, src, group)
	local pool = pools[key]
	if not pool then
		pool = {}
		pools[key] = pool
	end
	local v
	for _, o in ipairs(pool) do
		if not o.ends then
			v = o
			break
		end
	end
	if not v and #pool < (string.sub(key, 1, 5) == "file " and OWN or SAME) and (#live < VOICES or key == "speech") then
		v = { s = type(src) == "string" and Instance.new("Sound") or src:Clone() }
		if type(src) == "string" then
			v.s.SoundId = src
		end
		v.s.Parent = SoundService
		table.insert(pool, v)
	end
	if not v then
		-- all busy: take over the one nearest its end
		for _, o in ipairs(pool) do
			if not v or o.ends < v.ends then
				v = o
			end
		end
	end
	if v then
		v.s.SoundGroup = group
	end
	return v
end

local function start(key, src, pitch, volume, from, seconds, big)
	local v = voice(key, src, key == "speech" and groups.voice or big and groups.big or groups.sfx)
	if not v then
		return
	end
	local s = v.s
	if v.ends then
		s:Stop()
	else
		table.insert(live, v)
	end
	v.volume, v.fade = volume, math.min(0.25, seconds * 0.3)
	v.ends = os.clock() + seconds
	s.PlaybackSpeed = pitch
	s.Volume = volume
	s.TimePosition = from or 0
	s:Play()
end

local function layer(l, pitch, volume, cap)
	local rec = Book.Lib[l[1]]
	local speed = math.clamp(l[2] * pitch, 0.3, 3)
	local seconds = math.min(l.len or 60, cap or 60, (rec[2] - (l.from or 0)) / speed)
	start(rec[3] and "file " .. rec[1] or l[1], asset(rec[1]), speed, l[3] * volume * LOUD, (rec[3] or 0) + (l.from or 0), seconds, l.big)
end

function Sound.Duck(seconds)
	Sound.ducked = math.max(Sound.ducked or 0, os.clock() + seconds)
end

-- The music stops for a breath, so that what comes next hits harder.
function Sound.Hush(seconds)
	Sound.hushed = math.max(Sound.hushed or 0, os.clock() + seconds)
end

-- seconds: stop by then, whatever the mix says
function Sound.Play(name, pitch, volume, seconds)
	if not groups.sfx then
		return
	end
	local now = os.clock()
	if lastPlayed[name] and now - lastPlayed[name] < (GAP[name] or 0) then
		return
	end
	lastPlayed[name] = now
	if PRESS[name] then
		Sound.pressed = now
	end
	pitch = math.clamp(pitch or 1, 0.4, 2.5)
	volume = volume or VOLUME[name] or 0.55
	if LIVELY[name] or LIVELY[string.match(name, "^%a+")] then
		-- no two blows are quite alike, or a combo sounds like a machine
		pitch *= 1 + (math.random() - 0.5) * 0.07
		volume *= 0.92 + math.random() * 0.14
	end
	if DUCK[name] and volume > 0.3 then
		Sound.Duck(DUCK[name])
	end
	local heavy = HEAVY[name] or HEAVY[string.match(name, "^%a+")]
	if heavy and volume > 0.3 then
		Sound.struck = math.max(Sound.struck or 0, now + heavy)
	end
	local src = folder:FindFirstChild(name)
	if src then
		start("own_" .. name, src, pitch, volume, 0, src.TimeLength > 0 and src.TimeLength / pitch or 4)
		return
	end
	local mix = Book.Fx[take(name)]
	if not mix then
		return
	end
	-- on a weak phone the first two layers carry the sound
	local low = State.data and State.data.settings.lowVfx
	for i, l in ipairs(mix) do
		if low and i > 2 then
			break
		elseif l.at then
			table.insert(queue, { at = now + l.at / pitch, l = l, pitch = pitch, volume = volume, stop = seconds and now + seconds })
		else
			layer(l, pitch, volume, seconds)
		end
	end
end

-- A line that somebody speaks (Shared.SoundPack2: vo_...). Nothing takes its place, and everything else steps back until it is said.
function Sound.Say(name, volume, seconds)
	local mix = Book.Fx[name]
	if not mix or not groups.voice then
		return
	end
	local rec = Book.Lib[mix[1][1]]
	start("speech", asset(rec[1]), 1, volume or 1, rec[3], rec[2])
	Sound.speaks = math.max(Sound.speaks or 0, os.clock() + (seconds or rec[2]))
	Sound.Duck(rec[2])
end
function Sound.Has(name)
	return Book.Fx[name] ~= nil
end
-- how long before the word its line begins, before a blow its breath
function Sound.Lead(name)
	return Book.Fx[name] and Pack2.lead[name] or 0
end

-- Music ------------------------------------------------------------------------------------------------------
local function startSong(list, index, group)
	local rec = list[index]
	local s = Instance.new("Sound")
	s.SoundId = rec.id
	s.SoundGroup = group
	s.PlaybackSpeed = rec.speed or 1
	s.Looped = #list == 1
	s.Volume = 0
	s.Parent = SoundService
	s:Play()
	local m = { s = s, volume = 0, target = rec.volume * (group == groups.music and MUSIC_VOLUME or 1), list = list, index = index, group = group }
	table.insert(songs, m)
	return m
end

local function own(name)
	local src = folder:FindFirstChild(name)
	return src and { { id = src.SoundId, volume = src.Volume / 0.5 } }
end

local tracks = {} -- [group name] = the song that belongs there now
local place, foe
local function choose()
	local music = (foe == "titan" or place == "titan") and "titan" or foe and "boss" or place
	for key, want in pairs({
		music = own("music_" .. music) or own(music == "hub" and "music_hub" or "music_battle") or Book.Music[music] or Book.Music.bamboo,
		air = Book.Air[place] and { Book.Air[place] } or nil,
	}) do
		local cur = tracks[key]
		local name = key == "music" and music or want[1].id .. (want[1].speed or "")
		local same = cur and cur.key == name
		if not same then
			if cur then
				cur.target = 0
			end
			local new = startSong(want, math.random(1, #want), groups[key])
			new.key = name
			tracks[key] = new
		end
	end
end

-- where: "hub", an island's id, or "titan"
function Sound.Music(where)
	if where ~= place then
		place = where
		choose()
		local r, room = groups.echo, ROOM[where] or ROOM.storm
		if r then
			r.DecayTime, r.WetLevel = room[1], room[2]
		end
	end
end

local function step(dt)
	local now = os.clock()
	for i = #queue, 1, -1 do
		local q = queue[i]
		if now >= q.at then
			table.remove(queue, i)
			if not q.stop or q.stop > now + 0.05 then
				layer(q.l, q.pitch, q.volume, q.stop and q.stop - now)
			end
		end
	end
	for i = #live, 1, -1 do
		local v = live[i]
		local left = v.ends - now
		if left <= 0 then
			v.s:Stop()
			v.ends = nil
			table.remove(live, i)
		elseif left < v.fade then
			v.s.Volume = v.volume * left / v.fade
		end
	end
	-- somebody speaks: the blows go on behind his voice
	local talk = now < (Sound.speaks or 0) and 0.25 or 1
	if groups.sfx and groups.talk ~= talk then
		local was = groups.talk or 1
		groups.talk = was > talk and math.max(talk, was - dt * 7) or math.min(talk, was + dt * 7)
		groups.sfx.Volume, groups.big.Volume = groups.base * groups.talk, groups.base * groups.talk
	end
	local hush = now < (Sound.hushed or 0)
	local struck = now < (Sound.struck or 0)
	local duck = (hush and 0.05 or now < (Sound.ducked or 0) and 0.4 or 1) * (struck and 0.45 or 1)
	-- behind a cinematic the music goes dull as well as quiet, as if through a wall
	if groups.wall then
		local goal = duck < 0.42 and 1 or 0
		if groups.dull ~= goal then
			local d = dt * (goal == 1 and 5 or 1.2)
			groups.dull = goal == 1 and math.min(1, groups.dull + d) or math.max(0, groups.dull - d)
			groups.wall.HighGain, groups.wall.MidGain = -26 * groups.dull, -9 * groups.dull
		end
	end
	for i = #songs, 1, -1 do
		local m = songs[i]
		-- by our own clock: TimePosition does not move on every engine
		if not m.ends and m.s.TimeLength > 0 then
			m.ends = now + m.s.TimeLength
		end
		local goal = m.target * (m.target > 0 and m.group == groups.music and duck or 1)
		if m.volume ~= goal then
			local d = MUSIC_VOLUME / FADE * dt * ((hush or struck) and 14 or duck < 1 and 2.5 or now - (Sound.struck or 0) < 0.6 and 5 or 1)
			m.volume = m.volume < goal and math.min(goal, m.volume + d) or math.max(goal, m.volume - d)
			m.s.Volume = m.volume
		end
		if m.target <= 0 and m.volume <= 0 then
			m.s:Stop()
			m.s:Destroy()
			table.remove(songs, i)
		elseif m.ends and m.target > 0 and #m.list > 1 and now > m.ends - FADE - 0.2 then
			-- the next song of this place
			m.target = 0
			local new = startSong(m.list, m.index % #m.list + 1, m.group)
			new.key = m.key
			tracks.music = new
		end
	end
end

local function apply()
	local s = State.data and State.data.settings
	if s then
		groups.base = s.sfx
		groups.sfx.Volume, groups.big.Volume, groups.voice.Volume = s.sfx * (groups.talk or 1), s.sfx * (groups.talk or 1), s.sfx
		groups.music.Volume, groups.air.Volume = s.music, math.min(1, s.music * 0.5 + s.sfx * 0.5) * (s.music + s.sfx > 0 and 1 or 0)
	end
end

local function group(name, effects)
	local g = Instance.new("SoundGroup")
	g.Name = name
	for class, props in pairs(effects) do
		-- an engine without this effect still gets the sound
		pcall(function()
			local e = Instance.new(class)
			for k, v in pairs(props) do
				e[k] = v
			end
			e.Parent = g
		end)
	end
	g.Parent = SoundService
	return g
end

-- Recordings are fetched quietly, the ones you will hear first before the rest.
-- The game's own files: each is taken into use once it is really here and really that file (a wrong id, a refused or a still
-- unchecked upload leaves the library mixes in place).
local adopted = {}
local function adopt(attribute, given, pack)
	local id = folder:GetAttribute(attribute) or given
	if type(id) ~= "number" or id <= 0 or adopted[pack] then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.Parent = asset(id), 0, SoundService
	pcall(function()
		ContentProvider:PreloadAsync({ s })
	end)
	local till = os.clock() + 60
	while s.TimeLength <= 0 and os.clock() < till do
		task.wait(0.5)
	end
	if math.abs(s.TimeLength - pack.seconds) < 2 then
		adopted[pack] = true
		Book.Adopt(id, pack)
		table.clear(takes)
	elseif s.TimeLength > 0 then
		warn("Guardian Rising: the sound file " .. asset(id) .. " is another one (" .. math.floor(s.TimeLength) .. " s, not " .. math.floor(pack.seconds) .. "); the library mixes stay")
	end
	s:Destroy()
end

local function preload()
	task.spawn(adopt, "File", Updates.SoundFile, Pack)
	task.spawn(adopt, "File2", Updates.SoundFile2, Pack2)
	task.spawn(adopt, "File3", Updates.SoundFile3, Pack3)
	local seen, first, rest = {}, {}, {}
	local function add(list, name)
		for _, l in ipairs(Book.Fx[name] or {}) do
			if not seen[l[1]] then
				seen[l[1]] = true
				table.insert(list, asset(Book.Lib[l[1]][1]))
			end
		end
	end
	local id = game:GetService("Players").LocalPlayer:GetAttribute("Guardian") or "monk"
	for _, n in ipairs({ "click", "st_" .. id, "fin_" .. id, "hit", "hit_2", "hit_3", "crit", "coin", "levelup", "unlock", "defeat", "ult_cast", "ult_boom" }) do
		add(first, n)
	end
	for name in pairs(Book.Fx) do
		add(rest, name)
	end
	for _, list in ipairs({ first, rest }) do
		for _, ref in ipairs(list) do
			local s = Instance.new("Sound")
			s.SoundId = ref
			pcall(function()
				ContentProvider:PreloadAsync({ s })
			end)
			s:Destroy()
			if list == rest then
				task.wait(0.15)
			end
		end
	end
end

function Sound.Start()
	-- the compressor keeps a crowded fight from clipping
	-- (effects run from the highest priority down: weight and edge first, then the limit, then the echo)
	-- (its attack is slow enough to let the first crack of a blow through: that is the punch)
	local limit = { Threshold = -9, Ratio = 3, Attack = 0.03, Release = 0.14, GainMakeup = 1.5, Priority = 2 }
	groups.sfx = group("SFX", { EqualizerSoundEffect = { LowGain = 2, MidGain = 0, HighGain = 1, Priority = 3 }, CompressorSoundEffect = limit })
	groups.big = group("SFX_Big", { EqualizerSoundEffect = { LowGain = 3, MidGain = -0.5, HighGain = 1, Priority = 3 }, CompressorSoundEffect = limit, ReverbSoundEffect = { DecayTime = 2.2, Density = 1, Diffusion = 1, DryLevel = 0, WetLevel = -9, Priority = 1 } })
	groups.echo = groups.big:FindFirstChildOfClass("ReverbSoundEffect")
	groups.voice, groups.base = group("Voice", {}), 1
	groups.music = group("Music", { EqualizerSoundEffect = { LowGain = 0, MidGain = 0, HighGain = 0 } })
	groups.wall, groups.dull = groups.music:FindFirstChildOfClass("EqualizerSoundEffect"), 0
	groups.air = group("Air", {})
	State.On("Full", apply)
	State.On("BossBar", function(name)
		local new = name and (game:GetService("Players").LocalPlayer:GetAttribute("InTitan") and "titan" or "boss") or nil
		if new ~= foe then
			foe = new
			if place then
				choose()
			end
		end
	end)
	RunService.Heartbeat:Connect(step)
	apply()
	Sound.Music("hub")
	task.spawn(preload)
end

return Sound
