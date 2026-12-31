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
-- Port made by Detomiks, original calculations done by Avxnturador

local Engine = {}

Engine.MainTune, Engine.Status, Engine.Units, Engine.Tune = nil :: {}, nil :: {}, nil :: {}, nil :: {}

function Engine:Init(MainTune: {}, Status: {}, Units: {})
	self.MainTune, self.Status, self.Units = MainTune, Status, Units
	self.Tune = require(Status.interface.EngineTune)
	
	local Tune = self.Tune

	--[[Power calculation prerequesites]]
	--Aspiration Setup
	self._TCount = Tune.Turbochargers
	self._TPsi = Tune.T_Boost*Tune.Turbochargers

	self._SCount = Tune.Superchargers
	self._SPsi = Tune.S_Boost*Tune.Superchargers

	--Engine Curve
	local HP=Tune.Horsepower/100
	local HP_T=((Tune.Horsepower*((self._TPsi)*(Tune.CompressionRatio/10))/7.5)/2)/100
	local HP_S=((Tune.Horsepower*((self._SPsi)*(Tune.CompressionRatio/10))/7.5)/2)/100

	local Peak=Tune.PeakRPM/1000
	local Sharpness=Tune.PeakSharpness
	local CurveMult=Tune.CurveMult
	local EQ=Tune.EqPoint/1000

	function self:CurveN(RPM)
		RPM=RPM/1000
		return ((-(RPM-Peak)^2)*math.min(HP/(Peak^2),CurveMult^(Peak/HP))+HP)*(RPM-((RPM^Sharpness)/(Sharpness*Peak^(Sharpness-1))))
	end
	local PeakCurveN = self:CurveN(Tune.PeakRPM)

	function self:CurveT(RPM)
		RPM=RPM/1000
		return ((-(RPM-Peak)^2)*math.min(HP_T/(Peak^2),CurveMult^(Peak/HP_T))+HP_T)*(RPM-((RPM^Sharpness)/(Sharpness*Peak^(Sharpness-1))))
	end
	local PeakCurveT = self:CurveT(Tune.PeakRPM)

	function self:CurveS(RPM)
		RPM=RPM/1000
		return ((-(RPM-Peak)^2)*math.min(HP_S/(Peak^2),CurveMult^(Peak/HP_S))+HP_S)*(RPM-((RPM^Sharpness)/(Sharpness*Peak^(Sharpness-1))))
	end
	local PeakCurveS = self:CurveS(Tune.PeakRPM)

	--Electric Curve
	local EHP=Tune.E_Horsepower/100
	local ETQ=Tune.E_Torque/100
	local ETrans1=Tune.E_Trans1/1000
	local ETrans2=Tune.E_Trans2/1000
	local ELimit=Tune.E_Redline/1000 

	function self:elecHP(RPM)
		RPM=RPM/1000
		local retVal=1e-9
		if RPM<=ETrans1 then
			retVal=((((RPM/ETrans1)^Tune.EH_FrontMult)/(1/EHP))*(RPM/ETrans1))+((((RPM/ETrans1)^(1/Tune.EH_FrontMult))/(1/EHP))*(1-(RPM/ETrans1)))
		elseif ETrans1<RPM and RPM<ETrans2 then
			retVal=EHP
		elseif ETrans2<=RPM then
			retVal=EHP-(((RPM-ETrans2)/(ELimit-ETrans2))^Tune.EH_EndMult)/(1/(EHP*(Tune.EH_EndPercent/100)))
		end
		return retVal
	end

	function self:elecTQ(RPM)
		RPM=RPM/1000
		local retVal=1e-9
		if RPM<ETrans1 then
			retVal=ETQ
		elseif ETrans1<=RPM then
			retVal=ETQ-(((RPM-ETrans1)/(ELimit-ETrans1))^Tune.ET_EndMult)/(1/(ETQ*(Tune.ET_EndPercent/100)))
		end
		return retVal
	end

	--Plot Current Naturally Aspirated Engine Horsepower
	function self:GetNCurve(x)
		local hp=(math.max(self:CurveN(x)/(PeakCurveN/HP),0))*100
		return hp,((hp*(EQ/x)))*1000
	end

	--Plot Current Electric Horsepower
	function self:GetECurve(x)
		local hp=(math.max(self:elecHP(x),0))*100
		local tq=(math.max(self:elecTQ(x),0))*100
		return hp, tq
	end

	--Plot Current Turbocharger Horsepower 
	function self:GetTCurve(x)
		local hp=(math.max(self:CurveT(x)/(PeakCurveT/HP_T),0))*100
		return hp,((hp*(EQ/x)))*1000
	end	

	--Plot Current Supercharger Horsepower 
	function self:GetSCurve(x)
		local hp=(math.max(self:CurveS(x)/(PeakCurveS/HP_S),0))*100
		return hp,((hp*(EQ/x)))*1000
	end	

	--[[END EDIT]]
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
	local Status, Tune = self.Status, self.Tune
	local deltaTime = dt * 60

	local _RPM = Status._RPM
	local _GThrot = Status._GThrot

	local _TCount = self._TCount
	local _TPsi = self._TPsi
	local _SCount = self._SCount
	local _SPsi = self._SPsi

	--Aspiration
	local TPsi = _TPsi/_TCount

	local _BThrot = _GThrot

	if Tune.Engine then
		if _TCount~=0 and _TCount~=2 then
			_TBoost = _TBoost + ((((((_HP*(_BThrot*1.2)/Tune.Horsepower)/8)-(((_TBoost/TPsi*(TPsi/15)))))*((8/(Tune.T_BoostLag/(deltaTime)))*2))/TPsi)*15)
			if _TBoost < 0.05 then _TBoost = 0.05 elseif _TBoost > 2 then _TBoost = 2 end
		elseif _TCount==2 then
			if _TBoost<1 then
				_TBoost = _TBoost + ((((((_HP*(_BThrot*1.2)/Tune.Horsepower)/8)-(((_TBoost/TPsi*(TPsi/15)))))*((8/(Tune.T_BoostLag/(deltaTime)))*2))/TPsi)*15)
			elseif _TBoost>=1 then
				_TBoost = _TBoost + ((((((_HP*(_BThrot*1.2)/Tune.Horsepower)/8)-(((_TBoost/TPsi*(TPsi/15)))))*((8/(Tune.T2_BoostLag/(deltaTime)))*2))/TPsi)*15)
			end
			if _TBoost < 0.05 then _TBoost = 0.05 elseif _TBoost > 2 then _TBoost = 2 end
		else
			_TBoost = 0
		end
		if _SCount~=0 then
			if _BThrot>sthrot then
				sthrot=math.min(_BThrot,sthrot+Tune.S_Sensitivity*deltaTime)
			elseif _BThrot<sthrot then
				sthrot=math.max(_BThrot,sthrot-Tune.S_Sensitivity*deltaTime)
			end
			_SBoost = (_RPM/Tune.Redline)*(.5+(1.5*sthrot))
		else
			_SBoost = 0
		end
	else
		_TBoost = 0
		_SBoost = 0
	end

	-- Engine calculation
	if Tune.Engine then
		_NH, _NT = self:GetNCurve(_RPM)
		if _TCount ~= 0 then
			_TH, _TT = self:GetTCurve(_RPM)
			_TH *= (_TBoost/2)
			_TT *= (_TBoost/2)
		else
			_TH, _TT = 0, 0
		end
		if _SCount ~= 0 then
			_SH, _ST = self:GetSCurve(_RPM)
			_SH *= (_SBoost/2)
			_ST *= (_SBoost/2)
		else
			_SH, _ST = 0, 0
		end
		_BH, _BT = _TH + _SH, _TT + _ST
	else
		_NH, _NT = 0, 0
		_TH, _TT = 0, 0
		_SH, _ST = 0, 0
		_BH, _BT = 0, 0
	end

	-- Electric motor calculation
	if Tune.Electric then
		_EH, _ET = self:GetECurve(_RPM)
	else
		_EH, _ET = 0, 0
	end

	-- Set total HP and TQ values
	_HP, _TQ = _NH + _EH + _BH, _NT + _ET + _BT

	-- Output to Power module
	Status._Boost = ((_TBoost/2)*_TPsi)+((_SBoost/2)*_SPsi)
	Status._TBoost = (_TBoost/2)*_TPsi
	Status._SBoost = (_SBoost/2)*_SPsi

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
