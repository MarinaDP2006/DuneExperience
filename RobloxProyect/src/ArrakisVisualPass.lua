-- Pasada visual reproducible para Dune Experience.
-- Ejecutar desde la barra de comandos de Studio en modo Edicion, despues de BuildArrakisMap.lua.
-- Las zonas y sus referencias vienen del PDF Planning DUNE Arrakis - Roblox.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local base = Workspace:WaitForChild("ArrakisFoundation")
local map = Workspace:WaitForChild("ArrakisMap")
local sx, sz = base.Size.X, base.Size.Z
local ox, oz = base.Position.X, base.Position.Z
local floorY = base.Position.Y + base.Size.Y / 2
local span = math.min(sx, sz)
local terrain = Workspace.Terrain

Lighting.ClockTime = 15.4
Lighting.Brightness = 2.15
Lighting.Ambient = Color3.fromRGB(118, 100, 79)
Lighting.OutdoorAmbient = Color3.fromRGB(168, 139, 102)
Lighting.FogColor = Color3.fromRGB(218, 179, 126)
Lighting.FogStart = 7000
Lighting.FogEnd = 16000
Lighting.EnvironmentDiffuseScale = 0.45
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Color = Color3.fromRGB(238, 210, 170)
atmosphere.Decay = Color3.fromRGB(115, 82, 54)
atmosphere.Density = 0.04
atmosphere.Haze = 0.18
atmosphere.Glare = 0.12
atmosphere.Offset = 0.05
atmosphere.Parent = Lighting

base.Transparency = 1
base.CanCollide = true
base.TopSurface = Enum.SurfaceType.Smooth

for _, name in ipairs({"Playa de Arrakis", "Zonas del plan", "Dunas esculpidas", "Rocas escenicas"}) do
    local old = map:FindFirstChild(name)
    if old then old:Destroy() end
end
-- Retira la primera pasada de formas uniformes; se conserva el greybox y las interacciones.
for _, old in ipairs(map:GetChildren()) do
    if old.Name:match("^Duna %d+$") or old.Name:match("^Aguja rocosa") then
        old:Destroy()
    end
end

local function makePart(parent, name, size, position, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.Material = material
    p.Color = color
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local ground = makePart(map, "Playa de Arrakis", Vector3.new(sx, 0.35, sz),
    Vector3.new(ox, floorY + 0.08, oz), Color3.fromRGB(202, 158, 98), Enum.Material.Sand)
ground.CanCollide = false
-- Base de terreno continua y dunas esculpidas en el erg; las formas usan Terrain para evitar el aspecto de esfera suelta.
terrain:FillBlock(CFrame.new(ox, floorY - 38, oz), Vector3.new(sx, 76, sz), Enum.Material.Sand)

local zones = Instance.new("Folder")
zones.Name = "Zonas del plan"
zones.Parent = map
local function newZone(name, title, fx, fz)
    local folder = Instance.new("Model")
    folder.Name = name
    folder:SetAttribute("Region", title)
    folder.Parent = zones
    local anchor = makePart(folder, "Marcador de zona", Vector3.new(1, 1, 1),
        Vector3.new(ox + fx * sx, floorY + 25, oz + fz * sz), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
    anchor.Transparency = 1
    anchor.CanCollide = false
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "Nombre de zona"
    billboard.Size = UDim2.fromOffset(230, 44)
    billboard.StudsOffset = Vector3.new(0, 5, 0)
    billboard.MaxDistance = 650
    billboard.AlwaysOnTop = true
    billboard.Adornee = anchor
    billboard.Parent = anchor
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(27, 24, 21)
    label.BackgroundTransparency = 0.18
    label.TextColor3 = Color3.fromRGB(244, 216, 171)
    label.Text = title
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 17
    label.Parent = billboard
    return folder, Vector3.new(ox + fx * sx, floorY, oz + fz * sz)
end

-- Respawns placed at their matching regions; Caladan stays a prologue/portal zone.
local campTargets = {
    Fremen = {-0.36, -0.06},
    Atreides = {0.12, -0.34},
    Harkonnen = {-0.34, 0.19},
}
for name, fractions in pairs(campTargets) do
    local camp = map:FindFirstChild(name)
    if camp and camp:IsA("Model") then
        local pivot = camp:GetPivot()
        local target = Vector3.new(ox + fractions[1] * sx, pivot.Position.Y, oz + fractions[2] * sz)
        camp:PivotTo(CFrame.new(target) * pivot.Rotation)
    end
end

-- Cuenca de Hagga: cuenco de roca oscura con fondo mineral frio.
do
    local zone, pos = newZone("CuencaHagga", "CUENCA DE HAGGA", -0.25, -0.34)
    local basin = span * 0.105
    for i = 1, 20 do
        local a = i * math.pi * 2 / 20
        local h = 45 + (i % 4) * 9
        local rock = makePart(zone, "Labio de la cuenca", Vector3.new(basin * 0.3, h, 34),
            pos + Vector3.new(math.cos(a) * basin, h / 2 - 12, math.sin(a) * basin),
            Color3.fromRGB(75, 69, 64), Enum.Material.Slate, Enum.PartType.Wedge)
        rock.Orientation = Vector3.new(0, math.deg(-a), 5)
    end
    local core = makePart(zone, "Mineral helado", Vector3.new(basin * 1.2, 5, basin * 1.2),
        Vector3.new(pos.X, floorY + 3, pos.Z), Color3.fromRGB(119, 147, 151), Enum.Material.Glass, Enum.PartType.Cylinder)
    core.Orientation = Vector3.new(0, 0, 90)
end

-- Arrakeen: piedra arenisca, masa escalonada, patio y explanada de vuelo.
do
    local zone, pos = newZone("Arrakeen", "ARRAKEEN", 0.12, -0.34)
    local stone = Color3.fromRGB(157, 125, 91)
    makePart(zone, "Explanada de ornitopteros", Vector3.new(span * 0.31, 2, span * 0.22),
        Vector3.new(pos.X, floorY + 1, pos.Z + span * 0.07), Color3.fromRGB(125, 99, 73), Enum.Material.Sandstone)
    makePart(zone, "Palacio - basamento", Vector3.new(span * 0.2, 22, span * 0.15), pos + Vector3.new(0, 12, 0), stone, Enum.Material.Sandstone)
    makePart(zone, "Palacio - terraza", Vector3.new(span * 0.15, 20, span * 0.12), pos + Vector3.new(0, 32, 0), Color3.fromRGB(172, 137, 99), Enum.Material.Sandstone)
    makePart(zone, "Palacio - torre", Vector3.new(span * 0.075, 54, span * 0.075), pos + Vector3.new(0, 68, 0), Color3.fromRGB(123, 98, 76), Enum.Material.Sandstone)
    for i = -1, 1 do
        makePart(zone, "Ala brutalista", Vector3.new(span * 0.045, 38, span * 0.07),
            pos + Vector3.new(i * span * 0.085, 23, span * 0.04), stone, Enum.Material.Sandstone)
    end
    for i = -1, 1 do
        makePart(zone, "Ventana profunda", Vector3.new(span * 0.022, 19, 1.2),
            pos + Vector3.new(i * span * 0.045, 18, -span * 0.076), Color3.fromRGB(42, 37, 32), Enum.Material.Basalt)
    end
end

-- Sietch Tabr: entrada de caverna encajada en una pared de roca.
do
    local zone, pos = newZone("SietchTabr", "SIETCH TABR", -0.36, -0.06)
    local rock = Color3.fromRGB(88, 78, 64)
    makePart(zone, "Macizo izquierdo", Vector3.new(span * 0.095, 92, span * 0.11), pos + Vector3.new(-span * 0.065, 45, 0), rock, Enum.Material.Slate, Enum.PartType.Wedge)
    makePart(zone, "Macizo derecho", Vector3.new(span * 0.095, 92, span * 0.11), pos + Vector3.new(span * 0.065, 45, 0), rock, Enum.Material.Slate, Enum.PartType.Wedge)
    makePart(zone, "Dintel de la cueva", Vector3.new(span * 0.14, 24, span * 0.12), pos + Vector3.new(0, 88, 0), rock, Enum.Material.Slate)
    makePart(zone, "Boca de la cueva", Vector3.new(span * 0.07, 52, 2), pos + Vector3.new(0, 27, -span * 0.06), Color3.fromRGB(20, 19, 18), Enum.Material.Basalt)
    makePart(zone, "Deposito de agua", Vector3.new(18, 30, 18), pos + Vector3.new(span * 0.13, 16, 0), Color3.fromRGB(67, 94, 91), Enum.Material.Metal, Enum.PartType.Cylinder)
end

-- Pueblo Harko / Carthag: metal negro, industria pesada y luz roja fria.
do
    local zone, pos = newZone("PuebloHarko", "PUEBLO HARKO / CARTHAG", -0.34, 0.19)
    local metal = Color3.fromRGB(49, 48, 47)
    for i = 1, 4 do
        local x = pos.X + (i - 2.5) * span * 0.075
        local height = 50 + (i % 3) * 17
        makePart(zone, "Torre de fundicion", Vector3.new(span * 0.065, height, span * 0.07),
            Vector3.new(x, floorY + height / 2, pos.Z), metal, Enum.Material.Metal)
        local lamp = makePart(zone, "Faro rojo", Vector3.new(7, 7, 7),
            Vector3.new(x, floorY + height + 4, pos.Z), Color3.fromRGB(218, 54, 37), Enum.Material.Neon, Enum.PartType.Ball)
        local light = Instance.new("PointLight")
        light.Color, light.Range, light.Brightness = lamp.Color, 28, 1.2
        light.Parent = lamp
    end
    makePart(zone, "Nave industrial", Vector3.new(span * 0.28, 7, span * 0.17),
        pos + Vector3.new(0, 4, span * 0.09), Color3.fromRGB(35, 34, 33), Enum.Material.Metal)
end

-- El Desierto Profundo: erg amplio, campo de especia y zona de refugios.
do
    local zone, pos = newZone("DesiertoProfundo", "EL DESIERTO PROFUNDO", 0.35, -0.03)
    for i = 1, 18 do
        local angle = i * 2.399
        local spread = span * (0.03 + (i % 5) * 0.032)
        local radius = span * (0.052 + (i % 3) * 0.012)
        local center = pos + Vector3.new(math.cos(angle) * spread, radius * 0.28, math.sin(angle) * spread)
        terrain:FillBall(center, radius, Enum.Material.Sand)
    end
end

-- Caladan: fortaleza octogonal de piedra gris, patio y vegetacion verde.
do
    local zone, pos = newZone("Caladan", "CALADAN - SEDE ATREIDES", 0.31, 0.34)
    local radius = span * 0.12
    for i = 1, 8 do
        local a = i * math.pi / 4
        local wall = makePart(zone, "Muro octogonal", Vector3.new(span * 0.085, 46, 16),
            pos + Vector3.new(math.cos(a) * radius, 23, math.sin(a) * radius), Color3.fromRGB(68, 72, 72), Enum.Material.Slate)
        wall.Orientation = Vector3.new(0, math.deg(-a), 0)
        local planter = makePart(zone, "Jardin de Caladan", Vector3.new(23, 16, 23),
            pos + Vector3.new(math.cos(a) * radius * 1.35, 8, math.sin(a) * radius * 1.35), Color3.fromRGB(53, 91, 62), Enum.Material.LeafyGrass, Enum.PartType.Ball)
    end
    makePart(zone, "Patio interior", Vector3.new(radius * 1.1, 3, radius * 1.1),
        Vector3.new(pos.X, floorY + 2, pos.Z), Color3.fromRGB(103, 105, 99), Enum.Material.Slate, Enum.PartType.Cylinder).Orientation = Vector3.new(0, 0, 90)
end

-- Refuge and landing area for the Coriolis storm.
do
    local zone, pos = newZone("RefugiosDesierto", "REFUGIOS DEL DESIERTO", 0.12, 0.34)
    makePart(zone, "Plataforma de aterrizaje", Vector3.new(span * 0.2, 2, span * 0.2),
        Vector3.new(pos.X, floorY + 1, pos.Z), Color3.fromRGB(110, 97, 81), Enum.Material.Metal, Enum.PartType.Cylinder).Orientation = Vector3.new(0, 0, 90)
    makePart(zone, "Refugio de tormenta", Vector3.new(span * 0.13, 31, span * 0.1),
        pos + Vector3.new(0, 16, -span * 0.08), Color3.fromRGB(108, 91, 68), Enum.Material.Sandstone)
    makePart(zone, "Puerta blindada", Vector3.new(span * 0.045, 23, 3),
        pos + Vector3.new(0, 12, -span * 0.132), Color3.fromRGB(39, 38, 35), Enum.Material.Metal)
end

-- El borde de la plataforma marca la Muralla Escudo con agujas de basalto.
do
    local zone = Instance.new("Model")
    zone.Name = "MurallaEscudo"
    zone:SetAttribute("Region", "MURALLA ESCUDO")
    zone.Parent = zones
    for i = 1, 16 do
        local a = i * math.pi * 2 / 16
        local h = 110 + (i * 23) % 120
        local mass = makePart(zone, "Macizo de la Muralla", Vector3.new(120 + (i % 3) * 35, h, 95 + (i % 4) * 22),
            Vector3.new(ox + math.cos(a) * sx * 0.46, floorY + h / 2 - 8, oz + math.sin(a) * sz * 0.46),
            Color3.fromRGB(115 + (i % 3) * 5, 101 + (i % 3) * 4, 83 + (i % 3) * 3), Enum.Material.Slate, Enum.PartType.Ball)
        mass.Orientation = Vector3.new(0, math.deg(-a), 0)
    end
end

workspace:SetAttribute("ArrakisBuilt", true)
print("Arrakis PDF visual pass: seven named regions built over the full foundation")
