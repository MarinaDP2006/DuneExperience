-- Dune Experience: servidor principal de supervivencia, facciones y combate.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local DataStoreService = game:GetService("DataStoreService")
local remote = ReplicatedStorage:FindFirstChild("ArrakisEvent") or Instance.new("RemoteEvent")
remote.Name = "ArrakisEvent"
remote.Parent = ReplicatedStorage
local progressStore = DataStoreService:GetDataStore("DuneExperienceProgress_v1")

local factions = {Fremen = true, Atreides = true, Harkonnen = true}
local loadouts = {Fremen = "Crysknife", Atreides = "Lasgun", Harkonnen = "Maula Pistol"}
local combatProfiles = {
    Fremen = {Damage = 24, Range = 30, Cooldown = 0.62},
    Atreides = {Damage = 14, Range = 125, Cooldown = 1.05},
    Harkonnen = {Damage = 30, Range = 22, Cooldown = 0.85},
}
local missions = {
    "Llega al campo de especia", "Recolecta 5 de especia", "Vende 3 de especia",
    "Visita un refugio durante la tormenta", "Activa un thumper", "Sobrevive a una noche en Arrakis",
    "Llega a Arrakeen", "Llega a la Muralla Escudo", "Regresa a tu puesto de facción", "Completa el contrato de tu casa",
}
local missionTargets = {1, 5, 3, 1, 1, 1, 1, 1, 1, 1}
local missionActions = {"ReachSpice", "CollectSpice", "SellSpice", "StormShelter", "Thumper", "SurviveNight", "ReachArrakeen", "ReachShieldWall", "ReturnCamp", "FinishContract"}
local lastAttack = {}
local lastTravel = {}
local lastDodge = {}
local lastWater = {}
local nightAliveSince = {}
local missionAction = ReplicatedStorage:FindFirstChild("ArrakisMissionAction") or Instance.new("BindableEvent")
missionAction.Name = "ArrakisMissionAction"
missionAction.Parent = ReplicatedStorage
local function notify(player, message) remote:FireClient(player, "Toast", message) end
local function setMission(player, step)
    step = math.clamp(step, 1, #missions)
    player:SetAttribute("MissionStep", step)
    player:SetAttribute("Mission", missions[step])
    player:SetAttribute("MissionProgress", 0)
    player:SetAttribute("MissionTarget", missionTargets[step])
    remote:FireClient(player, "Mission", missions[step])
end
local function progressMission(player, action, amount)
    local step = player:GetAttribute("MissionStep") or 1
    if action ~= missionActions[step] then return end
    local progress = (player:GetAttribute("MissionProgress") or 0) + (amount or 1)
    local target = missionTargets[step]
    if progress >= target then
        if step == #missions then
            player:SetAttribute("Credits", (player:GetAttribute("Credits") or 0) + 200)
            notify(player, "Contrato de casa completado: +200 créditos")
            setMission(player, 1)
        else
            setMission(player, step + 1)
            notify(player, "Objetivo completado: " .. missions[step + 1])
        end
    else
        player:SetAttribute("MissionProgress", progress)
        notify(player, "Progreso del contrato: " .. progress .. "/" .. target)
    end
end
missionAction.Event:Connect(progressMission)
local function spawnFor(player)
    local map = workspace:FindFirstChild("ArrakisMap")
    if not map then return nil end
    for _, item in ipairs(map:GetDescendants()) do
        if item:IsA("SpawnLocation") and item:GetAttribute("Faction") == player:GetAttribute("Faction") then
            player.RespawnLocation = item
            return item
        end
    end
    return nil
end

Players.PlayerAdded:Connect(function(player)
    player:SetAttribute("Faction", "Fremen")
    player:SetAttribute("Equipment", loadouts.Fremen)
    player:SetAttribute("Spice", 0)
    player:SetAttribute("Water", 100) -- El destiltraje recicla agua de forma ilimitada.
    player:SetAttribute("Shielding", false)
    player:SetAttribute("Dodging", false)
    player:SetAttribute("Storm", false)
    player:SetAttribute("NightSurvived", false)
    player:SetAttribute("Credits", 0)
    setMission(player, 1)
    spawnFor(player)
    task.spawn(function()
        local ok, saved = pcall(function() return progressStore:GetAsync("player_" .. player.UserId) end)
        if ok and type(saved) == "table" and player.Parent then
            if factions[saved.Faction] then
                player:SetAttribute("Faction", saved.Faction)
                player:SetAttribute("Equipment", loadouts[saved.Faction])
            end
            player:SetAttribute("Spice", math.max(0, tonumber(saved.Spice) or 0))
            player:SetAttribute("Credits", math.max(0, tonumber(saved.Credits) or 0))
            setMission(player, math.clamp(tonumber(saved.MissionStep) or 1, 1, #missions))
            spawnFor(player)
        elseif not ok then
            warn("No se pudo cargar el progreso de " .. player.Name .. ": " .. tostring(saved))
        end
    end)
    player.CharacterAdded:Connect(function(character)
        nightAliveSince[player] = nil
        player:SetAttribute("NightSurvived", false)
        task.wait(0.25)
        local spawn = spawnFor(player)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.MaxHealth = 120; humanoid.Health = 120 end
        if spawn and character:FindFirstChild("HumanoidRootPart") then
            character:PivotTo(spawn.CFrame + Vector3.new(0, 5, 0))
        end
    end)
end)

local function savePlayer(player)
    local data = {Faction = player:GetAttribute("Faction"), Spice = player:GetAttribute("Spice") or 0,
        Credits = player:GetAttribute("Credits") or 0, MissionStep = player:GetAttribute("MissionStep") or 1}
    local ok, err = pcall(function()
        progressStore:UpdateAsync("player_" .. player.UserId, function() return data end)
    end)
    if not ok then warn("No se pudo guardar el progreso de " .. player.Name .. ": " .. tostring(err)) end
end
Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    lastAttack[player] = nil
    lastTravel[player] = nil
    lastDodge[player] = nil
    lastWater[player] = nil
    nightAliveSince[player] = nil
end)
game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do savePlayer(player) end
end)
task.spawn(function()
    while true do task.wait(90); for _, player in ipairs(Players:GetPlayers()) do task.spawn(savePlayer, player) end end
end)

-- Patrulla Harkonnen hostil en la zona industrial; se regenera tras caer en combate.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local zones = map:WaitForChild("Zonas del plan")
    local markerModel = zones:WaitForChild("PuebloHarko")
    local marker = markerModel:WaitForChild("Marcador de zona")
    local npcFolder = workspace:FindFirstChild("ArrakisNPCs") or Instance.new("Folder")
    npcFolder.Name = "ArrakisNPCs"
    npcFolder.Parent = workspace
    local patrolOffsets = {Vector3.new(46, 0, 0), Vector3.new(-40, 0, 26), Vector3.new(0, 0, -48)}

    local function spawnPatroller(index)
        local description = Instance.new("HumanoidDescription")
        local ok, model = pcall(function()
            return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
        end)
        description:Destroy()
        if not ok or not model then
            warn("No se pudo crear el guardia Harkonnen: " .. tostring(model))
            return
        end
        model.Name = "Guardia Harkonnen " .. index
        model:SetAttribute("Faction", "Harkonnen")
        model:SetAttribute("Combatant", true)
        model.Parent = npcFolder
        local root = model:FindFirstChild("HumanoidRootPart")
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid then model:Destroy(); return end
        local spawnPosition = Vector3.new(marker.Position.X, marker.Position.Y - 23, marker.Position.Z) + patrolOffsets[index]
        model:PivotTo(CFrame.new(spawnPosition))
        root:SetNetworkOwner(nil)
        humanoid.MaxHealth = 140
        humanoid.Health = 140
        humanoid.WalkSpeed = 11
        humanoid.DisplayName = "Guardia Harkonnen"
        humanoid.Died:Connect(function()
            local killer = Players:GetPlayerByUserId(humanoid:GetAttribute("LastDamagerUserId") or 0)
            if killer then
                killer:SetAttribute("Credits", (killer:GetAttribute("Credits") or 0) + 25)
                notify(killer, "Guardia derrotado: +25 créditos")
            end
        end)
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then part:SetAttribute("Faction", "Harkonnen") end
        end

        task.spawn(function()
            local patrolIndex = 0
            local lastHit = 0
            while model.Parent and humanoid.Health > 0 do
                local npcRoot = model:FindFirstChild("HumanoidRootPart")
                if not npcRoot then break end
                local target, targetHumanoid, targetRoot, bestDistance
                bestDistance = 95
                for _, player in ipairs(Players:GetPlayers()) do
                    if player:GetAttribute("Faction") ~= "Harkonnen" then
                        local character = player.Character
                        local playerHumanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
                        if playerHumanoid and playerRoot and playerHumanoid.Health > 0 then
                            local distance = (playerRoot.Position - npcRoot.Position).Magnitude
                            if distance < bestDistance then target, targetHumanoid, targetRoot, bestDistance = player, playerHumanoid, playerRoot, distance end
                        end
                    end
                end
                if target and targetRoot and targetHumanoid then
                    humanoid:MoveTo(targetRoot.Position)
                    if bestDistance < 6 and os.clock() - lastHit > 1.6 then
                        lastHit = os.clock()
                        if not target:GetAttribute("Dodging") then
                            targetHumanoid:TakeDamage(target:GetAttribute("Shielding") and 4 or 12)
                        end
                    end
                else
                    patrolIndex = patrolIndex % #patrolOffsets + 1
                    humanoid:MoveTo(Vector3.new(marker.Position.X, marker.Position.Y - 23, marker.Position.Z) + patrolOffsets[patrolIndex])
                end
                task.wait(1)
            end
            if model.Parent then
                task.wait(12)
                if model.Parent then model:Destroy() end
                if workspace:GetAttribute("ArrakisBuilt") then spawnPatroller(index) end
            end
        end)
    end

    for index = 1, #patrolOffsets do spawnPatroller(index) end
end)

-- Protectores aliados en los puestos Fremen y Atreides; también pueden reabastecer al jugador.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local npcFolder = workspace:WaitForChild("ArrakisNPCs")
    local aidCooldown = {}
    local function spawnAlly(faction, index)
        local camp = map:FindFirstChild(faction)
        local spawn = camp and camp:FindFirstChildWhichIsA("SpawnLocation", true)
        if not spawn then return end
        local description = Instance.new("HumanoidDescription")
        local created, model = pcall(function()
            return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
        end)
        description:Destroy()
        if not created or not model then
            warn("No se pudo crear el aliado " .. faction .. ": " .. tostring(model))
            return
        end
        model.Name = faction .. " Protector " .. index
        model:SetAttribute("Faction", faction)
        model:SetAttribute("Combatant", true)
        model.Parent = npcFolder
        local root = model:FindFirstChild("HumanoidRootPart")
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid then model:Destroy(); return end
        local offset = Vector3.new(index == 1 and -18 or 18, 3, index == 1 and 14 or -14)
        model:PivotTo(CFrame.new(spawn.Position + offset))
        root:SetNetworkOwner(nil)
        humanoid.MaxHealth = 125
        humanoid.Health = 125
        humanoid.WalkSpeed = 10
        humanoid.DisplayName = faction .. " Protector"

        local aid = Instance.new("ProximityPrompt")
        aid.ActionText = "Pedir asistencia"
        aid.ObjectText = "Protector " .. faction
        aid.HoldDuration = 0.6
        aid.MaxActivationDistance = 11
        aid.Parent = root
        aid.Triggered:Connect(function(player)
            if player:GetAttribute("Faction") ~= faction then
                notify(player, "Este protector solo ayuda a su casa")
                return
            end
            local now = os.clock()
            if now - (aidCooldown[player] or 0) < 30 then
                notify(player, "El equipo de apoyo necesita 30 segundos")
                return
            end
            aidCooldown[player] = now
            player:SetAttribute("Water", 100)
            local targetHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if targetHumanoid then targetHumanoid.Health = math.min(targetHumanoid.MaxHealth, targetHumanoid.Health + 30) end
            notify(player, "El protector te reabasteció: agua y 30 de salud")
        end)

        task.spawn(function()
            local patrolIndex = 0
            local lastHit = 0
            local offsets = {Vector3.new(0, 0, 0), Vector3.new(28, 0, 0), Vector3.new(0, 0, 28), Vector3.new(-28, 0, 0)}
            while model.Parent and humanoid.Health > 0 do
                local npcRoot = model:FindFirstChild("HumanoidRootPart")
                if not npcRoot then break end
                local target, targetHumanoid, targetRoot, bestDistance
                bestDistance = 82
                for _, player in ipairs(Players:GetPlayers()) do
                    if player:GetAttribute("Faction") == "Harkonnen" then
                        local character = player.Character
                        local candidateHumanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local candidateRoot = character and character:FindFirstChild("HumanoidRootPart")
                        if candidateHumanoid and candidateRoot and candidateHumanoid.Health > 0 then
                            local distance = (candidateRoot.Position - npcRoot.Position).Magnitude
                            if distance < bestDistance then target, targetHumanoid, targetRoot, bestDistance = player, candidateHumanoid, candidateRoot, distance end
                        end
                    end
                end
                if target and targetRoot and targetHumanoid then
                    humanoid:MoveTo(targetRoot.Position)
                    if bestDistance < 5 and os.clock() - lastHit > 1.8 then
                        lastHit = os.clock()
                        if not target:GetAttribute("Dodging") then targetHumanoid:TakeDamage(target:GetAttribute("Shielding") and 3 or 9) end
                    end
                else
                    patrolIndex = patrolIndex % #offsets + 1
                    humanoid:MoveTo(spawn.Position + offset + offsets[patrolIndex])
                end
                task.wait(1)
            end
            if model.Parent then
                task.wait(15)
                model:Destroy()
                if workspace:GetAttribute("ArrakisBuilt") then spawnAlly(faction, index) end
            end
        end)
    end
    for _, faction in ipairs({"Fremen", "Atreides"}) do
        spawnAlly(faction, 1)
        spawnAlly(faction, 2)
    end
end)

remote.OnServerEvent:Connect(function(player, action, arg)
    if action == "Faction" and factions[arg] then
        player:SetAttribute("Faction", arg)
        player:SetAttribute("Equipment", loadouts[arg])
        local spawn = spawnFor(player)
        if spawn and player.Character then player.Character:PivotTo(spawn.CFrame + Vector3.new(0, 5, 0)) end
        notify(player, "Facción: " .. arg)
    elseif action == "Water" then
        local now = os.clock()
        if lastWater[player] and now - lastWater[player] < 8 then
            notify(player, "El destiltraje se está regenerando")
            return
        end
        lastWater[player] = now
        player:SetAttribute("Water", 100)
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 35) end
        notify(player, "Destiltraje activado: agua reciclada y salud recuperada")
    elseif action == "MissionNext" then
        notify(player, "Completa los objetivos del contrato para avanzar")
    elseif action == "Shield" then
        local enabled = arg == true
        player:SetAttribute("Shielding", enabled)
        notify(player, enabled and "Escudo personal activado" or "Escudo personal desactivado")
    elseif action == "Dodge" then
        local now = os.clock()
        if now - (lastDodge[player] or 0) < 4 then return end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or humanoid.Health <= 0 then return end
        lastDodge[player] = now
        player:SetAttribute("Dodging", true)
        local direction = humanoid.MoveDirection
        if direction.Magnitude < 0.1 then direction = root.CFrame.LookVector end
        root.AssemblyLinearVelocity = Vector3.new(direction.X * 62, math.max(root.AssemblyLinearVelocity.Y, 12), direction.Z * 62)
        task.delay(0.7, function() if player.Parent then player:SetAttribute("Dodging", false) end end)
    elseif action == "Flight" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local vehicle = seat and seat:FindFirstAncestorOfClass("Model")
        if seat and seat.Name == "PilotSeat" and vehicle and vehicle.Name == "Ornitóptero" then
            seat:SetAttribute("FlightAxis", math.clamp(tonumber(arg) or 0, -1, 1))
        end
    elseif action == "Travel" then
        local destinations = {
            CuencaHagga = true, Arrakeen = true, SietchTabr = true, PuebloHarko = true,
            DesiertoProfundo = true, Caladan = true, RefugiosDesierto = true, MurallaEscudo = true,
        }
        local now = os.clock()
        if not destinations[arg] then return end
        if now - (lastTravel[player] or 0) < 60 then
            notify(player, "El navegador estelar necesita 60 segundos para recalibrarse")
            return
        end
        local zones = workspace:FindFirstChild("ArrakisMap") and workspace.ArrakisMap:FindFirstChild("Zonas del plan")
        local zone = zones and zones:FindFirstChild(arg)
        local marker = zone and zone:FindFirstChild("Marcador de zona")
        local character = player.Character
        local destinationCFrame = marker and (marker:IsA("BasePart") and marker.CFrame or marker:IsA("Model") and marker:GetPivot())
        if destinationCFrame and character and character:FindFirstChild("HumanoidRootPart") then
            local foundation = workspace:FindFirstChild("ArrakisFoundation")
            local groundY = foundation and foundation.Position.Y + foundation.Size.Y / 2 or destinationCFrame.Position.Y - 25
            character:PivotTo(CFrame.new(destinationCFrame.Position.X, groundY + 5, destinationCFrame.Position.Z - 14))
            lastTravel[player] = now
            notify(player, "Llegada a " .. (zone:GetAttribute("Region") or arg))
        else
            notify(player, "Esa ruta todavía no está disponible")
        end
    elseif action == "Attack" then
        local now = os.clock()
        local profile = combatProfiles[player:GetAttribute("Faction")] or combatProfiles.Fremen
        if now - (lastAttack[player] or 0) < profile.Cooldown then return end
        lastAttack[player] = now
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {character}
        local hit = workspace:Raycast(root.Position, root.CFrame.LookVector * profile.Range, params)
        if hit then
            local model = hit.Instance:FindFirstAncestorOfClass("Model")
            local humanoid = model and model:FindFirstChildOfClass("Humanoid")
            if humanoid and model ~= character then
                local targetPlayer = Players:GetPlayerFromCharacter(model)
                local targetFaction = targetPlayer and targetPlayer:GetAttribute("Faction") or model:GetAttribute("Faction")
                if targetFaction ~= player:GetAttribute("Faction") then
                    local damage = profile.Damage
                    if targetPlayer and targetPlayer:GetAttribute("Dodging") then damage = 0
                    elseif targetPlayer and targetPlayer:GetAttribute("Shielding") then damage = 4 end
                    if damage > 0 then
                        humanoid:SetAttribute("LastDamagerUserId", player.UserId)
                        humanoid:TakeDamage(damage)
                    end
                end
            end
        end
    end
end)

-- Día de seis minutos y noche de cuatro minutos, con tormentas únicamente nocturnas.
task.spawn(function()
    local tick = 0
    local wasNight = false
    while true do
        tick += 1
        local phase = (tick % 50) / 50
        local night = phase >= 0.6
        Lighting.ClockTime = night and (18 + ((phase - 0.6) / 0.4) * 12) % 24 or (6 + (phase / 0.6) * 12)
        workspace:SetAttribute("Night", night)
        if night and not wasNight then
            workspace:SetAttribute("NightCompleted", false)
            workspace:SetAttribute("NightStartedAt", os.clock())
            workspace:SetAttribute("StormActive", true)
            for _, player in ipairs(Players:GetPlayers()) do
                player:SetAttribute("Storm", true)
                player:SetAttribute("NightSurvived", false)
                nightAliveSince[player] = nil
            end
            task.delay(235, function() workspace:SetAttribute("NightCompleted", true) end)
            task.delay(90, function()
                workspace:SetAttribute("StormActive", false)
                for _, player in ipairs(Players:GetPlayers()) do player:SetAttribute("Storm", false) end
            end)
        end
        if wasNight and not night then
            for _, player in ipairs(Players:GetPlayers()) do
                local startedAt = nightAliveSince[player]
                local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                player:SetAttribute("NightSurvived", startedAt ~= nil and os.clock() - startedAt >= 235 and humanoid ~= nil and humanoid.Health > 0)
                nightAliveSince[player] = nil
            end
        end
        wasNight = night
        task.wait(12)
    end
end)

-- Solo cuenta como noche sobrevivida si el jugador estuvo vivo desde el inicio hasta el amanecer.
task.spawn(function()
    while true do
        if workspace:GetAttribute("Night") then
            local now = os.clock()
            local nightStartedAt = workspace:GetAttribute("NightStartedAt") or now
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    if not nightAliveSince[player] then
                        nightAliveSince[player] = now - nightStartedAt <= 8 and nightStartedAt or now
                    end
                else
                    nightAliveSince[player] = nil
                end
            end
        end
        task.wait(1)
    end
end)

-- La tormenta hiere fuera de los refugios y los puestos de facción.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local shelters = {}
    for _, item in ipairs(map:GetDescendants()) do
        if item:IsA("BasePart") and item.Name:lower():find("refugio") then table.insert(shelters, item) end
    end
    while true do
        if workspace:GetAttribute("StormActive") then
            for _, player in ipairs(Players:GetPlayers()) do
                local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if root and humanoid and humanoid.Health > 0 then
                    local safe = false
                    for _, item in ipairs(shelters) do
                        if item.Parent and (root.Position - item.Position).Magnitude < 48 then
                            safe = true; break
                        end
                    end
                    if not safe and not player:GetAttribute("Dodging") then
                        humanoid:TakeDamage(player:GetAttribute("Shielding") and 1 or 5)
                    end
                end
            end
        end
        task.wait(5)
    end
end)

-- Especia colocada sobre el campo del mapa existente; cada fragmento se reclama una sola vez.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local deposit
    for _, item in ipairs(map:GetDescendants()) do
        local name = item.Name:lower()
        if item:IsA("BasePart") and (name:find("especia") or name:find("spice")) then deposit = item; break end
    end
    if not deposit then warn("No se encontró un campo de especia en ArrakisMap"); return end
    local foundation = workspace:FindFirstChild("ArrakisFoundation")
    local groundY = foundation and foundation.Position.Y + foundation.Size.Y / 2 or deposit.Position.Y
    local rng = Random.new()
    local function createShard(position)
        local shard = Instance.new("Part")
        shard.Name = "Melange"
        shard.Shape = Enum.PartType.Ball
        shard.Size = Vector3.new(2, 2, 2)
        shard.Material = Enum.Material.Neon
        shard.Color = Color3.fromRGB(255, 117, 30)
        shard.Anchored = true
        shard.CanCollide = false
        shard.Position = position
        shard:SetAttribute("Claimed", false)
        shard.Parent = map
        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = "Recolectar"
        prompt.ObjectText = "Especia"
        prompt.HoldDuration = 1
        prompt.Parent = shard
        prompt.Triggered:Connect(function(player)
            if not shard.Parent or shard:GetAttribute("Claimed") then return end
            shard:SetAttribute("Claimed", true)
            prompt.Enabled = false
            shard:Destroy()
            player:SetAttribute("Spice", (player:GetAttribute("Spice") or 0) + 1)
            progressMission(player, "CollectSpice", 1)
            notify(player, "Especia recogida")
            task.delay(18, function()
                if map.Parent then createShard(position) end
            end)
        end)
    end
    for _ = 1, 18 do
        local position = Vector3.new(deposit.Position.X + rng:NextNumber(-deposit.Size.X / 2, deposit.Size.X / 2), groundY + 2.5, deposit.Position.Z + rng:NextNumber(-deposit.Size.Z / 2, deposit.Size.Z / 2))
        createShard(position)
    end

    -- Thumper interactivo y encuentro breve de Shai-Hulud a escala monumental.
    local oldThumper = map:FindFirstChild("Thumper")
    if oldThumper then oldThumper:Destroy() end
    local thumper = Instance.new("Model")
    thumper.Name = "Thumper"
    thumper.Parent = map
    local base = Instance.new("Part")
    base.Name = "Base del thumper"; base.Shape = Enum.PartType.Cylinder
    base.Size = Vector3.new(12, 3, 12); base.CFrame = CFrame.new(deposit.Position.X + 80, groundY + 2, deposit.Position.Z) * CFrame.Angles(0, 0, math.pi / 2)
    base.Anchored = true; base.Material = Enum.Material.Metal; base.Color = Color3.fromRGB(57, 55, 49); base.Parent = thumper
    local striker = Instance.new("Part")
    striker.Name = "Piston"; striker.Size = Vector3.new(4, 17, 4); striker.Position = base.Position + Vector3.new(0, 9, 0)
    striker.Anchored = true; striker.Material = Enum.Material.Metal; striker.Color = Color3.fromRGB(140, 103, 56); striker.Parent = thumper
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Activar pulso"; prompt.ObjectText = "Thumper fremen"; prompt.HoldDuration = 1.5
    prompt.MaxActivationDistance = 14; prompt.Parent = striker
    local active = false
    prompt.Triggered:Connect(function(player)
        if active then notify(player, "El thumper está atrayendo al gusano"); return end
        active = true; prompt.Enabled = false
        progressMission(player, "Thumper", 1)
        notify(player, "Pulso sísmico activo: ¡aléjate del campo!")
        local worm = Instance.new("Model")
        worm.Name = "Shai-Hulud"
        worm.Parent = workspace
        local segments = {}
        for i = 1, 14 do
            local segment = Instance.new("Part")
            segment.Name = i == 1 and "Cabeza de Shai-Hulud" or "Anillo de Shai-Hulud"
            segment.Shape = Enum.PartType.Ball
            segment.Size = Vector3.new(i == 1 and 42 or 34, i == 1 and 38 or 31, 40)
            segment.Anchored = true; segment.CanCollide = false
            segment.Material = Enum.Material.Sandstone
            segment.Color = Color3.fromRGB(147 + (i % 3) * 8, 111 + (i % 3) * 6, 74)
            segment.Parent = worm
            segments[i] = segment
        end
        task.spawn(function()
            local start = base.Position + Vector3.new(-260, 15, -90)
            local finish = base.Position + Vector3.new(260, 15, 90)
            local direction = (finish - start).Unit
            local hitPlayers = {}
            for frame = 1, 120 do
                local head = start:Lerp(finish, frame / 120)
                for i, segment in ipairs(segments) do
                    local offset = (i - 1) * 21
                    local center = head - direction * offset
                    segment.Position = center + Vector3.new(0, math.sin(frame * 0.11 + i * 0.4) * 5, math.cos(frame * 0.07 + i * 0.35) * 3)
                end
                for _, target in ipairs(Players:GetPlayers()) do
                    if not hitPlayers[target] then
                        local root = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                        local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
                        if root and humanoid and humanoid.Health > 0 and (root.Position - segments[1].Position).Magnitude < 42 then
                            hitPlayers[target] = true; humanoid:TakeDamage(70)
                        end
                    end
                end
                task.wait(0.25)
            end
            worm:Destroy()
            task.wait(60)
            if thumper.Parent then active = false; prompt.Enabled = true end
        end)
    end)
end)

-- Valida objetivos de llegada usando partes de referencia del mapa, no eventos del cliente.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local zones = map:WaitForChild("Zonas del plan")
    local function worldPosition(target)
        if target:IsA("BasePart") then return target.Position end
        if target:IsA("Model") then return target:GetPivot().Position end
        return nil
    end
    local function near(player, target, radius)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local position = target and worldPosition(target)
        return root and position and (root.Position - position).Magnitude <= radius
    end
    local function findSpiceDestination()
        local basin = zones:FindFirstChild("CuencaHagga")
        local marker = basin and basin:FindFirstChild("Marcador de zona")
        if marker and worldPosition(marker) then return marker end
        for _, item in ipairs(map:GetDescendants()) do
            if item:IsA("BasePart") and (item.Name:lower():find("campo de especia") or item.Name:lower():find("depósito de especia")) then
                return item
            end
        end
        return nil
    end
    while true do
        for _, player in ipairs(Players:GetPlayers()) do
            local step = player:GetAttribute("MissionStep") or 1
            local currentAction = missionActions[step]
            if currentAction == "ReachSpice" then
                local destination = findSpiceDestination()
                if destination and near(player, destination, 140) then progressMission(player, currentAction) end
            elseif currentAction == "StormShelter" and workspace:GetAttribute("StormActive") then
                local shelter = zones:FindFirstChild("RefugiosDesierto")
                local building = shelter and (shelter:FindFirstChild("Refugio de tormenta") or shelter:FindFirstChild("Marcador de zona"))
                if building and near(player, building, 70) then progressMission(player, currentAction) end
            elseif currentAction == "ReachArrakeen" or currentAction == "ReachShieldWall" then
                local name = currentAction == "ReachArrakeen" and "Arrakeen" or "MurallaEscudo"
                local region = zones:FindFirstChild(name)
                local marker = region and region:FindFirstChild("Marcador de zona")
                if marker and near(player, marker, 120) then progressMission(player, currentAction) end
            elseif currentAction == "ReturnCamp" or currentAction == "FinishContract" then
                local camp = map:FindFirstChild(player:GetAttribute("Faction") or "Fremen")
                local spawn
                if camp then for _, item in ipairs(camp:GetDescendants()) do if item:IsA("SpawnLocation") then spawn = item; break end end end
                if spawn and near(player, spawn, 75) then progressMission(player, currentAction) end
            elseif currentAction == "SurviveNight" and not workspace:GetAttribute("Night") then
                if player:GetAttribute("NightSurvived") then
                    progressMission(player, currentAction)
                    player:SetAttribute("NightSurvived", false)
                end
            end
        end
        task.wait(2)
    end
end)
