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

local Drive = {}

function Drive:Run(interface: ScreenGui, runContext: Enum.RunContext)
	-- Dependencies
	local RunService = game:GetService("RunService")
		
	local BUILD_VERSION = require(script.Parent.README)
	
	local car: Model = interface.Car.Value
	local values: Folder = interface.Values
	
	local Tune = require(car["A-Chassis Tune"])
	local Units = require(script.Parent.Units)
	
	local ValuesHandler = require(script.ValuesHandler)
	local WheelTelemetry = require(script.WheelTelemetry)
	local Auto = require(script.Auto)
	local Gear = require(script.Gear)
	local Power = require(script.Power)
	local ControlsHandler = require(script.ControlsHandler)
	local Steer = require(script.Steer)
	local Inputs = require(script.Inputs)
	local Flip = require(script.Flip)
	local UpdateHandler = require(script.UpdateHandler)
	local PluginLoader = require(script.PluginLoader)
	
	--[[Initialize]]
	-- Initialize status variables and output instance caching
	local Status, OutputInstances = ValuesHandler:Init(car, values, interface, Tune)
	
	-- Init modules
	WheelTelemetry:Init(car, Tune, Status, OutputInstances)
	ControlsHandler:Init(Tune, Status, interface)
	Inputs:Init(Tune, Status, Units)
	Steer:Init(Tune, Status, Units)
	Auto:Init(Tune, Status)
	Gear:Init(Tune, Status)
	Power:Init(Tune, Status, Units, car)
	Flip:Init(Tune, Status)
	
	-- Run Plugins
	if runContext == Enum.RunContext.Client then
		PluginLoader:Init(interface)
	end

	--[[Run]]
	UpdateHandler:Init(Tune, Status, Units, car, interface, runContext)

	-- Print Version
	print("A-Chassis, Version " .. BUILD_VERSION)

	-- Fast Simulation Loop
	table.insert(Status.connections, RunService:BindToSimulation(function(dt: number)
		-- Update Internal Values
		-- Velocity
		Status._Velocity = Status.weightBrick.AssemblyLinearVelocity
		Status._Acceleration = (Status._Velocity - Status._OldVelocity) / dt
		Status._OldVelocity = Status._Velocity
		Status._Center = WheelTelemetry.CarCenter
				
		Inputs:Interpolate(dt)
		Gear:Simulate()
		Power:Simulate(dt)
				
	end, Enum.StepFrequency.Hz60))
	
	-- Slow Simulation Loop
	
	table.insert(Status.connections, RunService:BindToSimulation(function()
		
		Auto:Simulate()
		Flip:Loop()
		
	end, Enum.StepFrequency.Hz10))

	-- Telemetry Loop
	local fps = 1/60
	local accumulator = fps/2
	table.insert(Status.connections, RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator < fps then return end
		accumulator %= fps
		
		Steer:Simulate() -- Simulate steer here because BodyGyro is not supported by BindToSimulation
		ValuesHandler:Output()
		WheelTelemetry:Loop()
		
		-- Set GlobalTemperature
		Status.GlobalTemperature = workspace:GetAttribute("GlobalTemperature") or 22
	end))
end

return Drive
