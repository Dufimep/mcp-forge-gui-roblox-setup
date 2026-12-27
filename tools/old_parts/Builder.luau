-- ServerStorage.Tools.Builder (ModuleScript)
-- Edit-time figure builder: chunky toy models from plain parts with animated joints.
-- Model space: feet at y = 0, front is -Z. Joints are tiny hidden parts; their weld's C0 is what the
-- client animates (weld name "Joint"). A finished model has an anchored Root as PrimaryPart.
-- An imported ForgeGUI model can replace any of these: same name, same folder.
local Builder = {}
local rad = math.rad
local MAT = Enum.Material

local function basePart(size)
	local p = Instance.new("Part")
	p.Size = size
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return p
end

function Builder.new(name)
	local model = Instance.new("Model")
	model.Name = name
	local root = basePart(Vector3.new(0.4, 0.4, 0.4))
	root.Name = "Root"
	root.Transparency = 1
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root
	local b = { model = model, root = root, joints = { Root = { part = root, cf = CFrame.new() } } }

	-- a movable joint at pos (model space), child of another joint
	function b.joint(id, pos, parent)
		local up = b.joints[parent or "Root"]
		local cf = typeof(pos) == "CFrame" and pos or CFrame.new(pos)
		local p = basePart(Vector3.new(0.2, 0.2, 0.2))
		p.Name = id
		p.Transparency = 1
		p.CFrame = cf
		local w = Instance.new("Weld")
		w.Name = "Joint"
		w.Part0, w.Part1 = up.part, p
		w.C0 = up.cf:ToObjectSpace(cf)
		w.Parent = p
		p.Parent = model
		b.joints[id] = { part = p, cf = cf }
		return id
	end

	-- add(joint, shape, size, position|CFrame, color, opts{ rot = {x,y,z}, mat, t })
	-- shapes: block, ball (any ellipsoid), cyl (axis Y), wedge, corner
	function b.add(joint, shape, size, at, color, o)
		o = o or {}
		local p = basePart(size)
		if shape == "ball" then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		elseif shape == "cyl" then
			p.Shape = Enum.PartType.Cylinder
			p.Size = Vector3.new(size.Y, size.X, size.Z)
		elseif shape == "wedge" then
			p.Shape = Enum.PartType.Wedge
		elseif shape == "corner" then
			p.Shape = Enum.PartType.CornerWedge
		end
		local cf = typeof(at) == "CFrame" and at or CFrame.new(at)
		if o.rot then
			cf *= CFrame.fromEulerAnglesYXZ(rad(o.rot[1]), rad(o.rot[2]), rad(o.rot[3]))
		end
		if shape == "cyl" then
			cf *= CFrame.Angles(0, 0, math.pi / 2)
		end
		p.CFrame = cf
		p.Color = color
		p.Material = o.mat or MAT.SmoothPlastic
		p.Transparency = o.t or 0
		p.Name = o.name or "P"
		local j = b.joints[joint]
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = j.part, p
		w.C0 = j.cf:ToObjectSpace(cf)
		w.Parent = p
		p.Parent = model
		return p
	end

	-- the same part on both sides of the body (x mirrored)
	function b.pair(jointR, jointL, shape, size, pos, color, o)
		o = o or {}
		b.add(jointR, shape, size, pos, color, o)
		local m = table.clone(o)
		if o.rot then
			m.rot = { o.rot[1], -o.rot[2], -o.rot[3] }
		end
		b.add(jointL, shape, size, Vector3.new(-pos.X, pos.Y, pos.Z), color, m)
	end

	-- a tapering chain of ellipsoids through points: horns, tails, necks, flames
	function b.chain(joint, points, w0, w1, color, o)
		local n = #points - 1
		for i = 1, n do
			local a, c = points[i], points[i + 1]
			local w = w0 + (w1 - w0) * (i - 0.5) / n
			local len = (c - a).Magnitude
			b.add(joint, "ball", Vector3.new(w, w, len + w * 0.55), CFrame.lookAt((a + c) / 2, c + Vector3.new(0, 0.0001, 0.0001)), typeof(color) == "table" and color[(i - 1) % #color + 1] or color, o)
		end
	end

	-- eyes: glowing ovals with a dark back
	function b.eyes(joint, pos, size, color, o)
		o = o or {}
		b.pair(joint, joint, "ball", Vector3.new(size, size * (o.tall or 1.25), size * 0.5), pos, color, { mat = o.mat or MAT.Neon, rot = o.rot })
		if o.pupil then
			b.pair(joint, joint, "ball", Vector3.new(size * 0.5, size * 0.7, size * 0.4), pos + Vector3.new(0, 0, -size * 0.18), o.pupil)
		end
	end

	-- finish: record the natural height and file it away
	function b.finish(parent, height)
		local _, size = model:GetBoundingBox()
		model:SetAttribute("Height", height or size.Y)
		local old = parent:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		model.Parent = parent
		return model
	end
	return b
end

return Builder
