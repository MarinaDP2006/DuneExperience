-- Dune Experience: comerciantes, refugios y vehículos montables del mismo place.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local map = Workspace:WaitForChild("ArrakisMap")
local remote = ReplicatedStorage:WaitForChild("ArrakisEvent")
local missionAction = ReplicatedStorage:WaitForChild("ArrakisMissionAction")
local folder = map:FindFirstChild("ArrakisActivities") or Instance.new("Folder")
folder.Name = "ArrakisActivities"
folder.Parent = map

local foundation = Workspace:WaitForChild("ArrakisFoundation")
local floorY = foundation.Position.Y + foundation.Size.Y / 2
local deposit
for _, item in ipairs(map:GetDescendants()) do
    local name = item.Name:lower()
    if item:IsA("BasePart") and (name:find("especia") or name:find("spice")) then deposit = item; break end
end
local center = deposit and deposit.Position or Vector3.new(foundation.Position.X, floorY, foundation.Position.Z)

local function makePart(parent, name, size, position, color, material, anchored)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = anchored ~= false
    part.Material = material or Enum.Material.Metal
    part.Color = color
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

-- Crea puestos jugables mínimos si la capa artística todavía no los ha colocado.
local brokerModel = folder:FindFirstChild("Mercader de especia")
if not brokerModel then
    brokerModel = Instance.new("Model")
    brokerModel.Name = "Mercader de especia"
    brokerModel.Parent = folder
    makePart(brokerModel, "Mostrador", Vector3.new(12, 4, 5), center + Vector3.new(38, 2, 20), Color3.fromRGB(105, 75, 48), Enum.Material.Wood)
    local broker = makePart(brokerModel, "Broker", Vector3.new(3, 5, 3), center + Vector3.new(38, 6.5, 20), Color3.fromRGB(72, 90, 83), Enum.Material.Fabric)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Vender 1 especia"
    prompt.ObjectText = "Mercader de melange"
    prompt.HoldDuration = 0.6
    prompt.MaxActivationDistance = 12
    prompt.Parent = broker
end
local broker = brokerModel:FindFirstChild("Broker")
local tradePrompt = broker and broker:FindFirstChildOfClass("ProximityPrompt")
if tradePrompt and not tradePrompt:GetAttribute("ArrakisBound") then
    tradePrompt:SetAttribute("ArrakisBound", true)
    tradePrompt.Triggered:Connect(function(player)
        local spice = player:GetAttribute("Spice") or 0
        if spice < 1 then
            remote:FireClient(player, "Toast", "No tienes especia para vender")
            return
        end
        player:SetAttribute("Spice", spice - 1)
        player:SetAttribute("Credits", (player:GetAttribute("Credits") or 0) + 10)
        missionAction:Fire(player, "SellSpice", 1)
        remote:FireClient(player, "Toast", "Melange vendido: +10 créditos")
    end)
end

local rest = folder:FindFirstChild("Puesto de descanso")
if not rest then
    rest = makePart(folder, "Puesto de descanso", Vector3.new(14, 8, 12), center + Vector3.new(-38, 4, 20), Color3.fromRGB(73, 92, 83), Enum.Material.Metal)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Descansar (10 créditos)"
    prompt.ObjectText = "Refugio de destiltraje"
    prompt.HoldDuration = 1
    prompt.Parent = rest
end
local restPrompt = rest:FindFirstChildOfClass("ProximityPrompt")
if restPrompt and not restPrompt:GetAttribute("ArrakisBound") then
    restPrompt:SetAttribute("ArrakisBound", true)
    restPrompt.Triggered:Connect(function(player)
        local credits = player:GetAttribute("Credits") or 0
        if credits < 10 then
            remote:FireClient(player, "Toast", "Necesitas 10 créditos para descansar")
            return
        end
        player:SetAttribute("Credits", credits - 10)
        player:SetAttribute("Water", 100)
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.Health = humanoid.MaxHealth end
        remote:FireClient(player, "Toast", "Refugio seguro: agua y salud recuperadas")
    end)
end

local function weldAll(model, root)
    for _, item in ipairs(model:GetDescendants()) do
        if item:IsA("BasePart") and item ~= root then
            item.Anchored = false
            item.CanCollide = false
            local weld = Instance.new("WeldConstraint")
            weld.Part0, weld.Part1 = root, item
            weld.Parent = root
        end
    end
    root.Anchored = false
end

local function makeVehicle(name, position, flying)
    local old = folder:FindFirstChild(name)
    if old then return old end
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = folder
    local root = makePart(model, "Chasis", flying and Vector3.new(18, 3, 12) or Vector3.new(14, 3, 10), position + Vector3.new(0, 3, 0), Color3.fromRGB(69, 61, 50), Enum.Material.Metal, false)
    root.CanCollide = true
    model.PrimaryPart = root
    local seat = Instance.new("VehicleSeat")
    seat.Name = "PilotSeat"
    seat.Size = Vector3.new(4, 2, 4)
    seat.Position = position + Vector3.new(0, 5.5, 0)
    seat.Anchored = false
    seat.CanCollide = false
    seat.MaxSpeed = flying and 0 or 0
    seat.Torque = 0
    seat.Parent = model
    local seatWeld = Instance.new("WeldConstraint")
    seatWeld.Part0, seatWeld.Part1, seatWeld.Parent = root, seat, root
    if flying then
        for side = -1, 1, 2 do
            local wing = makePart(model, "Ala articulada", Vector3.new(28, 1, 5), position + Vector3.new(side * 20, 5, 0), Color3.fromRGB(111, 92, 68), Enum.Material.Metal, false)
            local weld = Instance.new("WeldConstraint")
            weld.Part0, weld.Part1, weld.Parent = root, wing, root
        end
        root:SetAttribute("MaxSpeed", 78)
        root:SetAttribute("FlightEnabled", true)
    else
        for side = -1, 1, 2 do
            for front = -1, 1, 2 do
                local wheel = makePart(model, "Rueda", Vector3.new(3, 3, 2), position + Vector3.new(side * 6, 1.5, front * 3.5), Color3.fromRGB(31, 29, 27), Enum.Material.Rubber, false)
                wheel.Shape = Enum.PartType.Cylinder
                wheel.Orientation = Vector3.new(0, 0, 90)
                local weld = Instance.new("WeldConstraint")
                weld.Part0, weld.Part1, weld.Parent = root, wheel, root
            end
        end
        root:SetAttribute("MaxSpeed", 48)
    end
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Pilotar"
    prompt.ObjectText = flying and "Ornitóptero" or "Rover del desierto"
    prompt.HoldDuration = 0.4
    prompt.Parent = seat
    return model
end

local vehiclePoint = Vector3.new(foundation.Position.X + foundation.Size.X * 0.2, floorY + 1, foundation.Position.Z + foundation.Size.Z * 0.11)
makeVehicle("Ornitóptero", vehiclePoint, true)
makeVehicle("Rover", vehiclePoint + Vector3.new(0, 0, 44), false)

-- Dos puertas de tránsito enlazan Caladan con Arrakeen mediante prompts de proximidad.
local zones = map:FindFirstChild("Zonas del plan")
local portalCooldown = {}
local function portalPosition(regionName)
    local region = zones and zones:FindFirstChild(regionName)
    local marker = region and region:FindFirstChild("Marcador de zona")
    if not marker then return nil end
    local side = regionName == "Caladan" and 1 or -1
    return Vector3.new(marker.Position.X + side * 48, floorY, marker.Position.Z + 36)
end
local function createPortal(regionName, destinationName)
    local modelName = "Portal " .. regionName
    if folder:FindFirstChild(modelName) then return end
    local position = portalPosition(regionName)
    if not position then return end
    local portal = Instance.new("Model")
    portal.Name = modelName
    portal.Parent = folder
    local stone = Color3.fromRGB(105, 88, 66)
    makePart(portal, "Umbral de piedra", Vector3.new(28, 2, 7), position + Vector3.new(0, 1, 0), stone, Enum.Material.Sandstone)
    makePart(portal, "Pilar izquierdo", Vector3.new(4, 24, 5), position + Vector3.new(-10, 13, 0), stone, Enum.Material.Slate)
    makePart(portal, "Pilar derecho", Vector3.new(4, 24, 5), position + Vector3.new(10, 13, 0), stone, Enum.Material.Slate)
    makePart(portal, "Dintel", Vector3.new(24, 4, 6), position + Vector3.new(0, 25, 0), stone, Enum.Material.Slate)
    local gateway = makePart(portal, "Paso estelar", Vector3.new(15, 19, 1), position + Vector3.new(0, 13, -2), Color3.fromRGB(101, 151, 157), Enum.Material.Neon)
    gateway.Transparency = 0.4
    gateway.CanCollide = false
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Viajar a " .. destinationName
    prompt.ObjectText = "Portal de Arrakis"
    prompt.HoldDuration = 1
    prompt.MaxActivationDistance = 13
    prompt.Parent = gateway
    prompt.Triggered:Connect(function(player)
        local now = os.clock()
        if now - (portalCooldown[player] or 0) < 10 then
            remote:FireClient(player, "Toast", "El portal se está recalibrando")
            return
        end
        local target = portalPosition(destinationName)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not target or not root then return end
        portalCooldown[player] = now
        character:PivotTo(CFrame.new(target + Vector3.new(0, 5, -12)))
        remote:FireClient(player, "Toast", "Portal: " .. destinationName)
    end)
end
createPortal("Caladan", "Arrakeen")
createPortal("Arrakeen", "Caladan")

local heartbeat = 0
RunService.Heartbeat:Connect(function(dt)
    heartbeat += dt
    if heartbeat < 0.05 then return end
    heartbeat = 0
    for _, vehicle in ipairs(folder:GetChildren()) do
        if vehicle:IsA("Model") and (vehicle.Name == "Ornitóptero" or vehicle.Name == "Rover") then
            local seat = vehicle:FindFirstChild("PilotSeat")
            local chassis = vehicle:FindFirstChild("Chasis")
            if seat and chassis and seat.Occupant then
                local speed = chassis:GetAttribute("MaxSpeed") or 48
                local desired = chassis.CFrame.LookVector * (seat.ThrottleFloat * speed)
                local oldVelocity = chassis.AssemblyLinearVelocity
                local vertical = vehicle.Name == "Ornitóptero" and (seat:GetAttribute("FlightAxis") or 0) * 46 or 0
                chassis.AssemblyLinearVelocity = Vector3.new(desired.X, vertical == 0 and oldVelocity.Y or vertical, desired.Z)
                chassis.AssemblyAngularVelocity = Vector3.new(0, -seat.SteerFloat * 1.35, 0)
            end
        end
    end
end)
