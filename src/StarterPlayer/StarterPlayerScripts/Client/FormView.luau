-- StarterPlayer.StarterPlayerScripts.Client.FormView (ModuleScript)
-- A guardian in one of its five forms, alive in a viewport: breathing, turning, wearing what the form gives it,
-- and showing the strike that form learns. Used by the Awaken window and by the awakening scene.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Cosmetics = require(script.Parent.Cosmetics)
local Portrait = require(script.Parent.Portrait)
local Rig = require(script.Parent.Rig)

local FormView = {}

-- opts: { height, look = Vector3 the camera aims at, dist, turn = turns by itself }
function FormView.New(parent, props, opts)
	opts = opts or {}
	local height = opts.height or 14
	local v, world, cam = Portrait.Viewport(parent, props)
	cam.FieldOfView = 32
	local api = { frame = v, cam = cam, world = world, t = 0, base = CFrame.new() }
	local rig, act, actAt
	local loose = {}
	local conn
	function api.clear()
		if rig then
			Cosmetics.Undress(rig)
			rig:kill()
			rig = nil
		end
	end
	function api.set(id, stage)
		if api.id == id and api.stage == stage and rig then
			return
		end
		api.clear()
		api.id, api.stage, act = id, stage, nil
		rig = Cosmetics.BuildGuardian(Config.Guardians[Config.GuardianIndex[id]], stage, height, world)
		loose = { Rig.Loose(rig.model, rig.joints) }
		if rig.regalia then
			table.insert(loose, Rig.Loose(rig.regalia.model))
		end
		if rig.wings then
			table.insert(loose, Rig.Loose(rig.wings.model, rig.wings.joints))
		end
		-- a faint form is small, a high one fills the frame and needs room for what it wears
		local far = opts.dist or (({ 42, 37, 38, 41, 46 })[stage])
		cam.CFrame = CFrame.lookAt(Vector3.new(0, height * 0.62, -far), Vector3.new(0, height * 0.52, 0))
	end
	-- plays the last strike of the form it shows
	function api.strike()
		if rig then
			local n = Moves.Steps(api.id, api.stage)
			act, actAt = Cosmetics.Acts[Cosmetics.ActName(Moves.Strike(api.id, api.stage, n, Config.Strike.cooldown))], api.t
		end
	end
	function api.step(dt)
		api.t += dt
		if not rig then
			return
		end
		local fwd, up = 0, 0
		if act and api.t - actAt < act.len then
			fwd, up = Cosmetics.Pose(rig, act, api.t - actAt, 1 - math.exp(-30 * dt), api.t)
		else
			act = nil
			Cosmetics.Pose(rig, nil, 0, 1 - math.exp(-8 * dt), api.t)
		end
		-- there is no ground in here: a leap stays inside the picture
		up = up > 0.1 and 0.1 + (up - 0.1) * 0.1 or up
		fwd = math.clamp(fwd, -0.3, 0.45)
		local yaw = (opts.turn == false and 0.25 or 0.5) * math.sin(api.t * 0.8)
		local cf = api.base * CFrame.Angles(0, yaw, 0) * CFrame.new(0, up * height, -fwd * height * 0.4)
		rig:put(cf)
		Cosmetics.WingsFollow(rig, cf, api.t, 0)
		Cosmetics.WearFollow(rig, cf, api.t, 0)
		for _, place in ipairs(loose) do
			place()
		end
	end
	function api.kill()
		conn:Disconnect()
		api.clear()
		v:Destroy()
	end
	conn = RunService.RenderStepped:Connect(function(dt)
		if not v.Parent then
			conn:Disconnect()
			return
		end
		if not opts.shown or opts.shown() then
			api.step(dt)
		end
	end)
	return api
end

return FormView
