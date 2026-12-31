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

local Mobile = {}

function Mobile:Init(interface: ScreenGui)
	-- Initialize GUI
	local gui = interface.Mobile
	
	-- Services
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local StarterGui = game:GetService("StarterGui")
	local GuiService = game:GetService("GuiService")
	
	-- Get system instances
	local car = interface.Car.Value :: Model
	local player = Players.LocalPlayer :: Player
	local values = interface.Values :: Folder
	local context = interface.ACInputContext :: InputContext
	
	-- Get UI instances
	local tap = gui.Tap :: Frame
	local tilt = gui.Tilt :: Frame
	
	-- Store and set device orientation
	player.PlayerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
	
	-- Disable touch controls
	local touchControlsEnabled = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	
	-- Handle jumping
	gui.Jump.MouseButton1Down:Connect(function()		
		gui.Jump.ImageRectOffset = Vector2.new(146, 146)
		player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end)
	
	-- Handle driver exit
	car.DriveSeat.ChildRemoved:Connect(function(child)
		if not child:IsA("Weld") or child.Name ~= "SeatWeld" then return end
		player.PlayerGui.ScreenOrientation = StarterGui.ScreenOrientation
		GuiService.TouchControlsEnabled = touchControlsEnabled
	end)
	
	-- Handle speed
	local lowSpeed = false
	local function handleSpeed(velocity)
		if not gui.Visible then return end
		
		local changed = (velocity.Magnitude < 5) ~= lowSpeed
		lowSpeed = velocity.Magnitude < 5
		
		if not changed then return end
		
		gui.ModeSwitch.Visible = lowSpeed
		gui.Jump.Visible = lowSpeed
		tilt.Throttle.BackgroundTransparency = lowSpeed and .8 or 1
		tilt.Brake.BackgroundTransparency = lowSpeed and .8 or 1
	end
	
	values.Velocity.Changed:Connect(handleSpeed)
	handleSpeed(values.Velocity.Value)
	
	-- Handle visibility
	local function updatePreferredInput(preferredInput: Enum.PreferredInput)
		local touchEnabled = preferredInput == Enum.PreferredInput.Touch
		gui.Visible = touchEnabled
		if touchEnabled then
			car["A-Chassis Tune"]:SetAttribute("AutoShiftVers", "Old")
		else
			car["A-Chassis Tune"]:SetAttribute("AutoShiftVers", nil)
		end
	end
	updatePreferredInput(UserInputService.PreferredInput)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updatePreferredInput)
	
	-- Handle mobile tap mode
	local function handleButton(button: ImageButton, actionName: string, inputValue: any)
		button.MouseButton1Down:Connect(function()	
			if button:IsA("ImageButton") then
				button.ImageColor3 = Color3.new(1, 1, 1)
				button.ImageTransparency = 0.6
				button.Icon.ImageColor3 = Color3.new(0, 0, 0)
				button.Icon.ImageTransparency = 0.5
			end

			context[actionName].Scriptable:Fire(inputValue)
		end)
		button.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			
			if button:IsA("ImageButton") then
				button.ImageColor3 = Color3.new(0, 0, 0)
				button.ImageTransparency = 0
				button.Icon.ImageColor3 = Color3.new(1, 1, 1)
				button.Icon.ImageTransparency = 0.8
			end

			context[actionName].Scriptable:Fire(0)
		end)
	end
	
	handleButton(tap.Throttle, "Throttle", 1)
	handleButton(tap.Brake, "Brake", 1)
	handleButton(tap.Left, "Steer", -1)
	handleButton(tap.Right, "Steer", 1)
	
	-- Handle mobile tilt mode
	handleButton(tilt.Throttle, "Throttle", 1)
	handleButton(tilt.Brake, "Brake", 1)
	
	
	-- Tap/tilt mode switching (tap = 0, tilt = 1)
	local mode = 0
	local deviceRotationConnection: RBXScriptSignal
	gui.ModeSwitch.MouseButton1Click:Connect(function()
		mode = (mode + 1) % 2
		gui.Tap.Visible = mode == 0
		gui.Tilt.Visible = mode == 1

		if mode == 0 then
			gui.ModeSwitch.Text = "Mode: Tap"
		elseif mode == 1 then
			gui.ModeSwitch.Text = "Mode: Tilt"

			-- Handle DeviceRotationChanged connection here
			if UserInputService.GyroscopeEnabled then
				deviceRotationConnection = UserInputService.DeviceRotationChanged:Connect(function(rotation: InputObject)
					context.Steer.Scriptable:Fire(-math.clamp(rotation.Position.Z*2, -1, 1))
				end)
			end
		end
		
		-- Disconnect deviceRotationConnection
		if mode ~= 1 and deviceRotationConnection then
			deviceRotationConnection:Disconnect()
			context.Steer.Scriptable:Fire(0)
		end
	end)
end

return Mobile
