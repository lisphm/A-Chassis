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

local Welder = {}

function Welder:MakeWeldConstraint(x: BasePart, y: BasePart)
	local W = Instance.new("WeldConstraint")
	W.Name = "Weld"
	W.Part0 = x
	W.Part1 = y
	W.Parent = x
	return W
end

function Welder:MakeWeld(x: BasePart, y: BasePart, type: string?, s: number?) : WeldConstraint | Motor6D
	if type==nil then type="Weld" end
	if type == "Weld" then
		return self:MakeWeldConstraint(x, y)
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

function Welder:ModelWeld(a: BasePart | Model, b: BasePart): {WeldConstraint}
	local welds = {}
	if a:IsA("BasePart") then 
		table.insert(welds, self:MakeWeld(b, a)) 
	end 
	for _, v in a:GetDescendants() do
		if v:IsA("BasePart") then
			table.insert(welds, self:MakeWeld(v, b))
		end
	end
	return welds
end

function Welder:Unanchor(a: Model | BasePart) 
	if a:IsA("BasePart") then a.Anchored=false end 
	for i, v in a:GetDescendants() do 
		if v:IsA("BasePart") then
			v.Anchored = false 
		end
	end 
end

return Welder
