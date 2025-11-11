-- Venus Hub v3.5 (Enhanced Visual + True FPS Boost + Live FPS Display)
-- Credits: bao9002

--// Services
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--// CONFIG
local CONFIG = {
    Theme = {
        bg = Color3.fromRGB(18,18,25),
        panel = Color3.fromRGB(30,22,45),
        accent = Color3.fromRGB(160,80,255),
        text = Color3.fromRGB(240,240,250),
        muted = Color3.fromRGB(160,150,160),
    },
    CircleSize = 48,
    PanelWidth = 320,
    PanelHeight = 360,
    LogoImage = "rbxassetid://133736456706911",
}

--// UI SETUP
local gui = Instance.new("ScreenGui")
gui.Name = "VenusHub_v3_5"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Launcher button (always visible)
local launcher = Instance.new("ImageButton")
launcher.Size = UDim2.new(0, CONFIG.CircleSize, 0, CONFIG.CircleSize)
launcher.Position = UDim2.new(0, 16, 0.5, -CONFIG.CircleSize/2)
launcher.BackgroundColor3 = CONFIG.Theme.panel
launcher.Image = CONFIG.LogoImage
launcher.ScaleType = Enum.ScaleType.Fit
launcher.AutoButtonColor = true
launcher.Parent = gui
local round = Instance.new("UICorner", launcher)
round.CornerRadius = UDim.new(1,0)

local stroke = Instance.new("UIStroke")
stroke.Color = CONFIG.Theme.accent
stroke.Thickness = 2
stroke.Transparency = 0.5
stroke.Parent = launcher

-- Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, CONFIG.PanelWidth, 0, CONFIG.PanelHeight)
panel.Position = UDim2.new(0, 80, 0.5, -CONFIG.PanelHeight/2)
panel.BackgroundColor3 = CONFIG.Theme.bg
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
local pc = Instance.new("UICorner", panel)
pc.CornerRadius = UDim.new(0,10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 36)
title.Position = UDim2.new(0,12,0,8)
title.BackgroundTransparency = 1
title.Text = "Venus Hub"
title.Font = Enum.Font.GothamBold
title.TextColor3 = CONFIG.Theme.accent
title.TextSize = 22
title.Parent = panel

-- Close (×)
local closeBtn = Instance.new("TextButton")
closeBtn.Text = "×"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 20
closeBtn.TextColor3 = CONFIG.Theme.text
closeBtn.BackgroundColor3 = CONFIG.Theme.panel
closeBtn.Size = UDim2.new(0,30,0,30)
closeBtn.Position = UDim2.new(1,-40,0,10)
closeBtn.Parent = panel
local ccorner = Instance.new("UICorner", closeBtn)
ccorner.CornerRadius = UDim.new(0,6)

-- Container for buttons
local container = Instance.new("Frame")
container.Size = UDim2.new(1,-20,1,-60)
container.Position = UDim2.new(0,10,0,50)
container.BackgroundTransparency = 1
container.Parent = panel
local list = Instance.new("UIListLayout", container)
list.Padding = UDim.new(0,8)
list.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Button generator
local function makeButton(txt, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,0,0,36)
	b.BackgroundColor3 = color or CONFIG.Theme.accent
	b.Text = txt
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 16
	b.TextColor3 = Color3.new(1,1,1)
	b.AutoButtonColor = true
	local cr = Instance.new("UICorner", b)
	cr.CornerRadius = UDim.new(0,8)
	b.Parent = container
	return b
end

-------------------------------------------------------
-- VISUAL ENHANCEMENTS / SHADERS
-------------------------------------------------------
local function getOrCreate(cls)
	local ex = Lighting:FindFirstChildOfClass(cls)
	if ex then return ex end
	local n = Instance.new(cls)
	n.Parent = Lighting
	return n
end

-- Enhanced cinematic shaders (with realistic tone)
local function shaderCinematic()
	local bloom = getOrCreate("BloomEffect")
	bloom.Enabled = true; bloom.Intensity = 1.8; bloom.Size = 32; bloom.Threshold = 0.9

	local cc = getOrCreate("ColorCorrectionEffect")
	cc.Enabled = true; cc.Brightness = 0.05; cc.Contrast = 0.22; cc.Saturation = 0.05; cc.TintColor = Color3.fromRGB(240,225,255)

	local sun = getOrCreate("SunRaysEffect")
	sun.Enabled = true; sun.Intensity = 0.25; sun.Spread = 0.35

	local dof = getOrCreate("DepthOfFieldEffect")
	dof.Enabled = true; dof.InFocusRadius = 8; dof.FocusDistance = 120; dof.FarIntensity = 0.2

	Lighting.Brightness = 2
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.OutdoorAmbient = Color3.fromRGB(200,200,210)
end

local function shaderDreamy()
	local bloom = getOrCreate("BloomEffect")
	bloom.Enabled = true; bloom.Intensity = 2.3; bloom.Size = 40

	local cc = getOrCreate("ColorCorrectionEffect")
	cc.Enabled = true; cc.Brightness = 0.1; cc.Contrast = 0.1; cc.Saturation = 0.3; cc.TintColor = Color3.fromRGB(255,240,255)

	local sun = getOrCreate("SunRaysEffect")
	sun.Enabled = true; sun.Intensity = 0.4; sun.Spread = 0.5

	Lighting.Brightness = 2.2
	Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = Color3.fromRGB(230,220,240)
end

local function shaderOff()
	for _,c in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect"}) do
		local e = Lighting:FindFirstChildOfClass(c)
		if e then e.Enabled = false end
	end
	Lighting.Brightness = 1
	Lighting.GlobalShadows = true
end

-------------------------------------------------------
-- TRUE FPS BOOST (Performance-Oriented)
-------------------------------------------------------
local function fpsBoost(level)
	local quality = settings().Rendering
	if not quality then return end

	if level == 1 then -- Balanced
		quality.QualityLevel = 5
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 50000
	elseif level == 2 then -- Aggressive
		quality.QualityLevel = 2
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 20000
	elseif level == 3 then -- Ultra
		quality.QualityLevel = 1
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 10000
	end

	-- Disable expensive effects
	for _,obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
			pcall(function() obj.Enabled = false end)
		elseif obj:IsA("Decal") then
			pcall(function() obj.Transparency = math.max(0.8, obj.Transparency) end)
		elseif obj:IsA("BasePart") then
			pcall(function() obj.Reflectance = 0 end)
		end
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			terrain.WaterReflectance = 0
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterTransparency = 0
		end)
	end
end

-------------------------------------------------------
-- FPS DISPLAY (Live Updating)
-------------------------------------------------------
local fpsLabel = makeButton("FPS: Calculating...", Color3.fromRGB(70,70,90))
fpsLabel.AutoButtonColor = false
fpsLabel.TextScaled = false
fpsLabel.TextSize = 16

local lastUpdate = tick()
local frameCount = 0
RunService.RenderStepped:Connect(function()
	frameCount += 1
	if tick() - lastUpdate >= 1 then
		local fps = math.floor(frameCount / (tick() - lastUpdate))
		fpsLabel.Text = "FPS: " .. tostring(fps)
		frameCount = 0
		lastUpdate = tick()
	end
end)

-------------------------------------------------------
-- BUTTONS
-------------------------------------------------------
makeButton("FPS Boost: Balanced", CONFIG.Theme.accent).MouseButton1Click:Connect(function() fpsBoost(1) end)
makeButton("FPS Boost: Aggressive", Color3.fromRGB(190,90,255)).MouseButton1Click:Connect(function() fpsBoost(2) end)
makeButton("FPS Boost: Ultra", Color3.fromRGB(230,120,255)).MouseButton1Click:Connect(function() fpsBoost(3) end)

makeButton("Shader: Cinematic", Color3.fromRGB(110,70,200)).MouseButton1Click:Connect(shaderCinematic)
makeButton("Shader: Dreamy", Color3.fromRGB(140,90,230)).MouseButton1Click:Connect(shaderDreamy)
makeButton("Shader: Off", Color3.fromRGB(70,70,80)).MouseButton1Click:Connect(shaderOff)

-------------------------------------------------------
-- TOGGLE PANEL
-------------------------------------------------------
local panelVisible = false
local function togglePanel()
	panelVisible = not panelVisible
	panel.Visible = panelVisible
end

launcher.MouseButton1Click:Connect(togglePanel)
launcher.TouchTap:Connect(togglePanel)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false; panelVisible=false end)

panel.Active = true
panel.Selectable = true
panel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5

print("[Venus Hub v3.5] Loaded successfully - Enhanced visuals + Real FPS Boost + Live FPS")-- Venus Hub v3.5 (Enhanced Visual + True FPS Boost + Live FPS Display)
-- Safe LocalScript version — place under StarterPlayer > StarterPlayerScripts
-- Credits: bao9002 (base), optimized & redesigned by ChatGPT

--// Services
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--// CONFIG
local CONFIG = {
    Theme = {
        bg = Color3.fromRGB(18,18,25),
        panel = Color3.fromRGB(30,22,45),
        accent = Color3.fromRGB(160,80,255),
        text = Color3.fromRGB(240,240,250),
        muted = Color3.fromRGB(160,150,160),
    },
    CircleSize = 48,
    PanelWidth = 320,
    PanelHeight = 360,
    LogoImage = "rbxassetid://133736456706911",
}

--// UI SETUP
local gui = Instance.new("ScreenGui")
gui.Name = "VenusHub_v3_5"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Launcher button (always visible)
local launcher = Instance.new("ImageButton")
launcher.Size = UDim2.new(0, CONFIG.CircleSize, 0, CONFIG.CircleSize)
launcher.Position = UDim2.new(0, 16, 0.5, -CONFIG.CircleSize/2)
launcher.BackgroundColor3 = CONFIG.Theme.panel
launcher.Image = CONFIG.LogoImage
launcher.ScaleType = Enum.ScaleType.Fit
launcher.AutoButtonColor = true
launcher.Parent = gui
local round = Instance.new("UICorner", launcher)
round.CornerRadius = UDim.new(1,0)

local stroke = Instance.new("UIStroke")
stroke.Color = CONFIG.Theme.accent
stroke.Thickness = 2
stroke.Transparency = 0.5
stroke.Parent = launcher

-- Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, CONFIG.PanelWidth, 0, CONFIG.PanelHeight)
panel.Position = UDim2.new(0, 80, 0.5, -CONFIG.PanelHeight/2)
panel.BackgroundColor3 = CONFIG.Theme.bg
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
local pc = Instance.new("UICorner", panel)
pc.CornerRadius = UDim.new(0,10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 36)
title.Position = UDim2.new(0,12,0,8)
title.BackgroundTransparency = 1
title.Text = "Venus Hub"
title.Font = Enum.Font.GothamBold
title.TextColor3 = CONFIG.Theme.accent
title.TextSize = 22
title.Parent = panel

-- Close (×)
local closeBtn = Instance.new("TextButton")
closeBtn.Text = "×"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 20
closeBtn.TextColor3 = CONFIG.Theme.text
closeBtn.BackgroundColor3 = CONFIG.Theme.panel
closeBtn.Size = UDim2.new(0,30,0,30)
closeBtn.Position = UDim2.new(1,-40,0,10)
closeBtn.Parent = panel
local ccorner = Instance.new("UICorner", closeBtn)
ccorner.CornerRadius = UDim.new(0,6)

-- Container for buttons
local container = Instance.new("Frame")
container.Size = UDim2.new(1,-20,1,-60)
container.Position = UDim2.new(0,10,0,50)
container.BackgroundTransparency = 1
container.Parent = panel
local list = Instance.new("UIListLayout", container)
list.Padding = UDim.new(0,8)
list.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Button generator
local function makeButton(txt, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,0,0,36)
	b.BackgroundColor3 = color or CONFIG.Theme.accent
	b.Text = txt
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 16
	b.TextColor3 = Color3.new(1,1,1)
	b.AutoButtonColor = true
	local cr = Instance.new("UICorner", b)
	cr.CornerRadius = UDim.new(0,8)
	b.Parent = container
	return b
end

-------------------------------------------------------
-- VISUAL ENHANCEMENTS / SHADERS
-------------------------------------------------------
local function getOrCreate(cls)
	local ex = Lighting:FindFirstChildOfClass(cls)
	if ex then return ex end
	local n = Instance.new(cls)
	n.Parent = Lighting
	return n
end

-- Enhanced cinematic shaders (with realistic tone)
local function shaderCinematic()
	local bloom = getOrCreate("BloomEffect")
	bloom.Enabled = true; bloom.Intensity = 1.8; bloom.Size = 32; bloom.Threshold = 0.9

	local cc = getOrCreate("ColorCorrectionEffect")
	cc.Enabled = true; cc.Brightness = 0.05; cc.Contrast = 0.22; cc.Saturation = 0.05; cc.TintColor = Color3.fromRGB(240,225,255)

	local sun = getOrCreate("SunRaysEffect")
	sun.Enabled = true; sun.Intensity = 0.25; sun.Spread = 0.35

	local dof = getOrCreate("DepthOfFieldEffect")
	dof.Enabled = true; dof.InFocusRadius = 8; dof.FocusDistance = 120; dof.FarIntensity = 0.2

	Lighting.Brightness = 2
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.OutdoorAmbient = Color3.fromRGB(200,200,210)
end

local function shaderDreamy()
	local bloom = getOrCreate("BloomEffect")
	bloom.Enabled = true; bloom.Intensity = 2.3; bloom.Size = 40

	local cc = getOrCreate("ColorCorrectionEffect")
	cc.Enabled = true; cc.Brightness = 0.1; cc.Contrast = 0.1; cc.Saturation = 0.3; cc.TintColor = Color3.fromRGB(255,240,255)

	local sun = getOrCreate("SunRaysEffect")
	sun.Enabled = true; sun.Intensity = 0.4; sun.Spread = 0.5

	Lighting.Brightness = 2.2
	Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = Color3.fromRGB(230,220,240)
end

local function shaderOff()
	for _,c in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect"}) do
		local e = Lighting:FindFirstChildOfClass(c)
		if e then e.Enabled = false end
	end
	Lighting.Brightness = 1
	Lighting.GlobalShadows = true
end

-------------------------------------------------------
-- TRUE FPS BOOST (Performance-Oriented)
-------------------------------------------------------
local function fpsBoost(level)
	local quality = settings().Rendering
	if not quality then return end

	if level == 1 then -- Balanced
		quality.QualityLevel = 5
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 50000
	elseif level == 2 then -- Aggressive
		quality.QualityLevel = 2
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 20000
	elseif level == 3 then -- Ultra
		quality.QualityLevel = 1
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 10000
	end

	-- Disable expensive effects
	for _,obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
			pcall(function() obj.Enabled = false end)
		elseif obj:IsA("Decal") then
			pcall(function() obj.Transparency = math.max(0.8, obj.Transparency) end)
		elseif obj:IsA("BasePart") then
			pcall(function() obj.Reflectance = 0 end)
		end
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			terrain.WaterReflectance = 0
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterTransparency = 0
		end)
	end
end

-------------------------------------------------------
-- FPS DISPLAY (Live Updating)
-------------------------------------------------------
local fpsLabel = makeButton("FPS: Calculating...", Color3.fromRGB(70,70,90))
fpsLabel.AutoButtonColor = false
fpsLabel.TextScaled = false
fpsLabel.TextSize = 16

local lastUpdate = tick()
local frameCount = 0
RunService.RenderStepped:Connect(function()
	frameCount += 1
	if tick() - lastUpdate >= 1 then
		local fps = math.floor(frameCount / (tick() - lastUpdate))
		fpsLabel.Text = "FPS: " .. tostring(fps)
		frameCount = 0
		lastUpdate = tick()
	end
end)

-------------------------------------------------------
-- BUTTONS
-------------------------------------------------------
makeButton("FPS Boost: Balanced", CONFIG.Theme.accent).MouseButton1Click:Connect(function() fpsBoost(1) end)
makeButton("FPS Boost: Aggressive", Color3.fromRGB(190,90,255)).MouseButton1Click:Connect(function() fpsBoost(2) end)
makeButton("FPS Boost: Ultra", Color3.fromRGB(230,120,255)).MouseButton1Click:Connect(function() fpsBoost(3) end)

makeButton("Shader: Cinematic", Color3.fromRGB(110,70,200)).MouseButton1Click:Connect(shaderCinematic)
makeButton("Shader: Dreamy", Color3.fromRGB(140,90,230)).MouseButton1Click:Connect(shaderDreamy)
makeButton("Shader: Off", Color3.fromRGB(70,70,80)).MouseButton1Click:Connect(shaderOff)

-------------------------------------------------------
-- TOGGLE PANEL
-------------------------------------------------------
local panelVisible = false
local function togglePanel()
	panelVisible = not panelVisible
	panel.Visible = panelVisible
end

launcher.MouseButton1Click:Connect(togglePanel)
launcher.TouchTap:Connect(togglePanel)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false; panelVisible=false end)

panel.Active = true
panel.Selectable = true
panel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5

print("[Venus Hub v3.5] Loaded successfully - Enhanced visuals + Real FPS Boost + Live FPS")
