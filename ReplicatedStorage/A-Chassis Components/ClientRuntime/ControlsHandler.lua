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

local ControlsHandler = {}

function ControlsHandler:Init(Tune: {}, Status: {}, interface: ScreenGui)
	local UserInputService = game:GetService("UserInputService") -- TODO: Remove UIS once IAS is adopted into the player scripts by default
	local ContextMapping = require(script.Parent.Parent.ContextMapping)
	local context = interface.ACInputContext
	
	-- Initialize ContextMapping
	ContextMapping:Init(Tune, context)

	local Controls = interface:FindFirstChild("Controls") :: Folder
	if not Controls then
		Controls = Instance.new("Folder")
		Controls.Name = "Controls"
		Controls.Parent = interface
	end

	for i, v in Tune.Controls do
		local a = Instance.new("StringValue")
		a.Name = i
		a.Value = v.Name
		a.Changed:Connect(function(value: string)
			Tune.Controls[i] = Enum.KeyCode[value]
			ContextMapping:RefreshBinding(i)
		end)
		a.Parent = Controls
	end

	-- Deadzone Adjust
	for i, v in Tune.Peripherals do
		local a = Instance.new("IntValue")
		a.Name = i
		a.Value = v
		a.Changed:Connect(function(value: number) 
			value = math.clamp(value, 0, 100)
			a.Value = value
			Tune.Peripherals[i] = value

			local peripheralToControl = ContextMapping.peripheralToControl[i]
			if not peripheralToControl then return end
			ContextMapping:RefreshBinding(peripheralToControl)
		end)
		a.Parent = Controls
	end

	-- Input Handler
	-- Shifting (-1/1)
	context.Shift.StateChanged:Connect(function(v)
		if (Status._TMode == "Auto" and (v == 1 and Status._CGear >= 1 or v == -1 and Status._CGear >= 2)) then return end -- Don't allow shifting on certain gears in Auto mode
		if v == 1 and not Status._ShiftUp then
			Status._ShiftUp = true
		elseif v == -1 and not Status._ShiftDn then
			Status._ShiftDn = true
		end
	end)

	-- Clutch (0-1)
	context.Clutch.StateChanged:Connect(function(v)
		if v > 0.5 and Status._TMode == "Manual" then
			Status._ClPressing = true
			Status._PlayerClutch = true
		else
			Status._ClPressing = false
			Status._PlayerClutch = false
		end
	end)

	-- PBrake (true/false)
	context.PBrake.Pressed:Connect(function()
		Status._PBrake = not Status._PBrake
	end)

	context.PBrake.Released:Connect(function()
		if Status._Velocity.Magnitude>5 then Status._PBrake = false end
	end)

	-- Switch Shift Mode (true/false)
	context.ToggleTransMode.Pressed:Connect(function()
		local n=1
		for i,v in Tune.TransModes do
			if v==Status._TMode then n=i break end
		end
		n=n+1
		if n>#Tune.TransModes then n=1 end
		Status._TMode = Tune.TransModes[n]
	end)

	-- Toggle mouse steer
	local ignoreActionList = {
		[context.ToggleMouseDrive] = true,
		[context.ToggleTransMode] = true,
		[context.ToggleTCS] = true,
		[context.ToggleABS] = true,
		[context.ToggleCS] = true,
	}
	context.ToggleMouseDrive.Pressed:Connect(function()
		Status._MSteer = not Status._MSteer
		ContextMapping:EnableBinding("Mouse", Status._MSteer, ignoreActionList)
		ContextMapping:EnableBinding("Keyboard", not Status._MSteer, ignoreActionList)
		ContextMapping:EnableBinding("Keyboard2", not Status._MSteer, ignoreActionList)

		-- TODO: remove when UIS is phased out
		Status._GSteerT = 0
	end)

	-- Throttle (0-1)
	context.Throttle.StateChanged:Connect(function(v)
		Status._IThrot = v
	end)

	-- Brake (0-1)
	context.Brake.StateChanged:Connect(function(v)
		Status._IBrake = v
	end)

	-- Steer (-1-1)
	context.Steer.StateChanged:Connect(function(v)
		Status._GSteerT = v
		Status._SteerL = v < 0
		Status._SteerR = v > 0
	end)

	-- Mouse steer
	context.MouseSteer.StateChanged:Connect(function(v)
		if v.X == -1 or v.Y == -1 or not Status._MSteer then return end
		local msWidth = math.max(1, workspace.CurrentCamera.ViewportSize.X * Tune.Peripherals.MSteerWidth/200)
		local mdZone = Tune.Peripherals.MSteerDZone/100
		local mST = ((v.X - workspace.CurrentCamera.ViewportSize.X/2)/msWidth)
		if math.abs(mST)<=mdZone then
			Status._GSteerT = 0
		else
			Status._GSteerT = (math.max(math.min((math.abs(mST)-mdZone),(1-mdZone)),0)/(1-mdZone))^Tune.MSteerExp * (mST / math.abs(mST))
		end
	end)

	-- Input bindings to left/right arrows and thumbstick are blocked when Workspace.PlayerScriptsUseInputActionSystem is false
	-- Use UIS to handle when Workspace.PlayerScriptsUseInputActionSystem is false (PlayerModule exists in PlayerScripts when false)
	-- Workspace.PlayerScriptsUseInputActionSystem is not script-accessible currently
	-- TODO: Remove when Workspace.PlayerScriptsUseInputActionSystem becomes true by default
	if workspace.AuthorityMode ~= Enum.AuthorityMode.Server then
		-- Nested if-statement because LocalPlayer is not available in Server authority mode
		if game:GetService("Players").LocalPlayer.PlayerScripts:FindFirstChild("PlayerModule") then
			local function handler(input, gameProcessed)
				local ChatInputBarConfiguration = game:GetService("TextChatService").ChatInputBarConfiguration
				if not ChatInputBarConfiguration.IsFocused and not UserInputService:GetFocusedTextBox() and context.Enabled then
					-- Steer left
					if input.KeyCode == context.Steer.Keyboard.Down and not Status._MSteer then
						if input.UserInputState == Enum.UserInputState.Begin then
							Status._GSteerT = -1
							Status._SteerL = true
						else
							if Status._SteerR then
								Status._GSteerT = 1
							else
								Status._GSteerT = 0
							end
							Status._SteerL = false
						end

						-- Steer Right
					elseif input.KeyCode == context.Steer.Keyboard.Up and not Status._MSteer then
						if input.UserInputState == Enum.UserInputState.Begin then
							Status._GSteerT = 1
							Status._SteerR = true
						else
							if Status._SteerL then
								Status._GSteerT = -1
							else
								Status._GSteerT = 0
							end
							Status._SteerR = false
						end
					end

					if input.UserInputType and input.UserInputType.Name:find("Gamepad") then
						-- Gamepad Steering
						if (input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2) and string.find(context.Steer.ControllerLeft.KeyCode.Name, input.KeyCode.Name) then
							if input.Position.X >= 0 then
								local cDZone = math.min(0.99, Tune.Peripherals.ControlRDZone / 100)
								if math.abs(input.Position.X) > cDZone then
									Status._GSteerT = (input.Position.X - cDZone) / (1 - cDZone)
								else
									Status._GSteerT = 0
								end
							else
								local cDZone = math.min(0.99, Tune.Peripherals.ControlLDZone / 100)
								if math.abs(input.Position.X) > cDZone then
									Status._GSteerT = (input.Position.X + cDZone) / (1 - cDZone)
								else
									Status._GSteerT = 0
								end
							end
						end
					end
				else
					Status._GSteerT = 0
				end
			end

			UserInputService.InputBegan:Connect(handler)
			UserInputService.InputChanged:Connect(handler)
			UserInputService.InputEnded:Connect(handler)
		end
	end

	-- Toggle TCS and ESC (true/false)
	context.ToggleTCS.Released:Connect(function()
		if Tune.ESCEnabled then
			if Status._TCS and Status._ESC then
				Status._ESC = false
			elseif Status._TCS and not Status._ESC then
				Status._TCS = false
			elseif not Status._TCS and not Status._ESC then
				Status._TCS = true
				Status._ESC = true
			else
				Status._TCS = false
				Status._ESC = false
			end
		else
			Status._TCS = not Status._TCS
		end
	end)

	-- Toggle ABS (true/false)
	context.ToggleABS.Released:Connect(function()
		Status._ABS = not Status._ABS
	end)

	-- Toggle CS (true/false)
	context.ToggleCS.Released:Connect(function()
		Status._CS = not Status._CS
	end)
	
	-- Deprecate virtual input
	local virtualInput = interface.Drive:FindFirstChild("VirtualInput")
	if virtualInput then
		virtualInput.Event:Connect(function()
			warn("VirtualInput was used but has been deprecated. Use ACContext instead.")
		end)
	end
end


return ControlsHandler
