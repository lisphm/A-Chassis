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
	-- https://www.desmos.com/calculator/mcxihoevqq
	-- This includes everything, from the engines, to boost, to electric.

	-- *MainTune.- values are there to provide compatibility for plugins made after this chassis' engine released.
	-- You can still copy and paste the whole engine, though.

	--[[EDIT]]
	-- Naturally Aspirated Engine

	Tune.Engine 		= MainTune.Engine		

		Tune.Torque					= 246			-- Base torque in lb-ft, Also determines base horsepower.
		Tune.Redline				= MainTune.Redline					-- Engine's max RPM
		Tune.IdleRPM				= MainTune.IdleRPM					-- Engine's idle RPM
		Tune.StartRPM				= MainTune.IgnitionRPM				-- The RPM the engine starts at
		Tune.StartRPMAccel			= MainTune.IgnitionAccel			-- RPM increase to get to starting RPM per tick

		Tune.ShiftRPM				= MainTune.PeakRPM   	  	-- RPM that the transmission shifts at
		Tune.PeakRPM				= Tune.ShiftRPM	-- *PeakRPM is no longer functional in engine calculations.

		Tune.ValveSprings			= 9.5			-- Higher values yield less valve float
		Tune.ValveFloatSharpness	= 3.7

		Tune.VVLSharpness			= .98			-- Variable Valve Lift Sharpness
		Tune.VVLTime				= 5.4			-- Rpm that the VVL activates at
		Tune.VVLValue				= 0.14			-- Multiplier for VVL, set to 0 to deactivate (Recommended values between 0-0.3)

		Tune.HighPerf				= -.8			-- Higher values yield more high RPM performance
		Tune.LowPerf				= .5			-- Higher values yield more low RPM performance
		Tune.LowPerfSpread			= 0.6			-- The spread of the low RPM performance

		Tune.ExhaustPressure		= 1.1			-- Engine exhaust pressure (for turbochargers)
		Tune.HorsepowerLimit		= 0				-- Maximum horsepower the engine allows (0 or less for no limit)

	-- Electric Engine
	Tune.Electric		= MainTune.Electric

		Tune.E_Torque				= MainTune.E_Torque				-- Base torque in lb-ft
		Tune.E_Redline				= MainTune.E_Redline				-- Electric max RPM
		Tune.E_DropSlope			= 0.114								-- Electric torque decay slope
		Tune.E_TorqueDropRPM		= MainTune.E_TransitionRPM			-- When the torque starts decaying
		Tune.E_TorqueDropCurve		= 6.55	
		Tune.E_TorqueDropSpread		= 0.767		

	-- Turbocharger
	Tune.Turbochargers	= MainTune.Turbochargers		-- Number of turbochargers in the engine, set to 0 for no turbochargers

		Tune.T_Boost			= MainTune.T_Boost	-- Boost in psi
		Tune.T_ExPressFactor	= 10.8	-- Smoothness of the boost increase of the turbo
		Tune.T_ExPressInf		= 2.7	-- How much the turbo is influenced by the exhaust pressure
		Tune.T_SpoolTimeOffset	= 0.01	-- Offset in rpm for when the turbo spools
		Tune.T_Efficiency		= 0.06	-- Efficiency of the turbocharger
		Tune.T_WGMaxPress		= 2.9	-- Maximum pressure allowed by the wastegate
		Tune.T_SpoolFactor		= 1.94  
		Tune.T_MinBoost			= 0		-- Minimum boost from the turbocharger
		Tune.T_SpoolIncrease	= .7	-- How quickly the turbo spools
		Tune.T_SpoolDecrease	= 0.95	-- How quickly the turbo stops spooling

	-- Supercharger
	Tune.Superchargers	= MainTune.Superchargers			-- Number of superchargers in the engine, Set to 0 for no superchargers

		Tune.S_Boost			= MainTune.S_Boost 	-- Boost in psi
		Tune.S_HighPerf			= 1.23
		Tune.S_StartBoost		= 8
		Tune.S_Efficiency		= 0.08
		Tune.S_Sensitivity		= 0.08
		
	Tune.Roughness		= 5		-- Engine roughness (higher = more powerband jitter)

return Tune
