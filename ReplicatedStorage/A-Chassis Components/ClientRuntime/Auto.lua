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

local Auto = {}

Auto.Tune, Auto.Status = nil :: {}, nil :: {}

function Auto:Init(Tune : {}, Status : {})
	self.Tune, self.Status = Tune, Status
end

function Auto:Simulate()
	local Tune = self.Tune
	local Status = self.Status
	
	if not Status._IsOn or Status._TMode ~= "Auto" then 
		return 
	end

	local fFD = Tune.FinalDrive * Tune.FDMult
	local fFDr = fFD * 30 / math.pi

	local isElectricOnly = not Tune.Engine and Tune.Electric
	local _Redline = isElectricOnly and Tune.E_Redline or Tune.Redline
	local _PeakRPM = isElectricOnly and Tune.E_Redline or Tune.PeakRPM

	if Tune.AutoShiftVers == "Old" and (Status._CGear == 0 or (Status.ParkingGearEnabled and Status._CGear == -2)) then Status._CGear = 1 Status._ClPressing = false end
	if Status._CGear >= 1 then
		if (Status._CGear==1 and Status._InBrake > 0 and Status._Velocity.Magnitude < 5) and Tune.AutoShiftVers == "Old" then
			Status._CGear = -1 Status._ClPressing = false
		elseif Status._Velocity.Magnitude > 5 and Tune.ClutchType ~= "CVT" then
			if Tune.AutoShiftMode == "RPM" then
				if Status._RPM>(_PeakRPM+Tune.AutoUpThresh) then
					if not Status._ShiftUp and not Status._Shifting then Status._ShiftUp = true end
				elseif math.max(math.min(Status._MaxWheelSpin*Tune.Ratios[Status._CGear-Status._MinGear+1 - 1]*fFDr,_Redline+100),0)<(_PeakRPM-Tune.AutoDownThresh) and Status._CGear>1 then
					if not Status._ShiftDn and not Status._Shifting then Status._ShiftDn = true end 
				end
			else
				if Status._Velocity.Magnitude > math.ceil(Status.wDRatio*(_PeakRPM+Tune.AutoUpThresh)/Status._CurrentRatio/fFD) then
					if not Status._ShiftUp and not Status._Shifting then Status._ShiftUp = true end
				elseif Status._Velocity.Magnitude < math.ceil(Status.wDRatio*(_PeakRPM-Tune.AutoDownThresh)/Tune.Ratios[Status._CGear-Status._MinGear+1 - 1]/fFD) and Status._CGear>1 then
					if not Status._ShiftDn and not Status._Shifting then Status._ShiftDn = true end
				end
			end
		end
	else
		if (Status._InThrot > 0 and Status._Velocity.Magnitude < 5) and Tune.AutoShiftVers == "Old" then
			Status._CGear = 1 
			Status._ClPressing = false
		end
	end
end

return Auto
