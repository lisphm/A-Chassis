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

local Flip = {}

Flip.Tune, Flip.Status = nil :: {}, nil :: {}

function Flip:Init(Tune: {}, Status: {})
	self.Tune = Tune
	self.Status = Status
end

function Flip:Loop()
	local Tune = self.Tune
	local Status = self.Status

	if not Tune.AutoFlip then return end
	-- Detect Orientation
	if Status._FlipDB or (Status.driveSeat.CFrame * CFrame.Angles(math.pi / 2, 0, 0)).LookVector.Y > 0.1 then
		Status._FlipWait = tick()
	else
		if tick() - Status._FlipWait >= 3 then
			Status._FlipDB = true
			local gyro = Status.driveSeat.Flip
			gyro.Enabled = true
			task.wait(1)
			gyro.Enabled = false
			Status._FlipDB = false
		end
	end
end

return Flip
