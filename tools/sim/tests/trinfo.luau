-- positions for the trailer's cameras
local o = { stages = {} }
for i = 1, 45 do local c, d = C.StageCenter(i), C.StageDir and C.StageDir(i) or Vector3.new(0, 0, -1) o.stages[i] = { c.X, c.Y, c.Z, d.X, d.Y, d.Z } end
o.titan = { C.Map.titanCenter.X, C.Map.titanCenter.Y, C.Map.titanCenter.Z } local a = C.Duel.arenas[1] o.duel = { a.X, a.Y, a.Z }
local n = 0 for _ in C.TechById do n += 1 end o.techs = n o.tech1 = #C.Techniques
o.talismans = 0 Host.write(SimArgs[2], o)
