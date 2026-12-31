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

-- To add realtime tuning values, append attributes to A-Chassis Tune.
-- These attributes should be named the same as the values within the Tune script in order to function.

--------------------------------------------------------------------------
local RealtimeTuning = {}

function RealtimeTuning:Run(target: ModuleScript, Tune: {})
	local OGTune = {}
	
	local function update(i)
		if Tune[i] == nil then return end
		if OGTune[i] == nil then
			OGTune[i] = Tune[i]
		end
		local state = target:GetAttribute(i)
		if state ~= nil then
			Tune[i] = state
		else
			Tune[i] = OGTune[i]
			OGTune[i] = nil
		end
	end
	
	-- Init value loop
	for _, i in target:GetAttributes() do
		update(i)
	end
	-- Update Tune when an attribute is changed
	target.AttributeChanged:Connect(function(i)
		update(i)
	end)
end

return RealtimeTuning
