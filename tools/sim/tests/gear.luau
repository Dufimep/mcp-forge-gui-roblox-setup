-- forged gear on the body: worn, drawn for a strike, put back, changed, hidden, and gone with the character
local Gear, Forge = require(root.Client.Gear), require(root.Shared.Forge)
local char = me.Character
local function piece(n) return char:FindFirstChild(n) end
local function set(w, k) me:SetAttribute("Weapon", w) me:SetAttribute("Crown", k) Sim.run(0.2) end
check("nothing worn at first", not piece("ForgedWeapon") and not piece("ForgedCrown"), "")
local bad = {}
for _, def in Forge.Items do
	set(def.slot == "weapon" and def.id .. ":10" or "", def.slot == "crown" and def.id .. ":10" or "")
	local p = piece(def.slot == "weapon" and "ForgedWeapon" or "ForgedCrown")
	if not p then table.insert(bad, def.id .. " missing") else
		local cf, size = p:GetBoundingBox() local n = 0 for _, x in p:GetDescendants() do if x:IsA("BasePart") then n += 1 if x.Anchored or x.CanCollide then table.insert(bad, def.id .. " solid") end end end
		local far = (cf.Position - char.UpperTorso.Position).Magnitude
		if math.max(size.X, size.Y, size.Z) > 7.5 or far > 3 or n < 2 then table.insert(bad, string.format("%s size %.1f %.1f %.1f far %.1f parts %d", def.id, size.X, size.Y, size.Z, far, n)) end
	end
end
check("all " .. #Forge.Items .. " pieces are worn", #bad == 0, table.concat(bad, ", "))
set("w3:5", "k3:1")
local p = piece("ForgedWeapon") local w = p.PrimaryPart.Wear
check("at the hip", w.Part0.Name == "LowerTorso", w.Part0.Name)
Sim.mouse() Sim.run(0.25) check("in the hand while it strikes", w.Part0.Name == "RightHand", w.Part0.Name)
Sim.mouse(true) Sim.run(4.5) check("and back again", w.Part0.Name == "LowerTorso", w.Part0.Name)
set("w2:5", "") w = piece("ForgedWeapon").PrimaryPart.Wear check("a great one on the back", w.Part0.Name == "UpperTorso", w.Part0.Name)
set("nonsense", "k99:3") check("unknown pieces are not drawn", not piece("ForgedWeapon") and not piece("ForgedCrown"), "")
finish("gear")
