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

local Clutch = {}

Clutch.Tune, Clutch.Status, Clutch.Units = nil :: {}, nil :: {}, nil :: {}

function Clutch:Init(Tune: {}, Status: {}, Units: {})
	self.Tune, self.Status, self.Units = Tune, Status, Units
end

function Clutch:Simulate(_WheelRPM: number)
	local Tune, Status, Units = self.Tune, self.Status, self.Units

	if Status._Shifting or (Status._AutoClutch and (Status._CGear == 0 or (Status.ParkingGearEnabled and Status._CGear == -2))) then
		Status._ClPressing = true
		Status._Clutch = 1
		Status.stallOk = false
	end

	if Tune.Clutch then
		if Status._AutoClutch then
			if Tune.ClutchType == "Clutch" or Tune.ClutchType == "CVT" then
				local ClRPMInfluence = math.max(Status._RPM*Tune.ClutchRPMMult/Tune.Redline,0)
				if Tune.ClutchMode == "New" then ClRPMInfluence = 0 end
				Status._ClutchModulate = math.min(((((math.max(Status._Velocity.Magnitude, 0.001) / (Units.Velocity_mdivs / 3.6) / Tune.SpeedEngage) / math.max(math.abs(Status._CGear), 1)) + ClRPMInfluence)), 1)
			elseif Tune.ClutchType == "TorqueConverter" and Tune.TQLock then
				if (Status._GThrot<=Tune.IdleThrottle/100 and Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)<Tune.SpeedEngage) or (Status._GThrot>Tune.IdleThrottle/100 and (Status._RPM < Tune.RPMEngage and _WheelRPM < Tune.RPMEngage)) then
					Status._ClutchModulate = math.min(Status._ClutchModulate*(Tune.ClutchEngage/100), 1)
				else
					Status._ClutchModulate = math.min(Status._ClutchModulate*(Tune.ClutchEngage/100)+(1-(Tune.ClutchEngage/100)), 1)
				end
			elseif Tune.ClutchType == "TorqueConverter" and not Tune.TQLock then
				Status._ClutchModulate = math.min((Status._RPM/Tune.Redline)*0.7, 1)
			end
			if not Status._ClPressing then Status._Clutch = math.min(1-Status._ClutchModulate,1) else Status._Clutch = 1 end
		else
			if Status._ClPressing then
				Status._Clutch = 1
			else
				Status._Clutch = 0
			end
		end
		Status.stallOk = (Status._Clutch<=0.01) or Status.stallOk
	else
		Status.stallOk = false
		if not Status._ClPressing and not Status._Shifting then Status._Clutch = 0 else Status._Clutch = 1 end
	end

	-- Things that apply the clutch
	if Status._AutoClutch and (Status._Starting or (Tune.RemoveCreep and Status._RPM < Tune.IdleRPM+(Tune.IdlePadding or 0) and Status._IThrot < .1) or (Status._RevLimiting and Tune.OverRev == false)) then
		Status._Clutch = 1
	end
end

return Clutch
