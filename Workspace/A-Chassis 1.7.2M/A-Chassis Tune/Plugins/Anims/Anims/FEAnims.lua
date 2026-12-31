-- @ScriptType: Script
-- @RunContext: 0
wait(1)

local bike = script.Parent.Parent
local F = {}

bike.Misc.Anims.R15.RightArm.UpperArm.Parts.RightUpperArm.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.RightArm.LowerArm.Parts.RightLowerArm.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.RightArm.Hand.Parts.RightHand.Parent = bike.Misc.Anims.R15

bike.Misc.Anims.R15.RightLeg.UpperLeg.Parts.RightUpperLeg.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.RightLeg.LowerLeg.Parts.RightLowerLeg.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.RightLeg.Foot.Parts.RightFoot.Parent = bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftArm.UpperArm.Parts.LeftUpperArm.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.LeftArm.LowerArm.Parts.LeftLowerArm.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.LeftArm.Hand.Parts.LeftHand.Parent = bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftLeg.UpperLeg.Parts.LeftUpperLeg.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.LeftLeg.LowerLeg.Parts.LeftLowerLeg.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.LeftLeg.Foot.Parts.LeftFoot.Parent = bike.Misc.Anims.R15

bike.Misc.Anims.R15.Torso.LowerTorso.Parts.LowerTorso.Parent = bike.Misc.Anims.R15
bike.Misc.Anims.R15.Torso.UpperTorso.Parts.UpperTorso.Parent = bike.Misc.Anims.R15

bike.Misc.Anims.R15.Torso.Head.Parts.NewHead.Parent = bike.Misc.Anims.R15

F.CreatePlayer = function(C)

	if C.Humanoid.RigType == Enum.HumanoidRigType.R6 then

		C.Torso.Transparency = 1	
		C.Head.Transparency = 1	
		C["Right Arm"].Transparency = 1
		C["Left Arm"].Transparency = 1
		C["Right Leg"].Transparency = 1
		C["Left Leg"].Transparency = 1

		if C.Torso:FindFirstChild("Neck")~=nil then
			for i,v in pairs(bike.Misc.Anims.R6:GetChildren()) do
				if v:FindFirstChild("Parts") then
					if not v.Parts:FindFirstChild("Humanoid") then
						local hum = Instance.new("Humanoid")
						hum.AutoJumpEnabled = false
						hum.AutoRotate = false
						hum.Sit = true
						hum.Parent = v.Parts
					end
				end

				bike.Misc.Anims.R6.Head.Parts.NewHead.Transparency = 0
				bike.Misc.Anims.R6.Torso.Parts.Torso.Transparency = 0
				bike.Misc.Anims.R6.RightArm.Parts["Right Arm"].Transparency = 0
				bike.Misc.Anims.R6.LeftArm.Parts["Left Arm"].Transparency = 0
				bike.Misc.Anims.R6.RightLeg.Parts["Right Leg"].Transparency = 0
				bike.Misc.Anims.R6.LeftLeg.Parts["Left Leg"].Transparency = 0
			end

			for i,v in pairs(C:GetChildren()) do
				if v.Name == "Head" then
					if v:FindFirstChild("Mesh") then
						v.Mesh.Parent=bike.Misc.Anims.R6.Head.Parts.NewHead
					end
					if v:FindFirstChild("face") then
						v.face.Parent=bike.Misc.Anims.R6.Head.Parts.NewHead
					end
				end

				if v:IsA("Shirt") then
					v:Clone().Parent=bike.Misc.Anims.R6.Torso.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.RightArm.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.LeftArm.Parts
				end

				if v:IsA("Pants") then
					v:Clone().Parent=bike.Misc.Anims.R6.RightLeg.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.LeftLeg.Parts
				end

				if v:IsA("BodyColors") then
					v:Clone().Parent=bike.Misc.Anims.R6.Torso.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.RightArm.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.LeftArm.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.RightLeg.Parts
					v:Clone().Parent=bike.Misc.Anims.R6.LeftLeg.Parts
					bike.Misc.Anims.R6.Head.Parts.NewHead.Color = v.HeadColor3
				end

				if v:IsA("Accessory") then		
					local Accessory = v.Handle:FindFirstChild("AccessoryWeld")
					if Accessory ~= nil and Accessory.Part1.Name == "Head" then
						Accessory.Part1 = bike.Misc.Anims.R6.Head.Parts.NewHead
					elseif Accessory ~= nil and Accessory.Part1.Name == "Torso" then
						Accessory.Part1 = bike.Misc.Anims.R6.Torso.Parts.Torso
					end
				end
			end
		end
	else

		C.RightUpperArm.Transparency = 1
		C.RightLowerArm.Transparency = 1
		C.RightHand.Transparency = 1

		C.RightUpperLeg.Transparency = 1
		C.RightLowerLeg.Transparency = 1
		C.RightFoot.Transparency = 1

		C.LeftUpperArm.Transparency = 1
		C.LeftLowerArm.Transparency = 1
		C.LeftHand.Transparency = 1

		C.LeftUpperLeg.Transparency = 1
		C.LeftLowerLeg.Transparency = 1
		C.LeftFoot.Transparency = 1	

		C.LowerTorso.Transparency = 1
		C.UpperTorso.Transparency = 1

		C.Head.Transparency = 1

		if C.Head:FindFirstChild("Neck")~=nil then
			for i,v in pairs(bike.Misc.Anims.R15:GetChildren()) do

			--[[function humanoid(model)
			local children = model:GetChildren()
  			for i = 1, #children do
   				local child = children[i]
   				if child:IsA("Model") then
					if child.Name == "Parts" then
						if not child:FindFirstChild("Humanoid") then
							local hum = Instance.new("Humanoid")
							hum.RigType = Enum.HumanoidRigType.R15
							hum.AutoJumpEnabled = false
							hum.AutoRotate = false
							hum.Sit = true
							hum.Parent = child
						end
					else
    					humanoid(child)
					end
    			end
  			end
		end
		
		humanoid(bike.Misc.Anims.R15)]]

				if not bike.Misc.Anims.R15:FindFirstChild("Humanoid") then
					local hum = Instance.new("Humanoid")
					hum.RigType = Enum.HumanoidRigType.R15
					hum.AutoJumpEnabled = false
					hum.AutoRotate = false
					hum.Sit = true
					hum.Parent =  bike.Misc.Anims.R15
				end

				bike.Misc.Anims.R15.RightUpperArm.Transparency = 0
				bike.Misc.Anims.R15.RightLowerArm.Transparency = 0
				bike.Misc.Anims.R15.RightHand.Transparency = 0

				bike.Misc.Anims.R15.RightUpperLeg.Transparency = 0
				bike.Misc.Anims.R15.RightLowerLeg.Transparency = 0
				bike.Misc.Anims.R15.RightFoot.Transparency = 0

				bike.Misc.Anims.R15.LeftUpperArm.Transparency = 0
				bike.Misc.Anims.R15.LeftLowerArm.Transparency = 0
				bike.Misc.Anims.R15.LeftHand.Transparency = 0

				bike.Misc.Anims.R15.LeftUpperLeg.Transparency = 0
				bike.Misc.Anims.R15.LeftLowerLeg.Transparency = 0
				bike.Misc.Anims.R15.LeftFoot.Transparency = 0

				bike.Misc.Anims.R15.LowerTorso.Transparency = 0
				bike.Misc.Anims.R15.UpperTorso.Transparency = 0

				bike.Misc.Anims.R15.NewHead.Transparency = 0
			end

			for i,v in pairs(C:GetChildren()) do
				if v.Name == "Head" then
					if v:FindFirstChild("Mesh") then
						v.Mesh.Parent=bike.Misc.Anims.R15.NewHead
					end
					if v:FindFirstChild("face") then
						v.face.Parent=bike.Misc.Anims.R15.NewHead
					end
				end

				if v:IsA("Shirt") then
				--[[v:Clone().Parent=bike.Misc.Anims.R15.Torso.UpperTorso.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.Torso.LowerTorso.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightArm.LowerArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightArm.UpperArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightArm.Hand.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftArm.LowerArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftArm.UpperArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftArm.Hand.Parts]]
					v:Clone().Parent=bike.Misc.Anims.R15
				end

				if v:IsA("Pants") then
				--[[v:Clone().Parent=bike.Misc.Anims.R15.RightLeg.UpperLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightLeg.LowerLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightLeg.Foot.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftLeg.UpperLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftLeg.LowerLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftLeg.Foot.Parts]]
					v:Clone().Parent=bike.Misc.Anims.R15
				end

				if v:IsA("BodyColors") then
				--[[v:Clone().Parent=bike.Misc.Anims.R15.Torso.UpperTorso.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.Torso.LowerTorso.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightArm.LowerArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightArm.UpperArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightArm.Hand.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftArm.LowerArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftArm.UpperArm.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftArm.Hand.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightLeg.UpperLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightLeg.LowerLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.RightLeg.Foot.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftLeg.UpperLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftLeg.LowerLeg.Parts
				v:Clone().Parent=bike.Misc.Anims.R15.LeftLeg.Foot.Parts]]
					v:Clone().Parent=bike.Misc.Anims.R15
					bike.Misc.Anims.R15.NewHead.Color = v.HeadColor3
				end

				if v:IsA("Accessory") then		
					local Accessory = v.Handle:FindFirstChild("AccessoryWeld")
					if Accessory ~= nil and Accessory.Part1.Name == "Head" then
						Accessory.Part1 = bike.Misc.Anims.R15.NewHead
					elseif Accessory ~= nil and Accessory.Part1.Name == "UpperTorso" then
						Accessory.Part1 = bike.Misc.Anims.R15.UpperTorso
					elseif Accessory ~= nil and Accessory.Part1.Name == "LowerTorso" then
						Accessory.Part1 = bike.Misc.Anims.R15.LowerTorso
					end
				end
			end
		end

	end
end

F.RemovePlayer = function(C,child)

	if C.Humanoid.RigType == Enum.HumanoidRigType.R6 then

		if child.Name=="SeatWeld" then
			C.Torso.Transparency = 0	
			C.Head.Transparency = 0	
			C["Right Arm"].Transparency = 0
			C["Left Arm"].Transparency = 0
			C["Right Leg"].Transparency = 0
			C["Left Leg"].Transparency = 0

			bike.Misc.Anims.R6.Head.Parts.NewHead.Transparency = 1
			bike.Misc.Anims.R6.Torso.Parts.Torso.Transparency = 1
			bike.Misc.Anims.R6.RightArm.Parts["Right Arm"].Transparency = 1
			bike.Misc.Anims.R6.LeftArm.Parts["Left Arm"].Transparency = 1
			bike.Misc.Anims.R6.RightLeg.Parts["Right Leg"].Transparency = 1
			bike.Misc.Anims.R6.LeftLeg.Parts["Left Leg"].Transparency = 1

			for i,v in pairs(bike.Misc.Anims.R6.Torso.Parts:GetChildren()) do
				if not v:IsA("BasePart") then
					v:Destroy()
				end
			end

			for i,v in pairs(bike.Misc.Anims.R6.RightArm.Parts:GetChildren()) do
				if not v:IsA("BasePart") then
					v:Destroy()
				end
			end

			for i,v in pairs(bike.Misc.Anims.R6.LeftArm.Parts:GetChildren()) do
				if not v:IsA("BasePart") then
					v:Destroy()
				end
			end

			for i,v in pairs(bike.Misc.Anims.R6.RightLeg.Parts:GetChildren()) do
				if not v:IsA("BasePart") then
					v:Destroy()
				end
			end

			for i,v in pairs(bike.Misc.Anims.R6.LeftLeg.Parts:GetChildren()) do
				if not v:IsA("BasePart") then
					v:Destroy()
				end
			end

			if bike.Misc.Anims.R6.Head.Parts.NewHead:FindFirstChild("Mesh") then
				bike.Misc.Anims.R6.Head.Parts.NewHead.Mesh.Parent = C.Head
			end

			if bike.Misc.Anims.R6.Head.Parts.NewHead:FindFirstChild("face") then
				bike.Misc.Anims.R6.Head.Parts.NewHead.face.Parent = C.Head
			end

			for i,v in pairs(C:GetChildren()) do
				if v:IsA("Accessory") then		
					local Accessory = v.Handle:FindFirstChild("AccessoryWeld")
					if Accessory ~= nil and Accessory.Part1.Name == "NewHead" then
						Accessory.Part1 = C.Head
					elseif Accessory ~= nil and Accessory.Part1.Name == "Torso" then
						Accessory.Part1 = C.Torso
					end
				end
			end	
		end
	else

		C.RightUpperArm.Transparency = 0
		C.RightLowerArm.Transparency = 0
		C.RightHand.Transparency = 0

		C.RightUpperLeg.Transparency = 0
		C.RightLowerLeg.Transparency = 0
		C.RightFoot.Transparency = 0

		C.LeftUpperArm.Transparency = 0
		C.LeftLowerArm.Transparency = 0
		C.LeftHand.Transparency = 0

		C.LeftUpperLeg.Transparency = 0
		C.LeftLowerLeg.Transparency = 0
		C.LeftFoot.Transparency = 0

		C.LowerTorso.Transparency = 0
		C.UpperTorso.Transparency = 0

		C.Head.Transparency = 0

		if C.Head:FindFirstChild("Neck")~=nil then
			for i,v in pairs(bike.Misc.Anims.R15:GetChildren()) do

		--[[for i,v in pairs(bike.Misc.Anims.R15.LeftLeg.UpperLeg.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.LeftLeg.LowerLeg.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.LeftLeg.Foot.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.RightLeg.UpperLeg.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.RightLeg.LowerLeg.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.RightLeg.Foot.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.LeftArm.UpperArm.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.LeftArm.LowerArm.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.LeftArm.Hand.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.RightArm.UpperArm.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.RightArm.LowerArm.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.RightArm.Hand.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.Torso.UpperTorso.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end
		
		for i,v in pairs(bike.Misc.Anims.R15.Torso.LowerTorso.Parts:GetChildren()) do
			if not v:IsA("BasePart") then
				v:Destroy()
			end
		end]]

				for i,v in pairs(bike.Misc.Anims.R15.NewHead:GetChildren()) do
					if v.Name == "face" or v.Name == "Mesh" then
						v.Parent = C.Head
					else
						v:Destroy()
					end
				end

				for i,v in pairs(bike.Misc.Anims.R15:GetChildren()) do
					if (not v:IsA("BasePart")) and (not v:IsA("Model")) then
						v:Destroy()
					end
				end



				bike.Misc.Anims.R15.RightUpperArm.Transparency = 1
				bike.Misc.Anims.R15.RightLowerArm.Transparency = 1
				bike.Misc.Anims.R15.RightHand.Transparency = 1

				bike.Misc.Anims.R15.RightUpperLeg.Transparency = 1
				bike.Misc.Anims.R15.RightLowerLeg.Transparency = 1
				bike.Misc.Anims.R15.RightFoot.Transparency = 1

				bike.Misc.Anims.R15.LeftUpperArm.Transparency = 1
				bike.Misc.Anims.R15.LeftLowerArm.Transparency = 1
				bike.Misc.Anims.R15.LeftHand.Transparency = 1

				bike.Misc.Anims.R15.LeftUpperLeg.Transparency = 1
				bike.Misc.Anims.R15.LeftLowerLeg.Transparency = 1
				bike.Misc.Anims.R15.LeftFoot.Transparency = 1

				bike.Misc.Anims.R15.LowerTorso.Transparency = 1
				bike.Misc.Anims.R15.UpperTorso.Transparency = 1

				bike.Misc.Anims.R15.NewHead.Transparency = 1

				for i,v in pairs(C:GetChildren()) do
					if v:IsA("Accessory") then		
						local Accessory = v.Handle:FindFirstChild("AccessoryWeld")
						if Accessory ~= nil and Accessory.Part1.Name == "NewHead" then
							Accessory.Part1 = C.Head
						elseif Accessory ~= nil and Accessory.Part1.Name == "UpperTorso" then
							Accessory.Part1 = C.UpperTorso
						elseif Accessory ~= nil and Accessory.Part1.Name == "LowerTorso" then
							Accessory.Part1 = C.LowerTorso
						end
					end
				end	

			end
		end

	end
end

script.Parent.OnServerEvent:connect(function(pl,Fnc,...)
	F[Fnc](...)
end)