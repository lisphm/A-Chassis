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

local Inputs = {}

Inputs.Tune, Inputs.Status, Inputs.Units = nil :: {}, nil :: {}, nil :: {}
Inputs.deltaTime = 1

function Inputs:Init(Tune: {}, Status: {}, Units: {})
	self.Tune = Tune
	self.Status = Status
	self.Units = Units
end

function Inputs:InterpolateThrottle()
	local deltaTime = self.deltaTime
	local Tune, Status = self.Tune, self.Status

	if Status._InThrot <= Status._IThrot then
		Status._InThrot = math.min(Status._IThrot, Status._InThrot+(Tune.ThrotAccel*deltaTime))
	else
		Status._InThrot = math.max(Status._IThrot, Status._InThrot-(Tune.ThrotDecel*deltaTime))
	end
end

function Inputs:InterpolateBrake()
	local deltaTime = self.deltaTime
	local Tune, Status = self.Tune, self.Status

	if Status._InBrake <= Status._IBrake then
		Status._InBrake = math.min(Status._IBrake, Status._InBrake+(Tune.BrakeAccel*deltaTime))
	else
		Status._InBrake = math.max(Status._IBrake, Status._InBrake-(Tune.BrakeDecel*deltaTime))
	end
end

function Inputs:InterpolateSteering()
	local deltaTime = self.deltaTime
	local Tune, Status, Units = self.Tune, self.Status, self.Units

	-- Interpolate Steering
	local SteerSpeed = Tune.SteerSpeed * (1-math.min(Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)/Tune.SteerSpeedDecay,1-(Tune.MinSteerSpeed/100)))
	local ReturnSpeed = Tune.ReturnSpeed * (1-math.min(Status._Velocity.Magnitude/(Units.Velocity_mdivs/3.6)/Tune.SteerSpeedDecay,1-(Tune.MinSteerSpeed/100)))

	-- Interpolate Steering
	if math.abs(Status._GSteerT) < Tune.CSSteerThresh/100 and Status._CS and Status._Velocity.Magnitude * (Units.Length_mm/1000) * 3.6 > Tune.CSSpeedThresh then
		Status._CSAmt = (Status._Center:VectorToObjectSpace(Status._Velocity):Dot(Vector3.new(1, 0, 0))/math.max(Status._Velocity.Magnitude * (Units.Length_mm/1000) * 3.6, Tune.CSSpeedThresh)) * (Tune.CSAmt/100)
	else
		Status._CSAmt = 0
	end
	if math.abs(Status._CSAmt) > (Tune.CSAmt/100) * 0.01 then
		Status._CSActive = true
	else
		Status._CSActive = false
	end
	local SteerWithCounter = math.clamp(Status._GSteerT+Status._CSAmt, -1, 1)
	local SteerSmoothing = math.clamp(math.abs(SteerWithCounter-Status._GSteerC)^(1/math.max(Tune.SteerSmoothing, 0.001)), 0, 1)
	if Status._GSteerC < SteerWithCounter then
		if Status._GSteerC<0 then
			Status._GSteerC = math.min(SteerWithCounter,Status._GSteerC+(ReturnSpeed*SteerSmoothing*deltaTime))
		else
			Status._GSteerC = math.min(SteerWithCounter,Status._GSteerC+(SteerSpeed*SteerSmoothing*deltaTime))
		end
	else
		if Status._GSteerC>0 then
			Status._GSteerC = math.max(SteerWithCounter,Status._GSteerC-(ReturnSpeed*SteerSmoothing*deltaTime))
		else
			Status._GSteerC = math.max(SteerWithCounter,Status._GSteerC-(SteerSpeed*SteerSmoothing*deltaTime))
		end
	end
end

function Inputs:Interpolate(dt: number)
	self.deltaTime = dt * 60
	self:InterpolateThrottle()
	self:InterpolateBrake()
	self:InterpolateSteering()
end

return Inputs
