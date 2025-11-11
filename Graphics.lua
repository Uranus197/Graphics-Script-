-- Venus Hub v2
-- Full version (UI + Shader presets + FPS Boost) — Place under StarterPlayer > StarterPlayerScripts
-- Script by bao9002

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

-- ---------- CONFIG ----------
local CONFIG = {
    Theme = {
        bg = Color3.fromRGB(16,16,20),
        panel = Color3.fromRGB(28,16,48),
        accent = Color3.fromRGB(158,56,255),
        lightAccent = Color3.fromRGB(200,120,255),
        text = Color3.fromRGB(240,240,250),
        muted = Color3.fromRGB(170,160,170),
    },
    CircleSize = 64,
    UseChibiFromAttribute = true,
    LogoText = "Venus",
    AuthorText = "Script by bao9002",
}

-- ---------- HELPERS ----------
local function safeCall(fn, ...)
    local ok, res = pcall(fn, ...)
    return ok, res
end

local function makeRounded(frame, radius)
    local uic = Instance.new("UICorner")
    uic.CornerRadius = UDim.new(0, radius or 8)
    uic.Parent = frame
    return uic
end

local function addGlow(textLabel, color)
    textLabel.TextStrokeTransparency = 0.6
    textLabel.TextStrokeColor3 = color or CONFIG.Theme.accent
end

-- ---------- SNAPSHOT (to restore defaults) ----------
local snapshot = {
    lighting = {},
    particles = {},
    decals = {},
    partReflectance = {},
    terrain = {},
    quality = nil,
    taken = false
}

local function takeSnapshot()
    if snapshot.taken then return end
    snapshot.taken = true
    pcall(function()
        snapshot.lighting.GlobalShadows = Lighting.GlobalShadows
        snapshot.lighting.FogEnd = Lighting.FogEnd
        snapshot.lighting.Brightness = Lighting.Brightness
        snapshot.lighting.OutdoorAmbient = Lighting.OutdoorAmbient
    end)
    for _, cname in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect","BlurEffect"}) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff then
            snapshot.lighting[cname] = {}
            pcall(function() snapshot.lighting[cname].Enabled = eff.Enabled end)
            pcall(function()
                if eff:IsA("BloomEffect") then
                    snapshot.lighting[cname].Intensity = eff.Intensity
                    snapshot.lighting[cname].Size = eff.Size
                elseif eff:IsA("ColorCorrectionEffect") then
                    snapshot.lighting[cname].Brightness = eff.Brightness
                    snapshot.lighting[cname].Contrast = eff.Contrast
                    snapshot.lighting[cname].Saturation = eff.Saturation
                elseif eff:IsA("SunRaysEffect") then
                    snapshot.lighting[cname].Intensity = eff.Intensity
                    snapshot.lighting[cname].Spread = eff.Spread
                elseif eff:IsA("DepthOfFieldEffect") then
                    snapshot.lighting[cname].InFocusRadius = eff.InFocusRadius
                    snapshot.lighting[cname].FocusDistance = eff.FocusDistance
                elseif eff:IsA("BlurEffect") then
                    snapshot.lighting[cname].Size = eff.Size
                end
            end)
        end
    end
    local count = 0
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            snapshot.particles[inst] = inst.Enabled
        elseif inst:IsA("Decal") then
            snapshot.decals[inst] = inst.Transparency
        elseif inst:IsA("BasePart") then
            if count < 200 then
                snapshot.partReflectance[inst] = inst.Reflectance
                count = count + 1
            end
        end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then
        snapshot.terrain.WaterWaveSize = Terrain.WaterWaveSize
        snapshot.terrain.WaterWaveSpeed = Terrain.WaterWaveSpeed
        snapshot.terrain.WaterReflectance = Terrain.WaterReflectance
        snapshot.terrain.WaterTransparency = Terrain.WaterTransparency
    end
    pcall(function() snapshot.quality = settings() and settings().Rendering and settings().Rendering.QualityLevel end)
end

local function restoreSnapshot()
    pcall(function()
        if snapshot.quality and settings() and settings().Rendering then
            settings().Rendering.QualityLevel = snapshot.quality
        end
    end)
    pcall(function()
        if snapshot.lighting.GlobalShadows ~= nil then Lighting.GlobalShadows = snapshot.lighting.GlobalShadows end
        if snapshot.lighting.FogEnd ~= nil then Lighting.FogEnd = snapshot.lighting.FogEnd end
        if snapshot.lighting.Brightness ~= nil then Lighting.Brightness = snapshot.lighting.Brightness end
        if snapshot.lighting.OutdoorAmbient ~= nil then Lighting.OutdoorAmbient = snapshot.lighting.OutdoorAmbient end
    end)
    for inst, enabled in pairs(snapshot.particles) do
        if inst and inst.Parent then pcall(function() inst.Enabled = enabled end) end
    end
    for d, t in pairs(snapshot.decals) do
        if d and d.Parent then pcall(function() d.Transparency = t end) end
    end
    for p, r in pairs(snapshot.partReflectance) do
        if p and p.Parent then pcall(function() p.Reflectance = r end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain and snapshot.terrain.WaterWaveSize ~= nil then
        pcall(function()
            Terrain.WaterWaveSize = snapshot.terrain.WaterWaveSize
            Terrain.WaterWaveSpeed = snapshot.terrain.WaterWaveSpeed
            Terrain.WaterReflectance = snapshot.terrain.WaterReflectance
            Terrain.WaterTransparency = snapshot.terrain.WaterTransparency
        end)
    end
    for cname, props in pairs(snapshot.lighting) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff and type(props) == "table" then
            pcall(function()
                if props.Enabled ~= nil then eff.Enabled = props.Enabled end
                if eff:IsA("BloomEffect") then
                    if props.Intensity ~= nil then eff.Intensity = props.Intensity end
                    if props.Size ~= nil then eff.Size = props.Size end
                elseif eff:IsA("ColorCorrectionEffect") then
                    if props.Brightness ~= nil then eff.Brightness = props.Brightness end
                    if props.Contrast ~= nil then eff.Contrast = props.Contrast end
                    if props.Saturation ~= nil then eff.Saturation = props.Saturation end
                elseif eff:IsA("SunRaysEffect") then
                    if props.Intensity ~= nil then eff.Intensity = props.Intensity end
                    if props.Spread ~= nil then eff.Spread = props.Spread end
                elseif eff:IsA("DepthOfFieldEffect") then
                    if props.InFocusRadius ~= nil then eff.InFocusRadius = props.InFocusRadius end
                    if props.FocusDistance ~= nil then eff.FocusDistance = props.FocusDistance end
                elseif eff:IsA("BlurEffect") then
                    if props.Size ~= nil then eff.Size = props.Size end
                end
            end)
        end
    end
end

-- ---------- POST PROCESS HELP (safe creator) ----------
local function getOrCreate(name)
    local success, eff = pcall(function()
        local existing = Lighting:FindFirstChildOfClass(name)
        if existing then return existing end
        local n = Instance.new(name)
        n.Name = name .. "_Venus"
        n.Parent = Lighting
        return n
    end)
    if success then return eff end
    return nil
end

-- ---------- SHADER PRESETS ----------
local function shaderCinematic()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 1.6 bloom.Size = 28 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.04 cc.Contrast = 0.18 cc.Saturation = 0.06 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.28 sun.Spread = 0.36 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = true dof.InFocusRadius = 6 dof.FocusDistance = 120 end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = false blur.Size = 1 end) end
    pcall(function() Lighting.Brightness = 2 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(210,200,220) end)
end

local function shaderDreamy()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 1.9 bloom.Size = 36 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.07 cc.Contrast = 0.1 cc.Saturation = 0.22 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.3 sun.Spread = 0.44 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = true dof.InFocusRadius = 10 dof.FocusDistance = 160 end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = true blur.Size = 1.6 end) end
    pcall(function() Lighting.Brightness = 2.3 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(235,215,240) end)
end

local function shaderVivid()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 2.2 bloom.Size = 22 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.03 cc.Contrast = 0.28 cc.Saturation = 0.32 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.2 sun.Spread = 0.24 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = false end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = false end) end
    pcall(function() Lighting.Brightness = 2 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(240,230,210) end)
end

local function shaderOff()
    for _, cname in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect","BlurEffect"}) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff then pcall(function() eff.Enabled = false end) end
    end
    restoreSnapshot()
end

-- ---------- FPS BOOSTS ----------
local function basicBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 10 end end)
    pcall(function() Lighting.GlobalShadows = true Lighting.Brightness = 1 Lighting.FogEnd = 1e6 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") and inst.Rate > 20 then
            pcall(function() inst.Enabled = false end)
        elseif inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst.Enabled = false end)
        end
    end
end

local function balancedBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 5 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 1 Lighting.FogEnd = 1e5 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then
            pcall(function() inst.Transparency = math.max(0.8, inst.Transparency) end)
        end
    end
    local touched = 0
    for _, p in ipairs(Workspace:GetDescendants()) do
        if p:IsA("BasePart") then
            pcall(function() p.Reflectance = 0 end)
            touched = touched + 1
            if touched >= 200 then break end
        end
    end
end

local function aggressiveBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 2 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 0.8 Lighting.FogEnd = 9e4 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then pcall(function() inst.Transparency = math.max(0.9, inst.Transparency) end) end
        if inst:IsA("BasePart") then pcall(function() inst.Reflectance = 0 end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then pcall(function() Terrain.WaterWaveSize = 0 Terrain.WaterWaveSpeed = 0 Terrain.WaterReflectance = 0 Terrain.WaterTransparency = 0 end) end
end

local function ultraBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 1 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 0.6 Lighting.FogEnd = 9e4 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then pcall(function() inst.Transparency = 1 end) end
        if inst:IsA("BasePart") then pcall(function() inst.Reflectance = 0 end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then pcall(function() Terrain.WaterWaveSize = 0 Terrain.WaterWaveSpeed = 0 Terrain.WaterReflectance = 0 Terrain.WaterTransparency = 0 end) end
end

-- ---------- UI BUILD ----------
local gui = Instance.new("ScreenGui")
gui.Name = "VenusHubGui_v2"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = playerGui end)

local launcher = Instance.new("Frame")
launcher.Name = "VenusLauncher"
launcher.Size = UDim2.new(0, CONFIG.CircleSize, 0, CONFIG.CircleSize)
launcher.Position = UDim2.new(0, 18, 0.5, -CONFIG.CircleSize/2)
launcher.BackgroundColor3 = CONFIG.Theme.panel
launcher.BorderSizePixel = 0
launcher.Parent = gui
makeRounded(launcher, CONFIG.CircleSize/2)

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, CONFIG.Theme.accent), ColorSequenceKeypoint.new(1, CONFIG.Theme.lightAccent) })
gradient.Rotation = 30
gradient.Parent = launcher

local chibi = Instance.new("ImageLabel")
chibi.Name = "Chibi"
chibi.Size = UDim2.new(1, -8, 1, -8)
chibi.Position = UDim2.new(0, 4, 0, 4)
chibi.BackgroundTransparency = 1
chibi.ScaleType = Enum.ScaleType.Crop
chibi.Parent = launcher
makeRounded(chibi, (CONFIG.CircleSize-8)/2)

local chibiLabel = Instance.new("TextLabel")
chibiLabel.Size = UDim2.new(1,0,1,0)
chibiLabel.BackgroundTransparency = 1
chibiLabel.Text = string.sub(CONFIG.LogoText or "V",1,1)
chibiLabel.Font = Enum.Font.GothamBlack
chibiLabel.TextSize = 28
chibiLabel.TextColor3 = CONFIG.Theme.text
chibiLabel.Parent = chibi
addGlow(chibiLabel, CONFIG.Theme.lightAccent)

local hoverGlow = Instance.new("UIStroke")
hoverGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
hoverGlow.Color = CONFIG.Theme.lightAccent
hoverGlow.Thickness = 2
hoverGlow.Parent = launcher
hoverGlow.Transparency = 0.85

local panel = Instance.new("Frame")
panel.Name = "VenusPanel"
panel.Size = UDim2.new(0, 420, 0, 460)
panel.Position = UDim2.new(0, 18 + CONFIG.CircleSize + 12, 0.5, -230)
panel.BackgroundColor3 = Color3.fromRGB(12,8,18)
panel.BorderSizePixel = 0
panel.Parent = gui
panel.Visible = false
makeRounded(panel, 12)

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,64)
header.BackgroundTransparency = 1
header.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.7,0,1,0)
title.Position = UDim2.new(0,16,0,0)
title.BackgroundTransparency = 1
title.Text = CONFIG.LogoText
title.Font = Enum.Font.GothamBold
title.TextSize = 28
title.TextColor3 = CONFIG.Theme.lightAccent
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header
addGlow(title, CONFIG.Theme.lightAccent)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0.3, -24, 1, 0)
subtitle.Position = UDim2.new(0.7, 8, 0, 0)
subtitle.BackgroundTransparency = 1
subtitle.Text = CONFIG.AuthorText
subtitle.Font = Enum.Font.SourceSans
subtitle.TextSize = 14
subtitle.TextColor3 = CONFIG.Theme.muted
subtitle.TextXAlignment = Enum.TextXAlignment.Right
subtitle.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -32, 1, -88)
body.Position = UDim2.new(0,16,0,72)
body.BackgroundTransparency = 1
body.Parent = panel

local uilist = Instance.new("UIListLayout")
uilist.Parent = body
uilist.SortOrder = Enum.SortOrder.LayoutOrder
uilist.Padding = UDim.new(0, 10)

local function makeRow(labelText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,44)
    row.BackgroundTransparency = 1
    row.Parent = body
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.64,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 16
    lbl.TextColor3 = CONFIG.Theme.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    local control = Instance.new("Frame")
    control.Size = UDim2.new(0.36,0,1,0)
    control.BackgroundTransparency = 1
    control.Position = UDim2.new(0.64,8,0,0)
    control.Parent = row
    return row, lbl, control
end

-- Presets row
local presetRow, _, presetControl = makeRow("FPS Boost Presets")
local presetsFrame = Instance.new("Frame")
presetsFrame.Size = UDim2.new(1,0,1,0)
presetsFrame.BackgroundTransparency = 1
presetsFrame.Parent = presetControl
local hLayout = Instance.new("UIListLayout")
hLayout.Parent = presetsFrame
hLayout.FillDirection = Enum.FillDirection.Horizontal
hLayout.Padding = UDim.new(0,8)
hLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local function smallRoundButton(text, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0,92,0,36)
    b.BackgroundColor3 = color or CONFIG.Theme.accent
    b.Text = text
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Parent = presetsFrame
    makeRounded(b, 18)
    return b
end

local btnCons = smallRoundButton("Conservative", Color3.fromRGB(90,80,120))
local btnBal = smallRoundButton("Balanced", Color3.fromRGB(110,60,180))
local btnAgg = smallRoundButton("Aggressive", Color3.fromRGB(160,56,255))
local btnUltra = smallRoundButton("Ultra", Color3.fromRGB(220,120,255))

-- Shader presets row
local shaderRow, _, shaderControl = makeRow("Shader Presets")
local shaderFrame = Instance.new("Frame")
shaderFrame.Size = UDim2.new(1,0,1,0)
shaderFrame.BackgroundTransparency = 1
shaderFrame.Parent = shaderControl
local shaderLayout = Instance.new("UIListLayout")
shaderLayout.Parent = shaderFrame
shaderLayout.FillDirection = Enum.FillDirection.Horizontal
shaderLayout.Padding = UDim.new(0,8)
shaderLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local sCine = smallRoundButton("Cinematic")
local sDream = smallRoundButton("Dreamy")
local sVivid = smallRoundButton("Vivid")
local sOff = smallRoundButton("Off", Color3.fromRGB(80,80,80))

-- Utilities row: Reset
local utilRow, _, utilControl = makeRow("Utilities")
local utilFram
local function takeSnapshot()
    if snapshot.taken then return end
    snapshot.taken = true
    pcall(function()
        snapshot.lighting.GlobalShadows = Lighting.GlobalShadows
        snapshot.lighting.FogEnd = Lighting.FogEnd
        snapshot.lighting.Brightness = Lighting.Brightness
        snapshot.lighting.OutdoorAmbient = Lighting.OutdoorAmbient
    end)
    for _, cname in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect","BlurEffect"}) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff then
            snapshot.lighting[cname] = {}
            pcall(function() snapshot.lighting[cname].Enabled = eff.Enabled end)
            pcall(function()
                if eff:IsA("BloomEffect") then
                    snapshot.lighting[cname].Intensity = eff.Intensity
                    snapshot.lighting[cname].Size = eff.Size
                elseif eff:IsA("ColorCorrectionEffect") then
                    snapshot.lighting[cname].Brightness = eff.Brightness
                    snapshot.lighting[cname].Contrast = eff.Contrast
                    snapshot.lighting[cname].Saturation = eff.Saturation
                elseif eff:IsA("SunRaysEffect") then
                    snapshot.lighting[cname].Intensity = eff.Intensity
                    snapshot.lighting[cname].Spread = eff.Spread
                elseif eff:IsA("DepthOfFieldEffect") then
                    snapshot.lighting[cname].InFocusRadius = eff.InFocusRadius
                    snapshot.lighting[cname].FocusDistance = eff.FocusDistance
                elseif eff:IsA("BlurEffect") then
                    snapshot.lighting[cname].Size = eff.Size
                end
            end)
        end
    end
    local count = 0
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            snapshot.particles[inst] = inst.Enabled
        elseif inst:IsA("Decal") then
            snapshot.decals[inst] = inst.Transparency
        elseif inst:IsA("BasePart") then
            if count < 200 then
                snapshot.partReflectance[inst] = inst.Reflectance
                count = count + 1
            end
        end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then
        snapshot.terrain.WaterWaveSize = Terrain.WaterWaveSize
        snapshot.terrain.WaterWaveSpeed = Terrain.WaterWaveSpeed
        snapshot.terrain.WaterReflectance = Terrain.WaterReflectance
        snapshot.terrain.WaterTransparency = Terrain.WaterTransparency
    end
    pcall(function() snapshot.quality = settings() and settings().Rendering and settings().Rendering.QualityLevel end)
end

local function restoreSnapshot()
    pcall(function()
        if snapshot.quality and settings() and settings().Rendering then
            settings().Rendering.QualityLevel = snapshot.quality
        end
    end)
    pcall(function()
        if snapshot.lighting.GlobalShadows ~= nil then Lighting.GlobalShadows = snapshot.lighting.GlobalShadows end
        if snapshot.lighting.FogEnd ~= nil then Lighting.FogEnd = snapshot.lighting.FogEnd end
        if snapshot.lighting.Brightness ~= nil then Lighting.Brightness = snapshot.lighting.Brightness end
        if snapshot.lighting.OutdoorAmbient ~= nil then Lighting.OutdoorAmbient = snapshot.lighting.OutdoorAmbient end
    end)
    for inst, enabled in pairs(snapshot.particles) do
        if inst and inst.Parent then pcall(function() inst.Enabled = enabled end) end
    end
    for d, t in pairs(snapshot.decals) do
        if d and d.Parent then pcall(function() d.Transparency = t end) end
    end
    for p, r in pairs(snapshot.partReflectance) do
        if p and p.Parent then pcall(function() p.Reflectance = r end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain and snapshot.terrain.WaterWaveSize ~= nil then
        pcall(function()
            Terrain.WaterWaveSize = snapshot.terrain.WaterWaveSize
            Terrain.WaterWaveSpeed = snapshot.terrain.WaterWaveSpeed
            Terrain.WaterReflectance = snapshot.terrain.WaterReflectance
            Terrain.WaterTransparency = snapshot.terrain.WaterTransparency
        end)
    end
    for cname, props in pairs(snapshot.lighting) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff and type(props) == "table" then
            pcall(function()
                if props.Enabled ~= nil then eff.Enabled = props.Enabled end
                if eff:IsA("BloomEffect") then
                    if props.Intensity ~= nil then eff.Intensity = props.Intensity end
                    if props.Size ~= nil then eff.Size = props.Size end
                elseif eff:IsA("ColorCorrectionEffect") then
                    if props.Brightness ~= nil then eff.Brightness = props.Brightness end
                    if props.Contrast ~= nil then eff.Contrast = props.Contrast end
                    if props.Saturation ~= nil then eff.Saturation = props.Saturation end
                elseif eff:IsA("SunRaysEffect") then
                    if props.Intensity ~= nil then eff.Intensity = props.Intensity end
                    if props.Spread ~= nil then eff.Spread = props.Spread end
                elseif eff:IsA("DepthOfFieldEffect") then
                    if props.InFocusRadius ~= nil then eff.InFocusRadius = props.InFocusRadius end
                    if props.FocusDistance ~= nil then eff.FocusDistance = props.FocusDistance end
                elseif eff:IsA("BlurEffect") then
                    if props.Size ~= nil then eff.Size = props.Size end
                end
            end)
        end
    end
end

-- ---------- POST PROCESS HELP (safe creator) ----------
local function getOrCreate(name)
    local success, eff = pcall(function()
        local existing = Lighting:FindFirstChildOfClass(name)
        if existing then return existing end
        local n = Instance.new(name)
        n.Name = name .. "_Venus"
        n.Parent = Lighting
        return n
    end)
    if success then return eff end
    return nil
end

-- ---------- SHADER PRESETS ----------
local function shaderCinematic()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 1.6 bloom.Size = 28 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.04 cc.Contrast = 0.18 cc.Saturation = 0.06 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.28 sun.Spread = 0.36 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = true dof.InFocusRadius = 6 dof.FocusDistance = 120 end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = false blur.Size = 1 end) end
    pcall(function() Lighting.Brightness = 2 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(210,200,220) end)
end

local function shaderDreamy()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 1.9 bloom.Size = 36 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.07 cc.Contrast = 0.1 cc.Saturation = 0.22 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.3 sun.Spread = 0.44 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = true dof.InFocusRadius = 10 dof.FocusDistance = 160 end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = true blur.Size = 1.6 end) end
    pcall(function() Lighting.Brightness = 2.3 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(235,215,240) end)
end

local function shaderVivid()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 2.2 bloom.Size = 22 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.03 cc.Contrast = 0.28 cc.Saturation = 0.32 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.2 sun.Spread = 0.24 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = false end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = false end) end
    pcall(function() Lighting.Brightness = 2 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(240,230,210) end)
end

local function shaderOff()
    for _, cname in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect","BlurEffect"}) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff then pcall(function() eff.Enabled = false end) end
    end
    restoreSnapshot()
end

-- ---------- FPS BOOSTS ----------
local function basicBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 10 end end)
    pcall(function() Lighting.GlobalShadows = true Lighting.Brightness = 1 Lighting.FogEnd = 1e6 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") and inst.Rate > 20 then
            pcall(function() inst.Enabled = false end)
        elseif inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst.Enabled = false end)
        end
    end
end

local function balancedBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 5 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 1 Lighting.FogEnd = 1e5 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then
            pcall(function() inst.Transparency = math.max(0.8, inst.Transparency) end)
        end
    end
    local touched = 0
    for _, p in ipairs(Workspace:GetDescendants()) do
        if p:IsA("BasePart") then
            pcall(function() p.Reflectance = 0 end)
            touched = touched + 1
            if touched >= 200 then break end
        end
    end
end

local function aggressiveBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 2 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 0.8 Lighting.FogEnd = 9e4 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then pcall(function() inst.Transparency = math.max(0.9, inst.Transparency) end) end
        if inst:IsA("BasePart") then pcall(function() inst.Reflectance = 0 end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then pcall(function() Terrain.WaterWaveSize = 0 Terrain.WaterWaveSpeed = 0 Terrain.WaterReflectance = 0 Terrain.WaterTransparency = 0 end) end
end

local function ultraBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 1 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 0.6 Lighting.FogEnd = 9e4 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then pcall(function() inst.Transparency = 1 end) end
        if inst:IsA("BasePart") then pcall(function() inst.Reflectance = 0 end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then pcall(function() Terrain.WaterWaveSize = 0 Terrain.WaterWaveSpeed = 0 Terrain.WaterReflectance = 0 Terrain.WaterTransparency = 0 end) end
end

-- ---------- UI BUILD ----------
local gui = Instance.new("ScreenGui")
gui.Name = "VenusHubGui_v2"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = playerGui end)

local launcher = Instance.new("Frame")
launcher.Name = "VenusLauncher"
launcher.Size = UDim2.new(0, CONFIG.CircleSize, 0, CONFIG.CircleSize)
launcher.Position = UDim2.new(0, 18, 0.5, -CONFIG.CircleSize/2)
launcher.BackgroundColor3 = CONFIG.Theme.panel
launcher.BorderSizePixel = 0
launcher.Parent = gui
makeRounded(launcher, CONFIG.CircleSize/2)

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, CONFIG.Theme.accent), ColorSequenceKeypoint.new(1, CONFIG.Theme.lightAccent) })
gradient.Rotation = 30
gradient.Parent = launcher

local chibi = Instance.new("ImageLabel")
chibi.Name = "Chibi"
chibi.Size = UDim2.new(1, -8, 1, -8)
chibi.Position = UDim2.new(0, 4, 0, 4)
chibi.BackgroundTransparency = 1
chibi.ScaleType = Enum.ScaleType.Crop
chibi.Parent = launcher
makeRounded(chibi, (CONFIG.CircleSize-8)/2)

local chibiLabel = Instance.new("TextLabel")
chibiLabel.Size = UDim2.new(1,0,1,0)
chibiLabel.BackgroundTransparency = 1
chibiLabel.Text = string.sub(CONFIG.LogoText or "V",1,1)
chibiLabel.Font = Enum.Font.GothamBlack
chibiLabel.TextSize = 28
chibiLabel.TextColor3 = CONFIG.Theme.text
chibiLabel.Parent = chibi
addGlow(chibiLabel, CONFIG.Theme.lightAccent)

local hoverGlow = Instance.new("UIStroke")
hoverGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
hoverGlow.Color = CONFIG.Theme.lightAccent
hoverGlow.Thickness = 2
hoverGlow.Parent = launcher
hoverGlow.Transparency = 0.85

local panel = Instance.new("Frame")
panel.Name = "VenusPanel"
panel.Size = UDim2.new(0, 420, 0, 460)
panel.Position = UDim2.new(0, 18 + CONFIG.CircleSize + 12, 0.5, -230)
panel.BackgroundColor3 = Color3.fromRGB(12,8,18)
panel.BorderSizePixel = 0
panel.Parent = gui
panel.Visible = false
makeRounded(panel, 12)

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,64)
header.BackgroundTransparency = 1
header.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.7,0,1,0)
title.Position = UDim2.new(0,16,0,0)
title.BackgroundTransparency = 1
title.Text = CONFIG.LogoText
title.Font = Enum.Font.GothamBold
title.TextSize = 28
title.TextColor3 = CONFIG.Theme.lightAccent
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header
addGlow(title, CONFIG.Theme.lightAccent)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0.3, -24, 1, 0)
subtitle.Position = UDim2.new(0.7, 8, 0, 0)
subtitle.BackgroundTransparency = 1
subtitle.Text = CONFIG.AuthorText
subtitle.Font = Enum.Font.SourceSans
subtitle.TextSize = 14
subtitle.TextColor3 = CONFIG.Theme.muted
subtitle.TextXAlignment = Enum.TextXAlignment.Right
subtitle.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -32, 1, -88)
body.Position = UDim2.new(0,16,0,72)
body.BackgroundTransparency = 1
body.Parent = panel

local uilist = Instance.new("UIListLayout")
uilist.Parent = body
uilist.SortOrder = Enum.SortOrder.LayoutOrder
uilist.Padding = UDim.new(0, 10)

local function makeRow(labelText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,44)
    row.BackgroundTransparency = 1
    row.Parent = body
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.64,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 16
    lbl.TextColor3 = CONFIG.Theme.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    local control = Instance.new("Frame")
    control.Size = UDim2.new(0.36,0,1,0)
    control.BackgroundTransparency = 1
    control.Position = UDim2.new(0.64,8,0,0)
    control.Parent = row
    return row, lbl, control
end

-- Presets row
local presetRow, _, presetControl = makeRow("FPS Boost Presets")
local presetsFrame = Instance.new("Frame")
presetsFrame.Size = UDim2.new(1,0,1,0)
presetsFrame.BackgroundTransparency = 1
presetsFrame.Parent = presetControl
local hLayout = Instance.new("UIListLayout")
hLayout.Parent = presetsFrame
hLayout.FillDirection = Enum.FillDirection.Horizontal
hLayout.Padding = UDim.new(0,8)
hLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local function smallRoundButton(text, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0,92,0,36)
    b.BackgroundColor3 = color or CONFIG.Theme.accent
    b.Text = text
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Parent = presetsFrame
    makeRounded(b, 18)
    return b
end

local btnCons = smallRoundButton("Conservative", Color3.fromRGB(90,80,120))
local btnBal = smallRoundButton("Balanced", Color3.fromRGB(110,60,180))
local btnAgg = smallRoundButton("Aggressive", Color3.fromRGB(160,56,255))
local btnUltra = smallRoundButton("Ultra", Color3.fromRGB(220,120,255))

-- Shader presets row
local shaderRow, _, shaderControl = makeRow("Shader Presets")
local shaderFrame = Instance.new("Frame")
shaderFrame.Size = UDim2.new(1,0,1,0)
shaderFrame.BackgroundTransparency = 1
shaderFrame.Parent = shaderControl
local shaderLayout = Instance.new("UIListLayout")
shaderLayout.Parent = shaderFrame
shaderLayout.FillDirection = Enum.FillDirection.Horizontal
shaderLayout.Padding = UDim.new(0,8)
shaderLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local sCine = smallRoundButton("Cinematic")
local sDream = smallRoundButton("Dreamy")
local sVivid = smallRoundButton("Vivid")
local sOff = smallRoundButton("Off", Color3.fromRGB(80,80,80))

-- Utilities row: Reset
local utilRow, _, utilControl = makeRow("Utilities")
local utilFram-- Venus Hub v2 (Studio-safe LocalScript)
-- Full version (UI + Shader presets + FPS Boost) — Place under StarterPlayer > StarterPlayerScripts
-- Script by bao9002 (adapted & safety-wrapped)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

-- ---------- CONFIG ----------
local CONFIG = {
    Theme = {
        bg = Color3.fromRGB(16,16,20),
        panel = Color3.fromRGB(28,16,48),
        accent = Color3.fromRGB(158,56,255),
        lightAccent = Color3.fromRGB(200,120,255),
        text = Color3.fromRGB(240,240,250),
        muted = Color3.fromRGB(170,160,170),
    },
    CircleSize = 64,
    UseChibiFromAttribute = true,
    LogoText = "Venus",
    AuthorText = "Script by bao9002",
}

-- ---------- HELPERS ----------
local function safeCall(fn, ...)
    local ok, res = pcall(fn, ...)
    return ok, res
end

local function makeRounded(frame, radius)
    local uic = Instance.new("UICorner")
    uic.CornerRadius = UDim.new(0, radius or 8)
    uic.Parent = frame
    return uic
end

local function addGlow(textLabel, color)
    textLabel.TextStrokeTransparency = 0.6
    textLabel.TextStrokeColor3 = color or CONFIG.Theme.accent
end

-- ---------- SNAPSHOT (to restore defaults) ----------
local snapshot = {
    lighting = {},
    particles = {},
    decals = {},
    partReflectance = {},
    terrain = {},
    quality = nil,
    taken = false
}

local function takeSnapshot()
    if snapshot.taken then return end
    snapshot.taken = true
    pcall(function()
        snapshot.lighting.GlobalShadows = Lighting.GlobalShadows
        snapshot.lighting.FogEnd = Lighting.FogEnd
        snapshot.lighting.Brightness = Lighting.Brightness
        snapshot.lighting.OutdoorAmbient = Lighting.OutdoorAmbient
    end)
    for _, cname in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect","BlurEffect"}) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff then
            snapshot.lighting[cname] = {}
            pcall(function() snapshot.lighting[cname].Enabled = eff.Enabled end)
            pcall(function()
                if eff:IsA("BloomEffect") then
                    snapshot.lighting[cname].Intensity = eff.Intensity
                    snapshot.lighting[cname].Size = eff.Size
                elseif eff:IsA("ColorCorrectionEffect") then
                    snapshot.lighting[cname].Brightness = eff.Brightness
                    snapshot.lighting[cname].Contrast = eff.Contrast
                    snapshot.lighting[cname].Saturation = eff.Saturation
                elseif eff:IsA("SunRaysEffect") then
                    snapshot.lighting[cname].Intensity = eff.Intensity
                    snapshot.lighting[cname].Spread = eff.Spread
                elseif eff:IsA("DepthOfFieldEffect") then
                    snapshot.lighting[cname].InFocusRadius = eff.InFocusRadius
                    snapshot.lighting[cname].FocusDistance = eff.FocusDistance
                elseif eff:IsA("BlurEffect") then
                    snapshot.lighting[cname].Size = eff.Size
                end
            end)
        end
    end
    local count = 0
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            snapshot.particles[inst] = inst.Enabled
        elseif inst:IsA("Decal") then
            snapshot.decals[inst] = inst.Transparency
        elseif inst:IsA("BasePart") then
            if count < 200 then
                snapshot.partReflectance[inst] = inst.Reflectance
                count = count + 1
            end
        end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then
        snapshot.terrain.WaterWaveSize = Terrain.WaterWaveSize
        snapshot.terrain.WaterWaveSpeed = Terrain.WaterWaveSpeed
        snapshot.terrain.WaterReflectance = Terrain.WaterReflectance
        snapshot.terrain.WaterTransparency = Terrain.WaterTransparency
    end
    pcall(function() snapshot.quality = settings() and settings().Rendering and settings().Rendering.QualityLevel end)
end

local function restoreSnapshot()
    pcall(function()
        if snapshot.quality and settings() and settings().Rendering then
            settings().Rendering.QualityLevel = snapshot.quality
        end
    end)
    pcall(function()
        if snapshot.lighting.GlobalShadows ~= nil then Lighting.GlobalShadows = snapshot.lighting.GlobalShadows end
        if snapshot.lighting.FogEnd ~= nil then Lighting.FogEnd = snapshot.lighting.FogEnd end
        if snapshot.lighting.Brightness ~= nil then Lighting.Brightness = snapshot.lighting.Brightness end
        if snapshot.lighting.OutdoorAmbient ~= nil then Lighting.OutdoorAmbient = snapshot.lighting.OutdoorAmbient end
    end)
    for inst, enabled in pairs(snapshot.particles) do
        if inst and inst.Parent then pcall(function() inst.Enabled = enabled end) end
    end
    for d, t in pairs(snapshot.decals) do
        if d and d.Parent then pcall(function() d.Transparency = t end) end
    end
    for p, r in pairs(snapshot.partReflectance) do
        if p and p.Parent then pcall(function() p.Reflectance = r end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain and snapshot.terrain.WaterWaveSize ~= nil then
        pcall(function()
            Terrain.WaterWaveSize = snapshot.terrain.WaterWaveSize
            Terrain.WaterWaveSpeed = snapshot.terrain.WaterWaveSpeed
            Terrain.WaterReflectance = snapshot.terrain.WaterReflectance
            Terrain.WaterTransparency = snapshot.terrain.WaterTransparency
        end)
    end
    for cname, props in pairs(snapshot.lighting) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff and type(props) == "table" then
            pcall(function()
                if props.Enabled ~= nil then eff.Enabled = props.Enabled end
                if eff:IsA("BloomEffect") then
                    if props.Intensity ~= nil then eff.Intensity = props.Intensity end
                    if props.Size ~= nil then eff.Size = props.Size end
                elseif eff:IsA("ColorCorrectionEffect") then
                    if props.Brightness ~= nil then eff.Brightness = props.Brightness end
                    if props.Contrast ~= nil then eff.Contrast = props.Contrast end
                    if props.Saturation ~= nil then eff.Saturation = props.Saturation end
                elseif eff:IsA("SunRaysEffect") then
                    if props.Intensity ~= nil then eff.Intensity = props.Intensity end
                    if props.Spread ~= nil then eff.Spread = props.Spread end
                elseif eff:IsA("DepthOfFieldEffect") then
                    if props.InFocusRadius ~= nil then eff.InFocusRadius = props.InFocusRadius end
                    if props.FocusDistance ~= nil then eff.FocusDistance = props.FocusDistance end
                elseif eff:IsA("BlurEffect") then
                    if props.Size ~= nil then eff.Size = props.Size end
                end
            end)
        end
    end
end

-- ---------- POST PROCESS HELP (safe creator) ----------
local function getOrCreate(name)
    local success, eff = pcall(function()
        local existing = Lighting:FindFirstChildOfClass(name)
        if existing then return existing end
        local n = Instance.new(name)
        n.Name = name .. "_Venus"
        n.Parent = Lighting
        return n
    end)
    if success then return eff end
    return nil
end

-- ---------- SHADER PRESETS ----------
local function shaderCinematic()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 1.6 bloom.Size = 28 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.04 cc.Contrast = 0.18 cc.Saturation = 0.06 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.28 sun.Spread = 0.36 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = true dof.InFocusRadius = 6 dof.FocusDistance = 120 end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = false blur.Size = 1 end) end
    pcall(function() Lighting.Brightness = 2 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(210,200,220) end)
end

local function shaderDreamy()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 1.9 bloom.Size = 36 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.07 cc.Contrast = 0.1 cc.Saturation = 0.22 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.3 sun.Spread = 0.44 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = true dof.InFocusRadius = 10 dof.FocusDistance = 160 end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = true blur.Size = 1.6 end) end
    pcall(function() Lighting.Brightness = 2.3 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(235,215,240) end)
end

local function shaderVivid()
    takeSnapshot()
    local bloom = getOrCreate("BloomEffect"); if bloom then pcall(function() bloom.Enabled = true bloom.Intensity = 2.2 bloom.Size = 22 end) end
    local cc = getOrCreate("ColorCorrectionEffect"); if cc then pcall(function() cc.Enabled = true cc.Brightness = 0.03 cc.Contrast = 0.28 cc.Saturation = 0.32 end) end
    local sun = getOrCreate("SunRaysEffect"); if sun then pcall(function() sun.Enabled = true sun.Intensity = 0.2 sun.Spread = 0.24 end) end
    local dof = getOrCreate("DepthOfFieldEffect"); if dof then pcall(function() dof.Enabled = false end) end
    local blur = getOrCreate("BlurEffect"); if blur then pcall(function() blur.Enabled = false end) end
    pcall(function() Lighting.Brightness = 2 Lighting.GlobalShadows = true Lighting.OutdoorAmbient = Color3.fromRGB(240,230,210) end)
end

local function shaderOff()
    for _, cname in ipairs({"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect","BlurEffect"}) do
        local eff = Lighting:FindFirstChildOfClass(cname)
        if eff then pcall(function() eff.Enabled = false end) end
    end
    restoreSnapshot()
end

-- ---------- FPS BOOSTS ----------
local function basicBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 10 end end)
    pcall(function() Lighting.GlobalShadows = true Lighting.Brightness = 1 Lighting.FogEnd = 1e6 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") and inst.Rate > 20 then
            pcall(function() inst.Enabled = false end)
        elseif inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst.Enabled = false end)
        end
    end
end

local function balancedBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 5 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 1 Lighting.FogEnd = 1e5 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then
            pcall(function() inst.Transparency = math.max(0.8, inst.Transparency) end)
        end
    end
    local touched = 0
    for _, p in ipairs(Workspace:GetDescendants()) do
        if p:IsA("BasePart") then
            pcall(function() p.Reflectance = 0 end)
            touched = touched + 1
            if touched >= 200 then break end
        end
    end
end

local function aggressiveBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 2 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 0.8 Lighting.FogEnd = 9e4 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then pcall(function() inst.Transparency = math.max(0.9, inst.Transparency) end) end
        if inst:IsA("BasePart") then pcall(function() inst.Reflectance = 0 end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then pcall(function() Terrain.WaterWaveSize = 0 Terrain.WaterWaveSpeed = 0 Terrain.WaterReflectance = 0 Terrain.WaterTransparency = 0 end) end
end

local function ultraBoost()
    takeSnapshot()
    pcall(function() if settings() and settings().Rendering then settings().Rendering.QualityLevel = 1 end end)
    pcall(function() Lighting.GlobalShadows = false Lighting.Brightness = 0.6 Lighting.FogEnd = 9e4 end)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
            pcall(function() inst:Clear(); inst.Enabled = false end)
        end
        if inst:IsA("Decal") then pcall(function() inst.Transparency = 1 end) end
        if inst:IsA("BasePart") then pcall(function() inst.Reflectance = 0 end) end
    end
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if Terrain then pcall(function() Terrain.WaterWaveSize = 0 Terrain.WaterWaveSpeed = 0 Terrain.WaterReflectance = 0 Terrain.WaterTransparency = 0 end) end
end

-- ---------- UI BUILD ----------
local gui = Instance.new("ScreenGui")
gui.Name = "VenusHubGui_v2"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = playerGui end)

local launcher = Instance.new("Frame")
launcher.Name = "VenusLauncher"
launcher.Size = UDim2.new(0, CONFIG.CircleSize, 0, CONFIG.CircleSize)
launcher.Position = UDim2.new(0, 18, 0.5, -CONFIG.CircleSize/2)
launcher.BackgroundColor3 = CONFIG.Theme.panel
launcher.BorderSizePixel = 0
launcher.Parent = gui
makeRounded(launcher, CONFIG.CircleSize/2)

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, CONFIG.Theme.accent), ColorSequenceKeypoint.new(1, CONFIG.Theme.lightAccent) })
gradient.Rotation = 30
gradient.Parent = launcher

local chibi = Instance.new("ImageLabel")
chibi.Name = "Chibi"
chibi.Size = UDim2.new(1, -8, 1, -8)
chibi.Position = UDim2.new(0, 4, 0, 4)
chibi.BackgroundTransparency = 1
chibi.ScaleType = Enum.ScaleType.Crop
chibi.Parent = launcher
makeRounded(chibi, (CONFIG.CircleSize-8)/2)

local chibiLabel = Instance.new("TextLabel")
chibiLabel.Size = UDim2.new(1,0,1,0)
chibiLabel.BackgroundTransparency = 1
chibiLabel.Text = string.sub(CONFIG.LogoText or "V",1,1)
chibiLabel.Font = Enum.Font.GothamBlack
chibiLabel.TextSize = 28
chibiLabel.TextColor3 = CONFIG.Theme.text
chibiLabel.Parent = chibi
addGlow(chibiLabel, CONFIG.Theme.lightAccent)

local hoverGlow = Instance.new("UIStroke")
hoverGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
hoverGlow.Color = CONFIG.Theme.lightAccent
hoverGlow.Thickness = 2
hoverGlow.Parent = launcher
hoverGlow.Transparency = 0.85

local panel = Instance.new("Frame")
panel.Name = "VenusPanel"
panel.Size = UDim2.new(0, 420, 0, 460)
panel.Position = UDim2.new(0, 18 + CONFIG.CircleSize + 12, 0.5, -230)
panel.BackgroundColor3 = Color3.fromRGB(12,8,18)
panel.BorderSizePixel = 0
panel.Parent = gui
panel.Visible = false
makeRounded(panel, 12)

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,64)
header.BackgroundTransparency = 1
header.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.7,0,1,0)
title.Position = UDim2.new(0,16,0,0)
title.BackgroundTransparency = 1
title.Text = CONFIG.LogoText
title.Font = Enum.Font.GothamBold
title.TextSize = 28
title.TextColor3 = CONFIG.Theme.lightAccent
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header
addGlow(title, CONFIG.Theme.lightAccent)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0.3, -24, 1, 0)
subtitle.Position = UDim2.new(0.7, 8, 0, 0)
subtitle.BackgroundTransparency = 1
subtitle.Text = CONFIG.AuthorText
subtitle.Font = Enum.Font.SourceSans
subtitle.TextSize = 14
subtitle.TextColor3 = CONFIG.Theme.muted
subtitle.TextXAlignment = Enum.TextXAlignment.Right
subtitle.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -32, 1, -88)
body.Position = UDim2.new(0,16,0,72)
body.BackgroundTransparency = 1
body.Parent = panel

local uilist = Instance.new("UIListLayout")
uilist.Parent = body
uilist.SortOrder = Enum.SortOrder.LayoutOrder
uilist.Padding = UDim.new(0, 10)

local function makeRow(labelText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,44)
    row.BackgroundTransparency = 1
    row.Parent = body
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.64,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 16
    lbl.TextColor3 = CONFIG.Theme.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    local control = Instance.new("Frame")
    control.Size = UDim2.new(0.36,0,1,0)
    control.BackgroundTransparency = 1
    control.Position = UDim2.new(0.64,8,0,0)
    control.Parent = row
    return row, lbl, control
end

-- Presets row
local presetRow, _, presetControl = makeRow("FPS Boost Presets")
local presetsFrame = Instance.new("Frame")
presetsFrame.Size = UDim2.new(1,0,1,0)
presetsFrame.BackgroundTransparency = 1
presetsFrame.Parent = presetControl
local hLayout = Instance.new("UIListLayout")
hLayout.Parent = presetsFrame
hLayout.FillDirection = Enum.FillDirection.Horizontal
hLayout.Padding = UDim.new(0,8)
hLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local function smallRoundButton(text, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0,92,0,36)
    b.BackgroundColor3 = color or CONFIG.Theme.accent
    b.Text = text
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Parent = presetsFrame
    makeRounded(b, 18)
    return b
end

local btnCons = smallRoundButton("Conservative", Color3.fromRGB(90,80,120))
local btnBal = smallRoundButton("Balanced", Color3.fromRGB(110,60,180))
local btnAgg = smallRoundButton("Aggressive", Color3.fromRGB(160,56,255))
local btnUltra = smallRoundButton("Ultra", Color3.fromRGB(220,120,255))

-- Shader presets row
local shaderRow, _, shaderControl = makeRow("Shader Presets")
local shaderFrame = Instance.new("Frame")
shaderFrame.Size = UDim2.new(1,0,1,0)
shaderFrame.BackgroundTransparency = 1
shaderFrame.Parent = shaderControl
local shaderLayout = Instance.new("UIListLayout")
shaderLayout.Parent = shaderFrame
shaderLayout.FillDirection = Enum.FillDirection.Horizontal
shaderLayout.Padding = UDim.new(0,8)
shaderLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local sCine = smallRoundButton("Cinematic")
local sDream = smallRoundButton("Dreamy")
local sVivid = smallRoundButton("Vivid")
local sOff = smallRoundButton("Off", Color3.fromRGB(80,80,80))

-- Utilities row: Reset
local utilRow, _, utilControl = makeRow("Utilities")
local utilFram
