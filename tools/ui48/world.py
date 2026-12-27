# better light and ground for the example copy in lean/: stronger sun and cooler shade, shafts, leaf shade, meadows, a painted plaza
S='/tmp/claude-0/s/451803826324/scratchpad/lean/'; O='/home/user/guardian-rising/'
C='src/StarterPlayer/StarterPlayerScripts/Client/'
def r(s,a,b,n=1):
    assert s.count(a)==n,(s.count(a),a[:90]); return s.replace(a,b)
w=open(O+C+'World.luau').read()
w=r(w,'local Air = require(script.Parent.Air)\n','local Air = require(script.Parent.Air)\nlocal Scenery = require(script.Parent.Scenery)\n')
w=r(w,'''	l.amb = l.amb:Lerp(Color3.new(1, 1, 1), 0.24 * need)
end
''','''	l.amb = l.amb:Lerp(Color3.new(1, 1, 1), 0.24 * need)
	-- warm where the sun falls, cool and full of colour where it does not
	local h, s, v = l.amb:ToHSV()
	l.amb = Color3.fromHSV(h, math.min(1, s * 1.6 + 0.04), v * 0.72)
	l.top = Color3.new(math.min(1, l.top.R * 1.5 + 0.05), math.min(1, l.top.G * 1.35 + 0.02), l.top.B)
	l.bright *= 0.84 -- it used to bleach every pale floor
	l.sat += 0.12
	l.con += 0.03
end
''')
w=r(w,'''	local info = TweenInfo.new(fresh and 1.6 or 4, Enum.EasingStyle.Sine)
''','''	local info = TweenInfo.new(fresh and 1.6 or 4, Enum.EasingStyle.Sine)
	Scenery.Set({ id = name, clock = l.clock, air = l.air }, stage)
''')
w=r(w,'''		acc = 0
		if State.data then
''','''		acc = 0
		Scenery.Step(now)
		if State.data then
''')
open(S+C+'World.luau','w').write(w)
open(S+C+'Scenery.luau','w').write(open(O+'tools/ui48/w/scenery.luau').read())
m=open(O+'src/ServerStorage/Tools/MapBuilder.luau').read()
m=r(m,'''local function island(center,''','''-- Meadows: patches of painted grass in the colour of the ground, and flowers (kit pieces meadow and blooms)
local BLOOM = {
	hub = rgb(255, 150, 190), bamboo = rgb(255, 236, 130), ember = rgb(255, 130, 60), storm = rgb(130, 200, 255), moon = rgb(240, 190, 255), celestial = rgb(255, 186, 90),
	frost = rgb(150, 214, 255), abyss = rgb(255, 150, 170), dune = rgb(255, 120, 90), fungal = rgb(130, 255, 214), iron = rgb(255, 170, 80), blood = rgb(255, 70, 100),
	prism = rgb(150, 240, 255), grave = rgb(200, 255, 220), astral = rgb(255, 230, 150), void = rgb(230, 130, 255),
}
local function meadow(pos, land, turn, parent, flowers)
	for _, kind in ipairs({ "meadow", flowers and "blooms" or nil }) do
		local g = place(kind, CFrame.new(pos) * CFrame.Angles(0, turn, 0), parent, 0.85 + turn % 1 * 0.4)
		for _, p in ipairs(g and g:GetDescendants() or {}) do
			if p:IsA("MeshPart") then
				local h, s, v = (LAND[land] or LAND.hub)[1]:ToHSV()
				p.Color = kind == "blooms" and BLOOM[land] or Color3.fromHSV(h, math.min(1, s * 1.15), math.min(1, v * 1.35 + 0.06))
				p.CastShadow = false
			end
		end
	end
end
local function island(center,''')
# the plaza: one quarter of the picture, laid four times
# shortcut: which way a decal lies on a top face was only seen in the offline pictures, look at it in Studio before it goes live
m=r(m,'''	disc(Vector3.new(0, 0.34, 0), PLAZA, 1.4, IVORY''','''	for k = 0, 3 do
		local a = math.rad(k * 90)
		paint(Vector3.new((math.cos(a) + math.sin(a)) * PLAZA / 2, 0.42, (math.sin(a) - math.cos(a)) * PLAZA / 2), PLAZA, "rbxassetid://999000117", rgb(255, 255, 255), 0, -k * 90, hub)
	end
	disc(Vector3.new(0, 0.34, 0), PLAZA, 1.4, IVORY''')
i=m.index('-- centre mark, its colour'); j=m.rindex('end\n',0,i)
m=m[:j]+'''	for x = -R, R, 10 do -- the lawns grow over
		for z = -R, R, 10 do
			local pos = Vector3.new(x + rng:NextNumber(-3, 3), 0.2, z + rng:NextNumber(-3, 3))
			local d = pos.Magnitude
			if d < R - 14 and d > PLAZA + 6 and math.abs(d - 150) > 17 and free(pos, 2.5) then
				meadow(pos, "hub", rng:NextNumber(0, 6.28), deco, placed % 3 == 0)
				placed += 1
			end
		end
	end
'''+m[j:]
m=r(m,'''	for _, side in ipairs({ -1, 1 }) do
		local right = Vector3.new(-dirIn.Z, 0, dirIn.X)
		local lp =''','''	for k = 1, 46 do -- growth from the ring of the arena out to the rim, thicker outside
		local p = c + polar(k * 137.5, 36 + 17 * math.sqrt(k / 46))
		local d = p - c
		if math.abs(d:Cross(dirIn).Y) > 13 or d:Dot(-dirIn) < 0 and (last or d:Dot(dirOut) < 0 or math.abs(d:Cross(dirOut).Y) > 13) then
			if (Vector3.new(p.X, 0, p.Z) - Vector3.new(pad.X, 0, pad.Z)).Magnitude > 9 then
				meadow(p, zone.id, k * 1.7, f, k % 3 == 0)
			end
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		local right = Vector3.new(-dirIn.Z, 0, dirIn.X)
		local lp =''')
open(S+'src/ServerStorage/Tools/MapBuilder.luau','w').write(m)
