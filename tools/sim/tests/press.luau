-- every press is heard once, and as what it does: the menu, a page, a tab, a guardian, a thing in the bag, the X
local Sound, Menus = require(root.Client.Sound), require(root.Client.Menus)
local d = Data.Get(me) d.tutorial, d.goal, d.guide.paid, d.bestStage, d.coins = 8, 8, 8, 20, 5e5 d.mats = d.mats or {} require(root.Services.SyncService).MarkDirty(me) Sim.run(2)
local said, play = {}, Sound.Play
Sound.Play = function(n, ...) if Sound.pressed == nil or ({ click = 1, open = 1, page = 1, tab = 1, card = 1, guard = 1, shut = 1 })[n] then table.insert(said, n) end return play(n, ...) end
local function press(b, want, what)
	table.clear(said) if b then Sim.click(b) end Sim.run(0.9)
	check(what .. " sounds as " .. want, b ~= nil and #said == 1 and said[1] == want, b and table.concat(said, " ") or "no button")
end
local gui = me.PlayerGui
press(gui:FindFirstChild("Menu", true), "open", "the menu")
press(Menus.current.body:FindFirstChild("Quests", true), "page", "a page")
press(Menus.current.frame:FindFirstChild("Close", true), "shut", "the X")
Menus.Open("Season") Sim.run(0.6) press(Menus.current.body.Tabs:FindFirstChild("News"), "tab", "a tab") Menus.Close() Sim.run(0.5)
Menus.Open("Guardians") Sim.run(0.8) local face for _, b in ipairs(Menus.current.body:GetDescendants()) do if b:IsA("ScrollingFrame") then for _, c in ipairs(b:GetChildren()) do if c:IsA("TextButton") then face = face or c end end break end end
press(face, "guard", "a guardian") Menus.Close() Sim.run(0.5)
Menus.Open("Forge", "bag") Sim.run(0.8) local thing for _, b in ipairs(Menus.current.body:GetDescendants()) do if b:IsA("TextButton") and b:GetAttribute("Card") then thing = b break end end
press(thing, "card", "a thing") Menus.Close() Sim.run(0.5)
finish("press")
