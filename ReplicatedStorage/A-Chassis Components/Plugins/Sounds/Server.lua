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
local SoundsServer = {}

function SoundsServer:Init(interface: ScreenGui)
	local Players = game:GetService("Players")
	local car = interface.Car.Value
	local event = car.Sounds

	local DIRECTORY = car.Body.Sounds
	
	local _Tune = require(car["A-Chassis Tune"])
	local Units = require(script.Parent.Parent.Parent.Units)
	local sounds = {}
	local vvl = 0
	local soundEQCache = {}
	local modifierDataCache = {}
	local canUpdate = false
	
	local currentPlayer = nil :: Player
	
	local Shared = require(script.Parent.Shared)

	local function cacheEQData(eq)
		if eq == nil then return end
		modifierDataCache[eq] = {
			HighGain = eq.HighGain,
			LowGain = eq.LowGain,
			MidGain = eq.MidGain,
		}
	end
	local function cacheDistortionData(dist)
		if dist == nil then return end
		modifierDataCache[dist] = dist.Level
	end
	local function create(children)
		for _, sound in children do
			if not sound:IsA("Sound") then continue end
			
			local soundData = {}

			local newSound, eq, dist = Shared:CreateNewSound(DIRECTORY, car, sound)
			local offEQ, throttleEQ, vvlEQ, offDist, throttleDist = Shared:FindEffects(sound)
			Shared:InitSoundData(newSound, offEQ, throttleEQ, vvlEQ, offDist, throttleDist, sound, soundData, eq, dist, sounds, soundEQCache, modifierDataCache)
		end
	end

	local function update(player, packet)
		if not canUpdate or player ~= currentPlayer then return end
				
		local RPM, Throttle, AverageRotSpeed, Gear, Clutch, BoostTurbo, BoostSuper, Starting, IsOn =
			buffer.readu16(packet, 0),
			buffer.readu8(packet, 2)/255,
			buffer.readu16(packet, 3),
			buffer.readi8(packet, 5),
			buffer.readu8(packet, 6)/255,
			buffer.readf32(packet, 7),
			buffer.readf32(packet, 11),
			buffer.readu8(packet, 15) == 1,
			buffer.readu8(packet, 16) == 1
		if _Tune.VVLTorque > 0 then
			vvl = RPM > _Tune.VVLRPM and _Tune.VVLTorque > 0 and 1 or 0
		end
		IsOn = IsOn and 1 or 0
		
		Shared:ApplySounds(Throttle, RPM, AverageRotSpeed, Gear, IsOn, Starting, BoostTurbo, BoostSuper, Clutch, vvl, sounds, _Tune, Units, soundEQCache, modifierDataCache)
	end

	event.OnServerEvent:Connect(update)

	-- Credit to Benkeeeee for solving a bug here for the community 💕
	car.DriveSeat.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Weld") and child.Name == "SeatWeld" then
			currentPlayer = Players:GetPlayerFromCharacter(child.Part1.Parent) :: Player
			canUpdate = true
			for _, soundData in sounds do
				if soundData.type == "BOV" or soundData.type == "IGN" then
					continue
				end
				soundData.Sound.Volume = 0
				soundData.Sound:Play()
			end
		end
	end)
	car.DriveSeat.ChildRemoved:Connect(function(child: Instance)
		if child:IsA("Weld") and child.Name == "SeatWeld" then
			currentPlayer = nil
			canUpdate = false
			for _, soundData in sounds do
				soundData.Sound:Stop()
			end
		end
	end)

	create(interface.SoundsTune:GetChildren())

end

return SoundsServer
