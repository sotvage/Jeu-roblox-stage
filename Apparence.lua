-- !strict
-- Système d'Apparence - ModuleScript

--[[
	SYSTÈME D'APPARENCE DU PERSONNAGE
	- Couleurs du corps
	- Vêtements (chemise, pantalon)
	- Échelles R15
	- Accessoires
	- Visage
]]--

-- ================= SERVICES =================

local Players = game:GetService("Players")
local InsertService = game:GetService("InsertService")

-- ================= CONFIGURATION =================

local DEFAULT_BODY_COLORS = {
	Head = BrickColor.new("Light orange"),
	LeftArm = BrickColor.new("Light orange"),
	RightArm = BrickColor.new("Light orange"),
	LeftLeg = BrickColor.new("Light orange"),
	RightLeg = BrickColor.new("Light orange"),
	Torso = BrickColor.new("Light orange")
}

-- ================= MODULE COULEURS =================

local BodyColors = {}

function BodyColors.set(character, colors)
	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if not bodyColors then
		bodyColors = Instance.new("BodyColors")
		bodyColors.Parent = character
	end
	
	bodyColors.HeadColor3 = colors.Head or DEFAULT_BODY_COLORS.Head.Color
	bodyColors.LeftArmColor3 = colors.LeftArm or DEFAULT_BODY_COLORS.LeftArm.Color
	bodyColors.RightArmColor3 = colors.RightArm or DEFAULT_BODY_COLORS.RightArm.Color
	bodyColors.LeftLegColor3 = colors.LeftLeg or DEFAULT_BODY_COLORS.LeftLeg.Color
	bodyColors.RightLegColor3 = colors.RightLeg or DEFAULT_BODY_COLORS.RightLeg.Color
	bodyColors.TorsoColor3 = colors.Torso or DEFAULT_BODY_COLORS.Torso.Color
end

function BodyColors.reset(character)
	BodyColors.set(character, {
		Head = DEFAULT_BODY_COLORS.Head.Color,
		LeftArm = DEFAULT_BODY_COLORS.LeftArm.Color,
		RightArm = DEFAULT_BODY_COLORS.RightArm.Color,
		LeftLeg = DEFAULT_BODY_COLORS.LeftLeg.Color,
		RightLeg = DEFAULT_BODY_COLORS.RightLeg.Color,
		Torso = DEFAULT_BODY_COLORS.Torso.Color
	})
end

function BodyColors.setSkinTone(character, color3)
	BodyColors.set(character, {
		Head = color3,
		LeftArm = color3,
		RightArm = color3,
		LeftLeg = color3,
		RightLeg = color3,
		Torso = color3
	})
end

-- ================= MODULE VÊTEMENTS =================

local Clothing = {}

function Clothing.addShirt(character, shirtId)
	local oldShirt = character:FindFirstChildOfClass("Shirt")
	if oldShirt then oldShirt:Destroy() end
	
	if shirtId and shirtId > 0 then
		local shirt = Instance.new("Shirt")
		shirt.ShirtTemplate = "rbxassetid://" .. shirtId
		shirt.Parent = character
	end
end

function Clothing.addPants(character, pantsId)
	local oldPants = character:FindFirstChildOfClass("Pants")
	if oldPants then oldPants:Destroy() end
	
	if pantsId and pantsId > 0 then
		local pants = Instance.new("Pants")
		pants.PantsTemplate = "rbxassetid://" .. pantsId
		pants.Parent = character
	end
end

function Clothing.addOutfit(character, shirtId, pantsId)
	Clothing.addShirt(character, shirtId)
	Clothing.addPants(character, pantsId)
end

function Clothing.removeAll(character)
	local shirt = character:FindFirstChildOfClass("Shirt")
	local pants = character:FindFirstChildOfClass("Pants")
	local tshirt = character:FindFirstChildOfClass("ShirtGraphic")
	
	if shirt then shirt:Destroy() end
	if pants then pants:Destroy() end
	if tshirt then tshirt:Destroy() end
end

-- ================= MODULE ÉCHELLES (R15) =================

local Scale = {}

function Scale.set(character, scales)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		warn("Les échelles ne fonctionnent que sur R15")
		return
	end
	
	if scales.BodyType then humanoid.BodyTypeScale.Value = scales.BodyType end
	if scales.Head then humanoid.HeadScale.Value = scales.Head end
	if scales.Height then humanoid.BodyHeightScale.Value = scales.Height end
	if scales.Proportion then humanoid.BodyProportionScale.Value = scales.Proportion end
	if scales.Width then humanoid.BodyWidthScale.Value = scales.Width end
	if scales.Depth then humanoid.BodyDepthScale.Value = scales.Depth end
end

function Scale.setUniform(character, scale)
	Scale.set(character, {
		Head = scale,
		Height = scale,
		Width = scale,
		Depth = scale
	})
end

-- ================= MODULE ACCESSOIRES =================

local Accessory = {}

function Accessory.add(character, accessoryId)
	if not accessoryId or accessoryId <= 0 then return end
	
	local success, result = pcall(function()
		local asset = InsertService:LoadAsset(accessoryId)
		local accessory = asset:GetChildren()[1]
		
		if accessory:IsA("Accessory") then
			accessory.Parent = character
		else
			warn("L'asset n'est pas un accessoire")
		end
	end)
	
	if not success then
		warn("Erreur accessoire: " .. tostring(result))
	end
end

function Accessory.removeAll(character)
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") then
			child:Destroy()
		end
	end
end

function Accessory.removeByName(character, name)
	local accessory = character:FindFirstChild(name)
	if accessory and accessory:IsA("Accessory") then
		accessory:Destroy()
	end
end

-- ================= MODULE VISAGE =================

local Face = {}

function Face.set(character, faceId)
	local head = character:FindFirstChild("Head")
	if not head then return end
	
	local face = head:FindFirstChildOfClass("Decal")
	if not face then
		face = Instance.new("Decal")
		face.Name = "face"
		face.Face = Enum.NormalId.Front
		face.Parent = head
	end
	
	if faceId and faceId > 0 then
		face.Texture = "rbxassetid://" .. faceId
	end
end

function Face.remove(character)
	local head = character:FindFirstChild("Head")
	if head then
		local face = head:FindFirstChildOfClass("Decal")
		if face then face:Destroy() end
	end
end

-- ================= MODULE UTILITAIRE =================

local Utility = {}

function Utility.applyFull(character, appearance)
	if appearance.BodyColors then
		BodyColors.set(character, appearance.BodyColors)
	end
	if appearance.ShirtId then
		Clothing.addShirt(character, appearance.ShirtId)
	end
	if appearance.PantsId then
		Clothing.addPants(character, appearance.PantsId)
	end
	if appearance.Scales then
		Scale.set(character, appearance.Scales)
	end
	if appearance.FaceId then
		Face.set(character, appearance.FaceId)
	end
	if appearance.Accessories then
		for _, id in ipairs(appearance.Accessories) do
			Accessory.add(character, id)
		end
	end
end

function Utility.reset(character)
	BodyColors.reset(character)
	Clothing.removeAll(character)
	Accessory.removeAll(character)
end

-- ================= EXPORTS =================

print("✅ Module Apparence chargé")

return {
	BodyColors = BodyColors,
	Clothing = Clothing,
	Scale = Scale,
	Accessory = Accessory,
	Face = Face,
	Utility = Utility
}
