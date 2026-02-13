-- !strict
-- Générateur d'Immeuble - Script

--[[
	GÉNÉRATEUR D'IMMEUBLE PROCÉDURAL
	Place ce script dans ServerScriptService
	L'immeuble sera créé automatiquement au démarrage
]]--

-- ================= CONFIGURATION =================

local CONFIG = {
	-- Dimensions de l'immeuble
	WIDTH = 30,              -- Largeur (studs)
	DEPTH = 30,              -- Profondeur (studs)
	FLOOR_HEIGHT = 12,       -- Hauteur d'un étage
	NUM_FLOORS = 8,          -- Nombre d'étages
	
	-- Position
	POSITION = Vector3.new(0, 0, 0),  -- Position de base
	
	-- Fenêtres
	WINDOW_WIDTH = 5,
	WINDOW_HEIGHT = 5,
	WINDOW_SPACING = 2,
	WINDOWS_PER_FLOOR = 5,   -- Fenêtres par face (plus nombreuses)
	
	-- Couleurs (Futuriste premium)
	WALL_COLOR = Color3.fromRGB(25, 30, 45),            -- Gris très foncé
	WINDOW_COLOR = Color3.fromRGB(0, 220, 255),        -- Cyan éclatant
	ROOF_COLOR = Color3.fromRGB(15, 20, 35),           -- Noir très foncé
	DOOR_COLOR = Color3.fromRGB(0, 180, 220),          -- Bleu cyan vif
	ACCENT_COLOR = Color3.fromRGB(120, 220, 255),      -- Bleu clair lumineux
	NEON_COLOR = Color3.fromRGB(0, 255, 200),          -- Cyan néon pur
	PURPLE_ACCENT = Color3.fromRGB(138, 43, 226),      -- Violet pour accent
	GOLD_ACCENT = Color3.fromRGB(255, 200, 0),         -- Or pour détails
}

-- ================= SERVICES =================

local workspace = game:GetService("Workspace")

-- ================= FONCTIONS UTILITAIRES =================

local function createPart(name, size, position, color, parent, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.CanCollide = true
	part.CanQuery = true
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- ================= CONSTRUCTION DE L'IMMEUBLE =================

local function createBuilding()
	-- Dossier principal pour l'immeuble
	local building = Instance.new("Folder")
	building.Name = "Immeuble"
	building.Parent = workspace
	
	local basePos = CONFIG.POSITION
	local totalHeight = CONFIG.FLOOR_HEIGHT * CONFIG.NUM_FLOORS
	
	-- Atmosphère globale améliorée
	local lighting = game:GetService("Lighting")
	lighting.Ambient = Color3.fromRGB(80, 120, 160)
	lighting.OutdoorAmbient = Color3.fromRGB(80, 120, 160)
	lighting.Brightness = 2
	
	-- ===== COLONNES STRUCTURALES =====
	
	for corner = 1, 4 do
		local xPos = (corner == 1 or corner == 4) and -CONFIG.WIDTH/2 or CONFIG.WIDTH/2
		local zPos = (corner == 1 or corner == 2) and CONFIG.DEPTH/2 or -CONFIG.DEPTH/2
		
		local column = createPart(
			"Colonne_" .. corner,
			Vector3.new(1.5, totalHeight, 1.5),
			basePos + Vector3.new(xPos, totalHeight/2, zPos),
			Color3.fromRGB(0, 180, 255),
			building,
			Enum.Material.Neon
		)
		column.Transparency = 0.2
	end
	
	-- ===== STRUCTURE PRINCIPALE =====
	
	-- Mur avant (métallique futuriste)
	local frontWall = createPart(
		"MurAvant",
		Vector3.new(CONFIG.WIDTH, totalHeight, 1),
		basePos + Vector3.new(0, totalHeight/2, CONFIG.DEPTH/2),
		Color3.fromRGB(40, 50, 70),
		building,
		Enum.Material.MetalPlate
	)
	-- Lumière pour éclairer le mur
	local frontLight = Instance.new("PointLight")
	frontLight.Color = Color3.fromRGB(80, 150, 200)
	frontLight.Brightness = 1.5
	frontLight.Range = 40
	frontLight.Parent = frontWall
	
	-- Bande de néon supérieure sur le mur avant
	local topBandFront = createPart(
		"BandeSupAvant",
		Vector3.new(CONFIG.WIDTH + 2, 0.3, 1.2),
		basePos + Vector3.new(0, totalHeight + 0.5, CONFIG.DEPTH/2 + 0.3),
		Color3.fromRGB(0, 255, 200),
		building,
		Enum.Material.Neon
	)
	topBandFront.Transparency = 0.15
	
	-- Mur arrière
	local backWall = createPart(
		"MurArriere",
		Vector3.new(CONFIG.WIDTH, totalHeight, 1),
		basePos + Vector3.new(0, totalHeight/2, -CONFIG.DEPTH/2),
		Color3.fromRGB(40, 50, 70),
		building,
		Enum.Material.MetalPlate
	)
	-- Lumière pour éclairer le mur arrière
	local backLight = Instance.new("PointLight")
	backLight.Color = Color3.fromRGB(80, 150, 200)
	backLight.Brightness = 1.5
	backLight.Range = 40
	backLight.Parent = backWall
	
	-- Mur gauche
	local leftWall = createPart(
		"MurGauche",
		Vector3.new(1, totalHeight, CONFIG.DEPTH),
		basePos + Vector3.new(-CONFIG.WIDTH/2, totalHeight/2, 0),
		Color3.fromRGB(40, 50, 70),
		building,
		Enum.Material.MetalPlate
	)
	-- Lumière pour éclairer le mur gauche
	local leftLight = Instance.new("PointLight")
	leftLight.Color = Color3.fromRGB(138, 43, 226)
	leftLight.Brightness = 1.5
	leftLight.Range = 40
	leftLight.Parent = leftWall
	
	-- Mur droit
	local rightWall = createPart(
		"MurDroit",
		Vector3.new(1, totalHeight, CONFIG.DEPTH),
		basePos + Vector3.new(CONFIG.WIDTH/2, totalHeight/2, 0),
		Color3.fromRGB(40, 50, 70),
		building,
		Enum.Material.MetalPlate
	)
	-- Lumière pour éclairer le mur droit
	local rightLight = Instance.new("PointLight")
	rightLight.Color = Color3.fromRGB(138, 43, 226)
	rightLight.Brightness = 1.5
	rightLight.Range = 40
	rightLight.Parent = rightWall
	
	-- ===== PLANCHERS =====
	
	for floor = 0, CONFIG.NUM_FLOORS do
		local floorPart = createPart(
			"Plancher_" .. floor,
			Vector3.new(CONFIG.WIDTH - 2, 0.5, CONFIG.DEPTH - 2),
			basePos + Vector3.new(0, floor * CONFIG.FLOOR_HEIGHT, 0),
			Color3.fromRGB(40, 45, 60),
			building,
			Enum.Material.Metal
		)
	end
	
	-- ===== TOIT =====
	
	local roof = createPart(
		"Toit",
		Vector3.new(CONFIG.WIDTH + 2, 0.5, CONFIG.DEPTH + 2),
		basePos + Vector3.new(0, totalHeight + 0.25, 0),
		CONFIG.ROOF_COLOR,
		building,
		Enum.Material.MetalPlate
	)
	
	-- Rebord du toit avec néon éclatant
	local roofEdge = createPart(
		"RebordToit",
		Vector3.new(CONFIG.WIDTH + 4, 1.5, CONFIG.DEPTH + 4),
		basePos + Vector3.new(0, totalHeight + 1.2, 0),
		Color3.fromRGB(0, 240, 255),
		building,
		Enum.Material.Neon
	)
	roofEdge.Transparency = 0.25
	
	-- Détail accent du coin du toit
	local roofCornerAccent = createPart(
		"AccentToit",
		Vector3.new(1, 1, 1),
		basePos + Vector3.new(0, totalHeight + 2.5, 0),
		Color3.fromRGB(138, 43, 226),
		building,
		Enum.Material.Neon
	)
	roofCornerAccent.Transparency = 0.3
	
	-- ===== FENÊTRES =====
	
	-- Fenêtres sur chaque face pour chaque étage
	for floor = 1, CONFIG.NUM_FLOORS do
		local floorY = basePos.Y + (floor * CONFIG.FLOOR_HEIGHT) - CONFIG.FLOOR_HEIGHT/2
		
		-- Face avant
		for i = 1, CONFIG.WINDOWS_PER_FLOOR do
			local xOffset = -CONFIG.WIDTH/2 + (i * (CONFIG.WIDTH / (CONFIG.WINDOWS_PER_FLOOR + 1)))
			-- Cadre de fenêtre
			local windowFrame = createPart(
				"CadreAvant_" .. floor .. "_" .. i,
				Vector3.new(CONFIG.WINDOW_WIDTH + 0.4, CONFIG.WINDOW_HEIGHT + 0.4, 0.15),
				Vector3.new(basePos.X + xOffset, floorY, basePos.Z + CONFIG.DEPTH/2 + 0.55),
				Color3.fromRGB(0, 100, 150),
				building,
				Enum.Material.MetalPlate
			)
			-- Fenêtre
			local window = createPart(
				"Fenetre_Avant_" .. floor .. "_" .. i,
				Vector3.new(CONFIG.WINDOW_WIDTH, CONFIG.WINDOW_HEIGHT, 0.2),
				Vector3.new(basePos.X + xOffset, floorY, basePos.Z + CONFIG.DEPTH/2 + 0.6),
				CONFIG.WINDOW_COLOR,
				building,
				Enum.Material.Neon
			)
			window.Transparency = 0.1
		end
		
		-- Face arrière
		for i = 1, CONFIG.WINDOWS_PER_FLOOR do
			local xOffset = -CONFIG.WIDTH/2 + (i * (CONFIG.WIDTH / (CONFIG.WINDOWS_PER_FLOOR + 1)))
			-- Cadre de fenêtre
			local windowFrame = createPart(
				"CadreArriere_" .. floor .. "_" .. i,
				Vector3.new(CONFIG.WINDOW_WIDTH + 0.4, CONFIG.WINDOW_HEIGHT + 0.4, 0.15),
				Vector3.new(basePos.X + xOffset, floorY, basePos.Z - CONFIG.DEPTH/2 - 0.55),
				Color3.fromRGB(0, 100, 150),
				building,
				Enum.Material.MetalPlate
			)
			-- Fenêtre
			local window = createPart(
				"Fenetre_Arriere_" .. floor .. "_" .. i,
				Vector3.new(CONFIG.WINDOW_WIDTH, CONFIG.WINDOW_HEIGHT, 0.2),
				Vector3.new(basePos.X + xOffset, floorY, basePos.Z - CONFIG.DEPTH/2 - 0.6),
				CONFIG.WINDOW_COLOR,
				building,
				Enum.Material.Neon
			)
			window.Transparency = 0.1
		end
		
		-- Faces latérales (moins de fenêtres)
		for i = 1, math.floor(CONFIG.WINDOWS_PER_FLOOR * 0.75) do
			local zOffset = -CONFIG.DEPTH/2 + 3 + (i * (CONFIG.DEPTH / (math.floor(CONFIG.WINDOWS_PER_FLOOR * 0.75) + 1)))
			
			-- Gauche
			local windowLeft = createPart(
				"Fenetre_Gauche_" .. floor .. "_" .. i,
				Vector3.new(0.3, CONFIG.WINDOW_HEIGHT, CONFIG.WINDOW_WIDTH),
				Vector3.new(basePos.X - CONFIG.WIDTH/2 - 0.7, floorY, basePos.Z + zOffset),
				CONFIG.WINDOW_COLOR,
				building,
				Enum.Material.Neon
			)
			windowLeft.Transparency = 0.1
			
			-- Droite
			local windowRight = createPart(
				"Fenetre_Droite_" .. floor .. "_" .. i,
				Vector3.new(0.3, CONFIG.WINDOW_HEIGHT, CONFIG.WINDOW_WIDTH),
				Vector3.new(basePos.X + CONFIG.WIDTH/2 + 0.7, floorY, basePos.Z + zOffset),
				CONFIG.WINDOW_COLOR,
				building,
				Enum.Material.Neon
			)
			windowRight.Transparency = 0.1
		end
	end
	
	-- ===== PORTE D'ENTRÉE =====
	
	local door = createPart(
		"Porte",
		Vector3.new(6, 10, 0.5),
		basePos + Vector3.new(0, 5, CONFIG.DEPTH/2 + 0.75),
		CONFIG.DOOR_COLOR,
		building,
		Enum.Material.Neon
	)
	door.Transparency = 0.2
	
	-- Cadre de porte
	local doorFrame = createPart(
		"CadrePorze",
		Vector3.new(7, 11, 0.3),
		basePos + Vector3.new(0, 5.5, CONFIG.DEPTH/2 + 1),
		Color3.fromRGB(0, 100, 150),
		building,
		Enum.Material.MetalPlate
	)
	
	-- ===== DÉTAILS ARCHITECTURAUX =====
	
	-- Bandes horizontales futuristes avec néon (renforcées)
	for floor = 1, CONFIG.NUM_FLOORS - 1 do
		local bandY = basePos.Y + (floor * CONFIG.FLOOR_HEIGHT)
		
		-- Bande avant principale
		local band = createPart(
			"Bande_" .. floor,
			Vector3.new(CONFIG.WIDTH + 2, 0.6, 2),
			Vector3.new(basePos.X, bandY, basePos.Z + CONFIG.DEPTH/2 + 0.25),
			Color3.fromRGB(0, 200, 255),
			building,
			Enum.Material.Neon
		)
		band.Transparency = 0.15
		
		-- Bande latérale gauche
		local bandLeft = createPart(
			"BandeGauche_" .. floor,
			Vector3.new(2, 0.6, CONFIG.DEPTH + 2),
			Vector3.new(basePos.X - CONFIG.WIDTH/2 - 0.25, bandY, basePos.Z),
			Color3.fromRGB(138, 43, 226),
			building,
			Enum.Material.Neon
		)
		bandLeft.Transparency = 0.2
		
		-- Bande latérale droite
		local bandRight = createPart(
			"BandeDroite_" .. floor,
			Vector3.new(2, 0.6, CONFIG.DEPTH + 2),
			Vector3.new(basePos.X + CONFIG.WIDTH/2 + 0.25, bandY, basePos.Z),
			Color3.fromRGB(138, 43, 226),
			building,
			Enum.Material.Neon
		)
		bandRight.Transparency = 0.2
	end
	
	-- Panneaux d'accent aux 4 coins avec lumières
	for corner = 1, 4 do
		local xPos = (corner == 1 or corner == 4) and -CONFIG.WIDTH/2 - 1 or CONFIG.WIDTH/2 + 1
		local zPos = (corner == 1 or corner == 2) and CONFIG.DEPTH/2 + 1 or -CONFIG.DEPTH/2 - 1
		
		local cornerAccent = createPart(
			"CoinAccent_" .. corner,
			Vector3.new(0.8, CONFIG.FLOOR_HEIGHT * CONFIG.NUM_FLOORS, 0.8),
			basePos + Vector3.new(xPos, CONFIG.FLOOR_HEIGHT * CONFIG.NUM_FLOORS / 2, zPos),
			Color3.fromRGB(0, 255, 200),
			building,
			Enum.Material.Neon
		)
		cornerAccent.Transparency = 0.25
		
		-- Lumière au coin
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(0, 200, 255)
		light.Brightness = 2
		light.Range = 25
		light.Parent = cornerAccent
	end
	
	print("✅ Immeuble généré avec succès!")
	print("   - " .. CONFIG.NUM_FLOORS .. " étages")
	print("   - Position: " .. tostring(CONFIG.POSITION))
	print("   - Dimensions: " .. CONFIG.WIDTH .. "x" .. CONFIG.DEPTH .. "x" .. totalHeight)
	
	return building
end

-- ================= EXÉCUTION =================

-- Créer l'immeuble au démarrage
wait(1)  -- Petit délai pour s'assurer que tout est chargé
createBuilding()
