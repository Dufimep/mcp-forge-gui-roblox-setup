-- StarterPlayer.StarterPlayerScripts.Client.Menus6 (ModuleScript)
-- The store, and what the Spirit Gate and the realms tell the player.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Gate = require(ReplicatedStorage.Shared.Gate)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Menus = require(script.Parent.Menus)
local Menus2 = require(script.Parent.Menus2)
local Menus5 = require(script.Parent.Menus5)
local Menus7 = require(script.Parent.Menus7)
local Wish = require(script.Parent.Wish)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local LEFT = Enum.TextXAlignment.Left

local ROBUX = utf8.char(0xE002)
local mine = {} -- [product id] = what it costs the one who plays here: with prices by country the server cannot know
local Assets = ReplicatedStorage:WaitForChild("Assets")
local me = Players.LocalPlayer

local Menus6 = {}

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end
-- The store -----------------------------------------------------------------------------------------------------------------
local function buildStore()
	local w = Menus.Window("Store", "Store", "Gifts", rgb(226, 70, 130), UDim2.fromOffset(900, 590))
	local s = Menus.Scroll(w.body, u2(1, 0, 1, -30))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(410, 126), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = s })
	local empty = K.label(w.body, "", 20, u2(0, 20, 0, 60), u2(1, -40, 1, -120), C.soft, nil, 2)
	local foot = K.label(w.body, "", 15, u2(0, 4, 1, -26), u2(1, -8, 0, 24), C.soft, nil, 1.5)
	local cards = {}
	for i, p in ipairs(Gate.Products) do
		local f = new("Frame", { Name = p.key, BackgroundColor3 = p.c:Lerp(C.deep, 0.62), LayoutOrder = i, Visible = false, Parent = s })
		K.corner(f, 18)
		K.stroke(f, p.c, 3)
		K.gradient(f, WHITE, rgb(160, 160, 196))
		local vp
		if p.contract then
			vp = K.viewport(f, nil, UDim2.fromOffset(100, 108), u2(0, 4, 0.5, 0), Vector2.new(0, 0.5), { side = 0.35 })
		else
			Menus7.Art(f, p.icon, 84, u2(0, 12, 0.5, 0), Vector2.new(0, 0.5))
		end
		local t = K.label(f, p.name, 21, u2(0, 108, 0, 6), u2(1, -116, 0, 28), p.c:Lerp(WHITE, 0.45), LEFT, 2.5)
		local x = K.label(f, p.text or "", 16, u2(0, 108, 0, 33), u2(1, -116, 0, 38), C.ivory, LEFT, 1.5)
		local b = K.button({ Parent = f, Size = UDim2.fromOffset(p.random and 150 or 180, 40), Position = u2(1, -10, 1, -8), AnchorPoint = Vector2.new(1, 1), Color = C.green, Text = "", TextSize = 22, OnClick = function()
			State.Request("BuyRobux", p.key)
		end })
		b.frame.Name = "Buy"
		if p.random then
			K.button({ Parent = f, Size = UDim2.fromOffset(118, 40), Position = u2(1, -170, 1, -8), AnchorPoint = Vector2.new(1, 1), Color = C.blue, Text = "Chances", TextSize = 18, OnClick = function()
				Menus.Open("Banner")
				local pick = Menus.windows.Banner
				pick.body.Odds.Visible = true
				pick.refresh(State.data)
			end })
		end
		cards[p.key] = { f = f, b = b, vp = vp, t = t, x = x }
	end
	function w.refresh(d)
		local any = false
		local on = {}
		for _, o in ipairs(State.store) do
			on[o.key] = o
			any = true
			if mine[o.id] == nil then
				mine[o.id] = false
				task.spawn(function()
					local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, o.id, Enum.InfoType.Product)
					mine[o.id] = ok and info and info.PriceInRobux or false
				end)
			end
		end
		local limited, ends = Gate.LimitedNow(State.Now())
		for _, p in ipairs(Gate.Products) do
			local c, o = cards[p.key], on[p.key]
			c.f.Visible = o ~= nil
			if o then
				c.b.set(o.owned and "YOURS" or (mine[o.id] or o.price) and ROBUX .. " " .. (mine[o.id] or o.price) or "BUY", o.owned and C.grey or C.green)
				if p.pearls and p.double then
					c.x.Text = o.double and "First time: " .. Format.num(p.pearls * 2) .. " Pearls for the same price!" or "Draws, jewels, potions, perks: the Pearl Shop has it all"
				elseif p.blessing then
					local left = d.blessing.till - State.Now()
					c.x.Text = left > 0 and "Shines for another " .. Menus5.Left(left) .. ". Buy it again and the days add up" or p.text
				elseif p.contract then
					local id = p.contract == "LIMITED" and limited or p.contract
					local g = Config.Guardians[Config.GuardianIndex[id]]
					if c.shown ~= id then
						c.shown = id
						c.vp.set(Assets.Guardians:FindFirstChild(id))
					end
					c.t.Text = g.name
					c.x.Text = (Formulas.ownsGuardian(d, id) and "One more star for it" or "Yours at once, without a draw") .. (p.contract == "LIMITED" and ". Leaves in " .. Menus5.Left(ends - State.Now()) or "")
				end
			end
		end
		empty.Visible = not any
		empty.Text = "Nothing is on sale right now.\nEverything in the game can be earned by playing."
		if me:GetAttribute("Admin") then
			-- only the owner sees what is still missing
			local miss = {}
			for _, p in ipairs(Gate.Products) do
				if not on[p.key] and not (p.random and State.restricted) then
					table.insert(miss, p.name)
				end
			end
			if not any then
				empty.Text = "Only you see this: make developer products with exactly these names in the Creator Hub and they appear here.\n\n" .. table.concat(miss, ",  ")
			end
			foot.Text = any and #miss > 0 and "Only you see this: not on sale yet: " .. table.concat(miss, ", ") or ""
		else
			foot.Text = any and "Everything that makes you stronger can also be earned by playing." or ""
		end
		foot.TextWrapped = false
		foot.TextTruncate = Enum.TextTruncate.AtEnd
	end
	w.live = true
end

function Menus6.Start()
	Menus7.Start()
	buildStore()
	State.On("Fx:GateDraw", function(bannerId, results)
		local page = Menus.current and Menus.current.name == "Banner"
		Menus2.Enqueue(function()
			Wish.Play(bannerId, results, Menus2.Layer())
			local r = results[1]
			if r and r.gift and r.kind == "guardian" and Config.Form(r.id, 1).beside then
				State.Emit("Evolve", r.id, 1) -- he has a film for the first time you meet him
			end
			if page and not Menus.current then
				Menus.Open("Banner", bannerId) -- back to where the draw was made
			end
		end)
	end)
	State.On("Fx:Bought", function(key)
		local p = Gate.ProductByKey[key]
		Sound.Play("unlock", 1.05)
		Hud.Announce("THANK YOU!", p.name .. " is yours", p.c, 2.6, true)
	end)
	State.On("Fx:RealmMark", function(zone, pearls)
		task.wait(3.2) -- after the island's own words
		local z = Config.Zones[zone]
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			Fx.Column(hrp, z.c, WHITE, true)
		end
		Sound.Play("rebirth", 1.1, 0.6)
		Hud.Announce("REALM MARK " .. zone, "All Chi x" .. Config.RealmMark .. " for good,  +" .. pearls .. " Moon Pearls", z.c:Lerp(WHITE, 0.2), 4, true)
	end)
	-- Roblox sends idle players home after twenty minutes; whoever rests in the garden asks to be brought straight back.
	me.Idled:Connect(function(seconds)
		if seconds > 1000 and me:GetAttribute("Resting") then
			pcall(State.Request, "RestAgain")
		end
	end)
end

return Menus6
