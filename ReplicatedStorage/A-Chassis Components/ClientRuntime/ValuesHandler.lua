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

local ValuesHandler = {}

ValuesHandler.Status, ValuesHandler.OutputInstances = nil :: {}, nil :: {}

function ValuesHandler:Init(car: Model, values: Folder, interface: ScreenGui, Tune: {})
	-- Create status variables
	local Status = {}
	
	Status.connections = {}
	
	Status.weightBrick = car.Body["#Weight"] :: Part
	Status.leanGyro = Status.weightBrick:FindFirstChild("LeanGyro") :: BodyGyro
	Status.driveSeat = car.DriveSeat :: VehicleSeat
	
	Status.GlobalTemperature = workspace:GetAttribute("GlobalTemperature") or 22

	Status._IsOn = Tune.AutoStart and (Tune.Engine or Tune.Electric)
	Status._Starting = false
	Status._AutoClutch = true
	
	Status._GSteerT = 0
	Status._GSteerC = 0

	Status._GThrot = 0
	Status._InThrot = 0
	Status._IThrot = 0
	Status._GBrake = 0
	Status._InBrake = 0
	Status._IBrake = 0

	Status._GClutch = 0
	Status._ClPressing = false
	Status._PlayerClutch = false
	Status._Clutch = 0
	Status._ClutchModulate = 0

	Status._RPM = Tune.AutoStart and Tune.Engine and Tune.IdleRPM or 0
	Status._OutTorque = 0
	Status._ShiftUp = false
	Status._ShiftDn = false
	Status._Shifting = false
	Status._spLimit = 0
	Status.stallOk = false
	
	Status._CGear = Tune.Ratios[1] == 0 and Tune.Ratios[3] == 0 and -2 or 0
	Status._MinGear = (Tune.Ratios[1] == 0 and (Tune.Ratios[3] == 0 and -2 or 0)) or -1
	Status._MaxGear = Tune.ClutchType == "CVT" and 1 or #Tune.Ratios + Status._MinGear - 1
		
	Status._Boost = 0
	Status._TBoost = 0
	Status._SBoost = 0

	Status._HP = 0
	Status._TQ = 0
	Status._NH = 0
	Status._NT = 0
	Status._EH = 0
	Status._ET = 0
	Status._TH = 0
	Status._TT = 0
	Status._SH = 0
	Status._ST = 0
	Status._BH = 0
	Status._BT = 0

	Status._CurrentRatio = Tune.Ratios[Status._CGear-Status._MinGear+1]
	Status._CVTRatio = 0
	Status._FlywheelEnergy = 0

	Status._TMode = Tune.TransModes[1]
	Status._RevLimiting = false

	Status._MSteer = false
	Status._SteerL = false
	Status._SteerR = false
	Status._PBrake = car["A-Chassis Tune"]["A-Chassis Interface"].Values.PBrake.Value

	Status._TCSTracker = {}
	Status._TCS = Tune.TCSEnabled
	Status._TCSActive = false
	Status._TCSAmt = 0

	Status._ABSTracker = {}
	Status._ABS = Tune.ABSEnabled
	Status._ABSActive = false
	Status._ABSAmt = 0

	Status._ESCTracker = {}
	Status._ESC = Tune.ESCEnabled and Tune.TCSEnabled
	Status._ESCActive = false
	Status._ESCAmt = 0

	Status._CS = Tune.CSEnabled
	Status._CSActive = false
	Status._CSAmt = 0

	Status._FlipWait = tick()
	Status._FlipDB = false

	Status._WheelSpeedsTable = {}
	Status._WheelSpeeds = {}

	Status._AvgWheelSpeed = 0
	Status._DriveWheelSpeed = 0
	Status._MaxWheelSpin = 0

	Status._OldVelocity = Vector3.new()
	Status._Acceleration = Vector3.new()
	Status._Velocity = Vector3.new()
	Status._Center = CFrame.new()
	
	Status.FWheelCount = 0
	Status.RWheelCount = 0

	Status.wDia = 0
	Status.wDRatio = 0

	Status.Wheels = {}
	Status.Drive = {}
	
	-- Cache and handle electric tune changes
	Status.ElectricTuneSettings = {
		Redline = Tune.E_Redline,
		PeakRPM = Tune.E_Redline,
		Turbochargers = 0,
		Superchargers = 0,
		Clutch = false,
		IdleDamping = 0,
		IdlePadding = 0,
		IdleRPM = 0 ,
		IdleThrottle = 0,
		ClutchType = "Clutch" ,
		AutoShiftType = "DCT",
	}
	
	Status.CachedEngineSettings = {}
	for i, v in Status.ElectricTuneSettings do
		Status.CachedEngineSettings[i] = Tune[i]
		if Tune.Electric and not Tune.Engine then
			Tune[i] = v
		end
	end
	
	-- Value instances caching
	local OutputInstances = {
		Clutch = values.Clutch,
		Gear = values.Gear,
		TransmissionMode = values.TransmissionMode,
		CurrentRatio = values.CurrentRatio,
		RPM = values.RPM,
		Boost = values.Boost,
		BoostTurbo = values.BoostTurbo,
		BoostSuper = values.BoostSuper,
		HpNatural = values.HpNatural,
		HpElectric = values.HpElectric,
		HpTurbo = values.HpTurbo,
		HpSuper = values.HpSuper,
		HpBoosted = values.HpBoosted,
		Horsepower = values.Horsepower,
		TqNatural = values.TqNatural,
		TqElectric = values.TqElectric,
		TqTurbo = values.TqTurbo,
		TqSuper = values.TqSuper,
		TqBoosted = values.TqBoosted,
		Torque = values.Torque,
		Throttle = values.Throttle,
		Brake = values.Brake,
		SteerC = values.SteerC,
		SteerT = values.SteerT,
		MouseSteerOn = values.MouseSteerOn,
		PBrake = values.PBrake,
		Velocity = values.Velocity,
		AverageRotSpeed = values.AverageRotSpeed,
		Acceleration = values.Acceleration,
		Center = values.Center,
		TCS = values.TCS,
		TCSActive = values.TCSActive,
		TCSAmt = values.TCSAmt,
		ABS = values.ABS,
		ABSActive = values.ABSActive,
		ABSAmt = values.ABSAmt,
		ESC = values.ESC,
		ESCActive = values.ESCActive,
		ESCAmt = values.ESCAmt,
		CS = values.CS,
		CSActive = values.CSActive,
		CSAmt = values.CSAmt,
		TCSTrackerFolder = values.TCSTracker,
		ABSTrackerFolder = values.ABSTracker,
		ESCTrackerFolder = values.ESCTracker,
		WheelSpeedsFolder = values.WheelSpeeds,
		AutoClutch = values.AutoClutch,

		IsOn = interface.IsOn,
		Starting = interface.IsOn.Starting,
	}
	
	-- Writable status variables
	OutputInstances.IsOn.Value = Status._IsOn
	OutputInstances.IsOn.Changed:Connect(function(value)
		Status._IsOn = value
	end)

	OutputInstances.Starting.Value = Status._Starting
	OutputInstances.Starting.Changed:Connect(function(value)
		Status._Starting = value
	end)

	OutputInstances.AutoClutch.Value = Status._AutoClutch
	OutputInstances.AutoClutch.Changed:Connect(function(value)
		Status._AutoClutch = value
	end)
	
	self.Status = Status
	self.OutputInstances = OutputInstances
	
	return Status, OutputInstances
end

function ValuesHandler:Output()
	local Status, OutputInstances = self.Status, self.OutputInstances
	
	OutputInstances.IsOn.Value = Status._IsOn
	OutputInstances.MouseSteerOn.Value = Status._MSteer

	-- Transmission
	OutputInstances.Clutch.Value = Status._Clutch
	OutputInstances.Gear.Value = Status._CGear
	OutputInstances.TransmissionMode.Value = Status._TMode
	OutputInstances.CurrentRatio.Value = Status._CurrentRatio
	OutputInstances.RPM.Value = Status._RPM

	-- Boost
	OutputInstances.Boost.Value = Status._TBoost + Status._SBoost
	OutputInstances.BoostTurbo.Value = Status._TBoost
	OutputInstances.BoostSuper.Value = Status._SBoost

	-- Horsepower
	OutputInstances.HpNatural.Value = Status._NH
	OutputInstances.HpElectric.Value = Status._EH
	OutputInstances.HpTurbo.Value = Status._TH
	OutputInstances.HpSuper.Value = Status._SH
	OutputInstances.HpBoosted.Value = Status._BH
	OutputInstances.Horsepower.Value = Status._HP

	-- Torque
	OutputInstances.TqNatural.Value = Status._NT
	OutputInstances.TqElectric.Value = Status._ET
	OutputInstances.TqTurbo.Value = Status._TT
	OutputInstances.TqSuper.Value = Status._ST
	OutputInstances.TqBoosted.Value = Status._BT
	OutputInstances.Torque.Value = Status._TQ

	-- Inputs
	OutputInstances.Throttle.Value = Status._GThrot
	OutputInstances.Brake.Value = Status._GBrake
	OutputInstances.SteerC.Value = Status._GSteerC
	OutputInstances.SteerT.Value = Status._GSteerT
	OutputInstances.PBrake.Value = Status._PBrake

	-- Velocity
	OutputInstances.Velocity.Value = Status._Velocity
	OutputInstances.AverageRotSpeed.Value = Status._AvgWheelSpeed
	OutputInstances.Acceleration.Value = Status._Acceleration

	-- Misc
	OutputInstances.Center.Value = Status._Center
	OutputInstances.TCS.Value = Status._TCS
	OutputInstances.TCSActive.Value = Status._TCSActive
	OutputInstances.TCSAmt.Value = Status._TCSAmt

	OutputInstances.ABS.Value = Status._ABS
	OutputInstances.ABSActive.Value = Status._ABSActive
	OutputInstances.ABSAmt.Value = Status._ABSAmt

	OutputInstances.ESC.Value = Status._ESC
	OutputInstances.ESCActive.Value = Status._ESCActive
	OutputInstances.ESCAmt.Value = Status._ESCAmt

	OutputInstances.CS.Value = Status._CS
	OutputInstances.CSActive.Value = Status._CSActive
	OutputInstances.CSAmt.Value = Status._CSAmt
end

return ValuesHandler
