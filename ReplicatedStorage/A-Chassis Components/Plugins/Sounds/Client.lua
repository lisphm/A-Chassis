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
-- By detocoyote
local SoundsClient = {}

function SoundsClient:Init(interface: ScreenGui)
	local car = interface.Car.Value :: Model
	local values = interface.Values :: Folder
	local event = car.Sounds

	-- [[ EDIT ]] -------------------------------------------------------------------------

	local FE			= true										-- If true, this makes sounds play for everyone in the game, not just the driver.
	local FE_RATE		= 1/15										-- FE must equal true. This changes how often the sound updates for the player. Higher = updates less often.
	local DIRECTORY		= car.Body.Sounds							-- This is the path of the sounds group or model to use.

	-- [[ END EDIT ]] -------------------------------------------------------------------------

	local RunService = game:GetService("RunService")
	
	local running = true
	local connections = {} :: {RBXScriptConnection}
	

	local _Tune = require(car["A-Chassis Tune"])
	local Units = require(script.Parent.Parent.Parent.Units)
		
	local sounds = {}
	local vvl = 0
	local AverageRotSpeed = 0
	local rpmHistory = {}
	local rpm = 0
	local soundEQCache = {}
	local modifierDataCache = {}

	local ThrottleValue = values.Throttle
	local RPMValue = values.RPM
	local GearValue = values.Gear
	local ClutchValue = values.Clutch
	local BoostTurboValue = values.BoostTurbo
	local BoostSuperValue = values.BoostSuper
	local IsOnValue = interface.IsOn
	local StartingValue = IsOnValue.Starting

	local soundsTune = interface.SoundsTune
	
	local Shared = require(script.Parent.Shared)

	-- Index all the sounds
	for _, sound in soundsTune:GetChildren() do
		if not sound:IsA("Sound") then continue end

		local soundData = {}

		soundData.Parent = DIRECTORY:FindFirstChild(sound:GetAttribute("SoundParent")) or car.Body["#Weight"]

		local newSound = soundData.Parent:FindFirstChild(sound.Name.."_Local")

		if not newSound then
			newSound = Shared:CreateNewSound(DIRECTORY, car, sound)
			newSound.Name = newSound.Name.."_Local"
		end

		if FE then
			local serverSound = soundData.Parent:FindFirstChild(sound.Name)
			if serverSound then
				soundData.ServerSound = serverSound
				soundData.ServerSoundParent = serverSound.Parent
				serverSound.Parent = nil
			end
		end

		local offEQ, throttleEQ, vvlEQ, offDist, throttleDist = Shared:FindEffects(sound)
		Shared:InitSoundData(newSound, offEQ, throttleEQ, vvlEQ, offDist, throttleDist, sound, soundData, newSound:FindFirstChild("#EQ"), newSound:FindFirstChild("#Distortion"), sounds, soundEQCache, modifierDataCache)
	end

	local WheelSpeedsChildren = values.WheelSpeeds:GetChildren()
	
	local fps = 1/60
	local accumulator = fps/2
	local function RuntimeLoop(dt)
		accumulator += dt
		if accumulator < fps then return end
		accumulator %= fps
		
		-- Calculate smooth RPM
		table.insert(rpmHistory, RPMValue.Value)
		if #rpmHistory > 4 then
			table.remove(rpmHistory, 1)
		end
		rpm = 0
		for _, v in rpmHistory do
			rpm += v
		end
		rpm /= #rpmHistory

		-- Calculate VVL
		if _Tune.VVLTorque > 0 then
			vvl = rpm > _Tune.VVLRPM and _Tune.VVLTorque > 0 and 1 or 0
		end

		-- Transmission rotation speed
		AverageRotSpeed = 0
		local count = 0
		for _, wheel in WheelSpeedsChildren do
			if string.find(wheel.Name, "F") then
				if not (_Tune.Config == "FWD" or _Tune.Config == "AWD") then continue end
				AverageRotSpeed += wheel.Value
				count += 1
			else
				if not (_Tune.Config == "RWD" or _Tune.Config == "AWD" or _Tune.Config == nil) then continue end
				AverageRotSpeed += wheel.Value
				count += 1
			end
		end
		AverageRotSpeed /= count

		local IsOn = IsOnValue.Value and 1 or 0
		
		-- Apply sounds
		Shared:ApplySounds(ThrottleValue.Value, rpm, AverageRotSpeed, GearValue.Value, IsOn, StartingValue.Value, BoostTurboValue.Value, BoostSuperValue.Value, ClutchValue.Value, vvl, sounds, _Tune, Units, soundEQCache, modifierDataCache)
	end
	table.insert(connections, RunService.Heartbeat:Connect(RuntimeLoop))

	table.insert(connections, car.DriveSeat.ChildRemoved:Connect(function(child)
		if not child:IsA("Weld") or child.Name ~= "SeatWeld" then return end
		for _, soundData in sounds do
			soundData.Sound.Playing = false
			if soundData.ServerSound then
				soundData.ServerSound.Playing = false
				soundData.ServerSound.Parent = soundData.ServerSoundParent
			end
		end
		
		running = false
		
		for _, connection: RBXScriptConnection in connections do
			connection:Disconnect()
		end
	end))

	local function FELoop()
		while task.wait(FE_RATE) and running do
			local packet = buffer.create(17)
			buffer.writeu16(packet, 0, math.clamp(math.round(rpm), 0, 65535))
			buffer.writeu8(packet, 2, math.clamp(math.round(ThrottleValue.Value*255), 0, 255))
			buffer.writeu16(packet, 3, math.clamp(math.round(AverageRotSpeed), 0, 65535))
			buffer.writei8(packet, 5, GearValue.Value)
			buffer.writeu8(packet, 6, math.clamp(math.round(ClutchValue.Value*255), 0, 255))
			buffer.writef32(packet, 7, math.round(BoostTurboValue.Value*100)/100)
			buffer.writef32(packet, 11, math.round(BoostSuperValue.Value*100)/100)
			buffer.writeu8(packet, 15, StartingValue.Value and 1 or 0)
			buffer.writeu8(packet, 16, IsOnValue.Value and 1 or 0)
			event:FireServer(packet)
		end
	end
	if FE then
		task.spawn(FELoop)
	end
end

return SoundsClient
