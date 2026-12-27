-- does each form fit its preview? prints the share of the frame (1 = to the edge) that body and regalia fill
local FV = require(root.Client.FormView) local gui = Instance.new("ScreenGui") gui.Parent = me.PlayerGui
local v = FV.New(gui, { Size = UDim2.fromOffset(300, 240) }, {})
local by local function at(p, k) local w = by[p] return w and w.Part0 and (k or 0) < 12 and at(w.Part0, (k or 0) + 1) * w.C0 * w.C1:Inverse() or p.CFrame end
local function full(p) local m = p:FindFirstChildOfClass('SpecialMesh') if m and m.MeshType == Enum.MeshType.FileMesh then return m.Scale * Vector3.new(2.01, 0.75, 2.01) end return p.Size end
for _, g in ipairs(C.Guardians) do local row = {}
	for s = 1, 5 do v.set(g.id, s) Sim.run(0.5) local mx, my = 0, 0 by = {} for _, w in ipairs(v.world:GetDescendants()) do if w:IsA('Weld') or w:IsA('Motor6D') then by[w.Part1] = w end end
		local t = math.tan(math.rad(v.cam.FieldOfView / 2))
		for _, p in ipairs(v.world:GetDescendants()) do if p:IsA("BasePart") and p.Transparency < 0.9 and at(p).Position.Y > -500 then local h, here = full(p) / 2, at(p)
			for _, c in ipairs({ Vector3.new(h.X, h.Y, h.Z), Vector3.new(-h.X, h.Y, h.Z), Vector3.new(h.X, -h.Y, h.Z), Vector3.new(h.X, h.Y, -h.Z), Vector3.new(-h.X, -h.Y, h.Z), Vector3.new(-h.X, h.Y, -h.Z), Vector3.new(h.X, -h.Y, -h.Z), Vector3.new(-h.X, -h.Y, -h.Z) }) do local q = v.cam.CFrame:PointToObjectSpace((here * CFrame.new(c)).Position) if q.Z < -1 then mx = math.max(mx, math.abs(q.X) / -q.Z / t) my = math.max(my, math.abs(q.Y) / -q.Z / t) end end end end
		table.insert(row, string.format("%.2f/%.2f", mx, my))
	end
	say(g.id, table.concat(row, "  "))
end
finish("fit")
