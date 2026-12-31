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

--Helper module to automate mapping of Tune.Controls or Controls folder to the InputContext

local ContextMapping = {}

-- Values omitted from Tune.Controls have the action name as the value
ContextMapping.actionMap = {
	--Primary Controls
	SteerLeft				= "Steer",
	SteerRight				= "Steer",

	--Secondary Controls
	Throttle2				= "Throttle",
	Brake2					= "Brake",
	SteerLeft2				= "Steer",
	SteerRight2				= "Steer",

	--Manual Transmission
	ShiftUp					= "Shift",
	ShiftDown				= "Shift",

	--Mouse Controls
	MouseThrottle			= "Throttle",
	MouseBrake				= "Brake",
	MouseClutch				= "Clutch",
	MouseShiftUp			= "Shift",
	MouseShiftDown			= "Shift",
	MousePBrake				= "PBrake",

	--Controller Mapping
	ContlrThrottle			= "Throttle",
	ContlrBrake				= "Brake",
	ContlrSteer				= "Steer",
	ContlrShiftUp			= "Shift",
	ContlrShiftDown			= "Shift",
	ContlrClutch			= "Clutch",
	ContlrPBrake			= "PBrake",
	ContlrToggleTMode		= "ToggleTransMode",
	ContlrToggleTCS			= "ToggleTCS",
	ContlrToggleABS			= "ToggleABS",
	ContlrToggleCS			= "ToggleCS",
}

-- Values omitted default to "Keyboard"
ContextMapping.bindingMap = {
	Throttle2 = "Keyboard2",
	Brake2 = "Keyboard2",
	
	SteerLeft2 = "Keyboard2",
	SteerRight2 = "Keyboard2",
	
	MouseThrottle = "Mouse",
	MouseBrake = "Mouse",
	MouseClutch = "Mouse",
	MouseShiftUp = "Mouse",
	MouseShiftDown = "Mouse",
	MousePBrake = "Mouse",
	
	ContlrThrottle = "Controller",
	ContlrBrake = "Controller",
	ContlrSteer = {"ControllerLeft", "ControllerRight"},
	ContlrShiftUp = "Controller",
	ContlrShiftDown = "Controller",
	ContlrClutch = "Controller",
	ContlrPBrake = "Controller",
	ContlrToggleTMode = "Controller",
	ContlrToggleTCS = "Controller",
	ContlrToggleABS = "Controller",
	ContlrToggleCS = "Controller"
}
-- string.find is probably slower than a LUT

ContextMapping.keyCodeSuffix = {
	ContlrSteer = {"Left", "Right"} -- Ex. adds onto Thumbstick1 -> Thumbstick1Left, Thumbstick1Right
}

-- Values omitted default to "KeyCode"
ContextMapping.directionMap = {
	SteerLeft = "Down",
	SteerRight = "Up",
	SteerLeft2 = "Down",
	SteerRight2 = "Up",
	
	ShiftUp = "Up",
	ShiftDown = "Down",
	
	MouseShiftUp = "Up",
	MouseShiftDown = "Down",
	
	ContlrShiftUp = "Up",
	ContlrShiftDown = "Down",
}

ContextMapping.deadzoneMap = {
	ContlrSteer = {"ControlLDZone", "ControlRDZone"}
}

ContextMapping.peripheralToControl = { -- deadzoneMap flipped, but renamed to better fit its one use case in Drive
	ControlLDZone = "ContlrSteer",
	ControlRDZone = "ContlrSteer",
}

ContextMapping.Tune = nil :: {[string] : any}
ContextMapping.context = nil :: InputContext

function ContextMapping:Init(Tune: {[string] : any}, context: InputContext)
	self.context = context
	self.Tune = Tune
end

local function applyProperties(self, name: string, key: Enum.KeyCode, typeCheck: string, action: InputAction, bindingName: string, mapIndex: number?)
	local binding: InputBinding = action[bindingName]

	-- Append keycode suffix
	local suffix = self.keyCodeSuffix[name]
	if type(suffix) == typeCheck and (key == Enum.KeyCode.Thumbstick1 or key == Enum.KeyCode.Thumbstick2) then
		key = Enum.KeyCode[key.Name..(typeCheck == "table" and suffix[mapIndex] or suffix)]
	end

	-- Set deadzone
	local deadzone = self.deadzoneMap[name]
	if type(deadzone) == typeCheck then
		binding.Deadzone = NumberRange.new(self.Tune.Peripherals[(typeCheck == "table" and deadzone[mapIndex] or deadzone)]/100, 1)
	end

	-- Switch between setting Up, Down, or KeyCode
	local directionMap = self.directionMap[name]
	if type(directionMap) == typeCheck then
		binding[typeCheck == "table" and directionMap[mapIndex] or directionMap] = key
	else
		binding.KeyCode = key
	end
end

function ContextMapping:SetBinding(name: string, key: Enum.KeyCode)
	if not self.context or not self.Tune then return end
	
	local action = self.context[self.actionMap[name] or name]
	local bindingMap = self.bindingMap[name] or "Keyboard"
	if type(bindingMap) == "string" then
		applyProperties(self, name, key, "string", action, bindingMap)
	elseif type(bindingMap) == "table" then
		for mapIndex, bindingName in bindingMap do
			applyProperties(self, name, key, "table", action, bindingName, mapIndex)
		end
	end
end

function ContextMapping:EnableBinding(bindingName: string, listType: string?, actionList: {string}?, enabled: boolean?)
	if not self.context then return end
	
	for _, action: InputAction in self.context:GetChildren() do
		if listType and actionList then
			local isActionInList = table.find(actionList, action.Name) ~= nil
			if (listType == "Include" and not isActionInList) or (listType == "Exclude" and isActionInList) then continue end
		end
		for _, binding: InputBinding in action:GetChildren() do
			if binding.Name ~= bindingName then continue end
			binding.Type = (enabled == true or enabled == nil) and Enum.InputBindingType.Automatic or Enum.InputBindingType.Scriptable
		end
	end
end

function ContextMapping:DisableBinding(bindingName: string, listType: string?, actionList: {string}?)
	self:EnableBinding(bindingName, listType, actionList, false)
end

function ContextMapping:RefreshBinding(name: string) --Applies with a Tune change	
	self:SetBinding(name, self.Tune.Controls[name])
end

return ContextMapping
