-- @ScriptType: ModuleScript
local BikeAnimationsServer = {}

function BikeAnimationsServer:Init(interface: ScreenGui)
	local bike = interface.Bike.Value
	local animationsModel = bike.Misc.Animations
	
	local Welder = require(script.Parent.Parent.Parent.ServerRuntime.Welder)
	
	local savedScale = {} :: {[string]: number}
	local IKControls = {} :: {IKControl}
	
	-- Weld animation parts
	Welder:MakeWeld(animationsModel.HandleBarLeft, bike.Wheels.F.SteerFixedAnchor)
	Welder:MakeWeld(animationsModel.HandleBarRight, bike.Wheels.F.SteerFixedAnchor)
	Welder:MakeWeld(animationsModel.LowerTorso, bike.DriveSeat)
	Welder:MakeWeld(animationsModel.HeadAccel, bike.DriveSeat)
	Welder:MakeWeld(animationsModel.HeadDecel, bike.DriveSeat)
	Welder:MakeWeld(animationsModel.RightLeg, bike.DriveSeat)
	Welder:MakeWeld(animationsModel.LeftLeg, bike.DriveSeat)
	
	bike.DriveSeat.ChildAdded:Connect(function(child: Weld)
		if not child:IsA("Weld") and child.Name ~= "SeatWeld" then return end
		
		-- Set humanoid scale
		local character = child.Part1.Parent
		if not character then return end
		
		local humanoid = character:FindFirstChild("Humanoid")
		if not humanoid then return end
		
		for _, v: NumberValue in humanoid:GetChildren() do
			if not v:IsA("NumberValue") or string.find(v.Name, "Scale") == nil then continue end
			savedScale[v.Name] = v.Value
		end
		
		humanoid.BodyDepthScale.Value = .75
		humanoid.BodyHeightScale.Value = .9
		humanoid.BodyProportionScale.Value = 1
		humanoid.BodyTypeScale.Value = 1
		humanoid.BodyWidthScale.Value = .75

		-- Set lower torso anchor
		child.C0 = bike.DriveSeat.CFrame:ToObjectSpace(animationsModel.LowerTorso.CFrame * CFrame.new(0, -.5, 0)) * CFrame.fromEulerAnglesXYZ(-math.pi/2,0,0)
		
		-- Add arm IK controls
		for i = 1, 2 do
			local side = i == 1 and "Left" or "Right"
			local armIKControl = Instance.new("IKControl")
			armIKControl.Name = side.."HandIKControl"
			armIKControl.Type = Enum.IKControlType.Transform
			armIKControl.EndEffector = character:FindFirstChild(side.."Hand")
			armIKControl.Target = animationsModel["HandleBar"..side]
			armIKControl.ChainRoot = character:FindFirstChild(side.."UpperArm")
			armIKControl.Parent = humanoid
			
			armIKControl.Priority = 10
			
			table.insert(IKControls, armIKControl)
		end
		
		-- Head IK Controls
		for i = 1, 2 do
			local mode = i == 1 and "Accel" or "Decel"
			local headIKControl = Instance.new("IKControl")
			headIKControl.Name = "Head"..mode.."IKControl"
			headIKControl.Type = Enum.IKControlType.Transform
			headIKControl.EndEffector = character.Head
			headIKControl.Target = animationsModel["Head"..mode]
			headIKControl.ChainRoot = character:FindFirstChild("UpperTorso")
			headIKControl.Parent = humanoid
			
			headIKControl.Priority = 0
			
			if i == 1 then
				headIKControl.Weight = 0
			end

			table.insert(IKControls, headIKControl)
		end
		
		-- Leg
		for i = 1, 2 do
			local side = i == 1 and "Left" or "Right"
			local armIKControl = Instance.new("IKControl")
			armIKControl.Name = side.."FootIKControl"
			armIKControl.Type = Enum.IKControlType.Transform
			armIKControl.EndEffector = character:FindFirstChild(side.."Foot")
			armIKControl.Target = animationsModel[side.."Leg"]
			armIKControl.ChainRoot = character:FindFirstChild(side.."UpperLeg")
			armIKControl.Parent = humanoid

			armIKControl.Priority = 10

			table.insert(IKControls, armIKControl)
		end
	end)
	
	bike.DriveSeat.ChildRemoved:Connect(function(child: Weld)
		if not child:IsA("Weld") and child.Name ~= "SeatWeld" then return end
		
		-- Set humanoid scale
		local humanoid = child.Part1.Parent:FindFirstChild("Humanoid") :: Humanoid
		if not humanoid then return end
		for name, value in savedScale do
			local v = humanoid:FindFirstChild(name) :: NumberValue
			if not v then continue end
			v.Value = value
		end
		table.clear(savedScale)
		
		-- Remove IK Controls
		for _, v in IKControls do
			v:Destroy()
		end
		table.clear(IKControls)
		
	end)
end

return BikeAnimationsServer
