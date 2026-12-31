-- @ScriptType: ModuleScript
--[[	
		             _____ _                   _     
	     /\         / ____| |                 (_)    
	    /  \ ______| |    | |__   __ _ ___ ___ _ ___ 
	   / /\ \______| |    | '_ \ / _` / __/ __| / __|
	  / ____ \     | |____| | | | (_| \__ \__ \ \__ \
	 /_/    \_\     \_____|_| |_|\__,_|___/___/_|___/
	 Version 1.7
--]]
local Aero = {}

function Aero:Init(interface: ScreenGui)
	local Tune = require(interface.AeroTune)
	
	-- Probably don't touch stuff down here
	local car = interface.Car.Value
	local values = interface.Values

	local player = game.Players.LocalPlayer
	local Units = require(script.Parent.Parent.Parent.Units)
	local RunService = game:GetService("RunService")
	local weight = car.Body["#Weight"]
	
	local _DragFactor = 1
	local toKMH = (Units.Length_mm/1000) * 3.6
	local fromKGF = 9.81*Units.Force_N
	
	local CenterValue = values.Center
	local VelocityValue = values.Velocity

	task.wait() -- Add waits to try and reduce load on the client on startup.
	-- Create our sounds, or use existing ones.
	local wind = weight:FindFirstChild("WindSound") or Instance.new("Sound")
	wind.Name = "WindSound"
	wind.RollOffMaxDistance = 100
	wind.RollOffMinDistance = 10
	wind.RollOffMode = Enum.RollOffMode.InverseTapered
	wind.Looped = true
	wind.SoundId = "rbxassetid://93035214379043"
	wind.Volume = 0
	wind.Parent = weight
	local eq = wind:FindFirstChild("EQ") or Instance.new("EqualizerSoundEffect")
	eq.Name = "EQ"
	eq.HighGain = 0
	eq.LowGain = 0
	eq.MidGain = 0
	eq.Parent = wind
	local body = weight:FindFirstChild("BodySound") or Instance.new("Sound")
	body.Name = "BodySound"
	body.RollOffMaxDistance = 100
	body.RollOffMinDistance = 10
	body.RollOffMode = Enum.RollOffMode.InverseTapered
	body.Looped = true
	body.SoundId = "rbxassetid://4471836491"
	body.Volume = 0
	body.Parent = weight

	local dragPart = Tune.UseWeight and weight or Tune.Directory.Drag
	local dfPart = Tune.UseWeight and weight or Tune.Directory.DownforceF
	local drPart = Tune.UseWeight and weight or Tune.Directory.DownforceR

	local dragAttach = dragPart:FindFirstChild("DragAttachment") or Instance.new("Attachment", dragPart)
	dragAttach.Name = "DragAttachment"
	local dfAttach = dfPart:FindFirstChild("DownforceFAttachment") or Instance.new("Attachment", dfPart)
	dfAttach.Name = "DownforceFAttachment"
	dfAttach.Position = Vector3.new(0, 0, Tune.UseWeight and -weight.Size.Z/2 or 0)
	local drAttach = drPart:FindFirstChild("DownforceRAttachment") or Instance.new("Attachment", drPart)
	drAttach.Name = "DownforceRAttachment"
	drAttach.Position = Vector3.new(0, 0, Tune.UseWeight and weight.Size.Z/2 or 0)
	local dragForce = dragPart:FindFirstChild("DragForce") or Instance.new("VectorForce", dragPart)
	dragForce.Name = "DragForce"
	dragForce.Force = Vector3.zero
	dragForce.Attachment0 = dragAttach
	dragForce.RelativeTo = Enum.ActuatorRelativeTo.World
	local dfForce = dfPart:FindFirstChild("DownforceFForce") or Instance.new("VectorForce", dfPart)
	dfForce.Name = "DownforceFForce"
	dfForce.Force = Vector3.zero
	dfForce.Attachment0 = dfAttach
	dfForce.RelativeTo = Enum.ActuatorRelativeTo.World
	local drForce = drPart:FindFirstChild("DownforceRForce") or Instance.new("VectorForce", drPart)
	drForce.Name = "DownforceRForce"
	drForce.Force = Vector3.zero
	drForce.Attachment0 = drAttach
	drForce.RelativeTo = Enum.ActuatorRelativeTo.World

	wind:Play()
	body:Play()

	-- Create our raycast parameters for slipstream.
	local aeroParams = RaycastParams.new()
	aeroParams.FilterDescendantsInstances = {car, player.Character}
	aeroParams.FilterType = Enum.RaycastFilterType.Exclude
	local aeroParamsFrom = RaycastParams.new()
	aeroParamsFrom.FilterDescendantsInstances = {}
	aeroParamsFrom.FilterType = Enum.RaycastFilterType.Exclude

	task.wait()

	-- On player leave
	local running = true
	car.DriveSeat.ChildRemoved:Connect(function(child)
		if child.Name=="SeatWeld" and child:IsA("Weld") then
			wind:Destroy()
			body:Destroy()
			dragForce.Force = Vector3.new()
			dfForce.Force = Vector3.new()
			drForce.Force = Vector3.new()
			running = false
		end
	end)

	-- Loop
	while task.wait(Tune.SimulationRate or 1/30) and running do
		local AirPressurePercent = math.exp((-9.80665 * 0.0289644 * (CenterValue.Value.Position.Y * Units.Length_mm / 1000)) / (8.3142 * ((workspace:GetAttribute("GlobalTemperature") or 22) + 273.15))) * (workspace.AirDensity/0.001)

		-- Slipstream
		_DragFactor = 1
		if Tune.UseSlipstream then
			local toRay = workspace:Raycast(weight.Position, weight.CFrame.LookVector*1000, aeroParams)
			if toRay then
				aeroParamsFrom.FilterDescendantsInstances = toRay.Instance:GetConnectedParts()
				local fromRay = workspace:Raycast(toRay.Position, -toRay.Instance.Velocity*Tune.SlipstreamTime, aeroParamsFrom)
				if fromRay and fromRay.Instance:IsDescendantOf(car) then
					_DragFactor = (1-(Tune.Slipstream/100))+(fromRay.Distance/(toRay.Instance.Velocity*Tune.SlipstreamTime).Magnitude*(Tune.Slipstream/100))
				end
			end
		end

		-- Apply forces
		local carVel = VelocityValue.Value * toKMH
		local windVel = workspace.GlobalWind * toKMH
		local diff = (carVel - windVel) * toKMH
		local objectVel = weight.CFrame:VectorToObjectSpace(carVel-windVel)

		local df = math.sign(objectVel.Z)*(objectVel.Z^2/(200)^2)*(Tune.DownforceF)*_DragFactor
		local dr = math.sign(objectVel.Z)*(objectVel.Z^2/(200)^2)*(Tune.DownforceR)*_DragFactor
		local combinedForce = -diff.Unit*diff.Magnitude^2*((Tune.Drag*Tune.DragMult)/100) * AirPressurePercent

		dfForce.Force = weight.CFrame.UpVector*df*fromKGF
		drForce.Force = weight.CFrame.UpVector*dr*fromKGF
		dragForce.Force = combinedForce*fromKGF

		-- Apply sounds
		wind.Volume = diff.Magnitude^2 * Tune.WindVolume / (200)^2
		body.Volume = diff.Magnitude^2 * Tune.BodyVolume / (200)^2
	end
end

return Aero
