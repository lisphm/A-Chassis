-- @ScriptType: ModuleScript
local Gauges = {}

function Gauges:Init(interface: ScreenGui)
	-- Init gui
	local gui = interface.Gauges
	local car = interface.Car.Value
	
	-- Load required modules
	local Units = require(script.Parent.Parent.Parent.Units)	
	
	local StartupAnimation, autoscaling, UNITS
	
	if interface:FindFirstChild("GaugesTune") then
		local GaugesTune = require(interface.GaugesTune)
		StartupAnimation = GaugesTune.StartupAnimation
		autoscaling = GaugesTune.autoscaling		--Estimates top speed
		UNITS = GaugesTune.UNITS
	else
		-- Below are the default settings that will apply to EVERY car if GaugesTune is not found in Plugins
		StartupAnimation		= true
		autoscaling				= true		--Estimates top speed

		UNITS = {								--Click on speed to change units
			--First unit is default	
			{
				units			= "mph"				,
				scaling			= (Units.Length_mm/1000) * 2.23693629	, -- 1 stud : 280 mm | m/s to mi/h
				maxSpeed		= 180				,
				spInc			= 20				, -- Increment between labelled notches
			},

			{
				units			= "km/h"			,
				scaling			= (Units.Length_mm/1000) * 3.6	, -- 1 stud : 280 mm | m/s to km/h
				maxSpeed		= 280				,
				spInc			= 30				, -- Increment between labelled notches
			},

			{
				units			= "sps"				,
				scaling			= 1					, -- Roblox standard
				maxSpeed		= 280				,
				spInc			= 30				, -- Increment between labelled notches
			}
		}
	end
	
	local UserInputService = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")

	local values = interface.Values

	local _Tune = require(car:WaitForChild("A-Chassis Tune"))
	local context = interface.ACInputContext

	context.ToggleUI.Pressed:Connect(function()
		gui.Visible = not gui.Visible
	end)

	local gauges = gui.Advanced --use this if you want to add gauge modes later on
	local currentUnit = 1

	local _TCount = _Tune.Turbochargers
	local _SCount = _Tune.Superchargers
	local tboost = 0
	local sboost = 0

	local tachRot = 0
	local speedoRot = 0
	local boostRot = 0

	local redlineLight = 0
	local rpmHistory = {}

	local bold = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
	local boldItalic = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Italic)

	local starting = false
	local startingPressed = false
	local startAnimAlpha = 0 -- do it like this, since when we set it back to the original position, tweens make it jump to the rotation instead of smoothly
	local startAnimStart = tick()
	local startAnimTime = 0
	local startAnimLength = .5
	local startOldAlpha = 0

	-- Value Caching
	local RPMValue = values.RPM
	local GearValue = values.Gear
	local VelocityValue = values.Velocity
	local TCSValue = values.TCS
	local TCSActiveValue = values.TCSActive
	local BoostTurboValue = values.BoostTurbo
	local BoostSuperValue = values.BoostSuper
	local ClutchValue = values.Clutch
	local TransmissionModeValue = values.TransmissionMode
	local ABSValue = values.ABS
	local ABSActiveValue = values.ABSActive
	local ESCValue = values.ESC
	local ESCActiveValue = values.ESCActive
	local CSValue = values.CS
	local CSActiveValue = values.CSActive
	local PBrakeValue = values.PBrake

	-- Object Caching
	local TachNeedle = gauges.Tach.Needle
	local SpeedoNeedle = gauges.Speedo.Needle
	local SpeedText = gauges.Speed
	local UnitText = gauges.Unit
	local GearTextLabel = gauges.Gear
	local TModeTextLabel = gauges.TMode
	local BoostNeedle = gauges.Boost.Needle
	local PSIText = gauges.PSI
	local TCSImage = gauges.TCS
	local TCSAlt = TCSImage.Alt
	local ABSImage = gauges.ABS
	local ABSAlt = ABSImage.Alt
	local ESCImage = gauges.ESC
	local ESCAlt = ESCImage.Alt
	local CSImage = gauges.CS
	local CSAlt = CSImage.Alt
	local PBrakeImage = gauges.PBrake
	local PBrakeAlt = PBrakeImage.Alt
	local RedlineLight = gauges.RedlineLight

	-- Initialize
	car.DriveSeat.HeadsUpDisplay = false

	local redline, peakRPM = 0, 0
	local function updateRedline()
		redline = (_Tune.Electric and not _Tune.Engine) and _Tune.E_Redline or _Tune.Redline
		peakRPM = (_Tune.Electric and not _Tune.Engine) and redline or _Tune.PeakRPM
	end

	updateRedline()

	--Automatic Gauge Scaling
	local function autoScale()
		if autoscaling then
			local Drive={}
			if _Tune.Config == "FWD" or _Tune.Config == "AWD" then
				if car.Wheels:FindFirstChild("FL")~= nil then
					table.insert(Drive,car.Wheels.FL)
				end
				if car.Wheels:FindFirstChild("FR")~= nil then
					table.insert(Drive,car.Wheels.FR)
				end
				if car.Wheels:FindFirstChild("F")~= nil then
					table.insert(Drive,car.Wheels.F)
				end
			end
			if _Tune.Config == "RWD" or _Tune.Config == "AWD" or _Tune.Config == nil then
				if car.Wheels:FindFirstChild("RL")~= nil then
					table.insert(Drive,car.Wheels.RL)
				end
				if car.Wheels:FindFirstChild("RR")~= nil then
					table.insert(Drive,car.Wheels.RR)
				end
				if car.Wheels:FindFirstChild("R")~= nil then
					table.insert(Drive,car.Wheels.R)
				end
			end

			local wDia = 0
			for i,v in pairs(Drive) do
				if v.Size.Y>wDia then wDia = v.Size.Y end
			end
			Drive = nil
			for i,v in pairs(UNITS) do
				v.maxSpeed = math.ceil(v.scaling*(_Tune.SpeedLimit > 0 and _Tune.SpeedLimit/((Units.Length_mm/1000)*3.6) or wDia*math.pi*redline/60/(_Tune.ClutchType == "CVT" and _Tune.CVTMinRatio or _Tune.Ratios[#_Tune.Ratios])/_Tune.FinalDrive/_Tune.FDMult))
				v.spInc = math.max(math.ceil(v.maxSpeed/100)*10,10)
			end
		end
	end

	autoScale()

	-- Tach
	local revScale, revEnd = 0, 0
	local function drawTach()
		revScale = math.ceil(redline/12000) * 250
		revEnd = (math.ceil(redline/1000)*1000)/revScale

		gauges.TachBackground.lns:ClearAllChildren()

		for i = 0, revEnd do
			local newln = gauges.ln:Clone()
			newln.Parent = gauges.TachBackground.lns
			newln.Rotation = -135 + 225*(i/revEnd)
			newln.Num.Text = (i * revScale)/1000
			newln.Num.Rotation = -newln.Rotation
			if i%4 ~= 0 then
				newln.Num:Destroy()
			end
			if (i+1)%2 == 0 then
				newln.Frame.Size = UDim2.new(.005, 0, .02, 0)
			elseif (i+2)%4 == 0 then
				newln.Frame.Size = UDim2.new(.01, 0, .05, 0)
			end
			newln.Visible = true
		end
		local redlineRotation = ((1-peakRPM/(revEnd*revScale)) * 225)
		gauges.TachBackground.Redline.Visible = peakRPM < redline
		gauges.TachBackground.Redline.High.ImageLabel.Rotation = math.clamp(180-redlineRotation, 0, 180)
		gauges.TachBackground.Redline.Low.ImageLabel.Rotation = math.clamp(180-redlineRotation, -45, 0)
		gauges.TachBackground.Redline.High.ImageLabel.Visible = redlineRotation > 0
		gauges.TachBackground.Redline.Low.ImageLabel.Visible = redlineRotation > 180
		gauges.TachBackground.Redline.Alt.Rotation = 180-redlineRotation
	end

	drawTach()

	-- Speedometer
	local function drawLnn(i)
		local v = UNITS[i]
		local lnn = Instance.new("Frame", gauges.SpeedoBackground.lns)
		lnn.BackgroundTransparency = 1
		lnn.BorderSizePixel = 0
		lnn.Size = UDim2.new(1,0,1,0)
		lnn.AnchorPoint = Vector2.new(.5,.5)
		lnn.Position = UDim2.new(.5, 0, .5, 0)
		lnn.Name = v.units

		for i = 0, v.maxSpeed, v.spInc/4 do
			local ln = gauges.ln:Clone()
			ln.Parent = lnn
			ln.Rotation = -135 + 225*(i/v.maxSpeed)
			ln.Num.Text = i
			ln.Num.Size = UDim2.new(.2, 0, .07, 0)
			ln.Num.Position = UDim2.new(.5, 0, .06, 0)
			ln.Num.Rotation = -ln.Rotation
			if i%v.spInc ~= 0 then
				ln.Num:Destroy()
				if i%(v.spInc/2) == 0 then
					ln.Frame.Size = UDim2.new(.01, 0, .05, 0)
				end
			end
			ln.Visible=true
		end
	end
	local function drawSpeedo()
		gauges.SpeedoBackground.lns:ClearAllChildren()
		drawLnn(1, UNITS[1])
	end

	drawSpeedo()

	-- Boost gauge
	local function drawBoost()	
		_TCount = _Tune.Turbochargers
		_SCount = _Tune.Superchargers
		local showBoost = (_TCount ~= 0 or _SCount ~= 0) and _Tune.Engine
		if showBoost and #gauges.BoostBackground.lns:GetChildren() == 0 then
			for i = 0, 12 do
				local newbln = gauges.bln:Clone()
				newbln.Parent = gauges.BoostBackground.lns
				newbln.Rotation = -180 + 270*(i/12)
				newbln.Visible = true
				if i%4 ~= 0 then
					newbln.Frame.Size = UDim2.new(.03, 0, .05, 0)
				end
				newbln.Num.Text = "0"
				newbln.Num.Rotation = -newbln.Rotation
				if i ~= 4 then
					newbln.Num:Destroy()
				end
			end
		end
		gauges.Boost.Visible = showBoost
		gauges.PSI.Visible = showBoost
		gauges.BoostBackground.Visible = showBoost
		gauges.PSIUnit.Visible = showBoost
	end

	drawBoost()

	local function drawLights()
		gauges.TCS.Visible = _Tune.TCSEnabled
		gauges.ABS.Visible = _Tune.ABSEnabled
		gauges.ESC.Visible = _Tune.ESCEnabled and _Tune.TCSEnabled
		gauges.CS.Visible = _Tune.CSEnabled
		gauges.PBrake.Visible = _Tune.PBrakeForce > 0

		gauges.ABS.Position = _Tune.TCSEnabled and UDim2.new(0.179, 0, 0.55, 0) or UDim2.new(0.198, 0, 0.403, 0)
		gauges.CS.Position = _Tune.ESCEnabled and _Tune.TCSEnabled and UDim2.new(0.637, 0, 0.693, 0) or UDim2.new(0.62, 0, 0.55, 0)
		gauges.PBrake.Position = _Tune.ESCEnabled and _Tune.TCSEnabled and UDim2.new(0.62, 0, 0.55, 0) or UDim2.new(0.637, 0, 0.403, 0)
	end

	drawLights()


	-- Warnings
	local function updateTCS()
		if TCSValue.Value or starting then
			if TCSActiveValue.Value or starting then
				TCSImage.ImageColor3 = Color3.new(1,1,1)
				TCSImage.ImageTransparency = 0
			else
				TCSImage.ImageColor3 = Color3.new(0,0,0)
				TCSImage.ImageTransparency = .8
			end
		else
			if _Tune.TCSEnabled then
				TCSImage.ImageColor3 = Color3.new(1,0,0)
				TCSImage.ImageTransparency = 0
			else
				TCSImage.ImageColor3 = Color3.new(0,0,0)
				TCSImage.ImageTransparency = .8
			end
		end
		TCSAlt.TextColor3 = TCSImage.ImageColor3
		TCSAlt.TextTransparency = TCSImage.ImageTransparency
	end

	local function updateABS()
		if ABSValue.Value or starting then
			if ABSActiveValue.Value or starting then
				ABSImage.ImageColor3 = Color3.new(1,1,1)
				ABSImage.ImageTransparency = 0
			else
				ABSImage.ImageColor3 = Color3.new(0,0,0)
				ABSImage.ImageTransparency = .8
			end
		else
			if _Tune.ABSEnabled then
				ABSImage.ImageColor3 = Color3.new(1,0,0)
				ABSImage.ImageTransparency = 0
			else
				ABSImage.ImageColor3 = Color3.new(0,0,0)
				ABSImage.ImageTransparency = .8
			end
		end
		ABSAlt.TextColor3 = ABSImage.ImageColor3
		ABSAlt.TextTransparency = ABSImage.ImageTransparency
	end

	local function updateESC()
		if ESCValue.Value or starting then
			if ESCActiveValue.Value or starting then
				ESCImage.ImageColor3 = Color3.new(1,1,1)
				ESCImage.ImageTransparency = 0
			else
				ESCImage.ImageColor3 = Color3.new(0,0,0)
				ESCImage.ImageTransparency = .8
			end
		else
			if _Tune.ESCEnabled then
				ESCImage.ImageColor3 = Color3.new(1,0,0)
				ESCImage.ImageTransparency = 0
			else
				ESCImage.ImageColor3 = Color3.new(0,0,0)
				ESCImage.ImageTransparency = .8
			end
		end
		ESCAlt.TextColor3 = ESCImage.ImageColor3
		ESCAlt.TextTransparency = ESCImage.ImageTransparency
	end

	local function updateCS()
		if CSValue.Value or starting then
			if CSActiveValue.Value or starting then
				CSImage.ImageColor3 = Color3.new(1,.66,0)
				CSImage.ImageTransparency = 0
			else
				CSImage.ImageColor3 = Color3.new(0,0,0)
				CSImage.ImageTransparency = .8
			end
		else
			if _Tune.CSEnabled then
				CSImage.ImageColor3 = Color3.new(1,0,0)
				CSImage.ImageTransparency = 0
			else
				CSImage.ImageColor3 = Color3.new(0,0,0)
				CSImage.ImageTransparency = .8
			end
		end
		CSAlt.TextColor3 = CSImage.ImageColor3
		CSAlt.TextTransparency = CSImage.ImageTransparency
	end

	local function updatePBrake()
		if PBrakeValue.Value or starting then
			PBrakeImage.ImageColor3 = Color3.new(1,1,1)
			PBrakeImage.ImageTransparency = 0
		else
			PBrakeImage.ImageColor3 = Color3.new(0,0,0)
			PBrakeImage.ImageTransparency = .8
		end
		PBrakeAlt.TextColor3 = PBrakeImage.ImageColor3
		PBrakeAlt.TextTransparency = PBrakeImage.ImageTransparency
	end

	local function updateAllWarnings()
		updateTCS()
		updateABS()
		updateESC()
		updateCS()
		updatePBrake()
	end

	car["A-Chassis Tune"].AttributeChanged:Connect(function()
		task.wait()

		updateRedline()
		autoScale()
		drawTach()
		drawSpeedo()
		drawBoost()
		drawLights()
		updateAllWarnings()
	end)

	--Unit switcher
	SpeedText.MouseButton1Click:Connect(function()
		currentUnit += 1
		if currentUnit > #UNITS then
			currentUnit = 1
		end
		for _, v in next, gauges.SpeedoBackground.lns:GetChildren() do
			if v:IsA("Frame") then
				v.Visible = false
			end
		end
		local lnn = gauges.SpeedoBackground.lns:FindFirstChild(UNITS[currentUnit].units)
		if not lnn then
			drawLnn(currentUnit)
		else
			lnn.Visible = true
		end
	end)

	--Auto Clutch Toggle
	GearTextLabel.MouseButton1Click:Connect(function()
		values.AutoClutch.Value = not values.AutoClutch.Value
		if values.AutoClutch.Value then
			GearTextLabel.FontFace = bold
		else
			GearTextLabel.FontFace = boldItalic
		end
	end)


	-- Button toggles
	local function toggleInput(inputName)
		context[inputName].Scriptable:Fire(true)
		task.wait()
		context[inputName].Scriptable:Fire(false)
	end

	gauges.ABS.Button.MouseButton1Click:Connect(function()
		toggleInput("ToggleABS")
	end)

	gauges.CS.Button.MouseButton1Click:Connect(function()
		toggleInput("ToggleCS")
	end)

	gauges.ESC.Button.MouseButton1Click:Connect(function()
		toggleInput("ToggleTCS")
	end)

	gauges.TCS.Button.MouseButton1Click:Connect(function()
		toggleInput("ToggleTCS")
	end)

	gauges.PBrake.Button.MouseButton1Down:Connect(function()
		context.PBrake.Scriptable:Fire(true)
	end)

	gauges.PBrake.Button.MouseButton1Up:Connect(function()
		context.PBrake.Scriptable:Fire(false)
	end)

	TModeTextLabel.Button.MouseButton1Click:Connect(function()
		toggleInput("ToggleShiftMode")
	end)


	-- Events
	TransmissionModeValue.Changed:Connect(function(tmodetext)
		if tmodetext == "Auto" then tmodetext = "A/T"
		elseif tmodetext == "Semi" then tmodetext = "S/T"
		elseif tmodetext == "Manual" then tmodetext = "M/T"
		end
		TModeTextLabel.Text = tmodetext
	end)

	GearValue.Changed:Connect(function(gearText)
		if gearText == -2 then gearText = "P"
		elseif gearText == -1 then gearText = "R"
		elseif gearText == 0 then gearText = "N"
		elseif gearText == 1 and _Tune.ClutchType == "CVT" then gearText = "D"
		end
		GearTextLabel.Text = gearText
	end)

	ClutchValue.Changed:Connect(function(value)
		GearTextLabel.TextTransparency = (value > .99 and starting == false) and .8 or 0
	end)

	TCSValue.Changed:Connect(updateTCS)
	TCSActiveValue.Changed:Connect(updateTCS)

	ABSValue.Changed:Connect(updateABS)
	ABSActiveValue.Changed:Connect(updateABS)

	ESCValue.Changed:Connect(updateESC)
	ESCActiveValue.Changed:Connect(updateESC)

	CSValue.Changed:Connect(updateCS)
	CSActiveValue.Changed:Connect(updateCS)

	PBrakeValue.Changed:Connect(updatePBrake)

	-- Startup Sweep
	if StartupAnimation then
		local startupInfo = TweenInfo.new(.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false, 0)
		interface.IsOn.Starting.Changed:Connect(function()
			if interface.IsOn.Starting.Value then
				starting = true
				startingPressed = true
				startAnimStart = tick()
			else
				startingPressed = false
				startAnimStart = tick()
				startOldAlpha = startAnimAlpha
			end
			updateAllWarnings()
		end)
	end

	local function AltImageHandlerLoop()
		local step = 0
		while task.wait() do
			gauges.TachBackground.Redline.Alt.Visible = not gauges.TachBackground.Redline.High.ImageLabel.IsLoaded
			TachNeedle.Alt.Visible = not TachNeedle.ImageLabel.IsLoaded
			SpeedoNeedle.Alt.Visible = not SpeedoNeedle.ImageLabel.IsLoaded
			BoostNeedle.Alt.Visible = not BoostNeedle.ImageLabel.IsLoaded
			TCSAlt.Visible = not TCSImage.IsLoaded
			ABSAlt.Visible = not ABSImage.IsLoaded
			ESCAlt.Visible = not ESCImage.IsLoaded
			CSAlt.Visible = not CSImage.IsLoaded
			PBrakeAlt.Visible = not PBrakeImage.IsLoaded
			if gauges.TachBackground.Redline.High.ImageLabel.IsLoaded and TachNeedle.ImageLabel.IsLoaded and BoostNeedle.ImageLabel.IsLoaded and TCSImage.IsLoaded and ABSImage.IsLoaded and ESCImage.IsLoaded and CSImage.IsLoaded and PBrakeImage.IsLoaded then
				return -- return after all the images are loaded
			end
			step += 1 -- Run this loop at full speed for 1 second, then run it at 2 Hz for 5 seconds until stopping
			if step > 60 then
				task.wait(0.5)
			end
			if step > 90 then
				return
			end
		end
	end
	task.spawn(AltImageHandlerLoop)

	-- Runtime loop
	local redlineIndicatorTick = tick()
	local last = tick()

	local rpms = {}
	
	local fps = 1/60
	local accumulator = fps/2
	local function RuntimeLoop(dt)
		if not gui.Visible then return end

		accumulator += dt
		if accumulator < fps then return end
		accumulator %= fps
		
		--Starting animation values
		if StartupAnimation then
			startAnimTime = math.clamp((tick()-startAnimStart)/startAnimLength, 0, 1)
			local startAnimEquation = (math.sin(math.pi * (startAnimTime - 0.5)) + 1)/2
			if startingPressed then
				startAnimAlpha = startAnimEquation
			else
				startAnimAlpha = (1-(startAnimEquation))*startOldAlpha
				if startAnimTime == 1 then
					if starting then
						starting = false
						updateAllWarnings()
					end
				end
			end
		end

		-- RPM anti-jitter
		table.insert(rpms, RPMValue.Value)
		if #rpms > 4 then
			table.remove(rpms, 1)
		end
		local rpm = 0
		for _, v in rpms do
			rpm += v
		end
		rpm /= #rpms

		--RPM
		tachRot = 225 * (rpm/(revEnd*revScale))
		TachNeedle.Rotation = math.max(tachRot + (225-tachRot) * startAnimAlpha, 0)

		--Speed
		speedoRot = 225 * ((VelocityValue.Value.Magnitude*UNITS[currentUnit].scaling)/UNITS[currentUnit].maxSpeed)
		SpeedoNeedle.Rotation = math.max(speedoRot + (225-speedoRot) * startAnimAlpha, 0)
		SpeedText.Text = math.round(VelocityValue.Value.Magnitude*UNITS[currentUnit].scaling)
		UnitText.Text = UNITS[currentUnit].units

		--Boost
		local _T = 0
		local _S = 0
		if _TCount~=0 then _T = _Tune.T_Boost*_TCount end
		if _SCount~=0 then _S = _Tune.S_Boost*_SCount end
		tboost = (BoostTurboValue.Value*1.2)-(_T/5)
		sboost = BoostSuperValue.Value
		boostRot = math.clamp(90 + 180*math.min(1,(tboost+sboost)/(_T+_S)), 0, 270)
		BoostNeedle.Rotation = boostRot + (270-boostRot) * startAnimAlpha
		PSIText.Text = string.format("%.1f", tboost+sboost)

		-- MISC
		if tick()-redlineIndicatorTick > 1/60 then
			redlineIndicatorTick = tick()
			RedlineLight.BackgroundColor3 = Color3.new(.15, .15, .15)
			if rpm > peakRPM then
				redlineLight += 1
				if redlineLight <= 5 then
					RedlineLight.BackgroundColor3 = Color3.new(1, 0, 0)
				end
				if redlineLight == 10 then
					redlineLight = 0
				end
			end
		end
		if starting then
			RedlineLight.BackgroundColor3 = Color3.new(1, 0, 0)
		end
	end
	RunService.Heartbeat:Connect(RuntimeLoop)
end

return Gauges
