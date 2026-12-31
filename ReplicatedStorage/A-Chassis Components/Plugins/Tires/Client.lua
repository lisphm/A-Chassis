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
local TiresClient = {}

function TiresClient:Init(interface: ScreenGui)
	local UserInputService = game:GetService("UserInputService")
	local HapticService = game:GetService("HapticService")
	local RunService = game:GetService("RunService")
	
	local car = interface.Car.Value
	local event = car.Friction
	local gui = interface.Tires

	local _WheelTune = require(interface.TiresTune)
	local _Tune = require(car["A-Chassis Tune"])
	local Units = require(script.Parent.Parent.Parent.Units)
	local EffectScaling = require(script.Parent.EffectScaling)
	
	local context = interface.ACInputContext
	local values = interface.Values

	local VelocityValue = values.Velocity

	local tireFlexEnabled = _WheelTune.TireFlex ~= "Disabled"
	local preferredInput = nil :: Enum.PreferredInput
	
	local running = true
	local connections = {} :: {RBXScriptConnection}
	
	-- Rumble
	local hapticStress = 0
	local hapticStressAmt = 0
	local hapticBumpAmt = 0
	
	local smallMotorSupported: boolean, largeMotorSupported: boolean
	
	-- Hide UI
	local toggledVisible, touchVisible = true, true
	local function updateUIVisiblity()
		gui.Visible = toggledVisible and touchVisible
	end

	local function updatePreferredInput(v: Enum.PreferredInput)
		preferredInput = v
		touchVisible = v ~= Enum.PreferredInput.Touch
		updateUIVisiblity()
		
		-- Also update haptics
		smallMotorSupported = HapticService:IsMotorSupported(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small)
		largeMotorSupported = HapticService:IsMotorSupported(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large)
	end
	
	context.ToggleUI.Pressed:Connect(function()
		toggledVisible = not toggledVisible
		updateUIVisiblity()
	end)

	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updatePreferredInput)
	updatePreferredInput(UserInputService.PreferredInput)

	-- Wheels Array
	local WheelData = {}

	local wheelsModel = car:FindFirstChild("Wheels")
	if not wheelsModel then
		return -- vehicle is not valid anymore (seat detached / rebuild state)
	end

	for _, v: BasePart in wheelsModel:GetChildren() do
		local data = {}
		data.Name = v.Name

		data.Object = v
		data.SmokePart = v:WaitForChild("SmokePart")
		data.Arm = v.Arm
		data.Shape = v.Shape

		data.Temperature = _WheelTune.AmbientTemp
		data.Dirt = 0
		data.Stress = 0

		data.Ray = nil
		data.Material = ""
		data.UpdateMaterial = false
		data.LateralDifference = 0

		data.ID = v:GetAttribute("ID")
		data.Mesh = v:FindFirstChildWhichIsA("SpecialMesh")
		data.VisualSize = v.Size
		
		data.CollisionModel = v:FindFirstChild("CollisionModel")
		
		if data.Mesh then
			data.VisualSize = v.Size * data.Mesh.Scale
		end

		data.isFront = string.find(v.Name, "F") and true or false
		data.isLeft = string.find(v.Name, "L") and true or false

		if tireFlexEnabled then
			data.FlexCollision = data.Object:WaitForChild("Collision")
		end
		if data.FlexCollision then
			data.FlexCollision:WaitForChild("#GRAVCOMP")
		end
		if v:FindFirstChild("SuspensionGeometry") then
			data.Spring = v.SuspensionGeometry:FindFirstChild("Spring")
		end
		if not data.Spring then
			data.Spring = v:FindFirstChild("Spring")
		end
		data.SpringForce = data.Spring.Stiffness * data.Spring.CurrentLength
		data.LastSpringForce = data.SpringForce

		WheelData[data.ID] = data
	end

	--Open/Load Heat Data
	if _WheelTune.SaveHeatData then
		local wd = car:FindFirstChild("HeatData")
		if wd then
			local t = tick()-wd.STime.Value
			for ID, data in WheelData do
				if wd:FindFirstChild(ID) then
					local front = string.find(ID, "F")
					data.Temperature = wd[ID]:GetAttribute("Temperature") - 60*t*(front and _WheelTune.FCooling or _WheelTune.RCooling)
					data.Dirt = wd[ID]:GetAttribute("Dirt")
				end
			end
		end
	end

	--Close/Store Heat Data
	table.insert(connections, car.DriveSeat.ChildRemoved:Connect(function(child)
		if child.Name == "SeatWeld" then
			-- Save heat data
			if _WheelTune.SaveHeatData then
				local wd = car:FindFirstChild("HeatData")
				if not wd then
					wd = gui.HeatData:Clone()
					wd.Parent = car
				end

				for name, data in WheelData do
					local config = wd:FindFirstChild(name) or Instance.new("Configuration")
					config.Name = name
					config.Parent = wd
					config:SetAttribute("Temperature", data.Temperature)
					config:SetAttribute("Dirt", data.Dirt)
				end

				wd.STime.Value = tick()
			end

			-- Stop smoke safely
			if _WheelTune.SmokeEffects == "Local" or _WheelTune.SmokeEffects == "All" then
				for _, data in WheelData do
					for _, d in data.SmokePart:GetChildren() do
						if data.OriginalEffects[d] then
							data.OriginalEffects[d].Parent = data.SmokePart
						end
						if d:IsA("Sound") then
							d.Playing = false
							d.SoundId = d:GetAttribute("data") or d.SoundId
						elseif d:IsA("ParticleEmitter") then
							d.Enabled = false
							d.Lifetime = d:GetAttribute("data") or d.Lifetime
						elseif d:IsA("Trail") then
							d.Enabled = false
							d.Lifetime = d:GetAttribute("data") or d.Lifetime
						end
					end
				end
			end
			
			-- Stop haptics
			if _WheelTune.Haptics then
				if smallMotorSupported then
					HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0)
				end
				if largeMotorSupported then
					HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
				end
			end
			
			-- Stop running loops
			running = false
			
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end))

	--Ray Data (Detomiks)
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {car}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	-- Changed to a LUT so table.find() is not used
	local materialSort = {
		-- Road
		CeramicTiles = "road",
		ClayRoofTiles = "road",
		Plaster = "road",
		Asphalt = "road",
		Concrete = "road",
		Pavement = "road",
		CorrodedMetal = "road",
		DiamondPlate = "road",
		Foil = "road",
		Metal = "road",
		Cardboard = "road",
		Plastic = "road",
		SmoothPlastic = "road",
		Basalt = "road",
		CrackedLava = "road",
		Granite = "road",
		Marble = "road",
		Pebble = "road",
		Rock = "road",
		Slate = "road",
		Brick = "road",
		Cobblestone = "road",
		RoofShingles = "road",
		Rubber = "road",
		Wood = "road",
		WoodPlanks = "road",

		-- Dirt
		Grass = "dirt",
		Ground = "dirt",
		LeafyGrass = "dirt",
		Mud = "dirt",

		-- Sand
		Sand = "sand",
		Limestone = "sand",
		Sandstone = "sand",

		-- Snow
		Snow = "snow",
		Glacier = "snow",
		Salt = "snow",
	}
	local materialID = {
		road = 1,
		dirt = 2,
		sand = 3,
		snow = 4,
	}

	-- Simulation
	local function simulateFriction(data)
		-- Disable if the wheel cannot physically collide
		if ((data.FlexCollision and data.FlexCollision.CanCollide == false) or (data.Object.CanCollide == false and data.FlexCollision == nil)) and data.CollisionModel == nil then
			return
		end

		local dt = 1/30

		local front = data.isFront
		local rotSpeed = math.abs(data.Object.RotVelocity:Dot(data.SmokePart.CFrame.RightVector))
		local lateralDiff = math.abs(data.Object.Velocity:Dot(data.Object.CFrame.RightVector))/data.Object.Velocity.Magnitude
		local rotLinearSpeed = rotSpeed*(data.Object.Size.Y/2)
		local speed = VelocityValue.Value.Magnitude
		local diff = math.abs(rotLinearSpeed-speed)
		
		-- Set size
		local size = data.Object.Size
		if data.Mesh then
			data.VisualSize = size * data.Mesh.Scale
		else
			data.VisualSize = size
		end
		local sizeX = data.VisualSize.X

		data.LateralDifference = lateralDiff

		local ray = nil -- This is set to whichever ray detects a collision
		local materialType = ""

		-- Rays: Two rays, one for the inside and outside of the wheel for camber support.
		if _WheelTune.TireWearOn or _WheelTune.SmokeEffects == "Local" or _WheelTune.SmokeEffects == "All" then
			local rayI = workspace:Raycast(
				data.Object.Position,
				((data.Arm.CFrame * CFrame.new(-sizeX/2, -size.Y/2, 0)).Position - data.Object.Position) * 1.1,
				rayParams)
			local rayO = workspace:Raycast(
				data.Object.Position,
				((data.Arm.CFrame * CFrame.new(sizeX/2, -size.Y/2, 0)).Position - data.Object.Position) * 1.1,
				rayParams)

			ray = rayI or rayO
			if ray then
				materialType = materialSort[ray.Material.Name]
			end
			data.Ray = ray

			if data.Material ~= materialType then
				data.UpdateMaterial = true
			end
			data.Material = materialType
		end

		-- Slip
		local vstress = (math.max(ray and diff/20 or 0, ray and materialType~="road" and materialType ~= "" and rotSpeed/50 or 0) + (front and _WheelTune.FSpeedStress or _WheelTune.RSpeedStress)*(rotLinearSpeed/(Units.Velocity_mdivs/3.6)/100))
		if ray and materialType ~= "road" and materialType ~= "" then
			local random = Random.new():NextNumber() * speed
			if random > 20 then
				data.Object.Velocity += Vector3.new(0, math.random(0, _WheelTune.DirtBumps), 0) * math.min(speed/100, 5)
			end
		end
		if vstress > 0.05 * (60/(1/dt)) and vstress > data.Stress then 
			data.Stress = math.min(data.Stress + 0.05 * (60/(1/dt)), math.min(vstress, 1))
		else
			data.Stress = math.max(data.Stress - 0.05 * (60/(1/dt)), vstress)	
		end

		-- Update dirt
		if materialType ~= "road" and materialType ~= "" then
			data.Dirt = 1
		else
			data.Dirt = math.max(data.Dirt - (front and _WheelTune.FDirtFadeRate or _WheelTune.RDirtFadeRate) * (rotSpeed/100) * (60/(1/dt)), 0)
		end

		-- Apply friction
		local materialHeatFactor = materialType ~= "road" and .01 or 1
		local currentPhysicalProperties = data.Object.CurrentPhysicalProperties
		local coldLoss = 0
		local heatLoss = 0
		if _WheelTune.TireWearOn then
			if front then
				data.Temperature = math.clamp(data.Temperature + (data.Stress*(_WheelTune.FHeating+_WheelTune.FCooling)*materialHeatFactor - _WheelTune.FCooling) * (60/(1/dt)), _WheelTune.AmbientTemp, _WheelTune.FMaxTemp)
			else
				data.Temperature = math.clamp(data.Temperature + (data.Stress*(_WheelTune.RHeating+_WheelTune.RCooling)*materialHeatFactor - _WheelTune.RCooling) * (60/(1/dt)), _WheelTune.AmbientTemp, _WheelTune.RMaxTemp)
			end
			coldLoss = front and 
				(_WheelTune.FColdStats[1] * (1/(math.exp(_WheelTune.FColdStats[2]*(data.Temperature/100-_WheelTune.FColdStats[3]))+1))) or 
				(_WheelTune.RColdStats[1] * (1/(math.exp(_WheelTune.RColdStats[2]*(data.Temperature/100-_WheelTune.RColdStats[3]))+1)))
			heatLoss = front and 
				(_WheelTune.FHotStats[1] * (-(1/(math.exp(_WheelTune.FHotStats[2]*(data.Temperature/100-_WheelTune.FHotStats[3]))+1))+1)) or 
				(_WheelTune.RHotStats[1] * (-(1/(math.exp(_WheelTune.RHotStats[2]*(data.Temperature/100-_WheelTune.RHotStats[3]))+1))+1))
		end
		local density = math.round((((_Tune.FWheelWeight-(tireFlexEnabled and _WheelTune.FTireWeight or 0))*Units.Mass_kg)/(math.pi*(size.Y/2)^2*(size.X)))*1000)/1000
		local friction = math.round(math.clamp(_WheelTune.FMaxFriction - coldLoss - heatLoss - data.Dirt*_WheelTune.FDirtLoss, 0, 2)*1000)/1000
		if not front then
			density = math.round((((_Tune.RWheelWeight-(tireFlexEnabled and _WheelTune.RTireWeight or 0))*Units.Mass_kg)/(math.pi*(size.Y/2)^2*(size.X)))*1000)/1000
			friction = math.round(math.clamp(_WheelTune.RMaxFriction - coldLoss - heatLoss - data.Dirt*_WheelTune.RDirtLoss, 0, 2)*1000)/1000
		end
		
		-- Sync tire flex collision with wheel part
		if tireFlexEnabled and data.FlexCollision then
			local flexDensity = math.round((((front and _WheelTune.FTireWeight or _WheelTune.RTireWeight)*Units.Mass_kg)/(math.pi*(size.Y/2)^2*(size.X)))*1000)/1000
			local flexCurrentPhysicalProperties = data.FlexCollision.CurrentPhysicalProperties
			if math.round(flexCurrentPhysicalProperties.Density*1000)/1000 ~= flexDensity or 
				currentPhysicalProperties.Friction ~= flexCurrentPhysicalProperties.Friction or 
				currentPhysicalProperties.Elasticity ~= flexCurrentPhysicalProperties.Elasticity or 
				currentPhysicalProperties.FrictionWeight ~= flexCurrentPhysicalProperties.FrictionWeight or 
				currentPhysicalProperties.ElasticityWeight ~= flexCurrentPhysicalProperties.ElasticityWeight then
				
				data.FlexCollision.CustomPhysicalProperties = PhysicalProperties.new(
					flexDensity,
					friction,
					currentPhysicalProperties.Elasticity,
					currentPhysicalProperties.FrictionWeight,
					currentPhysicalProperties.ElasticityWeight
				)
			end
			if data.FlexCollisionGravComp then
				data.FlexCollisionGravComp.Force = Vector3.new(0, _Tune.GravComp > 0 and data.FlexCollision.Mass*(workspace.Gravity-_Tune.GravComp) or 0, 0)
			end
			if data.ObjectGravComp then
				data.ObjectGravComp.Force = Vector3.new(0, _Tune.GravComp > 0 and data.Object.Mass*(workspace.Gravity-_Tune.GravComp) or 0, 0)
			end
			if ray and materialType == "sand" then
				data.FlexCollision:ApplyImpulseAtPosition(-data.Object.Velocity*_WheelTune.SandForce*dt, data.Object.Position)
			end
		else
			if math.round(currentPhysicalProperties.Friction*1000)/1000 ~= friction or math.round(currentPhysicalProperties.Density*1000)/1000 ~= density then
				data.Object.CustomPhysicalProperties = PhysicalProperties.new(
					density,
					friction,
					currentPhysicalProperties.Elasticity,
					currentPhysicalProperties.FrictionWeight,
					currentPhysicalProperties.ElasticityWeight
				)
			end
			if ray and materialType == "sand" then
				data.Object:ApplyImpulseAtPosition(-data.Object.Velocity*_WheelTune.SandForce*dt, data.Object.Position)
			end
		end
		
		-- Sync collision model with wheel part if applicable
		if data.CollisionModel then
			for _, v in data.CollisionModel:GetChildren() do
				v.CustomPhysicalProperties = PhysicalProperties.new(
					currentPhysicalProperties.Density,
					friction,
					currentPhysicalProperties.Elasticity,
					currentPhysicalProperties.FrictionWeight,
					currentPhysicalProperties.ElasticityWeight
				)
			end
		end

	end

	local function updateVisualEffects(data)
		-- Update UI
		if gui.Visible and gui.Tires.Visible then
			local tire = data.tireUI
			if tire then
				local front = string.find(tire.Name, "F")
				tire.First.Second.Size = UDim2.new(1, 0, math.clamp(1-(data.Temperature-40)/((front and _WheelTune.FMaxTemp or _WheelTune.RMaxTemp)-40),0,1), 0)
				tire.BackgroundColor3 = Color3.fromHSV(0, data.Stress, 1)
				tire.BackgroundTransparency = .8 - .3 * data.Stress
			end
		end
		data.Object:SetAttribute("Temperature", data.Temperature)
		data.Object:SetAttribute("Dirt", data.Dirt)

		-- Add to total stress value
		hapticStress += data.Stress
		hapticStressAmt += 1

		-- Smoke
		if _WheelTune.SmokeEffects == "Local" or _WheelTune.SmokeEffects == "All" then
			-- Set sounds and smoke
			local currentSound = data.CurrentSound
			local currentSmoke = data.CurrentSmoke

			-- Cancel previous sounds once the material changes and sets the UpdateMaterial property false
			if data.UpdateMaterial then
				if currentSound then
					currentSound.Playing = false
				end
				if currentSmoke then
					currentSmoke.Enabled = false
				end
				currentSound = data.Sounds[data.Material]
				currentSmoke = data.Smokes[data.Material]
				data.CurrentSound = currentSound
				data.CurrentSmoke = currentSmoke
			end

			-- Set Trails
			local smokeStress = math.clamp(data.Stress - _WheelTune.SmokeStressOffset/100, 0, 1)
			local trailStress = math.floor(EffectScaling:ScaleTrailStress(smokeStress) * _WheelTune.TireMarkTransparencyLevels)
			if data.Trails[data.Material] then
				for i = 1, (trailStress > data.TrailStress and trailStress or data.TrailStress) do
					data.Trails[data.Material][i].Enabled = trailStress >= i
				end
			end

			-- Disable trails for the previous material when updating
			if data.UpdateMaterial and data.CurrentTrail then
				for i = 1, _WheelTune.TireMarkTransparencyLevels do
					data.CurrentTrail[i].Enabled = false
				end
			end
			data.CurrentTrail = data.Trails[data.Material]
			data.TrailStress = trailStress

			data.UpdateMaterial = false

			-- Run effects
			if currentSound then
				-- Sound
				if not currentSound.Playing then
					currentSound.TimePosition = Random.new():NextNumber() * currentSound.TimeLength --avoid overlapping sounds
				end
				currentSound.Playing = true
				currentSound.Volume = EffectScaling:ScaleVolume(smokeStress)
				currentSound.PlaybackSpeed = EffectScaling:ScalePitch(smokeStress)
				local tremolo = currentSound:GetAttribute("HasTremolo") and currentSound.TremoloSoundEffect
				if tremolo then
					tremolo.Depth = EffectScaling:ScaleTremolo(data.LateralDifference)
				end
			end
			if currentSmoke then
				-- Smoke
				currentSmoke.Enabled = true
				currentSmoke.Rate = EffectScaling:ScaleRate(smokeStress)
			end
			local compression = 1
			if data.Collision then
				compression = EffectScaling:ScaleCompression((data.Object.Position - data.Collision.Position).Magnitude)
			end
			
			local trailAttachmentPart = data.TrailAttachmentPart
			if trailAttachmentPart and smokeStress > 0.05 then
				local sizeX = data.VisualSize.X
				
				trailAttachmentPart.TrailAttachment0.Position = Vector3.new(EffectScaling:ScaleWidth(sizeX, compression), .05, 0)
				trailAttachmentPart.TrailAttachment1.Position = Vector3.new(-EffectScaling:ScaleWidth(sizeX, compression), .05, 0)
				trailAttachmentPart.AlignOrientation.CFrame = CFrame.lookAt(data.SmokePart.Position, (data.SmokePart.CFrame * CFrame.new(0, 0, -5 + math.min(data.Object.Velocity.Magnitude, 5))).Position+data.Object.Velocity, data.Ray and data.Ray.Normal or data.SmokePart.CFrame.UpVector)
			end
		end
	end

	local function simulateTireFlex(data, dt)
		if not (tireFlexEnabled and data.FlexCollision) then return end
		data.FlexCollisionAlignPosition.MaxForce = ((data.isFront and _WheelTune.FPressureForce or _WheelTune.RPressureForce) * 1000) * (data.VisualSize.X * Units.Length_mm/1000)^_WheelTune.TireWidthExp * math.abs((data.FlexCollision.Position - data.Object.Position).Magnitude * Units.Length_mm/1000)^_WheelTune.CompressionExp * _WheelTune.ForceConstant * Units.Force_N
		-- Convert pascals to kilo-pascals, adjust for width of the tire, multiply by tire compression length, convert to Roblox Force Units
	end
	
	local function updateCollisionHaptics(data)
		-- Suspension rumble
		data.SpringForce = data.Spring.Stiffness * data.Spring.CurrentLength

		local diff = data.SpringForce - data.LastSpringForce
		if diff > 100 then
			hapticBumpAmt += 1
		end

		data.LastSpringForce = data.SpringForce
	end

	-- Runtime Loops
	local numWheels = 0
	for _, v in WheelData do
		numWheels = numWheels + 1
	end
	for _, data in WheelData do
		-- Replicate effects to the client
		data.Sounds = {}
		data.Trails = {
			road = {},
			dirt = {},
			snow = {},
			sand = {}
		}
		data.Smokes = {}
		data.OriginalEffects = {}
		if _WheelTune.SmokeEffects == "Local" or _WheelTune.SmokeEffects == "All" then
			for _, v in data.SmokePart:GetChildren() do
				if not (v:IsA("Trail") or v:IsA("ParticleEmitter") or v:IsA("Sound")) then continue end

				local effectType = (string.find(v.Name, "road") and "road") or (string.find(v.Name, "sand") and "sand") or (string.find(v.Name, "dirt") and "dirt") or (string.find(v.Name, "snow") and "snow")
				local effect = v
				if _WheelTune.SmokeEffects == "Local" then
					v.Name = "Local_"..v.Name
				else
					if not string.find(v.Name, "Local_") then
						local existingEffect = data.SmokePart:FindFirstChild("Local_"..v.Name)
						if not existingEffect then
							local new = v:Clone()
							new.Name = "Local_"..v.Name
							new.Parent = data.SmokePart

							effect = new
						else
							effect = existingEffect
						end

						data.OriginalEffects[effect] = v
						v.Parent = nil
					end
				end
				if v:IsA("Trail") then
					data.Trails[effectType][math.round(v:GetAttribute("stress")*_WheelTune.TireMarkTransparencyLevels)] = effect
				elseif v:IsA("ParticleEmitter") then
					data.Smokes[effectType] = effect
				elseif v:IsA("Sound") then
					data.Sounds[effectType] = effect
				end
			end
		end

		-- Cache other things
		data.SmokePartChildren = data.SmokePart:GetChildren()
		data.CollisionModel = data.Object:FindFirstChild("CollisionModel")
		data.tireUI = gui.Tires:FindFirstChild(data.Name)
		data.FlexCollisionGravComp = data.FlexCollision and data.FlexCollision:FindFirstChild("#GRAVCOMP")
		data.ObjectGravComp = data.Object:FindFirstChild("#GRAVCOMP")
		data.Collision = data.Object:FindFirstChild("Collision")
		data.TrailAttachmentPart = data.Object:FindFirstChild("TrailAttachmentPart")
		data.FlexCollisionAlignPosition = data.FlexCollision and data.FlexCollision.CollisionPositionAlignment
		data.CurrentSound = nil
		data.CurrentSmoke = nil
		data.CurrentTrail = nil
		data.TrailStress = 0
		for _, d in data.SmokePartChildren do
			if d:IsA("Sound") and d:FindFirstChild("TremoloSoundEffect") then
				d:SetAttribute("HasTremolo", true)
			end
		end
		
		-- Make tire UI visible
		if data.tireUI then
			data.tireUI.Visible = true
		end

		-- Run tire flex for AlignPosition mode
		if _WheelTune.TireFlex == "Position" then
			table.insert(connections, RunService:BindToSimulation(function(dt)
				simulateTireFlex(data, dt)
			end, Enum.StepFrequency.Hz60))
		end

		-- Run friction simulation and update visual effects
		local accumulator = 0
		table.insert(connections, RunService.Heartbeat:Connect(function(dt)
			updateCollisionHaptics(data)
			accumulator = math.min(accumulator + dt, 0.1)
			while accumulator >= (1/30) do
				accumulator -= (1/30)

				simulateFriction(data)
				updateVisualEffects(data)
			end
		end))
	end

	-- Haptics
	local function applyHapticStressCurve(v: number): number
		return math.clamp(v^2 * 1.1 - 0.1, 0, 1)
	end
	
	local function applyHapticBumpCurve(v: number): number
		return math.clamp(v/(5*numWheels), 0, 1)^3
	end
	
	task.defer(function()
		while task.wait(1/24) and running do
			if not _WheelTune.Haptics or preferredInput == Enum.PreferredInput.KeyboardAndMouse then continue end
			
			if smallMotorSupported then
				HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, applyHapticStressCurve(hapticStress / hapticStressAmt))
			end
			
			if largeMotorSupported then
				HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, applyHapticBumpCurve(hapticBumpAmt))
			end
									
			hapticStress = 0 -- Reset total stress accumulator every time this is run
			hapticStressAmt = 0
			hapticBumpAmt = 0
		end
	end)


	-- Send server effects to server
	if _WheelTune.SmokeEffects == "All" then
		local rate = _WheelTune.SmokePollingRate
		local lastTick = tick()

		local function sendServerEffects()
			while task.wait(rate) and running do
				for _, data in WheelData do
					local ray = data.Ray
					local materialType = data.Material
					local smokeStress = math.clamp(data.Stress - _WheelTune.SmokeStressOffset/100, 0, 1)
					local rayNormal = ray and ray.Normal or Vector3.zero
					local packet = buffer.create(8)
					buffer.writeu8(packet, 0, data.ID)
					buffer.writeu8(packet, 1, materialID[materialType] or 0)
					buffer.writeu8(packet, 2, math.clamp(math.round(smokeStress*255), 0, 255))
					buffer.writei8(packet, 3, math.round(rayNormal.X*127))
					buffer.writei8(packet, 4, math.round(rayNormal.Y*127))
					buffer.writei8(packet, 5, math.round(rayNormal.Z*127))
					event:FireServer(packet)
				end
			end
		end

		task.defer(sendServerEffects)
	end
end

return TiresClient
