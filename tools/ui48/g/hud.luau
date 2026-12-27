	local white = Color3.new(1, 1, 1)
	local function u2(a, b, c, d)
		return UDim2.new(a, b, c, d)
	end
	local function naked(f) -- no plate, no edge, no shade
		f.BackgroundTransparency = 1
		for _, o in ipairs(f:GetChildren()) do
			if o:IsA("UIStroke") or o:IsA("UIGradient") then
				o:Destroy()
			end
		end
	end
	local fightRow, admin = root:FindFirstChild("FightRow"), root:FindFirstChild("AdminButton")
	-- what used to stand on the screen lies in here now, out of sight: the badges on it still tell when there is something to do
	local shelf = new("Frame", { Name = "Shelf", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = root })
	for _, f in ipairs({ ui.dockF, ui.utilRow, ui.bag, ui.store, fightRow, admin, ui.coinPill, ui.pearlPill, ui.surgeRow }) do
		f.Parent = shelf
	end
	local function lit(id)
		local d = ui.dock[id] or ui.util[id]
		if d then
			return d.badge.Visible
		end
		local b = fightRow:FindFirstChild(id)
		return b ~= nil and b:FindFirstChild("Badge") ~= nil and b.Badge.Visible
	end
	local function dot(b, pos)
		local f = new("Frame", { Name = "Dot", BackgroundColor3 = Color3.fromRGB(240, 84, 76), Size = UDim2.fromOffset(13, 13), Position = pos, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Visible = false, Parent = b })
		K.round(f)
		return f
	end

	-- THE MENU: a cream sheet on the left, the world goes on beside it -------------------------------------------------------
	local w = Menus.Window("All", "", "Quests", C.blue, UDim2.fromScale(1, 1))
	w.frame.Position = UDim2.fromScale(0.5, 0.5)
	w.head.Visible = false
	for _, o in ipairs(w.frame:GetChildren()) do
		if o.Name == "Back" then
			o.BackgroundColor3, o.BackgroundTransparency = Color3.fromRGB(20, 24, 36), 0.3
			o.UIGradient:Destroy()
		elseif o:IsA("Frame") and o ~= w.body and o ~= w.head then
			o.Visible = false
		end
	end
	w.body.Position, w.body.Size = UDim2.new(), UDim2.fromScale(1, 1)
	local strip = new("Frame", { Name = "Strip", BackgroundColor3 = C.slate, Size = u2(0, 96, 1, 0), Parent = w.body })
	local sheet = new("Frame", { Name = "Sheet", BackgroundColor3 = Color3.fromRGB(240, 234, 222), Size = u2(0, 600, 1, 0), Position = UDim2.fromOffset(96, 0), Parent = w.body })
	local function side(glyph, y, id)
		local b = new("TextButton", { Name = id, Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(72, 64), Position = u2(0.5, 0, y < 0 and 1 or 0, y), AnchorPoint = Vector2.new(0.5, 0), Parent = strip })
		K.glyph(b, glyph, 38, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), C.ivory)
		K.press(b, function()
			if id == "Close" then
				Menus.Close()
			else
				State.Emit("OpenMenu", id)
			end
		end)
		return b
	end
	side("x", 76, "Close")
	side("gear-six", 176, "Settings")
	side("ticket", 256, "Codes")
	local crown = side("crown", 336, "Admin")
	-- who plays: a card in the colour of the guardian
	local card = new("Frame", { BackgroundColor3 = white, Size = UDim2.fromOffset(560, 138), Position = UDim2.fromOffset(20, 22), ClipsDescendants = true, Parent = sheet })
	K.corner(card, 10)
	local wash = new("UIGradient", { Rotation = 20, Parent = card })
	local face = K.viewport(card, nil, UDim2.fromOffset(330, 330), u2(1, -92, 0, -22), Vector2.new(0.5, 0), { side = 0.35, zoom = 1 })
	local who = K.label(card, me.DisplayName, 27, UDim2.fromOffset(22, 18), UDim2.fromOffset(330, 34), nil, Enum.TextXAlignment.Left, 1.5)
	who.TextWrapped = false
	local rank = K.label(card, "", 18, UDim2.fromOffset(22, 54), UDim2.fromOffset(330, 24), C.ivory, Enum.TextXAlignment.Left, 1.5)
	local road = K.bar(card, UDim2.fromOffset(300, 10), UDim2.fromOffset(22, 86), C.gold, nil, 5)
	local roadL = K.label(card, "", 16, UDim2.fromOffset(22, 100), UDim2.fromOffset(330, 22), C.ivory, Enum.TextXAlignment.Left, 1.5)
	local cells = {}
	for i, t in ipairs({
		{ "Guardians", "Guardians", "user", 0 }, { "Awaken", "Awaken", "sun", 0 }, { "Bag", "Bag", "backpack", 1 }, { "Realms", "Islands", "compass", 0 },
		{ "Techniques", "Techniques", "lightning", 2 }, { "Beasts", "Beasts", "paw-print", 2 }, { "Summons", "Summons", "bird", 3 }, { "Forge", "Forging", "hammer", 3 },
		{ "Quests", "Quests", "scroll", 1 }, { "Daily", "Daily", "calendar-check", 1 }, { "Gifts", "Gifts", "gift", 1 }, { "Banner", "Summon", "shooting-star", 3 },
		{ "Talismans", "Status", "chart-bar", 1 }, { "Rebirth", "Rebirth", "arrows-clockwise", 4 }, { "Party", "Party", "users-three", 1 }, { "Store", "Store", "storefront", 3 },
	}) do
		local b = new("TextButton", { Name = t[1], Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(226, 217, 201), BackgroundTransparency = 0.35, Size = UDim2.fromOffset(134, 104), Position = UDim2.fromOffset(20 + (i - 1) % 4 * 142, 174 + (i - 1) // 4 * 112), Parent = sheet })
		K.corner(b, 10)
		local g = K.glyph(b, t[3], 50, u2(0.5, 0, 0, 12), Vector2.new(0.5, 0), C.slate)
		local l = K.label(b, t[2], 18, u2(0, 0, 1, -36), u2(1, 0, 0, 26), C.slate, nil, 0)
		local d = dot(b, u2(1, -14, 0, 14))
		K.press(b, function()
			if t[1] == "Bag" then
				State.Emit("OpenMenu", "Forge", "bag")
			else
				State.Emit("OpenMenu", t[1])
			end
		end)
		cells[t[1]] = { b = b, l = l, g = g, dot = d, from = t[4], name = t[2] }
	end
	local money = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(300, 36), Position = u2(1, -20, 0, 18), AnchorPoint = Vector2.new(1, 0), Parent = w.body })
	w.purse.Parent, w.purse.Position, w.purse.AnchorPoint = money, UDim2.fromScale(1, 0), Vector2.new(1, 0)

	-- THE SCREEN ------------------------------------------------------------------------------------------------------------
	-- the menu, top left; five glyphs, top right
	local home = new("TextButton", { Name = "Menu", Text = "", AutoButtonColor = false, BackgroundColor3 = C.ink, BackgroundTransparency = 0.55, Size = UDim2.fromOffset(60, 60), Position = UDim2.fromOffset(18, 76), Parent = root })
	K.round(home)
	new("UIStroke", { Color = white, Thickness = 2, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = home })
	K.glyph(home, "list", 34, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	K.press(home, function()
		State.Emit("OpenMenu", "All")
	end)
	local tiles = { All = { b = home, dot = dot(home, u2(1, -7, 0, 7)) } }
	for i, t in ipairs({ { "Guardians", "user" }, { "Bag", "backpack" }, { "Quests", "scroll" }, { "Realms", "compass" }, { "Banner", "shooting-star" } }) do
		local b = new("TextButton", { Name = "Tile_" .. t[1], Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(62, 58), Position = u2(1, -14 - (i - 1) * 66, 0, 12), AnchorPoint = Vector2.new(1, 0), Parent = root })
		K.glyph(b, t[2], 42, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), nil, true)
		K.press(b, function()
			if t[1] == "Bag" then
				State.Emit("OpenMenu", "Forge", "bag")
			else
				State.Emit("OpenMenu", t[1])
			end
		end)
		tiles[t[1]] = { b = b, dot = dot(b, u2(1, -9, 0, 9)) }
	end
	-- the quest: words, nothing around them
	naked(ui.goal)
	ui.goal.AnchorPoint, ui.goal.Position, ui.goal.Size = Vector2.zero, UDim2.fromOffset(18, 150), UDim2.fromOffset(300, 66)
	ui.goalIcon.Visible = false
	K.glyph(ui.goal, "diamond", 24, UDim2.fromOffset(2, 3), nil, C.gold, true)
	ui.goalText.Position, ui.goalText.Size = UDim2.fromOffset(34, 1), UDim2.fromOffset(270, 27)
	ui.goalText:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 20
	ui.goalBar.back.BackgroundTransparency, ui.goalBar.back.Position, ui.goalBar.back.Size = 1, UDim2.fromOffset(34, 28), UDim2.fromOffset(270, 20)
	ui.goalBar.fill.Visible = false
	ui.goalBarL.TextXAlignment, ui.goalBarL.TextColor3, ui.goalBarL.TextSize = Enum.TextXAlignment.Left, C.soft, 16
	ui.goalHead.Visible = false
	ui.side.Position = u2(1, -16, 0, 78)
	-- below, in the middle: Chi, health, the level as a hair
	ui.mult.Visible = false
	for _, l in ipairs(ui.bottomF:GetChildren()) do
		if l:IsA("ImageLabel") then
			l.Visible = false -- the star
		end
	end
	ui.ultArt.frame.Visible = false
	ui.bottomF.Size = UDim2.fromOffset(460, 96)
	ui.hpL.TextSize = 16
	ui.xp.back.Size, ui.xp.back.Position = UDim2.fromOffset(330, 5), u2(0.5, 0, 0, 82)
	ui.xp.fill.Parent.Size, ui.xp.fill.Parent.Position = UDim2.fromScale(1, 1), UDim2.new()
	ui.xpL.Visible = false
	ui.lvl.Parent = ui.bottomF
	ui.lvl.Position, ui.lvl.Size, ui.lvl.TextSize, ui.lvl.TextXAlignment = u2(0.5, -318, 0, 57), UDim2.fromOffset(114, 26), 18, Enum.TextXAlignment.Right
	ui.toastMost = 1
	ui.toasts.Position = u2(0.5, 0, 0, 262)
	-- a gift of Chi lies ready: one line beside him, as if it lay on the ground
	local boost = new("TextButton", { Name = "Boost", Text = "", AutoButtonColor = false, BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, Size = UDim2.fromOffset(208, 46), Position = u2(0.5, 150, 0.5, 30), Visible = false, Parent = root })
	K.round(boost)
	K.icon(boost, "Chi", UDim2.fromOffset(34, 34), u2(0, 8, 0.5, 0), Vector2.new(0, 0.5))
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.1), NumberSequenceKeypoint.new(1, 1) }), Parent = boost })
	local boostL = K.label(boost, "", 19, u2(0, 50, 0, 0), u2(1, -60, 1, 0), Color3.fromRGB(196, 240, 120), Enum.TextXAlignment.Left, 1)
	K.press(boost, function()
		for i = #ui.surge, 1, -1 do
			if string.sub(ui.surge[i].b.label.Text, 1, 1) == "+" then
				State.Request("Surge", i)
				return
			end
		end
	end)
	-- the round buttons: smoked glass and a white sign
	local SIGN = { M1 = "sword", V = "shield", C = "person-simple-run", Z = "bird", F = "paw-print" }
	for a, s in pairs(ui.skills) do
		local b = s.button
		naked(b)
		b.BackgroundColor3, b.BackgroundTransparency = C.ink, 0.62
		new("UIStroke", { Color = white, Thickness = 1.5, Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b })
		s.name.Visible = false
		for _, o in ipairs(s.art.frame:GetChildren()) do
			if o:IsA("UIStroke") then
				o:Destroy()
			end
		end
		if SIGN[a] then
			s.art.frame.Visible = false
			K.glyph(b, SIGN[a], math.floor(b.Size.X.Offset * 0.62), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 3
		else
			s.art.plain = true
		end
	end

	-- the menu slides in from the left, its cells one after the other
	w.come2 = function()
		w.back.BackgroundTransparency = 1
		K.tween(w.back, 0.25, { BackgroundTransparency = 0.3 })
		K.enter(strip, -120, 0, 0.3)
		K.enter(sheet, -720, 0, 0.42, 0.03)
		K.enter(money, 0, -80, 0.4, 0.1)
		K.enter(face.frame, 160, 0, 0.6, 0.16)
		K.enter(who, -60, 0, 0.45, 0.16)
		K.enter(rank, -60, 0, 0.45, 0.2)
		road.set(0, true)
		local n = 0
		for _, b in ipairs(sheet:GetChildren()) do
			if b:IsA("TextButton") then
				K.pop(b, 0.36, 0.14 + (n % 4 + n // 4) * 0.035)
				n += 1
			end
		end
		for i, b in ipairs({ strip.Close, strip.Settings, strip.Codes, strip.Admin }) do
			K.pop(b, 0.4, 0.1 + i * 0.05)
		end
	end
	w.go = function()
		K.leave(sheet, -720, 0, 0.18)
		K.leave(strip, -120, 0, 0.2)
		K.leave(money, 0, -80, 0.15)
	end
	-- the pieces of the screen step aside for a window and come back after it
	local pieces = { { home, -110, 0 }, { ui.goal, -340, 0 }, { ui.bottomF, 0, 130 }, { ui.topF, 0, -170 }, { ui.side, 260, 0 }, { boost, 760, 0 } }
	for id, t in pairs(tiles) do
		if id ~= "All" then
			table.insert(pieces, { t.b, 0, -90 })
		end
	end
	for _, s in pairs(ui.skills) do
		table.insert(pieces, { s.button, 440, 60 })
	end
	local out = false
	State.On("Field", function(on)
		if on ~= out then
			return
		end
		out = not on
		ui.hidden, ui.popLayer.Visible = out, on
		for i, p in ipairs(pieces) do
			if on then
				K.back(p[1], 0.42, i % 8 * 0.018)
			else
				K.leave(p[1], p[2], p[3], 0.18)
			end
		end
	end)

	local fight = false
	function HudPhone.Isle(on, status)
		for id, t in pairs(tiles) do
			t.b.Visible = not on or status == true and id == "All"
		end
	end
	local function step()
		local d = State.data
		if not d then
			return
		end
		fight = State.stage ~= nil or me:GetAttribute("InTitan") == true
		local any = false
		for id, c in pairs(cells) do
			local open = d.bestStage >= c.from
			c.dot.Visible = open and lit(id)
			any = any or c.dot.Visible and not tiles[id]
			c.l.Text = open and c.name or "Island " .. c.from
			c.l.TextTransparency, c.g.ImageTransparency = open and 0 or 0.45, open and 0 or 0.7
		end
		if not State.isle then
			for id, t in pairs(tiles) do
				t.b.Visible = id == "All" or not fight
				t.dot.Visible = id == "All" and any or id ~= "All" and lit(id)
			end
		end
		crown.Visible = me:GetAttribute("Admin") == true
		-- the card in the menu
		local def = Config.Guardians[Config.GuardianIndex[d.guardian]]
		if w.frame.Visible and w.who ~= def.id then
			w.who = def.id
			face.set(game:GetService("ReplicatedStorage").Assets.Guardians:FindFirstChild(def.look or def.id))
			wash.Color = ColorSequence.new(def.c2:Lerp(Color3.fromRGB(62, 72, 100), 0.55), def.c1:Lerp(Color3.fromRGB(150, 160, 190), 0.4))
		end
		rank.Text = "Level " .. d.level .. "    " .. def.name
		road.set(w.frame.Visible and d.bestStage / 45 or 0)
		roadL.Text = "Island " .. d.bestStage .. " of 45"
		ui.lvl.Text = "Lv. " .. d.level
		-- the world boss says a word when it is near, not all day
		local s, left = workspace:GetAttribute("TitanState"), (workspace:GetAttribute("TitanEnd") or 0) - workspace:GetServerTimeNow()
		ui.titan.back.Visible = s ~= "countdown" or left < 60
		ui.ult.back.Visible = ui.halves[1].tap.Visible
		local gift = ""
		for i = #ui.surge, 1, -1 do
			if gift == "" and string.sub(ui.surge[i].b.label.Text, 1, 1) == "+" then
				gift = ui.surge[i].b.label.Text .. " Chi"
			end
		end
		local before = boost.Visible
		boost.Visible = gift ~= "" and not fight and not State.isle
		boostL.Text = gift
		if boost.Visible and not before and not out then
			K.enter(boost, 90, 0, 0.4)
		end
	end

