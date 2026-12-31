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

local Steer = {}

Steer.Tune, Steer.Status, Steer.Units = nil :: {}, nil :: {}, nil :: {}
Steer.currentWheel = nil :: {}

function Steer:Init(Tune: {}, Status: {}, Units: {})
	self.Tune = Tune
	self.Status = Status
	self.Units = Units
end

function Steer:GetSteerAngle(): (number, number)
	local Tune = self.Tune
	local SteerOuter = Tune.SteerAngle or Tune.SteerOuter
	local SteerInner = Tune.SteerAngle or Tune.SteerInner
	if Tune.SteerType == "Auto" and Tune.SteerAngle == nil then
		SteerOuter = (Tune.LockToLock * 180) / Tune.SteerRatio
		SteerInner = math.min(SteerOuter - (SteerOuter * (1 - Tune.Ackerman)), SteerOuter * 1.2)
	end
	return SteerOuter, SteerInner
end

function Steer:GetSteerDecay(): (number, number)
	local Tune, Status, Units = self.Tune, self.Status, self.Units
	local sDecay = (1-math.min(Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)/(Tune.SteerDecay/(Units.Velocity_mdivs/3.6)),1-(Tune.MinSteer/100)))
	local rsDecay = (1-math.min(Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)/(Tune.RSteerDecay/(Units.Velocity_mdivs/3.6)),1-(Tune.MinSteer/100)))
	return sDecay, rsDecay
end

function Steer:Apply(angle: number, rsteerVariableAngle: number)
	local Tune, Status = self.Tune, self.Status
	local wheel = self.currentWheel
	if Tune.PowerSteeringType == "Old" then
		wheel.Steer.CFrame = wheel.Base.CFrame * (wheel.CanSteer == 1 and CFrame.new(0,0,0) or (CFrame.Angles(0, -math.rad(Status._GSteerC*angle*rsteerVariableAngle), 0)))
	else
		wheel.SteerAttach0.Orientation = Vector3.new(0, wheel.CanSteer==1 and 0 or Status._GSteerC*angle*rsteerVariableAngle, 0)
	end
end

function Steer:GetSpecificAngle(SteerOuter: number, SteerInner: number, sDecay: number, rsDecay: number): (number, number)
	local Tune, Status = self.Tune, self.Status
	local wheel = self.currentWheel
	
	local angle = 0
	local rsteerVariableAngle = 1
	if wheel.CanSteer == 2 then
		if wheel.Name == "FL" then
			angle = (Status._GSteerC<0 and SteerInner or SteerOuter)*sDecay
		elseif wheel.Name == "FR" then
			angle = (Status._GSteerC<0 and SteerOuter or SteerInner)*sDecay
		elseif wheel.Name == "F" then
			angle = SteerInner*sDecay
		elseif wheel.Name == "RL" then
			angle = (Status._GSteerC<0 and Tune.RSteerInner or Tune.RSteerOuter)*rsDecay
		elseif wheel.Name == "RR" then
			angle = (Status._GSteerC<0 and Tune.RSteerOuter or Tune.RSteerInner)*rsDecay
		elseif wheel.Name == "R" then
			angle = Tune.RSteerInner*rsDecay
		end
		if not wheel.isFront then	
			if Tune.FWSteer == "Static" then
				rsteerVariableAngle = -math.max(0,1-(Status._Velocity.Magnitude/Tune.RSteerSpeed))
			elseif Tune.FWSteer == "Speed" then
				rsteerVariableAngle = math.min(1,(Status._Velocity.Magnitude/Tune.RSteerSpeed))
			elseif Tune.FWSteer == "Both" then
				rsteerVariableAngle = -math.max(-1,1-(Status._Velocity.Magnitude/Tune.RSteerSpeed))
			end
		end
	end
	
	return angle, rsteerVariableAngle
end

function Steer:Simulate()
	local Tune, Status, Units = self.Tune, self.Status, self.Units

	local SteerOuter, SteerInner = self:GetSteerAngle()
	
	-- Steer Decay Multiplier
	local sDecay, rsDecay = self:GetSteerDecay()

	-- Apply Steer
	for _, wheel in Status.Wheels do
		if wheel.CanSteer == 0 then continue end
		
		self.currentWheel = wheel

		local angle, rsteerVariableAngle = self:GetSpecificAngle(SteerOuter, SteerInner, sDecay, rsDecay)

		self:Apply(angle, rsteerVariableAngle)
	end
	
	-- Apply lean
	if Status.leanGyro then
		Status.leanGyro.CFrame = Status._Center*CFrame.Angles(0,0,((Status._GSteerC*Tune.LeanProgressiveness)*(math.rad(Tune.MaxLean)/(Status._Velocity.Magnitude+Tune.LeanProgressiveness))-(Status._GSteerC*math.rad(Tune.MaxLean))))
	end
end

return Steer
