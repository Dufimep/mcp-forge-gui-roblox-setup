-- the picture in the Awaken window: every guardian in every form plays its last strike and stays inside the frame. args: first, last
local FV = require(root.Client.FormView) local g = Instance.new("ScreenGui") g.Name = "PicTest" g.Parent = me.PlayerGui
local a, b, worst, bad, T = tonumber(SimArgs[2] or "1"), tonumber(SimArgs[3] or "30"), 0, {}, math.tan(math.rad(16))
for i = a, b do local def = C.Guardians[i] if not def then break end
	local v = FV.New(g, { Size = UDim2.fromOffset(300, 300) }, { shown = function() return false end })
	for form = 1, 5 do
		v.set(def.id, form) for _ = 1, 20 do v.step(1 / 30) end
		local model, parts = v.world:FindFirstChildWhichIsA("Model", true), {} for _, p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") and p.Transparency < 1 then table.insert(parts, p) end end
		local function mid() local m = Vector3.zero for _, p in ipairs(parts) do m += p.Position end local o = v.cam.CFrame:PointToObjectSpace(m / #parts) return o.X / -o.Z / T, o.Y / -o.Z / T end
		local x0, y0 = mid() local top = 0 v.strike()
		for _ = 1, 75 do v.step(1 / 30) local x, y = mid() top = math.max(top, math.abs(y), math.abs(x)) end
		worst = math.max(worst, top) if top > 0.62 then table.insert(bad, string.format("%s %d: %.2f (rest %.2f)", def.id, form, top, y0)) end
	end
	v.kill()
end
check("the middle of the figure never leaves the frame", #bad == 0, string.format("worst %.2f; ", worst) .. table.concat(bad, "; "))
finish("formpic")
