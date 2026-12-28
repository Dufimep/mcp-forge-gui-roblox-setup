-- the library mixes: every name sounds with its layers, late ones come late, all of it ends; music takes turns per place
local SS = game:GetService("SoundService") local Sound = require(root.Client.Sound) local Book = require(root.Shared.Sounds)
local folder = game:GetService("ReplicatedStorage").Assets.Sounds local snd = Host.snd
local LEN, KEY, ID = {}, {}, {} for k, r in Book.Lib do local id = type(r[1]) == "number" and "rbxassetid://" .. string.format("%.0f", r[1]) or "rbxasset://sounds/" .. r[1] LEN[id], KEY[id] = r[2], k ID[k] = id end
snd.clock = Sim.os.clock snd.length = function(i) return LEN[i.SoundId] or 40 end table.clear(Sim.warns) -- that the file at boot was another one is as it should be here
local function playing(g) local l = {} for _, s in ipairs(SS:GetChildren()) do if s:IsA("Sound") and s.IsPlaying and (s.SoundGroup and s.SoundGroup.Name or "") == g then table.insert(l, s) end end return l end
local function count(g) return #playing(g) end
adm("chi", "1000000") adm("noCooldown") Sim.run(2)
local bad = {}
if SimArgs[2] ~= "music" then -- "sound fx" and "sound music": two halves, each within the time of one test
-- every mix, by its name
local longest, n = 0, 0
for name, mix in Book.Fx do
	if not name:find("_[234]$") then
		n += 1 snd.log = {} local t0 = Sim.os.clock() Sound.Play(name, 1, 0.5) local t = 0
		while t < 9 do Sim.run(1 / 30, nil, 1 / 30) t += 1 / 30 if t > 1.6 and count("SFX") + count("SFX_Big") == 0 then break end end
		longest = math.max(longest, t) local world = false for _, e in snd.log do if e.at - t0 > 2.6 then world = true end end -- the lord of the world announced himself meanwhile
		if t >= 9 and not world then local who = {} for _, g in { "SFX", "SFX_Big" } do for _, s in playing(g) do table.insert(who, (KEY[s.SoundId] or s.SoundId) .. "@" .. math.floor(s.TimePosition * 10) / 10) end end table.insert(bad, name .. " never ends: " .. table.concat(who, " ")) end
		local ok = false for k = 1, 4 do local m = Book.Fx[k == 1 and name or name .. "_" .. k] if m and #snd.log >= #m then ok = true end end
		if not ok then table.insert(bad, name .. " " .. #snd.log .. " layers") end
		if not Book.Fx[name .. "_2"] then for _, l in mix do local hit for _, e in snd.log do if e.id == ID[l[1]] and math.abs(e.at - t0 - (l.at or 0)) < 0.09 and math.abs(e.speed / math.clamp(l[2], 0.3, 3) - 1) < 0.045 then hit = true end end if not hit then table.insert(bad, name .. " " .. l[1]) end end end
	end
end
check("every mix: all layers, right time, right pitch, and it ends", #bad == 0, table.concat(bad, ", ")) say(n, "mixes, longest", longest) bad = {}
snd.log = {} Sound.Play("no_such_sound") check("an unknown name is only silence", #snd.log == 0)
-- nothing in a fight tinkles
local ting = {} for name, mix in Book.Fx do if name:find("^st_") or name:find("^fin_") or name:find("^ulti?_") or name:find("^blow_") or name:find("^bs_") or name:find("^touch_") or name:find("^cast_") or ({ hit = 1, hit_2 = 1, hit_3 = 1, crit = 1, parry = 1, shatter = 1, defeat = 1, boss_fall = 1, flash_step = 1, zen_mode = 1 })[name] then
	for _, l in mix do if ({ ding = 1, tings = 1, bell = 1, bellburst = 1, shimmer = 1, spark = 1, heaven = 1, shing = 1, ching = 1 })[l[1]] then table.insert(ting, name .. " " .. l[1]) end end if #mix == 0 then table.insert(ting, name .. " is empty") end end end
check("no bells, chimes or sparkles in any fight sound", #ting == 0, table.concat(ting, ", "))
-- each guardian sounds its own
local function keys() local s = {} for _, e in snd.log do s[KEY[e.id] or e.id] = true end return s end
reset() adm("dummies") Sim.run(1) local seen, twins = {}, {}
for _, g in ipairs(C.Guardians) do
	adm("try", g.id) Sim.run(0.6) snd.log = {} Sim.mouse() Sim.run(0.1) Sim.mouse(true) Sim.run(1.4) local k = keys() local v = C.Form(g.id, me:GetAttribute("GuardianStage")).voice or g.id local want = Book.Fx["st_" .. v][1][1]
	if not k[want] then table.insert(bad, g.id .. " silent") end local sig = {} for _, l in Book.Fx["st_" .. v] do table.insert(sig, l[1] .. l[2]) end local s = table.concat(sig, "+") if v == g.id then if seen[s] then table.insert(twins, g.id) end seen[s] = true end
end
check("fourteen guardians, fourteen strike sounds, heard through the real button", #bad == 0 and #twins == 0, table.concat(bad, ", ") .. table.concat(twins, ",")) bad = {}
-- hits vary, the crowd stays small
local prev, twice, hits = nil, 0, 0 snd.log = {} for _ = 1, 30 do Sound.Play("hit") Sim.run(0.5) end
for _, e in snd.log do if KEY[e.id] == "boom" then hits += 1 local k, far = nil, 9 for _, p in { 2, 2.3, 1.8 } do if math.abs(e.speed - p) < far then k, far = p, math.abs(e.speed - p) end end if k == prev then twice += 1 end prev = k end end check("a hit is never the same take twice running", hits == 30 and twice == 0, hits .. " " .. twice)
for _ = 1, 80 do Sound.Play(({ "ult_boom", "slam", "crit", "zen_mode", "boss", "whirl", "rebirth", "fin_storm", "bs_dragon_Q" })[math.random(9)]) Sim.run(0.05) end
check("voices are capped", count("SFX") + count("SFX_Big") <= 60 and #SS:GetChildren() < 140, count("SFX") + count("SFX_Big") .. " of " .. #SS:GetChildren()) Sim.run(7) check("silence afterwards", count("SFX") + count("SFX_Big") == 0, count("SFX") + count("SFX_Big"))
-- a technique, a beast and an ultimate through the real keys
adm("try", "monk") Sim.run(0.5) adm("tryTech", "E:blaze_orb") Sim.run(0.8) snd.log = {} key("E") Sim.run(2.5) local k = keys() check("a technique: cast, body, impact", k.fire1 and k.fire2 and k.boom)
adm("fillUlt") Sim.run(0.3) snd.log = {} key("R") Sim.run(2) local m = playing("Music")[1] check("music steps back for an ultimate", m and m.Volume < 0.25, m and m.Volume) Sim.run(4) k = keys() check("an ultimate: cast and boom", k.rise and k.boom) Sim.run(2) m = playing("Music")[1] check("  and returns", m and m.Volume > 0.33, m and m.Volume)
end
if SimArgs[2] ~= "fx" then
-- music
local function songs() local l = {} for _, s in playing("Music") do table.insert(l, s.SoundId) end return l end
local function of(id, list) for _, r in list do if r.id == id then return true end end end
Sound.Music("bamboo") Sim.run(4) Sound.Music("hub") Sim.run(4) if #songs() > 1 then Sim.run(3) end local s = songs() check("the hub plays a hub song, with birds under it", #s == 1 and of(s[1], Book.Music.hub) and count("Air") == 1, #s)
local first, gap, most, heard = s[1], 0, 0, {} for _ = 1, 20 * 90 do Sim.run(0.05, nil, 0.05) local l = songs() if #l == 0 then gap += 1 end most = math.max(most, #l) for _, id in l do heard[id] = true end end
local kinds = 0 for _ in heard do kinds += 1 end check("songs take turns without a gap", gap == 0 and kinds == 2 and most == 2, gap .. " gaps, " .. kinds .. " songs, " .. most .. " at once")
for _, z in ipairs({ "bamboo", "ember", "storm", "moon", "celestial", "titan" }) do Sound.Music(z) Sim.run(3) s = songs() if #s ~= 1 or not of(s[1], Book.Music[z]) or count("Air") ~= 1 then table.insert(bad, z .. #s) end end check("every island has its own music and air", #bad == 0, table.concat(bad, ", "))
Sound.Music("ember") Sim.run(3) local State = require(root.Client.State) State.Emit("BossBar", "x", 1, 1) Sim.run(3) s = songs() check("a boss brings its own song", #s == 1 and of(s[1], Book.Music.boss)) State.Emit("BossBar", nil) Sim.run(3) s = songs() check("  and it leaves with the boss", #s == 1 and of(s[1], Book.Music.ember))
-- your own sound wins
local mine = Instance.new("Sound") mine.Name = "coin" mine.SoundId = "rbxassetid://77" mine.Parent = folder snd.log = {} Sound.Play("coin") check("a Sound of your own in Assets.Sounds plays instead", #snd.log == 1 and snd.log[1].id == "rbxassetid://77") mine:Destroy()
req("Setting", "sfx", 0) req("Setting", "music", 0.3) Sim.run(1) check("the sliders reach every group", SS.SFX.Volume == 0 and SS.SFX_Big.Volume == 0 and math.abs(SS.Music.Volume - 0.3) < 0.01, SS.SFX.Volume)
end
finish("sound")
