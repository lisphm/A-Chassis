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
local car = script.Parent.Car.Value
local Tune = {
	UseWeight			= false,		-- If true, does not use body parts to apply drag and downforce.
	UseSlipstream		= false,		-- Slipstream may lag on larger maps

	WindVolume       	= 0.6,		-- Volume of wind at 200 km/h.
	BodyVolume			= 0.1,		-- Volume of body sounds at 200 km/h.

	Drag				= 0.37,		-- Drag coefficient of the car.
	DragMult			= 1.5,		-- Multiplier for drag. This is so that the Drag value is accurate to your car. This value will need trial and error.
	Slipstream			= 70,		-- How much drag is reduced in slipstream (in percent)
	SlipstreamTime		= 0.7,		-- Maximum amount of time you can be behind a car to gain slipstream.
	DownforceF			= 93,		-- Front downforce in kgf at 200 km/h. 
	DownforceR			= 124,		-- Rear downforce in kgf at 200 km/h. 

	Directory			= car.Body:FindFirstChild("Aerodynamics"),
	SimulationRate 		= 1/30,
}

return Tune
