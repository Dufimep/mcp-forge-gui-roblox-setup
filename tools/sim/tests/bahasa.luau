-- the Indonesian list: bahasa id-id | bahasa. Every line whole, no source twice, the same {n} on both sides; the table is put up only for id
local B, list, seen = require(root.Shared.Bahasa), nil, {}
list = B.List() local lines = 0 for l in B.Id:gmatch("[^\n]+") do lines += 1 check("line is whole: " .. l:sub(1, 40), l:find(" => ", 1, true) ~= nil) end
local twice, holes = {}, {}
for _, x in ipairs(list) do
	if seen[x[1]] then table.insert(twice, x[1]) end seen[x[1]] = true
	local a, b = {}, {} for k in x[1]:gmatch("{[^}]+}") do a[k] = true end for k in x[2]:gmatch("{[^}]+}") do b[k] = true if not a[k] then table.insert(holes, x[1]) end end for k in pairs(a) do if not b[k] then table.insert(holes, x[1]) end end
end
check("no source twice", #twice == 0, table.concat(twice, " / ")) check("same {n} on both sides", #holes == 0, table.concat(holes, " / ")) check("many", #list > 700, #list)
local t = game:GetService("LocalizationService"):FindFirstChild("Bahasa") local id = table.find(SimArgs, "id-id") ~= nil
check(id and "the table is up" or "no table for others", (t ~= nil) == id) if t then check("full", #t:GetEntries() == #list, #t:GetEntries()) check("from English", t.SourceLocaleId == "en-us") end
finish("bahasa")
