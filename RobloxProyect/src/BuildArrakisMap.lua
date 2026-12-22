-- Construcción reproducible de la capa visual ArrakisMap sobre la base completa.
-- Ejecutar una vez en la Command Bar de Studio en modo edición.
local workspace = game:GetService("Workspace")
local lighting = game:GetService("Lighting")
local base = workspace:FindFirstChild("ArrakisFoundation") or workspace:FindFirstChild("Baseplate")
assert(base and base:IsA("BasePart"), "No se encontró la base original")
local existing = workspace:FindFirstChild("ArrakisMap")
if existing then existing:Destroy() end
base.Name = "ArrakisFoundation"
base.Material = Enum.Material.Sand
base.Color = Color3.fromRGB(191, 142, 78)
base.TopSurface = Enum.SurfaceType.Smooth
base.BottomSurface = Enum.SurfaceType.Smooth

local map = Instance.new("Folder")
map.Name = "ArrakisMap"
map.Parent = workspace
local sizeX, sizeZ = base.Size.X, base.Size.Z
local topY = base.Position.Y + base.Size.Y / 2
local originX, originZ = base.Position.X, base.Position.Z

local function makePart(name, size, position, color, material, shape, parent)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Material = material or Enum.Material.Sand
    part.Color = color
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    if shape then part.Shape = shape end
    part.Parent = parent or map
    return part
end

-- The unchanged foundation itself provides the continuous floor across the source base.
for i = 1, 16 do
    local x = ((i * 137) % 1000) / 1000 * sizeX - sizeX / 2
    local z = ((i * 283) % 1000) / 1000 * sizeZ - sizeZ / 2
    local width = sizeX * (0.12 + ((i * 7) % 10) / 100)
    local height = 18 + ((i * 19) % 28)
    local length = sizeZ * (0.13 + ((i * 11) % 10) / 100)
    makePart("Duna " .. i, Vector3.new(width, height, length),
        Vector3.new(originX + x, topY + height * 0.25, originZ + z),
        i % 3 == 0 and Color3.fromRGB(202, 157, 91) or Color3.fromRGB(181, 129, 67),
        Enum.Material.Sand, Enum.PartType.Ball)
end

for i = 1, 24 do
    local side = i % 4
    local x = side == 0 and -sizeX * 0.43 or side == 1 and sizeX * 0.43
        or (((i * 173) % 800) / 1000 - 0.4) * sizeX
    local z = side == 2 and -sizeZ * 0.43 or side == 3 and sizeZ * 0.43
        or (((i * 211) % 800) / 1000 - 0.4) * sizeZ
    local height = 35 + (i * 17) % 90
    local rock = makePart("Aguja rocosa " .. i,
        Vector3.new(35 + (i * 23) % 65, height, 32 + (i * 31) % 70),
        Vector3.new(originX + x, topY + height / 2 - 2, originZ + z),
        Color3.fromRGB(103 + (i % 3) * 12, 76 + (i % 4) * 8, 54),
        Enum.Material.Slate, Enum.PartType.Block)
    rock.Orientation = Vector3.new((i * 9) % 25, (i * 47) % 360, (i * 13) % 18)
end

local function makeCamp(name, xFraction, zFraction, accent)
    local camp = Instance.new("Model")
    camp.Name = name
    camp.Parent = map
    local x, z = originX + xFraction * sizeX, originZ + zFraction * sizeZ
    makePart("Plaza", Vector3.new(210, 3, 170), Vector3.new(x, topY + 1, z),
        Color3.fromRGB(120, 84, 48), Enum.Material.Sand, nil, camp)
    for i = 1, 5 do
        local angle = i * math.pi * 2 / 5
        local hutX, hutZ = x + math.cos(angle) * 54, z + math.sin(angle) * 54
        makePart("Refugio", Vector3.new(38, 22, 32), Vector3.new(hutX, topY + 14, hutZ),
            Color3.fromRGB(119, 87, 62), Enum.Material.Sandstone, nil, camp)
        makePart("Techo", Vector3.new(43, 5, 37), Vector3.new(hutX, topY + 27, hutZ),
            accent, Enum.Material.Metal, nil, camp)
    end
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn " .. name
    spawn.Size = Vector3.new(12, 1, 12)
    spawn.Position = Vector3.new(x, topY + 4, z)
    spawn.Anchored = true
    spawn.Neutral = false
    spawn.TeamColor = BrickColor.new(accent)
    spawn:SetAttribute("Faction", name)
    spawn.Parent = camp
end

makeCamp("Fremen", -0.31, -0.23, Color3.fromRGB(54, 108, 124))
makeCamp("Atreides", 0.30, -0.24, Color3.fromRGB(49, 106, 151))
makeCamp("Harkonnen", 0, 0.30, Color3.fromRGB(155, 53, 43))

local harvesterX, harvesterZ = originX + sizeX * 0.04, originZ + sizeZ * 0.02
makePart("Recolector de especia", Vector3.new(120, 32, 70),
    Vector3.new(harvesterX, topY + 18, harvesterZ), Color3.fromRGB(89, 74, 59), Enum.Material.Metal)
for i = 1, 4 do
    makePart("Pata recolector", Vector3.new(10, 48, 10),
        Vector3.new(harvesterX + (i % 2 == 0 and 42 or -42), topY + 20,
            harvesterZ + (i > 2 and 22 or -22)), Color3.fromRGB(71, 61, 52), Enum.Material.Metal)
end

lighting.ClockTime = 15
lighting.Brightness = 2
lighting.Ambient = Color3.fromRGB(151, 133, 109)
lighting.OutdoorAmbient = Color3.fromRGB(176, 153, 119)
lighting.FogColor = Color3.fromRGB(220, 179, 117)
lighting.FogStart = 500
lighting.FogEnd = 2600
workspace:SetAttribute("ArrakisBuilt", true)
