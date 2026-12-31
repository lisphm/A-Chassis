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

-- If you always use the default values for every vehicle, you may safely remove this ModuleScript to simplify your instance tree.

local Units = require(game:GetService("ReplicatedStorage")["A-Chassis Components"].Units)
local Tune = {}

------------------------------- Editable Values Here -------------------------------
Tune.StartupAnimation		= true
Tune.autoscaling			= true		--Estimates top speed

Tune.UNITS = {								--Click on speed to change units
	--First unit is default	
	{
		units			= "mph"				,
		scaling			= (Units.Length_mm/1000) * 2.23693629	, -- 1 stud : 280 mm | m/s to mi/h
		maxSpeed		= 180				,
		spInc			= 20				, -- Increment between labelled notches
	},

	{
		units			= "km/h"			,
		scaling			= (Units.Length_mm/1000) * 3.6	, -- 1 stud : 280 mm | m/s to km/h
		maxSpeed		= 280				,
		spInc			= 30				, -- Increment between labelled notches
	},

	{
		units			= "sps"				,
		scaling			= 1					, -- Roblox standard
		maxSpeed		= 280				,
		spInc			= 30				, -- Increment between labelled notches
	}
}

return Tune