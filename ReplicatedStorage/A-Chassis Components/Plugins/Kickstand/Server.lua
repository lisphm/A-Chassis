-- @ScriptType: ModuleScript
local Kickstand = {}

function Kickstand:Init(interface: ScreenGui)
	local bike = interface.Bike.Value
	local kickstand = bike.Body.Kickstand

	bike:WaitForChild("DriveSeat"):GetPropertyChangedSignal("Occupant"):Connect(function()
		kickstand.CanCollide = not (bike.DriveSeat.Occupant ~= nil)
	end)

	kickstand.CanCollide = bike.DriveSeat.Occupant == nil
end

return Kickstand
