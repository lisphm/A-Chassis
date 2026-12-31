-- @ScriptType: ModuleScript
local Ignition = {}

function Ignition:Init(interface: ScreenGui)
	local UserInputService = game:GetService("UserInputService")
	
	local car = interface.Car.Value :: Model
	local context = interface.ACInputContext :: InputContext
	local gui = interface.Ignition

	local isOn = interface.IsOn :: BoolValue
	local starting = isOn.Starting :: BoolValue
	local values = interface.Values :: Folder

	local _Tune = require(car["A-Chassis Tune"])

	local function update()
		local gamepadPreferred = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		gui.Text = "Hold <i><stroke color='#000000' thickness='2'><font weight='900'>"..(gamepadPreferred and context.Ignition.Controller.KeyCode.Name or context.Ignition.Keyboard.KeyCode.Name).."</font></stroke></i> to turn on."
		gui.Visible = not isOn.Value
	end
	
	context.Ignition.StateChanged:Connect(function(v)
		if isOn.Value and not starting.Value then
			if not v then return end
			isOn.Value = false
		else
			starting.Value = v and (_Tune.Engine or _Tune.Electric)
		end
	end)

	UserInputService.LastInputTypeChanged:Connect(update)
	isOn.Changed:Connect(update)
	update()
end

return Ignition
