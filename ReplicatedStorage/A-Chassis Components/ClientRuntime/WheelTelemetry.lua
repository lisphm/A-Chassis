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

local WheelTelemetry = {}

WheelTelemetry.car = nil :: Model
WheelTelemetry.Tune = nil :: {}
WheelTelemetry.Status = nil :: {}
WheelTelemetry.OutputInstances = nil :: {}

WheelTelemetry.CarCenter = CFrame.new()

local function updateWDia(self, wheel : {}, v: BasePart)
	wheel.Size = v.Size

	local size = 0
	for _, wheel in self.Status.Wheels do 
		size = math.max(size, wheel.Size.Y)
		self.Status.wDia = size
	end

	self.Status.wDRatio = self.Status.wDia * math.pi / 60
end

function WheelTelemetry:Init(car : Model, Tune : {}, Status : {}, OutputInstances : {})
	-- Set global vars
	self.car, self.Tune, self.Status, self.OutputInstances = car, Tune, Status, OutputInstances
	
	-- Create wheel data table
	for _, v in car.Wheels:GetChildren() :: { BasePart } do
		local name = v.Name
		if not v:IsA("BasePart") or not (name == "FL" or name == "FR" or name == "F" or name == "RL" or name == "RR" or name == "R") then 
			continue 
		end

		local size = v.Size
		local base = v:FindFirstChild("Base")
		local arm = v:FindFirstChild("Arm")
		
		local steerOrientation = arm:FindFirstChild("SteerOrientation")
		local steer = Tune.PowerSteeringType == "Old" and arm:FindFirstChild("SteerGyro") or steerOrientation
		local steerAttach0 = steerOrientation and steerOrientation.Attachment0

		local av = v:FindFirstChild("#AV")
		local bv = v:FindFirstChild("#BV")

		local isFront = string.find(name, "F") ~= nil
		local driven = ((Tune.Config == "FWD" or Tune.Config == "AWD") and isFront) or ((Tune.Config == "RWD" or Tune.Config == "AWD" or Tune.Config == nil) and not isFront)

		Status.FWheelCount += isFront and 1 or 0
		Status.RWheelCount += not isFront and 1 or 0


		local canSteer = 0
		if arm and steer then
			canSteer = v:GetAttribute("SteerDisabled") and 1 or 2
		end

		local WheelSpeedValue = Instance.new("NumberValue", OutputInstances.WheelSpeedsFolder)
		WheelSpeedValue.Name = name
		local TCSTrackerValue = Instance.new("NumberValue", OutputInstances.TCSTrackerFolder)
		TCSTrackerValue.Name = name
		local ABSTrackerValue = Instance.new("NumberValue", OutputInstances.ABSTrackerFolder)
		ABSTrackerValue.Name = name
		local ESCTrackerValue = Instance.new("NumberValue", OutputInstances.ESCTrackerFolder)
		ESCTrackerValue.Name = name

		local wheel = {}
		wheel.Name = name
		wheel.OppositeWheel = (name == "FL" and car.Wheels:FindFirstChild("FR")) or (name == "FR" and car.Wheels:FindFirstChild("FL")) or (name == "RL" and car.Wheels:FindFirstChild("RR")) or (name == "RR" and car.Wheels:FindFirstChild("RL"))
		wheel.Size = size
		wheel.Base = base
		wheel.Arm = arm
		wheel.Steer = steer
		wheel.SteerAttach0 = steerAttach0
		wheel.AV = av
		wheel.BV = bv
		wheel.isFront = isFront
		wheel.driven = driven
		wheel.WheelSpeedValue = WheelSpeedValue
		wheel.TCSTrackerValue = TCSTrackerValue
		wheel.ABSTrackerValue = ABSTrackerValue
		wheel.ESCTrackerValue = ESCTrackerValue
		wheel.RotVelocityMagnitude = 0
		wheel.WheelVelocityMagnitude = 0
		wheel.CanSteer = canSteer

		if driven then
			table.insert(Status.Drive, v)
		end

		v:GetPropertyChangedSignal("Size"):Connect(function()
			updateWDia(self, wheel, v)
		end)
		updateWDia(self, wheel, v)

		v:GetAttributeChangedSignal("SteerDisabled"):Connect(function()
			wheel.CanSteer = v:GetAttribute("SteerDisabled") and 1 or 2
		end)

		Status.Wheels[v] = wheel
	end
end

function WheelTelemetry:Loop()
	local Status = self.Status
	
	local tcsCount = 0
	local absCount = 0
	local escCount = 0
	local rot = 0
	local count = 0
	local driveCount = 0
	
	local centerF = Vector3.new()
	local centerR = Vector3.new()
	local countF = 0
	local countR = 0

	Status._TCSAmt = 0
	Status._ABSAmt = 0
	Status._ESCAmt = 0

	Status._MaxWheelSpin = 0
	Status._DriveWheelSpeed = 0

	for part, wheel in Status.Wheels do
		count += 1

		-- Wheel speeds
		if not Status._WheelSpeedsTable[wheel.Name] then
			Status._WheelSpeedsTable[wheel.Name] = {}
		end

		table.insert(Status._WheelSpeedsTable[wheel.Name], wheel.RotVelocityMagnitude)
		if #Status._WheelSpeedsTable[wheel.Name] > 8 then
			table.remove(Status._WheelSpeedsTable[wheel.Name], 1)
		end

		local avg = 0
		local avgCount = 0

		for _, a in Status._WheelSpeedsTable[wheel.Name] do
			avg += a
			avgCount += 1
		end

		avg = avg / avgCount
		Status._WheelSpeeds[wheel.Name] = avg

		if wheel.driven then
			Status._DriveWheelSpeed = Status._DriveWheelSpeed + avg
			driveCount = driveCount + 1
			if avg > Status._MaxWheelSpin then
				Status._MaxWheelSpin = avg
			end
		end

		-- Output wheel speeds
		wheel.WheelSpeedValue.Value = Status._WheelSpeeds[wheel.Name] -- I'm not using the avg variable here for future-proofing if we change the calculation later and stuff
		rot += Status._WheelSpeeds[wheel.Name] * (wheel.Size.Y / 2)

		-- TCS
		if Status._TCSTracker[wheel.Name] then
			wheel.TCSTrackerValue.Value = Status._TCSTracker[wheel.Name]
			Status._TCSAmt += Status._TCSTracker[wheel.Name]
			tcsCount += 1
		end

		-- ABS
		if Status._ABSTracker[wheel.Name] then
			wheel.ABSTrackerValue.Value = Status._ABSTracker[wheel.Name]
			Status._ABSAmt += Status._ABSTracker[wheel.Name]
			absCount += 1
		end

		-- ESC
		if Status._ESCTracker[wheel.Name] then
			wheel.ESCTrackerValue.Value = Status._ESCTracker[wheel.Name]
			Status._ESCAmt += math.abs(Status._ESCTracker[wheel.Name])
			escCount += 1
		end
		
		-- Track wheel position for center calculation
		if wheel.isFront then
			centerF += part.Position
			countF += 1
		else
			centerR += part.Position
			countR += 1
		end
	end

	Status._DriveWheelSpeed = Status._DriveWheelSpeed / driveCount

	-- Wheel speeds
	Status._AvgWheelSpeed = rot / count
	-- TCS
	Status._TCSAmt = Status._TCSAmt / tcsCount
	Status._TCSActive = false
	-- ABS
	Status._ABSAmt = Status._ABSAmt / absCount
	Status._ABSActive = false
	-- ESC
	Status._ESCAmt = Status._ESCAmt / escCount
	Status._ESCActive = false
	
	-- Get car center
	centerF = centerF / countF
	centerR = centerR / countR
	self.CarCenter = CFrame.lookAt(centerR:Lerp(centerF, 0.5), centerF)
end

return WheelTelemetry
