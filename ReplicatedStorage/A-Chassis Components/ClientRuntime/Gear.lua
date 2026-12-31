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

local Gear = {}

Gear.Tune, Gear.Status = nil :: {}, nil :: {}

function Gear:Init(Tune : {}, Status : {})
	self.Tune, self.Status = Tune, Status
end

function Gear:Simulate()
	local Tune = self.Tune
	local Status = self.Status
	
	local fFD = Tune.FinalDrive * Tune.FDMult
	local fFDr = fFD * 30 / math.pi

	local isElectricOnly = not Tune.Engine and Tune.Electric
	local _Redline = isElectricOnly and Tune.E_Redline or Tune.Redline
	local _IdleRPM = isElectricOnly and 0 or Tune.IdleRPM
	local _AutoShiftType = isElectricOnly and "DCT" or Tune.AutoShiftType
	
	local didShift = false
		
	if (Status._TMode == "Manual" and not Status._ClPressing) or 
		(Status._TMode ~= "Manual" and not Status._IsOn and (Status._ShiftUp and Status._CGear >= 1 or Status._ShiftDn and Status._CGear > 1)) or
		(Status._ShiftUp and ((Status._TMode == "Manual" and Tune.ClutchRel and Status._InThrot > 0) or Status._CGear == Status._MaxGear)) or
		(Status._ShiftDn and (Status._CGear == Status._MinGear))
	then 
		Status._ShiftUp = false 
		Status._ShiftDn = false
		return 
	end

	if Status._ShiftUp and not Status._Shifting then
		local NextGear = math.min(Status._CGear-Status._MinGear+1 + 1, #Tune.Ratios)
		if Status._TMode~="Manual" and Tune.ClutchType ~= "CVT" then
			Status._Shifting = true
			if Status._CGear>0 then 
				if _AutoShiftType=="DCT" then 
					task.wait(Tune.ShiftUpTime)
				elseif _AutoShiftType=="Rev" then
					repeat task.wait() until Status._RPM<=math.max(math.min(Status._MaxWheelSpin*Tune.Ratios[NextGear]*fFDr,_Redline-Tune.RevBounce),_IdleRPM) or not Status._IsOn or Status._ShiftDn 
				end
			end
		end
		Status._ShiftUp = false
		Status._Shifting = false
		Status._CGear = math.min(Status._CGear+1, Status._MaxGear)
		didShift = true
	end
	
	if Status._ShiftDn and not Status._Shifting then
		local PrevGear = math.min(Status._CGear-Status._MinGear+1 - 1, #Tune.Ratios)
		if Status._TMode~="Manual" then
			Status._Shifting = true
			if Status._CGear>1 then 
				if _AutoShiftType=="DCT" then 
					task.wait(Tune.ShiftDnTime)
				elseif _AutoShiftType=="Rev" then
					repeat task.wait() until Status._RPM>=math.max(math.min(Status._MaxWheelSpin*Tune.Ratios[PrevGear]*fFDr,_Redline-Tune.RevBounce),_IdleRPM) or not Status._IsOn or Status._ShiftUp
				end
			end
		end
		Status._ShiftDn = false
		Status._Shifting = false
		Status._CGear = math.max(Status._CGear-1, Status._Velocity.Magnitude>5 and math.max(-1, Status._MinGear) or Status._MinGear)
		didShift = true
	end
	
	if didShift and (Status._TMode ~= "Manual" or (Status._TMode == "Manual" and Status._CGear == -1) and Status._IsOn) then 
		Status._ClPressing = Status._PlayerClutch
	end
end

return Gear
