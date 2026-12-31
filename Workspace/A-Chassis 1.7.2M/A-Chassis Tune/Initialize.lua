-- @ScriptType: Script
-- @RunContext: 0
--[[	
		             _____ _                   _     
	     /\         / ____| |                 (_)    
	    /  \ ______| |    | |__   __ _ ___ ___ _ ___ 
	   / /\ \______| |    | '_ \ / _` / __/ __| / __|
	  / ____ \     | |____| | | | (_| \__ \__ \ \__ \
	 /_/    \_\     \_____|_| |_|\__,_|___/___/_|___/
	 Version 1.7
--]]
--hello!
--[[START]]
local Players = game:GetService("Players")
script.Parent.Parent.DriveSeat.Disabled = true -- Prevents entering the bike before initialization

local _BuildVersion = require(script.Parent.README)

--[[Weld functions]]
local function MakeWeldConstraint(x, y)
	local W = Instance.new("WeldConstraint")
	W.Name = "Weld"
	W.Part0 = x
	W.Part1 = y
	W.Parent = x
	return W
end

local function MakeWeld(x, y, type, s) 
	if type==nil then type="Weld" end
	if type == "Weld" then
		return MakeWeldConstraint(x, y)
	end
	local W=Instance.new(type) 
	W.Part0=x W.Part1=y 
	W.C0=x.CFrame:inverse()*x.CFrame 
	W.C1=y.CFrame:inverse()*x.CFrame 
	W.Parent = x
	if type=="Motor" and s~=nil then 
		W.MaxVelocity=s 
	end 
	return W	
end

local function ModelWeld(a, b) 
	if a:IsA("BasePart") then 
		MakeWeld(b, a) 
	end 
	for _, v in a:GetDescendants() do
		if v:IsA("BasePart") then
			MakeWeld(v, b)
		end
	end
end

local function Unanchor(a) 
	if a:IsA("BasePart") then a.Anchored=false end 
	for i, v in (a:GetDescendants()) do 
		if v:IsA("BasePart") then
			v.Anchored = false 
		end
	end 
end

--[[Initialize]]
local bike = script.Parent.Parent
local seat = bike.DriveSeat

local Wheels = {}
local Drive = Wheels
local _Tune = require(script.Parent)
local Units = require(bike["A-Chassis Tune"].README.Units)

local shutdownEvent = Instance.new("UnreliableRemoteEvent", script.Parent)
shutdownEvent.Name = "Shutdown"

for _, v in bike.Wheels:GetChildren() do
	if (v.Name == "F" or v.Name ==  "R") and v:IsA("BasePart") then
		table.insert(Wheels, v)
	end
end

task.wait(_Tune.LoadDelay)

--Remove Existing Mass
for i, descendant in bike:GetDescendants() do
	if descendant:IsA("BasePart") then
		descendant.Massless = true
	end
end

--Bike Tire Curve
local function GetTireCurve(c, x) 
	return (((-math.abs(x^(c*2.4)))/2.4)+((-math.abs(x^2.4))/2.4))*(7/6)
end

--PGS/Legacy
local fDistX=_Tune.FWsBoneLen*math.cos(math.rad(_Tune.FWsBoneAngle))
local fDistY=_Tune.FWsBoneLen*math.sin(math.rad(_Tune.FWsBoneAngle))
local rDistX=_Tune.RWsBoneLen*math.cos(math.rad(_Tune.RWsBoneAngle))
local rDistY=_Tune.RWsBoneLen*math.sin(math.rad(_Tune.RWsBoneAngle))

local fSLX=_Tune.FSusLength*math.cos(math.rad(_Tune.FSusAngle))
local fSLY=_Tune.FSusLength*math.sin(math.rad(_Tune.FSusAngle))
local rSLX=_Tune.RSusLength*math.cos(math.rad(_Tune.RSusAngle))
local rSLY=_Tune.RSusLength*math.sin(math.rad(_Tune.RSusAngle))

for _, v in Drive do
	-- Remove non-parts
	if not v:IsA("BasePart") then 
		table.remove(Drive, table.find(Drive, v))
		continue
	end
	
	--Apply Wheel Density
	local cpp = v.CurrentPhysicalProperties
	local wdensity = 0
	if string.find(v.Name, "F") then
		wdensity = (_Tune.FWheelWeight*Units.Mass_kg)/(math.pi*(v.Size.Y/2)^2*(v.Size.X))
	else
		wdensity = (_Tune.RWheelWeight*Units.Mass_kg)/(math.pi*(v.Size.Y/2)^2*(v.Size.X))
	end
	v.CustomPhysicalProperties = PhysicalProperties.new(
		wdensity, 
		cpp.Friction, 
		cpp.Elasticity, 
		cpp.FrictionWeight, 
		cpp.ElasticityWeight
	)
	v.Massless = false

	--Save wheel part positions
	local WParts = {}
	for _, a in v.Parts:GetDescendants() do
		if not a:IsA("BasePart") then continue end
		table.insert(WParts, {a, v.CFrame:ToObjectSpace(a.CFrame)})
	end
	for _, a in v.WheelFixed:GetDescendants() do
		if not a:IsA("BasePart") then continue end
		table.insert(WParts, {a, v.CFrame:ToObjectSpace(a.CFrame)})
	end

	--Align Wheels
	if v.Name=="F" then
		v.CFrame = v.CFrame*CFrame.Angles(math.rad(_Tune.FCaster), 0, 0)
	elseif v.Name=="R" then
		v.CFrame = v.CFrame*CFrame.Angles(math.rad(_Tune.RCaster), 0, 0)
	end

	for _, a in WParts do
		a[1].CFrame = v.CFrame*a[2]
	end

	--[[Chassis Assembly]]
	--Create Steering Axle
	local arm = Instance.new("Part")
	arm.Name = "Arm"
	arm.Anchored = true
	arm.CanCollide = false
	arm.Size = Vector3.new(_Tune.AxleSize, _Tune.AxleSize, _Tune.AxleSize)
	arm.CFrame = v.CFrame
	arm.CustomPhysicalProperties = PhysicalProperties.new(math.clamp(_Tune.AxleDensity, 0.01, 100), 0, 0, 100, 100)
	arm.TopSurface = Enum.SurfaceType.Smooth
	arm.BottomSurface = Enum.SurfaceType.Smooth
	arm.Transparency = 1
	arm.Parent = v

	--Create Wheel Spindle
	local base=arm:Clone()
	base.Name="Base"
	base.CFrame=arm.CFrame*CFrame.new(0,_Tune.AxleSize,0)
	base.Parent=v
	
	local SteerOuter = (_Tune.LockToLock*180)/_Tune.SteerRatio
	local SteerInner = math.min(SteerOuter-(SteerOuter*(1-_Tune.Ackerman)),SteerOuter*1.2)

	local axle=arm:Clone()
	axle.Name="Axle"
	axle.CFrame=v.CFrame
	--axle.CFrame = v.CFrame*CFrame.new(v.Size.X/2+_Tune.AxleSize/2, 0, 0)
	axle.Parent=v
	
	--Create steering anchor
	local systemHub = base:Clone()
	systemHub.Name = "SystemHub"
	systemHub.Parent = v
	
	--Create Powered Axle (LuaInt)
	local axlep=arm:Clone()
	axlep.Name='AxleP'
	axlep.CFrame=v.CFrame
	axlep.Parent=v
	MakeWeld(axlep,axle)

	--Create Suspension
	if _Tune.SuspensionEnabled==true then
		local SuspensionGeometry=v:FindFirstChild("SuspensionGeometry")
		if SuspensionGeometry then
			for _, a in SuspensionGeometry:GetDescendants() do
				if a.Name == "Weld" then
					if a:IsA("BasePart") then
						MakeWeld(a, systemHub)
					elseif a:IsA("Model") then
						ModelWeld(a, systemHub)
					end
				end
			end
			
			MakeWeld(SuspensionGeometry.Hub,base)
			if SuspensionGeometry:FindFirstChild("SpringTop") then
				MakeWeld(SuspensionGeometry.SpringTop, systemHub)
			end

			local susparts=SuspensionGeometry:GetDescendants()
			for _, p in susparts do
				if p:IsA('Part') then
					p.CustomPhysicalProperties=PhysicalProperties.new(math.clamp(_Tune.CustomSuspensionDensity, 0.01, 100), 0, 0, 0, 0)
					if _Tune.CustomSuspensionDensity <= 0 then
						p.Massless = true -- So we only set it to true, rather than overriding it with false like before
					end
					p.Transparency = _Tune.SusVisible and 0.5 or 1
				end
				if p:IsA("Constraint") then
					p.Visible = _Tune.SusVisible
				end
			end
			
			sp=SuspensionGeometry:FindFirstChild('Spring')
			sp.LimitsEnabled = true
			sp.Visible=_Tune.SpringsVisible
			sp.Radius=_Tune.SusRadius
			sp.Thickness=_Tune.SusThickness
			sp.Color=BrickColor.new(_Tune.SusColor)
			sp.Coils=_Tune.SusCoilCount

			if v.Name == "FL" or v.Name=="FR" or v.Name =="F" then
				sp.Damping = _Tune.FSusDamping * 1000 * Units.Damping_N_sdivm
				sp.Stiffness = _Tune.FSusStiffness * 9806.65 * Units.Stiffness_Ndivm -- 9806.65 converts kgf/mm to N/m
				sp.FreeLength = _Tune.FSusLength+_Tune.FPreCompress
				sp.MaxLength = _Tune.FSusLength+_Tune.FExtensionLim
				sp.MinLength = _Tune.FSusLength-_Tune.FCompressLim
			else
				sp.Damping = _Tune.RSusDamping * 1000 * Units.Damping_N_sdivm
				sp.Stiffness = _Tune.RSusStiffness * 9806.65 * Units.Stiffness_Ndivm
				sp.FreeLength = _Tune.RSusLength+_Tune.RPreCompress
				sp.MaxLength = _Tune.RSusLength+_Tune.RExtensionLim
				sp.MinLength = _Tune.RSusLength-_Tune.RCompressLim
			end
		else
			local legacyCFrame = v.CFrame*CFrame.Angles(math.rad(90),0,math.rad(90)) -- not gonna bother fixing the entire thing so i just put this because it works

			local sa=arm:Clone()
			sa.Parent=v
			sa.Name="#SA"
			sa.CFrame = (legacyCFrame)*CFrame.Angles(-math.pi/2,-math.pi/2,0)
			if v.Name == "FL" or v.Name=="FR" or v.Name =="F" then
				local aOff = _Tune.FAnchorOffset
				sa.CFrame=legacyCFrame*CFrame.new(_Tune.AxleSize/2,-fDistX,-fDistY)*CFrame.new(aOff[3],aOff[1],-aOff[2])*CFrame.Angles(-math.pi/2,-math.pi/2,0)
			else
				local aOff = _Tune.RAnchorOffset
				sa.CFrame=legacyCFrame*CFrame.new(_Tune.AxleSize/2,-rDistX,-rDistY)*CFrame.new(aOff[3],aOff[1],-aOff[2])*CFrame.Angles(-math.pi/2,-math.pi/2,0)
			end

			local sb=sa:Clone()
			sb.Parent=v
			sb.Name="#SB"
			sb.CFrame=sa.CFrame*CFrame.new(0,0,_Tune.AxleSize)
			sb.FrontSurface=Enum.SurfaceType.Hinge	

			local sf1 = Instance.new("Attachment",sa)
			sf1.Name = "SAtt"

			local sf2 = sf1:Clone()
			sf2.Parent = sb

			--(Avxnturador) adds spring offset
			if v.Name == "FL" or v.Name == "FR" or v.Name == "F" then
				local aOff = _Tune.FSpringOffset
				if v.Name == "FL" then
					sf1.Position = Vector3.new(fDistX-fSLX+aOff[1],-fDistY+fSLY+aOff[2],_Tune.AxleSize/2+aOff[3])
					sf2.Position = Vector3.new(fDistX+aOff[1],-fDistY+aOff[2],-_Tune.AxleSize/2+aOff[3])
				else
					sf1.Position = Vector3.new(fDistX-fSLX+aOff[1],-fDistY+fSLY+aOff[2],_Tune.AxleSize/2-aOff[3])
					sf2.Position = Vector3.new(fDistX+aOff[1],-fDistY+aOff[2],-_Tune.AxleSize/2-aOff[3])
				end
			elseif v.Name == "RL" or v.Name=="RR" or v.Name == "R" then
				local aOff = _Tune.RSpringOffset
				if v.Name == "RL" then
					sf1.Position = Vector3.new(rDistX-rSLX+aOff[1],-rDistY+rSLY+aOff[2],_Tune.AxleSize/2+aOff[3])
					sf2.Position = Vector3.new(rDistX+aOff[1],-rDistY+aOff[2],-_Tune.AxleSize/2+aOff[3])
				else
					sf1.Position = Vector3.new(rDistX-rSLX+aOff[1],-rDistY+rSLY+aOff[2],_Tune.AxleSize/2-aOff[3])
					sf2.Position = Vector3.new(rDistX+aOff[1],-rDistY+aOff[2],-_Tune.AxleSize/2-aOff[3])
				end
			end

			sb:MakeJoints()
			--(LuaInt) there was axle:makejoints here I believe, but the new powered axle manually welds itself so I ditched it

			local sp = Instance.new("SpringConstraint",v)
			sp.Name = "Spring"
			sp.Attachment0 = sf1
			sp.Attachment1 = sf2
			sp.LimitsEnabled = true

			sp.Visible=_Tune.SpringsVisible
			sp.Radius=_Tune.SusRadius
			sp.Thickness=_Tune.SusThickness
			sp.Color=BrickColor.new(_Tune.SusColor)
			sp.Coils=_Tune.SusCoilCount

			if v.Name == "FL" or v.Name=="FR" or v.Name =="F" then
				sp.Damping = _Tune.FSusDamping * 1000 * Units.Damping_N_sdivm
				sp.Stiffness = _Tune.FSusStiffness * 9806.65 * Units.Stiffness_Ndivm
				sp.FreeLength = _Tune.FSusLength+_Tune.FPreCompress
				sp.MaxLength = _Tune.FSusLength+_Tune.FExtensionLim
				sp.MinLength = _Tune.FSusLength-_Tune.FCompressLim
			else
				sp.Damping = _Tune.RSusDamping * 1000 * Units.Damping_N_sdivm
				sp.Stiffness = _Tune.RSusStiffness * 9806.65 * Units.Stiffness_Ndivm
				sp.FreeLength = _Tune.RSusLength+_Tune.RPreCompress
				sp.MaxLength = _Tune.RSusLength+_Tune.RExtensionLim
				sp.MinLength = _Tune.RSusLength-_Tune.RCompressLim
			end

			MakeWeld(systemHub, sa)
			MakeWeld(sb, base)
		end
		
		v.Massless=false
		MakeWeld(arm, base)
	else
		local SuspensionGeometry=v:FindFirstChild("SuspensionGeometry")
		if SuspensionGeometry then
			SuspensionGeometry:ClearAllChildren()
		end
		
		MakeWeld(bike.DriveSeat, base)
		MakeWeld(arm, systemHub)
	end

	--Lock Rear Steering Axle
	if (_Tune.FWSteer=='Static' or _Tune.FWSteer=='Speed' or _Tune.FWSteer=='Both') == false then
		if v.Name=="R" then
			MakeWeld(systemHub, bike.DriveSeat)
		end
	end
	
	MakeWeld(arm, axle)

	--Weld Miscelaneous Parts
	if v:FindFirstChild("SuspensionFixed")~=nil then
		ModelWeld(v.SuspensionFixed, systemHub)
	end
	if v:FindFirstChild("WheelFixed")~=nil then
		ModelWeld(v.WheelFixed, axle)
	end
	if v:FindFirstChild("Fixed")~=nil then
		ModelWeld(v.Fixed, arm)
	end

	--Weld Wheel Parts
	if v:FindFirstChild("Parts")~=nil then
		ModelWeld(v.Parts, v)
	end

	--Add Steering Gyro
	if v:FindFirstChild("Steer") then
		v:FindFirstChild("Steer"):Destroy()
	end

	if v.Name=='F' or (_Tune.FWSteer=='Static' or _Tune.FWSteer=='Speed' or _Tune.FWSteer=='Both') then
		local steer
		if _Tune.PowerSteeringType == "New" then
			local steerAttach0 = Instance.new("Attachment")
			steerAttach0.Name = "SteerAttach0"
			steerAttach0.WorldCFrame = systemHub.CFrame
			steerAttach0.Parent = bike.DriveSeat
			
			local steerAttach1 = Instance.new("Attachment")
			steerAttach1.Name = "SteerAttach1"
			steerAttach1.Parent = systemHub
			
			steer = Instance.new("AlignOrientation")
			steer.Name = "Steer"
			steer.Mode = Enum.OrientationAlignmentMode.TwoAttachment
			steer.ReactionTorqueEnabled = true
			steer.RigidityEnabled = true
			steer.Attachment0 = steerAttach0
			steer.Attachment1 = steerAttach1
		else
			steer = Instance.new("BodyGyro")
			steer.P=_Tune.SteerP
			steer.D=_Tune.SteerD
			steer.MaxTorque=Vector3.new(0,0,0)
		end
		steer.Name="Steer"
		steer.CFrame=v.CFrame
		steer.Parent = systemHub
	end

	--Add rotation constraint (Detomiks)	
	local rotationAttachment0 = Instance.new("Attachment", bike.DriveSeat)
	rotationAttachment0.Name = "RotationAttachment0"
	rotationAttachment0.WorldCFrame = systemHub.CFrame * CFrame.new(0, 0, _Tune.SteerPivot)
	rotationAttachment0.Orientation += Vector3.new(0, 0, 90)
	
	local rotationAttachment1 = Instance.new("Attachment", systemHub)
	rotationAttachment1.Name = "RotationAttachment1"
	rotationAttachment1.WorldCFrame = rotationAttachment0.WorldCFrame
	
	local rotationHinge = Instance.new("HingeConstraint", systemHub)
	rotationHinge.Name = "Rotate"
	rotationHinge.LimitsEnabled = true
	rotationHinge.UpperAngle = v.Name == "R" and math.max(_Tune.RSteerOuter, _Tune.RSteerInner) or math.max(SteerOuter, SteerInner)
	rotationHinge.LowerAngle = -rotationHinge.UpperAngle
	rotationHinge.Attachment0 = rotationAttachment0
	rotationHinge.Attachment1 = rotationAttachment1

	--Add Motors (LuaInt)
	local AV=Instance.new("HingeConstraint")
	AV.ActuatorType='Motor'
	AV.Parent = v
	AV.Attachment0=Instance.new("Attachment")
	AV.Attachment0.Name='AA'
	AV.Attachment0.Parent = v.AxleP
	AV.Attachment1=Instance.new("Attachment")
	AV.Attachment1.Name='AB'
	AV.Attachment1.Parent = v
	AV.Name="#AV"
	AV.AngularVelocity=0
	AV.MotorMaxTorque=0

	local BV=Instance.new("HingeConstraint")
	BV.ActuatorType='Motor'
	BV.Parent = v
	BV.Attachment0=Instance.new("Attachment")
	BV.Attachment0.Parent = v.AxleP
	BV.Attachment0.Name='BA'
	BV.Attachment1=Instance.new("Attachment")
	BV.Attachment1.Name='BB'
	BV.Attachment1.Parent = v
	BV.Name="#BV"
	BV.AngularVelocity=0
	BV.MotorMaxTorque=_Tune.PBrakeForce

	if string.find(v.Name, "L") or v.Name=="R" or v.Name == "F" then
		AV.Attachment0.Orientation = Vector3.new(0, 180, 0)
		BV.Attachment0.Orientation = Vector3.new(0, 180, 0)
		AV.Attachment1.Orientation = Vector3.new(0, 180, 0)
		BV.Attachment1.Orientation = Vector3.new(0, 180, 0)
	end
	
	local tires = Instance.new("Model")
	tires.Name = "CollisionModel"
	tires.Parent = v
	
	local front = string.find(v.Name, "F")
	local ph, tp = front and _Tune.FProfileHeight or _Tune.RProfileHeight, front and _Tune.FTireProfile or _Tune.RTireProfile
	
	for i = 0,_Tune.TireCylinders do
		local cyl = v:Clone()
		cyl.Name = "Tire"
		for _, a in cyl:GetChildren() do 
			a:Destroy() 
		end
		cyl.Parent = tires
		cyl.Size = Vector3.new(v.Size.X*(i/_Tune.TireCylinders),v.Size.Y+(ph*GetTireCurve(tp,i/_Tune.TireCylinders)),v.Size.Y+(ph*GetTireCurve(tp,i/_Tune.TireCylinders)))
		cyl.Massless = true
		cyl.Transparency = _Tune.CollisionVisible and 0 or 1
		MakeWeld(cyl, v)
	end
	
	v.CanCollide = false
	v.Transparency = _Tune.CollisionVisible and 0.5 or 1
end

--[[Vehicle Weight]]	
task.wait()

--Determine Current Mass
local mass=0

function getMass(p)
	for i,v in (p:GetDescendants())do
		if v:IsA("BasePart") and not v.Massless then
			mass=mass+v:GetMass()
		end
	end	
end
getMass(bike)

--Apply Vehicle Weight
if mass*Units.Mass_kg < _Tune.Weight*0.453592 then
	--Calculate Weight Distribution
	local centerF = Vector3.new()
	local centerR = Vector3.new()
	local countF = 0
	local countR = 0

	for i,v in pairs(Drive) do
		if v.Name=="F" then
			centerF = centerF+v.CFrame.p
			countF = countF+1
		else
			centerR = centerR+v.CFrame.p
			countR = countR+1
		end
	end
	centerF = centerF/countF
	centerR = centerR/countR
	local center = centerR:Lerp(centerF, _Tune.WeightDist/100)  

	--Create Weight Brick
	local weightB = Instance.new("Part")
	weightB.Name = "#Weight"
	weightB.Anchored = true
	weightB.CanCollide = false
	weightB.BrickColor = BrickColor.new("Really black")
	weightB.TopSurface = Enum.SurfaceType.Smooth
	weightB.BottomSurface = Enum.SurfaceType.Smooth
	if _Tune.WBVisible then
		weightB.Transparency = .75			
	else
		weightB.Transparency = 1			
	end
	
	--Lean Gyro
	lean = Instance.new("BodyGyro")
	lean.Parent = weightB
	lean.Name = "LeanGyro"
	lean.D = _Tune.LeanD
	lean.MaxTorque = Vector3.new(0,0,0)
	lean.P = _Tune.LeanP

	weightB.Size = Vector3.new(_Tune.WeightBSize[1],_Tune.WeightBSize[2],_Tune.WeightBSize[3])/Units.Length_mm
	local tdensity = (_Tune.Weight*Units.Mass_kg - mass)/(weightB.Size.X*weightB.Size.Y*weightB.Size.Z) --fixed by denkodin
	weightB.CustomPhysicalProperties = PhysicalProperties.new(math.clamp(tdensity, 0.01, 100), 0, 0, 0, 0)
	weightB.CFrame=(bike.DriveSeat.CFrame-bike.DriveSeat.Position+center)*CFrame.new(0,_Tune.CGHeight,0)
	weightB.Parent = bike.Body

	--Density Cap
	if weightB.CustomPhysicalProperties.Density>=100 then
		warn( "\n\t [A-Chassis ".._BuildVersion.."]: Density too high for specified volume."
			.."\n\t Current Density:\t"..math.ceil(tdensity)
			.."\n\t Max Density:\t"..math.ceil(weightB.CustomPhysicalProperties.Density)
			.."\n\t Increase weight brick size to compensate.")
	end
else
	--Existing Weight Is Too Massive
	warn( "\n\t [A-Chassis ".._BuildVersion.."]: Mass too high for specified weight."
		.."\n\t    Target Mass:\t"..math.ceil((_Tune.Weight*2.205)*8)
		.."\n\t    Current Mass:\t"..math.ceil(mass)
		.."\n\t Reduce part size or axle density to achieve desired weight.")
end

-- Gravcomp
for i, descendent in bike:GetDescendants() do
	local valid = descendent:IsA("BasePart") and not descendent.Massless
	if not valid then 
		continue
	end
	
	local attachment = descendent:FindFirstChild("#GRAVCOMP_ATTACH") or Instance.new("Attachment")
	attachment.Name = "#GRAVCOMP_ATTACH"
	attachment.Parent = descendent
	
	local force = descendent:FindFirstChild("#GRAVCOMP") or Instance.new("VectorForce")
	force.Name = "#GRAVCOMP"
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.ApplyAtCenterOfMass  = true
	force.Attachment0 = attachment
	force.Force = Vector3.new(0, _Tune.GravComp > 0 and descendent.Mass * (workspace.Gravity - _Tune.GravComp) or 0, 0)
	force.Enabled = _Tune.GravComp > 0
	force.Parent = descendent
end

local flipG
if _Tune.FlipType == "New" then
	local flipAttach = Instance.new("Attachment")
	flipAttach.Axis = Vector3.new(0, 1, 0)
	flipAttach.Parent = bike.DriveSeat
	
	flipG = Instance.new("AlignOrientation")
	flipG.Name = "Flip"
	flipG.Attachment0 = flipAttach
	flipG.AlignType = Enum.AlignType.PrimaryAxisParallel
	flipG.RigidityEnabled = true
	flipG.Enabled = false
	flipG.Mode = Enum.OrientationAlignmentMode.OneAttachment
	flipG.PrimaryAxis = Vector3.new(0, 1, 0)
	flipG.Parent = bike.DriveSeat
elseif _Tune.FlipType == "Old" then
	flipG = Instance.new("BodyGyro")
	flipG.Name = "Flip"
	flipG.D = 0
	flipG.MaxTorque = Vector3.new(0, 0, 0)
	flipG.P = 0
	flipG.Parent = bike.DriveSeat
end

--[[Finalize Chassis]]	
task.wait()

--Misc Weld
for i,v in (script:GetChildren()) do
	if v:IsA("ModuleScript") then
		require(v)
	end
end

--Weld Body
task.wait()
ModelWeld(bike.Body, bike.DriveSeat)

--Unanchor
task.wait()	
Unanchor(bike)

--[[Manage Plugins]]
local plugins = script.Parent.Plugins
local interface = script.Parent["A-Chassis Interface"]
interface.Bike.Value = bike

-- Hacky plugin compatiability between bike and car, please dont rely on this and use the bike value instead.
local carValue = interface.Bike:Clone()
carValue.Name = "Car"
carValue.Parent = interface

for i, v in plugins:GetChildren() do
	for _, a in v:GetChildren() do
		if a:IsA("BaseRemoteEvent") or a:IsA("RemoteFunction") then 
			a.Parent = bike
			for _, b in (a:GetChildren()) do
				if b:IsA("Script") then b.Enabled = true end
			end	
		end
	end
	v.Parent = interface
end

plugins:Destroy()

local function shutdown(player)
	for _, child in player.PlayerGui:GetChildren() do
		if child.Name == "A-Chassis Interface" then
			child:Destroy()
		end
	end
end

--[[Remove Character Weight]]

-- Get Seats
local Seats = {}

local function getSeats(group: Instance)
	for _, descendant in group:GetDescendants() do
		if descendant:IsA("VehicleSeat") or descendant:IsA("Seat") then
			local cache = {}
			cache.Seat = descendant		-- Seat Instance
			cache.Parts = {}			-- Player Part Storage
			table.insert(Seats, cache)
		end
	end	
end

getSeats(bike)

-- Store Physical Properties/Remove Mass Function
local function handleCharacter(character, tbl)
	for _, v in character:GetDescendants() do
		if v:IsA("BasePart") then
			table.insert(tbl, {v, v.Massless})
			v.Massless = true
		end
	end
end

--Apply Seat Handler
for _, data in Seats do
	local seatObject = data.Seat :: Seat
	local parts = data.Parts

	seatObject:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seatObject.Occupant and seatObject.Occupant.Parent
		if occupant then
			handleCharacter(occupant, parts)
		else
			for _, entry in parts do
				entry[1].Massless = entry[2]
			end
			table.clear(parts)
		end
	end)
end

--[[Destroying Cleanup]]
seat.AncestryChanged:Connect(function()
	if seat.Parent then return end
	task.wait(10) -- Delay for clients to finish up
	if bike then
		bike:Destroy()
	end
end)

--[[Driver Handling]]
--Driver Sit
seat.ChildAdded:Connect(function(child: Instance)
	if child.Name == "SeatWeld" and child:IsA("Weld") then
		lean.MaxTorque = Vector3.new(0, 0, _Tune.LeanMaxTorque)

		--Reintroduce steering force
		for i,v in Wheels do
			if v.SystemHub:FindFirstChild("Steer") then
				if _Tune.PowerSteeringType == "New" then
					v.SystemHub.Steer.Enabled = true
				else
					v.SystemHub.Steer.MaxTorque = Vector3.new(0, _Tune.SteerMaxTorque, 0)
				end
			end
		end
		
		--Distribute Client Interface
		local player = Players:GetPlayerFromCharacter(child.Part1.Parent)
		if not player then return end

		bike.DriveSeat:SetNetworkOwner(player)

		local clone = interface:Clone()
		clone.Parent = player.PlayerGui
	end
end)

--Driver Leave
seat.ChildRemoved:Connect(function(child: Instance)
	if child.Name == "SeatWeld" and child:IsA("Weld") then
		-- Safety check in case vehicle destroying
		if not seat.Parent then return end
		
		--Remove lean force
		lean.MaxTorque = Vector3.new(0, 0, 0)

		--Remove Flip Force
		if seat:FindFirstChild("Flip") then
			if _Tune.FlipType == "New" then
				seat.Flip.Enabled = false
			else
				seat.Flip.MaxTorque = Vector3.new()
			end
		end

		--Remove Wheel Force
		for i,v in Wheels do
			-- Remove wheel force
			if v:FindFirstChild("#AV")~=nil then
				if v["#AV"]:IsA("BodyAngularVelocity") then
					if v["#AV"].AngularVelocity.Magnitude > 0 then
						v["#AV"].AngularVelocity = Vector3.new()
						v["#AV"].MaxTorque = Vector3.new()
					end
				else
					if v["#AV"].AngularVelocity > 0 then
						v["#AV"].AngularVelocity = 0
						v["#AV"].MotorMaxTorque = 1e9
					end
				end
			end
			
			--Fix steering
			if v.SystemHub:FindFirstChild("Steer") then
				if _Tune.PowerSteeringType == "New" then
					v.SystemHub.Steer.Enabled = false
				else
					v.SystemHub.Steer.MaxTorque = Vector3.new(0, 0, 0)
				end
			end
		end
	end
end)

--Driver mental breakdown
shutdownEvent.OnServerEvent:Connect(function(player)
	if not player:FindFirstChild("PlayerGui") then return end
	for _, v in player.PlayerGui:GetChildren() do
		if v.Name ~= "A-Chassis Interface" then continue end
		v:Destroy()
	end
end)

--Allow entering the car now that everything is initialized
task.wait(1)
script.Parent.Parent.DriveSeat.Disabled = false

--[END]]