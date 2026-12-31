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

-- Compatibility module to prevent plugins from breaking due to removed/renamed values in A-Chassis Tune.

local WARN_DEPRECATION = true		-- Set to false if you do not want to be warned about deprecated values
									-- If true, you will only be warned once per script per deprecated value.

----------------------------------------------------
local Compatbility = {}

local warnList = {}

local msgList = {
	ShiftRPM = "Use Tune.PeakRPM instead.",
	VVLTime = "Use Tune.VVLLength instead.",
	CVTMaxRatio = "The CVT's max ratio is now first gear's ratio.",
	CVTMinRatio = "The CVT's min ratio is now the last gear's ratio.",
	RevAccel = "Please tune flywheel weight instead.",
	RevDecay = "Please tune flywheel weight and Tune.EBrakeForce instead.",
	RevDecayRPM = "Please tune flywheel weight and Tune.EBrakeForce instead.",
	IgnitionRPM = "Please tune Tune.StarterTorque instead.",
	IgnitionAccel = "Please tune Tune.StarterTorque instead.",
	IgnitionMinRPM = "Please tune Tune.StarterTorque instead.",
	TQLock = "TQLock turns on automatically when Tune.RPMEngage is greater than 0.",
	Peripherals = "Please refer to the Mouse Steer plugin for deadzone settings. Controller settings can be tuned under A-Chassis Tune -> Inputs.",
	Controls = "Please access controls using A-Chassis Interface -> Inputs. Mouse Steer settings can be found under the Mouse Steer plugin.",
	Mobile = "Mobile support was moved to the Mobile plugin.",
	RSteerD = "Use Tune.RSteerD instead.",
	RSteerP = "Use Tune.RSteerP instead.",
	RSteerMaxTorque = "Use Tune.SteerMaxTorque instead.",
	CustomEngineCalculations = "Edit engine calculations in Modules -> Drive -> Power -> Engine instead."
} -- Use a separate message list because while the tune values may change on runtime, these messages will not.

local function getDeprecatedList(Tune)
	local deprecatedList: {any} = {
		FlipType = "New",
		ShiftRPM = Tune.PeakRPM,
		VVLTime = Tune.VVLLength,
		DumpMult = 1,
		CVTMaxRatio = Tune.Ratios[1] == 0 and Tune.Ratios[4] or Tune.Ratios[3],
		CVTMinRatio = Tune.Ratios[#Tune.Ratios],
		RevDecayRPM = 60,
		IgnitionRPM = Tune.IdleRPM,
		IgnitionMinRPM	= 800,
		TQLock = Tune.RPMEngage > 0,
		Mobile = false,
		ContlrSteerSpeed = 0,
		ContlrReturnSpeed = 0,
		MSteerUsesContlr = true,
		RSteerD = Tune.SteerD,
		RSteerP = Tune.SteerP,
		RSteerMaxTorque = Tune.SteerMaxTorque,
		DifferentialType = "New",
		FDiffSlipThres = 50,
		FDiffLockThres = 50,
		RDiffSlipThres = 80,
		RDiffLockThres = 20,
		CDiffSlipThres = 50,
		CDiffLockThres = 50,
		ClutchKick = false,
		KickMult = 5,
		KickSpeedThreshold = 20,
		KickRPMThreshold = 2000,
		CustomEngineCalculations = false,
		FWheelDensity = 0.1,
		RWheelDensity = 0.1,
		FGyroDampening = 50,
		RGyroDampening = 50,
		FGyroDamp = 100,
		RGyroDamp = 100,
		Horsepower = 200,
		PeakSharpness = 20,
		CurveMult = 0.5,
		EqPoint = 5252,
		CompressionRatio = 8.5,
		E_Trans1 = 4000,
		E_Trans2 = 7000,
		E_Horsepower = 223,
		EH_FrontMult = 0.15,
		EH_EndMult = 2.9,
		EH_EndPercent = 7,
		ET_EndMult = 1.505,
		ET_EndPercent = 27.5,
		S_PeakBoost = Tune.S_Boost,
		ClutchIdle = Tune.IdlePadding,
		Roughness = 0,
		FlywheelEnergy = Tune.DumpMult * 1000,
	}
	return deprecatedList
end

function Compatbility:Proxy(Tune: {}): {}
	local metaTable = {}
	local deprecatedList = getDeprecatedList(Tune) -- Get initial deprecation list for simply checking if a key is deprecated
	
	function metaTable.__index(_, i)		
		local output = Tune[i]
		
		if deprecatedList[i] ~= nil and Tune[i] == nil then
			deprecatedList = getDeprecatedList(Tune) -- Only after checking if the key is deprecated, get the new list of deprecated items
			
			if WARN_DEPRECATION and not warnList[i] then
				local msg = msgList[i] or "Its default value is \""..deprecatedList[i].."\"."
				warn(i.." is deprecated, but it was accessed by a script: "..debug.info(2, "s")..". " ..msg)
			end
			output = deprecatedList[i]
			warnList[i] = true
		end
		
		return output
	end
	
	return setmetatable({}, metaTable)
end

return Compatbility
