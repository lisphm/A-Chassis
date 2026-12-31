-- @ScriptType: Script
-- @RunContext: 0
task.wait(1)

local bike = script.Parent.Parent
local F = {}
local HeadState = {}

local ACCESSORY_TRANSPARENCY_ATTR = "_BikeAccessoryOldTransparency"
local HEAD_WELD_NAME = "_BikeRealHeadWeld"

-- Moving dismount protection.
-- Stationary dismounts are already behaving correctly, so this only
-- activates when the motorcycle still has meaningful horizontal speed.
local MOVING_DISMOUNT_SPEED = 3
local DISMOUNT_COLLISION_MIN_TIME = 0.30
local DISMOUNT_COLLISION_MAX_TIME = 0.90
local DISMOUNT_SAFE_DISTANCE = 7
local DISMOUNT_FOLDER_NAME = "_BikeDismountNoCollision"

bike.Misc.Anims.R15.RightArm.UpperArm.Parts.RightUpperArm.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.RightArm.LowerArm.Parts.RightLowerArm.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.RightArm.Hand.Parts.RightHand.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.RightLeg.UpperLeg.Parts.RightUpperLeg.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.RightLeg.LowerLeg.Parts.RightLowerLeg.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.RightLeg.Foot.Parts.RightFoot.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftArm.UpperArm.Parts.LeftUpperArm.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftArm.LowerArm.Parts.LeftLowerArm.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftArm.Hand.Parts.LeftHand.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftLeg.UpperLeg.Parts.LeftUpperLeg.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftLeg.LowerLeg.Parts.LeftLowerLeg.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.LeftLeg.Foot.Parts.LeftFoot.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.Torso.LowerTorso.Parts.LowerTorso.Parent =
	bike.Misc.Anims.R15

bike.Misc.Anims.R15.Torso.UpperTorso.Parts.UpperTorso.Parent =
	bike.Misc.Anims.R15

-- Keep NewHead physically attached to the animation rig,
-- but move it where the original FEAnims expects it.
bike.Misc.Anims.R15.Torso.Head.Parts.NewHead.Parent =
	bike.Misc.Anims.R15

--============================================================
-- HEAD HELPERS
--============================================================

local function findNeck(character)
	local head =
		character:FindFirstChild("Head")

	if not head then
		return nil
	end

	for _, object in ipairs(
		character:GetDescendants()
		) do

		if object:IsA("Motor6D")
			and object.Name == "Neck"
			and object.Part1 == head
		then

			return object
		end
	end

	return nil
end

local function getFakeHead(rigType)
	if rigType ==
		Enum.HumanoidRigType.R6
	then

		return
			bike.Misc.Anims.R6.Head.Parts.NewHead
	end

	return
		bike.Misc.Anims.R15.NewHead
end

-- accessories refactored

local function isHeadAccessory(accessory, head)
	local handle =
		accessory:FindFirstChild("Handle")

	if not handle
		or not handle:IsA("BasePart")
	then
		return false
	end

	local accessoryWeld =
		handle:FindFirstChild(
			"AccessoryWeld"
		)

	if accessoryWeld
		and accessoryWeld.Part1 == head
	then
		return true
	end

	-- Attachment fallback for newer accessories.
	for _, object in ipairs(
		handle:GetChildren()
		) do

		if object:IsA("Attachment") then
			local matching =
				head:FindFirstChild(
					object.Name
				)

			if matching
				and matching:IsA("Attachment")
			then

				return true
			end
		end
	end

	return false
end

local function hideNonHeadAccessories(character)
	local head =
		character:FindFirstChild("Head")

	if not head then
		return
	end

	for _, accessory in ipairs(
		character:GetChildren()
		) do

		if accessory:IsA("Accessory")
			and not isHeadAccessory(
				accessory,
				head
			)
		then

			for _, object in ipairs(
				accessory:GetDescendants()
				) do

				if object:IsA("BasePart") then

					if object:GetAttribute(
						ACCESSORY_TRANSPARENCY_ATTR
						) == nil then

						object:SetAttribute(
							ACCESSORY_TRANSPARENCY_ATTR,
							object.Transparency
						)
					end

					object.Transparency = 1
				end
			end
		end
	end
end

local function restoreAccessories(character)
	for _, accessory in ipairs(
		character:GetChildren()
		) do

		if accessory:IsA("Accessory") then

			for _, object in ipairs(
				accessory:GetDescendants()
				) do

				if object:IsA("BasePart") then

					local oldTransparency =
						object:GetAttribute(
							ACCESSORY_TRANSPARENCY_ATTR
						)

					if oldTransparency ~= nil then
						object.Transparency =
							oldTransparency

						object:SetAttribute(
							ACCESSORY_TRANSPARENCY_ATTR,
							nil
						)
					end
				end
			end
		end
	end
end

--============================================================
-- ATTACH PLAYER'S REAL HEAD TO NEWHEAD
--============================================================

local function attachRealHead(
	character,
	rigType
)
	local humanoid =
		character:FindFirstChildOfClass(
			"Humanoid"
		)

	local head =
		character:FindFirstChild(
			"Head"
		)

	local target =
		getFakeHead(
			rigType
		)

	if not humanoid
		or not head
		or not target
	then

		warn(
			"[Bike Anims] Missing Humanoid, Head, or NewHead"
		)

		return
	end

	--------------------------------------------------------
	-- REMOVE STALE BIKE WELD
	--------------------------------------------------------

	local oldBikeWeld =
		head:FindFirstChild(
			HEAD_WELD_NAME
		)

	if oldBikeWeld then
		oldBikeWeld:Destroy()
	end

	--------------------------------------------------------
	-- FIND REAL PLAYER NECK
	--------------------------------------------------------

	local neck =
		findNeck(character)

	--------------------------------------------------------
	-- SAVE ORIGINAL STATE
	--------------------------------------------------------

	HeadState[character] = {
		Neck =
			neck,

		NeckPart1 =
			neck and neck.Part1 or nil,

		NeckC0 =
			neck and neck.C0 or nil,

		NeckC1 =
			neck and neck.C1 or nil,

		NeckTransform =
			neck and neck.Transform or nil,

		NeckEnabled =
			neck and neck.Enabled or nil,

		RequiresNeck =
			humanoid.RequiresNeck,

		HeadTransparency =
			head.Transparency,

		HeadCanCollide =
			head.CanCollide,

		HeadCanTouch =
			head.CanTouch,

		HeadCanQuery =
			head.CanQuery,

		HeadMassless =
			head.Massless
	}

	--------------------------------------------------------
	-- FULLY DETACH REAL HEAD FROM PLAYER TORSO
	--------------------------------------------------------

	humanoid.RequiresNeck =
		false

	if neck then
		neck.Enabled =
			false

		neck.Part1 =
			nil
	end

	--------------------------------------------------------
	-- SAFE PHYSICS
	--------------------------------------------------------

	head.Anchored =
		false

	head.CanCollide =
		false

	head.CanTouch =
		false

	head.CanQuery =
		false

	head.Massless =
		true

	target.CanCollide =
		false

	target.CanTouch =
		false

	target.CanQuery =
		false

	target.Massless =
		true

	--------------------------------------------------------
	-- PUT REAL HEAD EXACTLY ON PRESET HEAD
	--------------------------------------------------------

	head.CFrame =
		target.CFrame

	--------------------------------------------------------
	-- WELD REAL HEAD DIRECTLY TO NEWHEAD
	--------------------------------------------------------

	local weld =
		Instance.new("Weld")

	weld.Name =
		HEAD_WELD_NAME

	weld.Part0 =
		target

	weld.Part1 =
		head

	weld.C0 =
		CFrame.new()

	weld.C1 =
		CFrame.new()

	weld.Parent =
		head

	HeadState[character].BikeWeld =
		weld

	--------------------------------------------------------
	-- PLAYER'S REAL HEAD IS THE VISIBLE HEAD
	--------------------------------------------------------

	head.Transparency =
		HeadState[character].HeadTransparency

	target.Transparency =
		1
end

--============================================================
-- MOVING DISMOUNT COLLISION PROTECTION
--============================================================

local function getHorizontalBikeSpeed()
	local velocity = bike.DriveSeat.AssemblyLinearVelocity

	return Vector3.new(
		velocity.X,
		0,
		velocity.Z
	).Magnitude
end

local function createDismountNoCollision(character)
	local oldFolder =
		character:FindFirstChild(
			DISMOUNT_FOLDER_NAME
		)

	if oldFolder then
		oldFolder:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = DISMOUNT_FOLDER_NAME
	folder.Parent = character

	local characterParts = {}
	local bikeParts = {}

	-- Include character body parts AND accessory handles.
	for _, object in ipairs(character:GetDescendants()) do
		if object:IsA("BasePart") then
			table.insert(characterParts, object)
		end
	end

	-- Only motorcycle parts capable of producing a collision.
	for _, object in ipairs(bike:GetDescendants()) do
		if object:IsA("BasePart")
			and object.CanCollide
		then
			table.insert(bikeParts, object)
		end
	end

	-- Prevent the rider from colliding with the motorcycle during
	-- the brief moving-dismount separation period.
	for _, characterPart in ipairs(characterParts) do
		for _, bikePart in ipairs(bikeParts) do
			local noCollision =
				Instance.new("NoCollisionConstraint")

			noCollision.Name =
				"_BikeDismountNC"

			noCollision.Part0 = characterPart
			noCollision.Part1 = bikePart
			noCollision.Parent = folder
		end
	end

	return folder
end

local function finishMovingDismountPhysics(
	character,
	state,
	noCollisionFolder
)
	task.spawn(function()
		local root =
			character:FindFirstChild(
				"HumanoidRootPart"
			)

		local startTime = os.clock()

		while character.Parent do
			task.wait()

			local elapsed =
				os.clock() - startTime

			local farEnough = false

			if root
				and root.Parent
				and bike.DriveSeat.Parent
			then
				farEnough =
					(root.Position - bike.DriveSeat.Position).Magnitude
					>= DISMOUNT_SAFE_DISTANCE
			end

			if elapsed >= DISMOUNT_COLLISION_MIN_TIME
				and farEnough
			then
				break
			end

			if elapsed >= DISMOUNT_COLLISION_MAX_TIME then
				break
			end
		end

		-- Restore the head's original physics only after the player
		-- has cleared the moving motorcycle.
		local head =
			character:FindFirstChild("Head")

		if head then
			head.CanCollide = state.HeadCanCollide
			head.CanTouch = state.HeadCanTouch
			head.CanQuery = state.HeadCanQuery
			head.Massless = state.HeadMassless
		end

		if noCollisionFolder
			and noCollisionFolder.Parent
		then
			noCollisionFolder:Destroy()
		end
	end)
end

--============================================================
-- RESTORE PLAYER HEAD AFTER EXIT
--============================================================

local function restoreRealHead(character)
	local state =
		HeadState[character]

	if not state then
		return
	end

	local humanoid =
		character:FindFirstChildOfClass(
			"Humanoid"
		)

	local head =
		character:FindFirstChild(
			"Head"
		)

	local neck =
		state.Neck

	local movingDismount =
		getHorizontalBikeSpeed()
		> MOVING_DISMOUNT_SPEED

	-- Build the no-collision barrier BEFORE removing the bike weld.
	-- This prevents even one physics frame where the rider is loose
	-- while still colliding with the motorcycle.
	local noCollisionFolder = nil

	if movingDismount then
		noCollisionFolder =
			createDismountNoCollision(character)
	end

	if humanoid then
		humanoid.RequiresNeck = false
	end

	--------------------------------------------------------
	-- REMOVE BIKE HEAD WELD
	--------------------------------------------------------

	if state.BikeWeld
		and state.BikeWeld.Parent
	then
		state.BikeWeld:Destroy()
	end

	--------------------------------------------------------
	-- PLACE HEAD BACK WHERE NORMAL NECK EXPECTS IT
	--------------------------------------------------------

	if head
		and neck
		and neck.Parent
		and neck.Part0
	then
		head.CFrame =
			neck.Part0.CFrame
			* state.NeckC0
			* state.NeckTransform
			* state.NeckC1:Inverse()

		neck.C0 = state.NeckC0
		neck.C1 = state.NeckC1
		neck.Transform = state.NeckTransform

		neck.Part1 =
			state.NeckPart1
			or head

		neck.Enabled =
			state.NeckEnabled
	end

	--------------------------------------------------------
	-- RESTORE HEAD PHYSICS
	--------------------------------------------------------

	if head then
		head.Transparency =
			state.HeadTransparency

		if movingDismount then
			-- Initialize is also deliberately keeping the rider massless
			-- during this period. FEAnims must not undo that early.
			head.CanCollide = false
			head.CanTouch = false
			head.CanQuery = false
			head.Massless = true
		else
			-- Leave the already-good stationary dismount unchanged.
			head.CanCollide = state.HeadCanCollide
			head.CanTouch = state.HeadCanTouch
			head.CanQuery = state.HeadCanQuery
			head.Massless = state.HeadMassless
		end
	end

	if humanoid then
		humanoid.RequiresNeck =
			state.RequiresNeck
	end

	HeadState[character] = nil

	if movingDismount then
		finishMovingDismountPhysics(
			character,
			state,
			noCollisionFolder
		)
	end
end

--============================================================
-- SKIN COLOR
--============================================================

local function applyR6SkinTone(C)
	if C:FindFirstChild("Torso") then
		bike.Misc.Anims.R6.Torso.Parts.Torso.Color =
			C.Torso.Color
	end

	if C:FindFirstChild("Right Arm") then
		bike.Misc.Anims.R6.RightArm.Parts["Right Arm"].Color =
			C["Right Arm"].Color
	end

	if C:FindFirstChild("Left Arm") then
		bike.Misc.Anims.R6.LeftArm.Parts["Left Arm"].Color =
			C["Left Arm"].Color
	end

	if C:FindFirstChild("Right Leg") then
		bike.Misc.Anims.R6.RightLeg.Parts["Right Leg"].Color =
			C["Right Leg"].Color
	end

	if C:FindFirstChild("Left Leg") then
		bike.Misc.Anims.R6.LeftLeg.Parts["Left Leg"].Color =
			C["Left Leg"].Color
	end
end

local function applyR15SkinTone(C)
	local names = {
		"RightUpperArm",
		"RightLowerArm",
		"RightHand",

		"RightUpperLeg",
		"RightLowerLeg",
		"RightFoot",

		"LeftUpperArm",
		"LeftLowerArm",
		"LeftHand",

		"LeftUpperLeg",
		"LeftLowerLeg",
		"LeftFoot",

		"LowerTorso",
		"UpperTorso"
	}

	for _, name in ipairs(names) do
		local realPart =
			C:FindFirstChild(name)

		local fakePart =
			bike.Misc.Anims.R15:
			FindFirstChild(name)

		if realPart
			and fakePart
			and realPart:IsA("BasePart")
			and fakePart:IsA("BasePart")
		then

			fakePart.Color =
				realPart.Color
		end
	end
end

--============================================================
-- SHOW FAKE R6 BODY
--============================================================

local function showR6FakeBody()
	for _, model in ipairs(
		bike.Misc.Anims.R6:GetChildren()
		) do

		if model:FindFirstChild("Parts")
			and not model.Parts:
			FindFirstChildOfClass(
				"Humanoid"
			)
		then

			local hum =
				Instance.new("Humanoid")

			hum.AutoJumpEnabled =
				false

			hum.AutoRotate =
				false

			hum.Sit =
				true

			hum.Parent =
				model.Parts
		end
	end

	bike.Misc.Anims.R6.Torso.Parts.Torso.Transparency =
		0

	bike.Misc.Anims.R6.RightArm.Parts["Right Arm"].Transparency =
		0

	bike.Misc.Anims.R6.LeftArm.Parts["Left Arm"].Transparency =
		0

	bike.Misc.Anims.R6.RightLeg.Parts["Right Leg"].Transparency =
		0

	bike.Misc.Anims.R6.LeftLeg.Parts["Left Leg"].Transparency =
		0

	bike.Misc.Anims.R6.Head.Parts.NewHead.Transparency =
		1
end

--============================================================
-- SHOW FAKE R15 BODY
--============================================================

local function showR15FakeBody()
	if not bike.Misc.Anims.R15:
		FindFirstChildOfClass(
			"Humanoid"
		)
	then

		local hum =
			Instance.new("Humanoid")

		hum.RigType =
			Enum.HumanoidRigType.R15

		hum.AutoJumpEnabled =
			false

		hum.AutoRotate =
			false

		hum.Sit =
			true

		hum.Parent =
			bike.Misc.Anims.R15
	end

	local names = {
		"RightUpperArm",
		"RightLowerArm",
		"RightHand",

		"RightUpperLeg",
		"RightLowerLeg",
		"RightFoot",

		"LeftUpperArm",
		"LeftLowerArm",
		"LeftHand",

		"LeftUpperLeg",
		"LeftLowerLeg",
		"LeftFoot",

		"LowerTorso",
		"UpperTorso"
	}

	for _, name in ipairs(names) do
		local part =
			bike.Misc.Anims.R15:
			FindFirstChild(name)

		if part then
			part.Transparency =
				0
		end
	end

	bike.Misc.Anims.R15.NewHead.Transparency =
		1
end

--============================================================
-- HIDE FAKE BODY
--============================================================

local function hideR6FakeBody()
	bike.Misc.Anims.R6.Head.Parts.NewHead.Transparency =
		1

	bike.Misc.Anims.R6.Torso.Parts.Torso.Transparency =
		1

	bike.Misc.Anims.R6.RightArm.Parts["Right Arm"].Transparency =
		1

	bike.Misc.Anims.R6.LeftArm.Parts["Left Arm"].Transparency =
		1

	bike.Misc.Anims.R6.RightLeg.Parts["Right Leg"].Transparency =
		1

	bike.Misc.Anims.R6.LeftLeg.Parts["Left Leg"].Transparency =
		1
end

local function hideR15FakeBody()
	local names = {
		"NewHead",

		"RightUpperArm",
		"RightLowerArm",
		"RightHand",

		"RightUpperLeg",
		"RightLowerLeg",
		"RightFoot",

		"LeftUpperArm",
		"LeftLowerArm",
		"LeftHand",

		"LeftUpperLeg",
		"LeftLowerLeg",
		"LeftFoot",

		"LowerTorso",
		"UpperTorso"
	}

	for _, name in ipairs(names) do
		local part =
			bike.Misc.Anims.R15:
			FindFirstChild(name)

		if part then
			part.Transparency =
				1
		end
	end
end

--============================================================
-- CLOTHING
--============================================================

local function copyR6Clothes(C)
	for _, object in ipairs(
		C:GetChildren()
		) do

		if object:IsA("Shirt") then
			object:Clone().Parent =
				bike.Misc.Anims.R6.Torso.Parts

			object:Clone().Parent =
				bike.Misc.Anims.R6.RightArm.Parts

			object:Clone().Parent =
				bike.Misc.Anims.R6.LeftArm.Parts

		elseif object:IsA("Pants") then
			object:Clone().Parent =
				bike.Misc.Anims.R6.RightLeg.Parts

			object:Clone().Parent =
				bike.Misc.Anims.R6.LeftLeg.Parts
		end
	end
end

local function copyR15Clothes(C)
	for _, object in ipairs(
		C:GetChildren()
		) do

		if object:IsA("Shirt")
			or object:IsA("Pants")
			or object:IsA("BodyColors")
		then

			object:Clone().Parent =
				bike.Misc.Anims.R15
		end
	end
end

--============================================================
-- CLOTHING CLEANUP
--============================================================

local function cleanupR6Clothes()
	local containers = {
		bike.Misc.Anims.R6.Torso.Parts,
		bike.Misc.Anims.R6.RightArm.Parts,
		bike.Misc.Anims.R6.LeftArm.Parts,
		bike.Misc.Anims.R6.RightLeg.Parts,
		bike.Misc.Anims.R6.LeftLeg.Parts
	}

	for _, container in ipairs(containers) do
		for _, object in ipairs(
			container:GetChildren()
			) do

			if not object:IsA("BasePart") then
				object:Destroy()
			end
		end
	end
end

local function cleanupR15Clothes()
	for _, object in ipairs(
		bike.Misc.Anims.R15:
			GetChildren()
		) do

		if not object:IsA("BasePart")
			and not object:IsA("Model")
		then

			object:Destroy()
		end
	end
end

--============================================================
-- CREATE PLAYER
--============================================================

F.CreatePlayer = function(C)
	local humanoid =
		C and C:
		FindFirstChildOfClass(
			"Humanoid"
		)

	if not humanoid then
		return
	end

	local rigType =
		humanoid.RigType

	--========================================================
	-- R6
	--========================================================

	if rigType ==
		Enum.HumanoidRigType.R6
	then

		C.Torso.Transparency =
			1

		C.Head.Transparency =
			0

		C["Right Arm"].Transparency =
			1

		C["Left Arm"].Transparency =
			1

		C["Right Leg"].Transparency =
			1

		C["Left Leg"].Transparency =
			1

		showR6FakeBody()
		applyR6SkinTone(C)
		copyR6Clothes(C)
		hideNonHeadAccessories(C)

		attachRealHead(
			C,
			rigType
		)

		--========================================================
		-- R15
		--========================================================

	else
		C.RightUpperArm.Transparency =
			1

		C.RightLowerArm.Transparency =
			1

		C.RightHand.Transparency =
			1

		C.RightUpperLeg.Transparency =
			1

		C.RightLowerLeg.Transparency =
			1

		C.RightFoot.Transparency =
			1

		C.LeftUpperArm.Transparency =
			1

		C.LeftLowerArm.Transparency =
			1

		C.LeftHand.Transparency =
			1

		C.LeftUpperLeg.Transparency =
			1

		C.LeftLowerLeg.Transparency =
			1

		C.LeftFoot.Transparency =
			1

		C.LowerTorso.Transparency =
			1

		C.UpperTorso.Transparency =
			1

		C.Head.Transparency =
			0

		showR15FakeBody()
		applyR15SkinTone(C)
		copyR15Clothes(C)
		hideNonHeadAccessories(C)

		attachRealHead(
			C,
			rigType
		)
	end
end

--============================================================
-- REMOVE PLAYER
--============================================================

F.RemovePlayer = function(
	C,
	child
)
	if not C
		or not child
		or child.Name ~= "SeatWeld"
	then
		return
	end

	local humanoid =
		C:FindFirstChildOfClass(
			"Humanoid"
		)

	if not humanoid then
		return
	end

	local rigType =
		humanoid.RigType

	--------------------------------------------------------
	-- HEAD FIRST
	--------------------------------------------------------

	restoreRealHead(C)
	restoreAccessories(C)

	--========================================================
	-- R6
	--========================================================

	if rigType ==
		Enum.HumanoidRigType.R6
	then

		C.Torso.Transparency =
			0

		C.Head.Transparency =
			0

		C["Right Arm"].Transparency =
			0

		C["Left Arm"].Transparency =
			0

		C["Right Leg"].Transparency =
			0

		C["Left Leg"].Transparency =
			0

		hideR6FakeBody()
		cleanupR6Clothes()

		--========================================================
		-- R15
		--========================================================

	else
		C.RightUpperArm.Transparency =
			0

		C.RightLowerArm.Transparency =
			0

		C.RightHand.Transparency =
			0

		C.RightUpperLeg.Transparency =
			0

		C.RightLowerLeg.Transparency =
			0

		C.RightFoot.Transparency =
			0

		C.LeftUpperArm.Transparency =
			0

		C.LeftLowerArm.Transparency =
			0

		C.LeftHand.Transparency =
			0

		C.LeftUpperLeg.Transparency =
			0

		C.LeftLowerLeg.Transparency =
			0

		C.LeftFoot.Transparency =
			0

		C.LowerTorso.Transparency =
			0

		C.UpperTorso.Transparency =
			0

		C.Head.Transparency =
			0

		hideR15FakeBody()
		cleanupR15Clothes()
	end
end

--============================================================
-- SERVER-SIDE DISMOUNT CLEANUP
--============================================================

local activeCharacter = nil

if bike.DriveSeat.Occupant then
	activeCharacter = bike.DriveSeat.Occupant.Parent
end

bike.DriveSeat.ChildAdded:Connect(function(child)
	if child:IsA("Weld")
		and child.Name == "SeatWeld"
	then

		local riderPart =
			child.Part1

		if riderPart then
			activeCharacter =
				riderPart.Parent
		end
	end
end)

bike.DriveSeat.ChildRemoved:Connect(function(child)
	if not child:IsA("Weld")
		or child.Name ~= "SeatWeld"
	then
		return
	end

	local character =
		activeCharacter

	activeCharacter = nil

	if not character
		and child.Part1
	then
		character =
			child.Part1.Parent
	end

	if character then
		F.RemovePlayer(
			character,
			child
		)
	end
end)

--remote
script.Parent.OnServerEvent:Connect(
	function(
		player,
		functionName,
		...
	)
		local callback =
			F[functionName]

		if callback then
			callback(...)
		else
			warn(
				"[Bike Anims] Unknown function:",
				functionName
			)
		end
	end
)

--lceyDex on Discord if you need assistance
