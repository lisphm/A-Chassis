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
local Loader = {}

function Loader:Init(interface: ScreenGui)
	for pluginName: string, enabled: boolean in interface.EnabledPlugins:GetAttributes() do
		if enabled ~= true then continue end

		local p = script.Parent.Parent.Plugins:FindFirstChild(pluginName) :: Folder
		if not p then warn("Plugin "..pluginName.." was in Tune.Plugins.EnabledPlugins attributes, but was not found in Components.Plugins!") continue end

		local clientModule = p:FindFirstChild("Client")		
		if clientModule then
			task.spawn(function()
				require(clientModule):Init(interface)
			end)
		end
	end
end

return Loader
