-- !strict
-- Système de Caméra - LocalScript

--[[
	SYSTÈME DE CAMÉRA RÉALISTE
	- Simulation des pas avec balancement
	- Effet de respiration subtil
	- Secousse à l'atterrissage
	- FOV dynamique pendant le sprint
	- Inertie pour fluidité
]]--

-- ================= CONFIGURATION =================

local CONFIG = {
	-- Mode de caméra
	MODE = Enum.CameraMode.LockFirstPerson,
	MAX_ZOOM_DISTANCE = 0.5,
	MIN_ZOOM_DISTANCE = 0.5,
	
	-- Champ de vision
	DEFAULT_FOV = 70,
	SPRINT_FOV = 85,
	FOV_TRANSITION_SPEED = 0.08,
	
	-- Simulation des pas (augmenté)
	FOOTSTEP_ENABLED = true,
	FOOTSTEP_FREQUENCY_WALK = 2.2,
	FOOTSTEP_FREQUENCY_SPRINT = 3.8,
	FOOTSTEP_VERTICAL = 0.45,
	FOOTSTEP_HORIZONTAL = 0.28,
	FOOTSTEP_ROTATION = 6.0,
	
	-- Effets réalistes
	BREATHING_ENABLED = true,
	BREATHING_INTENSITY = 0.035,
	BREATHING_SPEED = 1.5,
	
	LANDING_SHAKE_ENABLED = true,
	LANDING_SHAKE_INTENSITY = 0.8,
	
	INERTIA_ENABLED = true,
	INERTIA_SMOOTHING = 0.15,
	
	-- Secousse de sprint (augmenté)
	SPRINT_SHAKE_ENABLED = true,
	SPRINT_SHAKE_INTENSITY = 3.2,
	SPRINT_SHAKE_SPEED = 14,
}

-- ================= SERVICES =================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ================= VARIABLES D'ÉTAT =================

local currentFOV = CONFIG.DEFAULT_FOV
local targetFOV = CONFIG.DEFAULT_FOV
local footstepTime = 0
local breathingTime = 0
local sprintShakeTime = 0
local landingShakeAmount = 0
local lastVelocityY = 0
local wasInAir = false
local cameraOffset = CFrame.new()

-- ================= MODULE FOV =================

local FOV = {}

function FOV.setTarget(fov)
	targetFOV = math.clamp(fov, 30, 120)
end

function FOV.update(deltaTime)
	currentFOV = currentFOV + (targetFOV - currentFOV) * CONFIG.FOV_TRANSITION_SPEED
	camera.FieldOfView = currentFOV
end

function FOV.zoom(amount, duration)
	local original = targetFOV
	targetFOV = math.clamp(targetFOV - amount, 30, 120)
	if duration then
		task.delay(duration, function() targetFOV = original end)
	end
end

-- ================= MODULE FOOTSTEP =================

local Footstep = {}

function Footstep.calculate(deltaTime, isMoving, isSprinting)
	if not CONFIG.FOOTSTEP_ENABLED or not isMoving then
		footstepTime = 0
		return CFrame.new(), Vector3.new()
	end
	
	local frequency = isSprinting and CONFIG.FOOTSTEP_FREQUENCY_SPRINT or CONFIG.FOOTSTEP_FREQUENCY_WALK
	footstepTime = footstepTime + deltaTime * frequency * math.pi * 2
	
	local sprintMult = isSprinting and 1.5 or 1.0
	
	-- Mouvements
	local verticalBob = math.abs(math.sin(footstepTime)) * CONFIG.FOOTSTEP_VERTICAL * sprintMult
	local horizontalBob = math.sin(footstepTime) * CONFIG.FOOTSTEP_HORIZONTAL * sprintMult
	local depthBob = math.cos(footstepTime * 0.5) * CONFIG.FOOTSTEP_HORIZONTAL * 0.5 * sprintMult
	
	-- Rotations
	local roll = math.sin(footstepTime) * CONFIG.FOOTSTEP_ROTATION * sprintMult
	local pitch = math.sin(footstepTime * 2) * CONFIG.FOOTSTEP_ROTATION * 0.3 * sprintMult
	
	-- Impact supplémentaire
	local impact = 0
	if math.abs(math.sin(footstepTime)) < 0.1 then
		impact = (1 - math.abs(math.sin(footstepTime)) * 10) * 0.02
	end
	
	local posOffset = CFrame.new(horizontalBob, verticalBob + impact, depthBob)
	local rotOffset = Vector3.new(pitch, 0, roll)
	
	return posOffset, rotOffset
end

-- ================= MODULE BREATHING =================

local Breathing = {}

function Breathing.calculate(deltaTime)
	if not CONFIG.BREATHING_ENABLED then
		return CFrame.new()
	end
	
	breathingTime = breathingTime + deltaTime * CONFIG.BREATHING_SPEED * math.pi * 2
	
	local breathY = math.sin(breathingTime) * CONFIG.BREATHING_INTENSITY
	local breathPitch = math.sin(breathingTime) * 0.3
	
	return CFrame.new(0, breathY, 0) * CFrame.Angles(math.rad(breathPitch), 0, 0)
end

-- ================= MODULE LANDING =================

local Landing = {}

function Landing.calculate(deltaTime, humanoid, rootPart)
	if not CONFIG.LANDING_SHAKE_ENABLED then
		landingShakeAmount = 0
		return CFrame.new()
	end
	
	local currentVelocityY = rootPart.AssemblyLinearVelocity.Y
	local state = humanoid:GetState()
	local isInAir = state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping
	
	-- Détection d'atterrissage
	if wasInAir and not isInAir and lastVelocityY < -10 then
		local fallSpeed = math.abs(lastVelocityY)
		landingShakeAmount = math.min(fallSpeed / 50, 1) * CONFIG.LANDING_SHAKE_INTENSITY
	end
	
	wasInAir = isInAir
	lastVelocityY = currentVelocityY
	
	-- Application de la secousse
	if landingShakeAmount > 0.01 then
		local shakeY = -landingShakeAmount * math.sin(tick() * 30)
		local shakePitch = landingShakeAmount * 5 * math.sin(tick() * 25)
		landingShakeAmount = landingShakeAmount * (1 - deltaTime * 8)
		return CFrame.new(0, shakeY, 0) * CFrame.Angles(math.rad(shakePitch), 0, 0)
	end
	
	return CFrame.new()
end

-- ================= MODULE INERTIA =================

local Inertia = {}

function Inertia.apply(targetOffset, deltaTime)
	if not CONFIG.INERTIA_ENABLED then
		return targetOffset
	end
	
	local currentPos = cameraOffset.Position
	local targetPos = targetOffset.Position
	local smoothing = CONFIG.INERTIA_SMOOTHING
	
	local newX = currentPos.X + (targetPos.X - currentPos.X) * smoothing
	local newY = currentPos.Y + (targetPos.Y - currentPos.Y) * smoothing
	local newZ = currentPos.Z + (targetPos.Z - currentPos.Z) * smoothing
	
	cameraOffset = CFrame.new(newX, newY, newZ)
	return cameraOffset
end

-- ================= MODULE SPRINT SHAKE =================

local SprintShake = {}

function SprintShake.calculate(deltaTime, isSprinting)
	if not CONFIG.SPRINT_SHAKE_ENABLED or not isSprinting then
		sprintShakeTime = 0
		return Vector3.new()
	end
	
	sprintShakeTime = sprintShakeTime + deltaTime * CONFIG.SPRINT_SHAKE_SPEED
	
	return Vector3.new(
		math.sin(sprintShakeTime * 1.3) * CONFIG.SPRINT_SHAKE_INTENSITY,
		math.sin(sprintShakeTime * 1.7) * CONFIG.SPRINT_SHAKE_INTENSITY * 0.5,
		math.cos(sprintShakeTime * 1.1) * CONFIG.SPRINT_SHAKE_INTENSITY * 0.3
	)
end

-- ================= MODULE SHAKE =================

local Shake = {}
local isShaking = false

function Shake.apply(intensity, duration)
	if isShaking then return end
	
	isShaking = true
	
	task.spawn(function()
		local startTime = tick()
		while tick() - startTime < duration do
			local progress = (tick() - startTime) / duration
			local currentIntensity = intensity * (1 - progress)
			
			local shakeX = (math.random() - 0.5) * 2 * currentIntensity
			local shakeY = (math.random() - 0.5) * 2 * currentIntensity
			local shakeZ = (math.random() - 0.5) * 2 * currentIntensity
			
			camera.CFrame = camera.CFrame * CFrame.Angles(math.rad(shakeX), math.rad(shakeY), math.rad(shakeZ))
			RunService.RenderStepped:Wait()
		end
		isShaking = false
	end)
end

function Shake.impact() Shake.apply(2, 0.2) end
function Shake.landing() Shake.apply(1.5, 0.3) end
function Shake.weapon() Shake.apply(0.5, 0.1) end

-- ================= UTILITAIRES =================

local Utility = {}

function Utility.lookAt(position, duration)
	local startCFrame = camera.CFrame
	local targetCFrame = CFrame.new(camera.CFrame.Position, position)
	
	if not duration or duration <= 0 then
		camera.CFrame = targetCFrame
		return
	end
	
	task.spawn(function()
		local startTime = tick()
		while tick() - startTime < duration do
			local progress = (tick() - startTime) / duration
			camera.CFrame = startCFrame:Lerp(targetCFrame, progress)
			RunService.RenderStepped:Wait()
		end
		camera.CFrame = targetCFrame
	end)
end

function Utility.getLookDirection()
	return camera.CFrame.LookVector
end

function Utility.getPosition()
	return camera.CFrame.Position
end

-- ================= CONFIGURATION CAMÉRA =================

local function setupCamera()
	local character = player.Character or player.CharacterAdded:Wait()
	character:WaitForChild("Humanoid")
	
	player.CameraMode = CONFIG.MODE
	player.CameraMaxZoomDistance = CONFIG.MAX_ZOOM_DISTANCE
	player.CameraMinZoomDistance = CONFIG.MIN_ZOOM_DISTANCE
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = CONFIG.DEFAULT_FOV
end

-- ================= BOUCLE PRINCIPALE =================

local function onRenderStep(deltaTime)
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then return end
	
	-- Sprint FOV
	local isSprinting = character:GetAttribute("IsSprinting") or false
	targetFOV = isSprinting and CONFIG.SPRINT_FOV or CONFIG.DEFAULT_FOV
	FOV.update(deltaTime)
	
	-- Calcul des effets
	local isMoving = humanoid.MoveDirection.Magnitude > 0
	local footstepPos, footstepRot = Footstep.calculate(deltaTime, isMoving, isSprinting)
	local breathingOffset = Breathing.calculate(deltaTime)
	local landingOffset = Landing.calculate(deltaTime, humanoid, rootPart)
	
	-- Combinaison des offsets
	local positionOffset = footstepPos.Position
	local rotationOffset = CFrame.new()
	
	if footstepRot.Magnitude > 0 then
		rotationOffset = CFrame.Angles(math.rad(footstepRot.X), math.rad(footstepRot.Y), math.rad(footstepRot.Z))
	end
	
	local combinedOffset = CFrame.new(positionOffset) * rotationOffset * breathingOffset * landingOffset
	local smoothedOffset = Inertia.apply(combinedOffset, deltaTime)
	
	-- Application à la caméra
	camera.CFrame = camera.CFrame * smoothedOffset
end

-- ================= INITIALISATION =================

player.CharacterAdded:Connect(function()
	task.wait(0.5)
	setupCamera()
end)

if player.Character then
	setupCamera()
end

RunService.RenderStepped:Connect(onRenderStep)

print("✅ Système de caméra chargé")
