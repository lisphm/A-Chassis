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

--[[

	It is recommended that you go to: https://www.desmos.com/calculator/lhxwlpppyh
	to tune your vehicle's tires.

]]

-- The default configuration is of a soft-compound sports tire.

--[[Misc]]
	Tune.SaveHeatData		= true				-- Whether to save heat data when leaving the car
	Tune.TireWearOn			= true				-- False sets friction to the MaxFriction value
	Tune.Haptics			= true				-- Tire slippage will activate haptics
	Tune.AmbientTemp		= workspace:GetAttribute("GlobalTemperature") or 22

	Tune.DirtBumps			= 100				-- Aggresiveness of artificial bumps in dirt-, sand-, and snow-type surfaces (0 for none)
	Tune.SandForce			= 10				-- Sand force, more means going over sand slows down the car more

--[[Aesthetics]]
	Tune.SmokeEffects				= "All"		-- Turns smoke effects on or off, "All" for viewable by everyone, "Local" for only viewable by you, "Off" for none.
	Tune.SmokeStressOffset			= 5			-- Offsets the stress required to activate smoke-related effects (in percent, higher means less smoke).
	Tune.SmokePollingRate			= 1/8		-- "All" setting only. This changes how often the server gets data to run the smoke effects. Higher = more delay.
	Tune.TireMarkTransparencyLevels	= 5			-- How many levels of transparency there are (0 for no marks)
	Tune.TireMarkTransparency		= .95		-- The transparency of the tire marks

--[[Friction]]
	-- Front tires
	Tune.FMaxFriction		= 2.0				-- Maximum friction of the front tires

	-- Temperature tuning
	Tune.FMinTemp			= 8					-- Minimum temperature of the front tires in celcius
	Tune.FMaxTemp			= 100				-- Maximum temperature of the front tires in celcius
	Tune.FColdStats			= {.38, 11.7, .32}	-- Loss, Sharpness, Offset
	Tune.FHotStats			= {.96, 18.3, 1.05}	-- Loss, Sharpness, Offset
	Tune.FDirtLoss			= .1				-- Friction loss from dirty tires
	Tune.FDirtFadeRate		= .001				-- The rate that dirt fades
	Tune.FHeating			= .012				-- Heat gain from maximum slippage
	Tune.FCooling			= .002				-- Heat loss at no slippage
	Tune.FSpeedStress		= .04				-- Stress generated at 100 km/h

	-- Rear tires
	Tune.RMaxFriction		= 2.0				-- Maximum friction of the rear tires

	-- Temperature tuning
	Tune.RMinTemp			= 8					-- Minimum temperature of the rear tires in celcius
	Tune.RMaxTemp			= 100				-- Maximum temperature of the rear tires in celcius
	Tune.RColdStats			= {.38, 11.7, .32}	-- Loss, Sharpness, Offset
	Tune.RHotStats			= {.96, 18.3, 1.05}	-- Loss, Sharpness, Offset
	Tune.RDirtLoss			= .1				-- Friction loss from dirty tires
	Tune.RDirtFadeRate		= .001				-- The rate that dirt fades
	Tune.RHeating			= .012				-- Heat gain from maximum slippage
	Tune.RCooling			= .002				-- Heat loss at no slippage
	Tune.RSpeedStress		= .04				-- Stress generated at 100 km/h

--[[Tire Flex]]
	Tune.TireFlex			= "Spring"			-- "Position" uses an AlignPosition with client runtime calculations (will not update without a driver but may be more realistic, uses fewer constraints and parts, more jittery/less stable)
	-- "Spring" - RECOMMENDED, uses springs that do not need to be updated by the client (will be simulated without a driver but may be less realistic, uses more constraints and parts, less jittery/more stable)
	-- "Disabled" disables tire flex
	--[[*TIRE FLEX IS UNSTABLE WITH HIGH GRAVITY*]]--

	Tune.ShowTF				= false				-- Debug tire flex

	Tune.FPressureForce		= 199				-- Pressure force (kPa)
	Tune.FTireThickness		= 50				-- Tire sidewall thickness in milimeters
	Tune.FTireWeight		= 6					-- Tire weight in kg
	Tune.FTireDamping		= 30				-- Damping, thicker tires will have higher damping. If your car flings, consider lowering this value! ("Spring" mode only)

	Tune.RPressureForce		= 199				-- Pressure force (kPa)
	Tune.RTireThickness		= 50				-- Tire sidewall thickness in milimeters
	Tune.RTireWeight		= 6					-- Tire weight in kg
	Tune.RTireDamping		= 30				-- Damping, thicker tires will have higher damping. If your car flings, consider lowering this value! ("Spring" mode only)

	-- "Position" mode only
	Tune.CompressionExp		= 1.3				-- The amount of force the tires have at low compression (higher = less force, recommended values 1.1-1.4)
	Tune.TireWidthExp		= 0.9				-- How much tire width affects compression force (higher = less force, recommended values 0.8-1.0)
	Tune.ForceConstant		= 8.7				-- Other factors affecting the force, such as tire hardness and composition (higher = more force/tire stiffness)

return Tune