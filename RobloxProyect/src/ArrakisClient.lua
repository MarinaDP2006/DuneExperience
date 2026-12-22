-- Dune Experience: HUD, navegación y controles accesibles.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("ArrakisEvent")
local gui = Instance.new("ScreenGui")
gui.Name = "ArrakisHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local interfaceScale = Instance.new("UIScale")
interfaceScale.Name = "ResponsiveScale"
interfaceScale.Parent = gui
local function updateInterfaceScale(camera)
    camera = camera or workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    interfaceScale.Scale = math.clamp(math.min(viewport.X / 1440, viewport.Y / 900), 0.72, 1)
end
local camera = workspace.CurrentCamera
updateInterfaceScale(camera)
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() updateInterfaceScale(camera) end) end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    camera = workspace.CurrentCamera
    updateInterfaceScale(camera)
    if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() updateInterfaceScale(camera) end) end
end)
local stormOverlay = Instance.new("Frame")
stormOverlay.Name = "StormVisibility"
stormOverlay.Size = UDim2.fromScale(1, 1)
stormOverlay.BackgroundColor3 = Color3.fromRGB(178, 126, 69)
stormOverlay.BackgroundTransparency = 0.86
stormOverlay.BorderSizePixel = 0
stormOverlay.Visible = false
stormOverlay.ZIndex = 0
stormOverlay.Parent = gui
local stormBanner = Instance.new("TextLabel")
stormBanner.Name = "StormBanner"
stormBanner.Size = UDim2.fromOffset(430, 42)
stormBanner.Position = UDim2.new(0.5, -215, 0, 82)
stormBanner.BackgroundColor3 = Color3.fromRGB(58, 38, 24)
stormBanner.BackgroundTransparency = 0.1
stormBanner.TextColor3 = Color3.fromRGB(255, 224, 173)
stormBanner.Text = "TORMENTA CORIOLIS  •  BUSCA REFUGIO"
stormBanner.TextSize = 17
stormBanner.Font = Enum.Font.GothamBold
stormBanner.Visible = false
stormBanner.ZIndex = 5
stormBanner.Parent = gui

local sand = Color3.fromRGB(20, 23, 22)
local panelColor = Color3.fromRGB(29, 33, 31)
local gold = Color3.fromRGB(229, 193, 128)
local pale = Color3.fromRGB(240, 233, 215)
local muted = Color3.fromRGB(164, 163, 148)
local teal = Color3.fromRGB(81, 137, 132)
local factionColors = {
    Fremen = Color3.fromRGB(99, 155, 151),
    Atreides = Color3.fromRGB(104, 151, 185),
    Harkonnen = Color3.fromRGB(178, 76, 57),
}
local function decorate(object, accent)
    object.BackgroundColor3 = panelColor
    object.BackgroundTransparency = 0.04
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = object
    local stroke = Instance.new("UIStroke")
    stroke.Color = accent or Color3.fromRGB(91, 94, 83)
    stroke.Thickness = 1
    stroke.Transparency = 0.22
    stroke.Parent = object
    return stroke
end
decorate(stormBanner, Color3.fromRGB(180, 95, 57))
local function label(parent, name, position, size, text, textSize)
    local item = Instance.new("TextLabel")
    item.Name = name; item.Position = position; item.Size = size
    item.BackgroundColor3 = panelColor; item.BackgroundTransparency = 0.06
    item.TextColor3 = pale; item.Font = Enum.Font.GothamMedium
    item.TextSize = textSize or 16; item.TextWrapped = true; item.Text = text
    item.Parent = parent
    return item
end
local status = label(gui, "Status", UDim2.fromOffset(18, 18), UDim2.fromOffset(390, 146), "DUNE EXPERIENCE", 14)
decorate(status, teal)
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextYAlignment = Enum.TextYAlignment.Top
local statusPadding = Instance.new("UIPadding")
statusPadding.PaddingLeft = UDim.new(0, 15)
statusPadding.PaddingTop = UDim.new(0, 11)
statusPadding.Parent = status
local healthTrack = Instance.new("Frame")
healthTrack.Name = "HealthTrack"
healthTrack.Position = UDim2.new(0, 15, 1, -22)
healthTrack.Size = UDim2.new(1, -30, 0, 8)
healthTrack.BackgroundColor3 = Color3.fromRGB(9, 12, 12)
healthTrack.BorderSizePixel = 0
healthTrack.Parent = status
local healthFill = Instance.new("Frame")
healthFill.Name = "HealthFill"
healthFill.Size = UDim2.fromScale(1, 1)
healthFill.BackgroundColor3 = Color3.fromRGB(171, 119, 72)
healthFill.BorderSizePixel = 0
healthFill.Parent = healthTrack
local healthFillCorner = Instance.new("UICorner")
healthFillCorner.CornerRadius = UDim.new(1, 0)
healthFillCorner.Parent = healthFill
local healthTrackCorner = Instance.new("UICorner")
healthTrackCorner.CornerRadius = UDim.new(1, 0)
healthTrackCorner.Parent = healthTrack
local healthText = label(status, "HealthValue", UDim2.new(0, 0, 1, -49), UDim2.new(1, -12, 0, 20), "SALUD 120 / 120", 11)
healthText.BackgroundTransparency = 1
healthText.TextColor3 = muted
healthText.TextXAlignment = Enum.TextXAlignment.Left
local contract = label(gui, "Contract", UDim2.new(0.5, -230, 0, 18), UDim2.fromOffset(460, 78), "CONTRATO\nCargando…", 16)
decorate(contract, gold)
contract.TextXAlignment = Enum.TextXAlignment.Left
contract.TextYAlignment = Enum.TextYAlignment.Top
local contractPadding = Instance.new("UIPadding")
contractPadding.PaddingLeft = UDim.new(0, 15)
contractPadding.PaddingTop = UDim.new(0, 9)
contractPadding.Parent = contract
local missionTrack = Instance.new("Frame")
missionTrack.Name = "MissionTrack"
missionTrack.Position = UDim2.new(0, 14, 1, -12)
missionTrack.Size = UDim2.new(1, -28, 0, 5)
missionTrack.BackgroundColor3 = Color3.fromRGB(12, 15, 14)
missionTrack.BorderSizePixel = 0
missionTrack.Parent = contract
local missionFill = Instance.new("Frame")
missionFill.Name = "MissionFill"
missionFill.Size = UDim2.new(0, 0, 1, 0)
missionFill.BackgroundColor3 = teal
missionFill.BorderSizePixel = 0
missionFill.Parent = missionTrack
local compass = label(gui, "Compass", UDim2.new(0.5, -220, 0, 105), UDim2.fromOffset(440, 26), "ARRAKIS     •     ORIENTACIÓN —", 12)
compass.BackgroundTransparency = 1
compass.TextColor3 = muted
local settingsButton = Instance.new("TextButton")
settingsButton.Name = "SettingsToggle"
settingsButton.Position = UDim2.fromOffset(18, 174)
settingsButton.Size = UDim2.fromOffset(170, 38)
settingsButton.Text = "T  ACCESIBILIDAD"
settingsButton.TextColor3 = gold
settingsButton.TextSize = 13
settingsButton.Font = Enum.Font.GothamBold
settingsButton.BackgroundColor3 = panelColor
settingsButton.Parent = gui
decorate(settingsButton, teal)
local toast = label(gui, "Toast", UDim2.new(0.5, -215, 1, -82), UDim2.fromOffset(430, 48), "", 15)
decorate(toast, teal)
local menu = Instance.new("Frame")
menu.Name = "HouseMenu"; menu.Size = UDim2.fromOffset(230, 190); menu.Position = UDim2.new(1, -248, 0, 18)
menu.Parent = gui
decorate(menu, gold)
label(menu, "Title", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 38), "ELIGE TU CASA", 16).BackgroundTransparency = 1
local factionButtons = {}
for i, faction in ipairs({"Fremen", "Atreides", "Harkonnen"}) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -18, 0, 40); button.Position = UDim2.fromOffset(9, 40 + (i - 1) * 47)
    button.Text = faction:upper(); button.TextSize = 14; button.Font = Enum.Font.GothamBold
    button.TextColor3 = pale
    button.BackgroundColor3 = factionColors[faction]
    button.Parent = menu
    local stroke = decorate(button, factionColors[faction])
    factionButtons[faction] = {Button = button, Stroke = stroke}
    button.Activated:Connect(function() remote:FireServer("Faction", faction) end)
end

local map = Instance.new("Frame")
map.Name = "ArrakisMap"; map.Size = UDim2.fromOffset(430, 470); map.Position = UDim2.new(0.5, -215, 0.5, -235)
map.Visible = false; map.Parent = gui
decorate(map, teal)
label(map, "MapTitle", UDim2.fromOffset(12, 8), UDim2.new(1, -64, 0, 36), "ARRAKIS  •  RUTAS ESTELARES", 18).BackgroundTransparency = 1
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(38, 34); close.Position = UDim2.new(1, -46, 0, 8); close.Text = "×"; close.TextSize = 25
close.TextColor3 = pale; close.Parent = map
decorate(close, gold)
close.Activated:Connect(function() map.Visible = false end)
local routes = {
    {"Cuenca de Hagga", "CuencaHagga"}, {"Arrakeen", "Arrakeen"}, {"Sietch Tabr", "SietchTabr"},
    {"Pueblo Harko / Carthag", "PuebloHarko"}, {"Desierto Profundo", "DesiertoProfundo"},
    {"Caladan", "Caladan"}, {"Refugios del desierto", "RefugiosDesierto"}, {"Muralla Escudo", "MurallaEscudo"},
}
local routeButtons = {}
local nextTravelAt = 0
for i, route in ipairs(routes) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -28, 0, 42); button.Position = UDim2.fromOffset(14, 54 + (i - 1) * 48)
    button.Text = route[1]; button.Font = Enum.Font.GothamSemibold; button.TextSize = 15
    button.TextColor3 = pale; button.Parent = map
    decorate(button, teal)
    routeButtons[i] = button
    button.Activated:Connect(function()
        if os.clock() < nextTravelAt then return end
        remote:FireServer("Travel", route[2])
        nextTravelAt = os.clock() + 60
    end)
end
local routeStatus = label(map, "RouteStatus", UDim2.fromOffset(14, 435), UDim2.new(1, -28, 0, 25), "NAVEGADOR  •  TODAS LAS RUTAS DISPONIBLES", 11)
routeStatus.BackgroundTransparency = 1
routeStatus.TextColor3 = muted
task.spawn(function()
    while gui.Parent do
        local remaining = math.max(0, math.ceil(nextTravelAt - os.clock()))
        routeStatus.Text = remaining > 0 and string.format("NAVEGADOR  •  RECALIBRANDO  %02d:%02d", math.floor(remaining / 60), remaining % 60) or "NAVEGADOR  •  TODAS LAS RUTAS DISPONIBLES"
        for _, button in ipairs(routeButtons) do
            button.Active = remaining <= 0
            button.AutoButtonColor = remaining <= 0
            button.TextColor3 = remaining > 0 and muted or pale
        end
        task.wait(0.25)
    end
end)
label(gui, "Hint", UDim2.new(1, -520, 1, -38), UDim2.fromOffset(500, 24), "M mapa  •  I equipo  •  T accesibilidad  •  Q destiltraje  •  vuelo: espacio/control", 12).BackgroundTransparency = 1

local inventory = Instance.new("Frame")
inventory.Name = "Inventory"
inventory.Size = UDim2.fromOffset(300, 180)
inventory.Position = UDim2.new(0, 18, 1, -210)
inventory.BackgroundColor3 = sand
inventory.BackgroundTransparency = 0.06
inventory.Visible = false
inventory.Parent = gui
decorate(inventory, teal)
label(inventory, "InventoryTitle", UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 34), "EQUIPO Y RECURSOS", 18).BackgroundTransparency = 1
local inventoryContents = label(inventory, "Contents", UDim2.fromOffset(14, 48), UDim2.new(1, -28, 1, -58), "", 16)
inventoryContents.TextXAlignment = Enum.TextXAlignment.Left
inventoryContents.TextYAlignment = Enum.TextYAlignment.Top
local function utilityButton(name, text, x, callback)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Position = UDim2.fromOffset(x, 174)
    button.Size = UDim2.fromOffset(92, 38)
    button.Text = text
    button.TextColor3 = gold
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.Parent = gui
    decorate(button, teal)
    button.Activated:Connect(callback)
end
utilityButton("MapToggle", "M  MAPA", 196, function() map.Visible = not map.Visible end)
utilityButton("InventoryToggle", "I  EQUIPO", 296, function() inventory.Visible = not inventory.Visible end)

local combatControls = Instance.new("Frame")
combatControls.Name = "CombatControls"
combatControls.Size = UDim2.fromOffset(392, 50)
combatControls.Position = UDim2.new(1, -412, 1, -100)
combatControls.BackgroundTransparency = 1
combatControls.Parent = gui
local function combatButton(name, text, x)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(124, 44)
    button.Position = UDim2.fromOffset(x, 0)
    button.Text = text
    button.TextColor3 = gold
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.BackgroundColor3 = panelColor
    button.Parent = combatControls
    decorate(button, teal)
    return button
end
local shieldButton = combatButton("Shield", "G  ESCUDO", 0)
local dodgeButton = combatButton("Dodge", "SHIFT  ESQUIVA", 132)
local attackButton = combatButton("Attack", "ATACAR", 264)
shieldButton.TextColor3 = gold
attackButton.TextColor3 = Color3.fromRGB(231, 148, 117)
local shieldOn = false
shieldButton.Activated:Connect(function()
    shieldOn = not shieldOn
    remote:FireServer("Shield", shieldOn)
    shieldButton.Text = shieldOn and "G  ESCUDO: ON" or "G  ESCUDO"
end)
dodgeButton.Activated:Connect(function() remote:FireServer("Dodge") end)
attackButton.Activated:Connect(function() remote:FireServer("Attack") end)
local flightControls = Instance.new("Frame")
flightControls.Name = "FlightTouchControls"
flightControls.Size = UDim2.fromOffset(190, 48)
flightControls.Position = UDim2.new(1, -210, 1, -154)
flightControls.BackgroundTransparency = 1
flightControls.Visible = UserInputService.TouchEnabled
flightControls.Parent = gui
local function flightButton(name, text, x, axis)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(88, 42)
    button.Position = UDim2.fromOffset(x, 0)
    button.Text = text
    button.TextColor3 = gold
    button.TextSize = 15
    button.Font = Enum.Font.GothamBold
    button.BackgroundColor3 = panelColor
    button.Parent = flightControls
    decorate(button, teal)
    button.Activated:Connect(function()
        remote:FireServer("Flight", axis)
        task.delay(0.35, function() remote:FireServer("Flight", 0) end)
    end)
end
flightButton("Ascend", "▲ SUBIR", 0, 1)
flightButton("Descend", "▼ BAJAR", 96, -1)

local settings = Instance.new("Frame")
settings.Name = "AccessibilitySettings"
settings.Position = UDim2.fromOffset(18, 220)
settings.Size = UDim2.fromOffset(300, 180)
settings.BackgroundColor3 = sand
settings.Visible = false
settings.Parent = gui
decorate(settings, teal)
label(settings, "SettingsTitle", UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 34), "ACCESIBILIDAD", 18).BackgroundTransparency = 1
local textSmaller = Instance.new("TextButton")
textSmaller.Position = UDim2.fromOffset(14, 52)
textSmaller.Size = UDim2.fromOffset(56, 44)
textSmaller.Text = "A−"
local textLarger = Instance.new("TextButton")
textLarger.Position = UDim2.fromOffset(78, 52)
textLarger.Size = UDim2.fromOffset(56, 44)
textLarger.Text = "A+"
local contrastButton = Instance.new("TextButton")
contrastButton.Position = UDim2.fromOffset(144, 52)
contrastButton.Size = UDim2.fromOffset(142, 44)
contrastButton.Text = "ALTO CONTRASTE"
for _, button in ipairs({textSmaller, textLarger, contrastButton}) do
    button.TextColor3 = gold
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.BackgroundColor3 = panelColor
    button.Parent = settings
    decorate(button, teal)
end
label(settings, "SettingsHelp", UDim2.fromOffset(14, 108), UDim2.new(1, -28, 0, 56), "El tamaño y el contraste se aplican a toda la interfaz.", 13).BackgroundTransparency = 1
local textScale, highContrast = 1, false
local function applyAccessibility()
    for _, item in ipairs(gui:GetDescendants()) do
        if item:IsA("TextLabel") or item:IsA("TextButton") then
            if not item:GetAttribute("BaseTextSize") then item:SetAttribute("BaseTextSize", item.TextSize) end
            if not item:GetAttribute("BaseTextColor") then item:SetAttribute("BaseTextColor", item.TextColor3) end
            if item:IsA("TextButton") and not item:GetAttribute("BaseButtonColor") then item:SetAttribute("BaseButtonColor", item.BackgroundColor3) end
            item.TextSize = math.clamp(math.floor(item:GetAttribute("BaseTextSize") * textScale), 10, 30)
            if highContrast then
                item.TextColor3 = Color3.new(1, 1, 1)
                if item:IsA("TextButton") then item.BackgroundColor3 = Color3.fromRGB(12, 12, 12) end
            else
                item.TextColor3 = item:GetAttribute("BaseTextColor")
                if item:IsA("TextButton") then item.BackgroundColor3 = item:GetAttribute("BaseButtonColor") end
            end
        end
    end
    contrastButton.Text = highContrast and "CONTRASTE: ON" or "ALTO CONTRASTE"
end
textSmaller.Activated:Connect(function() textScale = math.max(0.8, textScale - 0.1); applyAccessibility() end)
textLarger.Activated:Connect(function() textScale = math.min(1.4, textScale + 0.1); applyAccessibility() end)
contrastButton.Activated:Connect(function() highContrast = not highContrast; applyAccessibility() end)
settingsButton.Activated:Connect(function() settings.Visible = not settings.Visible end)

local function refresh()
    stormOverlay.Visible = player:GetAttribute("Storm") == true
    stormBanner.Visible = stormOverlay.Visible
    shieldOn = player:GetAttribute("Shielding") == true
    shieldButton.Text = shieldOn and "G  ESCUDO: ON" or "G  ESCUDO"
    local faction = player:GetAttribute("Faction") or "Fremen"
    status.Text = string.format("DUNE EXPERIENCE  /  %s\nEQUIPO  %s\nAGUA ∞     •     ESPECIA %d     •     CR %d",
        faction, player:GetAttribute("Equipment") or "Crysknife",
        player:GetAttribute("Spice") or 0, player:GetAttribute("Credits") or 0)
    local factionStroke = status:FindFirstChildOfClass("UIStroke")
    if factionStroke then factionStroke.Color = factionColors[faction] or teal end
    for name, info in pairs(factionButtons) do
        local selected = name == faction
        info.Stroke.Thickness = selected and 2 or 1
        info.Stroke.Transparency = selected and 0.02 or 0.35
        info.Button.Text = selected and (name:upper() .. "  •  ACTIVA") or name:upper()
    end
    contract.Text = "CONTRATO  " .. tostring(player:GetAttribute("MissionStep") or 1) .. "/10\n"
        .. tostring(player:GetAttribute("Mission") or "Sigue las rutas de Arrakis")
        .. "  [" .. tostring(player:GetAttribute("MissionProgress") or 0) .. "/" .. tostring(player:GetAttribute("MissionTarget") or 1) .. "]"
    local target = math.max(1, player:GetAttribute("MissionTarget") or 1)
    local progress = math.clamp((player:GetAttribute("MissionProgress") or 0) / target, 0, 1)
    missionFill.Size = UDim2.new(progress, 0, 1, 0)
    inventoryContents.Text = string.format("CASA   %s\nEQUIPO   %s\nESPECIA   %d\nCRÉDITOS   %d\nCONTRATOS ENTREGADOS   %d\nAGUA   reciclaje infinito\nDEFENSA   %s\n\nI equipo  •  M mapa",
        faction, player:GetAttribute("Equipment") or "Crysknife", player:GetAttribute("Spice") or 0,
        player:GetAttribute("Credits") or 0, player:GetAttribute("ContractsCompleted") or 0,
        player:GetAttribute("Shielding") and "escudo activo" or "normal")
end
local function bindHealth(character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local function updateHealth()
        local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        healthFill.Size = UDim2.new(ratio, 0, 1, 0)
        healthFill.BackgroundColor3 = ratio < 0.25 and Color3.fromRGB(177, 69, 53) or Color3.fromRGB(171, 119, 72)
        healthText.Text = string.format("SALUD  %d / %d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))
    end
    humanoid.HealthChanged:Connect(updateHealth)
    humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
    updateHealth()
end
if player.Character then bindHealth(player.Character) end
player.CharacterAdded:Connect(bindHealth)
task.spawn(function()
    local directions = {"N", "NE", "E", "SE", "S", "SO", "O", "NO"}
    while gui.Parent do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local look = root.CFrame.LookVector
            local bearing = (math.deg(math.atan2(look.X, -look.Z)) + 360) % 360
            local direction = directions[(math.floor((bearing + 22.5) / 45) % 8) + 1]
            local nearestName, nearestDistance = "ARRAKIS", math.huge
            local zones = workspace:FindFirstChild("ArrakisMap") and workspace.ArrakisMap:FindFirstChild("Zonas del plan")
            if zones then
                for _, region in ipairs(zones:GetChildren()) do
                    local marker = region:FindFirstChild("Marcador de zona")
                    if marker then
                        local distance = (root.Position - marker.Position).Magnitude
                        if distance < nearestDistance then
                            nearestDistance = distance
                            nearestName = region:GetAttribute("Region") or region.Name
                        end
                    end
                end
            end
            compass.Text = string.format("ARRAKIS   /   %s   %03d°   /   %s", direction, math.floor(bearing + 0.5), nearestName)
        else
            compass.Text = "ARRAKIS   /   ESPERANDO SEÑAL"
        end
        task.wait(0.5)
    end
end)
for _, attribute in ipairs({"Faction", "Equipment", "Spice", "Credits", "ContractsCompleted", "Storm", "Shielding", "Mission", "MissionStep", "MissionProgress", "MissionTarget", "MissionDeadlineAt", "MissionDescription", "WormRiding"}) do
    player:GetAttributeChangedSignal(attribute):Connect(refresh)
end
refresh()
remote.OnClientEvent:Connect(function(kind, message)
    if kind == "Mission" then task.defer(refresh)
    elseif kind == "Toast" then
        toast.Text = tostring(message)
        task.delay(3, function() if toast.Text == message then toast.Text = "" end end)
    end
end)
local wormKeys = {W = false, A = false, S = false, D = false}
task.spawn(function()
    while gui.Parent do
        if player:GetAttribute("WormRiding") then
            local x = (wormKeys.D and 1 or 0) - (wormKeys.A and 1 or 0)
            local z = (wormKeys.S and 1 or 0) - (wormKeys.W and 1 or 0)
            remote:FireServer("WormSteer", Vector3.new(x, 0, z))
            task.wait(0.12)
        else
            task.wait(0.35)
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if player:GetAttribute("WormRiding") then
        if input.KeyCode == Enum.KeyCode.W then wormKeys.W = true
        elseif input.KeyCode == Enum.KeyCode.A then wormKeys.A = true
        elseif input.KeyCode == Enum.KeyCode.S then wormKeys.S = true
        elseif input.KeyCode == Enum.KeyCode.D then wormKeys.D = true
        elseif input.KeyCode == Enum.KeyCode.Space then remote:FireServer("WormDismount") end
        return
    end
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftControl then
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local vehicle = seat and seat:FindFirstAncestorOfClass("Model")
        if seat and seat.Name == "PilotSeat" and vehicle and (vehicle.Name == "Ornitóptero" or vehicle.Name == "Cosechadora pilotable" or vehicle.Name == "Nave grande") then
            remote:FireServer("Flight", input.KeyCode == Enum.KeyCode.Space and 1 or -1)
            return
        end
    end
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Q then remote:FireServer("Water")
    elseif input.KeyCode == Enum.KeyCode.LeftShift then remote:FireServer("Dodge")
    elseif input.KeyCode == Enum.KeyCode.G then shieldButton:Activate()
    elseif input.KeyCode == Enum.KeyCode.I then inventory.Visible = not inventory.Visible
    elseif input.KeyCode == Enum.KeyCode.T then settings.Visible = not settings.Visible
    elseif input.KeyCode == Enum.KeyCode.M then map.Visible = not map.Visible
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then remote:FireServer("Attack") end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then wormKeys.W = false
    elseif input.KeyCode == Enum.KeyCode.A then wormKeys.A = false
    elseif input.KeyCode == Enum.KeyCode.S then wormKeys.S = false
    elseif input.KeyCode == Enum.KeyCode.D then wormKeys.D = false end
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftControl then
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local vehicle = seat and seat:FindFirstAncestorOfClass("Model")
        if seat and seat.Name == "PilotSeat" and vehicle and (vehicle.Name == "Ornitóptero" or vehicle.Name == "Cosechadora pilotable" or vehicle.Name == "Nave grande") then
            remote:FireServer("Flight", 0)
        end
    end
end)
