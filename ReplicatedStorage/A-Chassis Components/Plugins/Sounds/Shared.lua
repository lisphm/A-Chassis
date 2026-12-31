-- @ScriptType: ModuleScript
local SoundsShared = {}

local function cacheEQData(eq, modifierDataCache)
	if eq == nil then return end
	modifierDataCache[eq] = {
		HighGain = eq.HighGain,
		LowGain = eq.LowGain,
		MidGain = eq.MidGain,
	}
end

local function cacheDistortionData(dist, modifierDataCache)
	if dist == nil then return end
	modifierDataCache[dist] = dist.Level
end

local function eqGain(sound, gainType, throt, vvl, soundEQCache, modifierDataCache)
	local offEQ = soundEQCache[sound][1]
	if not offEQ then return end
	local throttleEQ = soundEQCache[sound][2]
	local vvlEQ = soundEQCache[sound][3]
	local eq = modifierDataCache[offEQ][gainType] + ((modifierDataCache[throttleEQ][gainType] + (modifierDataCache[vvlEQ][gainType] - modifierDataCache[throttleEQ][gainType]) * vvl) - modifierDataCache[offEQ][gainType]) * throt
	return eq
end

local function distGain(sound, throt, soundEQCache, modifierDataCache)
	local offDist = soundEQCache[sound][4]
	if not offDist then return end
	local throttleDist = soundEQCache[sound][5]
	return modifierDataCache[offDist] + (modifierDataCache[throttleDist] - modifierDataCache[offDist]) * throt
end

function SoundsShared:FindEffects(sound)
	local offEQ = sound:FindFirstChild("OffEQ") or sound:FindFirstChild("ThrottleEQ") or sound:FindFirstChild("VVLEQ")
	local throttleEQ = sound:FindFirstChild("ThrottleEQ") or sound:FindFirstChild("OffEQ") or sound:FindFirstChild("VVLEQ")
	local vvlEQ = sound:FindFirstChild("VVLEQ") or sound:FindFirstChild("ThrottleEQ") or sound:FindFirstChild("OffEQ")
	local offDist = sound:FindFirstChild("OffDistortion") or sound:FindFirstChild("ThrottleDistortion")
	local throttleDist = sound:FindFirstChild("ThrottleDistortion") or sound:FindFirstChild("OffDistortion")
	return offEQ, throttleEQ, vvlEQ, offDist, throttleDist
end

function SoundsShared:CreateNewSound(DIRECTORY, car, sound)
	local newSound = sound:Clone()		

	newSound.Playing = false
	newSound.Volume = 0
	newSound.Parent = DIRECTORY and DIRECTORY:FindFirstChild(newSound:GetAttribute("SoundParent")) or car.Body["#Weight"]

	local eq = Instance.new("EqualizerSoundEffect")
	eq.Name = "#EQ"
	eq.HighGain = 0
	eq.MidGain = 0
	eq.LowGain = 0
	eq.Parent = newSound
	local dist = Instance.new("DistortionSoundEffect")
	dist.Name = "#Distortion"
	dist.Level = 0
	dist.Parent = newSound
	
	return newSound, eq, dist
end

function SoundsShared:InitSoundData(newSound, offEQ, throttleEQ, vvlEQ, offDist, throttleDist, sound, soundData, eq, dist, sounds, soundEQCache, modifierDataCache)
	soundEQCache[newSound] = {offEQ, throttleEQ, vvlEQ, offDist, throttleDist}

	cacheEQData(offEQ, modifierDataCache)
	cacheEQData(throttleEQ, modifierDataCache)
	cacheEQData(vvlEQ, modifierDataCache)
	cacheDistortionData(offDist, modifierDataCache)
	cacheDistortionData(throttleDist, modifierDataCache)

	if newSound:FindFirstChild("OffDistortion") then newSound.OffDistortion.Enabled = false end
	if newSound:FindFirstChild("OffEQ") then newSound.OffEQ.Enabled = false end
	if newSound:FindFirstChild("ThrottleDistortion") then newSound.ThrottleDistortion.Enabled = false end
	if newSound:FindFirstChild("ThrottleEQ") then newSound.ThrottleEQ.Enabled = false end
	if newSound:FindFirstChild("VVLEQ") then newSound.VVLEQ.Enabled = false end

	soundData.Sound = newSound
	soundData.Playing = false
	soundData.type = string.sub(sound.Name, 1, 3)
	soundData.EQ = eq
	soundData.Distortion = dist

	-- Cache all possible sound attributes
	soundData.BasePlaybackSpeed = sound:GetAttribute("BasePlaybackSpeed")
	soundData.BaseVolume = sound:GetAttribute("BaseVolume")
	soundData.RangeEnd = sound:GetAttribute("RangeEnd")
	soundData.RangeStart = sound:GetAttribute("RangeStart")
	soundData.RedlinePlaybackSpeed = sound:GetAttribute("RedlinePlaybackSpeed")
	soundData.RedlineVolume = sound:GetAttribute("RedlineVolume")
	soundData.ThrottleVolume = sound:GetAttribute("ThrottleVolume")
	soundData.TransitionEnd = sound:GetAttribute("TransitionEnd")
	soundData.TransitionStart = sound:GetAttribute("TransitionStart")
	soundData.ClutchVolume = sound:GetAttribute("ClutchVolume")
	soundData.Gears = string.split(string.gsub(soundData.Sound:GetAttribute("Gears") or "", " ", ""), ",")
	soundData.OffVolume = sound:GetAttribute("OffVolume")
	soundData.VariablePlaybackSpeed = sound:GetAttribute("VariablePlaybackSpeed")
	soundData.VariableVolume = sound:GetAttribute("VariableVolume")
	soundData.PlaybackSpeedIncrease = sound:GetAttribute("PlaybackSpeedIncrease")
	soundData.VolumeIncrease = sound:GetAttribute("VolumeIncrease")
	soundData.Sensitivity = sound:GetAttribute("Sensitivity")
	soundData.MaxPitch = sound:GetAttribute("MaxPitch")
	soundData.Pitch = sound:GetAttribute("Pitch")
	soundData.Volume = sound:GetAttribute("Volume")

	table.insert(sounds, soundData)
end

local updateBOV = false
local lastBOV = tick()
local prevBoost = 0

function SoundsShared:ApplySounds(Throttle, RPM, AverageRotSpeed, Gear, IsOn, Starting, BoostTurbo, BoostSuper, Clutch, VVL, sounds, _Tune, Units, soundEQCache, modifierDataCache)
	for _, soundData in sounds do
		if soundData.type == "ENG" then
			if soundData.Playing == false then
				soundData.Playing = true
				soundData.Sound.Playing = true
			end
			soundData.EQ.HighGain = eqGain(soundData.Sound, "HighGain", Throttle, VVL, soundEQCache, modifierDataCache)
			soundData.EQ.MidGain = eqGain(soundData.Sound, "MidGain", Throttle, VVL, soundEQCache, modifierDataCache)
			soundData.EQ.LowGain = eqGain(soundData.Sound, "LowGain", Throttle, VVL, soundEQCache, modifierDataCache)
			soundData.Distortion.Level = distGain(soundData.Sound, Throttle, soundEQCache, modifierDataCache)
			soundData.Sound.PlaybackSpeed = soundData.BasePlaybackSpeed + (soundData.RedlinePlaybackSpeed - soundData.BasePlaybackSpeed) * (RPM/_Tune.Redline)
			soundData.Sound.Volume = IsOn * (soundData.BaseVolume + (soundData.ThrottleVolume*Throttle) + (soundData.RedlineVolume*(RPM/_Tune.Redline))) * math.clamp(1/soundData.TransitionStart*(RPM-soundData.RangeStart),0,1) * math.clamp(-1/soundData.TransitionEnd*(RPM-soundData.RangeEnd),0,1)

		elseif soundData.type == "TRA" then
			if soundData.Playing == false then
				soundData.Playing = true
				soundData.Sound.Playing = true
			end
			soundData.Sound.PlaybackSpeed = soundData.VariablePlaybackSpeed * (AverageRotSpeed/(300*(Units.Length_mm/1000)*3.6))
			soundData.Sound.Volume = table.find(soundData.Gears, tostring(Gear)) and (soundData.ClutchVolume + ((soundData.BaseVolume + soundData.VariableVolume*(AverageRotSpeed/(300*(Units.Length_mm/1000)*3.6))) - soundData.ClutchVolume) * (1-Clutch) + soundData.ThrottleVolume*Throttle) or soundData.OffVolume

		elseif soundData.type == "TUR" then
			if soundData.Playing == false then
				soundData.Playing = true
				soundData.Sound.Playing = true
			end
			soundData.Sound.PlaybackSpeed = soundData.BasePlaybackSpeed + soundData.PlaybackSpeedIncrease * BoostTurbo
			soundData.Sound.Volume = soundData.VolumeIncrease * BoostTurbo

		elseif soundData.type == "SUP" then
			if soundData.Playing == false then
				soundData.Playing = true
				soundData.Sound.Playing = true
			end
			soundData.Sound.PlaybackSpeed = soundData.BasePlaybackSpeed + soundData.PlaybackSpeedIncrease * BoostSuper
			soundData.Sound.Volume = soundData.VolumeIncrease * BoostSuper

		elseif soundData.type == "BOV" then
			if (BoostTurbo - soundData.Sensitivity < prevBoost) and (tick()-lastBOV > 1) and Throttle < .8 then
				updateBOV = true
				soundData.Sound.PlaybackSpeed = soundData.BasePlaybackSpeed + soundData.PlaybackSpeedIncrease * BoostTurbo
				soundData.Sound.Volume = soundData.VolumeIncrease * BoostTurbo
				soundData.Sound.TimePosition = 0
				soundData.Sound.Playing = true
			end
			prevBoost = BoostTurbo

		elseif soundData.type == "IGN" then
			if Starting then
				if not soundData.Sound:GetAttribute("Played") then
					soundData.Sound.TimePosition = 0
					soundData.Sound.Playing = true
					soundData.Playing = true
				end
				soundData.Sound:SetAttribute("Played", true)
				soundData.Sound.Volume = soundData.Volume
				soundData.Sound.PlaybackSpeed = soundData.Pitch + (soundData.MaxPitch - soundData.Pitch) * (RPM/_Tune.IdleRPM)
			else
				soundData.Sound:SetAttribute("Played", false)
				if soundData.Playing == true then
					soundData.Playing = false
					soundData.Sound.Playing = false
				end
			end

		end
	end
	if updateBOV then
		lastBOV = tick()
		updateBOV = false
	end
end

return SoundsShared
