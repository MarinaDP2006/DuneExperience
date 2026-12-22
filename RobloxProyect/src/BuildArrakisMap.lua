--!nocheck
-- DUNE EXPERIENCE | ARRakis world rebuild v2
-- Run once from Roblox Studio > View > Command Bar while the place is in EDIT mode.
-- This script rebuilds only the art layer. It preserves ArrakisFoundation, faction SpawnLocations,
-- ArrakisActivities, NPC systems, remotes, prompts and the existing gameplay scripts.
-- Re-running it replaces only the folder "ArtPass_02" and the known old visual placeholders.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Terrain = Workspace:WaitForChild("Terrain")

local foundation = Workspace:FindFirstChild("ArrakisFoundation")
assert(foundation and foundation:IsA("BasePart"), "Dune Experience: falta Workspace.ArrakisFoundation")

local map = Workspace:FindFirstChild("ArrakisMap")
if not map then
    map = Instance.new("Folder")
    map.Name = "ArrakisMap"
    map.Parent = Workspace
end

local sx, sz = foundation.Size.X, foundation.Size.Z
local span = math.min(sx, sz)
local ox, oz = foundation.Position.X, foundation.Position.Z
local floorY = foundation.Position.Y + foundation.Size.Y * 0.5
local scale = span / 2048
local function u(value) return value * scale end
local function v(x, z, y)
    return Vector3.new(ox + x * sx, y or floorY, oz + z * sz)
end

-- Palette: Arrakis sand / basalt / aged sandstone, with restrained faction accents.
local C = {
    sand = Color3.fromRGB(193, 151, 94),
    sandLight = Color3.fromRGB(218, 180, 119),
    sandShade = Color3.fromRGB(145, 105, 68),
    sandstone = Color3.fromRGB(157, 121, 86),
    sandstoneLight = Color3.fromRGB(190, 151, 109),
    stone = Color3.fromRGB(94, 83, 72),
    stoneLight = Color3.fromRGB(125, 108, 91),
    basalt = Color3.fromRGB(54, 53, 51),
    dark = Color3.fromRGB(25, 27, 28),
    metal = Color3.fromRGB(63, 65, 64),
    metalLight = Color3.fromRGB(107, 104, 93),
    blackGlass = Color3.fromRGB(16, 20, 21),
    red = Color3.fromRGB(154, 43, 36),
    redGlow = Color3.fromRGB(232, 65, 39),
    atreides = Color3.fromRGB(57, 91, 112),
    gold = Color3.fromRGB(186, 150, 88),
    fremen = Color3.fromRGB(76, 91, 68),
    water = Color3.fromRGB(44, 85, 91),
    green = Color3.fromRGB(58, 89, 59),
    greenLight = Color3.fromRGB(94, 119, 70),
}

local function makePart(parent, name, size, cf, color, material, shape, transparency, canCollide)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Material = material or Enum.Material.Sandstone
    p.Color = color or C.sandstone
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Transparency = transparency or 0
    p.CanCollide = canCollide ~= false
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function block(parent, name, size, pos, color, material, yaw, transparency, canCollide)
    return makePart(parent, name, size, CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), 0),
        color, material, nil, transparency, canCollide)
end

local function wedge(parent, name, size, pos, color, material, yaw, pitch, roll)
    local p = Instance.new("WedgePart")
    p.Name = name
    p.Size = size
    p.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(pitch or 0), math.rad(yaw or 0), math.rad(roll or 0))
    p.Anchored = true
    p.Material = material or Enum.Material.Slate
    p.Color = color or C.stone
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function cylinder(parent, name, size, pos, color, material, yaw, transparency, canCollide)
    -- Part cylinders run along local X. Swap X/Y and rotate 90 degrees so the
    -- requested size is the visible world-space bounding box (vertical columns,
    -- flat cistern rims and landing-pad discs all use the same helper).
    local localSize = Vector3.new(size.Y, size.X, size.Z)
    local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), 0) * CFrame.Angles(0, 0, math.rad(90))
    return makePart(parent, name, localSize, cf,
        color, material or Enum.Material.Metal, Enum.PartType.Cylinder, transparency, canCollide)
end

local function beamBetween(parent, name, a, b, thickness, color, material, transparency, canCollide)
    local delta = b - a
    local mid = (a + b) * 0.5
    return makePart(parent, name, Vector3.new(thickness, thickness, delta.Magnitude),
        CFrame.lookAt(mid, b), color, material, nil, transparency, canCollide)
end

local function addGlow(parent, name, pos, color, range, brightness)
    local bulb = makePart(parent, name, Vector3.new(u(2), u(2), u(2)),
        CFrame.new(pos), color, Enum.Material.Neon, Enum.PartType.Ball, 0, false)
    local light = Instance.new("PointLight")
    light.Color = color
    light.Range = u(range)
    light.Brightness = brightness
    light.Shadows = false
    light.Parent = bulb
    return bulb
end

local function addSurfaceText(part, text, color, face)
    local gui = Instance.new("SurfaceGui")
    gui.Name = "Inscripcion"
    gui.Face = face or Enum.NormalId.Front
    gui.LightInfluence = 0.25
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 24
    gui.Parent = part
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or C.sandLight
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui
end

local function makeMarker(parent, name, title, pos)
    local marker = parent:FindFirstChild("Marcador de zona")
    if not marker or not marker:IsA("BasePart") then
        marker = makePart(parent, "Marcador de zona", Vector3.new(1, 1, 1),
            CFrame.new(pos + Vector3.new(0, u(3), 0)), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, nil, 1, false)
    else
        marker.Position = pos + Vector3.new(0, u(3), 0)
        marker.Transparency = 1
        marker.CanCollide = false
    end
    parent:SetAttribute("Region", title)
    local billboard = marker:FindFirstChild("Nombre de zona")
    if not billboard then
        billboard = Instance.new("BillboardGui")
        billboard.Name = "Nombre de zona"
        billboard.Size = UDim2.fromOffset(250, 42)
        billboard.StudsOffset = Vector3.new(0, u(16), 0)
        billboard.MaxDistance = u(950)
        billboard.AlwaysOnTop = false
        billboard.Adornee = marker
        billboard.Parent = marker
        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundColor3 = C.dark
        label.BackgroundTransparency = 0.22
        label.TextColor3 = C.sandLight
        label.Text = title
        label.Font = Enum.Font.GothamBold
        label.TextScaled = true
        label.Parent = billboard
    else
        local label = billboard:FindFirstChildWhichIsA("TextLabel", true)
        if label then label.Text = title end
    end
    return marker
end

local function getZone(zones, name, title, pos)
    local zone = zones:FindFirstChild(name)
    if not zone then
        zone = Instance.new("Model")
        zone.Name = name
        zone.Parent = zones
    end
    -- Remove geometry from the rough visual pass, but keep the invisible gameplay marker.
    for _, item in ipairs(zone:GetDescendants()) do
        if item:IsA("BasePart") and item.Name ~= "Marcador de zona" then
            item:Destroy()
        end
    end
    makeMarker(zone, name, title, pos)
    return zone
end

local function clearOldDunes()
    -- Removes the exact 18 terrain mounds made by the previous low-quality visual pass.
    local center = v(0.35, -0.03, floorY)
    for i = 1, 18 do
        local angle = i * 2.399
        local spread = span * (0.03 + (i % 5) * 0.032)
        local radius = span * (0.052 + (i % 3) * 0.012)
        local oldCenter = center + Vector3.new(math.cos(angle) * spread, radius * 0.28, math.sin(angle) * spread)
        Terrain:FillBall(oldCenter, radius + u(6), Enum.Material.Air)
    end
    -- Re-establishes the continuous sand bed over the full original foundation.
    Terrain:FillBlock(CFrame.new(ox, floorY - u(38), oz),
        Vector3.new(sx, u(76), sz), Enum.Material.Sand)
end

-- Start by deleting only this script's previous art folder.
local previousArt = map:FindFirstChild("ArtPass_02")
if previousArt then previousArt:Destroy() end

-- Remove named placeholder objects from the old script; functional folders and spawns remain.
for _, child in ipairs(map:GetChildren()) do
    if child.Name == "Playa de Arrakis" or child.Name == "Dunas esculpidas" or child.Name == "Rocas escenicas"
        or child.Name:match("^Duna %d+$") or child.Name:match("^Aguja rocosa") then
        child:Destroy()
    end
end

for _, item in ipairs(map:GetDescendants()) do
    if item.Name == "Recolector de especia" or item.Name == "Pata recolector" then
        item:Destroy()
    end
end

local zones = map:FindFirstChild("Zonas del plan")
if not zones then
    zones = Instance.new("Folder")
    zones.Name = "Zonas del plan"
    zones.Parent = map
end

-- Preserve the actual respawn objects and remove only the old hut/block shells.
local campSpawns = {}
for _, faction in ipairs({"Fremen", "Atreides", "Harkonnen"}) do
    local camp = map:FindFirstChild(faction)
    if not camp then
        camp = Instance.new("Model")
        camp.Name = faction
        camp.Parent = map
    end
    local spawn
    for _, item in ipairs(camp:GetDescendants()) do
        if item:IsA("SpawnLocation") then
            spawn = item
            break
        end
    end
    if not spawn then
        spawn = Instance.new("SpawnLocation")
        spawn.Name = "Spawn " .. faction
        spawn.Size = Vector3.new(u(14), u(1), u(14))
        spawn.Anchored = true
        spawn.Neutral = false
        spawn:SetAttribute("Faction", faction)
        spawn.Parent = camp
    end
    campSpawns[faction] = {Model = camp, Spawn = spawn}
    for _, item in ipairs(camp:GetDescendants()) do
        if item:IsA("BasePart") and item ~= spawn and not item:FindFirstChildWhichIsA("ProximityPrompt", true) then
            item:Destroy()
        end
    end
end

clearOldDunes()

local art = Instance.new("Folder")
art.Name = "ArtPass_02"
art.Parent = map

local artZones = Instance.new("Folder")
artZones.Name = "Regiones artisticas"
artZones.Parent = art

local artBases = Instance.new("Folder")
artBases.Name = "Bases de faccion"
artBases.Parent = art

-- Region coordinates match the existing map UI and mission scripts.
local P = {
    Hagga = v(-0.25, -0.34),
    Arrakeen = v(0.12, -0.34),
    Sietch = v(-0.36, -0.06),
    Carthag = v(-0.34, 0.19),
    Erg = v(0.35, -0.03),
    Caladan = v(0.31, 0.34),
    Refuge = v(0.12, 0.34),
    Basin = v(-0.24, 0.31),
    Spine = v(0.02, -0.03),
}

local zHagga = getZone(zones, "CuencaHagga", "CUENCA DE HAGGA", P.Hagga)
local zArrakeen = getZone(zones, "Arrakeen", "ARRAKEEN", P.Arrakeen)
local zSietch = getZone(zones, "SietchTabr", "SIETCH TABR", P.Sietch)
local zCarthag = getZone(zones, "PuebloHarko", "PUEBLO HARKO / CARTHAG", P.Carthag)
local zErg = getZone(zones, "DesiertoProfundo", "DESIERTO PROFUNDO", P.Erg)
local zCaladan = getZone(zones, "Caladan", "CALADAN - SEDE ATREIDES", P.Caladan)
local zRefuge = getZone(zones, "RefugiosDesierto", "REFUGIOS DEL DESIERTO", P.Refuge)
local zShield = getZone(zones, "MurallaEscudo", "MURALLA ESCUDO", v(0.45, 0.03))

-- A readable, continuous geology: a diagonal mountain spine separates the city from the Erg.
local function duneRidge(center, length, radius, direction)
    local steps = 7
    for i = 1, steps do
        local t = (i - 1) / (steps - 1)
        local offset = (t - 0.5) * length
        local pos = center + Vector3.new(direction.X * offset, radius * (0.24 + 0.05 * math.sin(t * math.pi)), direction.Z * offset)
        local localRadius = radius * (0.78 + 0.22 * math.sin(t * math.pi))
        Terrain:FillBall(pos, localRadius, Enum.Material.Sand)
    end
end

-- Deep Erg dunes form long wind-shaped ridges, not isolated balls.
duneRidge(v(0.34, -0.06, floorY), u(570), u(118), Vector3.new(0.85, 0, 0.52))
duneRidge(v(0.36, 0.04, floorY), u(500), u(92), Vector3.new(0.72, 0, -0.69))
duneRidge(v(0.20, 0.02, floorY), u(430), u(72), Vector3.new(0.93, 0, 0.36))
duneRidge(v(0.40, -0.19, floorY), u(360), u(68), Vector3.new(0.55, 0, 0.83))

-- Low sand swells lead from the open basin into the central escarpment.
duneRidge(v(-0.04, 0.14, floorY), u(420), u(74), Vector3.new(0.64, 0, -0.77))
duneRidge(v(0.07, 0.22, floorY), u(330), u(62), Vector3.new(0.8, 0, -0.6))

-- Basalt spine: overlapping terrain volumes plus faceted cliff faces along the ridge.
for i = 1, 9 do
    local t = (i - 1) / 8
    local pos = v(-0.08 + t * 0.37, 0.18 - t * 0.43, floorY + u(18 + (i % 3) * 8))
    local radius = u(72 + (i % 4) * 13)
    Terrain:FillBall(pos, radius, Enum.Material.Rock)
end

local function rockCluster(parent, center, width, height, depth, seed)
    local rng = Random.new(seed)
    for i = 1, 7 do
        local x = rng:NextNumber(-0.48, 0.48) * width
        local z = rng:NextNumber(-0.48, 0.48) * depth
        local h = height * rng:NextNumber(0.38, 1)
        local w = width * rng:NextNumber(0.16, 0.38)
        local d = depth * rng:NextNumber(0.18, 0.42)
        local pos = center + Vector3.new(x, h * 0.38, z)
        wedge(parent, "Estrato erosionado", Vector3.new(w, h, d), pos,
            i % 2 == 0 and C.stone or C.stoneLight, Enum.Material.Slate,
            rng:NextNumber(0, 360), rng:NextNumber(-9, 9), rng:NextNumber(-12, 12))
    end
    for i = 1, 4 do
        local x = rng:NextNumber(-0.45, 0.45) * width
        local z = rng:NextNumber(-0.45, 0.45) * depth
        local layer = block(parent, "Banda de sedimentacion",
            Vector3.new(width * rng:NextNumber(0.2, 0.46), u(3 + i), depth * rng:NextNumber(0.2, 0.4)),
            center + Vector3.new(x, height * (0.18 + i * 0.14), z),
            i % 2 == 0 and C.stoneLight or C.sandShade, Enum.Material.Sandstone,
            rng:NextNumber(-18, 18), 0, false)
    end
end

-- Shield Wall is a continuous horseshoe of canyon walls, leaving two natural passes.
local shieldAngles = {}
for i = 1, 22 do
    local angle = math.rad(30 + i * 13.8)
    local x = math.cos(angle) * sx * 0.455
    local z = math.sin(angle) * sz * 0.455
    local pos = Vector3.new(ox + x, floorY, oz + z)
    local width = u(105 + (i % 4) * 32)
    local height = u(140 + (i % 5) * 28)
    Terrain:FillBall(pos + Vector3.new(0, height * 0.34, 0), math.max(width, height * 0.58), Enum.Material.Rock)
    rockCluster(zShield, pos, width, height, u(92 + (i % 3) * 24), 900 + i)
end

-- Hagga Basin: a broad impact bowl with concentric sediment rims and a mineral floor.
-- Carve only the upper ground layer, leaving the lower bedrock intact.
Terrain:FillBall(P.Hagga + Vector3.new(0, u(132), 0), u(150), Enum.Material.Air)
Terrain:FillBall(P.Hagga + Vector3.new(0, u(-82), 0), u(64), Enum.Material.Sand)
for ring = 1, 3 do
    local radius = u(154 + ring * 31)
    for i = 1, 24 do
        local a = i * math.pi * 2 / 24
        local h = u(24 + (i % 5) * 6 + ring * 6)
        local p = P.Hagga + Vector3.new(math.cos(a) * radius, h * 0.35, math.sin(a) * radius)
        wedge(zHagga, "Anillo de la cuenca", Vector3.new(u(54 + (i % 3) * 18), h, u(32 + (i % 4) * 12)),
            p, ring == 2 and C.stoneLight or C.stone, Enum.Material.Slate, math.deg(-a), 0, 4)
    end
end
local mineral = cylinder(zHagga, "Lecho mineral", Vector3.new(u(12), u(178), u(178)),
    P.Hagga + Vector3.new(0, u(3), 0), Color3.fromRGB(96, 123, 123), Enum.Material.Glass, 0, 0.12, false)
addGlow(zHagga, "Filamento mineral", P.Hagga + Vector3.new(0, u(8), 0),
    Color3.fromRGB(113, 173, 165), 52, 0.7)

-- A layered Brutalist tower, used for Arrakeen, Caladan and the faction keeps.
local function steppedKeep(parent, name, center, width, depth, height, stone, accent, yaw)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = parent
    local levels = 5
    for i = 1, levels do
        local t = (i - 1) / (levels - 1)
        local w = width * (1 - 0.48 * t)
        local d = depth * (1 - 0.42 * t)
        local h = height / levels * 0.92
        local y = h * 0.5 + (i - 1) * (height / levels)
        block(model, "Masa brutalista", Vector3.new(w, h, d),
            center + Vector3.new(0, y, 0), i % 2 == 0 and stone or C.sandstone, Enum.Material.Sandstone, yaw)
        block(model, "Cornisa corrida", Vector3.new(w * 1.045, u(4), d * 1.045),
            center + Vector3.new(0, y + h * 0.46, 0), accent or C.gold, Enum.Material.Slate, yaw, 0, false)
    end

    -- Deep recessed windows, deliberately sparse and vertical.
    local faceY = height * 0.45
    for side = -1, 1, 2 do
        for row = 1, 3 do
            for col = -1, 1 do
                local x = col * width * 0.19
                local y = faceY + row * height * 0.12
                local z = side * (depth * 0.505)
                block(model, "Ventana profunda", Vector3.new(width * 0.055, height * 0.095, u(2.2)),
                    center + Vector3.new(x, y, z), C.blackGlass, Enum.Material.Basalt, yaw, 0, false)
            end
        end
    end

    -- Side buttresses and angular shoulders.
    for side = -1, 1, 2 do
        for n = 1, 3 do
            local x = side * (width * (0.5 + n * 0.055))
            wedge(model, "Contrafuerte", Vector3.new(width * 0.18, height * 0.58, depth * 0.22),
                center + Vector3.new(x, height * 0.29, 0), stone, Enum.Material.Slate, yaw, 0, side * -7)
        end
    end

    local crown = block(model, "Torre de coronacion", Vector3.new(width * 0.16, height * 0.18, depth * 0.16),
        center + Vector3.new(0, height * 1.02, 0), stone, Enum.Material.Sandstone, yaw)
    for i = 1, 4 do
        local a = (i - 1) * math.pi / 2
        local fin = wedge(model, "Aleta de coronacion", Vector3.new(width * 0.07, height * 0.25, depth * 0.09),
            center + Vector3.new(math.cos(a) * width * 0.13, height * 1.12, math.sin(a) * depth * 0.13),
            accent or C.gold, Enum.Material.Metal, math.deg(-a))
    end
    return model
end

local function arch(parent, center, width, height, depth, stone, accent, prefix)
    local colW = width * 0.14
    block(parent, prefix .. " - Jamba izquierda", Vector3.new(colW, height * 0.78, depth),
        center + Vector3.new(-width * 0.43, height * 0.39, 0), stone, Enum.Material.Sandstone)
    block(parent, prefix .. " - Jamba derecha", Vector3.new(colW, height * 0.78, depth),
        center + Vector3.new(width * 0.43, height * 0.39, 0), stone, Enum.Material.Sandstone)
    block(parent, prefix .. " - Dintel", Vector3.new(width, height * 0.22, depth),
        center + Vector3.new(0, height * 0.84, 0), accent or stone, Enum.Material.Slate)
    wedge(parent, prefix .. " - Hombro izquierdo", Vector3.new(width * 0.24, height * 0.34, depth),
        center + Vector3.new(-width * 0.27, height * 0.77, 0), stone, Enum.Material.Slate)
    wedge(parent, prefix .. " - Hombro derecho", Vector3.new(width * 0.24, height * 0.34, depth),
        center + Vector3.new(width * 0.27, height * 0.77, 0), stone, Enum.Material.Slate, 180)
end

-- Arrakeen: immense stone citadel, stepped palace, inhabited terraces and ornithopter port.
do
    local city = Instance.new("Model")
    city.Name = "Arrakeen - Ciudad Imperial"
    city.Parent = zArrakeen
    local c = P.Arrakeen + Vector3.new(0, 0, u(18))
    block(city, "Explanada principal", Vector3.new(u(490), u(4), u(390)),
        c + Vector3.new(0, u(2), u(32)), C.sandShade, Enum.Material.Sandstone)
    block(city, "Patio del palacio", Vector3.new(u(250), u(3), u(210)),
        c + Vector3.new(0, u(4), -u(18)), C.sandstoneLight, Enum.Material.Sandstone)

    steppedKeep(city, "Palacio de Arrakeen", c + Vector3.new(0, u(4), -u(58)),
        u(220), u(174), u(158), C.sandstone, C.gold, 0)
    steppedKeep(city, "Torre oeste", c + Vector3.new(-u(154), u(3), -u(24)),
        u(88), u(84), u(106), C.sandstoneLight, C.gold, -8)
    steppedKeep(city, "Torre este", c + Vector3.new(u(154), u(3), -u(24)),
        u(88), u(84), u(106), C.sandstoneLight, C.gold, 8)
    arch(city, c + Vector3.new(0, u(3), u(68)), u(100), u(70), u(18), C.sandstone, C.gold, "Puerta imperial")

    -- A ceremonial stair runs from the port to the palace forecourt.
    for i = 1, 12 do
        local z = u(104 + i * 10)
        local y = u(3 + i * 2.2)
        block(city, "Escalinata ceremonial", Vector3.new(u(74), u(3), u(12)),
            c + Vector3.new(0, y, z), i % 2 == 0 and C.sandstoneLight or C.sandstone, Enum.Material.Sandstone)
    end

    -- Low residential terraces give the skyline a dense city edge, not isolated towers.
    for row = 1, 3 do
        for col = -3, 3 do
            local x = col * u(68)
            local z = u(198 + row * 52)
            local h = u(26 + ((row + math.abs(col)) % 3) * 8)
            block(city, "Vivienda de arenisca", Vector3.new(u(55), h, u(42)),
                c + Vector3.new(x, h * 0.5, z), row % 2 == 0 and C.sandstoneLight or C.sandstone, Enum.Material.Sandstone, col * 2)
            block(city, "Alero de sombra", Vector3.new(u(61), u(3), u(47)),
                c + Vector3.new(x, h + u(1), z), C.stone, Enum.Material.Slate, col * 2, 0, false)
        end
    end

    -- Ornithopter landing apron with protected hangars and flight beacons.
    local apron = c + Vector3.new(u(330), u(1), u(80))
    block(city, "Puerto de ornitopteros", Vector3.new(u(290), u(3), u(220)),
        apron, C.stone, Enum.Material.Concrete, 0)
    for i = 1, 4 do
        local x = (i - 2.5) * u(66)
        block(city, "Linea de atraque", Vector3.new(u(2), u(0.4), u(158)),
            apron + Vector3.new(x, u(2), 0), C.gold, Enum.Material.Metal, 0, 0, false)
        addGlow(city, "Baliza de puerto", apron + Vector3.new(x, u(6), -u(88)),
            C.gold, 26, 0.65)
    end
    for i = 1, 2 do
        local x = (i == 1 and -1 or 1) * u(150)
        local hangar = apron + Vector3.new(x, u(1), -u(4))
        block(city, "Hangar de vuelo", Vector3.new(u(68), u(36), u(86)),
            hangar + Vector3.new(0, u(18), 0), C.sandstone, Enum.Material.Sandstone)
        block(city, "Boca de hangar", Vector3.new(u(42), u(25), u(2)),
            hangar + Vector3.new(0, u(13), u(44)), C.blackGlass, Enum.Material.Basalt, 0, 0, false)
        for side = -1, 1, 2 do
            wedge(city, "Aleta de hangar", Vector3.new(u(18), u(42), u(82)),
                hangar + Vector3.new(side * u(38), u(12), 0), C.stone, Enum.Material.Slate, side * 4)
        end
    end

    -- Atreides presence in Arrakeen: a walled embassy adjoining the imperial district.
    local embassy = c + Vector3.new(-u(340), 0, u(190))
    block(city, "Embajada Atreides - patio", Vector3.new(u(165), u(3), u(144)),
        embassy, C.stone, Enum.Material.Slate)
    steppedKeep(city, "Embajada Atreides", embassy + Vector3.new(0, u(2), -u(8)),
        u(100), u(90), u(86), C.stone, C.gold, 0)
    for i = -1, 1 do
        block(city, "Estandarte Atreides", Vector3.new(u(2), u(40), u(1)),
            embassy + Vector3.new(i * u(58), u(24), u(70)), C.atreides, Enum.Material.Fabric, 0, 0, false)
    end
end

-- Sietch Tabr: a carved cliff settlement, a broad cave mouth and a communal interior.
do
    local c = P.Sietch
    local cliff = c + Vector3.new(0, u(20), 0)
    for i = 1, 8 do
        local x = (i - 4.5) * u(92)
        local h = u(115 + (i % 3) * 26)
        wedge(zSietch, "Pared de roca excavada", Vector3.new(u(122), h, u(105)),
            cliff + Vector3.new(x, h * 0.30, -u(22)), i % 2 == 0 and C.stone or C.stoneLight,
            Enum.Material.Slate, (i % 2 == 0 and 5 or -5), 2, 0)
    end
    -- Recessed entrance, layered stone frame and a black tunnel mouth.
    block(zSietch, "Boca oscura del Sietch", Vector3.new(u(130), u(82), u(4)),
        c + Vector3.new(0, u(42), -u(82)), C.dark, Enum.Material.Basalt, 0, 0, false)
    arch(zSietch, c + Vector3.new(0, u(4), -u(90)), u(174), u(98), u(28),
        C.stone, C.sandstoneLight, "Gran entrada Fremen")
    arch(zSietch, c + Vector3.new(0, u(4), -u(74)), u(142), u(78), u(16),
        C.sandShade, C.stoneLight, "Arco interior")
    block(zSietch, "Sala comun - suelo", Vector3.new(u(270), u(4), u(210)),
        c + Vector3.new(0, u(2), u(94)), C.stone, Enum.Material.Slate)
    for i = 1, 8 do
        local a = i * math.pi / 4
        local p = c + Vector3.new(math.cos(a) * u(115), u(17), u(94) + math.sin(a) * u(80))
        cylinder(zSietch, "Columna de sala", Vector3.new(u(12), u(44), u(12)), p,
            C.sandstone, Enum.Material.Sandstone, 0)
    end
    -- Water cisterns and wind catchers.
    for i = 1, 3 do
        local x = (i - 2) * u(65)
        cylinder(zSietch, "Deposito de agua", Vector3.new(u(42), u(34), u(42)),
            c + Vector3.new(x, u(18), u(220)), C.water, Enum.Material.Metal, 0, 0.08, true)
        cylinder(zSietch, "Borde del deposito", Vector3.new(u(46), u(5), u(46)),
            c + Vector3.new(x, u(36), u(220)), C.metalLight, Enum.Material.Metal, 0)
        block(zSietch, "Torre de ventilacion", Vector3.new(u(16), u(68), u(16)),
            c + Vector3.new(x, u(36), -u(170)), C.stone, Enum.Material.Slate)
        wedge(zSietch, "Toma de aire", Vector3.new(u(40), u(22), u(30)),
            c + Vector3.new(x, u(78), -u(170)), C.sandstone, Enum.Material.Sandstone)
    end
    -- Small dwellings embedded in the cliff face.
    for row = 1, 2 do
        for col = -2, 2 do
            local x = col * u(72)
            local y = u(28 + row * 35)
            block(zSietch, "Habitacion tallada", Vector3.new(u(48), u(28), u(22)),
                c + Vector3.new(x, y, -u(54)), C.sandShade, Enum.Material.Sandstone)
            block(zSietch, "Entrada de habitacion", Vector3.new(u(14), u(18), u(1)),
                c + Vector3.new(x, y - u(4), -u(66)), C.blackGlass, Enum.Material.Basalt, 0, 0, false)
        end
    end
end

-- Carthag / Pueblo Harko: black industrial capital, ribbed domes, machinery and red beacons.
do
    local c = P.Carthag
    block(zCarthag, "Plataforma industrial", Vector3.new(u(520), u(5), u(430)),
        c + Vector3.new(0, u(2), 0), C.basalt, Enum.Material.Basalt)
    -- Main fortress and ribbed foundry domes.
    steppedKeep(zCarthag, "Palacio industrial Harkonnen", c + Vector3.new(0, u(3), -u(45)),
        u(210), u(178), u(132), C.metal, C.red, 0)
    for dome = 1, 3 do
        local x = (dome - 2) * u(145)
        local basePos = c + Vector3.new(x, u(8), u(140))
        cylinder(zCarthag, "Zocalo de cupula", Vector3.new(u(74), u(68), u(74)),
            basePos, C.metal, Enum.Material.Metal, 0)
        local shell = makePart(zCarthag, "Cupula estriada", Vector3.new(u(72), u(42), u(72)),
            CFrame.new(basePos + Vector3.new(0, u(32), 0)), C.dark, Enum.Material.Metal, Enum.PartType.Ball)
        shell.CanCollide = false
        for rib = 1, 12 do
            local a = rib * math.pi * 2 / 12
            local p1 = basePos + Vector3.new(math.cos(a) * u(34), u(24), math.sin(a) * u(34))
            local p2 = basePos + Vector3.new(math.cos(a) * u(9), u(57), math.sin(a) * u(9))
            beamBetween(zCarthag, "Nervadura de cupula", p1, p2, u(4), C.metalLight, Enum.Material.Metal, 0, false)
        end
        addGlow(zCarthag, "Luz roja industrial", basePos + Vector3.new(0, u(62), 0), C.redGlow, 48, 1.2)
    end

    -- Foundry stacks with flanges and low red exhaust light.
    for i = 1, 5 do
        local x = (i - 3) * u(78)
        local h = u(120 + (i % 3) * 25)
        cylinder(zCarthag, "Chimenea de fundicion", Vector3.new(u(28), h, u(28)),
            c + Vector3.new(x, h * 0.5, -u(215)), C.dark, Enum.Material.Metal)
        for ring = 1, 4 do
            cylinder(zCarthag, "Collar de chimenea", Vector3.new(u(34), u(5), u(34)),
                c + Vector3.new(x, h * (ring / 5), -u(215)), C.metalLight, Enum.Material.Metal)
        end
        addGlow(zCarthag, "Piloto rojo de chimenea", c + Vector3.new(x, h + u(4), -u(215)),
            C.redGlow, 32, 0.8)
    end

    -- Heavy pipelines run between the plants on supports, not floating across the ground.
    for line = 1, 3 do
        local z = -u(165) + line * u(52)
        beamBetween(zCarthag, "Conducto industrial", c + Vector3.new(-u(270), u(28 + line * 10), z),
            c + Vector3.new(u(260), u(28 + line * 10), z), u(13), C.metal, Enum.Material.Metal)
        for support = -2, 2 do
            block(zCarthag, "Soporte de tuberia", Vector3.new(u(9), u(33), u(9)),
                c + Vector3.new(support * u(98), u(14), z), C.basalt, Enum.Material.Metal)
        end
    end
    -- Exterior Harkonnen checkpoint with narrow gate and wall lights.
    arch(zCarthag, c + Vector3.new(0, u(3), u(248)), u(148), u(72), u(24),
        C.basalt, C.red, "Puerta de Carthag")
    for side = -1, 1, 2 do
        addGlow(zCarthag, "Faro de acceso", c + Vector3.new(side * u(92), u(48), u(248)),
            C.redGlow, 42, 0.9)
    end
end

-- Deep Desert: broad wind-carved erg, spice field and the harvester landmark.
do
    local c = P.Erg
    -- Invisible, flat mission/trade anchor; the visible machine is built around it.
    local fieldAnchor = makePart(zErg, "Recolector de especia",
        Vector3.new(u(190), u(1), u(150)), CFrame.new(c + Vector3.new(0, u(1), 0)),
        Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, nil, 1, false)
    fieldAnchor:SetAttribute("SpiceFieldAnchor", true)

    local machine = Instance.new("Model")
    machine.Name = "Cosechadora de melange"
    machine.Parent = zErg
    local deck = c + Vector3.new(0, u(4), u(20))
    block(machine, "Bastidor de cosechadora", Vector3.new(u(116), u(18), u(66)),
        deck, C.metal, Enum.Material.Metal)
    block(machine, "Cabina acristalada", Vector3.new(u(34), u(30), u(30)),
        deck + Vector3.new(0, u(22), -u(12)), C.blackGlass, Enum.Material.Glass, 0, 0.12, true)
    for side = -1, 1, 2 do
        wedge(machine, "Brazo recolector", Vector3.new(u(90), u(17), u(24)),
            deck + Vector3.new(side * u(84), u(4), u(3)), C.metalLight, Enum.Material.Metal, side * 2)
        for i = 1, 5 do
            cylinder(machine, "Tambor de recoleccion", Vector3.new(u(18), u(8), u(8)),
                deck + Vector3.new(side * (u(60) + i * u(11)), -u(10), u(26)),
                C.gold, Enum.Material.Metal, 90)
        end
    end
    for i = 1, 4 do
        local x = (i - 2.5) * u(48)
        cylinder(machine, "Baliza cosechadora", Vector3.new(u(7), u(34), u(7)),
            deck + Vector3.new(x, u(20), -u(44)), C.red, Enum.Material.Metal)
        addGlow(machine, "Luz de maquina", deck + Vector3.new(x, u(40), -u(44)), C.gold, 30, 0.75)
    end

    -- Sandstone markers and weathered survey pylons across the open field.
    for i = 1, 9 do
        local angle = i * math.pi * 2 / 9
        local r = u(210 + (i % 3) * 42)
        local pos = c + Vector3.new(math.cos(angle) * r, u(14), math.sin(angle) * r)
        wedge(zErg, "Pilon de orientacion", Vector3.new(u(18), u(42 + (i % 3) * 12), u(18)),
            pos, C.sandstone, Enum.Material.Sandstone, math.deg(-angle))
    end
end

-- Refuge and landing area. The invisible region is what the storm script checks.
do
    local c = P.Refuge
    local bunker = c + Vector3.new(0, 0, -u(154))
    local safeVolume = makePart(zRefuge, "Refugio de tormenta",
        Vector3.new(u(88), u(30), u(88)), CFrame.new(bunker + Vector3.new(0, u(12), 0)),
        Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, nil, 1, false)
    safeVolume:SetAttribute("StormSafeZone", true)

    local landing = cylinder(zRefuge, "Plataforma de aterrizaje",
        Vector3.new(u(5), u(270), u(270)), c + Vector3.new(0, u(3), 0),
        C.stone, Enum.Material.Concrete, 0)
    landing.CanCollide = true
    for ring = 1, 3 do
        cylinder(zRefuge, "Anillo de plataforma",
            Vector3.new(u(2), u(278 - ring * 16), u(278 - ring * 16)),
            c + Vector3.new(0, u(6 + ring * 1.5), 0),
            ring == 2 and C.gold or C.metalLight, Enum.Material.Metal, 0, 0, false)
    end
    -- Storm shelter: buttressed bunker with a true opening and reinforced roof.
    block(zRefuge, "Bunker anti tormenta", Vector3.new(u(150), u(38), u(108)),
        bunker + Vector3.new(0, u(19), 0), C.sandstone, Enum.Material.Sandstone)
    block(zRefuge, "Puerta blindada", Vector3.new(u(40), u(27), u(3)),
        bunker + Vector3.new(0, u(14), u(56)), C.dark, Enum.Material.Metal, 0, 0, false)
    for side = -1, 1, 2 do
        wedge(zRefuge, "Contrafuerte de bunker", Vector3.new(u(34), u(54), u(100)),
            bunker + Vector3.new(side * u(82), u(10), 0), C.stone, Enum.Material.Slate)
        cylinder(zRefuge, "Ventilacion del refugio", Vector3.new(u(15), u(55), u(15)),
            bunker + Vector3.new(side * u(56), u(47), -u(22)), C.metal, Enum.Material.Metal)
    end
    addGlow(zRefuge, "Baliza de refugio", bunker + Vector3.new(0, u(55), 0), C.gold, 58, 0.8)
end

-- Caladan: coastal island, dark octagonal fortress, planted terraces and old stone walls.
do
    local c = P.Caladan
    -- Sea enters only the south-east quadrant; keep a dry approach from the desert.
    Terrain:FillBlock(CFrame.new(ox + sx * 0.34, floorY - u(7), oz + sz * 0.34),
        Vector3.new(sx * 0.31, u(18), sz * 0.29), Enum.Material.Water)
    Terrain:FillBall(c + Vector3.new(0, u(18), 0), u(210), Enum.Material.Rock)
    Terrain:FillBall(c + Vector3.new(0, u(25), 0), u(172), Enum.Material.Ground)

    local fortress = Instance.new("Model")
    fortress.Name = "Caladan - Fortaleza Atreides"
    fortress.Parent = zCaladan
    cylinder(fortress, "Plataforma de isla", Vector3.new(u(24), u(360), u(360)),
        c + Vector3.new(0, u(8), 0), C.stone, Enum.Material.Slate)
    local radius = u(132)
    for i = 1, 8 do
        local a = (i - 1) * math.pi / 4
        local pos = c + Vector3.new(math.cos(a) * radius, u(26), math.sin(a) * radius)
        local wall = block(fortress, "Muro octogonal", Vector3.new(u(112), u(54), u(26)),
            pos, C.stone, Enum.Material.Slate, -math.deg(a) + 90)
        block(fortress, "Camino de adarve", Vector3.new(u(118), u(4), u(31)),
            pos + Vector3.new(0, u(29), 0), C.metalLight, Enum.Material.Slate, -math.deg(a) + 90, 0, false)
        wedge(fortress, "Torreon de esquina", Vector3.new(u(34), u(94), u(34)),
            pos + Vector3.new(0, u(20), 0), C.dark, Enum.Material.Slate, math.deg(a))
    end
    steppedKeep(fortress, "Palacio costero Atreides", c + Vector3.new(0, u(18), 0),
        u(148), u(132), u(104), C.stone, C.gold, 0)
    block(fortress, "Patio central", Vector3.new(u(150), u(4), u(128)),
        c + Vector3.new(0, u(4), u(74)), C.stoneLight, Enum.Material.Slate)
    for i = 1, 12 do
        local a = i * math.pi * 2 / 12
        local tree = c + Vector3.new(math.cos(a) * u(205), u(18), math.sin(a) * u(205))
        cylinder(fortress, "Tronco costero", Vector3.new(u(9), u(44), u(9)),
            tree, Color3.fromRGB(78, 70, 53), Enum.Material.Wood)
        local canopy = makePart(fortress, "Follaje costero", Vector3.new(u(36), u(54), u(36)),
            CFrame.new(tree + Vector3.new(0, u(36), 0)), i % 2 == 0 and C.green or C.greenLight,
            Enum.Material.LeafyGrass, Enum.PartType.Ball)
        canopy.CanCollide = false
    end
    addGlow(fortress, "Faro de Caladan", c + Vector3.new(0, u(142), 0), C.gold, 80, 1.1)
end

-- The Fremen home base is embedded in Sietch Tabr, with its own plaza and safe respawn.
local function makeFremenBase()
    local entry = campSpawns.Fremen
    local spawn = entry.Spawn
    local center = P.Sietch + Vector3.new(0, 0, u(176))
    spawn.Position = center + Vector3.new(0, u(3), 0)
    spawn.CFrame = CFrame.new(spawn.Position)
    spawn.Size = Vector3.new(u(14), u(1), u(14))
    spawn.Neutral = false
    spawn:SetAttribute("Faction", "Fremen")

    local base = Instance.new("Model")
    base.Name = "Sietch Tabr - Base Fremen"
    base.Parent = artBases
    block(base, "Plaza comunal", Vector3.new(u(212), u(4), u(170)),
        center, C.stone, Enum.Material.Slate)
    arch(base, center + Vector3.new(0, u(2), -u(76)), u(110), u(76), u(20),
        C.stone, C.fremen, "Entrada del sietch")
    for i = 1, 5 do
        local x = (i - 3) * u(42)
        local h = u(26 + (i % 2) * 9)
        block(base, "Modulo excavado", Vector3.new(u(38), h, u(34)),
            center + Vector3.new(x, h * 0.5, u(76)), C.sandShade, Enum.Material.Sandstone)
        block(base, "Puerta de modulo", Vector3.new(u(12), u(19), u(2)),
            center + Vector3.new(x, u(10), u(94)), C.dark, Enum.Material.Basalt, 0, 0, false)
    end
    for i = 1, 4 do
        local x = (i - 2.5) * u(48)
        cylinder(base, "Deposito comunal", Vector3.new(u(27), u(28), u(27)),
            center + Vector3.new(x, u(15), -u(28)), C.water, Enum.Material.Metal)
    end
end

local function makeAtreidesBase()
    local entry = campSpawns.Atreides
    local spawn = entry.Spawn
    local center = P.Arrakeen + Vector3.new(-u(340), 0, u(190))
    spawn.Position = center + Vector3.new(0, u(3), 0)
    spawn.CFrame = CFrame.new(spawn.Position)
    spawn.Size = Vector3.new(u(14), u(1), u(14))
    spawn.Neutral = false
    spawn:SetAttribute("Faction", "Atreides")

    local base = Instance.new("Model")
    base.Name = "Base Atreides - Arrakeen"
    base.Parent = artBases
    block(base, "Patio Atreides", Vector3.new(u(178), u(4), u(160)),
        center, C.stone, Enum.Material.Slate)
    steppedKeep(base, "Bastion Atreides", center + Vector3.new(0, u(3), -u(24)),
        u(108), u(92), u(92), C.stone, C.gold, 0)
    arch(base, center + Vector3.new(0, u(3), u(62)), u(78), u(54), u(18),
        C.stone, C.gold, "Acceso de la casa")
    for side = -1, 1, 2 do
        block(base, "Estandarte azul", Vector3.new(u(2), u(48), u(1)),
            center + Vector3.new(side * u(68), u(28), u(68)),
            C.atreides, Enum.Material.Fabric, 0, 0, false)
        cylinder(base, "Columna dorada", Vector3.new(u(10), u(44), u(10)),
            center + Vector3.new(side * u(72), u(24), -u(42)), C.gold, Enum.Material.Metal)
    end
end

local function makeHarkonnenBase()
    local entry = campSpawns.Harkonnen
    local spawn = entry.Spawn
    local center = P.Carthag + Vector3.new(u(190), 0, u(160))
    spawn.Position = center + Vector3.new(0, u(3), 0)
    spawn.CFrame = CFrame.new(spawn.Position)
    spawn.Size = Vector3.new(u(14), u(1), u(14))
    spawn.Neutral = false
    spawn:SetAttribute("Faction", "Harkonnen")

    local base = Instance.new("Model")
    base.Name = "Garnicion Harkonnen - Carthag"
    base.Parent = artBases
    block(base, "Patio de hierro", Vector3.new(u(190), u(5), u(176)),
        center, C.basalt, Enum.Material.Basalt)
    steppedKeep(base, "Torre de mando Harkonnen", center + Vector3.new(0, u(3), -u(24)),
        u(120), u(105), u(100), C.metal, C.red, 0)
    arch(base, center + Vector3.new(0, u(3), u(75)), u(92), u(66), u(22),
        C.basalt, C.red, "Porton Harkonnen")
    for side = -1, 1, 2 do
        cylinder(base, "Pilon de la guarnicion", Vector3.new(u(18), u(76), u(18)),
            center + Vector3.new(side * u(76), u(38), -u(55)), C.dark, Enum.Material.Metal)
        addGlow(base, "Faro de guarnicion", center + Vector3.new(side * u(76), u(82), -u(55)),
            C.redGlow, 38, 0.9)
    end
end

makeFremenBase()
makeAtreidesBase()
makeHarkonnenBase()

-- Radial routes are broad, low, readable tracks. They do not cover the main architecture.
local function route(a, b, width, color)
    local delta = b - a
    local mid = (a + b) * 0.5 + Vector3.new(0, u(0.8), 0)
    local p = makePart(art, "Ruta de Arrakis", Vector3.new(width, u(1), delta.Magnitude),
        CFrame.lookAt(mid, b), color, Enum.Material.Sandstone, nil, 0.18, false)
    return p
end
route(P.Sietch, P.Hagga, u(18), C.sandShade)
route(P.Hagga, P.Arrakeen, u(22), C.sandShade)
route(P.Arrakeen, P.Erg, u(24), C.sandShade)
route(P.Arrakeen, P.Refuge, u(20), C.sandShade)
route(P.Carthag, P.Hagga, u(18), C.sandShade)
route(P.Refuge, P.Caladan, u(18), C.stoneLight)

-- A central wind-carved canyon and a natural pass through the Shield Wall.
for i = 1, 7 do
    local t = (i - 1) / 6
    local pos = v(0.20 + t * 0.25, -0.18 + t * 0.30, floorY + u(18 + i * 3))
    rockCluster(art, pos, u(126 + (i % 3) * 28), u(108 + (i % 4) * 20), u(100), 2000 + i)
end
local passPos = v(0.445, 0.02, floorY)
block(zShield, "Paso natural de la Muralla", Vector3.new(u(104), u(3), u(230)),
    passPos + Vector3.new(0, u(1), 0), C.sandShade, Enum.Material.Sandstone, -12, 0, false)

-- Environmental polish: harsh sun, long shadows, sand haze and a warm horizon.
Lighting.ClockTime = 15.15
Lighting.Brightness = 2.65
Lighting.GlobalShadows = true
Lighting.Ambient = Color3.fromRGB(104, 88, 70)
Lighting.OutdoorAmbient = Color3.fromRGB(163, 128, 88)
Lighting.FogColor = Color3.fromRGB(207, 165, 111)
Lighting.FogStart = u(700)
Lighting.FogEnd = u(3600)
Lighting.EnvironmentDiffuseScale = 0.42
Lighting.EnvironmentSpecularScale = 0.28

local atmosphere = Lighting:FindFirstChild("ArrakisAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "ArrakisAtmosphere"
atmosphere.Color = Color3.fromRGB(238, 204, 157)
atmosphere.Decay = Color3.fromRGB(121, 83, 54)
atmosphere.Density = 0.22
atmosphere.Offset = 0.08
atmosphere.Haze = 2.4
atmosphere.Glare = 0.17
atmosphere.Parent = Lighting

local correction = Lighting:FindFirstChild("ArrakisColorGrade") or Instance.new("ColorCorrectionEffect")
correction.Name = "ArrakisColorGrade"
correction.Brightness = 0.025
correction.Contrast = 0.16
correction.Saturation = -0.12
correction.TintColor = Color3.fromRGB(255, 229, 193)
correction.Parent = Lighting

local bloom = Lighting:FindFirstChild("ArrakisBloom") or Instance.new("BloomEffect")
bloom.Name = "ArrakisBloom"
bloom.Intensity = 0.18
bloom.Size = 28
bloom.Threshold = 1.65
bloom.Parent = Lighting

local sunRays = Lighting:FindFirstChild("ArrakisSunRays") or Instance.new("SunRaysEffect")
sunRays.Name = "ArrakisSunRays"
sunRays.Intensity = 0.055
sunRays.Spread = 0.8
sunRays.Parent = Lighting

-- Keep the foundation as the invisible boundary/collision reference; terrain is the visible ground.
foundation.Transparency = 1
foundation.CanCollide = false
foundation.CastShadow = false

Workspace:SetAttribute("ArrakisBuilt", true)
Workspace:SetAttribute("ArrakisArtVersion", "2.0")
print("DUNE EXPERIENCE: ArtPass_02 generado. Se conservaron los spawns y los sistemas de juego.")
print("Regiones: Cuenca de Hagga, Arrakeen, Sietch Tabr, Carthag, Erg, Refugios, Caladan y Muralla Escudo.")
