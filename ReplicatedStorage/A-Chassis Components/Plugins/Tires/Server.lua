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
local TiresServer = {}

function TiresServer:Init(interface: ScreenGui)
	local car = interface.Car.Value
	
	local _Tune = require(car["A-Chassis Tune"])
	local Units = require(script.Parent.Parent.Parent.Units)
	local RunService = game:GetService("RunService")
	local Players = game:GetService("Players")
	local EffectScaling = require(script.Parent.EffectScaling)

	local wheelID = {}
	local previousMaterialData = {}
	local previousSoundsData = {}
	local previousTrailsData = {}
	local previousSmokesData = {}

	local canUpdate = false
	local currentPlayer = nil :: Player

	local tuneModule = interface.TiresTune

	if not tuneModule then
		warn(script:GetFullName() .. ": Tires tune not found")
		script.Enabled = false
		return
	end

	local _WheelTune = require(tuneModule)

	local function create()
		for i, v in car.Wheels:GetChildren() do
			if not v:FindFirstChild("SmokePart") then
				v:SetAttribute("ID", i)
				wheelID[i] = v
				local caster = string.find(v.Name, "F") and _Tune.FCaster or _Tune.RCaster
				caster = (v.Name == "FR" or v.Name == "RR") and -caster or caster

				local smokePart = v:FindFirstChild("SmokePart") or v.Arm:Clone()
				smokePart.Name = "SmokePart"
				smokePart.Massless = true
				smokePart:ClearAllChildren()
				smokePart.CFrame = CFrame.new((v.CFrame * CFrame.new(0, -v.Size.Y/2, 0)).Position) * v.Arm.CFrame.Rotation
				smokePart.Parent = v

				local sa0 = Instance.new("Attachment")
				sa0.Name = "SmokePartAttachment0"
				sa0.Parent = v.Base

				local sa1 = Instance.new("Attachment")
				sa1.Name = "SmokePartAttachment1"
				sa1.Position = Vector3.new(0, v.Size.Y/2 + _Tune.AxleSize, 0)
				sa1.Parent = smokePart

				local smokePartRigidConstraint = Instance.new("RigidConstraint")
				smokePartRigidConstraint.Attachment0 = sa0
				smokePartRigidConstraint.Attachment1 = sa1
				smokePartRigidConstraint.Parent = smokePart

				for _, a in script.Parent.Assets:GetChildren() do
					if smokePart:FindFirstChild(a.Name) then continue end
					local clone = a:Clone()
					clone.Parent = smokePart
				end

				-- create trails
				local trailAttachmentPart = v:FindFirstChild("TrailAttachmentPart") or smokePart:Clone()
				trailAttachmentPart:ClearAllChildren()
				trailAttachmentPart.Name = "TrailAttachmentPart"
				trailAttachmentPart.Parent = v

				local ta0 = Instance.new("Attachment")
				ta0.Name = "TrailPartAttachment0"
				ta0.Position = Vector3.new(0, -v.Size.Y/2, 0)
				ta0.Parent = v.Arm

				local ta1 = Instance.new("Attachment")
				ta0.Name = "TrailPartAttachment1"
				ta1.Parent = trailAttachmentPart

				local tapalign = Instance.new("AlignPosition")
				tapalign.ReactionForceEnabled = true
				tapalign.RigidityEnabled = true
				tapalign.Attachment0 = ta0
				tapalign.Attachment1 = ta1
				tapalign.Parent = trailAttachmentPart

				local tapOrientation = Instance.new("AlignOrientation")
				tapOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
				tapOrientation.Attachment0 = ta1
				tapOrientation.MaxTorque = math.huge
				tapOrientation.RigidityEnabled = true
				tapOrientation.Parent = trailAttachmentPart

				local a0 = Instance.new("Attachment")
				a0.Name = "TrailAttachment0"
				a0.Parent = trailAttachmentPart

				local a1 = Instance.new("Attachment")
				a1.Name = "TrailAttachment1"
				a1.Parent = trailAttachmentPart

				if _WheelTune.TireFlex ~= "Disabled" then				
					local collision = v:FindFirstChild("Collision") or Instance.new("Part")
					collision.Name = "Collision"
					collision.CanCollide = false -- False for now until we create everything else
					collision.CFrame = v.CFrame
					collision.Transparency = _WheelTune.ShowTF and .5 or 1
					collision.Shape = v.Shape
					collision.Size = v.Size
					collision.CollisionGroup = v.CollisionGroup
					collision.CustomPhysicalProperties = v.CustomPhysicalProperties

					for _, a in v:GetNoCollisionConstraints() do
						if a.Part0 == v then a.Part0 = collision end
						if a.Part1 == v then a.Part1 = collision end
					end

					local model = v:FindFirstChild("CollisionModel")
					if model then
						for _, a in model:GetDescendants() do
							if not a:IsA("BasePart") then continue end
							local weld = a:FindFirstChild("Weld")
							if not (weld and weld.Part1 == v) then continue end
							weld.Part1 = collision
						end
					end

					local collisionCenterAttach = Instance.new("Attachment")
					collisionCenterAttach.Name = "CollisionCenterAttach"
					collisionCenterAttach.Orientation = v["AB"].Orientation

					local collisionGrav = Instance.new("VectorForce")
					collisionGrav.Name = "#GRAVCOMP"
					collisionGrav.RelativeTo = Enum.ActuatorRelativeTo.World
					collisionGrav.Attachment0 = collisionCenterAttach
					collisionGrav.Force = Vector3.new(0, _Tune.GravComp > 0 and collision.Mass*(workspace.Gravity-_Tune.GravComp) or 0, 0)

					local front = string.find(v.Name, "F")
					local tireThickness = (front and _WheelTune.FTireThickness or _WheelTune.RTireThickness) / Units.Length_mm
					local springAttachmentOffset = tireThickness + 1

					-- Limits compression distance
					local limiter = Instance.new("RopeConstraint")
					limiter.Name = "Limiter"
					limiter.Color = BrickColor.Yellow()
					limiter.Visible = _WheelTune.ShowTF
					limiter.Attachment0 = collisionCenterAttach
					limiter.Attachment1 = v["AB"]
					limiter.Length = tireThickness

					-- Removes lateral movement
					local planeLimiter = Instance.new("PlaneConstraint")
					planeLimiter.Attachment0  = v["AB"]
					planeLimiter.Attachment1 = collisionCenterAttach

					local collisionPositionAlignment = Instance.new("AlignPosition")
					collisionPositionAlignment.Name = "CollisionPositionAlignment"
					collisionPositionAlignment.ReactionForceEnabled = true

					local collisionOrientationAlignment = Instance.new("AlignOrientation")
					collisionOrientationAlignment.Name = "CollisionOrientationAlignment"
					collisionOrientationAlignment.RigidityEnabled = true
					collisionOrientationAlignment.ReactionTorqueEnabled = true
					collisionOrientationAlignment.Attachment0 = collisionCenterAttach
					collisionOrientationAlignment.Attachment1 = v["AB"]

					if _WheelTune.TireFlex == "Position" then
						collisionPositionAlignment.Attachment0 = v["AB"]
						collisionPositionAlignment.Attachment1 = collisionCenterAttach
						collisionPositionAlignment.ForceLimitMode = Enum.ForceLimitMode.Magnitude
						collisionPositionAlignment.ForceRelativeTo = Enum.ActuatorRelativeTo.World
						collisionPositionAlignment.Responsiveness = 200
						collisionPositionAlignment.MaxVelocity = 10
						
						ta0.Parent = collision
						ta0.Position = Vector3.zero
						ta1.Position = Vector3.new(0, v.Size.Y/2, 0)
					elseif _WheelTune.TireFlex == "Spring" then			
						local collisionArm = v.Arm:Clone()
						collisionArm.Name = "CollisionArm"
						collisionArm.Massless = true
						collisionArm:ClearAllChildren()
						collisionArm.Parent = v
						
						ta0.Parent = collisionArm

						local collisionArmCenterAttach = collisionCenterAttach:Clone()
						collisionArmCenterAttach.Name = "CollisionArmCenterAttach"
						collisionArmCenterAttach.Parent = collisionArm

						local wheelArmCenterAttach = collisionArmCenterAttach:Clone()
						wheelArmCenterAttach.Name = "WheelArmCenterAttach"
						wheelArmCenterAttach.Parent = v.Arm

						local armGrav = collisionGrav:Clone()
						armGrav.Attachment0 = collisionArmCenterAttach
						armGrav.Force = Vector3.new(0, _Tune.GravComp > 0 and collisionArm.Mass*(workspace.Gravity-_Tune.GravComp) or 0, 0)
						armGrav.Parent = collisionArm

						collisionPositionAlignment.RigidityEnabled = true
						collisionPositionAlignment.Attachment0 = collisionCenterAttach
						collisionPositionAlignment.Attachment1 = collisionArmCenterAttach

						-- I decided to use cardinal directions for no particular reason
						-- Four springs are used. After calculating the stiffness of each spring
						-- based on compression distance, it turns out the springs combine
						-- to provide a simple 4kx of centering force in each direction.
						-- Change these to progressive springs later for a non-linear effect

						local northAttach = Instance.new("Attachment")
						northAttach.Name = "NorthAttach"
						northAttach.Position = Vector3.new(0, -springAttachmentOffset, 0)
						northAttach.Parent = collisionArm

						local eastAttach = Instance.new("Attachment")
						eastAttach.Name = "EastAttach"
						eastAttach.Position = Vector3.new(0, 0, springAttachmentOffset)
						eastAttach.Parent = collisionArm

						local westAttach = Instance.new("Attachment")
						westAttach.Name = "WestAttach"
						westAttach.Position = Vector3.new(0, 0, -springAttachmentOffset)
						westAttach.Parent = collisionArm

						local southAttach = Instance.new("Attachment")
						southAttach.Name = "SouthAttach"
						southAttach.Position = Vector3.new(0, springAttachmentOffset, 0)
						southAttach.Parent = collisionArm
						
						local mesh = v:FindFirstChildWhichIsA("SpecialMesh")
						local size = v.Size
						if mesh then
							size *= mesh.Scale
						end
						local sizeX = size.X

						local northSpring = Instance.new("SpringConstraint")
						northSpring.Name = "NorthSpring"
						northSpring.Color = BrickColor.Black()
						northSpring.Radius = 0
						northSpring.Visible = _WheelTune.ShowTF
						northSpring.Damping = (front and _WheelTune.FTireDamping or _WheelTune.RTireDamping)
						northSpring.Enabled = false -- Enable this later to prevent loading instability
						northSpring.Stiffness = (front and _WheelTune.FPressureForce or _WheelTune.RPressureForce) * 250 * Units.Force_N * sizeX -- F = 4kx defines k = 1/4 * F/x or 1/4 * 1000 * pascals = 250 * kPa
						northSpring.FreeLength = springAttachmentOffset
						northSpring.Attachment0 = wheelArmCenterAttach
						northSpring.Attachment1 = northAttach

						local eastSpring = northSpring:Clone()
						eastSpring.Name = "EastSpring"
						eastSpring.Attachment1 = eastAttach

						local westSpring = northSpring:Clone()
						westSpring.Name = "WestSpring"
						westSpring.Attachment1 = westAttach

						local southSpring = northSpring:Clone()
						southSpring.Name = "SouthSpring"
						southSpring.Attachment1 = southAttach


						local armOrientationAlignment = Instance.new("AlignOrientation")
						armOrientationAlignment.Name = "ArmOrientationAlignment"
						armOrientationAlignment.RigidityEnabled = true
						armOrientationAlignment.ReactionTorqueEnabled = true
						armOrientationAlignment.Attachment0 = collisionArmCenterAttach
						armOrientationAlignment.Attachment1 = wheelArmCenterAttach

						northSpring.Parent = collisionArm
						eastSpring.Parent = collisionArm
						westSpring.Parent = collisionArm
						southSpring.Parent = collisionArm
						armOrientationAlignment.Parent = collisionArm

						northSpring.Enabled = true
						eastSpring.Enabled = true
						westSpring.Enabled = true
						southSpring.Enabled = true
					end

					-- Setting parents after writing all other properties 
					-- and instances prevents the car from
					-- flinging upward when a player is near it (network ownership issues)


					collision.Parent = v
					collisionCenterAttach.Parent = collision
					collisionGrav.Parent = collision
					limiter.Parent = collision
					planeLimiter.Parent = collision
					collisionPositionAlignment.Parent = collision
					collisionOrientationAlignment.Parent = collision

					v.CanCollide = false
					collision.CanCollide = not model
				end

				local TAPRayParams = RaycastParams.new()
				TAPRayParams.FilterType = Enum.RaycastFilterType.Exclude
				TAPRayParams.FilterDescendantsInstances = {car}

				if _WheelTune.TireMarkTransparencyLevels > 0 then
					for m = 1, 4 do
						for i = 1, _WheelTune.TireMarkTransparencyLevels do
							local name = "Trail"..((m==1 and "road") or (m==2 and "snow") or (m==3 and "sand") or (m==4 and "dirt") or "") .. i
							local trail = smokePart:FindFirstChild(name) or Instance.new("Trail")
							trail.Name = name
							trail.Transparency = NumberSequence.new(_WheelTune.TireMarkTransparency)
							trail.Texture = "rbxassetid://14987871952"
							trail.TextureMode = Enum.TextureMode.Static
							trail.Lifetime = 20
							trail.Enabled = false
							trail.Attachment0 = a0
							trail.Attachment1 = a1
							trail:SetAttribute("stress", i/_WheelTune.TireMarkTransparencyLevels)
							if m == 1 then
								trail.Color = ColorSequence.new(Color3.new(0, 0, 0))
							elseif m == 2 then
								trail.Color = ColorSequence.new(Color3.fromRGB(205, 250, 255))
							elseif m == 3 then
								trail.Color = ColorSequence.new(Color3.fromRGB(255, 241, 136))
							else
								trail.Color = ColorSequence.new(Color3.fromRGB(255, 173, 102))
							end
							trail.Parent = smokePart
						end
					end
				end

			end
		end
	end

	local materialID = {
		"road", "dirt", "sand", "snow"
	}

	local function update(player, packet)
		if not canUpdate or player ~= currentPlayer then return end

		local wheel, materialType, smokeStress, rayNormal =
			wheelID[buffer.readu8(packet, 0)],
			materialID[buffer.readu8(packet, 1)] or "",
			buffer.readu8(packet, 2)/255,
			Vector3.new(buffer.readi8(packet, 3)/127, buffer.readi8(packet, 4)/127, buffer.readi8(packet, 5)/127)

		if not wheel or not wheel.Parent then return end
		
		-- Set smokepart data
		local smokePart = wheel:FindFirstChild("SmokePart")
		if not smokePart then return end

		local materialChanged = previousMaterialData[wheel] ~= materialType
		previousMaterialData[wheel] = materialType

		local currentSound = previousSoundsData[wheel]
		local currentSmoke = previousSmokesData[wheel]
		if materialChanged then
			if currentSound then
				currentSound.Playing = false
			end
			if currentSmoke then
				currentSmoke.Enabled = false
			end
			currentSound = smokePart:FindFirstChild("Sound_" .. materialType)
			currentSmoke = smokePart:FindFirstChild("Smoke_" .. materialType)
			previousSoundsData[wheel] = currentSound
			previousSmokesData[wheel] = currentSmoke
		end
		for _, d in smokePart:GetChildren() do
			if d.ClassName ~= "Trail" then continue end
			if materialType ~= "" and string.find(d.Name, materialType) and d:GetAttribute("stress") < EffectScaling:ScaleTrailStress(smokeStress) and rayNormal then
				d.Enabled = true
			else
				d.Enabled = false
			end
		end
		if currentSound then
			-- Sound
			if not currentSound.Playing then
				currentSound.TimePosition = Random.new():NextNumber() * currentSound.TimeLength --avoid overlapping sounds
			end
			currentSound.Playing = true
			currentSound.Volume = EffectScaling:ScaleVolume(smokeStress)
			currentSound.PlaybackSpeed = EffectScaling:ScalePitch(smokeStress)
			local tremolo = currentSound:FindFirstChildWhichIsA("TremoloSoundEffect")
			if tremolo then
				local lateralDiff = (math.abs(wheel.Velocity:Dot(wheel.CFrame.RightVector))/wheel.Velocity.Magnitude)
				tremolo.Depth = EffectScaling:ScaleTremolo(lateralDiff)
			end
		end
		if currentSmoke then
			-- Smoke
			currentSmoke.Enabled = true
			currentSmoke.Rate = EffectScaling:ScaleRate(smokeStress)
		end
		local compression = 1
		if wheel:FindFirstChild("Collision") then
			compression = EffectScaling:ScaleCompression((wheel.Position-wheel.Collision.Position).Magnitude)
		end

		local trailAttachmentPart = wheel:FindFirstChild("TrailAttachmentPart")
		if trailAttachmentPart and smokeStress > 0.05 then
			local mesh = wheel:FindFirstChildWhichIsA("SpecialMesh")
			local size = wheel.Size
			if mesh then
				size *= mesh.Scale
			end
			local sizeX = size.X

			trailAttachmentPart.TrailAttachment0.Position = Vector3.new(EffectScaling:ScaleWidth(sizeX, compression), .05, 0)
			trailAttachmentPart.TrailAttachment1.Position = Vector3.new(-EffectScaling:ScaleWidth(sizeX, compression), .05, 0)
			trailAttachmentPart.AlignOrientation.CFrame = CFrame.lookAt(smokePart.Position, (smokePart.CFrame * CFrame.new(0, 0, -5 + math.min(wheel.Velocity.Magnitude, 5))).Position+wheel.Velocity, rayNormal or smokePart.CFrame.UpVector)
		end

		smokePart.SmokePartAttachment1.Position = Vector3.new(0, wheel.Size.Y/2 + _Tune.AxleSize, 0)
	end

	local function stop()
		if not car or not car.Parent then return end

		local wheelsFolder = car:FindFirstChild("Wheels")
		if not wheelsFolder then return end

		for _, wheel in next, wheelsFolder:GetChildren() do
			if not wheel:IsA("BasePart") then continue end
			local smokePart = wheel:FindFirstChild("SmokePart")
			if not smokePart then continue end

			for _, d in next, smokePart:GetChildren() do
				if d:IsA("Sound") then d.Playing = false end
				if d:IsA("ParticleEmitter") then d.Enabled = false end
				if d:IsA("Trail") then d.Enabled = false end
			end
		end
	end

	car.Friction.OnServerEvent:Connect(update)
	car.DriveSeat.ChildAdded:Connect(function(child)
		if child.Name == "SeatWeld" and child:IsA("Weld") then
			currentPlayer = Players:GetPlayerFromCharacter(child.Part1.Parent) :: Player
			canUpdate = true
		end
	end)
	car.DriveSeat.ChildRemoved:Connect(function(child)
		if child.Name == "SeatWeld" and child:IsA("Weld") then
			currentPlayer = nil
			canUpdate = false
			stop()
		end
	end)

	create()
end

return TiresServer
