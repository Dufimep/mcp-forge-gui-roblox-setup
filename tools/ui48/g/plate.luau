local PLAIN = { [C.grey] = true, [C.soft] = true }
local function plate(o)
	o.BackgroundTransparency = 1
	local hold = K.cut(o, "card", UDim2.new(1, 14, 1, 16), UDim2.new(0.5, 0, 0.5, 2), MID, WHITE, 1, 0)
	local lip = K.cut(o, "card", UDim2.new(1, 4, 1, 6), UDim2.new(0.5, 0, 0.5, 3), MID, C.ink, 0.1, 0)
	local face = K.cut(o, "card", UDim2.new(1, 0, 1, -2), UDim2.fromScale(0.5, 0.5), MID, nil, 0, 0)
	local st = K.stroke(o, WHITE, 2.5)
	st.Transparency = 1
	local g = new("UIGradient", { Rotation = 65, Parent = face })
	local api = { frame = o, stroke = st, face = face, lip = lip }
	function api.set(c, dim)
		local a, b = rgb(188, 214, 255), rgb(112, 134, 226)
		local h, s, v = c:ToHSV()
		if s > 0.2 and not PLAIN[c] then
			a, b = Color3.fromHSV(h, s * 0.62, math.min(1, v * 1.12)), Color3.fromHSV((h + 0.03) % 1, math.min(1, s * 1.1), v * 0.74)
		end
		if dim then
			a, b = a:Lerp(rgb(98, 82, 152), 0.7), b:Lerp(rgb(84, 68, 140), 0.7)
		end
		g.Color = ColorSequence.new(a, b)
		return api
	end
	function api.pick(v)
		if (v == true) ~= (api.on == true) then
			api.on = v == true
			hold.ImageTransparency = api.on and 0 or 1
			K.tween(o, 0.3, { Rotation = api.on and -4 or 0 }, Enum.EasingStyle.Back)
			if api.on then
				K.shine(o, 0.05)
			end
		end
		return api
	end
	return api
end
