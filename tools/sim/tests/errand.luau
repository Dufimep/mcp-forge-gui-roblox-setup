-- the lobby leads whoever could do something for the first time: errand <out-dir|-> [touch]. Ore -> smithy -> first sword, jewels, Dust, training
local OUT = SimArgs[2] or "-"
local T, F, Tal = require(root.Shared.Tutorial), require(root.Shared.Forge), require(root.Shared.Talismans)
local Menus, Coach = require(root.Client.Menus), require(root.Client.Coach)
local Sync = require(root.Services.SyncService)
local dump = Host.load("dump")
local gui = me.PlayerGui
local d = Data.Get(me)
local function dirty() Sync.MarkDirty(me) Sim.run(0.4) end
local function wait(f, most) for _ = 1, most * 20 do if f() then return true end Sim.run(0.05) end return f() end
local function word() local b = gui.Coach.Root:FindFirstChild("Bubble") return b.Visible and b.Word.Text or "" end
local function line() local b = gui.Coach.Root:FindFirstChild("Bubble") return b.Visible and b.Line.Text or "" end
local function ring() return gui.Coach.Root.Ring.Visible end
local function card() local g = gui.Hud:FindFirstChild("Claim", true).Parent local s = {} for _, x in ipairs(g:GetDescendants()) do if x:IsA("TextLabel") then table.insert(s, x.Text) end end return table.concat(s, " | ") end
local function where(o) if not o or o:IsA("ScreenGui") then return Vector2.zero, Host.VP, 1 end
	local p, s, k = where(o.Parent) local u = o:FindFirstChildOfClass("UIScale") local own = k * (u and u.Scale or 1)
	local size = Vector2.new(o.Size.X.Scale * s.X + o.Size.X.Offset * k, o.Size.Y.Scale * s.Y + o.Size.Y.Offset * k) if u then size *= u.Scale end
	if o.Name == "Root" then return Vector2.zero, Vector2.new(Host.VP.X, Host.VP.Y), own end
	return p + Vector2.new(o.Position.X.Scale * s.X + o.Position.X.Offset * k, o.Position.Y.Scale * s.Y + o.Position.Y.Offset * k) - size * o.AnchorPoint, size, own end
local function real(o) if o then local p, s = where(o) local h = Host.side(o) h.absPos, h.absSize = p, s end end -- (no layout here)
local function snap(name) if Menus.current then real(Menus.current.next and Menus.current.next(State.errand and State.errand.id)) else real(gui.Hud:FindFirstChild("Talismans", true)) end Sim.run(0.05) if OUT == "-" then return end local g = {} for _, s in ipairs(gui:GetChildren()) do if s:IsA("ScreenGui") and s.Name ~= "TouchGui" then local x = dump(s) if x then table.insert(g, x) end end end Host.write(OUT .. "/" .. name .. ".json", { w = Host.VP.X, h = Host.VP.Y, touch = table.find(SimArgs, "touch") ~= nil, clear = true, guis = g }) end
local crafted = 0 State.On("Toast", function(t) say("toast", t) end) State.On("Fx:Toast", function(t) say("toast", t) end)
Sim.remotes.Fx.OnClientEvent:Connect(function(k) if k == "Crafted" then crafted += 1 end end)
workspace:SetAttribute("NoIntro", nil)
d.tutorial, d.goal, d.bestStage, d.coins, d.guide.film, d.guide.isle = 8, 8, 2, 40, true, true
d.gear.own, d.gear.weapon, d.gear.crown, d.stats.crafted, d.mats, d.talismans, d.worn, d.upgrades, d.dust = {}, "", "", 0, {}, {}, {}, {}, 0
dirty() Sim.run(4)
check("nothing to do: the usual goal", State.errand == nil and not card():find("NEW FOR YOU"), card())
-- 1. ore ---------------------------------------------------------------------------------------------------------------
d.mats.o1 = 7 dirty() Sim.run(1) check("seven ores are not enough", State.errand == nil)
d.mats.o1, d.mats.o2 = 6, 4 dirty() Sim.run(1) check("no Coins, no errand", State.errand == nil)
say("mix", T.FirstMix(d)[1][1], T.FirstMix(d)[1][2]) d.coins = 260 dirty() check("ten ores: to the Forging Place", wait(function() return State.errand and State.errand.id == "forge" end, 3)) check("the card says so", card():find("Forge your first sword") ~= nil, card())
check("the guardian says it", wait(function() return word() == "YOUR ORE CAN BE A SWORD" end, 6), word()) say(line()) snap("ore1")
Sim.run(12) check("the bubble goes, the card stays", word() == "" and State.errand ~= nil) check("no ring in the lobby: the light leads", not ring())
Sim.click(gui.Hud:FindFirstChild("Claim", true)) Sim.run(0.5) check("a tap on the card says it again", word() == "YOUR ORE CAN BE A SWORD")
-- a fight in between: quiet there
me:SetAttribute("InTitan", true) Sim.run(1) check("quiet in a fight", State.errand == nil) me:SetAttribute("InTitan", nil) Sim.run(1) check("back again", State.errand and State.errand.id == "forge")
Menus.Open("Forge", "forge", true) Sim.run(1.2) check("the desk is open", gui.ForgeDesk.Enabled) check("the ring is on an ore, over the desk", ring() and gui.Coach.DisplayOrder > gui.ForgeDesk.DisplayOrder, gui.Coach.DisplayOrder) check("no bubble over it", word() == "") snap("ore2")
local w = Menus.windows.Forge local n = 0
while w.next() and w.next().Name ~= "Fire" and n < 14 do n += 1 local b = w.next() say("tap", b.Name) Sim.click(b) Sim.run(0.35) if n == 1 then snap("ore3") end end
check("the ring leads to the fire", w.next() and w.next().Name == "Fire", n) Sim.run(0.3) check("ring", ring()) snap("ore4") Sim.click(w.next()) Sim.run(0.5)
check("the smithy works", State.forging ~= nil) check("no ring now", not ring())
for _ = 1, 600 do if not State.forging then break end Sim.run(0.1) local s = gui:FindFirstChild("Smithy") if s then for _, b in ipairs(s:GetDescendants()) do if b:IsA("GuiButton") and b.Visible then Sim.click(b) end end end end
check("a sword came out of it", crafted == 1 and d.gear.weapon ~= "", d.gear.weapon) if Menus.current then Menus.Close() end
check("what it was good for", wait(function() return word() == "YOUR FIRST SWORD!" end, 8), word()) say(line()) check("in numbers", line():find("%% damage") ~= nil or line():find("Damage") ~= nil, line()) snap("ore5")
Sim.run(1) check("the ore errand is over", not State.errand or State.errand.id ~= "forge")
Sim.run(12)
-- 2. a first jewel, by the real way: it goes straight on ------------------------------------------------------------------------
require(root.Services.LootService).Give(me, { s = 1, r = 1, p = 2, l = 0, a = { { "strike", 0.5 } }, k = 1 }) dirty()
check("first jewel: look at Status", wait(function() return word() == "THAT IS YOUR FIRST JEWEL" end, 14), word()) Sim.run(0.3) check("the ring is on STATUS", ring()) snap("jewel1")
Sim.click(gui.Hud:FindFirstChild("Talismans", true)) Sim.run(1.5) check("seen is done", d.guide.tips.status == true and (State.errand == nil or State.errand.id ~= "status")) Menus.Close() Sim.run(1)
-- 3. a better one
require(root.Services.LootService).Give(me, { s = 1, r = 3, p = 3, l = 0, a = { { "strike", 0.5 }, { "chi", 0.5 } }, k = 1 }) dirty()
check("a better one waits", wait(function() return word() == "YOU FOUND A BETTER JEWEL" end, 14), word()) Menus.Open("Talismans") Sim.run(0.5) Sim.click(Menus.windows.Talismans.next("better")) Sim.run(0.5) check("ring on Wear best", ring()) snap("jewel2") Sim.click(Menus.windows.Talismans.next("better")) Sim.run(1.2)
check("it is on", d.talismans[d.worn.s1].r == 3) check("done", not (State.errand and State.errand.id == "better")) Menus.Close() check("why", wait(function() return word() == "STRONGER!" end, 5), word()) check("noted", d.guide.tips.better == true) Sim.run(12)
-- 4. Dust
d.dust = Tal.UpgradeCost(d.talismans[d.worn.s1]) dirty() check("Dust", wait(function() return word() == "DUST MAKES JEWELS STRONGER" end, 14), word())
-- to the training isle in the middle of it: the first lesson keeps the word
d.guide.isle = false req("IsleStart") Sim.run(3) check("isle", State.isle) check("the first lesson speaks", word() == "WALK TO THE LIGHT", word()) req("IsleLeave") Sim.run(2) check("home again", not State.isle and State.errand and State.errand.id == "level", State.errand and State.errand.id)
Menus.Open("Talismans") Sim.run(0.5) Sim.click(Menus.windows.Talismans.next("level")) Sim.run(0.5) if Menus.windows.Talismans.next("level").Name:find("Place") then Sim.click(Menus.windows.Talismans.next("level")) Sim.run(0.4) end snap("jewel3") Sim.click(Menus.windows.Talismans.next("level")) Sim.run(1.2) check("one level", d.talismans[d.worn.s1].l == 1, d.dust) Menus.Close() check("why ", wait(function() return word() == "ONE LEVEL MORE!" end, 5), word()) Sim.run(12)
-- 5. training
d.coins = 400 dirty() check("train", wait(function() return word() == "TRAIN YOURSELF, TOO" end, 14), word()) snap("hero1") Menus.Open("Awaken") Sim.run(0.5) Sim.click(Menus.windows.Awaken.next()) Sim.run(0.5) check("ring on the upgrade", ring()) snap("hero2") Sim.click(Menus.windows.Awaken.next()) Sim.run(1.2) check("health", (d.upgrades.health or 0) == 1) Menus.Close() check("why  ", wait(function() return word() == "TOUGHER!" end, 5), word()) Sim.run(12)
check("all done: the usual goal", State.errand == nil and not card():find("NEW FOR YOU"), card())
-- the page of items
Menus.Open("Guide") Sim.run(0.5) snap("guide") Sim.click(Menus.current.frame:FindFirstChild("Items", true)) Sim.run(0.4) snap("items") local goes = {}
for _, t in ipairs({ "Ores", "Weapons", "Crowns", "Jewels", "Dust", "Potions", "Coins", "Moon Pearls" }) do Menus.Open("Guide") if not Menus.current then Menus.Open("Guide") end Sim.run(0.3) Sim.click(Menus.current.frame:FindFirstChild("Items", true)) Sim.run(0.2) Sim.click(Menus.windows.Guide.frame:FindFirstChild(t, true)) Sim.run(0.5) table.insert(goes, t .. ">" .. (Menus.current and Menus.current.name or "nil")) Menus.Close() Sim.run(0.5) end
say(table.concat(goes, " ")) check("every card leads somewhere", not table.concat(goes, " "):find("nil") and not table.concat(goes, " "):find(">Guide"))
finish("errand")
