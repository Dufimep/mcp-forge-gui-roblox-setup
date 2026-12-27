-- StarterPlayer.StarterPlayerScripts.Client.Shapes (ModuleScript)
-- The small solid things effects and ornaments are made of: sculpted crystals, beads, bars, coins and stone chips,
-- one stud across and pulled to size. (A plain part stands in if a mesh is missing.)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shapes = {}
local sources = {}

-- spike (tip up) | bead | bar | coin (axis X) | chip1 | chip2 | facet (a cut crystal ball)
function Shapes.New(kind)
	local src = sources[kind]
	if src == nil then
		local home = ReplicatedStorage.Assets:FindFirstChild("Fx")
		local model = home and home:FindFirstChild(kind)
		src = model and model:FindFirstChildWhichIsA("MeshPart", true) or false
		sources[kind] = src
	end
	local p = src and src:Clone() or Instance.new("Part")
	p.Name = kind
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	return p
end

return Shapes
