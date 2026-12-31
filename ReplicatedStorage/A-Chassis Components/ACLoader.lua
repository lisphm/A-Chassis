-- @ScriptType: Script
-- @RunContext: 1
--[[	
		             _____ _                   _     
	     /\         / ____| |                 (_)    
	    /  \ ______| |    | |__   __ _ ___ ___ _ ___ 
	   / /\ \______| |    | '_ \ / _` / __/ __| / __|
	  / ____ \     | |____| | | | (_| \__ \__ \ \__ \
	 /_/    \_\     \_____|_| |_|\__,_|___/___/_|___/
	 Version 1.7
--]]
if script.Parent.Parent ~= game.ReplicatedStorage then
	error("A-Chassis Components must be a child of ReplicatedStorage!")
end

local TAG_NAME = "A-Chassis"		-- Change this to whatever you set the models' tags to.

local CollectionService = game:GetService("CollectionService")
local ServerRuntime = require(script.Parent.ServerRuntime)

local function loadCar(car: Model)
	ServerRuntime:LoadCar(car)
end

local function onCarTagged(car: Model)
	if not car:FindFirstChild("Plugins") then return end -- Filter out old models by checking if the hierarchy is correct or not
	task.spawn(function()
		if car:IsDescendantOf(workspace) then
			loadCar(car)
		else
			car.AncestryChanged:Wait()
			if car.Parent == nil then return end
			onCarTagged(car)
		end
	end)
end

CollectionService:GetInstanceAddedSignal(TAG_NAME):Connect(function(car)
	onCarTagged(car)
end)

for _, car in CollectionService:GetTagged(TAG_NAME) do
	onCarTagged(car)
	task.wait()
end
