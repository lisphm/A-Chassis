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

local Tune = {}
local MainTune = require(script.Parent.Car.Value["A-Chassis Tune"])

	-- Everything below can be illustrated and tuned with the graph below.
	-- https://www.desmos.com/calculator/oishj9m1tq
	-- This includes everything, from the engines, to boost, to electric.

	-- *MainTune.- values are there to provide compatibility for plugins made after this chassis' engine released.
	-- You can still copy and paste the whole engine, though.

	--[[EDIT]]
	-- Naturally Aspirated Engine	
	Tune.Engine 		= MainTune.Engine		

		Tune.Horsepower		= 200					-- Naturally aspirated horsepower, before adding forced induction
		Tune.IdleRPM		= MainTune.IdleRPM		-- Engine idle
		Tune.PeakRPM		= MainTune.PeakRPM		-- Where horsepower reaches peak
		Tune.Redline		= MainTune.Redline		-- Your engine's rev limiter
		Tune.PeakSharpness	= 12.2					-- How fast power drops off past peak horsepower
		Tune.CurveMult		= 1.44					-- Higher values mean a peakier power curve, lower values being smoother
		Tune.EqPoint		= 5252					-- Standardized, do not touch

		Tune.CompressionRatio	= 8.5 -- Only affects cars with forced induction, Google this value

	-- Electric Engine
		Tune.Electric		= MainTune.Electric

		Tune.E_Redline		= MainTune.E_Redline
		Tune.E_Trans1		= MainTune.E_TransitionRPM
		Tune.E_Trans2		= 7000
	
	-- Horsepower
		Tune.E_Horsepower	= 223
		Tune.EH_FrontMult	= 0.15
		Tune.EH_EndMult		= 2.9
		Tune.EH_EndPercent	= 7
	
	-- Torque
		Tune.E_Torque		= MainTune.E_Torque
		Tune.ET_EndMult		= 1.505
		Tune.ET_EndPercent	= 27.5

	-- Turbocharger
	Tune.Turbochargers	= MainTune.Turbochargers				-- Number of turbochargers in the engine, set to 0 for no turbochargers

		Tune.T_Boost		= MainTune.T_Boost
		Tune.T_BoostLag		= 125					-- Turbo lag overall
		Tune.T2_BoostLag	= 250				-- (ONLY ACTIVE ON TWIN TURBO CARS) Second turbo lag, equal to the first turbo lag or greater if you're using sequential turbos

	-- Supercharger
	Tune.Superchargers	= MainTune.Superchargers		-- Number of superchargers in the engine, set to 0 for no superchargers

		Tune.S_Boost		= MainTune.S_Boost
		Tune.S_Sensitivity	= MainTune.S_Response		-- Supercharger responsiveness/sensitivity, applied per tick (recommended values between 0.05 to 0.1)

return Tune
