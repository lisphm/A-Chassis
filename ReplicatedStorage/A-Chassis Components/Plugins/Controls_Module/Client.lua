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
local Controls = {}

function Controls:Init(interface: ScreenGui)
	local gui = interface["Controls Module"]
	
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local playermouse = game:GetService("Players").LocalPlayer:GetMouse()
	
	local car = interface.Car.Value
	local Pointer = require(script.Parent.Parent.Parent.Units)
	local context = interface.ACInputContext

	local Controls = interface:WaitForChild("Controls")
	local ControlsOpen = interface.ControlsOpen
	local _Tune = require(car["A-Chassis Tune"])
	
	local window = gui.Window
	local open = false
	local firstOpen = false

	local allEntries = {}

	local con1, con2 = nil, nil
	local canInput, inputType, inputKey = false, nil, nil

	local UITweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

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

	local function setup()
		local keyboard = window.KeyboardSF
		local mouse = keyboard:Clone() mouse.Name = "MouseSF" mouse.Position = UDim2.new(1, 5, 0, 80) mouse.Parent = window
		local contlr = keyboard:Clone() contlr.Name = "ControllerSF" contlr.Position = UDim2.new(2, 5, 0, 80) contlr.Parent = window

		for name, keycode in pairs(_Tune.Controls) do
			local entry = keyboard.Placeholder:Clone()
			entry.Name = name
			entry.TextButton.Text = keycode.Name
			entry.Visible = true

			if string.find(name, "Mouse") then
				entry.Text = string.gsub(name, "Mouse", "")
				entry.Parent = mouse
			elseif string.find(name, "Contlr") then
				entry.Text = string.gsub(name, "Contlr", "")
				entry.Parent = contlr
			else
				entry.Text = name
				entry.Parent = keyboard
			end
			table.insert(allEntries, entry)
		end

		for name, value in pairs(_Tune.Peripherals) do
			local entry = keyboard.PlaceholderPeripheral:Clone()
			entry.Name = name
			entry.Frame.TextButton.Position = UDim2.new(value/100, 0, .5, 0)
			entry.Frame.TextButton.TextBox.Text = math.round(value) .."%"
			entry.Visible = true

			if string.find(name, "M") then
				entry.Text = string.gsub(name, "M", "")
				entry.Parent = mouse
			elseif string.find(name, "Control") then
				entry.Text = string.gsub(name, "Control", "")
				entry.Parent = contlr
			else
				entry.Text = name
				entry.Parent = keyboard
			end
			table.insert(allEntries, entry)
		end

		--navigation
		local function navTo(button)
			for _, v in next, window:GetChildren() do
				if v:IsA("TextButton") then
					if v.Name == button.Name then
						v.BackgroundColor3 = Color3.new(1,1,1)
						v.BackgroundTransparency = 0
						v.TextColor3 = Color3.new()
						v.UIGradient.Enabled = false
						v.Frame.Visible = true
					else
						v.BackgroundColor3 = Color3.new()
						v.BackgroundTransparency = .5
						v.TextColor3 = Color3.new(1,1,1)
						v.UIGradient.Enabled = true
						v.Frame.Visible = false
					end
				end
			end
			local pos = 0
			if button.Name == "Controller" then
				pos = -2
			elseif button.Name == "Mouse" then
				pos = -1
			end
			TweenService:Create(window.Highlight, UITweenInfo, {Position = UDim2.new(button.Position.X.Scale, 0, 0, 77)}):Play()
			TweenService:Create(keyboard, UITweenInfo, {Position = UDim2.new(pos, 5, 0, 80)}):Play()
			TweenService:Create(mouse, UITweenInfo, {Position = UDim2.new(pos + 1, 5, 0, 80)}):Play()
			TweenService:Create(contlr, UITweenInfo, {Position = UDim2.new(pos + 2, 5, 0, 80)}):Play()
		end
		window.Controller.MouseButton1Click:Connect(function()
			navTo(window.Controller)
		end)
		window.Mouse.MouseButton1Click:Connect(function()
			navTo(window.Mouse)
		end)
		window.Keyboard.MouseButton1Click:Connect(function()
			navTo(window.Keyboard)
		end)

		--key assigning
		for _, entry in next, allEntries do
			local button = entry:FindFirstChildWhichIsA("TextButton")
			if button then --this is a normal key press thing
				button.MouseButton1Click:Connect(function()
					if con1 then con1:Disconnect() end
					if con2 then con2:Disconnect() end
					ControlsOpen.Value = true
					interface.ACContext.Enabled = false
					window.Overlay.Visible = true
					canInput = true

					con1 = UserInputService.InputBegan:Connect(function(input)
						if canInput then
							inputKey, inputType = input.KeyCode, input.UserInputType
						end
					end)
					con2 = UserInputService.InputChanged:Connect(function(input)
						if canInput and (input.KeyCode==Enum.KeyCode.Thumbstick1 or input.KeyCode==Enum.KeyCode.Thumbstick2) then
							inputKey, inputType = input.KeyCode, input.UserInputType
						end
					end)

					repeat wait() until inputKey
					if con1 then con1:Disconnect() end
					if con2 then con2:Disconnect() end

					if inputKey == Enum.KeyCode.Return or inputKey == Enum.KeyCode.KeypadEnter then
						-- do nothing
					elseif string.find(entry.Name, "Contlr") then
						if string.find(inputType.Name, "Gamepad") then
							Controls[entry.Name].Value = inputKey.Name
							entry.TextButton.Text = inputKey.Name
						else
							window.Overlay.Visible = false
							window.Error.Visible = true
						end
					elseif entry.Name == "MouseThrottle" or entry.Name == "MouseBrake" then
						if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.MouseButton2 or inputType ==  Enum.UserInputType.Keyboard then
							local v = inputKey.Name
							if inputType == Enum.UserInputType.MouseButton1 then
								v = "MouseLeftButton"
							elseif inputType == Enum.UserInputType.MouseButton2 then
								v = "MouseRightButton"
							end
							Controls[entry.Name].Value = v
							button.Text = v
						else
							window.Overlay.Visible = false
							window.Error.Visible = true
						end	
					else
						if inputType == Enum.UserInputType.Keyboard then
							Controls[entry.Name].Value = inputKey.Name
							button.Text = inputKey.Name
						else
							window.Overlay.Visible = false
							window.Error.Visible = true
						end
					end

					inputKey, inputType, canInput = nil, nil, false
					wait(.2)
					window.Overlay.Visible = false
					ControlsOpen.Value = false
					interface.ACContext.Enabled = true
				end)
			else --this is a slider
				local holding = false
				entry.Frame.TextButton.MouseButton1Down:Connect(function()
					holding = true
				end)
				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						holding = false
					end
				end)
				playermouse.Move:Connect(function()
					if holding then
						local x = (playermouse.X-entry.Frame.AbsolutePosition.X)/entry.Frame.AbsoluteSize.X
						entry.Frame.TextButton.Position = UDim2.new(math.clamp(x, 0, 1), 0, .5, 0)
					end
				end)
				entry.Frame.TextButton.Changed:Connect(function()
					Controls[entry.Name].Value = entry.Frame.TextButton.Position.X.Scale * 100
					entry.Frame.TextButton.TextBox.Text = math.round(Controls[entry.Name].Value).."%"
				end)
				entry.Frame.TextButton.TextBox:GetPropertyChangedSignal("CursorPosition"):Connect(function()
					if entry.Frame.TextButton.TextBox.CursorPosition == -1 then
						entry.Frame.TextButton.Position = UDim2.new(math.clamp((tonumber(entry.Frame.TextButton.TextBox.Text) or Controls[entry.Name].Value)/100,0,1), 0, .5, 0)
					end
				end)
			end
		end

		window.Error:GetPropertyChangedSignal("Visible"):Connect(function()
			wait(3)
			window.Error.Visible = false
		end)
	end

	gui.Toggle.MouseButton1Click:Connect(function()
		if not firstOpen then
			firstOpen = true
			setup()
		end

		if open then
			gui.Toggle.BackgroundColor3 = Color3.new(0,0,0)
			gui.Toggle.BackgroundTransparency = .5
			gui.Toggle.UIGradient.Enabled = true
			gui.Toggle.TextColor3 = Color3.new(1,1,1)
			TweenService:Create(window, UITweenInfo, {Position = UDim2.new(.5, 0, 1.5, 0)}):Play()
			open = false
		else
			gui.Toggle.BackgroundColor3 = Color3.new(1,1,1)
			gui.Toggle.BackgroundTransparency = 0
			gui.Toggle.UIGradient.Enabled = false
			gui.Toggle.TextColor3 = Color3.new(0,0,0)
			TweenService:Create(window, UITweenInfo, {Position = UDim2.new(.5, 0, .5, 0)}):Play()
			open = true
		end
	end)
end

return Controls
