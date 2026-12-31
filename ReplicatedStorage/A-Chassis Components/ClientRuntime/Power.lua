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

local Power = {}

Power.Tune, Power.Status, Power.Units = nil :: {}, nil :: {}, nil :: {}

Power.Engine = nil :: {}
Power.Clutch = nil :: {}

Power.currentWheel = nil :: {}

function Power:Init(Tune: {}, Status: {}, Units: {}, car: Model)
	self.Tune, self.Status, self.Units = Tune, Status, Units
	
	self.Engine = require(script.Engine)
	self.Engine:Init(Tune, Status, Units)
	
	self.Clutch = require(script.Clutch)
	self.Clutch:Init(Tune, Status, Units)
end

function Power:SimulateCVT(fFDr: number)
	local Tune, Status = self.Tune, self.Status
	
	if Tune.ClutchType ~= "CVT" then return end
	
	local denom = Status._DriveWheelSpeed * fFDr
	local targetRPM = Tune.IdleRPM + (Tune.CVTRPM - Tune.IdleRPM) * Status._GThrot^3
	if math.abs(denom) > 1e-6 then
		Status._CVTRatio = math.clamp(targetRPM / denom, Tune.CVTMinRatio, Tune.CVTMaxRatio)
	else
		Status._CVTRatio = Tune.CVTMaxRatio
	end
end

function Power:UpdateRatio(fFDr: number)
	local Tune, Status = self.Tune, self.Status
	
	Status._CurrentRatio = Tune.ClutchType == "CVT" and Status._CVTRatio or Tune.Ratios[Status._CGear+1-Status._MinGear]
	Status._spLimit = Tune.Redline/(fFDr*Status._CurrentRatio)

	if Status._CurrentRatio*fFDr == 0 then Status._spLimit = 0 end -- Prevents [nan] from dividing by 0
end

function Power:SetFlywheelEnergy(_WheelRPM: number)	
	self.Status._FlywheelEnergy = math.max((self.Status._RPM-_WheelRPM)*self.Tune.DumpMult,0) * (1-self.Status._Clutch) * 1.356*self.Units.Torque_nm
end

local goalRPM = 0
local stallOk = false
local ignitionDebounce = tick()
function Power:DetermineRPM(deltaTime: number, _WheelRPM: number)
	local Tune, Status, Units = self.Tune, self.Status, self.Units
		
	-- Determine RPM
	local revMin = 0
	local goalMin = 0
	local goalMax = Tune.Redline

	if Status._Shifting and Status._ShiftUp then 
		Status._GThrot = Tune.IdleThrottle/100
	elseif Status._Shifting and Status._ShiftDn then
		Status._GThrot = Tune.ShiftThrot/100
	else
		if (Tune.AutoShiftVers == "Old" and Status._CGear==-1 and Status._TMode=="Auto") then
			Status._GThrot = Status._InBrake
		else
			Status._GThrot = math.max(Status._InThrot :: number, Tune.IdleThrottle/100)
		end
	end

	if (Tune.AutoShiftVers == "Old" and Status._CGear==-1 and Status._TMode=="Auto") then
		Status._GBrake = Status._InThrot
	else
		Status._GBrake = Status._InBrake
	end

	if not Status._IsOn then 
		ignitionDebounce = tick()
		if Status._AutoClutch then
			Status._Clutch = 1 
		end
		Status._GThrot = 0
	end

	if ((Status._ClPressing and (Status._CGear == 0 or (Status.ParkingGearEnabled and Status._CGear == -2))) or (Status._PlayerClutch and Status._CGear ~= 0)) and Tune.NeutralLimit then
		if ((Status._CGear == 0 or (Status.ParkingGearEnabled and Status._CGear == -2)) and not Tune.LimitClutch) or Tune.LimitClutch then
			goalMax = Tune.NeutralRevRPM
		end
	end

	-- Rev limiter/speed limiter
	if Status._RPM >= Tune.Redline then
		Status._RevLimiting = true
	elseif Status._RPM < goalMax-Tune.RevBounce then
		Status._RevLimiting = false
	end
	if Status._RevLimiting then
		Status._GThrot = Tune.IdleThrottle/100
	end

	local limit = (Status._CGear<0 and Tune.ReverseSpeed or Tune.SpeedLimit)
	if limit > 0 then
		Status._GThrot = math.min(Status._GThrot :: number, math.max(1 - math.clamp(((Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)) - (limit-Tune.SLimitGradient))/Tune.SLimitGradient, 0, 1), Tune.IdleThrottle/100))
		if Tune.SLimitBrake then
			Status._GBrake = math.max(Status._GBrake :: number, math.clamp( (Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6) - limit)/Tune.SLimitGradient, 0, 1))
		end
	end

	-- Idle
	if Status._RPM<Tune.IdleRPM+(Tune.IdlePadding or 0) and Status._IsOn then
		Status._GThrot = math.max(Status._GThrot :: number, math.clamp((Tune.IdleRPM+(Tune.IdlePadding or 0)-Status._RPM)/(Tune.IdleDamping or 400), 0, 1))
	end

	if (Tune.Engine or Tune.Electric) and (not Status._Starting) then
		goalRPM = math.clamp(Status._RPM - (Tune.RevDecay*deltaTime) + (Tune.RevAccel*Status._GThrot*deltaTime) - (math.clamp(math.max(Status._RPM-Tune.IdleRPM,0)/math.max(Tune.Redline-Tune.IdleRPM,1),0,1)*Tune.RevDecayRPM*deltaTime), goalMin, goalMax)
	end

	-- Starting
	if Status._Starting then
		goalRPM = math.clamp(goalRPM + Tune.IgnitionAccel * deltaTime, 0, math.max(Tune.IgnitionRPM, _WheelRPM))
		Status._IsOn = goalRPM > Tune.IgnitionMinRPM
	end

	-- Set RPM
	local aRPM = math.max((goalRPM*(1-deltaTime) + _WheelRPM*deltaTime)*(1-Status._Clutch) + goalRPM*Status._Clutch, revMin)
	local clutchP = math.min(math.abs(aRPM-Status._RPM) / (Tune.Flywheel*deltaTime), .9)
	if Status._ClPressing then 
		clutchP = 0 
	end
	Status._RPM = aRPM*(1-clutchP) + Status._RPM*clutchP
	

	if Tune.OverRev == false and Status._RPM > Tune.Redline then 
		Status._RPM = Tune.Redline 
	end

	if Status._RPM<=(Tune.IdleRPM/4) and stallOk and (tick()-ignitionDebounce>=0.2) and Tune.Stall then 
		Status._IsOn = false 
	end
end

function Power:SimulateClutch(_WheelRPM)
	local Tune, Status, Units = self.Tune, self.Status, self.Units

	if Status._Shifting or (Status._AutoClutch and (Status._CGear == 0 or (Status.ParkingGearEnabled and Status._CGear == -2))) then
		Status._ClPressing = true
		Status._Clutch = 1
		stallOk = false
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
		stallOk = (Status._Clutch<=0.01) or stallOk
	else
		stallOk = false
		if not Status._ClPressing and not Status._Shifting then Status._Clutch = 0 else Status._Clutch = 1 end
	end

	-- Things that apply the clutch
	if Status._AutoClutch and (Status._Starting or (Tune.RemoveCreep and Status._RPM < Tune.IdleRPM+(Tune.IdlePadding or 0) and Status._IThrot < .1) or (Status._RevLimiting and Tune.OverRev == false)) then
		Status._Clutch = 1
	end
end

function Power:ApplyInclineCompensation(fFD: number)
	local Tune, Status = self.Tune, self.Status
	
	local cGrav = (Tune.GravComp > 0 and Tune.GravComp or workspace.Gravity) * Tune.InclineComp / 35
	
	Status._OutTorque = Status._TQ * Status._CurrentRatio * fFD
	local iComp = Status._Center.LookVector.Y*cGrav*math.sign(Status._CGear)
	Status._OutTorque = Status._OutTorque*math.max(1,(1+iComp))
end

function Power:SimulateESC(wheel: {}): (number, number)
	local Tune, Status, Units = self.Tune, self.Status, self.Units
	local wheel = self.currentWheel
	
	local tqESC = 0
	local tqESC_T = 1
	local tqESC_B = 1
	if not (wheel.Name == "F" or wheel.Name == "R") and Status._ESC and (Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)) > Tune.ESCSpeed then
		local g = Status.weightBrick.CFrame:VectorToObjectSpace(Status._Acceleration/(Units.Velocity_mdivs)/((Tune.GravComp>0 and Tune.GravComp or workspace.Gravity)*(Units.Length_mm/1000)))
		if math.sign(Status._GSteerC) ~= math.sign(g.X) then
			local diff = Status._GSteerC-(g.X*-math.sign(Status._Center:VectorToObjectSpace(Status._Velocity).Z))
			if math.abs(diff) > Tune.ESCThreshold then
				local escVector, escBias = 1, (Tune.ESCVector+1)
				if wheel.isFront then 
					escVector = escVector*(2-escBias)
				else 
					escVector = escVector*escBias 
				end

				tqESC = ((wheel.Name == "FL" or wheel.Name == "RL") and 1 or -1) * math.sign(diff)*escVector
				tqESC_T = 1 - (math.max(tqESC, 0) - Status._GThrot) * (Tune.ESCThrottle/100)
				tqESC_B = 1 - (-math.min(tqESC, 0) - Status._GBrake) * (Tune.ESCBrake/100)
			end
		end
	end
	Status._ESCActive = tqESC ~= 0 or Status._ESCActive
	Status._ESCTracker[wheel.Name] = tqESC
	
	return tqESC_T, tqESC_B
end

function Power:SimulateABS(): number
	local Tune, Status, Units = self.Tune, self.Status, self.Units
	local wheel = self.currentWheel
	
	local tqABS = 1
	if Status._ABS and Status._GBrake>0 then
		tqABS = 1-(math.min(math.max(0,math.abs(wheel.RotVelocityMagnitude*(wheel.Size.Y/2)/(Units.Velocity_mdivs/3.6) - wheel.WheelVelocityMagnitude/(Units.Velocity_mdivs/3.6))-Tune.ABSThreshold)/Tune.ABSGradient,1)*(1-(Tune.ABSLimit/100)))
	end
	Status._ABSActive = tqABS < 1 or Status._ABSActive
	Status._ABSTracker[wheel.Name] = 1 - tqABS
	
	return tqABS
end

function Power:ApplyTQVector(): number
	local Tune, Status = self.Tune, self.Status
	local wheel = self.currentWheel
	
	-- Apply torque split: this takes the total amount of torque alotted to the front or rear wheels, then divides it by how many wheels there are
	local bias = (Tune.Config == "AWD" and (Tune.TorqueVector+1)/2) or (Tune.Config == "FWD" and 0) or 1
	local tq = wheel.isFront and (Status._OutTorque * (1 - bias))/Status.FWheelCount or (Status._OutTorque * bias)/Status.RWheelCount
	
	return tq
end

function Power:SimulateTCS()
	local Tune, Status, Units = self.Tune, self.Status, self.Units
	local wheel = self.currentWheel
	
	local isElectricOnly = not Tune.Engine and Tune.Electric
	local _IdleThrottle = isElectricOnly and 0 or Tune.IdleThrottle

	local tqTCS = 1
	if Status._TCS and Status._GThrot>_IdleThrottle/100 then
		tqTCS = 1-(math.min(math.max(0,math.abs(wheel.RotVelocityMagnitude*(wheel.Size.Y/2)/(Units.Velocity_mdivs/3.6) - wheel.WheelVelocityMagnitude/(Units.Velocity_mdivs/3.6))-Tune.TCSThreshold)/Tune.TCSGradient,1)*(1-(Tune.TCSLimit/100)))
	end
	Status._TCSActive = tqTCS < 1 or Status._TCSActive
	Status._TCSTracker[wheel.Name] = 1-tqTCS
	
	return tqTCS
end

function Power:SimulateDifferential()
	local Tune, Status = self.Tune, self.Status
	local wheel = self.currentWheel

	local diffMult = 1
	if wheel.OppositeWheel then
		local avg = ((wheel.RotVelocityMagnitude/wheel.OppositeWheel.RotVelocity.Magnitude)-1)*((wheel.isFront and Tune.FDiffPreload or Tune.RDiffPreload)/100)
		diffMult = math.ceil(math.max(0,math.min(2,1-( (((wheel.isFront and Tune.FDiffPower or Tune.RDiffPower)/100)*avg*Status._GThrot) + (((wheel.isFront and Tune.FDiffCoast or Tune.RDiffCoast)/100)*avg*(1-Status._GThrot)))))*100)/100
	end
	
	return diffMult
end

function Power:UpdateAV(torque: number, velocity: number)
	local wheel = self.currentWheel
	wheel.AV.MotorMaxTorque, wheel.AV.AngularVelocity = torque, velocity
end

function Power:ApplyBrake(tqABS: number, tqESC_B: number, clutch: number)
	local Tune, Status, Units = self.Tune, self.Status, self.Units
	local wheel = self.currentWheel

	local brakeForce = Tune.BrakeForce * 9.80665 * Units.Force_N * (wheel.isFront and Tune.BrakeBias or 1 - Tune.BrakeBias)*Status._GBrake*tqABS*tqESC_B
	local pBrakeForce = ((Status._PBrake == true and 1 or 0) * (wheel.isFront and Tune.PBrakeBias or 1 - Tune.PBrakeBias) + (wheel.driven and Status._CGear == -2 and 1 or 0)) * Tune.PBrakeForce * 9.80665 * Units.Force_N
	local eBrakeForce = (wheel.driven and 1 or 0) * (Tune.EBrakeForce * 9.80665 * Units.Force_N * clutch * ((1 - Status._GThrot)*(Status._RPM/Tune.Redline)))
	wheel.BV.MotorMaxTorque = brakeForce + pBrakeForce + eBrakeForce
end

function Power:Simulate(dt)
	local Tune, Status, Units = Power.Tune, Power.Status, Power.Units
	
	local deltaTime = dt * 60
	local fFD = Tune.FinalDrive * Tune.FDMult
	local fFDr = fFD * 30 / math.pi
	local _WheelRPM = Status._DriveWheelSpeed * Status._CurrentRatio * fFDr
	
	self:SimulateCVT(fFDr)
	self:UpdateRatio(fFDr)
	self:SetFlywheelEnergy(_WheelRPM)
	self:DetermineRPM(deltaTime, _WheelRPM)
	self.Clutch:Simulate(_WheelRPM)
	self.Engine:Simulate(dt)
	self:ApplyInclineCompensation(fFD)

	local clutch=1
	if Status._ClPressing or (Status._AutoClutch and (Status._Starting or (Tune.RemoveCreep and Status._RPM < Tune.IdleRPM+(Tune.IdlePadding or 0) and Status._IThrot < .1))) then 
		clutch=0 
	end -- for some reason, the car still creeps forward when starting the car if i don't do this

	-- Update Wheels
	for part, wheel in Status.Wheels do
		-- Update current wheel to calculate upon
		self.currentWheel = wheel
		
		-- Update wheel speeds
		wheel.RotVelocityMagnitude = part.AssemblyAngularVelocity.Magnitude
		wheel.WheelVelocityMagnitude = part.AssemblyLinearVelocity.Magnitude
		
		local tqESC_T, tqESC_B = self:SimulateESC()
		local tqABS = self:SimulateABS()

		-- Apply Power
		local tqOUT = 0
		if wheel.driven then
			local tq = self:ApplyTQVector()
			local tqTCS = self:SimulateTCS()
			local diffMult = self:SimulateDifferential()
			
			local tqOUT = ((tq*1.356*Units.Torque_nm*Status._GThrot*tqTCS*clutch*(Status._IsOn and 1 or 0)) + (Status._FlywheelEnergy/#Status.Drive)) * diffMult

			self:UpdateAV(tqOUT * diffMult, Status._spLimit * math.sign(Status._CGear))
		else
			self:UpdateAV(0, 0)
		end
		self:ApplyBrake(tqABS, tqESC_B, clutch)
	end
end

return Power
