	local spot = K.art(b, "blot1", UDim2.fromScale(0.92, tall and 0.66 or 0.82), UDim2.fromScale(0.5, tall and 0.37 or 0.45), MID, WHITE, 0.7, 0)
	spot.Rotation = b.LayoutOrder * 47 % 360
	if tall then
		K.wear(K.art(b, "row", UDim2.new(1.06, 0, 0, 44), UDim2.new(0.5, 0, 1, 2), Vector2.new(0.5, 1), nil, 0.05), "ImageColor3", "ink")
	else
		K.cut(b, "pill", UDim2.new(0.8, 0, 0, 25), UDim2.new(0.5, 0, 1, 1), Vector2.new(0.5, 1), C.ivory)
	end
	local name = K.label(b, "", 15, tall and UDim2.new(0, 3, 1, -41) or UDim2.fromOffset(4, 2), tall and UDim2.new(1, -6, 0, 40) or UDim2.new(1, -8, 0, 20), nil, nil, 1.5)
	if not tall then
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	end
	local n = K.label(b, "", 17, tall and UDim2.new(0, 4, 0, 3) or UDim2.new(0, 4, 1, -22), UDim2.new(1, -9, 0, 20), tall and C.ivory or C.slate, tall and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center, tall and 1.5 or 0)
	n.TextWrapped = false
