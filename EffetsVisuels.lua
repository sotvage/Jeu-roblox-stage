-- !strict
-- Système d'Effets Visuels - Script

--[[
	SYSTÈME D'EFFETS VISUELS AVANCÉS
	Crée des effets de lumière, pulsations néon et atmosphère cinématographique
	Place ce script dans ServerScriptService après Immeuble.lua
]]--

-- ================= CONFIGURATION =================

local CONFIG = {
	NEON_PULSE_SPEED = 0.5,      -- Vitesse de pulsation du néon
	LIGHT_FLICKER = 0.3,          -- Vitesse du scintillement des lumières
	GLOW_INTENSITY = 3,           -- Intensité de la lueur
}

-- ================= SERVICES =================

local workspace = game:GetService("Workspace")
local lighting = game:GetService("Lighting")

-- ================= ATMOSPHÈRE GLOBALE =================

local function setupLighting()
	-- Paramètres d'éclairage renforcés
	lighting.Ambient = Color3.fromRGB(100, 150, 200)
	lighting.OutdoorAmbient = Color3.fromRGB(100, 150, 200)
	lighting.Brightness = 1
	
	-- Fog futuriste
	lighting.FogColor = Color3.fromRGB(30, 60, 100)
	lighting.FogEnd = 1000
	
	-- Lumière directionnelle puissante
	if not lighting:FindFirstChild("MainLight") then
		local sunLight = Instance.new("Part")
		sunLight.Name = "MainLight"
		sunLight.CanCollide = false
		sunLight.CanQuery = false
		sunLight.Transparency = 1
		sunLight.Size = Vector3.new(1, 1, 1)
		sunLight.Anchored = true
		sunLight.Position = Vector3.new(50, 100, 50)
		sunLight.Parent = workspace
		
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(150, 200, 255)
		light.Brightness = 0.6
		light.Range = 300
		light.Parent = sunLight
	end
end

-- ================= EFFETS SUR L'IMMEUBLE =================

local function addBuildingEffects()
	local building = workspace:FindFirstChild("Immeuble")
	if not building then return end
	
	-- Pulsation des fenêtres néon
	local windowCount = 0
	for _, part in pairs(building:GetDescendants()) do
		if part:IsA("Part") and part.Name:match("Fenetre") then
			windowCount = windowCount + 1
			
			-- Spawn un thread pour l'animation de pulsation
			task.spawn(function()
				local originalTransparency = part.Transparency
				local phase = (windowCount % 10) * 0.1  -- Décalage de phase pour effet ondulatoire
				
				while true do
					local pulse = math.sin((tick() + phase) * CONFIG.NEON_PULSE_SPEED) * 0.1 + 0.05
					part.Transparency = originalTransparency + pulse
					task.wait(0.016)  -- 60 FPS
				end
			end)
		end
	end
	
	-- Déailleur lumineux sur les bandes néon
	for _, part in pairs(building:GetDescendants()) do
		if part:IsA("Part") and part.Name:match("Bande") then
			-- Vérifier si la part a déjà une lumière
			if not part:FindFirstChild("BandLight") then
				local light = Instance.new("PointLight")
				light.Name = "BandLight"
				light.Color = part.Color
				light.Brightness = 0.8
				light.Range = 35
				light.Parent = part
			end
		end
	end
	
	-- Lumières additionnelles sur les MURS
	for _, part in pairs(building:GetDescendants()) do
		if part:IsA("Part") and (part.Name == "MurAvant" or part.Name == "MurArriere" or part.Name == "MurGauche" or part.Name == "MurDroit") then
			if not part:FindFirstChild("WallLight") then
				local light = Instance.new("PointLight")
				light.Name = "WallLight"
				light.Color = Color3.fromRGB(80, 150, 220)
				light.Brightness = 0.8
				light.Range = 60
				light.Parent = part
			end
		end
	end
	
	-- Lumières additionnelles sur colonnes
	for _, part in pairs(building:GetDescendants()) do
		if part:IsA("Part") and part.Name:match("Colonne") then
			if not part:FindFirstChild("ColumnLight") then
				local light = Instance.new("PointLight")
				light.Name = "ColumnLight"
				light.Color = Color3.fromRGB(0, 200, 255)
				light.Brightness = 1
				light.Range = 50
				light.Parent = part
			end
		end
	end
	
	-- Animation de clignotement sur les coins d'accent
	for _, part in pairs(building:GetDescendants()) do
		if part:IsA("Part") and part.Name:match("CoinAccent") then
			task.spawn(function()
				local originalBrightness = 2
				local phaseOffset = (tonumber(part.Name:match("%d+")) or 1) * 0.5
				
				while true do
					-- Scintillement type sci-fi
					local flicker = math.sin((tick() + phaseOffset) * CONFIG.LIGHT_FLICKER) * 0.8 + 1.2
					
					-- Trouver et mettre à jour la lumière
					local light = part:FindFirstChild("PointLight")
					if light then
						light.Brightness = originalBrightness + (flicker * 0.3)
					end
					
					task.wait(0.016)
				end
			end)
		end
	end
	
	print("✅ Effets visuels activés!")
	print("   - Pulsation des fenêtres: ON")
	print("   - Scintillement des lumières: ON")
	print("   - Atmosphère futuriste: ON")
end

-- ================= EFFETS DE PARTICULES =================

local function addParticleEffects()
	local building = workspace:FindFirstChild("Immeuble")
	if not building then return end
	
	-- Ajouter une particule flottante au sommet
	local roofAccent = building:FindFirstChild("AccentToit")
	if roofAccent then
		local particle = Instance.new("Part")
		particle.Name = "HologramEffect"
		particle.Shape = Enum.PartType.Ball
		particle.Size = Vector3.new(2, 2, 2)
		particle.Position = roofAccent.Position + Vector3.new(0, 2, 0)
		particle.Color = Color3.fromRGB(138, 43, 226)
		particle.Material = Enum.Material.Neon
		particle.CanCollide = false
		particle.CanQuery = false
		particle.Anchored = true
		particle.Transparency = 0.4
		particle.Parent = building
		
		-- Rotation animation
		task.spawn(function()
			while particle and particle.Parent do
				particle.Orientation = particle.Orientation + Vector3.new(1, 2, 0.5)
				task.wait(0.016)
			end
		end)
	end
end

-- ================= EFFET DE POST-TRAITEMENT =================

local function setupPostProcessing()
	-- Bloom effect simulé avec lumières stratégiques
	local bloom = Instance.new("Model")
	bloom.Name = "BloomEffect"
	bloom.Parent = workspace
	
	-- Ajouter des lumières supplémentaires pour l'effet bloom et éclairer les murs
	for i = 1, 8 do
		local glowLight = Instance.new("Part")
		glowLight.Name = "GlowLight_" .. i
		glowLight.CanCollide = false
		glowLight.CanQuery = false
		glowLight.Transparency = 1
		glowLight.Size = Vector3.new(1, 1, 1)
		glowLight.Anchored = true
		glowLight.Parent = bloom
		
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(0, 220, 255)
		light.Brightness = 0.6
		light.Range = 120
		light.Parent = glowLight
	end
	
	-- Positionner les lumières bloom autour de l'immeuble
	local building = workspace:FindFirstChild("Immeuble")
	if building then
		local positions = {
			-- Coins supérieurs
			Vector3.new(20, 60, 20),
			Vector3.new(-20, 60, 20),
			Vector3.new(20, 60, -20),
			Vector3.new(-20, 60, -20),
			-- Positions latérales au milieu
			Vector3.new(40, 40, 0),
			Vector3.new(-40, 40, 0),
			Vector3.new(0, 40, 40),
			Vector3.new(0, 40, -40),
		}
		
		local lights = bloom:GetChildren()
		for i, pos in ipairs(positions) do
			if lights[i] then
				lights[i].Position = pos
			end
		end
	end
end

-- ================= EXÉCUTION =================

wait(2)  -- Attendre que l'immeuble soit créé

setupLighting()
addBuildingEffects()
addParticleEffects()
setupPostProcessing()

print("🎨 Système d'effets visuels complètement initialisé!")
