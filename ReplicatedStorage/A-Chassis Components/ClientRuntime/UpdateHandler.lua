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
-- Handles Tune changes and car parenting updates

local TuneUpdateHandler = {}

function TuneUpdateHandler:Init(Tune: {}, Status: {}, Units: {}, car: Model, interface: ScreenGui, runContext: Enum.RunContext)
	car["A-Chassis Tune"].AttributeChanged:Connect(function()
		task.wait()

		-- Update assists
		Status._TCS = Tune.TCSEnabled and Status._TCS
		Status._ABS = Tune.ABSEnabled and Status._ABS
		Status._ESC = Tune.ESCEnabled and Status._ESC and Status._TCS
		Status._CS = Tune.CSEnabled and Status._CS
		
		-- Update electric tune settings
		local pullFrom = Tune.Engine and "CachedEngineSettings" or (Tune.Electric and not Tune.Engine) and "ElectricTuneSettings" or nil
		if pullFrom then
			for i, v in Status[pullFrom] do
				Tune[i] = v
			end
		end
	end)
	
	Status.driveSeat.AncestryChanged:Connect(function() 
		if Status.driveSeat.Parent then return end 
		task.wait(10) 
		interface:Destroy() 
	end)
	
	Status.driveSeat.ChildRemoved:Connect(function(child: Instance) 
		if child.Name=="SeatWeld" and child:IsA("Weld") then
			-- Remove Flip Force
			if Status.driveSeat:FindFirstChild("Flip") then
				Status.driveSeat.Flip.Enabled = false
			end

			-- Save PBrake state
			car["A-Chassis Tune"]["A-Chassis Interface"].Values.PBrake.Value = Status._PBrake
			
			-- Disconnect connections
			for _, v in Status.connections do
				v:Disconnect()
			end

			-- Remove Wheel Force
			for _, wheel in Status.Wheels do
				if wheel.AV then
					wheel.AV.MotorMaxTorque = 0
					wheel.AV.AngularVelocity = 0
				end
				if wheel.BV then
					if Tune.ExitBrake then
						if Status.ParkingGearEnabled then
							Status._CGear = -2
						else
							Status._PBrake = true
						end
					end
					wheel.BV.MotorMaxTorque = ((Status._PBrake == true and 1 or 0) * (wheel.isFront and Tune.PBrakeBias or 1 - Tune.PBrakeBias) + (wheel.driven and Status._CGear == -2 and 1 or 0)) * Tune.PBrakeForce * 9.80665 * Units.Force_N
				end
			end

			-- Tell server to remove
			if runContext == Enum.RunContext.Client then
				script.Parent.Parent.Shutdown:FireServer()
			end
		end
	end)
end

return TuneUpdateHandler
