-- ReplicatedStorage.Shared.Format (ModuleScript)
-- Number and time formatting shared by HUD, billboards and server messages.
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg", "Uvg", "Dvg", "Tvg" }

local function trim(s)
	if string.find(s, "%.") then
		s = (string.gsub(s, "0+$", ""))
		s = (string.gsub(s, "%.$", ""))
	end
	return s
end

function Format.num(n)
	n = tonumber(n) or 0
	if n ~= n then
		return "0"
	elseif n == math.huge then
		return "MAX"
	end
	local sign = n < 0 and "-" or ""
	n = math.abs(n)
	if n < 1000 then
		if n == math.floor(n) then
			return sign .. tostring(math.floor(n))
		end
		return sign .. trim(string.format("%.1f", math.floor(n * 10) / 10))
	end
	if n >= 1e72 then
		-- past the last name: 1.23e75
		local e = math.floor(math.log10(n))
		return sign .. string.format("%.2f", n / 10 ^ e) .. "e" .. e
	end
	local i = 1
	while n >= 1000 and i < #SUFFIXES do
		n /= 1000
		i += 1
	end
	local s
	if n >= 100 then
		s = tostring(math.floor(n))
	elseif n >= 10 then
		s = trim(string.format("%.1f", math.floor(n * 10) / 10))
	else
		s = trim(string.format("%.2f", math.floor(n * 100) / 100))
	end
	return sign .. s .. SUFFIXES[i]
end

function Format.mult(n)
	n = tonumber(n) or 1
	if n >= 1000 then
		return "x" .. Format.num(n)
	end
	if n == math.floor(n) then
		return "x" .. tostring(math.floor(n))
	end
	return "x" .. trim(string.format("%.1f", math.floor(n * 10 + 0.5) / 10))
end

function Format.time(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = seconds % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%d:%02d", m, s)
end

return Format
