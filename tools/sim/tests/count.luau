-- how many pieces the world has: count
local by, total, tris = {}, 0, 0
for _, d in ipairs(workspace:GetDescendants()) do
	total += 1
	local m = d:IsA("BasePart") and d:FindFirstAncestorOfClass("Model")
	if m then by[m.Name] = (by[m.Name] or 0) + 1 end
end
local list = {} for n, c in pairs(by) do table.insert(list, { n, c }) end
table.sort(list, function(a, b) return a[2] > b[2] end)
print("COUNT total " .. total)
for i = 1, 14 do if list[i] then print("COUNT " .. list[i][1] .. " " .. list[i][2]) end end
check("counted", total > 0)
