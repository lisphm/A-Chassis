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
local EffectScaling = {}

function EffectScaling:ScaleVolume(smokeStress: number): number
	return smokeStress ^ 3 * 1.7
end

function EffectScaling:ScalePitch(smokeStress: number): number
	return 1.3 - 0.3 * smokeStress
end

function EffectScaling:ScaleRate(smokeStress: number): number
	return smokeStress^10 * 100
end

function EffectScaling:ScaleTremolo(lateralDiff: number): number
	return lateralDiff
end

function EffectScaling:ScaleWidth(sizeX: number, compression: number): number
	return sizeX/2*.8 + .1*compression
end

function EffectScaling:ScaleCompression(diff: number): number
	return math.clamp(diff/.1, 0, 1)
end

function EffectScaling:ScaleTrailStress(smokeStress: number): number
	return smokeStress ^ 3
end

return EffectScaling