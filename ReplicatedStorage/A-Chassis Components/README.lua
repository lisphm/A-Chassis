-- @ScriptType: ModuleScript
--[[				    _____ _                   _
	     	/\         / ____| |                 (_)    
		   /  \ ______| |    | |__   __ _ ___ ___ _ ___ 
		  / /\ \______| |    | '_ \ / _` / __/ __| / __|
		 / ____ \     | |____| | | | (_| \__ \__ \ \__ \
		/_/    \_\     \_____|_| |_|\__,_|___/___/_|___/
		Version 1.7.3

		pointclouded		ph.n	    		nathanisalive		a_person730		
		LuaInt				vanilla01 			au.to.	
		detocoyote			mischarfess 		s.wick 							

			A-Chassis and its plugins, scripts, and assets, is free, open-source software. 
			
			Special thanks to all of our beta testers and bug reporters as always!
	               	
		*The "A-Chassis Tune" module is where you would want to go to tune the car. Everything you'd need to touch would be there.
		*However, some tuning values are in Plugins -> AeroTune/Plugins -> TiresTune, so please check those out.

		It is possible to custom calculations for the engine, clutch, etc. by changing out the modules under A-Chassis Components -> Drive -> Power.
		
		-- Installation:
			> It is highly recommended that you place the "A-Chassis Components" folder into ReplicatedStorage.
			> After moving "A-Chassis Components", copy from the same chassis. Avoid having a different A-Chassis Components instance for each chassis.
			> Ensure the "A-Chassis Loader Tag" tag is added to every chassis model using A-Chassis Components, or else the vehicle will not load.
			
			> Everything is built-in (assembly, welding, suspension, gyros), so all you have to worry about is positioning the wheels and the seat.
			> Body parts go in the "Body" section.
			> Wheel parts such as 3D rims and brake disks go in the "Parts" section of the wheel.
			> Suspension-Anchored parts such as suspension wishbones and linkages go in the "SuspensionFixed" section.
			> Axle-Anchored parts such as calipers go in the "WheelFixed" section.
			> You can add or remove wheels. To add a wheel, simply copy one of the wheels and make sure it's named one of the following: "F","FL","FR","R","RL","RR".
			> Wheels need to be aligned with the axes of the seat. Don't rotate the seat relative to the wheels as it may cause welding problems.
			> All wheel offsets are applied in the tuning module. Do NOT manually add offset to the wheels. Steering axis is centered on the wheel part by default.
			> Seat offset can be adjusted in the "MiscWeld" module under "Initialize".
			> Use the "Misc" section for scripted/moving parts and apply welding using the "MiscWeld" module under "Initialize".
			> Make sure to check the Massless property for parts in Misc.

		-- Plugins:
			> Modifying any script not under Plugins may affect the integrity of the chassis.
			> Custom scripts should be put in the "Plugins" folder under "A-Chassis Tune". Using plugins made by other users is encouraged.
			> When writing custom plugins, you can reference the values within the "Values" folder inside the A-Chassis Interface.
			> You may also use the "Car" ObjectValue inside A-Chassis Interface to access the chassis the player is currently driving.
			> Use the "Components" ObjectValue inside the car model to access the A-Chassis Components folder that the chassis is running off of.
			> Check the instance tree for the chassis and A-Chassis Interface when loading in to see where everything gets moved to.
			> Create folders for each plugin. Use ModuleScripts named "Client" for runtime code and "Server" for replication/loading UI into A-Chassis Interface.
			> It is a good practice to make plugins compatible with any setup and providing a usage manual if a plugin is released.
			> You can remove/change the default plugins that come with the kit. The drive system will still work perfectly with or without them.
			
		-- Updates:
			> To update, simply just replace the entire "A-Chassis Tune" module of an existing car with a newer version of the module.
			> You may want to copy the tune values and plugins from the old module, but dont simply overwrite the tune module as new values may be added.
			
		-- Notes about A-Chassis Components and modularization:
		
			All the plugins compatible with 1.7.2 should work as normal if you parent them to the Plugins folder under A-Chassis Tune.
			A-Chassis Interface gets re-parented to A-Chassis Tune once the chassis is done initializing, so you shouldn't have
			many issues there. The Client module in each plugin is initialized when the player enters the car, while the Server 
			module is loaded during the initialization process.
		            
---------------------------------------------------------------------------------------------------------------------------------------------------------
		
-- Changelog [MM/DD/YYYY]
[01/01/2027 : A-Chassis, Version 1.7.3 Beta 2] - The Modularization Update
	[Features]
		- MiscWeld is now a plugin
		- SteerFixed model																	(Connects parts to the steering axis without connecting them to the suspension)
	
	[Fixes]
		- Enabling/Disabling an InputBinding type is now a whitelist
		- Electric-only tune settings now apply properly
		
	[Plugins]

		
		
[01/01/2027 : A-Chassis, Version 1.7.3 Beta 1] - The Modularization Update
	[Features]
		- New module-based system															(EXISTING PLUGINS NOT AFFECTED. All default plugins have been updated)
		- Optional realtime tuning															(Changes to tuning can be done by setting attributes under the A-Chassis Tune script. Disable by deleting RealtimeTuning under this script)
		- Uses InputActionSystem instead of UserInputService, deprecating VirtualInput		(Your plugins can call Fire on the individual InputBinding instances instead)
		- Added Compatbility module to prevent errors from removing Tune values				(This will warn once per each deprecated value per script)
		- IAS now replaces UIS																(New plugins for mouse and mobile input have been added to replace the Drive integration)
																							(If you notice excessive lag when entering/exiting or toggling mouse steer, please close Input Action Manager and restart Studio)
																							(Default plugins with UI now use the ToggleUI InputAction to toggle UI visibility)
		
	[Fixes]
		- Turbo calculation now accurately reflects the Desmos model						(Will require a retune of T_SpoolIncrease)
		- Fixed manual Clutch issue in neutral and park gears
		- Increased max steer angle to avoid conflicts with BodyGyro
		- Removed Tune.ShiftRPM																(Redundant, use PeakRPM instead for plugins)
		- Car no longer has to be on to shift gears
		- Removed MakeJoints() for default solid-axle suspension							(Replaced Hinge SurfaceType with a HingeConstraint)
		- Tune.SusVisible now makes solid-axle suspension visible
		- Engine braking units properly applied												(They were supposed to be in kgf but were not)
		- Drive clears forces and applies exit brake better									(Disconnects physics updates before applying exit brake)
		- Parking gear better implemented													(Parking gear is a pin that drops down into the drivetrain, so driven wheels have the parking gear force applied)
		- BodyGyro steering behavior fixed when not driving									(Activates an AlignOrientation and deactivates the BodyGyro)
		
	[Plugins]
		- Tire flex overhaul																(Contains a SpringConstraint-based solution)
		- Better ball wheel compatibility in Tires plugin									(Rays and tire effects are now scaled based on a SpecialMesh instance, if applicable.)
		- Tire and Sound effects now reset properly on driver exit							(Server effects would not reappear on driver exit, preventing them from being seen again by the driver)
		- Mobile UI button image tweaks														(ImageRectOffset was one pixel off on some axes)
		- Haptic feedback supports suspension bumps											(Uses the large motor, which is not currently supported on mobile)
		- Haptics is now a toggle for both Controller and Mobile							(Players can individually switch on or off haptics for their device. Also done in preparation for HapticEffect (which currently crashes the mobile app))
		- Heat data saving fixed
		- Better tire squeal sound
		- Ignition requires clutch disengagement
		- Made gear text transparency less sensitive to clutch engagement
		- Gauges plugin supports realtime tuning changes
		- Replaced deprecated TweenPosition calls											(Mostly in the controls module)
		- Sound script simplifications														(VVL is no longer a smooth gradient and is instead an on/off value)
		
[03/19/2026 : A-Chassis, Version 1.7.2] - Under The Hood 
	[Features]
		- Live Wheel and Steering updates													(Some wheel and steering variables now recalculate during runtime if wheel size or attributes change)
		- Added SteerDisabled attribute to all wheels										(Allows for individual steering toggles per wheel during runtime)
		- Added A-Chassis tag to model for future plugin developers
		
	[Fixes]												
		- Remade the double wishbone suspension and simplified it for beginners learning how it works
		- Changed CustomSuspensionDensity default to 1 to prevent issues when gravcomp is disabled
		- CustomSuspensionDensity no longer overwrites pre-set massless parts
		- Manually destroy the SuspensionGeometry model when custom suspension is disabled to prevent leftovers
		- Fixed chat input bug where typing would trigger car functions (a roblox update broke this)
		- Locked update rate to 60Hz to make the math more consistent for people with high FPS
		- Moved cached value instances into a table to avoid registry limit issues
		- Moved brake calculations to runtime to allow plugins to change brake values live
		- Removed redundant VirtualInputEnabled check and unused variables
		- General code cleanup for better readability
		- Fixed gravcomp force application point being wrong
		- Fixed bike steering not working when suspension is disabled
		- Added some compatibility with car plugins to bike chassis
		- Fixed bike's weird behaviour on exit, the steer instance was not being disabled
		- Fixed bike's weird behaviour when moved before a player sits on it
		
	[Plugins]
		- Fixed server-side sounds failing to play for others after exiting and re-entering the car
		- Updated Tires plugin to reduce errors during vehicle destruction (Special thanks to ProfessorSr)
		- Updated the majority of the bike chassis plugins to match car plugins latest versions
		- Fixed most bike plugins breaking on exit (such as animations)
		- Fixed bike stand not being enabled when spawned in

[06/14/2025 : A-Chassis, Version 1.7.1] - Bug Fixing and Optimization
	[Features]
		- Park Gear
		
	[Fixes]
		- Fixed car shutdown																(Initialize would remove the client before it was ready, thank you bacon_ified for inspiring the new removal method)
		- Plugin and Drive optimizations
		- Suspension remodel

[05/23/2025 : A-Chassis, Version 1.7] - The Photo Finish
	[Features]
		- (Car) G-Force-based Electronic Stability Control (ESC)							(Only used for stability, not for desired turning radius or steering Gs).
		- Counter Steer Assist (CS)															(To help steering by AlignOrientation, and just a QoL thing.)
		- New Sounds plugin																	(The old sounds plugin caused a lot of problems with internet bandwidth, plus it was too complicated.)
		- New Gauges plugin																	(A lot simpler, basically just modernized AC6C gauges.)
		- New MSteer Camera (vanilla01)													
		- Removed deprecated components													
			- (Optional) Changed Flip to an AlignOrientation instead of BodyGyro				(FOR PLUGINS IN "New" MODE: use Flip.Enabled instead of Flip.MaxForce now)
			- (Optional) Steering changed to AlignOrientation									(To make this as similar to BodyGyro as possible, we've added countersteer and steer smoothing values.)
			- (NOT Optional) Using VectorForce instead of the deprecated BodyForce				(It's deprecated... what else is there to say?)
		- ABS gradient																		(This can possibly help tire slippage when braking.)
		- Speedlimiter can also apply brake													(This is helpful when going downhill.)
		- Tires plugin value to change FE rate												(This is helpful for lag.)
		- CustomEngine module added															(This allows for easy porting of engines. This is a lot like #ENGINE in previous versions. More information is provided in the blank, default one.)
		- Basic air pressure and altitude support											(Barometric formula is used for engine power loss and aerodynamics)
		- VirtualInput added																(Helpful for mobile support plugins and other things. There is a hard-block inside the Drive script to disable this in case exploits are an issue.)

	[Fixes]
		- Moved Units to README and Starting to IsOn										(For organization and aesthetic purposes)
		- Readded manual steering angle														(Helpful for those who don't want to use the new system. "New" and "Old" renamed to "Auto" and "Manual")
		- CollisionGroup support for tire flex												(Previous versions only used the Default collision group and did not support NoCollisionConstraints)
		- AWD split behavior changed														(Only in cases where there are more front wheels than rear wheels, etc. The calculation actually makes sense now)
		- General quality improvements
		- Fixed an inaccuracy with the Aerodynamics plugin									(It now squares the magnitude of the wind speed instead of each axis).
		- Renamed S_PeakBoost to just S_Boost												(This is to be friendlier to plugins from 1.5.)
		- Ignition requires letting go of the ignition before the car begins running 		(It now assumes the car is already on while starting, so you can check if Starting is false and IsOn is true if you want to truly see if the car is running).
		- Changed clutch dumping mechanic 													(No longer requires holding down the clutch. It now uses the difference between the RPM of the engine and the RPM of the wheels).
		- Minor update to the turbo lag calculations										(Smoothly interpolates to maximum and minimum boost because I fixed delta-time).
		- IThrottle and IBrake renamed to InputThrottle and InputBrake respectively			(For aesthetic purposes)
		- RPM management improvements														(Stall setting actually works, no longer glitches when shifting up, over-revving, consistent with high and low FPS)
		- Added back PBrake saving when exiting the car.									(Accidentally removed in 1.6)
		- Optimizations across the board (vanilla01)
		- General quality improvements
		
]]

return "1.7.3"