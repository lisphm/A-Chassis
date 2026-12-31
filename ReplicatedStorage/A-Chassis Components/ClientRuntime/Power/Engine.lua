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

local Engine = {}

Engine.Tune, Engine.Status, Engine.Units = nil :: {}, nil :: {}, nil :: {}

function Engine:Init(Tune: {}, Status: {}, Units: {})
	self.Tune, self.Status, self.Units = Tune, Status, Units
end

local function f(m: number, n: number, p: number, q: number, M: number, b: number, x: number): number
	return math.clamp(M - ( (q-n)/(b^p-b^m) * (b^x-b^m) + n), 0, M)
end

function Engine:Simulate(dt: number)
	local Tune, Status, Units = self.Tune, self.Status, self.Units
	local deltaTime = dt * 60

	local x = Status._RPM/1000
	local NTorque = 0
	local ETorque = 0
	local TTorque = 0
	local STorque = 0
	if Tune.Engine then
		local NIdleTorque = f(Tune.IdleRPM/1000, Tune.IdleTorque, Tune.PeakTorqueRPM/1000, Tune.PeakTorque, Tune.PeakTorque, Tune.IdleTorqueCurve, x)
		local NRedlineTorque = f(Tune.PeakTorqueRPM/1000, Tune.PeakTorque, Tune.Redline/1000, Tune.RedlineTorque, Tune.PeakTorque, 1/Tune.RedlineTorqueCurve, x)
		local VVL = Tune.VVLTorque > 0 and Tune.VVLTorque - f(Tune.VVLRPM/1000, 0, (Tune.VVLRPM + Tune.VVLLength)/1000, Tune.VVLTorque, Tune.VVLTorque, Tune.VVLCurve, x) or 0
		local AirPressurePercent = math.exp((-9.80665 * 0.0289644 * (Status._Center.Y * Units.Length_mm / 1000)) / (8.3142 * (Status.GlobalTemperature + 273.15))) -- look up the barometric formula 
		NTorque = (Tune.PeakTorque - NIdleTorque - NRedlineTorque + VVL) * AirPressurePercent
		Status._NH, Status._NT = (NTorque*x)/5.252, NTorque

		if Tune.Turbochargers > 0 then
			local _TBoostGoal = Tune.Turbochargers * ((Status._GThrot^3) * (1/Tune.T_Size) * ((NTorque*x)/5.252) - f(Tune.IdleRPM/1000, Tune.T_IdleBoost, Tune.T_PeakRPM/1000, Tune.T_Boost, (Status._GThrot^3) * (1/Tune.T_Size) * ((NTorque*x)/5.252), 1/Tune.T_Curve, x))
			if _TBoostGoal > Status._TBoost then
				Status._TBoost = Status._TBoost + Tune.T_SpoolIncrease*(_TBoostGoal-Status._TBoost) * deltaTime
			elseif Status._TBoost > _TBoostGoal then
				Status._TBoost = Status._TBoost + Tune.T_SpoolDecrease*(_TBoostGoal-Status._TBoost) * deltaTime
			end
			Status._TBoost = math.clamp(Status._TBoost, 0, Tune.Turbochargers * Tune.T_Boost)
			TTorque = Status._TBoost * Tune.T_Efficiency
			Status._TH, Status._TT = (TTorque*x)/5.252, TTorque
		end
		if Tune.Superchargers > 0 then
			local SIdleBoost = f(Tune.IdleRPM/1000, Tune.S_IdleBoost, Tune.S_PeakRPM/1000, Tune.S_Boost, Tune.S_Boost, Tune.S_IdleCurve, x)
			local SRedlineBoost = f(Tune.S_PeakRPM/1000, Tune.S_Boost, Tune.Redline/1000, Tune.S_RedlineBoost, Tune.S_Boost, 1/Tune.S_RedlineCurve, x)
			local _SBoostGoal = Tune.Superchargers * Status._GThrot * (Tune.S_Boost - SIdleBoost - SRedlineBoost)
			if _SBoostGoal > Status._SBoost then
				Status._SBoost = math.min(Status._SBoost + Tune.S_Boost*Tune.S_Response*deltaTime, _SBoostGoal)
			elseif Status._SBoost > _SBoostGoal then
				Status._SBoost = math.max(Status._SBoost - Tune.S_Boost*Tune.S_Response*deltaTime, _SBoostGoal)
			end
			STorque = Status._SBoost * Tune.S_Efficiency
			Status._SH, Status._ST = (STorque*x)/5.252, STorque
		end
		if Tune.Turbochargers > 0 or Tune.Superchargers > 0 then
			Status._BH, Status._BT = ((TTorque+STorque)*x)/5.252, TTorque+STorque
		end
	end
	if Tune.Electric then
		ETorque = Tune.E_Torque - f(Tune.E_TransitionRPM/1000, Tune.E_Torque, Tune.E_Redline/1000, Tune.E_RedlineTorque, Tune.E_Torque, Tune.E_Curve, x)
		Status._EH, Status._ET = (ETorque*x)/5.252, ETorque
	end
	local TotalTorque = math.clamp(NTorque + ETorque + TTorque + STorque, Tune.Stall and 0 or Tune.IdleTorque, (Tune.HPLimit > 0 and Tune.HPLimit or math.huge)*(5.252/x))
	Status._HP, Status._TQ = (TotalTorque*x)/5.252, TotalTorque
end

return Engine
