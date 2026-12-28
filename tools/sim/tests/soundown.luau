-- the game's own sound file: a wrong one is refused, the right one takes over; every clip stays inside its own seconds
local SS = game:GetService("SoundService") local Sound = require(root.Client.Sound) local Book = require(root.Shared.Sounds) local Pack = require(root.Shared.SoundPack) local U = require(root.Shared.Updates)
local function own() return string.sub(Book.Fx.st_ember[1][1], 1, 4) == "own:" end
local folder = game:GetService("ReplicatedStorage").Assets.Sounds local snd = Host.snd
local ID, OWN = 4242, "rbxassetid://4242"
local LEN = {} for _, r in Book.Lib do LEN[type(r[1]) == "number" and "rbxassetid://" .. string.format("%.0f", r[1]) or "rbxasset://sounds/" .. r[1]] = r[2] end
local long = 12 snd.clock = Sim.os.clock snd.length = function(i) return i.SoundId == OWN and long or LEN[i.SoundId] or string.find(i.SoundId, "116257763989236") and 3.75 or 40 end
check("until the file is here the library mixes play", not own())
local want = { "st_", "fin_", "ulti_" } local miss = {} for _, g in C.Guardians do if not g.own then for _, w in want do if not Book.Fx[w .. g.id] or not Pack.clips[w .. g.id] then table.insert(miss, w .. g.id) end end end end
-- the owner's guardian borrows: whatever it names has to be there
for _, f in require(root.Shared.Varekh).Forms do for _, w in want do if not Book.Fx[w .. f.voice] or not Pack.clips[w .. f.voice] then table.insert(miss, w .. f.voice) end end end
for _, n in { "ulti_varekh1", "ulti_varekh2", "ulti_varekh3", "ulti_varekh4", "ulti_varekh5", "unsheathe", "ult_ice", "ult_thunder", "ult_fire", "ult_earth", "touch_fire", "touch_steel" } do if not Book.Fx[n] or not Pack.clips[n] then table.insert(miss, n) end end
for id, t in require(root.Shared.Techniques).ById or {} do if not Pack.clips[t.voice or id] then table.insert(miss, id) end end
check("every guardian has a strike, a finish and an ultimate of its own, mixed and in the file", #miss == 0, table.concat(miss, " "))
-- the clips follow each other without touching
local list = {} for k, v in Pack.clips do table.insert(list, { k, v[1], v[1] + v[2] }) end table.sort(list, function(a, b) return a[2] < b[2] end)
local ok = true for i = 2, #list do if list[i][2] - list[i - 1][3] < 0.15 then ok = false end end
check("clips keep their distance, the file is short enough for Roblox", ok and list[#list][3] < Pack.seconds and Pack.seconds < 415, #list .. " clips, " .. Pack.seconds .. " s")
-- a wrong file, then the right one
local function start() folder:SetAttribute("File", ID) Sound.Start() Sim.run(3) end
start() check("a file of another length is refused", not own())
long = Pack.seconds start() check("the right file is taken into use", own())
local bad, n, most = {}, 0, 0
local part, parts = string.match(SimArgs[2] or "1/1", "(%d+)/(%d+)") -- a share of the clips, so that several can run at once
for at, x in list do local name = x[1]
	if at % tonumber(parts) == tonumber(part) % tonumber(parts) and not name:find("_[234]$") then
		for _, pitch in { 1, 0.7, 1.4 } do
			n += 1 snd.log = {} Sound.Play(name, pitch, 0.5) local mine = {} for _, e in snd.log do if e.id == OWN then mine[e.i] = true end end local t, last = 0, nil
			while t < 12 do Sim.run(1 / 30, nil, 1 / 30) t += 1 / 30 local on = 0
				for _, s in SS:GetChildren() do if s:IsA("Sound") and mine[s] and s.IsPlaying then on += 1 last = s
					local p = s.TimePosition local c for k, v in Pack.clips do if (k == name or k:gsub("_[234]$", "") == name) and p >= v[1] - 0.01 and p <= v[1] + v[2] + 0.13 then c = k end end
					if not c then table.insert(bad, name .. " at " .. math.floor(p * 100) / 100) end end end
				most = math.max(most, on) if on == 0 then break end end
			if not last then table.insert(bad, name .. " silent") elseif t >= 12 then table.insert(bad, name .. " never ends") end snd.log = {}
		end
	end
end
check("each clip plays from its own start and stops before the next", #bad == 0, n .. " plays " .. table.concat(bad, ", ", 1, math.min(#bad, 8)))
-- a crowd of blows
for _ = 1, 120 do Sound.Play(({ "ult_boom", "slam", "crit", "zen_mode", "boss", "hit", "fin_storm", "swing", "blow_fire" })[math.random(9)]) Sim.run(0.04) end
local on, all = 0, 0 for _, s in SS:GetChildren() do if s:IsA("Sound") and s.SoundId == OWN then all += 1 if s.IsPlaying then on += 1 end end end
check("a crowd stays inside its voices", all <= 21 and on <= 20, on .. " of " .. all) Sim.run(6)
-- the music flinches under a blow and comes back
Sound.Music("ember") Sim.run(4) local function loud() local v = 0 for _, s in SS:GetChildren() do if s:IsA("Sound") and s.IsPlaying and s.SoundGroup and s.SoundGroup.Name == "Music" then v = math.max(v, s.Volume) end end return v end
local before = loud() Sound.Play("blow_fire", 1, 0.8) Sim.run(0.15) local dip = loud() Sim.run(1.2) check("the music flinches under a heavy blow and comes back", dip < before * 0.75 and loud() > before * 0.95, string.format("%.2f %.2f %.2f", before, dip, loud()))
-- a real fight with it
reset() adm("dummies") adm("try", "ember") Sim.run(1) snd.log = {} Sim.mouse() Sim.run(0.1) Sim.mouse(true) Sim.run(1.2)
local c = Pack.clips.st_ember local c2 = Pack.clips.st_ember_2 local heard = false for _, e in snd.log do if e.id == OWN and (math.abs(e.from - c[1]) < 0.01 or math.abs(e.from - c2[1]) < 0.01) then heard = true end end
check("the strike button plays the guardian's own clip", heard)
for k in pairs(Sim.warns) do if string.find(k, "is another one", 1, true) then Sim.warns[k] = nil end end
finish("soundown")
