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
--------------------------------------------------------------------------
-- Editable values
local LineLifetime = 1
local FPS = 15
local PollingRate = 60
local AntiJitter = 8

-- Run
local GForces = {}

function GForces:Init(interface: ScreenGui)
	local gui = interface.GForces
	
	-- Services
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Debris = game:GetService("Debris")
	
	local car = interface.Car.Value
	local context = interface.ACInputContext
	local values = interface.Values

	local _Tune = require(car["A-Chassis Tune"])
	local Units = require(script.Parent.Parent.Parent.Units)
	
	local gauge = gui.Frame
	local visuals = gauge.Visuals
	local weight = car.Body["#Weight"]
	local AccelerationValue = values.Acceleration
	local history = {}
	local framePool = {}
	local showingNums = false
	
	-- Visibility toggles
	local toggledVisible, touchVisible = true, true
	local function updateUIVisiblity()
		gui.Visible = toggledVisible and touchVisible
	end
	
	local function updatePreferredInput(preferredInput: Enum.PreferredInput)
		touchVisible = preferredInput ~= Enum.PreferredInput.Touch
		updateUIVisiblity()
	end
	
	context.ToggleUI.Pressed:Connect(function()
		toggledVisible = not toggledVisible
		updateUIVisiblity()
	end)
	
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updatePreferredInput)
	updatePreferredInput(UserInputService.PreferredInput)

	gauge.ToggleNum.MouseButton1Click:Connect(function()
		showingNums = not showingNums
		gauge.XNum.Visible = showingNums
		gauge.YNum.Visible = showingNums
	end)

	-- Runtime loop
	local function removeFrame(frame)
		frame.Parent = nil
		table.insert(framePool, frame)
	end
	local function PollingLoop()
		while task.wait(1/PollingRate) do
			local value = AccelerationValue.Value

			-- Values
			local accel = value*Vector3.new(1, 0, 1)/(Units.Velocity_mdivs)/((_Tune.GravComp>0 and _Tune.GravComp or workspace.Gravity)*(Units.Length_mm/1000))
			local g = -(weight.CFrame:VectorToObjectSpace(accel))

			-- GForce damping and setting things
			if g.Unit ~= g.Unit then g = Vector3.new(0.001, 0, 0) end -- Prevent 0, 0, 0

			table.insert(history, g.Magnitude * g.Unit)
			if #history > AntiJitter then
				table.remove(history, 1)
			end
		end
	end
	local function UpdateLoop()
		while task.wait(1/FPS) do
			local avgPos = Vector3.new()
			for _, pos in history do
				avgPos += pos
			end
			avgPos /= #history

			-- Clamping only, use avgPos for the actual values
			local old = gauge.Indicator.Position
			local indicatorPosition = avgPos.Unit * math.clamp(avgPos.Magnitude, 0, 3)
			gauge.Indicator.Position = UDim2.new(math.clamp(0.5 + 0.5*(indicatorPosition.X/3), -1, 1), 0, math.clamp(0.5 + 0.5*(indicatorPosition.Z/3), -1, 1), 0)

			-- Set discrete numbers
			if showingNums then
				gauge.XNum.Text = string.format("%.1f", math.round(avgPos.X * 10)/10)
				gauge.XNum.Text = gauge.XNum.Text == "-0.0" and "0.0" or gauge.XNum.Text
				gauge.YNum.Text = string.format("%.1f", math.round(avgPos.Z * 10)/10)
				gauge.YNum.Text = gauge.YNum.Text == "-0.0" and "0.0" or gauge.YNum.Text
			end

			-- Frame stuff
			local pos = gauge.Indicator.Position
			local vec = Vector2.new((pos-old).X.Scale, (pos-old).Y.Scale)
			local frame: Frame
			if framePool[1] then
				frame = framePool[1]
				table.remove(framePool, 1)
			else
				frame = Instance.new("Frame")
				frame.Name = "Visual"
				frame.AnchorPoint = Vector2.new(.5, .5)
				frame.BackgroundColor3 = Color3.new(1,1,1)
				frame.BackgroundTransparency = 0.8
				frame.BorderSizePixel = 0
			end
			frame.Size = UDim2.new(vec.Magnitude, 0, .01, 0)
			frame.Rotation = math.atan(vec.Unit.Y/vec.Unit.X)*(180/math.pi)
			frame.Position = old:Lerp(pos, .5)
			frame.Parent = visuals

			-- Removal
			task.delay(LineLifetime, removeFrame, frame)
		end
	end
	task.spawn(PollingLoop)
	task.spawn(UpdateLoop)
end

return GForces
