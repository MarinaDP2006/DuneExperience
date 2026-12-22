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

local sand = Color3.fromRGB(31, 26, 21)
local gold = Color3.fromRGB(245, 214, 163)
local function label(parent, name, position, size, text, textSize)
    local item = Instance.new("TextLabel")
    item.Name = name; item.Position = position; item.Size = size
    item.BackgroundColor3 = sand; item.BackgroundTransparency = 0.12
    item.TextColor3 = gold; item.Font = Enum.Font.GothamSemibold
    item.TextSize = textSize or 16; item.TextWrapped = true; item.Text = text
    item.Parent = parent
    return item
end
local status = label(gui, "Status", UDim2.fromOffset(18, 18), UDim2.fromOffset(390, 108), "DUNE EXPERIENCE", 15)
status.TextXAlignment = Enum.TextXAlignment.Left
local contract = label(gui, "Contract", UDim2.new(0.5, -210, 0, 18), UDim2.fromOffset(420, 58), "CONTRATO\nCargando…", 17)
local toast = label(gui, "Toast", UDim2.new(0.5, -200, 1, -82), UDim2.fromOffset(400, 48), "", 16)
local menu = Instance.new("Frame")
menu.Name = "HouseMenu"; menu.Size = UDim2.fromOffset(230, 190); menu.Position = UDim2.new(1, -248, 0, 18)
menu.BackgroundColor3 = sand; menu.BackgroundTransparency = 0.08; menu.Parent = gui
label(menu, "Title", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 38), "ELIGE TU CASA", 16).BackgroundTransparency = 1
for i, faction in ipairs({"Fremen", "Atreides", "Harkonnen"}) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -18, 0, 40); button.Position = UDim2.fromOffset(9, 40 + (i - 1) * 47)
    button.Text = faction; button.TextSize = 16; button.Font = Enum.Font.GothamBold
    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = ({Color3.fromRGB(129, 83, 39), Color3.fromRGB(55, 91, 112), Color3.fromRGB(119, 43, 36)})[i]
    button.Parent = menu
    button.Activated:Connect(function() remote:FireServer("Faction", faction) end)
end

local map = Instance.new("Frame")
map.Name = "ArrakisMap"; map.Size = UDim2.fromOffset(430, 470); map.Position = UDim2.new(0.5, -215, 0.5, -235)
map.BackgroundColor3 = Color3.fromRGB(37, 31, 25); map.Visible = false; map.Parent = gui
label(map, "MapTitle", UDim2.fromOffset(12, 8), UDim2.new(1, -64, 0, 36), "ARRAKIS  •  RUTAS ESTELARES", 18).BackgroundTransparency = 1
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(38, 34); close.Position = UDim2.new(1, -46, 0, 8); close.Text = "×"; close.TextSize = 25
close.TextColor3 = gold; close.BackgroundColor3 = sand; close.Parent = map
close.Activated:Connect(function() map.Visible = false end)
local routes = {
    {"Cuenca de Hagga", "CuencaHagga"}, {"Arrakeen", "Arrakeen"}, {"Sietch Tabr", "SietchTabr"},
    {"Pueblo Harko / Carthag", "PuebloHarko"}, {"Desierto Profundo", "DesiertoProfundo"},
    {"Caladan", "Caladan"}, {"Refugios del desierto", "RefugiosDesierto"}, {"Muralla Escudo", "MurallaEscudo"},
}
for i, route in ipairs(routes) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -28, 0, 42); button.Position = UDim2.fromOffset(14, 54 + (i - 1) * 48)
    button.Text = route[1]; button.Font = Enum.Font.GothamSemibold; button.TextSize = 15
    button.TextColor3 = gold; button.BackgroundColor3 = Color3.fromRGB(75, 58, 41); button.Parent = map
    button.Activated:Connect(function() remote:FireServer("Travel", route[2]) end)
end
label(gui, "Hint", UDim2.new(1, -520, 1, -38), UDim2.fromOffset(500, 24), "M mapa  •  I equipo  •  T accesibilidad  •  Q destiltraje  •  vuelo: espacio/control", 12).BackgroundTransparency = 1

local inventory = Instance.new("Frame")
inventory.Name = "Inventory"
inventory.Size = UDim2.fromOffset(300, 180)
inventory.Position = UDim2.new(0, 18, 1, -210)
inventory.BackgroundColor3 = sand
inventory.BackgroundTransparency = 0.06
inventory.Visible = false
inventory.Parent = gui
label(inventory, "InventoryTitle", UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 34), "EQUIPO Y RECURSOS", 18).BackgroundTransparency = 1
local inventoryContents = label(inventory, "Contents", UDim2.fromOffset(14, 48), UDim2.new(1, -28, 1, -58), "", 16)
inventoryContents.TextXAlignment = Enum.TextXAlignment.Left
inventoryContents.TextYAlignment = Enum.TextYAlignment.Top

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
    button.BackgroundColor3 = Color3.fromRGB(75, 58, 41)
    button.Parent = combatControls
    return button
end
local shieldButton = combatButton("Shield", "G  ESCUDO", 0)
local dodgeButton = combatButton("Dodge", "SHIFT  ESQUIVA", 132)
local attackButton = combatButton("Attack", "ATACAR", 264)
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
    button.BackgroundColor3 = Color3.fromRGB(75, 58, 41)
    button.Parent = flightControls
    button.Activated:Connect(function()
        remote:FireServer("Flight", axis)
        task.delay(0.35, function() remote:FireServer("Flight", 0) end)
    end)
end
flightButton("Ascend", "▲ SUBIR", 0, 1)
flightButton("Descend", "▼ BAJAR", 96, -1)

local settingsButton = Instance.new("TextButton")
settingsButton.Name = "SettingsToggle"
settingsButton.Position = UDim2.fromOffset(18, 118)
settingsButton.Size = UDim2.fromOffset(150, 38)
settingsButton.Text = "T  ACCESIBILIDAD"
settingsButton.TextColor3 = gold
settingsButton.TextSize = 14
settingsButton.Font = Enum.Font.GothamBold
settingsButton.BackgroundColor3 = sand
settingsButton.Parent = gui
local settings = Instance.new("Frame")
settings.Name = "AccessibilitySettings"
settings.Position = UDim2.fromOffset(18, 164)
settings.Size = UDim2.fromOffset(300, 180)
settings.BackgroundColor3 = sand
settings.Visible = false
settings.Parent = gui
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
    button.BackgroundColor3 = Color3.fromRGB(75, 58, 41)
    button.Parent = settings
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
    status.Text = string.format("DUNE EXPERIENCE   |   %s\nEquipo: %s\nAgua ∞   •   Especia %d   •   Créditos %d%s",
        player:GetAttribute("Faction") or "Fremen", player:GetAttribute("Equipment") or "Crysknife",
        player:GetAttribute("Spice") or 0, player:GetAttribute("Credits") or 0,
        player:GetAttribute("Storm") and "\nTORMENTA: busca refugio" or "")
    contract.Text = "CONTRATO  " .. tostring(player:GetAttribute("MissionStep") or 1) .. "/10\n"
        .. tostring(player:GetAttribute("Mission") or "Sigue las rutas de Arrakis")
        .. "  [" .. tostring(player:GetAttribute("MissionProgress") or 0) .. "/" .. tostring(player:GetAttribute("MissionTarget") or 1) .. "]"
inventoryContents.Text = string.format("Casa: %s\nEquipo: %s\nEspecia: %d\nCréditos: %d\nAgua: reciclaje infinito\nDefensa: %s\n\nI abrir/cerrar  •  M mapa",
        player:GetAttribute("Faction") or "Fremen", player:GetAttribute("Equipment") or "Crysknife", player:GetAttribute("Spice") or 0,
        player:GetAttribute("Credits") or 0, player:GetAttribute("Shielding") and "escudo activo" or "normal")
end
for _, attribute in ipairs({"Faction", "Equipment", "Spice", "Credits", "Storm", "Shielding", "Mission", "MissionStep", "MissionProgress", "MissionTarget"}) do
    player:GetAttributeChangedSignal(attribute):Connect(refresh)
end
refresh()
remote.OnClientEvent:Connect(function(kind, message)
    if kind == "Mission" then contract.Text = "CONTRATO\n" .. tostring(message)
    elseif kind == "Toast" then
        toast.Text = tostring(message)
        task.delay(3, function() if toast.Text == message then toast.Text = "" end end)
    end
end)
UserInputService.InputBegan:Connect(function(input, processed)
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftControl then
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local vehicle = seat and seat:FindFirstAncestorOfClass("Model")
        if seat and seat.Name == "PilotSeat" and vehicle and vehicle.Name == "Ornitóptero" then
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
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftControl then
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local vehicle = seat and seat:FindFirstAncestorOfClass("Model")
        if seat and seat.Name == "PilotSeat" and vehicle and vehicle.Name == "Ornitóptero" then
            remote:FireServer("Flight", 0)
        end
    end
end)
