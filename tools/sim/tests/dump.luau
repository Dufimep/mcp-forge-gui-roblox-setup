local function rawFace(o)
	local ok, f = pcall(function() return o.FontFace end)
	if ok and typeof(f) == "Font" and string.find(f.Family, "12187365364") then
		return "Inter" .. f.Weight.Name .. (f.Style == Enum.FontStyle.Italic and "Italic" or "")
	elseif ok and typeof(f) == "Font" and string.find(f.Family, "Titillium") then
		return "TitilliumWeb" .. f.Weight.Name
	elseif ok and typeof(f) == "Font" and string.find(f.Family, "GrenzeGotisch") then
		return "GrenzeGotisch" .. f.Weight.Name
	elseif ok and typeof(f) == "Font" and string.find(f.Family, "Nunito") then
		return "Nunito" .. f.Weight.Name
	elseif ok and typeof(f) == "Font" and string.find(f.Family, "Merriweather") then
		return "Merriweather" .. f.Weight.Name
	end
	return o.Font.Name
end
-- the interface as a table: gui.luau and vfx.luau draw it with view/gui.js
local root = game:GetService("ServerStorage").SimRun
local Icons = require(root.Shared.Icons) local icon = {} for k, v in pairs(Icons) do if type(v) == "string" then icon[v] = k end end
local function c3(c) return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) } end
local function u(d) return { d.X.Scale, d.X.Offset, d.Y.Scale, d.Y.Offset } end
local function r3(x) return math.floor(x * 1000 + 0.5) / 1000 end
local function cf(c) local q = {} for _, v in { c:GetComponents() } do table.insert(q, r3(v)) end return q end
-- what a viewport shows, for view/fx.html (VPS=1 draws it)
local function scene(v)
	local out = {} local ok, cam = pcall(function() return v.CurrentCamera end) if not ok or not cam then cam = v:FindFirstChildOfClass("Camera") end
	if not cam then return nil end
	for _, p in v:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.985 then
			local h = p.ClassName == "MeshPart" and "Mesh:" .. string.match(p.MeshId, "[%w]+$") or p.ClassName == "Part" and p.Shape.Name or "Block"
			table.insert(out, { s = { r3(p.Size.X), r3(p.Size.Y), r3(p.Size.Z) }, c = cf(p.CFrame), k = { r3(p.Color.R), r3(p.Color.G), r3(p.Color.B) }, m = p.Material.Name, t = r3(p.Transparency), h = h })
		end
	end
	return #out > 0 and { parts = out, cam = cf(cam.CFrame), fov = cam.FieldOfView } or nil
end
local function dump(o)
	local n = { cls = o.ClassName, name = o.Name, kids = {} }
	if o:IsA("GuiObject") then
		if not o.Visible then return nil end
		n.size, n.pos, n.anc, n.z, n.order, n.rot, n.clip = u(o.Size), u(o.Position), { o.AnchorPoint.X, o.AnchorPoint.Y }, o.ZIndex, o.LayoutOrder, o.Rotation, o.ClipsDescendants
		n.bg, n.bt, n.auto = c3(o.BackgroundColor3), o.BackgroundTransparency, o.AutomaticSize.Name
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			n.text, n.ts, n.scaled, n.tc, n.tt, n.ax, n.ay, n.wrap, n.font = o.Text, o.TextSize, o.TextScaled, c3(o.TextColor3), o.TextTransparency, o.TextXAlignment.Name, o.TextYAlignment.Name, o.TextWrapped, (function() local f = rawFace(o) return f end)()
			if o:IsA("TextBox") and o.Text == "" then n.text = o.PlaceholderText end n.rich = o.RichText
		end
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then n.img, n.it, n.ic = icon[o.Image] or (o.Image ~= "" and "?" or ""), o.ImageTransparency, c3(o.ImageColor3) n.src, n.st, n.ir = string.match(o.Image, "%d+$"), o.ScaleType.Name, { o.ImageRectOffset.X, o.ImageRectOffset.Y, o.ImageRectSize.X, o.ImageRectSize.Y } if n.st == "Slice" then local c = o.SliceCenter n.sl, n.sk = { c.Min.X, c.Min.Y, c.Max.X, c.Max.Y }, o.SliceScale end end
		if o:IsA("ViewportFrame") then n.vp, n.vt = scene(o), o.ImageTransparency if n.vp and o.Ambient == Color3.new(1, 1, 1) then n.vp.flat = c3(o.ImageColor3) end end
		if o:IsA("ScrollingFrame") then n.canvas = u(o.CanvasSize) end
	elseif o:IsA("UIListLayout") then n.dir, n.pad, n.ha, n.va, n.so, n.wraps = o.FillDirection.Name, { o.Padding.Scale, o.Padding.Offset }, o.HorizontalAlignment.Name, o.VerticalAlignment.Name, o.SortOrder.Name, false
	elseif o:IsA("UIGridLayout") then n.cell, n.cpad, n.ha, n.va, n.max = u(o.CellSize), u(o.CellPadding), o.HorizontalAlignment.Name, o.VerticalAlignment.Name, o.FillDirectionMaxCells
	elseif o:IsA("UIPadding") then n.p = { o.PaddingLeft.Offset, o.PaddingTop.Offset, o.PaddingRight.Offset, o.PaddingBottom.Offset }
	elseif o:IsA("UICorner") then n.r = { o.CornerRadius.Scale, o.CornerRadius.Offset }
	elseif o:IsA("UIStroke") then n.c, n.t, n.tr, n.ctx = c3(o.Color), o.Thickness, o.Transparency, o.ApplyStrokeMode.Name == "Contextual"
		if not o.Enabled then return nil end
	elseif o:IsA("UIGradient") then local k = o.Color.Keypoints local tk = o.Transparency.Keypoints n.a, n.b, n.rot, n.ta, n.tb = c3(k[1].Value), c3(k[#k].Value), o.Rotation, tk[1].Value, tk[#tk].Value n.off = { o.Offset.X, o.Offset.Y } n.ck, n.tk = {}, {} for _, x in ipairs(k) do table.insert(n.ck, { x.Time, c3(x.Value) }) end for _, x in ipairs(tk) do table.insert(n.tk, { x.Time, x.Value }) end
	elseif o:IsA("UIScale") then n.s = o.Scale
	elseif o:IsA("UITextSizeConstraint") then n.mx = o.MaxTextSize
	elseif o:IsA("ScreenGui") then if not o.Enabled then return nil end n.disp = o.DisplayOrder
	else return nil end
	for _, c in ipairs(o:GetChildren()) do local d = dump(c) if d then table.insert(n.kids, d) end end
	return n
end
return dump
