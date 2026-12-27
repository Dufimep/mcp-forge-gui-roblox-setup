-- ReplicatedStorage.Shared.Own (ModuleScript)
-- The guardians that are in no banner and no shop: they are given by hand. Each of their five evolutions is a fighter of
-- its own (figure, colours, weapon, strikes, techniques, ultimate), written in a module of its own.
-- Read through Config (Config.Form, Config.UltOf) and Moves (Moves.Strike, Moves.Skill).
local Own = { List = {}, ById = {} }
for _, name in ipairs({ "Varekh", "Caldrith", "Salvation" }) do
	local g = require(script.Parent:WaitForChild(name))
	table.insert(Own.List, g)
	Own.ById[g.id] = g
end
return Own
