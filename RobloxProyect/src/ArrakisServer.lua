-- Dune Experience: servidor principal de supervivencia, facciones y combate.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local DataStoreService = game:GetService("DataStoreService")
local PathfindingService = game:GetService("PathfindingService")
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
-- 30 misiones: diez por facción. X días no está especificado; valor editable inicial: 72 horas por misión.
local MISSION_LIMIT_SECONDS=3*24*60*60
local missionsByFaction={
 Fremen={
 {Title="Encuentra los campos del Erg",Description="Localiza los campos de melange.",Action="ReachSpice",Target=1,RewardCredits=15},
 {Title="Recoge cinco fragmentos de melange",Description="Recolecta cinco unidades.",Action="CollectSpice",Target=5,RewardCredits=20},
 {Title="Intercambia melange en el sietch",Description="Vende tres unidades.",Action="SellSpice",Target=3,RewardCredits=25},
 {Title="Regresa a Sietch Tabr",Description="Vuelve a tu refugio.",Action="ReachSietchTabr",Target=1,RewardCredits=20},
 {Title="Resiste la tormenta",Description="Entra en el refugio durante la tormenta.",Action="StormShelter",Target=1,RewardCredits=25},
 {Title="Despierta al desierto",Description="Activa el thumper.",Action="Thumper",Target=1,RewardCredits=30},
 {Title="Atraviesa una noche de Arrakis",Description="Sobrevive del anochecer al amanecer.",Action="SurviveNight",Target=1,RewardCredits=40},
 {Title="Cruza la Muralla Escudo",Description="Encuentra un paso entre los macizos.",Action="ReachShieldWall",Target=1,RewardCredits=35},
 {Title="Vuelve al hogar",Description="Regresa a la base Fremen.",Action="ReturnCamp",Target=1,RewardCredits=25},
 {Title="Entrega el contrato Fremen",Description="Entrega la cadena en el tablón.",Action="FinishContract",Target=1,RewardCredits=0}},
 Atreides={
 {Title="Visita la fortaleza de Caladan",Description="Reconoce la sede costera.",Action="ReachCaladan",Target=1,RewardCredits=20},
 {Title="Asegura tu presencia en Arrakeen",Description="Llega a la ciudad monumental.",Action="ReachArrakeen",Target=1,RewardCredits=20},
 {Title="Reconoce el campo de especia",Description="Localiza el campo de melange.",Action="ReachSpice",Target=1,RewardCredits=20},
 {Title="Reúne muestras de melange",Description="Recoge cuatro unidades.",Action="CollectSpice",Target=4,RewardCredits=25},
 {Title="Registra el intercambio",Description="Vende dos unidades.",Action="SellSpice",Target=2,RewardCredits=25},
 {Title="Explora la Muralla Escudo",Description="Alcanza un paso rocoso.",Action="ReachShieldWall",Target=1,RewardCredits=35},
 {Title="Busca cobertura",Description="Entra en el refugio durante la tormenta.",Action="StormShelter",Target=1,RewardCredits=30},
 {Title="Completa una guardia nocturna",Description="Sobrevive a una noche completa.",Action="SurviveNight",Target=1,RewardCredits=40},
 {Title="Regresa a Arrakeen",Description="Vuelve a la base Atreides.",Action="ReturnCamp",Target=1,RewardCredits=30},
 {Title="Entrega el contrato Atreides",Description="Entrega la cadena en el tablón.",Action="FinishContract",Target=1,RewardCredits=0}},
 Harkonnen={
 {Title="Vuelve a Carthag",Description="Localiza Pueblo Harko.",Action="ReachPuebloHarko",Target=1,RewardCredits=20},
 {Title="Localiza el depósito de melange",Description="Encuentra el campo de especia.",Action="ReachSpice",Target=1,RewardCredits=20},
 {Title="Recoge seis unidades",Description="Reúne seis fragmentos.",Action="CollectSpice",Target=6,RewardCredits=30},
 {Title="Vende cuatro unidades",Description="Intercambia cuatro unidades.",Action="SellSpice",Target=4,RewardCredits=30},
 {Title="Reconoce Arrakeen",Description="Llega a la explanada.",Action="ReachArrakeen",Target=1,RewardCredits=25},
 {Title="Activa el thumper",Description="Enciende el dispositivo sísmico.",Action="Thumper",Target=1,RewardCredits=35},
 {Title="Inspecciona la Muralla Escudo",Description="Alcanza sus formaciones rocosas.",Action="ReachShieldWall",Target=1,RewardCredits=35},
 {Title="Sobrevive a la tormenta",Description="Busca el bunker anti-Coriolis.",Action="StormShelter",Target=1,RewardCredits=35},
 {Title="Vuelve a Pueblo Harko",Description="Regresa al puesto Harkonnen.",Action="ReturnCamp",Target=1,RewardCredits=30},
 {Title="Entrega el contrato Harkonnen",Description="Entrega la cadena en el tablón.",Action="FinishContract",Target=1,RewardCredits=0}}
}
local lastAttack,lastTravel,lastDodge,lastWater,nightAliveSince={},{},{},{},{}
local wormRiders,wormSteering={},{}
local missionAction=ReplicatedStorage:FindFirstChild("ArrakisMissionAction") or Instance.new("BindableEvent")
missionAction.Name="ArrakisMissionAction"; missionAction.Parent=ReplicatedStorage
local function notify(player, message) remote:FireClient(player, "Toast", message) end
local function campaignAttribute(faction,field) return "Campaign"..field.."_"..faction end
local function ensureCampaign(player,faction)
 if not factions[faction] then return end
 if player:GetAttribute(campaignAttribute(faction,"Step"))==nil then player:SetAttribute(campaignAttribute(faction,"Step"),1) end
 if player:GetAttribute(campaignAttribute(faction,"Progress"))==nil then player:SetAttribute(campaignAttribute(faction,"Progress"),0) end
 if player:GetAttribute(campaignAttribute(faction,"StartedAt"))==nil then player:SetAttribute(campaignAttribute(faction,"StartedAt"),os.time()) end
end
local function getCampaign(player,faction)
 faction=factions[faction] and faction or "Fremen"; ensureCampaign(player,faction)
 return {Step=math.clamp(tonumber(player:GetAttribute(campaignAttribute(faction,"Step"))) or 1,1,10),
 Progress=math.max(0,tonumber(player:GetAttribute(campaignAttribute(faction,"Progress"))) or 0),
 StartedAt=math.max(0,tonumber(player:GetAttribute(campaignAttribute(faction,"StartedAt"))) or os.time())}
end
local function currentMission(player)
 local faction=factions[player:GetAttribute("Faction")] and player:GetAttribute("Faction") or "Fremen"
 local campaign=getCampaign(player,faction); return missionsByFaction[faction][campaign.Step],campaign,faction
end
local function applyMission(player,announce)
 local mission,campaign=currentMission(player)
 player:SetAttribute("MissionStep",campaign.Step); player:SetAttribute("MissionProgress",math.clamp(campaign.Progress,0,mission.Target))
 player:SetAttribute("MissionTarget",mission.Target); player:SetAttribute("Mission",mission.Title)
 player:SetAttribute("MissionDescription",mission.Description); player:SetAttribute("MissionStartedAt",campaign.StartedAt)
 player:SetAttribute("MissionDeadlineAt",campaign.StartedAt+MISSION_LIMIT_SECONDS)
 if announce then remote:FireClient(player,"Mission",mission.Title) end
end
local function resetExpiredMission(player)
 local _,campaign,faction=currentMission(player)
 if campaign.StartedAt+MISSION_LIMIT_SECONDS<=os.time() then
  player:SetAttribute(campaignAttribute(faction,"Progress"),0)
  player:SetAttribute(campaignAttribute(faction,"StartedAt"),os.time())
  applyMission(player,true); notify(player,"El plazo de esta misión expiró. Se reinició el objetivo actual; conservas los anteriores.")
  return true
 end
 return false
end
local function progressMission(player,action,amount)
 if not player or not player.Parent or resetExpiredMission(player) then return end
 local mission,campaign,faction=currentMission(player); if action~=mission.Action then return end
 local progress=math.min(mission.Target,campaign.Progress+math.max(1,math.floor(tonumber(amount) or 1)))
 player:SetAttribute(campaignAttribute(faction,"Progress"),progress); player:SetAttribute("MissionProgress",progress)
 if progress>=mission.Target then
  local reward=math.max(0,tonumber(mission.RewardCredits) or 0)
  if reward>0 then player:SetAttribute("Credits",(player:GetAttribute("Credits") or 0)+reward) end
  if campaign.Step>=10 then
   player:SetAttribute("ContractsCompleted",(player:GetAttribute("ContractsCompleted") or 0)+1)
   player:SetAttribute(campaignAttribute(faction,"Step"),1); player:SetAttribute(campaignAttribute(faction,"Progress"),0)
   player:SetAttribute(campaignAttribute(faction,"StartedAt"),os.time())
   player:SetAttribute("Credits",(player:GetAttribute("Credits") or 0)+200)
   applyMission(player,true); notify(player,"Contrato "..faction.." entregado: +200 créditos. Comienza una nueva cadena.")
  else
   local nextStep=campaign.Step+1
   player:SetAttribute(campaignAttribute(faction,"Step"),nextStep); player:SetAttribute(campaignAttribute(faction,"Progress"),0)
   player:SetAttribute(campaignAttribute(faction,"StartedAt"),os.time()); applyMission(player,true)
   notify(player,"Objetivo completado: "..missionsByFaction[faction][nextStep].Title..(reward>0 and (" · +"..reward.." créditos") or ""))
  end
 else applyMission(player,false); notify(player,"Progreso: "..progress.."/"..mission.Target.." · "..mission.Title) end
end
missionAction.Event:Connect(progressMission)
local function releaseWormRider(player)
 local state=wormRiders[player]; if not state then return end
 wormRiders[player]=nil; wormSteering[player]=nil; if state.Rider==player then state.Rider=nil end
 local character=player.Character; local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if humanoid then humanoid.PlatformStand=false; humanoid.AutoRotate=true; humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
 player:SetAttribute("WormRiding",false)
 local root=character and character:FindFirstChild("HumanoidRootPart"); if root then root.AssemblyLinearVelocity=Vector3.new(0,18,0) end
end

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
 player:SetAttribute("Faction","Fremen"); player:SetAttribute("Equipment",loadouts.Fremen)
 player:SetAttribute("WormHooks",true); player:SetAttribute("WormRiding",false)
 player:SetAttribute("Spice",0); player:SetAttribute("Water",100); player:SetAttribute("Shielding",false)
 player:SetAttribute("Dodging",false); player:SetAttribute("Storm",false); player:SetAttribute("NightSurvived",false)
 player:SetAttribute("Credits",0); player:SetAttribute("ContractsCompleted",0)
 for faction in pairs(factions) do ensureCampaign(player,faction) end
 applyMission(player,false); spawnFor(player)
 task.spawn(function()
  local ok,saved=pcall(function() return progressStore:GetAsync("player_"..player.UserId) end)
  if ok and type(saved)=="table" and player.Parent then
   if factions[saved.Faction] then
    player:SetAttribute("Faction",saved.Faction); player:SetAttribute("Equipment",loadouts[saved.Faction])
    player:SetAttribute("WormHooks",saved.Faction=="Fremen")
   end
   player:SetAttribute("Spice",math.max(0,tonumber(saved.Spice) or 0))
   player:SetAttribute("Credits",math.max(0,tonumber(saved.Credits) or 0))
   player:SetAttribute("ContractsCompleted",math.max(0,tonumber(saved.ContractsCompleted) or 0))
   if type(saved.Campaigns)=="table" then
    for faction in pairs(factions) do
     local c=saved.Campaigns[faction]
     if type(c)=="table" then
      player:SetAttribute(campaignAttribute(faction,"Step"),math.clamp(tonumber(c.Step) or 1,1,10))
      player:SetAttribute(campaignAttribute(faction,"Progress"),math.max(0,tonumber(c.Progress) or 0))
      player:SetAttribute(campaignAttribute(faction,"StartedAt"),math.max(0,tonumber(c.StartedAt) or os.time()))
     end
    end
   elseif factions[saved.Faction] then
    local f=saved.Faction; local step=math.clamp(tonumber(saved.MissionStep) or 1,1,10)
    player:SetAttribute(campaignAttribute(f,"Step"),step)
    player:SetAttribute(campaignAttribute(f,"Progress"),math.clamp(tonumber(saved.MissionProgress) or 0,0,missionsByFaction[f][step].Target))
    player:SetAttribute(campaignAttribute(f,"StartedAt"),os.time())
   end
   applyMission(player,true); resetExpiredMission(player); spawnFor(player)
  elseif not ok then warn("No se pudo cargar el progreso de "..player.Name..": "..tostring(saved)) end
 end)
 player.CharacterAdded:Connect(function(character)
  nightAliveSince[player]=nil; player:SetAttribute("NightSurvived",false); releaseWormRider(player)
  task.wait(0.25); local spawn=spawnFor(player); local humanoid=character:FindFirstChildOfClass("Humanoid")
  if humanoid then
   humanoid.MaxHealth=120
   humanoid.Health=120
   humanoid.Died:Connect(function()
    local lastNpcHitAt=tonumber(humanoid:GetAttribute("LastArrakisNPCHitAt"))
    if lastNpcHitAt and os.clock()-lastNpcHitAt<=12 then
     local currentSpice=math.max(0,tonumber(player:GetAttribute("Spice")) or 0)
     local stolen=math.floor(currentSpice*0.2)
     if stolen>0 then
      player:SetAttribute("Spice",currentSpice-stolen)
      local sourceFaction=humanoid:GetAttribute("LastArrakisNPCHitFaction") or "enemiga"
      notify(player,"Una patrulla "..tostring(sourceFaction).." se llevó "..stolen.." de melange al derrotarte.")
     end
    end
   end)
  end
  if spawn and character:FindFirstChild("HumanoidRootPart") then character:PivotTo(spawn.CFrame+Vector3.new(0,5,0)) end
 end)
end)
local function savePlayer(player)
 local campaigns={}
 for faction in pairs(factions) do campaigns[faction]={
  Step=tonumber(player:GetAttribute(campaignAttribute(faction,"Step"))) or 1,
  Progress=tonumber(player:GetAttribute(campaignAttribute(faction,"Progress"))) or 0,
  StartedAt=tonumber(player:GetAttribute(campaignAttribute(faction,"StartedAt"))) or os.time()} end
 local cur=getCampaign(player,player:GetAttribute("Faction"))
 local data={Faction=player:GetAttribute("Faction"),Spice=player:GetAttribute("Spice") or 0,
  Credits=player:GetAttribute("Credits") or 0,ContractsCompleted=player:GetAttribute("ContractsCompleted") or 0,
  Campaigns=campaigns,MissionStep=cur.Step,MissionProgress=cur.Progress}
 local ok,err=pcall(function() progressStore:UpdateAsync("player_"..player.UserId,function() return data end) end)
 if not ok then warn("No se pudo guardar el progreso de "..player.Name..": "..tostring(err)) end
end

Players.PlayerRemoving:Connect(function(player)
    releaseWormRider(player)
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
        local foundation = workspace:FindFirstChild("ArrakisFoundation")
        local groundY = foundation and foundation.Position.Y + foundation.Size.Y * 0.5 or marker.Position.Y
        local spawnPosition = Vector3.new(marker.Position.X, groundY + 4, marker.Position.Z) + patrolOffsets[index]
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
                    if bestDistance > 16 then
                        local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
                        local pathOk = pcall(function() path:ComputeAsync(npcRoot.Position, targetRoot.Position) end)
                        local waypoints = pathOk and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
                        if waypoints and #waypoints > 1 then
                            local waypoint = waypoints[2]
                            if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
                            humanoid:MoveTo(waypoint.Position)
                        else
                            humanoid:MoveTo(targetRoot.Position)
                        end
                    else
                        humanoid:MoveTo(targetRoot.Position)
                    end
                    if bestDistance < 6 and os.clock() - lastHit > 1.6 then
                        lastHit = os.clock()
                        if not target:GetAttribute("Dodging") then
                            targetHumanoid:SetAttribute("LastArrakisNPCHitAt", os.clock())
                            targetHumanoid:SetAttribute("LastArrakisNPCHitFaction", "Harkonnen")
                            targetHumanoid:TakeDamage(target:GetAttribute("Shielding") and 4 or 12)
                        end
                    end
                else
                    patrolIndex = patrolIndex % #patrolOffsets + 1
                    local patrolTarget = Vector3.new(marker.Position.X, groundY + 3, marker.Position.Z) + patrolOffsets[patrolIndex]
                    local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
                    local pathOk = pcall(function() path:ComputeAsync(npcRoot.Position, patrolTarget) end)
                    local waypoints = pathOk and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
                    if waypoints and #waypoints > 1 then
                        local waypoint = waypoints[2]
                        if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
                        humanoid:MoveTo(waypoint.Position)
                    else
                        humanoid:MoveTo(patrolTarget)
                    end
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

-- NPC aliados de las tres casas: protectores, guías y tablones de entrega.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local npcFolder = workspace:WaitForChild("ArrakisNPCs")
    local aidCooldown = {}
    local guidance = {
        [1] = "Busca la Cuenca de Hagga y localiza el campo de especia.",
        [2] = "Recolecta cinco fragmentos de melange.",
        [3] = "Vende tres unidades de especia al mercader.",
        [4] = "Durante la tormenta, entra en el refugio del desierto.",
        [5] = "Activa el thumper del Erg.",
        [6] = "Mantente con vida hasta el amanecer.",
        [7] = "Viaja hasta Arrakeen.",
        [8] = "Alcanza los pasos rocosos de la Muralla Escudo.",
        [9] = "Regresa al puesto de tu facción.",
        [10] = "Entrega la cadena en el tablón de tu casa.",
    }
    local styles = {
        Fremen = {Skin = Color3.fromRGB(151,111,79), Cloth = Color3.fromRGB(91,103,77), Accent = Color3.fromRGB(184,145,85), Enemies = {Harkonnen = true}},
        Atreides = {Skin = Color3.fromRGB(194,151,116), Cloth = Color3.fromRGB(61,86,105), Accent = Color3.fromRGB(191,157,91), Enemies = {Harkonnen = true}},
        Harkonnen = {Skin = Color3.fromRGB(169,128,104), Cloth = Color3.fromRGB(48,47,48), Accent = Color3.fromRGB(154,48,42), Enemies = {Fremen = true, Atreides = true}},
    }

    local function getCamp(faction)
        local camp = map:FindFirstChild(faction)
        if not camp then return nil, nil end
        for _, item in ipairs(camp:GetDescendants()) do
            if item:IsA("SpawnLocation") and item:GetAttribute("Faction") == faction then return camp, item end
        end
        return camp, nil
    end

    local function createBoard(faction, camp, spawn)
        if not camp or not spawn then return end
        local boardModel = camp:FindFirstChild("Tablón de contratos")
        if not boardModel then
            boardModel = Instance.new("Model")
            boardModel.Name = "Tablón de contratos"
            boardModel.Parent = camp
            local panel = Instance.new("Part")
            panel.Name = "Panel"
            panel.Size = Vector3.new(7, 6, 0.8)
            panel.CFrame = CFrame.new(spawn.Position + Vector3.new(0, 4, -13))
            panel.Anchored = true
            panel.Material = Enum.Material.WoodPlanks
            panel.Color = styles[faction].Cloth
            panel.Parent = boardModel
            local trim = Instance.new("Part")
            trim.Name = "Marco"
            trim.Size = Vector3.new(7.5, 6.5, 0.35)
            trim.CFrame = panel.CFrame * CFrame.new(0, 0, -0.48)
            trim.Anchored = true
            trim.Material = Enum.Material.Metal
            trim.Color = styles[faction].Accent
            trim.Parent = boardModel
            local surface = Instance.new("SurfaceGui")
            surface.Face = Enum.NormalId.Front
            surface.Parent = panel
            local title = Instance.new("TextLabel")
            title.Size = UDim2.fromScale(1, 1)
            title.BackgroundColor3 = Color3.fromRGB(35, 29, 23)
            title.TextColor3 = Color3.fromRGB(244, 220, 180)
            title.TextWrapped = true
            title.Font = Enum.Font.GothamBold
            title.TextSize = 17
            title.Text = "CONTRATOS DE CASA\n\nCompleta los diez objetivos\ny vuelve para entregar la cadena."
            title.Parent = surface
        end
        local panel = boardModel:FindFirstChild("Panel")
        if not panel or not panel:IsA("BasePart") then return end
        local prompt = panel:FindFirstChild("EntregaContrato")
        if not prompt then
            prompt = Instance.new("ProximityPrompt")
            prompt.Name = "EntregaContrato"
            prompt.ActionText = "Entregar contrato"
            prompt.ObjectText = "Tablón " .. faction
            prompt.HoldDuration = 1
            prompt.MaxActivationDistance = 12
            prompt.RequiresLineOfSight = false
            prompt.Parent = panel
        end
        if prompt:GetAttribute("ArrakisBound") then return end
        prompt:SetAttribute("ArrakisBound", true)
        prompt.Triggered:Connect(function(player)
            if player:GetAttribute("Faction") ~= faction then
                notify(player, "Este tablón pertenece a la casa " .. faction .. ".")
                return
            end
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if not root or (root.Position - panel.Position).Magnitude > prompt.MaxActivationDistance + 3 then return end
            local step = player:GetAttribute("MissionStep") or 1
            if step ~= 10 then
                local mission = currentMission(player)
                notify(player, "Aún no puedes entregar la cadena. Objetivo " .. step .. "/10: " .. mission.Title)
                return
            end
            progressMission(player, "FinishContract", 1)
        end)
    end

    local function spawnAlly(faction, role, index)
        local camp, spawn = getCamp(faction)
        if not camp or not spawn then
            warn("No se encontró el spawn de " .. faction .. " para sus NPC aliados.")
            return
        end
        local description = Instance.new("HumanoidDescription")
        local ok, model = pcall(function()
            return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
        end)
        description:Destroy()
        if not ok or not model then
            warn("No se pudo crear el NPC " .. faction .. ": " .. tostring(model))
            return
        end

        local protector = role == "Protector"
        local displayName
        if faction == "Harkonnen" then
            displayName = protector and "Guardia Harkonnen" or "Intendente Harkonnen"
        elseif faction == "Atreides" then
            displayName = protector and "Guardia Atreides" or "Guía Atreides"
        else
            displayName = protector and "Vigía Fremen" or "Guía Fremen"
        end
        model.Name = displayName .. " " .. tostring(index or 1)
        model:SetAttribute("Faction", faction)
        model:SetAttribute("Combatant", protector)
        model:SetAttribute("NPCAlly", true)
        model:SetAttribute("Role", role)
        model.Parent = npcFolder

        local root = model:FindFirstChild("HumanoidRootPart")
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid then model:Destroy(); return end
        local offset = protector
            and (index == 1 and Vector3.new(-18,3,14) or Vector3.new(-30,3,-18))
            or Vector3.new(18,3,-14)
        model:PivotTo(CFrame.new(spawn.Position + offset))
        pcall(function() root:SetNetworkOwner(nil) end)
        humanoid.MaxHealth = protector and 150 or 110
        humanoid.Health = humanoid.MaxHealth
        humanoid.WalkSpeed = protector and 12 or 9
        humanoid.DisplayName = displayName

        local colors = model:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors")
        colors.HeadColor3 = styles[faction].Skin
        colors.TorsoColor3 = styles[faction].Cloth
        colors.LeftArmColor3 = styles[faction].Cloth
        colors.RightArmColor3 = styles[faction].Cloth
        colors.LeftLegColor3 = styles[faction].Cloth
        colors.RightLegColor3 = styles[faction].Cloth
        colors.Parent = model

        local prompt = Instance.new("ProximityPrompt")
        prompt.Name = protector and "Pedir asistencia" or "Consultar guía"
        prompt.ActionText = protector and "Pedir asistencia" or "Consultar contrato"
        prompt.ObjectText = displayName
        prompt.HoldDuration = 0.6
        prompt.MaxActivationDistance = 11
        prompt.RequiresLineOfSight = false
        prompt.Parent = root
        prompt.Triggered:Connect(function(player)
            if player:GetAttribute("Faction") ~= faction then
                notify(player, "Este personaje sirve a la casa " .. faction .. ".")
                return
            end
            if not protector then
                local step = player:GetAttribute("MissionStep") or 1
                local mission = currentMission(player)
                notify(player, "Guía de " .. faction .. ": " .. (mission.Description or guidance[step] or "Consulta el tablón de tu casa."))
                return
            end
            local now = os.clock()
            if now - (aidCooldown[player] or 0) < 30 then
                notify(player, "El equipo de apoyo necesita 30 segundos.")
                return
            end
            aidCooldown[player] = now
            player:SetAttribute("Water", 100)
            local targetHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if targetHumanoid and targetHumanoid.Health > 0 then
                targetHumanoid.Health = math.min(targetHumanoid.MaxHealth, targetHumanoid.Health + 30)
            end
            notify(player, "El protector te reabasteció: agua y hasta 30 de salud.")
        end)

        task.spawn(function()
            local patrolIndex, lastHit = 0, 0
            local patrol = {Vector3.new(0,0,0), Vector3.new(26,0,0), Vector3.new(0,0,26), Vector3.new(-26,0,0)}
            while model.Parent and humanoid.Health > 0 do
                local npcRoot = model:FindFirstChild("HumanoidRootPart")
                if not npcRoot then break end
                local target, targetHumanoid, targetRoot, bestDistance
                bestDistance = protector and 82 or 0
                if protector then
                    for _, player in ipairs(Players:GetPlayers()) do
                        if styles[faction].Enemies[player:GetAttribute("Faction")] then
                            local character = player.Character
                            local candidateHumanoid = character and character:FindFirstChildOfClass("Humanoid")
                            local candidateRoot = character and character:FindFirstChild("HumanoidRootPart")
                            if candidateHumanoid and candidateRoot and candidateHumanoid.Health > 0 then
                                local distance = (candidateRoot.Position - npcRoot.Position).Magnitude
                                if distance < bestDistance then
                                    target, targetHumanoid, targetRoot, bestDistance = player, candidateHumanoid, candidateRoot, distance
                                end
                            end
                        end
                    end
                end
                if target and targetRoot and targetHumanoid then
                    humanoid:MoveTo(targetRoot.Position)
                    if bestDistance < 5.5 and os.clock() - lastHit > 1.8 then
                        lastHit = os.clock()
                        if not target:GetAttribute("Dodging") then
                            targetHumanoid:SetAttribute("LastArrakisNPCHitAt", os.clock())
                            targetHumanoid:SetAttribute("LastArrakisNPCHitFaction", faction)
                            targetHumanoid:TakeDamage(target:GetAttribute("Shielding") and 3 or 9)
                        end
                    end
                else
                    patrolIndex = patrolIndex % #patrol + 1
                    humanoid:MoveTo(spawn.Position + offset + patrol[patrolIndex])
                end
                task.wait(1)
            end
            if model.Parent then
                task.wait(15)
                if model.Parent then model:Destroy() end
                if workspace:GetAttribute("ArrakisBuilt") and camp.Parent then spawnAlly(faction, role, index) end
            end
        end)
    end

    Players.PlayerRemoving:Connect(function(player) aidCooldown[player] = nil end)

    -- Habitantes civiles que recorren las ciudades; son neutrales y no pueden ser objetivos.
    local civilianZones = {
        {Region = "Arrakeen", Faction = "Atreides"},
        {Region = "SietchTabr", Faction = "Fremen"},
        {Region = "PuebloHarko", Faction = "Harkonnen"},
        {Region = "Caladan", Faction = "Atreides"},
    }
    local function spawnCivilian(definition, index)
        local zones = map:FindFirstChild("Zonas del plan")
        local region = zones and zones:FindFirstChild(definition.Region)
        local marker = region and region:FindFirstChild("Marcador de zona")
        if not marker then return end
        local description = Instance.new("HumanoidDescription")
        local ok, model = pcall(function()
            return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
        end)
        description:Destroy()
        if not ok or not model then
            warn("No se pudo crear civil en " .. definition.Region .. ": " .. tostring(model))
            return
        end
        model.Name = "Habitante " .. definition.Region .. " " .. index
        model:SetAttribute("Faction", definition.Faction)
        model:SetAttribute("Combatant", false)
        model:SetAttribute("NPCAlly", true)
        model:SetAttribute("Role", "Civilian")
        model.Parent = npcFolder
        local root = model:FindFirstChild("HumanoidRootPart")
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid then model:Destroy(); return end
        local foundation = workspace:FindFirstChild("ArrakisFoundation")
        local groundY = foundation and foundation.Position.Y + foundation.Size.Y * 0.5 or marker.Position.Y
        local center = Vector3.new(marker.Position.X, groundY + 4, marker.Position.Z)
        local angle = index * math.pi
        model:PivotTo(CFrame.new(center + Vector3.new(math.cos(angle) * 32, 0, math.sin(angle) * 32)))
        pcall(function() root:SetNetworkOwner(nil) end)
        humanoid.WalkSpeed = 6
        humanoid.DisplayName = definition.Faction == "Fremen" and "Habitante Fremen"
            or definition.Faction == "Atreides" and "Habitante Atreides" or "Trabajador Harkonnen"
        local colors = model:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors")
        if definition.Faction == "Fremen" then
            colors.TorsoColor3 = Color3.fromRGB(91, 103, 77)
            colors.HeadColor3 = Color3.fromRGB(151, 111, 79)
        elseif definition.Faction == "Atreides" then
            colors.TorsoColor3 = Color3.fromRGB(61, 86, 105)
            colors.HeadColor3 = Color3.fromRGB(194, 151, 116)
        else
            colors.TorsoColor3 = Color3.fromRGB(48, 47, 48)
            colors.HeadColor3 = Color3.fromRGB(169, 128, 104)
        end
        colors.Parent = model
        task.spawn(function()
            local step = 0
            local radius = 24 + index * 6
            while model.Parent and humanoid.Health > 0 do
                step += 1
                local destination = center + Vector3.new(math.cos(step * 0.65 + index) * radius, 0,
                    math.sin(step * 0.65 + index) * radius)
                local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
                local pathOk = pcall(function() path:ComputeAsync(root.Position, destination) end)
                local waypoints = pathOk and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
                if waypoints and #waypoints > 1 then
                    for waypointIndex = 2, math.min(#waypoints, 4) do
                        if not model.Parent then break end
                        local waypoint = waypoints[waypointIndex]
                        if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
                        humanoid:MoveTo(waypoint.Position)
                        task.wait(2)
                    end
                else
                    humanoid:MoveTo(destination)
                    task.wait(3)
                end
                task.wait(1.5)
            end
        end)
    end
    for _, definition in ipairs(civilianZones) do
        for index = 1, 2 do spawnCivilian(definition, index) end
    end

    for _, faction in ipairs({"Fremen", "Atreides", "Harkonnen"}) do
        local camp, spawn = getCamp(faction)
        createBoard(faction, camp, spawn)
        spawnAlly(faction, "Protector", 1)
        spawnAlly(faction, "Protector", 2)
        spawnAlly(faction, "Guide", 1)
    end
end)

remote.OnServerEvent:Connect(function(player, action, arg)
 if action=="WormSteer" then
  local state=wormRiders[player]
  if state and state.Rider==player and typeof(arg)=="Vector3" then
   local d=Vector3.new(math.clamp(arg.X,-1,1),0,math.clamp(arg.Z,-1,1))
   if d.Magnitude>1 then d=d.Unit end; state.Steering=d; wormSteering[player]=d
  end
  return
 elseif action=="WormDismount" then releaseWormRider(player); return
 elseif action == "Faction" and factions[arg] then
        player:SetAttribute("Faction", arg)
        player:SetAttribute("Equipment", loadouts[arg])
        player:SetAttribute("WormHooks", arg == "Fremen")
        applyMission(player, true)
        resetExpiredMission(player)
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
        if seat and seat.Name == "PilotSeat" and vehicle and (vehicle.Name == "Ornitóptero" or vehicle.Name == "Cosechadora pilotable" or vehicle.Name == "Nave grande") then
            seat:SetAttribute("FlightAxis", math.clamp(tonumber(arg) or 0, -1, 1))
        end
    elseif action == "Travel" then
        local destinations = {
            CuencaHagga = true, Arrakeen = true, SietchTabr = true, PuebloHarko = true,
            DesiertoProfundo = true, Caladan = true, RefugiosDesierto = true, MurallaEscudo = true,
        }
        local now = os.clock()
        if not destinations[arg] then return end
        if workspace:GetAttribute("StormActive") then notify(player, "No se puede viajar durante una tormenta activa"); return end
        if player:GetAttribute("WormRiding") then notify(player, "Desmonta de Shai-Hulud antes de viajar"); return end
        if now - (lastTravel[player] or 0) < 60 then
            notify(player, "El navegador estelar necesita 60 segundos para recalibrarse")
            return
        end
        local zones = workspace:FindFirstChild("ArrakisMap") and workspace.ArrakisMap:FindFirstChild("Zonas del plan")
        local zone = zones and zones:FindFirstChild(arg)
        local marker = zone and (zone:FindFirstChild("Marcador de zona") or zone)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local destinationCFrame = marker and (marker:IsA("BasePart") and marker.CFrame or marker:IsA("Model") and marker:GetPivot())
        local destinationPosition = destinationCFrame and destinationCFrame.Position
        local destinationOffset = Vector3.new(0, 0, -14)
        local foundation = workspace:FindFirstChild("ArrakisFoundation")
        local groundY = foundation and foundation.Position.Y + foundation.Size.Y / 2
            or (destinationPosition and destinationPosition.Y - 25 or 0)

        -- Muralla Escudo carece de marcador central: llevar al jugador al exterior
        -- de la formación rocosa más cercana, no al centro vacío de su modelo.
        if arg == "MurallaEscudo" and zone and zone:IsA("Model") and root and not zone:FindFirstChild("Marcador de zona") then
            local nearestPart, nearestDistance
            for _, item in ipairs(zone:GetDescendants()) do
                if item:IsA("BasePart") and item.Transparency < 1 then
                    local dx = root.Position.X - item.Position.X
                    local dz = root.Position.Z - item.Position.Z
                    local distance = dx * dx + dz * dz
                    if not nearestDistance or distance < nearestDistance then
                        nearestPart, nearestDistance = item, distance
                    end
                end
            end
            if nearestPart then
                local outward = Vector3.new(nearestPart.Position.X - (foundation and foundation.Position.X or 0), 0,
                    nearestPart.Position.Z - (foundation and foundation.Position.Z or 0))
                if outward.Magnitude < 0.01 then outward = Vector3.new(0, 0, 1) end
                local clearance = math.max(nearestPart.Size.X, nearestPart.Size.Z) * 0.5 + 18
                destinationPosition = nearestPart.Position + outward.Unit * clearance
                destinationOffset = Vector3.zero
            end
        end

        if destinationPosition and character and root then
            character:PivotTo(CFrame.new(destinationPosition.X + destinationOffset.X, groundY + 5,
                destinationPosition.Z + destinationOffset.Z))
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
                local targetCombatant = model:GetAttribute("Combatant")
                if targetFaction ~= player:GetAttribute("Faction") and targetCombatant ~= false then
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

-- Revisión de caducidad fuera de las interacciones del jugador.
task.spawn(function()
 while true do for _,player in ipairs(Players:GetPlayers()) do resetExpiredMission(player) end task.wait(30) end
end)

-- Nube de arena durante las tormentas de Coriolis. Se apaga al terminar el evento.
local stormEmitters = {}
do
    local foundation = workspace:FindFirstChild("ArrakisFoundation")
    if foundation then
        local offsets = {
            Vector3.new(-0.3, 0, -0.3), Vector3.new(0.3, 0, -0.3),
            Vector3.new(-0.3, 0, 0.3), Vector3.new(0.3, 0, 0.3),
        }
        for index, offset in ipairs(offsets) do
            local anchor = Instance.new("Part")
            anchor.Name = "StormDustAnchor_" .. index
            anchor.Size = Vector3.new(1, 1, 1)
            anchor.Position = Vector3.new(
                foundation.Position.X + foundation.Size.X * offset.X,
                foundation.Position.Y + foundation.Size.Y * 0.5 + 48,
                foundation.Position.Z + foundation.Size.Z * offset.Z
            )
            anchor.Anchored = true
            anchor.Transparency = 1
            anchor.CanCollide = false
            anchor.Parent = workspace
            local attachment = Instance.new("Attachment")
            attachment.Parent = anchor
            local emitter = Instance.new("ParticleEmitter")
            emitter.Name = "ArenaCoriolis"
            emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
            emitter.Color = ColorSequence.new(Color3.fromRGB(205, 166, 119), Color3.fromRGB(125, 97, 69))
            emitter.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.3),
                NumberSequenceKeypoint.new(1, 1),
            })
            emitter.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 4),
                NumberSequenceKeypoint.new(1, 12),
            })
            emitter.Lifetime = NumberRange.new(2.2, 4.5)
            emitter.Speed = NumberRange.new(35, 65)
            emitter.SpreadAngle = Vector2.new(180, 180)
            emitter.Rate = 115
            emitter.Enabled = false
            emitter.Parent = attachment
            table.insert(stormEmitters, emitter)
        end
    end
end

local function setStormEffects(enabled)
    for _, emitter in ipairs(stormEmitters) do
        if emitter.Parent then emitter.Enabled = enabled end
    end
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmosphere then
        atmosphere.Haze = enabled and 6 or 2.4
        atmosphere.Glare = enabled and 0.03 or 0.17
        atmosphere.Density = enabled and 0.48 or 0.28
    end
end

-- Día de seis minutos y noche de cuatro minutos; la tormenta puede variar de una noche a otra.
task.spawn(function()
    local tick = 0
    local wasNight = false
    local rng = Random.new()
    while true do
        tick += 1
        local phase = (tick % 50) / 50
        local night = phase >= 0.6
        Lighting.ClockTime = night and (18 + ((phase - 0.6) / 0.4) * 12) % 24 or (6 + (phase / 0.6) * 12)
        workspace:SetAttribute("Night", night)

        if night and not wasNight then
            workspace:SetAttribute("NightCompleted", false)
            workspace:SetAttribute("NightStartedAt", os.clock())
            workspace:SetAttribute("StormActive", false)
            workspace:SetAttribute("StormWarning", false)
            setStormEffects(false)
            local stormWillHappen = rng:NextNumber() <= 0.72
            for _, player in ipairs(Players:GetPlayers()) do
                player:SetAttribute("Storm", false)
                player:SetAttribute("NightSurvived", false)
                nightAliveSince[player] = nil
            end
            if stormWillHappen then
                local onset = rng:NextInteger(42, 72)
                task.delay(onset - 30, function()
                    if workspace:GetAttribute("Night") and not workspace:GetAttribute("StormActive") then
                        workspace:SetAttribute("StormWarning", true)
                        for _, player in ipairs(Players:GetPlayers()) do
                            notify(player, "AVISO CORIOLIS: tormenta acercándose. Busca un refugio.")
                        end
                    end
                end)
                task.delay(onset, function()
                    if workspace:GetAttribute("Night") then
                        workspace:SetAttribute("StormWarning", false)
                        workspace:SetAttribute("StormActive", true)
                        setStormEffects(true)
                        for _, player in ipairs(Players:GetPlayers()) do player:SetAttribute("Storm", true) end
                        task.delay(90, function()
                            workspace:SetAttribute("StormActive", false)
                            setStormEffects(false)
                            for _, player in ipairs(Players:GetPlayers()) do player:SetAttribute("Storm", false) end
                        end)
                    end
                end)
            end
            task.delay(235, function()
                workspace:SetAttribute("NightCompleted", true)
            end)
        end

        if wasNight and not night then
            workspace:SetAttribute("StormActive", false)
            workspace:SetAttribute("StormWarning", false)
            setStormEffects(false)
            for _, player in ipairs(Players:GetPlayers()) do
                player:SetAttribute("Storm", false)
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

-- Solo cuenta como noche sobrevivida si el jugador estuvo vivo desde el inicio hasta el amanecer.-- Solo cuenta como noche sobrevivida si el jugador estuvo vivo desde el inicio hasta el amanecer.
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
    local nextShelterRefresh = 0
    local function refreshShelters()
        table.clear(shelters)
        for _, item in ipairs(map:GetDescendants()) do
            local lowerName = item.Name:lower()
            if item:IsA("BasePart") and (
                lowerName:find("refugio")
                or item:GetAttribute("StormSafeZone") == true
                or item:GetAttribute("RockSafe") == true
            ) then
                table.insert(shelters, item)
            end
        end
        nextShelterRefresh = os.clock() + 10
    end
    while true do
        if os.clock() >= nextShelterRefresh then refreshShelters() end
        if workspace:GetAttribute("StormActive") then
            for _, player in ipairs(Players:GetPlayers()) do
                local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if root and humanoid and humanoid.Health > 0 then
                    local safe = false
                    for _, item in ipairs(shelters) do
                        if item.Parent then
                            if item:GetAttribute("StormSafeZone") == true or item:GetAttribute("RockSafe") == true then
                                local localPoint = item.CFrame:PointToObjectSpace(root.Position)
                                if math.abs(localPoint.X) <= item.Size.X * 0.5
                                    and math.abs(localPoint.Y) <= item.Size.Y * 0.5
                                    and math.abs(localPoint.Z) <= item.Size.Z * 0.5 then
                                    safe = true
                                    break
                                end
                            elseif (root.Position - item.Position).Magnitude < 48 then
                                safe = true
                                break
                            end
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

-- Especia colocada sobre el campo del mapa existente; cada fragmento se reclama una sola vez.-- Especia colocada sobre el campo del mapa existente; cada fragmento se reclama una sola vez.
task.spawn(function()
    local map = workspace:WaitForChild("ArrakisMap")
    local deposit
    for _, item in ipairs(map:GetDescendants()) do
        local name = item.Name:lower()
        if item:IsA("BasePart") and (name:find("especia") or name:find("spice")) then deposit = item; break end
    end
    local foundation = workspace:FindFirstChild("ArrakisFoundation")
    local groundY = foundation and foundation.Position.Y + foundation.Size.Y / 2 or 0
    if not deposit then
        -- La pasada visual puede no traer un depósito todavía: crear un campo jugable en el Erg.
        local zones = map:FindFirstChild("Zonas del plan")
        local erg = zones and zones:FindFirstChild("DesiertoProfundo")
        local marker = erg and erg:FindFirstChild("Marcador de zona")
        local fieldPosition = marker and marker:IsA("BasePart") and marker.Position
            or Vector3.new(foundation and foundation.Position.X or 0, groundY, foundation and foundation.Position.Z or 0)
        deposit = Instance.new("Part")
        deposit.Name = "Campo de especia"
        deposit.Shape = Enum.PartType.Cylinder
        deposit.Size = Vector3.new(2, 150, 115)
        deposit.CFrame = CFrame.new(fieldPosition.X, groundY + 1.2, fieldPosition.Z) * CFrame.Angles(0, 0, math.pi / 2)
        deposit.Anchored = true
        deposit.CanCollide = false
        deposit.Material = Enum.Material.Sand
        deposit.Color = Color3.fromRGB(179, 105, 54)
        deposit.Transparency = 0.12
        deposit.Parent = erg or map
    end
    if not foundation then
        local verticalThickness = deposit.Name == "Campo de especia" and deposit.Size.X or deposit.Size.Y
        groundY = deposit.Position.Y - verticalThickness / 2
    end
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
    local halfX = deposit.Name == "Campo de especia" and deposit.Size.Y / 2 or deposit.Size.X / 2
    local halfZ = deposit.Size.Z / 2
    for _ = 1, 18 do
        -- Distribución elíptica dentro del campo horizontal, sin amontonar la especia en una línea.
        local angle = rng:NextNumber(0, math.pi * 2)
        local radial = math.sqrt(rng:NextNumber())
        local position = Vector3.new(
            deposit.Position.X + math.cos(angle) * halfX * radial,
            groundY + 2.5,
            deposit.Position.Z + math.sin(angle) * halfZ * radial
        )
        createShard(position)
    end

    -- Thumper interactivo y Shai-Hulud articulado a escala monumental.
    local oldThumper = map:FindFirstChild("Thumper")
    if oldThumper then oldThumper:Destroy() end
    local thumper = Instance.new("Model")
    thumper.Name = "Thumper"
    thumper.Parent = map
    local base = Instance.new("Part")
    base.Name = "Base del thumper"
    base.Shape = Enum.PartType.Cylinder
    base.Size = Vector3.new(12, 3, 12)
    base.CFrame = CFrame.new(deposit.Position.X + 80, groundY + 2, deposit.Position.Z) * CFrame.Angles(0, 0, math.pi / 2)
    base.Anchored = true
    base.Material = Enum.Material.Metal
    base.Color = Color3.fromRGB(57, 55, 49)
    base.Parent = thumper
    local striker = Instance.new("Part")
    striker.Name = "Piston"
    striker.Size = Vector3.new(4, 17, 4)
    striker.Position = base.Position + Vector3.new(0, 9, 0)
    striker.Anchored = true
    striker.Material = Enum.Material.Metal
    striker.Color = Color3.fromRGB(140, 103, 56)
    striker.Parent = thumper
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Activar pulso"
    prompt.ObjectText = "Thumper fremen"
    prompt.HoldDuration = 1.5
    prompt.MaxActivationDistance = 14
    prompt.Parent = striker
    local active = false

    -- Cubiertas rocosas en el Erg: proporcionan refugio físico frente al paso del gusano.
    local rockShelters = map:FindFirstChild("RefugiosRocosos") or Instance.new("Folder")
    rockShelters.Name = "RefugiosRocosos"
    rockShelters.Parent = map
    local rockOffsets = {
        Vector3.new(-175, 0, -70),
        Vector3.new(45, 0, 145),
        Vector3.new(265, 0, -45),
    }
    for index, offset in ipairs(rockOffsets) do
        local shelterName = "Cubierta rocosa " .. index
        if not rockShelters:FindFirstChild(shelterName) then
            local shelter = Instance.new("Model")
            shelter.Name = shelterName
            shelter.Parent = rockShelters
            local center = Vector3.new(deposit.Position.X, groundY, deposit.Position.Z) + offset
            local function rockPart(name, size, position, color)
                local part = Instance.new("Part")
                part.Name = name
                part.Size = size
                part.Position = position
                part.Anchored = true
                part.Material = Enum.Material.Slate
                part.Color = color or Color3.fromRGB(92, 83, 72)
                part.TopSurface = Enum.SurfaceType.Smooth
                part.BottomSurface = Enum.SurfaceType.Smooth
                part.Parent = shelter
                return part
            end
            rockPart("Pilar de roca izquierdo", Vector3.new(17, 30, 40), center + Vector3.new(-25, 15, 0))
            rockPart("Pilar de roca derecho", Vector3.new(17, 30, 40), center + Vector3.new(25, 15, 0))
            rockPart("Dintel natural", Vector3.new(68, 13, 44), center + Vector3.new(0, 34, 0), Color3.fromRGB(105, 94, 80))
            rockPart("Fondo de roca", Vector3.new(7, 24, 40), center + Vector3.new(0, 12, 17), Color3.fromRGB(75, 70, 63))
            local safeVolume = Instance.new("Part")
            safeVolume.Name = "Refugio rocoso seguro"
            safeVolume.Size = Vector3.new(40, 18, 30)
            safeVolume.Position = center + Vector3.new(0, 9, -4)
            safeVolume.Anchored = true
            safeVolume.Transparency = 1
            safeVolume.CanCollide = false
            safeVolume.CanTouch = false
            safeVolume.CanQuery = false
            safeVolume:SetAttribute("RockSafe", true)
            safeVolume:SetAttribute("StormSafeZone", true)
            safeVolume.Parent = shelter
        end
    end

    local function spawnWorm()
        local worm = Instance.new("Model")
        worm.Name = "Shai-Hulud"
        worm:SetAttribute("Mountable", true)
        worm.Parent = workspace
        local segments = {}
        for i = 1, 20 do
            local segment = Instance.new("Part")
            segment.Name = i == 1 and "Cabeza de Shai-Hulud" or ("Anillo de Shai-Hulud " .. i)
            segment.Shape = Enum.PartType.Ball
            local diameter = i == 1 and 54 or math.max(24, 42 - i * 0.65)
            segment.Size = Vector3.new(diameter, diameter * 0.88, diameter)
            segment.Anchored = true
            segment.CanCollide = false
            segment.CastShadow = true
            segment.Material = Enum.Material.Sandstone
            segment.Color = Color3.fromRGB(145 + (i % 3) * 9, 108 + (i % 3) * 7, 72)
            segment.Parent = worm
            segments[i] = segment
        end
        local dustAttachment = Instance.new("Attachment")
        dustAttachment.Name = "Estela de arena"
        dustAttachment.Parent = segments[1]
        local dust = Instance.new("ParticleEmitter")
        dust.Name = "Nube de arena"
        dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
        dust.Color = ColorSequence.new(Color3.fromRGB(190, 151, 105), Color3.fromRGB(118, 91, 67))
        dust.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 1)})
        dust.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 12), NumberSequenceKeypoint.new(1, 34)})
        dust.Lifetime = NumberRange.new(1.2, 2.8)
        dust.Speed = NumberRange.new(12, 24)
        dust.SpreadAngle = Vector2.new(180, 180)
        dust.Rate = 85
        dust.Parent = dustAttachment

        local mouth = Instance.new("Part")
        mouth.Name = "Boca en sombra"
        mouth.Shape = Enum.PartType.Ball
        mouth.Size = Vector3.new(25, 24, 25)
        mouth.Anchored = true
        mouth.CanCollide = false
        mouth.Material = Enum.Material.Slate
        mouth.Color = Color3.fromRGB(25, 22, 19)
        mouth.Parent = worm

        local mountPrompt = Instance.new("ProximityPrompt")
        mountPrompt.Name = "AnclarGanchos"
        mountPrompt.ActionText = "Anclar ganchos y montar"
        mountPrompt.ObjectText = "Shai-Hulud"
        mountPrompt.HoldDuration = 1
        mountPrompt.MaxActivationDistance = 30
        mountPrompt.RequiresLineOfSight = false
        mountPrompt.Parent = segments[1]

        local wormSafeParts = {}
        for _, item in ipairs(map:GetDescendants()) do
            if item:IsA("BasePart") and (item:GetAttribute("RockSafe") == true or item:GetAttribute("StormSafeZone") == true) then
                table.insert(wormSafeParts, item)
            end
        end
        local function isInsidePart(part, point)
            local localPoint = part.CFrame:PointToObjectSpace(point)
            return math.abs(localPoint.X) <= part.Size.X * 0.5
                and math.abs(localPoint.Y) <= part.Size.Y * 0.5
                and math.abs(localPoint.Z) <= part.Size.Z * 0.5
        end
        local function isWormSafe(root)
            for _, safePart in ipairs(wormSafeParts) do
                if safePart.Parent and isInsidePart(safePart, root.Position) then return true end
            end
            local activities = map:FindFirstChild("ArrakisActivities")
            local ship = activities and activities:FindFirstChild("Nave grande")
            if ship and ship:IsA("Model") then
                local boxCFrame, boxSize = ship:GetBoundingBox()
                local p = boxCFrame:PointToObjectSpace(root.Position)
                if math.abs(p.X) <= boxSize.X * 0.5
                    and math.abs(p.Y) <= boxSize.Y * 0.5
                    and math.abs(p.Z) <= boxSize.Z * 0.5 then
                    return true
                end
            end
            return false
        end

        local state = {Model = worm, Rider = nil, Steering = Vector3.zero}
        mountPrompt.Triggered:Connect(function(player)
            if player:GetAttribute("Faction") ~= "Fremen" or player:GetAttribute("WormHooks") ~= true then
                notify(player, "Solo una persona Fremen con ganchos puede anclarse a Shai-Hulud.")
                return
            end
            if state.Rider then notify(player, "Shai-Hulud ya lleva un jinete."); return end
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not humanoid or not root or humanoid.Health <= 0 then return end
            state.Rider = player
            state.Steering = Vector3.zero
            wormRiders[player] = state
            player:SetAttribute("WormRiding", true)
            humanoid.AutoRotate = false
            humanoid.PlatformStand = true
            notify(player, "Te has anclado a Shai-Hulud. WASD dirige el recorrido; Espacio permite desmontar.")
        end)

        task.spawn(function()
            local currentHead = base.Position + Vector3.new(-310, 18, -95)
            local direction = Vector3.new(1, 0, 0.18).Unit
            local hitCooldown = {}
            for frame = 1, 260 do
                if not worm.Parent then break end
                local rider = state.Rider
                if rider then
                    local riderCharacter = rider.Character
                    local riderHumanoid = riderCharacter and riderCharacter:FindFirstChildOfClass("Humanoid")
                    if not rider.Parent or not riderHumanoid or riderHumanoid.Health <= 0 then
                        releaseWormRider(rider)
                    else
                        local steering = state.Steering or Vector3.zero
                        if steering.Magnitude > 0.05 then
                            local right = Vector3.new(-direction.Z, 0, direction.X)
                            local desired = direction + right * steering.X * 0.16 - direction * steering.Z * 0.08
                            if desired.Magnitude > 0.01 then direction = desired.Unit end
                        end
                    end
                end
                currentHead += direction * 5.2
                for i, segment in ipairs(segments) do
                    local behind = (i - 1) * 19
                    local sway = math.sin(frame * 0.09 - i * 0.42) * (i == 1 and 2 or 5)
                    segment.Position = currentHead - direction * behind
                        + Vector3.new(0, math.sin(frame * 0.1 - i * 0.3) * 5 + sway, 0)
                end
                mouth.Position = segments[1].Position + direction * 19 + Vector3.new(0, -4, 0)
                if state.Rider and state.Rider.Character then
                    local riderCharacter = state.Rider.Character
                    local ridePosition = segments[1].Position + Vector3.new(0, 38, 0) - direction * 8
                    riderCharacter:PivotTo(CFrame.lookAt(ridePosition, ridePosition + direction))
                end
                for _, target in ipairs(Players:GetPlayers()) do
                    if target ~= state.Rider then
                        local root = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                        local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
                        local distance = root and (root.Position - segments[1].Position).Magnitude
                        if root and humanoid and humanoid.Health > 0 and distance < 38 then
                            if isWormSafe(root) then
                                hitCooldown[target] = os.clock()
                            elseif os.clock() - (hitCooldown[target] or 0) > 3 then
                                hitCooldown[target] = os.clock()
                                humanoid:TakeDamage(35)
                                notify(target, "Shai-Hulud ha pasado cerca. Busca una cubierta rocosa, el refugio o la nave.")
                            end
                        end
                    end
                end
                task.wait(0.12)
            end
            if state.Rider then releaseWormRider(state.Rider) end
            if worm.Parent then worm:Destroy() end
            task.wait(75)
            if thumper.Parent then active = false; prompt.Enabled = true end
        end)
    end
    prompt.Triggered:Connect(function(player)
        if active then notify(player, "El thumper está atrayendo al gusano."); return end
        active = true
        prompt.Enabled = false
        progressMission(player, "Thumper", 1)
        notify(player, "Pulso sísmico activo: Shai-Hulud se acerca al Erg.")
        spawnWorm()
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
        if not root or not target then return false end
        if target:IsA("Model") then
            local nearest = math.huge
            for _, item in ipairs(target:GetDescendants()) do
                if item:IsA("BasePart") and item.Transparency < 1 then
                    nearest = math.min(nearest, (root.Position - item.Position).Magnitude)
                end
            end
            if nearest < math.huge then return nearest <= radius end
        end
        local position = worldPosition(target)
        return position ~= nil and (root.Position - position).Magnitude <= radius
    end
    local function findSpiceDestination()
        for _, item in ipairs(map:GetDescendants()) do
            local lowerName = item.Name:lower()
            if item:IsA("BasePart") and (
                lowerName:find("campo de especia")
                or lowerName:find("depósito de especia")
                or lowerName:find("recolector de especia")
                or lowerName:find("spice field")
                or lowerName:find("spice harvester")
            ) then
                return item
            end
        end
        local basin = zones:FindFirstChild("CuencaHagga")
        local marker = basin and basin:FindFirstChild("Marcador de zona")
        if marker and worldPosition(marker) then return marker end
        return nil
    end
    while true do
        for _, player in ipairs(Players:GetPlayers()) do
            resetExpiredMission(player)
            local mission = currentMission(player)
            local currentAction = mission.Action
            if currentAction == "ReachSpice" then
                local destination = findSpiceDestination()
                if destination and near(player, destination, 140) then progressMission(player, currentAction) end
            elseif currentAction == "StormShelter" and workspace:GetAttribute("StormActive") then
                local shelter = zones:FindFirstChild("RefugiosDesierto")
                local building = shelter and (shelter:FindFirstChild("Refugio de tormenta") or shelter:FindFirstChild("Marcador de zona"))
                if building and near(player, building, 70) then progressMission(player, currentAction) end
            elseif currentAction=="ReachArrakeen" or currentAction=="ReachShieldWall"
                or currentAction=="ReachSietchTabr" or currentAction=="ReachCaladan" or currentAction=="ReachPuebloHarko" then
                local names={ReachArrakeen="Arrakeen",ReachShieldWall="MurallaEscudo",ReachSietchTabr="SietchTabr",
                    ReachCaladan="Caladan",ReachPuebloHarko="PuebloHarko"}
                local region=zones:FindFirstChild(names[currentAction])
                local marker=region and (region:FindFirstChild("Marcador de zona") or region)
                if marker and near(player,marker,140) then progressMission(player,currentAction) end
            elseif currentAction == "ReturnCamp" then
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
