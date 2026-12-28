-- the second sound file: Forgotten Salvation, his works and his voice. Without it: words on the screen, no sound, no error. With it: every line once, on its moment, and the blows step back.
local SS = game:GetService("SoundService") local Sound = require(root.Client.Sound) local Book = require(root.Shared.Sounds) local P1, P2 = require(root.Shared.SoundPack), require(root.Shared.SoundPack2)
local function own() return string.sub(Book.Fx.st_ember[1][1], 1, 4) == "own:" end
local Voice, U = require(root.Client.Voice), require(root.Client.UltKit)
local Ult = require(root.Services.UltService) local folder = game:GetService("ReplicatedStorage").Assets.Sounds local snd = Host.snd
local ID1, ID2 = "rbxassetid://4242", "rbxassetid://4343" local LEN = {} for _, r in Book.Lib do LEN[type(r[1]) == "number" and "rbxassetid://" .. string.format("%.0f", r[1]) or "rbxasset://sounds/" .. r[1]] = r[2] end
local len2 = 9 snd.clock = Sim.os.clock snd.length = function(i) return i.SoundId == ID1 and P1.seconds or i.SoundId == ID2 and len2 or LEN[i.SoundId] or string.find(i.SoundId, "116257763989236") and 3.75 or 40 end
local gui = me.PlayerGui local function words() local s = gui:FindFirstChild("Speech") local l = s and s:FindFirstChild("Line", true) return l and l.Text, l end
local function hrp() return me.Character.HumanoidRootPart end local function group(n) local r for _, c in SS:GetChildren() do if c.Name == n then r = c end end return r end -- the newest: this test starts the sound three times
local x = { mine = true, center = hrp().Position }
local function from2() local r = {} for _, e in snd.log do if e.id == ID2 then table.insert(r, e) end end return r end
-- before it is here
snd.log = {} Voice.Say(x, 0.3, "black3") Sim.run(0.5) check("without the file: the words come, no sound", words() == "Black... Hour." and #from2() == 0) Sim.run(2.5) check("the words go again", words() == nil)
folder:SetAttribute("File", 4242) folder:SetAttribute("File2", 4343) Sound.Start() Sim.run(3) check("a second file of another length is refused, the first one is used", own() and Book.Fx.vo_black3 == nil and Book.Fx.st_ember ~= nil)
len2 = P2.seconds Sound.Start() Sim.run(3) check("the right one is taken", Book.Fx.vo_black3 ~= nil and Book.Fx.sv_nova_in ~= nil)
local list = {} for k, v in P2.clips do table.insert(list, { k, v[1], v[1] + v[2] }) end table.sort(list, function(a, b) return a[2] < b[2] end) local ok = true for i = 2, #list do if list[i][2] - list[i - 1][3] < 0.15 then ok = false end end
check("its clips keep their distance", ok and list[#list][3] < P2.seconds and P2.seconds < 415, #list .. " clips " .. P2.seconds)
local miss = {} for k in Voice.Lines do if not P2.clips["vo_" .. k] or not P2.lead["vo_" .. k] then table.insert(miss, k) end end for k in P2.clips do if string.sub(k, 1, 3) == "vo_" and not Voice.Lines[string.sub(k, 4)] then table.insert(miss, k) end end check("every line has its sound and every sound its line", #miss == 0, table.concat(miss, " "))
-- everything the scenes of this guardian ask for is in one of the two files
miss = {} for _, name in { "SalvKit", "SalvTech", "SalvUlt", "SalvRise", "OverFx", "SalvMoves" } do local m = root.Client:FindFirstChild(name) local src = m and (Sim.source and Sim.source(m) or m.Source) or "" for n in string.gmatch(src, '"(sv_%a+)"') do if string.find(src, 'ound%([^\n]-"' .. n .. '"') and not P2.clips[n] then miss[n] = true end end end local t = {} for n in miss do table.insert(t, n) end check("every sound of his scenes is his own", #t == 0, table.concat(t, " "))
-- each clip starts where it should and stops before the next
local bad = {} for _, c in list do local name = c[1] if not string.find(name, "_2$") then snd.log = {} if string.sub(name, 1, 3) == "vo_" then Sound.Say(name, 1) else Sound.Play(name, 1, 0.5) end Sim.run(0.05) local e = from2()[1]
	if not e then table.insert(bad, name .. " silent") else local lead = string.sub(name, 1, 3) ~= "vo_" and P2.lead[name] or 0 local a, b = P2.clips[name], P2.clips[name .. "_2"] if math.abs(e.from - a[1] - lead) > 0.02 and not (b and math.abs(e.from - b[1]) < 0.02) then table.insert(bad, name .. " from " .. e.from) end
		local w = 0 while e.i.IsPlaying and w < 8 do Sim.run(1 / 30, nil, 1 / 30) w += 1 / 30 local p = e.i.TimePosition if e.i.IsPlaying and p > a[1] + a[2] + 0.15 and not (b and p <= b[1] + b[2] + 0.15) then table.insert(bad, name .. " runs on") break end end if w >= 8 then table.insert(bad, name .. " never ends") end end end end
check("each clip is heard from its start and ends before the next", #bad == 0, #list .. " " .. table.concat(bad, ", ", 1, math.min(6, #bad)))
-- a line pushes the blows back, and they come back
Sim.run(3) local full = group("SFX").Volume Sound.Say("vo_worlds2", 1, 2) Sim.run(0.4) local low, own = group("SFX").Volume, group("Voice").Volume Sim.run(3.5) check("the blows step back while he speaks", low < full * 0.5 and own >= full and math.abs(group("SFX").Volume - full) < 0.01, string.format("%.2f %.2f %.2f, voice %.2f", full, low, group("SFX").Volume, own))
-- the sound slider also moves the voice
req("Setting", "sfx", 0) Sim.run(0.5) check("sound off: his voice too", group("Voice").Volume == 0 and group("SFX").Volume == 0, group("Voice").Volume) req("Setting", "sfx", 1) Sim.run(0.5)
-- the two ultimates and Time Over say their lines in order, each once
reset() adm("dummies") adm("try", "salvation") adm("stage", "3") Sim.run(1) local ORDER = { { "Black Hour", { "vo_black1", "vo_black3", "vo_black4" } }, { "Time Over", { "vo_over" } }, { "Two Worlds", { "vo_worlds1", "vo_worlds2", "vo_worlds3", "vo_worlds4" } } }
local said = {} local say = Sound.Say Sound.Say = function(n, ...) table.insert(said, { n, Sim.os.clock() }) return say(n, ...) end
local function run(i, key, meter, secs) said = {} Ult.Set(me, meter) Sim.run(0.3) Sim.key(key) Sim.key(key, true) local seen = {} for _ = 1, secs * 10 do Sim.run(0.1) local w = words() if w and seen[#seen] ~= w then table.insert(seen, w) end end local got = {} for _, s in said do table.insert(got, s[1]) end local gap = 9 for j = 2, #said do gap = math.min(gap, said[j][2] - said[j - 1][2]) end
	check(ORDER[i][1] .. ": its lines in order, once, with their words", table.concat(got, " ") == table.concat(ORDER[i][2], " ") and #seen == (ORDER[i][1] == "Time Over" and 0 or #ORDER[i][2]) and gap > 0.6, table.concat(got, " ") .. " | " .. table.concat(seen, " / ")) end
run(1, "R", 50, 8) run(2, "X", 100, 3) run(3, "R", 60, 11)
-- somebody else's: the voice from far away, no words on my screen
said = {} snd.log = {} Voice.Say({ mine = false, center = workspace.CurrentCamera.CFrame.Position + Vector3.new(60, 0, 0) }, 0.6, "worlds3") Voice.Say({ mine = false, center = workspace.CurrentCamera.CFrame.Position + Vector3.new(900, 0, 0) }, 0.6, "over") Sim.run(1) check("another player's: heard near, not far, never written on my screen", #said == 1 and said[1][1] == "vo_worlds3" and words() == nil, #said)
for k in pairs(Sim.warns) do if string.find(k, "is another one", 1, true) then Sim.warns[k] = nil end end
finish("soundvo")
