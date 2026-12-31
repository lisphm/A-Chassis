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

local MiscWeld = {}

function MiscWeld:Init(interface: ScreenGui)
	local car = interface.Car.Value
	local misc = car:WaitForChild("Misc")
	
	local Welder = require(script.Parent.Parent.Parent.ServerRuntime.Welder)
	
	local WeldTune = require(interface.WeldTune)
	
	--[[
	
	Welder module usage:
	
		Welder:MakeWeldConstraint(part1: BasePart, part2: BasePart): WeldConstraint
			> Makes a WeldConstraint between part1 and part2. 
			> Parents the constraint to part1. 
			> Returns the WeldConstraint instance created.
		
		Welder:MakeWeld(part1: BasePart, part2: BasePart, jointType: string?, motorSpeed: number?): WeldConstraint | Motor6D
			> Makes a joint between part1 and part2. 
			> If jointType is omitted or equals "Weld", the function simply defers to MakeWeldConstraint
			> If jointType is a "Motor6D", it creates a Motor6D instance with its MaxVelocity set to motorSpeed
			> Returns the joint instance created.
			
		Welder:ModelWeld(model: Model | BasePart, part: BasePart): {WeldConstraint}
			> Creates a WeldConstraint between all the BasePart descendants within the Model or BasePart and welds it to "part"
			> Parents the WeldConstraints to the descendants of the model
			> Returns a table of all of the WeldConstraints created
			
		Welder:Unanchor(model: Model | BasePart)
			> Unanchors all of the BasePart descendants of a Model
			> Unanchors "model" if it is a BasePart itself
			
	Plugin Info:
		
		Create your own weld functions here. Use WeldTune to access values that are unique for each vehicle.
	
	]]
	
	-------------------------- Add code down below --------------------------
	
	local function applyOffset(child: Instance)
		if not child:IsA("Weld") or child.Name ~= "SeatWeld" then return end
		child.C0 = CFrame.new(WeldTune.SeatWeldPosition) * CFrame.fromEulerAngles(-math.pi/2, 0, 0) * CFrame.Angles(math.rad(WeldTune.SeatWeldOrientation.X), math.rad(WeldTune.SeatWeldOrientation.Y), math.rad(WeldTune.SeatWeldOrientation.Z))
	end
	
	car.DriveSeat.ChildAdded:Connect(applyOffset)
	
	if WeldTune.ApplyOffsetToAllSeats then
		for _, v: Instance in car:GetDescendants() do
			if not v:IsA("Seat") then continue end
			v.ChildAdded:Connect(applyOffset)
		end
	end
end

return MiscWeld