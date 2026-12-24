# Weight and CG
Pertains to this code segment inside `A-Chassis Tune`:
```lua
--[[Suspension]]
	Tune.SuspensionEnabled	= true	-- Enables suspension, true or false
	
	--Front Strut
	Tune.FSusStiffness	= 10.2		-- Spring rate in kgf/mm. (To convert from Roblox stiffness, divide Roblox stiffness by 447.18324)
	Tune.FSusDamping	= 3.9		-- Spring damping in thousands of kg/s. (To convert from Roblox damping, divide Roblox damping by 45.6)
	Tune.FSwayBar		= 3.2		-- Sway bar rate in kgf/mm (more = less roll)

	Tune.FSusLength		= 1.3		-- Base spring height (in studs)
	Tune.FPreCompress	= 0.2		-- Adds to base spring height (in studs)
	Tune.FExtensionLim	= 0.5		-- Max Extension Travel (in studs)
	Tune.FCompressLim	= 0.3		-- Max Compression Travel (in studs)

	--Rear Strut
	Tune.RSusStiffness	= 11.3		-- Spring rate in kgf/mm. (To convert from Roblox stiffness, divide Roblox stiffness by 447.18324)
	Tune.RSusDamping	= 4.4 		-- Spring damping in thousands of kg/s. (To convert from Roblox damping, divide Roblox damping by 45.6)
	Tune.RSwayBar		= 1.1		-- Sway bar rate in kgf/mm (more = less roll)
	
	Tune.RSusLength		= 1.3		-- Base spring height (in studs)
	Tune.RPreCompress	= 0.2		-- Adds to base spring height (in studs)
	Tune.RExtensionLim	= 0.5		-- Max Extension Travel (in studs)
	Tune.RCompressLim	= 0.3		-- Max Compression Travel (in studs)

	--Placeholder Suspension Settings, applies if there is no SuspensionGeometry for the respective wheel
	Tune.FSusAngle		= 80		-- Spring Angle (degrees from horizontal)
	Tune.FWsBoneLen		= 4			-- Wishbone Length
	Tune.FWsBoneAngle	= 5			-- Wishbone angle (degrees from horizontal)
	Tune.FAnchorOffset	= {			-- Suspension anchor point offset (relative to center of wheel)
		--[[Lateral]]		-0.4		,	-- positive = outward
		--[[Vertical]]		-0.5		,	-- positive = upward
		--[[Forward]]		0		}	-- positive = forward
	Tune.FSpringOffset	= {			-- Suspension anchor point offset (relative to ABOVE anchor offset) (Avxnturador)
		--[[Lateral]]		-0.2		,	-- positive = outward 
		--[[Vertical]]		-0.1		,	-- positive = upward
		--[[Forward]]		0		}	-- positive = forward

	Tune.RSusAngle		= 80		-- Spring Angle (degrees from horizontal)
	Tune.RWsBoneLen		= 4			-- Wishbone Length
	Tune.RWsBoneAngle	= 5			-- Wishbone angle (degrees from horizontal)
	Tune.RAnchorOffset	= {			-- Suspension anchor point offset (relative to center of wheel)
		--[[Lateral]]		-0.4		,	-- positive = outward
		--[[Vertical]]		-0.5		,	-- positive = upward
		--[[Forward]]		0		}	-- positive = forward
	Tune.RSpringOffset	= {			-- Suspension anchor point offset (relative to ABOVE anchor offset) (Avxnturador)
		--[[Lateral]]		-0.2		,	-- positive = outward 
		--[[Vertical]]		-0.1		,	-- positive = upward
		--[[Forward]]		0		}	-- positive = forward

	--Aesthetics	
	Tune.SusVisible		= false			-- Suspension Visible
	Tune.SpringsVisible	= true			-- Springs Visible
	Tune.SusRadius		= 0.2			-- Spring Coil Radius
	Tune.SusThickness	= 0.1			-- Spring Coil Thickness
	Tune.SusColor		= "Bright red"	-- Spring Color [BrickColor]
	Tune.SusCoilCount	= 6				-- Spring Coil Count
```

Table of Contents:
- [SuspensionEnabled]()
- [FSusStiffness/RSusStiffness]()
- [FSusDamping/RSusDamping]()
- [FSwayBar/RSwayBar]()
- [FSusLength/RSusLength]()
- [FPreCompress/RPreCompress]()
- [FExtensionLim/RExtensionLim]()
- [FCompressLim/RCompressLim]()
- [FSusAngle/RSusAngle]()
- [FWsBoneLen/RWsBoneLen]()
- [FWsBoneAngle/RWsBoneAngle]()
- [FAnchorOffset/RAnchorOffset]()
- [FSpringOffset/RSpringOffset]()
- [SusVisible]()
- [SpringsVisible]()
- [SusRadius]()
- [SusThickness]()
- [SusColor]()
- [SusCoilCount]()

# SuspensionEnabled
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: None](https://badgen.net/static/Unit/None/grey "This value has no unit.")
![Range: True-False](https://badgen.net/static/Range/True-False/pink "This value can be either true or false.")
# FSusStiffness/RSusStiffness
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: kgf/mm](https://badgen.net/static/Unit/kgf%2Fmm/yellow "This value is in kilogram-force per millimeter.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FSusDamping/RSusDamping
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: kg/s](https://badgen.net/static/Unit/kg%2Fs/cyan "This value is in kilograms per second")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FSwayBar/RSwayBar
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: kgf/mm](https://badgen.net/static/Unit/kgf%2Fmm/yellow "This value is in kilogram-force per millimeter.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FSusLength/RSusLength
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FPreCompress/RPreCompress
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FExtensionLim/RExtensionLim
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FSusAngle/RSusAngle
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Degrees](https://badgen.net/static/Unit/Degrees/blue "This value is in degrees.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FWsBoneLen/RWsBoneLen
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FWsBoneAngle/RWsBoneAngle
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Degrees](https://badgen.net/static/Unit/Degrees/blue "This value is in degrees.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FAnchorOffset/RAnchorOffset
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# FSpringOffset/RSpringOffset
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# SusVisible
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: None](https://badgen.net/static/Unit/None/grey "This value has no unit.")
![Range: True-False](https://badgen.net/static/Range/True-False/pink "This value can be either true or false.")
# SpringsVisible
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: None](https://badgen.net/static/Unit/None/grey "This value has no unit.")
![Range: True-False](https://badgen.net/static/Range/True-False/pink "This value can be either true or false.")
# SusRadius
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# SusThickness
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
# SusColor
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: None](https://badgen.net/static/Unit/None/grey "This value has no unit.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any BrickColor value.")
# SusCoilCount
![Realtime: No](https://badgen.net/static/Realtime/No/red "This value cannot be changed in realtime and requires a full chassis initialization.")
![Unit: Studs](https://badgen.net/static/Unit/Studs/blue "This value is in studs.")
![Range: Any](https://badgen.net/static/Range/Any/yellow "This value can be any number.")
