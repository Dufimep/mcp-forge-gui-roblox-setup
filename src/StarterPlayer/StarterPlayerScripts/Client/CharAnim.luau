-- StarterPlayer.StarterPlayerScripts.Client.CharAnim (ModuleScript)
-- Procedural body animation for every character: the guardians' martial arts (BodyMoves), hand seals, technique and
-- ultimate poses, hurt, landing and a stance between blows. Joint rotations (degrees, parent space) are layered on
-- top of the way this body walks (Gait; the default animations where that is not worked out) every frame, on Motor6D and AnimationConstraint rigs. The feet stay on the
-- ground: however the knees bend, the body sinks or rises to fit.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local BodyMoves = require(script.Parent.BodyMoves)
local Gait = require(script.Parent.Gait)

local CharAnim = {}
local rad = math.rad
local states = {} -- [character] = { joints, anim, start, speed }

local R15 = {
	Root = "LowerTorso", Waist = "UpperTorso", Neck = "Head",
	RightShoulder = "RightUpperArm", RightElbow = "RightLowerArm", LeftShoulder = "LeftUpperArm", LeftElbow = "LeftLowerArm",
	RightHip = "RightUpperLeg", RightKnee = "RightLowerLeg", LeftHip = "LeftUpperLeg", LeftKnee = "LeftLowerLeg",
	RightWrist = "RightHand", LeftWrist = "LeftHand", RightAnkle = "RightFoot", LeftAnkle = "LeftFoot",
}

local function jointOf(m)
	if not m then
		return nil
	end
	if m:IsA("Motor6D") then
		return { joint = m, rot = m.C0.Rotation, a = m.C0.Position, b = m.C1.Position }
	elseif m:IsA("AnimationConstraint") and m.Attachment0 then
		return { joint = m, rot = m.Attachment0.CFrame.Rotation, a = m.Attachment0.Position, b = m.Attachment1 and m.Attachment1.Position or Vector3.zero }
	end
	return nil
end

local function collect(char)
	local list = {}
	for name, partName in pairs(R15) do
		local p = char:FindFirstChild(partName)
		list[name] = jointOf(p and p:FindFirstChild(name))
	end
	-- how long each leg is, so that the feet can be kept on the ground
	for _, side in ipairs({ "Right", "Left" }) do
		local hip, knee, ankle = list[side .. "Hip"], list[side .. "Knee"], list[side .. "Ankle"]
		if hip and knee and ankle then
			hip.upper, hip.lower = (knee.a - hip.b), (ankle.a - knee.b)
			hip.rest = (hip.a + hip.upper + hip.lower).Y
		end
	end
	return list
end

-- pitch (x), yaw (y), roll (z). Arms: +x raises the arm forward, +y swings it to the left.
local HOLD = { RightShoulder = { 14, 0, 10 }, RightElbow = { 26, 0, 0 }, LeftShoulder = { 10, 0, -10 }, LeftElbow = { 26, 0, 0 } }

local ANIMS = {
	slash1 = { len = 0.36, keys = { -- right to left
		{ t = 0, p = { Waist = { 0, -30, 0 }, RightShoulder = { 96, -58, 10 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 20, 20, -30 }, LeftElbow = { 40, 0, 0 } } },
		{ t = 0.1, p = { Waist = { -4, 34, 0 }, RightShoulder = { 92, 62, 0 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { -30, 0, -40 }, LeftElbow = { 50, 0, 0 }, RightHip = { -16, 0, 0 }, LeftHip = { 18, 0, 0 }, LeftKnee = { -20, 0, 0 } } },
		{ t = 0.2, p = { Waist = { -4, 44, 0 }, RightShoulder = { 80, 74, 0 }, RightElbow = { 16, 0, 0 }, LeftShoulder = { -34, 0, -40 } } },
		{ t = 0.36, p = HOLD },
	} },
	slash2 = { len = 0.36, keys = { -- left to right
		{ t = 0, p = { Waist = { 0, 38, 0 }, RightShoulder = { 84, 76, 0 }, RightElbow = { 46, 0, 0 }, LeftShoulder = { -20, 0, -30 } } },
		{ t = 0.1, p = { Waist = { -4, -36, 0 }, RightShoulder = { 94, -52, 0 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 40, 30, -10 }, LeftElbow = { 60, 0, 0 }, RightHip = { 20, 0, 0 }, RightKnee = { -22, 0, 0 }, LeftHip = { -16, 0, 0 } } },
		{ t = 0.2, p = { Waist = { -2, -46, 0 }, RightShoulder = { 82, -66, 10 }, RightElbow = { 14, 0, 0 } } },
		{ t = 0.36, p = HOLD },
	} },
	slash3 = { len = 0.42, keys = { -- overhead chop
		{ t = 0, p = { Waist = { 16, 0, 0 }, RightShoulder = { 186, 0, 0 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 160, 20, 0 }, LeftElbow = { 50, 0, 0 } } },
		{ t = 0.06, p = { Waist = { 20, 0, 0 }, RightShoulder = { 196, 0, 0 }, RightElbow = { 46, 0, 0 }, LeftShoulder = { 168, 20, 0 }, LeftElbow = { 50, 0, 0 } } },
		{ t = 0.16, p = { Root = { -8, 0, 0 }, Waist = { -30, 0, 0 }, RightShoulder = { 54, 10, 0 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 50, -20, 0 }, LeftElbow = { 20, 0, 0 }, RightHip = { 30, 0, 0 }, RightKnee = { -44, 0, 0 }, LeftHip = { -14, 0, 0 } } },
		{ t = 0.26, p = { Waist = { -26, 0, 0 }, RightShoulder = { 46, 10, 0 }, RightElbow = { 6, 0, 0 } } },
		{ t = 0.42, p = HOLD },
	} },
	-- the guardians' styles
	thrust = { len = 0.34, keys = {
		{ t = 0, p = { Waist = { 4, -34, 0 }, RightShoulder = { 30, -20, 20 }, RightElbow = { 110, 0, 0 }, LeftShoulder = { 70, -10, 0 }, LeftElbow = { 20, 0, 0 } } },
		{ t = 0.07, p = { Root = { -6, 0, 0 }, Waist = { -14, 30, 0 }, RightShoulder = { 92, 0, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -20, 0, -30 }, LeftElbow = { 60, 0, 0 }, RightHip = { -24, 0, 0 }, LeftHip = { 40, 0, 0 }, LeftKnee = { -44, 0, 0 } } },
		{ t = 0.2, p = { Waist = { -14, 32, 0 }, RightShoulder = { 90, 0, 0 }, RightElbow = { 2, 0, 0 }, LeftShoulder = { -20, 0, -30 }, LeftHip = { 36, 0, 0 }, LeftKnee = { -40, 0, 0 } } },
		{ t = 0.34, p = HOLD } } },
	sweep = { len = 0.44, spin = 360, keys = {
		{ t = 0, p = { Waist = { 0, -20, 0 }, RightShoulder = { 90, -80, 0 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 80, 80, 0 } } },
		{ t = 0.3, p = { Waist = { -6, 10, 0 }, RightShoulder = { 90, -80, 0 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 80, 80, 0 }, RightHip = { 20, 0, 8 }, RightKnee = { -30, 0, 0 } } },
		{ t = 0.44, p = HOLD } } },
	palmDown = { len = 0.46, keys = {
		{ t = 0, p = { Waist = { 12, 10, 0 }, LeftShoulder = { 170, 0, 0 }, LeftElbow = { 30, 0, 0 }, RightShoulder = { 20, 0, 30 }, RightElbow = { 90, 0, 0 } } },
		{ t = 0.13, p = { Root = { -8, 0, 0 }, Waist = { -26, -14, 0 }, LeftShoulder = { 66, 8, 0 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { -10, 0, 40 }, RightElbow = { 80, 0, 0 }, RightHip = { 30, 0, 0 }, RightKnee = { -50, 0, 0 } } },
		{ t = 0.3, p = { Waist = { -24, -14, 0 }, LeftShoulder = { 62, 8, 0 }, LeftElbow = { 4, 0, 0 }, RightShoulder = { -10, 0, 40 }, RightElbow = { 80, 0, 0 } } },
		{ t = 0.46, p = HOLD } } },
	twin = { len = 0.4, keys = { -- two crossing cuts
		{ t = 0, p = { Waist = { 4, -24, 0 }, RightShoulder = { 150, -50, 0 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 150, 50, 0 }, LeftElbow = { 20, 0, 0 } } },
		{ t = 0.1, p = { Root = { -6, 0, 0 }, Waist = { -18, 20, 0 }, RightShoulder = { 50, 60, 0 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 50, -60, 0 }, LeftElbow = { 6, 0, 0 }, RightHip = { 24, 0, 0 }, RightKnee = { -30, 0, 0 } } },
		{ t = 0.22, p = { Waist = { -14, 10, 0 }, RightShoulder = { 60, -60, 0 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 60, 60, 0 }, LeftElbow = { 4, 0, 0 } } },
		{ t = 0.4, p = HOLD } } },
	bow = { len = 0.42, keys = {
		{ t = 0, p = { Waist = { 4, -30, 0 }, LeftShoulder = { 92, -20, 0 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 88, 30, 0 }, RightElbow = { 30, 0, 0 } } },
		{ t = 0.08, p = { Waist = { 6, -44, 0 }, LeftShoulder = { 94, -40, 0 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 88, -50, 0 }, RightElbow = { 120, 0, 0 }, LeftHip = { 20, 0, 0 }, RightHip = { -16, 0, 0 } } },
		{ t = 0.14, p = { Waist = { 4, -40, 0 }, LeftShoulder = { 96, -38, 0 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 70, -80, 0 }, RightElbow = { 60, 0, 0 } } },
		{ t = 0.42, p = HOLD } } },
	bowUp = { len = 0.6, keys = {
		{ t = 0, p = { Waist = { 14, -30, 0 }, LeftShoulder = { 130, -20, 0 }, RightShoulder = { 120, 30, 0 }, RightElbow = { 40, 0, 0 } } },
		{ t = 0.14, p = { Waist = { 24, -40, 0 }, Neck = { 24, 0, 0 }, LeftShoulder = { 166, -30, 0 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 140, -40, 0 }, RightElbow = { 120, 0, 0 } } },
		{ t = 0.34, p = { Waist = { 20, -36, 0 }, Neck = { 22, 0, 0 }, LeftShoulder = { 164, -30, 0 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 110, -70, 0 }, RightElbow = { 60, 0, 0 } } },
		{ t = 0.6, p = HOLD } } },
	stomp = { len = 0.52, keys = {
		{ t = 0, p = { Waist = { 8, 0, 0 }, RightHip = { 84, 0, 0 }, RightKnee = { -90, 0, 0 }, RightShoulder = { 120, 0, 30 }, LeftShoulder = { 120, 0, -30 }, RightElbow = { 60, 0, 0 }, LeftElbow = { 60, 0, 0 } } },
		{ t = 0.12, p = { Root = { -8, 0, 0 }, Waist = { -24, 0, 0 }, RightHip = { 44, 0, 0 }, RightKnee = { -60, 0, 0 }, LeftHip = { -8, 0, 0 }, LeftKnee = { -30, 0, 0 }, RightShoulder = { 20, 0, 30 }, LeftShoulder = { 20, 0, -30 }, RightElbow = { 20, 0, 0 }, LeftElbow = { 20, 0, 0 } } },
		{ t = 0.34, p = { Waist = { -20, 0, 0 }, RightHip = { 40, 0, 0 }, RightKnee = { -56, 0, 0 }, RightShoulder = { 20, 0, 30 }, LeftShoulder = { 20, 0, -30 } } },
		{ t = 0.52, p = HOLD } } },
	drumBeat = { len = 0.6, keys = {
		{ t = 0, p = { Waist = { 6, -16, 0 }, RightShoulder = { 160, 0, 10 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 60, 0, -10 } } },
		{ t = 0.1, p = { Waist = { -16, 14, 0 }, RightShoulder = { 60, 0, 6 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 160, 0, -10 }, LeftElbow = { 60, 0, 0 } } },
		{ t = 0.3, p = { Waist = { -20, -14, 0 }, RightShoulder = { 120, 0, 10 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 60, 0, -6 }, LeftElbow = { 10, 0, 0 } } },
		{ t = 0.6, p = HOLD } } },
	fanOut = { len = 0.42, keys = {
		{ t = 0, p = { Waist = { 0, 40, 0 }, RightShoulder = { 90, 90, 0 }, RightElbow = { 90, 0, 0 }, LeftShoulder = { 60, -30, 0 }, LeftElbow = { 60, 0, 0 } } },
		{ t = 0.1, p = { Waist = { -8, -34, 0 }, RightShoulder = { 92, -50, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 60, 70, 0 }, LeftElbow = { 4, 0, 0 }, RightHip = { 18, 0, 0 }, RightKnee = { -20, 0, 0 } } },
		{ t = 0.24, p = { Waist = { -6, -38, 0 }, RightShoulder = { 88, -60, 0 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 56, 76, 0 } } },
		{ t = 0.42, p = HOLD } } },
	raiseSky = { len = 0.74, keys = {
		{ t = 0, p = { Waist = { -8, 0, 0 }, RightShoulder = { 60, 0, 10 }, LeftShoulder = { 60, 0, -10 }, RightElbow = { 60, 0, 0 }, LeftElbow = { 60, 0, 0 } } },
		{ t = 0.14, p = { Waist = { 18, 0, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 178, 0, 14 }, LeftShoulder = { 178, 0, -14 }, RightElbow = { 6, 0, 0 }, LeftElbow = { 6, 0, 0 } } },
		{ t = 0.32, p = { Waist = { 20, 0, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 184, 0, 12 }, LeftShoulder = { 184, 0, -12 }, RightElbow = { 8, 0, 0 }, LeftElbow = { 8, 0, 0 } } },
		{ t = 0.42, p = { Root = { -8, 0, 0 }, Waist = { -28, 0, 0 }, RightShoulder = { 60, 0, 6 }, LeftShoulder = { 60, 0, -6 }, RightElbow = { 0, 0, 0 }, LeftElbow = { 0, 0, 0 }, RightHip = { 30, 0, 0 }, RightKnee = { -40, 0, 0 } } },
		{ t = 0.74, p = HOLD } } },
	hundred = { len = 0.62, keys = {} }, -- filled below
	spin = { len = 0.62, spin = 720, keys = {
		{ t = 0, p = { Waist = { 0, -20, 0 }, RightShoulder = { 90, -70, 0 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 80, 60, 0 } } },
		{ t = 0.12, p = { Waist = { -8, 20, 0 }, RightShoulder = { 92, -84, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 90, 84, 0 }, RightHip = { 24, 0, 8 }, RightKnee = { -40, 0, 0 }, LeftHip = { -10, 0, -8 } } },
		{ t = 0.48, p = { Waist = { -8, 20, 0 }, RightShoulder = { 92, -84, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 90, 84, 0 }, RightHip = { 24, 0, 8 }, RightKnee = { -40, 0, 0 } } },
		{ t = 0.62, p = HOLD },
	} },
	slam = { len = 0.95, lift = 5, keys = {
		{ t = 0, p = { Waist = { 10, -20, 0 }, RightShoulder = { 120, -10, 0 }, RightElbow = { 50, 0, 0 }, LeftShoulder = { 110, 20, 0 } } },
		{ t = 0.26, p = { Waist = { 30, 0, 0 }, RightShoulder = { 205, 0, 0 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 195, 16, 0 }, LeftElbow = { 60, 0, 0 }, RightHip = { -30, 0, 0 }, RightKnee = { -70, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -70, 0, 0 } } },
		{ t = 0.4, p = { Root = { -14, 0, 0 }, Waist = { -44, 0, 0 }, RightShoulder = { 40, 8, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 36, -14, 0 }, RightHip = { 50, 0, 0 }, RightKnee = { -80, 0, 0 }, LeftHip = { 6, 0, 0 }, LeftKnee = { -60, 0, 0 } } },
		{ t = 0.7, p = { Root = { -10, 0, 0 }, Waist = { -38, 0, 0 }, RightShoulder = { 36, 8, 0 }, LeftShoulder = { 30, -14, 0 }, RightHip = { 44, 0, 0 }, RightKnee = { -70, 0, 0 }, LeftKnee = { -50, 0, 0 } } },
		{ t = 0.95, p = HOLD },
	} },
	flinch = { len = 0.28, keys = {
		{ t = 0, p = HOLD },
		{ t = 0.06, p = { Waist = { 22, 12, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 20, -20, 30 }, LeftShoulder = { 20, 20, -40 }, LeftElbow = { 50, 0, 0 } } },
		{ t = 0.28, p = HOLD },
	} },
	victory = { len = 1.5, keys = {
		{ t = 0, p = HOLD },
		{ t = 0.2, p = { Waist = { 8, 0, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 178, 0, 10 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 10, 0, -40 }, LeftElbow = { 80, 0, 0 } } },
		{ t = 1.15, p = { Waist = { 10, 0, 0 }, Neck = { 16, 0, 0 }, RightShoulder = { 182, 0, 6 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 10, 0, -40 }, LeftElbow = { 80, 0, 0 } } },
		{ t = 1.5, p = HOLD },
	} },
	-- beaten: down on one knee, head low, a breath, then up again
	kneel = { len = 2.6, keys = {
		{ t = 0, p = HOLD },
		{ t = 0.22, p = { Root = { -20, 10, 0 }, Waist = { -26, -8, 0 }, Neck = { -24, 0, 0 }, RightShoulder = { 50, 0, 34 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 40, 0, -40 }, LeftElbow = { 30, 0, 0 } } },
		{ t = 0.6, p = { Root = { -14, 0, 0 }, Waist = { -30, 0, 0 }, Neck = { -34, 0, 0 }, RightShoulder = { 62, 0, 8 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { 58, -26, 0 }, LeftElbow = { 70, 0, 0 }, RightHip = { 6, 0, 0 }, RightKnee = { -96, 0, 0 }, LeftHip = { 92, 0, 0 }, LeftKnee = { -96, 0, 0 } } },
		{ t = 1.4, p = { Root = { -12, 0, 0 }, Waist = { -24, 0, 0 }, Neck = { -28, 0, 0 }, RightShoulder = { 58, 0, 8 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 56, -26, 0 }, LeftElbow = { 72, 0, 0 }, RightHip = { 6, 0, 0 }, RightKnee = { -96, 0, 0 }, LeftHip = { 92, 0, 0 }, LeftKnee = { -96, 0, 0 } } },
		{ t = 2.6, p = HOLD },
	} },
	-- techniques. Hand seals: both hands together, quick changes
	seal1 = { len = 0.34, keys = {
		{ t = 0, p = { RightShoulder = { 58, 34, 0 }, RightElbow = { 84, 0, 0 }, LeftShoulder = { 58, -34, 0 }, LeftElbow = { 84, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.1, p = { Waist = { -6, 0, 0 }, RightShoulder = { 72, 40, 0 }, RightElbow = { 70, 0, 0 }, LeftShoulder = { 66, -40, 0 }, LeftElbow = { 78, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.34, p = { Waist = { -8, 0, 0 }, RightShoulder = { 68, 40, 0 }, RightElbow = { 74, 0, 0 }, LeftShoulder = { 68, -40, 0 }, LeftElbow = { 74, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
	} },
	seal2 = { len = 0.46, keys = {
		{ t = 0, p = { RightShoulder = { 58, 34, 0 }, RightElbow = { 84, 0, 0 }, LeftShoulder = { 58, -34, 0 }, LeftElbow = { 84, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.12, p = { Waist = { -6, 8, 0 }, RightShoulder = { 84, 42, 0 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 54, -40, 0 }, LeftElbow = { 92, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.24, p = { Waist = { -6, -8, 0 }, RightShoulder = { 54, 40, 0 }, RightElbow = { 92, 0, 0 }, LeftShoulder = { 84, -42, 0 }, LeftElbow = { 60, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.46, p = { Waist = { -10, 0, 0 }, RightShoulder = { 70, 42, 0 }, RightElbow = { 72, 0, 0 }, LeftShoulder = { 70, -42, 0 }, LeftElbow = { 72, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
	} },
	seal3 = { len = 0.62, keys = {
		{ t = 0, p = { RightShoulder = { 58, 34, 0 }, RightElbow = { 84, 0, 0 }, LeftShoulder = { 58, -34, 0 }, LeftElbow = { 84, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.12, p = { Waist = { -4, 10, 0 }, RightShoulder = { 88, 42, 0 }, RightElbow = { 58, 0, 0 }, LeftShoulder = { 52, -40, 0 }, LeftElbow = { 94, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.24, p = { Waist = { -4, -10, 0 }, RightShoulder = { 52, 40, 0 }, RightElbow = { 94, 0, 0 }, LeftShoulder = { 88, -42, 0 }, LeftElbow = { 58, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.36, p = { Waist = { -8, 6, 0 }, RightShoulder = { 74, 50, 0 }, RightElbow = { 66, 0, 20 }, LeftShoulder = { 74, -50, 0 }, LeftElbow = { 66, 0, -20 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
		{ t = 0.62, p = { Waist = { -12, 0, 0 }, RightShoulder = { 72, 42, 0 }, RightElbow = { 70, 0, 0 }, LeftShoulder = { 72, -42, 0 }, LeftElbow = { 70, 0, 0 }, RightHip = { 26, 0, 12 }, RightKnee = { -48, 0, 0 }, LeftHip = { 26, 0, -12 }, LeftKnee = { -48, 0, 0 } } },
	} },
	palmCharge = { len = 1.2, keys = { -- one arm low and back, gathering
		{ t = 0, p = HOLD },
		{ t = 0.16, p = { Root = { -8, 0, 0 }, Waist = { -18, -26, 0 }, RightShoulder = { -34, -10, 24 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 60, 0, -14 }, LeftElbow = { 60, 0, 0 }, RightHip = { -20, 0, 0 }, LeftHip = { 44, 0, 0 }, LeftKnee = { -60, 0, 0 } } },
		{ t = 1.2, p = { Root = { -9, 0, 0 }, Waist = { -20, -30, 0 }, RightShoulder = { -38, -10, 26 }, RightElbow = { 44, 0, 0 }, LeftShoulder = { 62, 0, -14 }, LeftElbow = { 60, 0, 0 }, RightHip = { -20, 0, 0 }, LeftHip = { 46, 0, 0 }, LeftKnee = { -62, 0, 0 } } },
	} },
	palmDrive = { len = 0.62, keys = { -- the palm goes through, the shoulder behind it
		{ t = 0, p = { Waist = { -18, -40, 0 }, RightShoulder = { -34, -10, 24 }, RightElbow = { 40, 0, 0 }, LeftHip = { 44, 0, 0 }, LeftKnee = { -60, 0, 0 } } },
		{ t = 0.1, z = -1.2, p = { Root = { -8, 0, 0 }, Waist = { -26, 46, 0 }, Neck = { 12, -36, 0 }, RightShoulder = { 118, 12, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -56, 0, -24 }, LeftElbow = { 50, 0, 0 }, RightHip = { 74, 0, 4 }, RightKnee = { -76, 0, 0 }, LeftHip = { -52, 0, -6 }, LeftKnee = { -6, 0, 0 } } },
		{ t = 0.42, z = -1.1, p = { Root = { -8, 0, 0 }, Waist = { -24, 44, 0 }, Neck = { 12, -34, 0 }, RightShoulder = { 116, 12, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -54, 0, -24 }, LeftElbow = { 50, 0, 0 }, RightHip = { 72, 0, 4 }, RightKnee = { -74, 0, 0 }, LeftHip = { -50, 0, -6 }, LeftKnee = { -6, 0, 0 } } },
		{ t = 0.62, p = HOLD },
	} },
	overhead = { len = 1.3, keys = { -- raise something huge on one palm, knees giving under it
		{ t = 0, p = HOLD },
		{ t = 0.12, p = { Waist = { -14, -20, 0 }, RightShoulder = { 40, 0, 20 }, RightElbow = { 90, 0, 0 }, RightHip = { 30, 0, 10 }, RightKnee = { -56, 0, 0 }, LeftHip = { 30, 0, -10 }, LeftKnee = { -56, 0, 0 } } },
		{ t = 0.28, p = { Waist = { 14, 8, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 180, 0, 4 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 20, 0, -56 }, LeftElbow = { 40, 0, 0 }, RightHip = { -14, 0, 16 }, RightKnee = { -10, 0, 0 }, LeftHip = { 26, 0, -14 }, LeftKnee = { -26, 0, 0 } } },
		{ t = 0.8, p = { Waist = { 18, 12, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 176, 0, 2 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 12, 0, -64 }, LeftElbow = { 40, 0, 0 }, RightHip = { -10, 0, 16 }, RightKnee = { -30, 0, 0 }, LeftHip = { 34, 0, -14 }, LeftKnee = { -44, 0, 0 } } },
		{ t = 1.3, p = { Waist = { 16, 10, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 184, 0, 2 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 14, 0, -58 }, LeftElbow = { 40, 0, 0 }, RightHip = { -14, 0, 16 }, RightKnee = { -14, 0, 0 }, LeftHip = { 28, 0, -14 }, LeftKnee = { -30, 0, 0 } } },
	} },
	throw = { len = 0.52, keys = { -- from the back foot over the shoulder
		{ t = 0, z = 0.4, p = { Waist = { 24, -34, 0 }, RightShoulder = { 200, -10, 10 }, RightElbow = { 50, 0, 0 }, LeftShoulder = { 96, 10, 0 }, RightHip = { -20, 0, 6 }, RightKnee = { -40, 0, 0 }, LeftHip = { 50, 0, 0 }, LeftKnee = { -30, 0, 0 } } },
		{ t = 0.12, z = -1, p = { Root = { -8, 0, 0 }, Waist = { -36, 40, 0 }, Neck = { 16, -30, 0 }, RightShoulder = { 78, 14, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -50, 0, -30 }, LeftElbow = { 40, 0, 0 }, RightHip = { -52, 0, 6 }, RightKnee = { -16, 0, 0 }, LeftHip = { 72, 0, 0 }, LeftKnee = { -70, 0, 0 } } },
		{ t = 0.34, z = -0.9, p = { Root = { -8, 0, 0 }, Waist = { -38, 48, 0 }, Neck = { 16, -34, 0 }, RightShoulder = { 48, 34, 0 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { -44, 0, -30 }, LeftElbow = { 40, 0, 0 }, RightHip = { -48, 0, 6 }, RightKnee = { -24, 0, 0 }, LeftHip = { 68, 0, 0 }, LeftKnee = { -66, 0, 0 } } },
		{ t = 0.52, p = HOLD },
	} },
	breath = { len = 1, keys = { -- fill the chest, plant the feet, then blow from the belly
		{ t = 0, z = 0.3, p = { Waist = { 24, 10, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { 70, 46, 0 }, RightElbow = { 100, 0, 0 }, LeftShoulder = { 20, 0, -50 }, LeftElbow = { 60, 0, 0 }, RightHip = { -10, 0, 6 }, RightKnee = { -30, 0, 0 }, LeftHip = { 24, 0, -6 }, LeftKnee = { -30, 0, 0 } } },
		{ t = 0.14, z = -0.7, p = { Root = { -4, 0, 0 }, Waist = { -30, -8, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 96, 44, 0 }, RightElbow = { 92, 0, 0 }, LeftShoulder = { -34, 0, -40 }, LeftElbow = { 40, 0, 0 }, RightHip = { -40, 0, 10 }, RightKnee = { -16, 0, 0 }, LeftHip = { 62, 0, -8 }, LeftKnee = { -70, 0, 0 } } },
		{ t = 0.5, z = -0.6, p = { Root = { -4, 0, 0 }, Waist = { -34, 8, 0 }, Neck = { 16, 0, 0 }, RightShoulder = { 98, 44, 0 }, RightElbow = { 92, 0, 0 }, LeftShoulder = { -40, 0, -36 }, LeftElbow = { 40, 0, 0 }, RightHip = { -42, 0, 10 }, RightKnee = { -14, 0, 0 }, LeftHip = { 66, 0, -8 }, LeftKnee = { -74, 0, 0 } } },
		{ t = 0.8, z = -0.5, p = { Root = { -4, 0, 0 }, Waist = { -32, -4, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 96, 44, 0 }, RightElbow = { 92, 0, 0 }, LeftShoulder = { -34, 0, -34 }, LeftElbow = { 36, 0, 0 }, RightHip = { -38, 0, 10 }, RightKnee = { -14, 0, 0 }, LeftHip = { 60, 0, -8 }, LeftKnee = { -68, 0, 0 } } },
		{ t = 1, p = HOLD },
	} },
	ground = { len = 0.9, keys = { -- slap the ground
		{ t = 0, p = { Waist = { 14, 0, 0 }, RightShoulder = { 170, 0, 0 }, LeftShoulder = { 165, 0, 0 } } },
		{ t = 0.12, p = { Root = { -26, 0, 0 }, Waist = { -52, 0, 0 }, Neck = { 30, 0, 0 }, RightShoulder = { 66, 6, 0 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 66, -6, 0 }, LeftElbow = { 6, 0, 0 }, RightHip = { 96, 0, 0 }, RightKnee = { -116, 0, 0 }, LeftHip = { 40, 0, 0 }, LeftKnee = { -100, 0, 0 } } },
		{ t = 0.66, p = { Root = { -24, 0, 0 }, Waist = { -48, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { 64, 6, 0 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 64, -6, 0 }, LeftElbow = { 6, 0, 0 }, RightHip = { 92, 0, 0 }, RightKnee = { -112, 0, 0 }, LeftHip = { 38, 0, 0 }, LeftKnee = { -96, 0, 0 } } },
		{ t = 0.9, p = HOLD },
	} },
	push = { len = 0.8, keys = { -- both palms out, the back leg drives
		{ t = 0, z = 0.4, p = { Waist = { 14, 0, 0 }, RightShoulder = { 60, 30, 0 }, RightElbow = { 110, 0, 0 }, LeftShoulder = { 60, -30, 0 }, LeftElbow = { 110, 0, 0 }, RightHip = { -6, 0, 6 }, RightKnee = { -44, 0, 0 }, LeftHip = { 34, 0, -6 }, LeftKnee = { -50, 0, 0 } } },
		{ t = 0.1, z = -0.9, p = { Root = { -6, 0, 0 }, Waist = { -20, 0, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 116, -12, 0 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 116, 12, 0 }, LeftElbow = { 4, 0, 0 }, RightHip = { -46, 0, 8 }, RightKnee = { -8, 0, 0 }, LeftHip = { 70, 0, -6 }, LeftKnee = { -72, 0, 0 } } },
		{ t = 0.6, z = -0.8, p = { Root = { -6, 0, 0 }, Waist = { -22, 0, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 118, -12, 0 }, RightElbow = { 2, 0, 0 }, LeftShoulder = { 118, 12, 0 }, LeftElbow = { 2, 0, 0 }, RightHip = { -48, 0, 8 }, RightKnee = { -6, 0, 0 }, LeftHip = { 72, 0, -6 }, LeftKnee = { -74, 0, 0 } } },
		{ t = 0.8, p = HOLD },
	} },
	command = { len = 1, keys = { -- a step, a turn of the hips, and two fingers point
		{ t = 0, p = { Waist = { 4, -30, 0 }, RightShoulder = { 60, 50, 0 }, RightElbow = { 110, 0, 0 }, LeftShoulder = { 60, -10, 0 }, LeftElbow = { 30, 0, 0 }, LeftHip = { 20, 0, 0 }, LeftKnee = { -30, 0, 0 } } },
		{ t = 0.1, z = -0.5, p = { Waist = { -10, 34, 0 }, Neck = { 0, -30, 0 }, RightShoulder = { 100, 10, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 40, -40, 0 }, LeftElbow = { 100, 0, 0 }, RightHip = { 48, 0, 6 }, RightKnee = { -56, 0, 0 }, LeftHip = { -34, 0, -8 }, LeftKnee = { -10, 0, 0 } } },
		{ t = 0.75, z = -0.45, p = { Waist = { -10, 38, 0 }, Neck = { 0, -34, 0 }, RightShoulder = { 102, 12, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 40, -40, 0 }, LeftElbow = { 100, 0, 0 }, RightHip = { 50, 0, 6 }, RightKnee = { -58, 0, 0 }, LeftHip = { -36, 0, -8 }, LeftKnee = { -10, 0, 0 } } },
		{ t = 1, p = HOLD },
	} },
	palms = { len = 1.7, keys = {} }, -- filled below
	power = { len = 1, keys = { -- fists low, a burst of will
		{ t = 0, p = { Root = { -8, 0, 0 }, Waist = { -26, 0, 0 }, Neck = { -14, 0, 0 }, RightShoulder = { 20, 20, 10 }, RightElbow = { 110, 0, 0 }, LeftShoulder = { 20, -20, -10 }, LeftElbow = { 110, 0, 0 }, RightHip = { 50, 0, 14 }, RightKnee = { -80, 0, 0 }, LeftHip = { 50, 0, -14 }, LeftKnee = { -80, 0, 0 } } },
		{ t = 0.5, p = { Waist = { -30, 0, 0 }, Neck = { -16, 0, 0 }, RightShoulder = { 24, 22, 10 }, RightElbow = { 116, 0, 0 }, LeftShoulder = { 24, -22, -10 }, LeftElbow = { 116, 0, 0 }, RightHip = { 54, 0, 14 }, RightKnee = { -86, 0, 0 }, LeftHip = { 54, 0, -14 }, LeftKnee = { -86, 0, 0 } } },
		{ t = 0.66, p = { Waist = { 18, 0, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { -10, 0, 44 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { -10, 0, -44 }, LeftElbow = { 60, 0, 0 }, RightHip = { 6, 0, 14 }, LeftHip = { 6, 0, -14 } } },
		{ t = 1, p = HOLD },
	} },
	meditate = { len = 2.1, hover = 1.6, keys = {
		{ t = 0, p = HOLD },
		{ t = 0.4, p = { RightShoulder = { 40, 26, 0 }, RightElbow = { 76, 0, 0 }, LeftShoulder = { 40, -26, 0 }, LeftElbow = { 76, 0, 0 }, RightHip = { 84, 30, 0 }, RightKnee = { -120, 0, 0 }, LeftHip = { 84, -30, 0 }, LeftKnee = { -120, 0, 0 } } },
		{ t = 1.8, p = { Neck = { -8, 0, 0 }, RightShoulder = { 42, 26, 0 }, RightElbow = { 76, 0, 0 }, LeftShoulder = { 42, -26, 0 }, LeftElbow = { 76, 0, 0 }, RightHip = { 84, 30, 0 }, RightKnee = { -120, 0, 0 }, LeftHip = { 84, -30, 0 }, LeftKnee = { -120, 0, 0 } } },
		{ t = 2.1, p = HOLD },
	} },
	-- ultimates: ult = true locks the pose so a flinch or cheer can't interrupt it
	ultCharge = { len = 0.95, ult = true, keys = { -- sink, gather, then snap the blade to the sky
		{ t = 0, p = HOLD },
		{ t = 0.22, p = { Root = { -10, 0, 0 }, Waist = { -22, -28, 0 }, Neck = { 10, 20, 0 }, RightShoulder = { 30, -70, 20 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 70, -40, 0 }, LeftElbow = { 70, 0, 0 }, RightHip = { 46, 0, 6 }, RightKnee = { -70, 0, 0 }, LeftHip = { 20, 0, -8 }, LeftKnee = { -60, 0, 0 } } },
		{ t = 0.5, p = { Root = { -12, 0, 0 }, Waist = { -26, -36, 0 }, Neck = { 12, 24, 0 }, RightShoulder = { 24, -80, 20 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { 76, -44, 0 }, LeftElbow = { 74, 0, 0 }, RightHip = { 50, 0, 6 }, RightKnee = { -78, 0, 0 }, LeftHip = { 24, 0, -8 }, LeftKnee = { -66, 0, 0 } } },
		{ t = 0.64, p = { Waist = { 14, 6, 0 }, Neck = { 16, 0, 0 }, RightShoulder = { 182, 0, 6 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -20, 0, -50 }, LeftElbow = { 30, 0, 0 }, RightHip = { 10, 0, 10 }, LeftHip = { -6, 0, -10 } } },
		{ t = 0.95, p = { Waist = { 16, 6, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 186, 0, 4 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -24, 0, -54 }, LeftElbow = { 30, 0, 0 }, RightHip = { 10, 0, 10 }, LeftHip = { -6, 0, -10 } } },
	} },
	ultSlam = { len = 2, ult = true, lift = 9, liftAt = 0.5, keys = { -- hang in the air, then hammer down
		{ t = 0, p = { Waist = { 16, 0, 0 }, RightShoulder = { 186, 0, 0 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 176, 12, 0 }, LeftElbow = { 20, 0, 0 } } },
		{ t = 0.3, p = { Root = { 12, 0, 0 }, Waist = { 32, 0, 0 }, RightShoulder = { 210, 0, 0 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 200, 16, 0 }, LeftElbow = { 60, 0, 0 }, RightHip = { -30, 0, 0 }, RightKnee = { -80, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -80, 0, 0 } } },
		{ t = 0.5, p = { Root = { -16, 0, 0 }, Waist = { -46, 0, 0 }, RightShoulder = { 36, 8, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 34, -14, 0 }, RightHip = { 54, 0, 0 }, RightKnee = { -86, 0, 0 }, LeftHip = { 6, 0, 0 }, LeftKnee = { -64, 0, 0 } } },
		{ t = 1.6, p = { Root = { -12, 0, 0 }, Waist = { -40, 0, 0 }, RightShoulder = { 34, 8, 0 }, LeftShoulder = { 30, -14, 0 }, RightHip = { 48, 0, 0 }, RightKnee = { -78, 0, 0 }, LeftKnee = { -56, 0, 0 } } },
		{ t = 2, p = HOLD },
	} },
	ultPoint = { len = 2.2, ult = true, keys = { -- command: sweep the blade forward and hold
		{ t = 0, p = { Waist = { 12, 0, 0 }, RightShoulder = { 180, 0, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -20, 0, -40 } } },
		{ t = 0.16, p = { Waist = { -14, 30, 0 }, RightShoulder = { 92, 6, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -50, 0, -30 }, LeftElbow = { 60, 0, 0 }, RightHip = { 34, 0, 0 }, RightKnee = { -40, 0, 0 }, LeftHip = { -26, 0, 0 } } },
		{ t = 1.8, p = { Waist = { -16, 34, 0 }, RightShoulder = { 94, 8, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -56, 0, -30 }, LeftElbow = { 60, 0, 0 }, RightHip = { 38, 0, 0 }, RightKnee = { -46, 0, 0 }, LeftHip = { -28, 0, 0 } } },
		{ t = 2.2, p = HOLD },
	} },
	ultHover = { len = 2.4, ult = true, hover = 7, keys = { -- float with the arms spread, blade high
		{ t = 0, p = { Waist = { 10, 0, 0 }, RightShoulder = { 180, 0, 0 }, RightElbow = { 0, 0, 0 } } },
		{ t = 0.35, p = { Waist = { 18, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 168, -30, 20 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 70, 0, -70 }, LeftElbow = { 14, 0, 0 }, RightHip = { -16, 0, 4 }, RightKnee = { -44, 0, 0 }, LeftHip = { 6, 0, -4 }, LeftKnee = { -20, 0, 0 } } },
		{ t = 1.6, p = { Waist = { 20, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 176, -24, 16 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 78, 0, -76 }, LeftElbow = { 14, 0, 0 }, RightHip = { -18, 0, 4 }, RightKnee = { -48, 0, 0 }, LeftHip = { 6, 0, -4 }, LeftKnee = { -22, 0, 0 } } },
		{ t = 1.82, p = { Waist = { -34, 0, 0 }, Neck = { 6, 0, 0 }, RightShoulder = { 46, 0, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -30, 0, -50 }, RightHip = { -10, 0, 0 }, RightKnee = { -40, 0, 0 } } },
		{ t = 2.4, p = HOLD },
	} },
	ultFlurry = { len = 2.1, ult = true, keys = {
		{ t = 0, p = { Waist = { 0, -34, 0 }, RightShoulder = { 100, -60, 10 }, RightElbow = { 20, 0, 0 }, RightHip = { -40, 0, 8 }, RightKnee = { -12, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -62, 0, 0 } } },
		{ t = 0.1, p = { Waist = { -6, 40, 0 }, RightShoulder = { 94, 66, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { 62, 0, 6 }, RightKnee = { -64, 0, 0 }, LeftHip = { -42, 0, -8 }, LeftKnee = { -10, 0, 0 } } },
		{ t = 0.2, p = { Waist = { -2, -42, 0 }, RightShoulder = { 120, -60, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { -40, 0, 8 }, RightKnee = { -12, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -62, 0, 0 } } },
		{ t = 0.3, p = { Waist = { -14, 40, 0 }, RightShoulder = { 70, 66, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { 62, 0, 6 }, RightKnee = { -64, 0, 0 }, LeftHip = { -42, 0, -8 }, LeftKnee = { -10, 0, 0 } } },
		{ t = 0.4, p = { Waist = { 4, -42, 0 }, RightShoulder = { 100, -64, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { -40, 0, 8 }, RightKnee = { -12, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -62, 0, 0 } } },
		{ t = 0.5, p = { Waist = { -10, 44, 0 }, RightShoulder = { 110, 60, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { 62, 0, 6 }, RightKnee = { -64, 0, 0 }, LeftHip = { -42, 0, -8 }, LeftKnee = { -10, 0, 0 } } },
		{ t = 0.6, p = { Waist = { 0, -42, 0 }, RightShoulder = { 84, -62, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { -40, 0, 8 }, RightKnee = { -12, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -62, 0, 0 } } },
		{ t = 0.7, p = { Waist = { -8, 44, 0 }, RightShoulder = { 120, 60, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { 62, 0, 6 }, RightKnee = { -64, 0, 0 }, LeftHip = { -42, 0, -8 }, LeftKnee = { -10, 0, 0 } } },
		{ t = 0.8, p = { Waist = { 2, -42, 0 }, RightShoulder = { 96, -62, 0 }, RightElbow = { 6, 0, 0 }, RightHip = { -40, 0, 8 }, RightKnee = { -12, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -62, 0, 0 } } },
		{ t = 0.95, p = { Waist = { 20, 0, 0 }, RightShoulder = { 196, 0, 0 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 180, 10, 0 }, LeftElbow = { 40, 0, 0 } } },
		{ t = 1.36, p = { Waist = { 30, 0, 0 }, RightShoulder = { 206, 0, 0 }, RightElbow = { 56, 0, 0 }, LeftShoulder = { 194, 10, 0 }, LeftElbow = { 56, 0, 0 } } },
		{ t = 1.5, p = { Root = { -14, 0, 0 }, Waist = { -44, 0, 0 }, RightShoulder = { 38, 8, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 34, -14, 0 }, RightHip = { 50, 0, 0 }, RightKnee = { -80, 0, 0 }, LeftKnee = { -56, 0, 0 } } },
		{ t = 1.8, p = { Root = { -12, 0, 0 }, Waist = { -40, 0, 0 }, RightShoulder = { 36, 8, 0 }, LeftShoulder = { 30, -14, 0 }, RightHip = { 46, 0, 0 }, RightKnee = { -74, 0, 0 }, LeftKnee = { -52, 0, 0 } } },
		{ t = 2.1, p = HOLD },
	} },
	ultStab = { len = 2, ult = true, keys = { -- plant the blade in the ground and hold
		{ t = 0, p = { Waist = { 14, 0, 0 }, RightShoulder = { 186, 0, 0 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 180, 12, 0 }, LeftElbow = { 30, 0, 0 } } },
		{ t = 0.14, p = { Root = { -10, 0, 0 }, Waist = { -38, 0, 0 }, Neck = { -10, 0, 0 }, RightShoulder = { 52, 20, 0 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 50, -24, 0 }, LeftElbow = { 10, 0, 0 }, RightHip = { 70, 0, 0 }, RightKnee = { -100, 0, 0 }, LeftHip = { 0, 0, 0 }, LeftKnee = { -84, 0, 0 } } },
		{ t = 1.6, p = { Root = { -10, 0, 0 }, Waist = { -34, 0, 0 }, Neck = { 4, 0, 0 }, RightShoulder = { 52, 20, 0 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 50, -24, 0 }, LeftElbow = { 10, 0, 0 }, RightHip = { 68, 0, 0 }, RightKnee = { -98, 0, 0 }, LeftKnee = { -82, 0, 0 } } },
		{ t = 2, p = HOLD },
	} },
	equip = { len = 0.55, keys = {
		{ t = 0, p = { Waist = { 0, 24, 0 }, RightShoulder = { 30, 60, 0 }, RightElbow = { 80, 0, 0 } } },
		{ t = 0.22, p = { Waist = { 0, -14, 0 }, RightShoulder = { 150, -20, 20 }, RightElbow = { 10, 0, 0 } } },
		{ t = 0.55, p = HOLD },
	} },
}
do
	-- sixteen alternating palm strikes, then both hands
	local keys = ANIMS.palms.keys
	for i = 0, 15 do
		local r = i % 2 == 0
		local out, back = { 88 + (i % 3) * 8, r and 6 or -6, 0 }, { 30, 0, r and -10 or 10 }
		keys[#keys + 1] = { t = i * 0.065, p = { Waist = { -14, r and 28 or -28, 0 }, RightShoulder = r and out or back, RightElbow = { r and 2 or 100, 0, 0 }, LeftShoulder = r and back or out, LeftElbow = { r and 100 or 2, 0, 0 }, RightHip = { 28, 0, 0 }, RightKnee = { -30, 0, 0 }, LeftHip = { -20, 0, 0 } } }
	end
	keys[#keys + 1] = { t = 1.12, p = { Waist = { 14, 0, 0 }, RightShoulder = { 40, 24, 0 }, RightElbow = { 120, 0, 0 }, LeftShoulder = { 40, -24, 0 }, LeftElbow = { 120, 0, 0 } } }
	keys[#keys + 1] = { t = 1.22, p = { Root = { -12, 0, 0 }, Waist = { -24, 0, 0 }, RightShoulder = { 94, -6, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 94, 6, 0 }, LeftElbow = { 0, 0, 0 }, RightHip = { 40, 0, 0 }, RightKnee = { -40, 0, 0 }, LeftHip = { -30, 0, 0 } } }
	keys[#keys + 1] = { t = 1.55, p = { Root = { -12, 0, 0 }, Waist = { -24, 0, 0 }, RightShoulder = { 94, -6, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 94, 6, 0 }, LeftElbow = { 0, 0, 0 }, RightHip = { 40, 0, 0 }, RightKnee = { -40, 0, 0 }, LeftHip = { -30, 0, 0 } } }
	keys[#keys + 1] = { t = 1.7, p = HOLD }
	for i = 0, 6 do
		local r = i % 2 == 0
		table.insert(ANIMS.hundred.keys, { t = i * 0.075, p = { Waist = { -10, r and 34 or -34, 0 }, RightShoulder = { 70 + (i % 3) * 26, r and 60 or -56, 0 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 60 + (i % 4) * 20, r and -56 or 60, 0 }, LeftElbow = { 6, 0, 0 }, RightHip = { r and 20 or -10, 0, 0 }, LeftHip = { r and -10 or 20, 0, 0 } } })
	end
	table.insert(ANIMS.hundred.keys, { t = 0.62, p = HOLD })
end
CharAnim.Anims = ANIMS
for name, m in pairs(BodyMoves.Moves) do
	m.own = true
	for i, k in ipairs(m.keys) do
		k.beat = table.find(m.beats, k.t)
		k.i = i
	end
	ANIMS[name] = m
end

local ZERO = { 0, 0, 0 }
local SWING = 0.15 -- seconds a blow takes from the drawn-back pose to the hit
local function smooth(a)
	return a * a * (3 - 2 * a)
end

-- The real moment at which a point of the move comes up: its beats fall on the server's hits.
local function moment(st, t)
	local map = st.map
	if not map then
		return t / st.speed
	end
	for i = 2, #map do
		local a, b = map[i - 1], map[i]
		if t <= b[2] then
			return a[1] + (b[1] - a[1]) * (t - a[2]) / math.max(b[2] - a[2], 1e-4)
		end
	end
	return map[#map][1]
end

CharAnim.Moment = moment

-- Movement travels through a body: the legs push first, then the hips and the waist, then the shoulder; elbow and hand are
-- thrown last. Seconds each joint runs ahead (which also makes up for the lag of its spring).
local LEAD = {
	RightHip = 0.062, LeftHip = 0.062, RightKnee = 0.058, LeftKnee = 0.058, Root = 0.056, Waist = 0.05, Neck = 0.026,
	RightShoulder = 0.04, LeftShoulder = 0.04, RightElbow = 0.03, LeftElbow = 0.03, RightWrist = 0.02, LeftWrist = 0.02, Grip = 0.012, body = 0.03,
}

-- One line through all the values of a joint. It never stops at a pose it only passes through; before a blow it gives a
-- little further back, falls into the swing, is fastest at the hit and runs on a little beyond it.
-- pts = { { t, v, beat } }  ->  { t, v, slope } for every point
local function curve(pts, wide)
	local out = {}
	for i, p in ipairs(pts) do
		local q = pts[i - 1]
		if q and p.beat then
			local d = p.t - q.t
			local by = p.v - q.v
			if d > SWING * 1.35 then
				local back = q.v - math.clamp(by * 0.07, -7, 7) * wide
				table.insert(out, { t = p.t - SWING, v = back, m = 0 })
				table.insert(out, { t = p.t, v = p.v, m = 1.9 * (p.v - back) / SWING, hit = true })
			else
				table.insert(out, { t = p.t, v = p.v, m = 1.9 * by / math.max(d, 0.03), hit = true })
			end
		else
			table.insert(out, { t = p.t, v = p.v, m = p.m })
		end
	end
	for i, p in ipairs(out) do
		local a, b = out[i - 1], out[i + 1]
		if p.hit then
			-- after the hit: what is left of the speed carries on, as far as the way after it allows
			local d = b and b.t - p.t or 0
			local reach = b and math.clamp(1 - math.abs(b.v - p.v) / 220, 0.35, 1) or 0
			p.go = d > 0 and math.clamp(p.m * 0.42 * wide, -70 * reach / d, 70 * reach / d) or 0
		elseif not p.m then
			if a and b then
				local d0, d1 = (p.v - a.v) / math.max(p.t - a.t, 1e-3), (b.v - p.v) / math.max(b.t - p.t, 1e-3)
				p.m = d0 * d1 > 0 and 2.4 * d0 * d1 / (d0 + d1) or 0
			else
				p.m = 0
			end
		end
	end
	return out
end

local function on(c, t)
	local n = #c
	if t <= c[1].t then
		return c[1].v
	elseif t >= c[n].t then
		return c[n].v
	end
	local i = 1
	while c[i + 1].t < t do
		i += 1
	end
	local a, b = c[i], c[i + 1]
	local d = b.t - a.t
	local k = (t - a.t) / d
	local k2, k3 = k * k, k * k * k
	return (2 * k3 - 3 * k2 + 1) * a.v + (k3 - 2 * k2 + k) * d * (a.go or a.m) + (3 * k2 - 2 * k3) * b.v + (k3 - k2) * d * b.m
end

-- What lies under a joint's pose: the avatar's own animation, and over that the gait (as far as it is there: g).
local function under(m, g)
	if m.home then -- a thing in the hand: how it hangs there when no move has it
		m.anim = m.home
		return m.gait and g > 0 and m.home:Lerp(m.gait, g) or m.home -- (or the way he walks with it says how)
	end
	local current = m.joint.Transform
	local base = (m.written and current == m.written) and m.anim or current
	m.anim = base
	if m.gait and g > 0 then
		return base:Lerp(m.rot:Inverse() * m.gait * m.rot, g)
	end
	return base
end

-- keep: how much of what lies under it stays (the legs of a fighting pose stand by themselves)
local function apply(m, x, y, z, g, keep)
	local base = under(m, g or 0)
	if keep and keep < 1 then
		base = CFrame.identity:Lerp(base, keep)
	end
	local r = CFrame.fromEulerAnglesYXZ(rad(x), rad(y), rad(z))
	local t = (m.rot:Inverse() * r * m.rot) * base
	m.joint.Transform = t
	m.written = t
end

-- Arm joints are replaced (not layered) while holding so walk swings don't fling the guardian.
local function override(m, x, y, z, weight, g)
	local base = under(m, g or 0)
	local r = CFrame.fromEulerAnglesYXZ(rad(x), rad(y), rad(z))
	local target = m.rot:Inverse() * r * m.rot
	local t = base:Lerp(target, weight)
	m.joint.Transform = t
	m.written = t
end

local ARMS = { RightShoulder = true, RightElbow = true, LeftShoulder = true, LeftElbow = true, RightWrist = true, LeftWrist = true, Grip = true }
local LEGS = { RightHip = true, RightKnee = true, LeftHip = true, LeftKnee = true }
local FEET = { RightAnkle = true, LeftAnkle = true }
-- what a hard landing does to the body at its deepest
local LAND = { RightHip = { 46, 0, 6 }, RightKnee = { -84, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -88, 0, 0 }, Waist = { -20, 0, 0 }, Neck = { 12, 0, 0 } }

-- Every joint chases its pose on a slightly loose spring, and the whole layer fades in and out: no snapping.
local function release(m)
	if m.written then
		if m.joint.Parent and m.joint.Transform == m.written then
			m.joint.Transform = m.anim
		end
		m.written = nil
	end
	m.x, m.y, m.z, m.vx, m.vy, m.vz, m.w = 0, 0, 0, 0, 0, 0, 0
end

-- How the body answers its own running: leans into a turn, forward into a sprint, back when it stops, down when it lands.
local function momentum(char, st, dt, now)
	local root = st.rootPart
	if not root or not root.Parent then
		root = char:FindFirstChild("HumanoidRootPart")
		st.rootPart = root
		if not root then
			return
		end
	end
	local v = root.AssemblyLinearVelocity
	local cf = root.CFrame
	local flat = Vector3.new(v.X, 0, v.Z)
	local look = cf.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	local turned = (yaw - (st.yaw or yaw) + math.pi) % (2 * math.pi) - math.pi
	st.yaw = yaw
	local speed = flat.Magnitude
	local gain = (speed - (st.speed0 or speed)) / math.max(dt, 1 / 240)
	st.speed0 = speed
	local k = math.min(1, speed / 16)
	local wantRoll = math.clamp(turned / math.max(dt, 1 / 240) * 3.2, -13, 13) * k
	local wantPitch = math.clamp(-gain * 0.1, -9, 12) - 4 * math.clamp((speed - 14) / 20, 0, 1)
	local e = 1 - math.exp(-9 * dt)
	st.roll = (st.roll or 0) + (wantRoll - (st.roll or 0)) * e
	st.pitch = (st.pitch or 0) + (wantPitch - (st.pitch or 0)) * e
	-- 0 standing .. 1 running
	st.loc = (st.loc or 0) + (math.clamp((speed - 2.5) / 7, 0, 1) - (st.loc or 0)) * (1 - math.exp(-14 * dt))
	st.air = math.abs(v.Y) > 5
	if v.Y < -12 then
		st.fall = math.min(st.fall or 0, v.Y)
	elseif st.fall and v.Y > -3 then
		st.land, st.landAt = math.clamp(-st.fall / 60, 0.25, 1), now
		st.fall = nil
	end
end

-- Lays the lines of a whole move, for every joint that takes part and for the body itself.
local function lay(st)
	local anim = st.anim
	local keys = anim.keys
	local times, last = {}, keys[#keys].p or st.follow or st.stance or HOLD
	for i, k in ipairs(keys) do
		times[i] = moment(st, k.t)
	end
	local names = {}
	for _, k in ipairs(keys) do
		for name in pairs(k.p or last) do
			names[name] = true
		end
	end
	-- the drawn-back pose is reached a moment after the start, out of whatever the body was doing
	local first = 2
	while keys[first] and not keys[first].beat do
		first += 1
	end
	local enter = keys[first] and math.clamp(times[first] * 0.42, 0.03, 0.11) or math.min(0.09, (times[2] or 0.2) * 0.5)
	local lines = {}
	for name in pairs(names) do
		local rest = ARMS[name] and HOLD[name] or ZERO
		local m = st.joints[name]
		local was = m and m.w and m.w > 0.05 and { m.x, m.y, m.z } or nil
		local line = { on = {} }
		for i, k in ipairs(keys) do
			line.on[i] = (k.p or last)[name] ~= nil
		end
		for axis = 1, 3 do
			local pts = {}
			-- a weapon that has been turned right round goes on from there
			local round = name == "Grip" and was and 360 * math.floor((was[axis] - ((keys[1].p or last)[name] or rest)[axis]) / 360 + 0.5) or 0
			for i, k in ipairs(keys) do
				local v = ((k.p or last)[name] or rest)[axis] + round
				if i == 1 then
					if was then
						table.insert(pts, { t = 0, v = was[axis], m = math.clamp(axis == 1 and m.vx or axis == 2 and m.vy or m.vz, -500, 500) * 0.6 })
						table.insert(pts, { t = enter, v = v })
					else
						table.insert(pts, { t = 0, v = v })
					end
				elseif times[i] > pts[#pts].t + 0.012 then
					table.insert(pts, { t = times[i], v = v, beat = k.beat ~= nil })
				end
			end
			line[axis] = curve(pts, 1)
		end
		lines[name] = line
	end
	st.lines, st.times = lines, times
	st.path = nil
	if anim.own then
		local path = {}
		for _, axis in ipairs({ "z", "y", "yaw", "flip" }) do
			local pts = {}
			for i, k in ipairs(keys) do
				if i == 1 or times[i] > pts[#pts].t + 0.012 then
					table.insert(pts, { t = times[i], v = k[axis] or 0, beat = k.beat ~= nil })
				end
			end
			path[axis] = curve(pts, axis == "yaw" and 0.5 or 0)
		end
		st.path = path
	end
end

-- Forward kinematics of both legs from the angles just written: how far the body must sink for the lower foot to
-- touch the ground, and how the ankles must turn for the soles to lie flat.
local function footOf(J, side)
	local hip, knee = J[side .. "Hip"], J[side .. "Knee"]
	if not hip or not hip.upper or not knee then
		return nil
	end
	local a = CFrame.fromEulerAnglesYXZ(rad(hip.fx or 0), rad(hip.fy or 0), rad(hip.fz or 0))
	local b = CFrame.fromEulerAnglesYXZ(rad(knee.fx or 0), rad(knee.fy or 0), rad(knee.fz or 0))
	return hip.a + a * (hip.upper + b * hip.lower), hip.rest, (hip.fx or 0) + (knee.fx or 0), hip.fz or 0
end

-- The same from the joints as they stand now, gait and all: where the ankle is (seen from the pelvis at rest) and how the shank is turned.
local function ankleOf(J, side, trunk, pivot)
	local hip, knee = J[side .. "Hip"], J[side .. "Knee"]
	local a = hip.rot * hip.joint.Transform.Rotation * hip.rot:Inverse()
	local b = knee.rot * knee.joint.Transform.Rotation * knee.rot:Inverse()
	local p = hip.a + a * (hip.upper + b * hip.lower)
	return pivot + trunk * (p - pivot), trunk.Rotation * a * b
end

-- Whether this body's own animation has something to say that is not walking: an emote, a seat, a ladder, water.
local PLAIN = { idle = true, walk = true, run = true, jump = true, fall = true, land = true, toolnone = true, toolslash = true, toollunge = true, mood = true, pose = true }
local function elsewhere(char, st)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return true
	end
	local ok, state = pcall(function()
		return hum:GetState()
	end)
	if ok and (state == Enum.HumanoidStateType.Seated or state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming or state == Enum.HumanoidStateType.Dead) then
		return true
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		local fine, tracks = pcall(function()
			return animator:GetPlayingAnimationTracks()
		end)
		for _, t in ipairs(fine and tracks or {}) do
			local a = t.Animation
			local home = a and a.Parent
			if t.WeightTarget > 0.2 and t.IsPlaying and not (home and PLAIN[home.Name]) then
				return true
			end
		end
	end
	return false
end

local function step(char, st, dt, now)
	local anim = st.anim
	if st.stop then
		if now < st.stop then -- the blow bites: the body slows down deep in it and comes out again, it never freezes
			local k = 1 - (st.stop - now) / math.max(st.stopFor or 0.05, 0.01)
			local pace = 0.16 + 0.84 * math.clamp(k, 0, 1) ^ 2.2
			st.start += dt * (1 - pace)
			dt *= pace
		else
			st.stop = nil
		end
	end
	local real = now - st.start
	local part = 1
	if anim then
		if real >= st.times[#st.times] then
			st.anim, anim = nil, nil
			st.carryYaw, st.carryFlip = st.tw or 0, st.fl or 0
			if st.stance and st.fight then
				st.stanceUntil = now + 2.4
			end
		else
			while st.times[part + 1] and st.times[part + 1] <= real do
				part += 1
			end
		end
	end
	momentum(char, st, dt, now)
	local loc = st.loc or 0
	-- how he walks: worked out for whoever is near enough to be seen walking
	local gait, gw = st.gait, st.gw or 0
	if gait and CharAnim.Gaits ~= false and st.rootPart then
		if now > (st.askAt or 0) then
			st.askAt = now + 0.25 + math.random() * 0.1
			local far = (st.rootPart.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
			st.near = far < (CharAnim.Low and 60 or 120) and st.rootPart.Position.Y > -900 and not elsewhere(char, st)
		end
		gw = math.clamp(gw + (st.near and 1 or -1) * dt * 5, 0, 1)
	else
		gw = 0
	end
	st.gw = gw
	if gw > 0 then
		local cf = st.rootPart.CFrame
		Gait.Step(gait, { root = cf, yaw = st.yaw or 0, v = st.rootPart.AssemblyLinearVelocity, dt = dt, now = now, style = Gait.Styles[st.style or "default"] or Gait.Styles.default, pitch = st.pitch or 0, roll = st.roll or 0,
			busy = anim ~= nil or now < (st.stanceUntil or 0) })
		for name, m in pairs(st.joints) do
			m.gait = gait.pose[name]
		end
	end
	-- whoever starts to walk has stopped playing with his weapon
	if anim and anim.idle and not anim.arms and (loc > 0.25 or st.air) then
		st.anim, anim = nil, nil
	end
	local stance = not anim and st.stance and now < (st.stanceUntil or 0) and loc < 0.35 and not st.air and st.stance or nil
	local lean = math.abs(st.roll or 0) + math.abs(st.pitch or 0) > 0.3
	local land = 0
	if st.land then
		local t = now - st.landAt
		land = st.land * math.min(1, t / 0.05) * math.exp(-8 * math.max(0, t - 0.05))
		if t > 0.7 then
			st.land, land = nil, 0
		end
		if anim then
			land *= 0.4
		end
	end
	if not anim and not stance and not st.touched and not lean and land == 0 and gw <= 0 then
		return
	end
	local J = st.joints
	local busy = false
	local own = anim and anim.own
	local pace = math.max(1, st.speed or 1)
	local w = stance and 13 or own and 54 or 48 * pace
	local zeta = stance and 0.95 or 0.88
	local legK = anim and (anim.ult or anim.air) and 1 or 1 - 0.8 * loc
	local ph = now * 2.7 + (st.ph or 0)
	local breath, lag, lagL, shift = 0, 0, 0, 0
	if stance then
		breath, lag, lagL, shift = math.sin(ph), math.sin(ph - 0.7), math.sin(ph - 1.15), math.sin(ph * 0.5)
	end
	for name, m in pairs(J) do
		if FEET[name] or not m.joint.Parent then
			continue
		end
		local line = anim and st.lines[name]
		local pose = stance and stance[name]
		local live = pose or line and (line.on[part] or line.on[part + 1])
		local down = land > 0.01 and LAND[name] or nil
		if not live and (m.w or 0) <= 0 and not (lean and (name == "Root" or name == "Waist")) and not down then
			if m.gait and gw > 0 then
				apply(m, 0, 0, 0, gw)
				m.x, m.y, m.z, m.vx, m.vy, m.vz, m.w = 0, 0, 0, 0, 0, 0, 0
			elseif m.written then
				release(m)
			end
			m.fx, m.fy, m.fz = 0, 0, 0
			continue
		end
		if not m.w then
			release(m)
		end
		if live then
			local tx, ty, tz
			if pose then
				tx, ty, tz = pose[1], pose[2], pose[3]
				if name == "Grip" and m.w > 0 then
					tx, ty, tz = tx + 360 * math.floor((m.x - tx) / 360 + 0.5), ty + 360 * math.floor((m.y - ty) / 360 + 0.5), tz + 360 * math.floor((m.z - tz) / 360 + 0.5)
				end
				-- alive while it waits: it breathes, shifts its weight from foot to foot and rolls its hands
				if LEGS[name] then
					local side = (name == "RightHip" or name == "RightKnee") and shift or -shift
					tx += (name == "RightKnee" or name == "LeftKnee") and -3.4 * breath - 3.5 * side or 1.8 * breath + 2.4 * side
				elseif name == "Waist" then
					tx += breath * 2
					ty += shift * 3
				elseif name == "Neck" then
					ty -= shift * 3
				elseif ARMS[name] then
					local own = (name == "RightShoulder" or name == "RightElbow") and lag or lagL
					tx += own * 3.4
					tz += own * 1.2
				end
			else
				local at = real + (LEAD[name] or 0.03)
				tx, ty, tz = on(line[1], at), on(line[2], at), on(line[3], at)
			end
			if m.w <= 0 then
				m.x, m.y, m.z = tx, ty, tz -- the fade carries it in
			end
			local left = dt
			while left > 1e-5 do -- small steps keep the spring steady at any frame rate
				local h = math.min(left, 1 / 120)
				left -= h
				m.vx += ((tx - m.x) * w * w - 2 * zeta * w * m.vx) * h
				m.vy += ((ty - m.y) * w * w - 2 * zeta * w * m.vy) * h
				m.vz += ((tz - m.z) * w * w - 2 * zeta * w * m.vz) * h
				m.x += m.vx * h
				m.y += m.vy * h
				m.z += m.vz * h
			end
			m.w = math.min(1, m.w + dt * (stance and 6 or 22 * pace))
		else
			m.w = math.max(0, m.w - dt * 6.5)
		end
		busy = busy or m.w > 0
		local k = smooth(m.w)
		if LEGS[name] then
			k *= legK
		end
		local x, y, z = m.x * k, m.y * k, m.z * k
		if ARMS[name] then
			if m.w > 0 or m.gait and gw > 0 then
				override(m, m.x, m.y, m.z, k, gw)
			else
				release(m)
			end
		else
			local by = 1 - gw -- the gait leans by itself
			if name == "Root" then
				x, z = x + (st.pitch or 0) * (1 - 0.6 * k) * by, z + (st.roll or 0) * (1 - 0.6 * k) * by
			elseif name == "Waist" then
				x, z = x + (st.pitch or 0) * 0.4 * by, z + (st.roll or 0) * 0.35 * by
			end
			if down then
				local q = land * (1 - 0.7 * loc)
				x, z = x + down[1] * q, z + down[3] * q
			end
			m.fx, m.fy, m.fz = x, y, z
			apply(m, x, y, z, gw, 1 - k * gw)
			if name == "Root" then
				st.rootK = k
			end
		end
	end
	st.touched = gw > 0 or busy or lean or land > 0 or math.abs(st.oz or 0) + math.abs(st.oy or 0) > 0.02 or math.abs(st.carryYaw or 0) + math.abs(st.carryFlip or 0) > 0.5
	if not st.touched then
		for _, m in pairs(J) do
			release(m) -- hand the joints back to the default animation
		end
		st.oz, st.oy, st.tw, st.fl, st.sink = 0, 0, 0, 0, nil
		return
	end
	-- the whole body: a step in, a hop, a turn, a somersault
	local root = J.Root
	if not root or not root.joint.Parent then
		return
	end
	local z, y, turn, flip, hop = 0, 0, 0, 0, 0
	if anim then
		if own then
			local at = real + LEAD.body
			z, y, turn, flip = on(st.path.z, at), math.max(0, on(st.path.y, at)), on(st.path.yaw, at), on(st.path.flip, at)
		else
			local lt = real * st.speed
			turn = anim.spin and smooth(math.clamp(lt / anim.len / 0.85, 0, 1)) * anim.spin or 0
			if anim.lift then
				local top = anim.liftAt or 0.4
				hop = lt < top and math.sin(math.clamp(lt / top, 0, 1) * math.pi) * anim.lift or 0
			elseif anim.hover then
				hop = smooth(math.clamp(lt / 0.45, 0, 1)) * smooth(math.clamp((anim.len - lt) / 0.4, 0, 1)) * (anim.hover + math.sin(now * 3) * 0.35)
			end
		end
	end
	-- a move cut short finishes its turn instead of jumping back
	local fade = math.exp(-13 * dt)
	st.carryYaw, st.carryFlip = ((st.carryYaw or 0) + 180) % 360 - 180, ((st.carryFlip or 0) + 180) % 360 - 180
	st.carryYaw *= fade
	st.carryFlip *= fade
	st.tw, st.fl = turn + st.carryYaw, flip + st.carryFlip
	local quick = 1 - math.exp(-(anim and 34 or 12) * dt)
	st.oz = (st.oz or 0) + (z * (1 - 0.6 * loc) - (st.oz or 0)) * quick
	st.oy = (st.oy or 0) + (y - (st.oy or 0)) * quick
	local up = st.oy + hop
	local sink = 0
	local own_ = gw > 0 and gait or nil
	local offX, offZ = 0, 0
	if own_ then
		-- the whole leg as it now stands, under a pelvis that hangs where the gait has it
		local legs = math.max(J.RightHip.w and smooth(J.RightHip.w) * legK or 0, J.LeftHip.w and smooth(J.LeftHip.w) * legK or 0)
		local stay = (1 - legs) * gw
		local trunk = root.rot * root.joint.Transform.Rotation * root.rot:Inverse()
		local pivot = root.b
		local pr, sr = ankleOf(J, "Right", trunk, pivot)
		local pl, sl = ankleOf(J, "Left", trunk, pivot)
		local yr, yl = pr.Y - J.RightHip.rest, pl.Y - J.LeftHip.rest
		local base = own_.off.Y * stay
		local low = math.min(yr, yl) + base
		local free = 1 - math.max(own_.air, math.clamp(up / 0.7, 0, 1))
		-- a foot of the run may be off the ground; one of a fighting pose stands
		local want = -(low - own_.low * stay) * free * math.max(1 - loc, legs, land)
		local had = st.sink or want
		sink = want > had and want or had + (want - had) * (1 - math.exp(-24 * dt))
		st.sink = sink
		sink += base
		offX, offZ = own_.off.X * stay, own_.off.Z * stay
		for side, q in pairs({ Right = { yr, sr }, Left = { yl, sl } }) do
			local ankle, L = J[side .. "Ankle"], own_.legs[side]
			if ankle and ankle.joint.Parent then
				local high = math.clamp((q[1] + sink + up) / 0.9, 0, 1)
				local tilt = L.tilt * stay - 30 * high * (1 - stay)
				local flat = CFrame.fromEulerAnglesYXZ(rad(tilt), L.toe * stay, 0)
				local r = q[2]:Inverse() * flat
				local axis, ang = r:ToAxisAngle()
				if ang > math.pi then
					axis, ang = -axis, 2 * math.pi - ang
				end
				if ang ~= ang or axis.Magnitude < 0.5 then
					r = CFrame.identity
				elseif ang > rad(58) then
					r = CFrame.fromAxisAngle(axis, rad(58))
				end
				local t = (ankle.rot:Inverse() * r * ankle.rot):Lerp(ankle.joint.Transform, 1 - gw)
				if not (ankle.written and ankle.joint.Transform == ankle.written) then
					ankle.anim = ankle.joint.Transform
				end
				ankle.joint.Transform = t
				ankle.written = t
			end
		end
	end
	local pr, restR, pitchR, rollR = footOf(J, "Right")
	local pl, restL, pitchL, rollL = footOf(J, "Left")
	if pr and pl and not own_ then
		local rr = CFrame.fromEulerAnglesYXZ(rad(root.fx or 0), 0, rad(root.fz or 0))
		local yr, yl = (rr * pr).Y - restR, (rr * pl).Y - restL
		local low = math.min(yr, yl)
		local ground = (1 - loc) * (1 - math.clamp(up / 0.7, 0, 1))
		-- when the weight goes from one foot to the other the body does not jump with it (but never sinks below the lower one)
		local want = -low * ground
		local had = st.sink or want
		sink = want > had and want or had + (want - had) * (1 - math.exp(-24 * dt))
		st.sink = sink
		for side, q in pairs({ Right = { yr, pitchR, rollR }, Left = { yl, pitchL, rollL } }) do
			local ankle = J[side .. "Ankle"]
			if ankle and ankle.joint.Parent then
				local on = math.clamp(1 - (q[1] - low) / 0.5, 0, 1) * ground
				local ax = -((root.fx or 0) + q[2]) * on - 22 * (1 - on) * math.min(1, math.abs(q[2]) / 60) * (1 - loc)
				apply(ankle, math.clamp(ax, -52, 58), 0, math.clamp(-((root.fz or 0) + q[3]) * on, -34, 34))
			end
		end
	end
	local rise = up + sink
	if own_ or math.abs(rise) + math.abs(st.oz) + math.abs(st.tw) + math.abs(st.fl) > 0.01 then
		local cur = root.joint.Transform
		local base = (root.written and cur == root.written) and root.anim or cur
		-- keep what the pose already did to this joint: this comes on top of it
		local r = CFrame.new(offX, rise, offZ) * CFrame.new(0, 0, -st.oz) * CFrame.Angles(0, rad(st.tw), 0) * CFrame.Angles(rad(st.fl), 0, 0)
		local tr = (root.rot:Inverse() * r * root.rot) * cur
		root.joint.Transform = tr
		root.anim = base
		root.written = tr
	end
end

RunService.PreSimulation:Connect(function(dt)
	local now = os.clock()
	dt = math.min(dt, 0.05)
	for char, st in pairs(states) do
		if not char.Parent then
			states[char] = nil
			continue
		end
		step(char, st, dt, now)
		if st.after then
			st.after(st, dt, now)
		end
	end
end)

function CharAnim.Attach(char)
	if states[char] then
		return
	end
	local joints = collect(char)
	states[char] = { joints = joints, speed = 1, start = 0, ph = math.random() * 6, gait = Gait.New(joints) }
end

-- Whose carriage this body takes on: the guardian's (its look, for one whose evolutions differ).
function CharAnim.Carry(char, style)
	local st = states[char]
	if st then
		st.style = Gait.Styles[style] and style or "default"
		st.stance = nil
	end
end

-- A thing too long for a wrist: the grip becomes a joint of its own, and how far the other hand is on it too. home = how it
-- hangs in a hand at rest. Returns a function that gives its turn in the hand and the weight of the second hand (0 .. 1).
function CharAnim.Wield(char, on, home)
	local st = states[char]
	if not st then
		return nil
	end
	if not on then
		st.joints.Grip, st.joints.Two = nil, nil
		return nil
	end
	home = home or CFrame.identity
	st.joints.Grip = { joint = { Parent = true, Transform = home }, rot = CFrame.identity, a = Vector3.zero, b = Vector3.zero, home = home }
	st.joints.Two = { joint = { Parent = true, Transform = CFrame.identity }, rot = CFrame.identity, a = Vector3.zero, b = Vector3.zero, home = CFrame.identity }
	local grip = st.joints.Grip
	return function()
		return grip.joint.Transform, st, CharAnim.TwoHands(char)
	end
end
-- (for the tests)
function CharAnim.Raw(char)
	return states[char].joints.Grip
end
-- How much both hands are on it (0 .. 1).
function CharAnim.TwoHands(char)
	local two = states[char] and states[char].joints.Two
	return two and math.clamp((two.x or 0) / 100, 0, 1) * smooth(two.w or 0) or 0
end

-- An arm goes where a point is (the second hand on a grip): shoulder and elbow are turned as little as it takes. k: 0 .. 1
local function turnTo(from, to) -- the smallest turn that brings one direction onto the other
	local axis = from:Cross(to)
	local s, c = axis.Magnitude, from:Dot(to)
	if s < 1e-4 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(axis / s, math.atan2(s, c))
end
function CharAnim.Reach(char, side, point, k, more)
	local st = states[char]
	local J = st and st.joints
	local sh, el, wr = J and J[side .. "Shoulder"], J and J[side .. "Elbow"], J and J[side .. "Wrist"]
	if not (sh and el and wr and sh.joint.Parent and el.joint.Parent) or k < 0.01 then
		return
	end
	local trunk, upper, lower = CharAnim.At(char, "Waist"), CharAnim.At(char, side .. "Shoulder"), CharAnim.At(char, side .. "Elbow")
	if not (trunk and upper and lower) then
		return
	end
	local S = (trunk * sh.joint.C0).Position
	local E = (upper * el.joint.C0).Position
	local H = (lower * wr.joint.C0).Position
	local a, b = (E - S).Magnitude, (H - E).Magnitude + (more or 0.12)
	local to = point - S
	local d = math.clamp(to.Magnitude, math.abs(a - b) + 0.06, a + b - 0.03)
	-- farther than the arm is long: it lets go rather than being pulled out
	k *= 1 - math.clamp((to.Magnitude - (a + b)) / 0.9, 0, 1)
	local dir = to.Magnitude > 1e-3 and to.Unit or trunk.LookVector
	-- the elbow stays on the side it is on, and rather low
	local pole = (E - S) - dir * (E - S):Dot(dir) - trunk.UpVector * 0.25 * a
	pole -= dir * pole:Dot(dir)
	pole = pole.Magnitude > 1e-3 and pole.Unit or -trunk.UpVector
	local along = (a * a + d * d - b * b) / (2 * d)
	local out = math.sqrt(math.max(0, a * a - along * along))
	local E2 = S + dir * along + pole * out
	local H2 = S + dir * d
	local r1 = turnTo((E - S).Unit, (E2 - S).Unit)
	local up2 = r1 * upper.Rotation
	local fore = r1 * (H - E).Unit
	local low2 = turnTo(fore, (H2 - E2).Unit) * r1 * lower.Rotation
	local function set(m, parent, world)
		local t = (parent.Rotation * m.joint.C0.Rotation):Inverse() * world * m.joint.C1.Rotation
		if m.written ~= m.joint.Transform then
			m.anim = m.joint.Transform
		end
		t = m.joint.Transform:Lerp(CFrame.new(m.joint.Transform.Position) * t.Rotation, k)
		m.joint.Transform = t
		m.written = t
	end
	set(sh, trunk, up2)
	set(el, CharAnim.At(char, side .. "Shoulder"), low2)
end

-- Both hands on one grip. Arms are short and shoulders are wide: the weapon comes to where both of them reach it, and then both
-- arms go there. cf = the weapon in the first hand (side), second = where on it the other hand belongs (near = on a shaft: anywhere
-- between the two). Returns where it is now.
function CharAnim.Both(char, side, cf, second, k, near, slid)
	if near and slid then -- (the first hand is not at the middle of it now)
		near, second = near + slid, second + slid
	end
	local st = states[char]
	local J = st and st.joints
	local other = side == "Right" and "Left" or "Right"
	local trunk = CharAnim.At(char, "Waist")
	local hand, far = CharAnim.At(char, side .. "Wrist"), CharAnim.At(char, other .. "Wrist")
	if not trunk or not hand or not far then
		return cf
	end
	local function arm(s)
		local sh, el, wr = J[s .. "Shoulder"], J[s .. "Elbow"], J[s .. "Wrist"]
		return (trunk * sh.joint.C0).Position, ((el.joint.C0.Position - sh.joint.C1.Position).Magnitude + (wr.joint.C0.Position - el.joint.C1.Position).Magnitude) * 0.985
	end
	local s1, l1 = arm(side)
	local s2, l2 = arm(other)
	local wrist = (hand * J[side .. "Wrist"].joint.C1).Position
	local from = wrist - cf.Position -- the wrist as the weapon sees it
	local p = cf.Position
	local d = cf.UpVector * second
	local up = cf.UpVector
	for _ = 1, 6 do
		-- not into the chest
		local q = trunk:PointToObjectSpace(p)
		if q.Z > -0.85 and math.abs(q.X) < 1 and q.Y < 0.9 and q.Y > -1.4 then
			p = trunk * Vector3.new(q.X, q.Y, -0.85)
		end
		-- the other hand slides along a shaft to where it is needed; on a hilt it has its place
		if near then
			d = up * math.clamp((far.Position - p):Dot(up), near, second)
		end
		local b = p + d - s2
		if b.Magnitude > l2 + 0.1 then
			if near then
				-- (nearest to the shoulder along the shaft, but the hands stay apart)
				d = up * math.clamp((s2 - p):Dot(up), near, math.max(near, d:Dot(up)))
				b = p + d - s2
			end
			if b.Magnitude > l2 + 0.1 then
				p -= b.Unit * (b.Magnitude - l2 - 0.1)
			end
		end
		local a = p + from - s1
		if a.Magnitude > l1 then
			p -= a.Unit * (a.Magnitude - l1)
		end
	end
	local shift = (p - cf.Position) * k
	cf += shift
	if shift.Magnitude > 0.01 then
		CharAnim.Reach(char, side, wrist + shift, 1, 0)
		-- and the hand keeps its hold: the wrist gives
		local fore, m = CharAnim.At(char, side .. "Elbow"), J[side .. "Wrist"]
		if fore then
			if m.written ~= m.joint.Transform then
				m.anim = m.joint.Transform
			end
			local t = (fore.Rotation * m.joint.C0.Rotation):Inverse() * hand.Rotation * m.joint.C1.Rotation
			m.joint.Transform = CFrame.new(m.joint.Transform.Position) * t.Rotation
			m.written = m.joint.Transform
		end
	end
	CharAnim.Reach(char, other, cf.Position + d, k)
	return cf
end

-- Nothing is asked of this body: it stands, close enough to be looked at, and no move is on.
function CharAnim.Calm(char)
	local st = states[char]
	return st and st.near and not st.anim and (st.loc or 0) < 0.04 and not st.air and os.clock() > (st.stanceUntil or 0) or false
end
-- Whether a blow, or the guard after it, is on.
function CharAnim.Fighting(char)
	local st = states[char]
	return st and (st.anim ~= nil and not st.anim.idle or os.clock() < (st.stanceUntil or 0) and st.stance ~= nil) or false
end
function CharAnim.Moving(char)
	local st = states[char]
	return st and st.anim
end
-- Another weapon: the guard of the old one is forgotten.
function CharAnim.Forget(char)
	local st = states[char]
	if st then
		st.stance = nil
	end
end

-- fn(st, dt, now) runs every frame right after this body has been posed.
function CharAnim.After(char, fn)
	local st = states[char]
	if st then
		st.after = fn
	end
end

-- Where the part a joint moves will be once this pose is on it (parts themselves follow a moment later).
local UP = { RightWrist = "RightElbow", RightElbow = "RightShoulder", RightShoulder = "Waist", LeftWrist = "LeftElbow", LeftElbow = "LeftShoulder", LeftShoulder = "Waist", Neck = "Waist", Waist = "Root" }
function CharAnim.At(char, name)
	local st = states[char]
	local cf = CFrame.identity
	while name do
		local m = st and st.joints[name]
		if not m or not m.joint.Parent then
			return nil
		end
		cf = m.joint.C0 * m.joint.Transform * m.joint.C1:Inverse() * cf
		name = UP[name]
	end
	return st.rootPart and st.rootPart.CFrame * cf
end

-- What the gait knows of this body: { phase, loc (0 standing .. 1 running), air, legs, shoulder .. }
function CharAnim.Gait(char)
	local st = states[char]
	return st and (st.gw or 0) > 0 and st.gait or nil
end

function CharAnim.Detach(char)
	states[char] = nil
end

-- o (for a strike): hits = seconds at which the server's hits land, total = seconds until the body is free again,
-- follow = the move that comes next if the button stays down, style = the guardian whose stance to fall into
function CharAnim.Play(char, name, speed, o)
	local st = states[char]
	if name == "flinch" then
		if st and st.anim then
			return
		end
		name = "hurt" .. math.random(1, 3)
	end
	local anim = ANIMS[name]
	if not st or not anim then
		return
	end
	if st.anim and st.anim.ult and not anim.ult then
		return
	end
	st.carryYaw, st.carryFlip = st.tw or 0, st.fl or 0
	st.anim = anim
	st.start = os.clock()
	st.speed = speed or 1
	st.map, st.follow, st.fight, st.stop = nil, nil, o ~= nil, nil
	if anim.idle then
		st.follow = {} -- it just passes over into standing
	elseif not anim.keys[#anim.keys].p and not st.stance then
		st.follow = HOLD
	end
	if o then
		st.stance = BodyMoves.Stances[o.style] or st.stance
		local after = o.follow and ANIMS[o.follow]
		st.follow = after and after.own and after.keys[1].p or nil
		if anim.own then
			st.map = BodyMoves.Map(o.hits, anim.beats, o.total, anim.len)
		end
	end
	lay(st)
end

-- The moment a blow lands: the body stops with it.
function CharAnim.Stop(char, seconds)
	local st = states[char]
	if st and st.anim then
		st.stop = math.max(st.stop or 0, os.clock() + seconds)
		st.stopFor = st.stop - os.clock()
	end
end

function CharAnim.Busy(char)
	local st = states[char]
	return st and st.anim ~= nil and (st.anim == ANIMS.spin or st.anim == ANIMS.slam or st.anim.ult == true)
end

return CharAnim
