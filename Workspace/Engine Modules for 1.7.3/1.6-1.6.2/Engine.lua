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

local Tune = {}

Engine.MainTune, Engine.Status, Engine.Units = nil :: {}, nil :: {}, nil :: {}
Engine.Tune = nil :: {}

function Engine:Init(MainTune: {}, Status: {}, Units: {})
	self.MainTune, self.Status, self.Units = MainTune, Status, Units
	self.Tune = require(Status.interface.EngineTune)
end

local sthrot = 0
local _Boost = 0
local _TBoost = 0
local _SBoost = 0

local _HP = 0
local _TQ = 0
local _NH = 0
local _NT = 0
local _EH = 0
local _ET = 0
local _TH = 0
local _TT = 0
local _SH = 0
local _ST = 0
local _BH = 0
local _BT = 0

function Engine:Simulate(dt: number)
	local Status = self.Status
	local deltaTime = dt * 60
	
	--[[Power calculation prerequesites]]
	local boolToNum = {[true] = 1, [false] = 0}

	local _TBoostGoal = 0
	local _SuperSpoolValue = 0
	local min = math.min
	local max = math.max

	-- Math Values
	local N = boolToNum[Tune.Engine]
	local N1 = Tune.Torque
	local N2 = Tune.Redline
	local N3 = Tune.IdleRPM
	local N4 = Tune.ValveSprings
	local N5 = Tune.ValveFloatSharpness
	local N6 = Tune.VVLSharpness
	local N7 = Tune.VVLTime
	local N8 = Tune.VVLValue
	local N9 = Tune.HighPerf
	local N11 = Tune.LowPerf
	local N10 = Tune.LowPerfSpread
	local N12 = Tune.ExhaustPressure
	local N13 = Tune.HorsepowerLimit

	local E = boolToNum[Tune.Electric]
	local E1 = Tune.E_Torque
	local E2 = Tune.E_Redline
	local E3 = Tune.E_DropSlope
	local E4 = Tune.E_TorqueDropRPM
	local E5 = Tune.E_TorqueDropCurve
	local E6 = Tune.E_TorqueDropSpread

	local T = Tune.Turbochargers
	local T1 = Tune.T_Boost
	local T2 = Tune.T_ExPressFactor
	local T3 = Tune.T_ExPressInf
	local T4 = Tune.T_SpoolTimeOffset
	local T5 = Tune.T_Efficiency
	local T6 = Tune.T_WGMaxPress
	local T7 = Tune.T_SpoolFactor
	local T8 = Tune.T_MinBoost

	local S = Tune.Superchargers
	local S1 = Tune.S_Boost
	local S2 = Tune.S_HighPerf
	local S3 = Tune.S_StartBoost
	local S4 = Tune.S_Efficiency

	-- This is the runtime loop. It gets called every frame by the Drive. *Refer to the example from above.
	local _RPM = Status._RPM
	local _GThrot = Status._GThrot
	local _IsOn = Status._IsOn
	local _CGear = Status._CGear

	--Aspiration (Detomiks)
	if _GThrot > _SuperSpoolValue and Tune.Engine and Tune.Superchargers > 0 then
		_SuperSpoolValue = min(_SuperSpoolValue + Tune.S_Sensitivity, _GThrot)
	else
		_SuperSpoolValue = max(_SuperSpoolValue - Tune.S_Sensitivity, _GThrot)
	end

	local C1 = _SuperSpoolValue

	--Engine
	local x = _RPM/1000
	if Tune.Engine then
		_NT = 100*(N*max(N1/100-(N5^(x-N4)+N10^(x-N11))+(N9/10*x+max(-(1-N6)^(x-N7)+N8,0))+(math.clamp(Tune.Roughness*math.sin(250*x*tick())/math.max(100*x,1), -Tune.Roughness, Tune.Roughness)),0))*(_RPM<10 and 0 or 1)
		_NH = (_NT*x/(5252/1000))
		if Tune.Turbochargers~=0 then
			local minBoost = T8 / 100 * T1 * T
			if not _IsOn then minBoost = 0 end
			_TBoostGoal = math.max(_GThrot^Tune.T_SpoolFactor * min(max((max(N12*(_NH/100)-T4,0)^T2)+(T3*(N12*(_NH/100))),0),T*(T1+max(N12*(_NH/100)-T6,0))), minBoost)

			if _TBoostGoal > _TBoost then
				_TBoost = math.max(math.min(_TBoost + Tune.T_SpoolIncrease * _GThrot, _TBoostGoal), minBoost)
			elseif _TBoost > _TBoostGoal then
				_TBoost = math.max(math.max(_TBoost * Tune.T_SpoolDecrease, _TBoostGoal), minBoost)
			end

			_TT = max(100*T5*_TBoost,0)
			_TH = (_TT*x/(5252/1000))
		else
			_TH,_TT = 0,0
		end
		if Tune.Superchargers~=0 then
			_SBoost = C1*S*max((S1/10)*x-S2^x+S3,0)
			_ST = 100*(S4*_SBoost)
			_SH = (_ST*x/(5252/1000))
		else
			_SH,_ST = 0,0
		end
		_BH = _TH+_SH
		_BT = _TT+_ST
	else
		_NH,_NT = 0,0
		_TH,_TT = 0,0
		_SH,_ST = 0,0
		_BH,_BT = 0,0
	end

	if Tune.Electric and _CGear~=0 then
		_ET = max(100*(E*(E1/100-max(E3*x-E3*(E4/1000),0)+E5*min(E6^(x-E4/1000)-1,0))),0)
		_EH = (_ET*x/(5252/1000))
	else
		_EH,_ET = 0,0
	end

	_TQ = math.clamp(min(_NT + _BT + _ET,N13>0 and N13*(5252/1000/x) or math.huge), 0, 1e6)
	_HP = _TQ*x/(5252/1000)

	-- Everything above in this function can be replaced, but please keep the values below.
	Status._Boost = _Boost
	Status._TBoost = _TBoost
	Status._SBoost = _SBoost

	Status._HP = _HP
	Status._TQ = _TQ
	Status._NH = _NH
	Status._NT = _NT
	Status._EH = _EH
	Status._ET = _ET
	Status._TH = _TH
	Status._TT = _TT
	Status._SH = _SH
	Status._ST = _ST
	Status._BH = _BH
	Status._BT = _BT
end

return Engine
