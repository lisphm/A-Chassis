# Weight and CG
Pertains to this code segment inside `A-Chassis Tune`:
```lua
--[[Weight and CG]]
	Tune.Weight			= 1540		-- Total weight (in kilograms, under Earth's gravity, including wheel and suspension weight)
	Tune.WeightBSize	= {			-- Size of weight brick in milimeters. You can find how to convert studs to milimeters inside the Units module.
		--[[Width]]		1900	,
		--[[Height]]		1303	,
		--[[Length]]		4545	}
	Tune.WeightDist		= 51		-- Weight distribution (0 - on rear wheels, 100 - on front wheels, can be <0 or >100)
	Tune.CGHeight		= 0.12		-- Center of gravity height (studs relative to average of all wheels)
	Tune.WBVisible		= false		-- Makes the weight brick visible
	
	Tune.GravComp		= 35		-- Desired gravitational force in Roblox units. (35 is the default. Set to 0 to use workspace.Gravity instead)

	--Unsprung Weight
	Tune.FWheelWeight	= 22		-- Front Wheel Weight in kg
	Tune.RWheelWeight	= 22		-- Rear Wheel Weight in kg
 
	Tune.AxleSize		= 1.5		-- Size of structural members (larger = MORE STABLE / carry more weight)
	Tune.AxleDensity	= 0.1		-- Density of structural members
	Tune.CustomSuspensionDensity	= 1	-- Density of suspension joints, only applies to custom suspension. (0 makes them massless)
```

Table of Contents:
- [Weight](../Tuning-Manual/Weight-and-CG.md#weight)
- [WeightBSize](../Tuning-Manual/Weight-and-CG.md#weightbsize)
- [WeightDist](../Tuning-Manual/Weight-and-CG.md#weightdist)
- [CGHeight](../Tuning-Manual/Weight-and-CG.md#cgheight)
- [WBVisible](../Tuning-Manual/Weight-and-CG.md#wbvisible)
- [GravComp](../Tuning-Manual/Weight-and-CG.md#gravcomp)
- [FWheelWeight](../Tuning-Manual/Weight-and-CG.md#fwheelweight)
- [RWheelWeight](../Tuning-Manual/Weight-and-CG.md#rwheelweight)
- [AxleSize](../Tuning-Manual/Weight-and-CG.md#axlesize)
- [AxleDensity](../Tuning-Manual/Weight-and-CG.md#axledensity)
- [CustomSuspensionDensity](../Tuning-Manual/Weight-and-CG.md#customsuspensiondensity)

# Weight
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Kilograms](https://badgen.net/static/Unit/Kilograms/green "This value is in degrees.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# WeightBSize
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Kilograms](https://badgen.net/static/Unit/Kilograms/green "This value is in kilograms.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# WeightDist
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Percent](https://badgen.net/static/Unit/Percent/purple "This value is in percent.")
![Range: 0-100](https://badgen.net/static/Range/0-100/cyan "This value can be any number between 0-100, inclusive.")
# CGHeight
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# WBVisible
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: None](https://badgen.net/static/Unit/None/grey "This value has no unit.")
![Range: True-False](https://badgen.net/static/Range/True-False/pink "This value can be either true or false.")
# GravComp
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: m/s^2](https://badgen.net/static/Unit/m%2Fs%5E2/red "This value is in meters per second squared.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FWheelWeight
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Kilograms](https://badgen.net/static/Unit/Kilograms/green "This value is in kilograms.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# RWheelWeight
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Kilograms](https://badgen.net/static/Unit/Kilograms/green "This value is in kilograms.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# AxleSize
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# AxleDensity
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: RMU/studs^3](https://badgen.net/static/Unit/RMU%2Fstuds%5E3/pink "This value is in Roblox Mass Units per cubic stud.")
![Range: 0-100](https://badgen.net/static/Range/0-100/cyan "This value can be any number between 0-100, inclusive.")
# CustomSuspensionDensity
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: RMU/studs^3](https://badgen.net/static/Unit/RMU%2Fstuds%5E3/pink "This value is in Roblox Mass Units per cubic stud.")
![Range: 0-100](https://badgen.net/static/Range/0-100/cyan "This value can be any number between 0-100, inclusive.")
