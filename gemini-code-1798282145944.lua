-- Sun Piece: Dragon, Jimbei, Dough King, Perfect Cell, Sea Beast & Player Hub (v3.6 - UI Overhaul)

local cloneref = (type(cloneref) == "function") and cloneref or function(obj) return obj end

local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local HttpService = cloneref(game:GetService("HttpService"))
local CoreGui = cloneref(game:GetService("CoreGui"))

local okVIM, VirtualInputManager = pcall(function() return cloneref(game:GetService("VirtualInputManager")) end)
if not okVIM then VirtualInputManager = nil end

local okVU, VirtualUser = pcall(function() return cloneref(game:GetService("VirtualUser")) end)
if not okVU then VirtualUser = nil end

local LocalPlayer = Players.LocalPlayer
local CONFIG_FILE = "EPHS_SunPieceHub_v3.json"

local SPEED_PRESETS = { 200, 280, 360, 450 }
local PLAYER_POS_MODES = { "Behind", "Above", "Under", "Orbit" }

local TARGET_DEFS = {
    { id = "Dragon",      label = "Dragon",       accent = Color3.fromRGB(210, 95, 50)  },
    { id = "Jimbei",      label = "Jimbei",       accent = Color3.fromRGB(50, 145, 185) },
    { id = "DoughKing",   label = "Dough King",   accent = Color3.fromRGB(205, 140, 55) },
    { id = "PerfectCell", label = "Perfect Cell", accent = Color3.fromRGB(70, 175, 95)  },
    { id = "SeaBeast",    label = "Sea Beast",    accent = Color3.fromRGB(65, 110, 215) },
    { id = "Player",      label = "Players",      accent = Color3.fromRGB(175, 65, 145) },
}

local CONFIG = {
    CurrentTarget = "Dragon", -- "Dragon", "Jimbei", "DoughKing", "PerfectCell", "SeaBeast", or "Player"

    DragonFolderPath = { "Islands", "Island19", "Dimension" },
    DragonName = "Dragon [Lvl 2000]",

    -- Dough King Specific
    DoughKingName = "Dough King [Lvl 2000]",
    DoughKingSpawnerPath = { "Islands", "Island16", "DoughKingSpawner" },

    -- Perfect Cell Specific (measured by user in Workspace.Islands.Island19.Bandits)
    PerfectCellFolderPath = { "Islands", "Island19", "Bandits" },
    PerfectCellName = "Perfect Cell [Lvl 2000]",
    PerfectCellSpawns = {
        Vector3.new(3835, 13, 38419),
        Vector3.new(3836, 13, 38686),
        Vector3.new(3836, 13, 38931),
        Vector3.new(3835, 13, 39152),
        Vector3.new(4117, 13, 39152),
        Vector3.new(4117, 13, 38931),
        Vector3.new(4117, 13, 38682),
        Vector3.new(4157, 13, 38419),
    },

    -- Mac/Desktop Hotkeys
    ToggleUIKey = Enum.KeyCode.RightShift,
    ToggleFarmKey = Enum.KeyCode.G,

    -- Player Farm Specific
    SelectedPlayerName = nil,
    PlayerPosMode = "Behind",
    PlayerLeadTime = 0.14,
    PlayerMaxLead = 14,
    PlayerOrbitRadius = 5.5,
    PlayerOrbitSpeed = 4.5,
    PlayerEngageDistance = 18,
    SkipForceField = true,
    SkipFriends = true,
    SkipSameTeam = false,
    AutoSkipSafeZone = true,
    NoDamageTimeout = 3.5,
    SafeZoneSkipDuration = 45,

    SavedSpots = {
        Dragon = Vector3.new(20422, 728, 23034),
        Jimbei = nil,
        DoughKing = Vector3.new(-17861, 728, 18520),
        PerfectCell = Vector3.new(3835, 13, 38419), -- spawn [1] measured by user
        SeaBeast = nil,
        V3AwkRoom = Vector3.new(31653, 760, -18913), -- measured by user
    },

    -- Movement & Physics
    TravelMode = "fly",         -- "fly" (smooth Heartbeat step) or "teleport"
    FlySpeed = 280,
    Noclip = true,
    TargetESP = true,
    EngageDistance = 24,
    Offset = Vector3.new(0, 7, 3),
    FaceBoss = true,

    -- Sea Beast Specific
    SeaBeastOffset = Vector3.new(0, 22, 8),
    SeaBeastEngageDistance = 42,
    SeaWaterDip = false,
    WaterDipRetreatPercent = 0.45,
    WaterDipResumePercent = 0.85,
    WaterDipSafeHeight = 20,

    -- Low-HP Retreat (Combat)
    LowHpRetreat = true,
    RetreatAtPercent = 0.25,
    ResumeAtPercent = 0.65,
    RetreatHeight = 65,

    -- M1 & Adaptive Skills
    UseToolActivate = true,
    UseLeftClick = true,
    AttackInterval = 0.11,
    SkillFolders = { "FruitSkills", "SwordSkills", "FightingSkills", "GunSkills" },
    SkillOrder = { "Z", "X", "C", "V", "F" },
    EnabledSkills = { Z = true, X = true, C = true, V = false, F = true },
    SkillArgMode = "cframe",    -- "cframe", "position", or "none"
    SkillCooldown = 3.5,
    BetweenSkillsDelay = 0.22,
}

-- ============================================================================
-- Helpers & Config Persistence (Mac & Mobile Safe)
-- ============================================================================

local connections = {}
local customBookmarks = {}

local function isValidPos(pos)
    return typeof(pos) == "Vector3"
        and pos.X == pos.X and pos.Y == pos.Y and pos.Z == pos.Z
        and math.abs(pos.X) < 1e7 and math.abs(pos.Y) < 1e7 and math.abs(pos.Z) < 1e7
end

local function vecToTable(v)
    if not isValidPos(v) then return nil end
    return { x = v.X, y = v.Y, z = v.Z }
end

local function tableToVec(t)
    if type(t) ~= "table" then return nil end
    if type(t.x) ~= "number" or type(t.y) ~= "number" or type(t.z) ~= "number" then return nil end
    local v = Vector3.new(t.x, t.y, t.z)
    return isValidPos(v) and v or nil
end

local hasFS = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function")

local function saveConfig()
    if not hasFS then return end
    local payload = {
        TravelMode = CONFIG.TravelMode,
        FlySpeed = CONFIG.FlySpeed,
        PlayerPosMode = CONFIG.PlayerPosMode,
        LowHpRetreat = CONFIG.LowHpRetreat,
        SeaWaterDip = CONFIG.SeaWaterDip,
        Noclip = CONFIG.Noclip,
        TargetESP = CONFIG.TargetESP,
        SkipForceField = CONFIG.SkipForceField,
        SkipFriends = CONFIG.SkipFriends,
        SkipSameTeam = CONFIG.SkipSameTeam,
        AutoSkipSafeZone = CONFIG.AutoSkipSafeZone,
        EnabledSkills = CONFIG.EnabledSkills,
        SavedSpots = {
            Dragon = vecToTable(CONFIG.SavedSpots.Dragon),
            Jimbei = vecToTable(CONFIG.SavedSpots.Jimbei),
            DoughKing = vecToTable(CONFIG.SavedSpots.DoughKing),
            PerfectCell = vecToTable(CONFIG.SavedSpots.PerfectCell),
            SeaBeast = vecToTable(CONFIG.SavedSpots.SeaBeast),
            V3AwkRoom = vecToTable(CONFIG.SavedSpots.V3AwkRoom),
        },
        Bookmarks = {},
    }
    for _, bm in ipairs(customBookmarks) do
        local vt = vecToTable(bm.Pos)
        if vt then
            table.insert(payload.Bookmarks, { Name = bm.Name, Pos = vt })
        end
    end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(payload))
    end)
end

local function loadConfig()
    if not hasFS then return end
    local okExists, exists = pcall(isfile, CONFIG_FILE)
    if not okExists or not exists then return end

    local okRead, raw = pcall(readfile, CONFIG_FILE)
    if not okRead or type(raw) ~= "string" then return end

    local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okDec or type(data) ~= "table" then return end

    if data.TravelMode == "fly" or data.TravelMode == "teleport" then CONFIG.TravelMode = data.TravelMode end
    if type(data.FlySpeed) == "number" and data.FlySpeed >= 50 and data.FlySpeed <= 1000 then
        CONFIG.FlySpeed = data.FlySpeed
    end
    if type(data.PlayerPosMode) == "string" then
        for _, m in ipairs(PLAYER_POS_MODES) do
            if m == data.PlayerPosMode then CONFIG.PlayerPosMode = m break end
        end
    end
    if type(data.LowHpRetreat) == "boolean" then CONFIG.LowHpRetreat = data.LowHpRetreat end
    if type(data.SeaWaterDip) == "boolean" then CONFIG.SeaWaterDip = data.SeaWaterDip end
    if type(data.Noclip) == "boolean" then CONFIG.Noclip = data.Noclip end
    if type(data.TargetESP) == "boolean" then CONFIG.TargetESP = data.TargetESP end
    if type(data.SkipForceField) == "boolean" then CONFIG.SkipForceField = data.SkipForceField end
    if type(data.SkipFriends) == "boolean" then CONFIG.SkipFriends = data.SkipFriends end
    if type(data.SkipSameTeam) == "boolean" then CONFIG.SkipSameTeam = data.SkipSameTeam end
    if type(data.AutoSkipSafeZone) == "boolean" then CONFIG.AutoSkipSafeZone = data.AutoSkipSafeZone end

    if type(data.EnabledSkills) == "table" then
        for _, key in ipairs(CONFIG.SkillOrder) do
            if type(data.EnabledSkills[key]) == "boolean" then
                CONFIG.EnabledSkills[key] = data.EnabledSkills[key]
            end
        end
    end

    if type(data.SavedSpots) == "table" then
        for _, key in ipairs({ "Dragon", "Jimbei", "DoughKing", "PerfectCell", "SeaBeast", "V3AwkRoom" }) do
            local v = tableToVec(data.SavedSpots[key])
            if v then CONFIG.SavedSpots[key] = v end
        end
    end

    if type(data.Bookmarks) == "table" then
        table.clear(customBookmarks)
        for _, bm in ipairs(data.Bookmarks) do
            if type(bm) == "table" and type(bm.Name) == "string" then
                local v = tableToVec(bm.Pos)
                if v then
                    table.insert(customBookmarks, { Name = bm.Name, Pos = v })
                end
            end
        end
    end
end

loadConfig()

local function mountGui(screenGui, guiName)
    local candidates = {}
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" then
            table.insert(candidates, hui)
        end
    end
    table.insert(candidates, CoreGui)
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
    if pg then
        table.insert(candidates, pg)
    end

    for _, parent in ipairs(candidates) do
        pcall(function()
            local old = parent:FindFirstChild(guiName)
            if old then old:Destroy() end
        end)
    end

    for _, parent in ipairs(candidates) do
        local ok = pcall(function()
            screenGui.Parent = parent
        end)
        if ok and screenGui.Parent == parent then
            return parent
        end
    end
    return nil
end

local function makeDraggable(frame, dragHandle)
    local handle = dragHandle or frame
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    table.insert(connections, handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end))

    table.insert(connections, handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    table.insert(connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput and dragStart and startPos then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end))
end

local function bindTap(btn, fn)
    local lastTap = 0
    btn.MouseButton1Click:Connect(function()
        local now = os.clock()
        if now - lastTap < 0.12 then return end
        lastTap = now
        fn()
    end)
end

local function resolveFolder(root, pathSegments)
    local current = root
    for _, name in ipairs(pathSegments) do
        current = current:FindFirstChild(name)
        if not current then return nil end
    end
    return current
end

local function getCharacterParts()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then
        return nil
    end
    return char, hrp, hum
end

local function getModelRootPart(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Hitbox")
        or model:FindFirstChildWhichIsA("BasePart")
end

local function getInstancePosition(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        if inst.PrimaryPart and isValidPos(inst.PrimaryPart.Position) then
            return inst.PrimaryPart.Position
        end
        local ok, cf = pcall(function() return inst:GetBoundingBox() end)
        if ok and cf and isValidPos(cf.Position) and cf.Position ~= Vector3.zero then
            return cf.Position
        end
        local okP, piv = pcall(function() return inst:GetPivot() end)
        if okP and piv and isValidPos(piv.Position) and piv.Position ~= Vector3.zero then
            return piv.Position
        end
    end
    local part = inst:FindFirstChildWhichIsA("BasePart", true)
    if part and isValidPos(part.Position) then
        return part.Position
    end
    local subModel = inst:FindFirstChildWhichIsA("Model", true)
    if subModel then
        local okP, piv = pcall(function() return subModel:GetPivot() end)
        if okP and piv and isValidPos(piv.Position) and piv.Position ~= Vector3.zero then
            return piv.Position
        end
    end
    return nil
end

-- ============================================================================
-- Async Friend Cache & Safe-Zone Skip Tracker
-- ============================================================================

local friendCache = {}
local skippedPlayers = {}
local dmgTrackUserId = nil
local dmgTrackLastHp = nil
local dmgTrackStartTime = 0
local safeZoneWarn = false

local function cacheFriendStatus(plr)
    if not plr or plr == LocalPlayer then return end
    task.spawn(function()
        local ok, isFriend = pcall(function()
            return LocalPlayer:IsFriendsWith(plr.UserId)
        end)
        if ok then
            friendCache[plr.UserId] = isFriend
        end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    cacheFriendStatus(plr)
end

table.insert(connections, Players.PlayerAdded:Connect(cacheFriendStatus))
table.insert(connections, Players.PlayerRemoving:Connect(function(plr)
    friendCache[plr.UserId] = nil
    skippedPlayers[plr.UserId] = nil
end))

local SAFE_ATTR_NAMES = { "SafeZone", "InSafeZone", "Protected", "Safe" }

local function hasSafeZoneFlag(plr, char)
    if CONFIG.SkipForceField and char:FindFirstChildOfClass("ForceField") then
        return true
    end
    for _, name in ipairs(SAFE_ATTR_NAMES) do
        if char:GetAttribute(name) == true or plr:GetAttribute(name) == true then
            return true
        end
        local v1 = char:FindFirstChild(name)
        if v1 and v1:IsA("BoolValue") and v1.Value == true then return true end
        local v2 = plr:FindFirstChild(name)
        if v2 and v2:IsA("BoolValue") and v2.Value == true then return true end
    end
    return false
end

local function isSameTeam(plr)
    if not CONFIG.SkipSameTeam then return false end
    if LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team then
        return true
    end
    return false
end

-- ============================================================================
-- Anti-Drown Floating Platform & Native Target Highlight (ESP)
-- ============================================================================

local oldPlat = Workspace:FindFirstChild("EPHS_SeaPlatform")
if oldPlat then oldPlat:Destroy() end

local seaPlatform = Instance.new("Part")
seaPlatform.Name = "EPHS_SeaPlatform"
seaPlatform.Size = Vector3.new(26, 2, 26)
seaPlatform.Anchored = true
seaPlatform.CanCollide = false
seaPlatform.Transparency = 1
seaPlatform.Material = Enum.Material.ForceField
seaPlatform.Color = Color3.fromRGB(70, 175, 255)
seaPlatform.CFrame = CFrame.new(0, -5000, 0)
seaPlatform.Parent = Workspace

local function setPlatformUnder(pos)
    seaPlatform.CanCollide = true
    seaPlatform.Transparency = 0.65
    seaPlatform.CFrame = CFrame.new(pos.X, pos.Y - 4.5, pos.Z)
end

local function hidePlatform()
    if seaPlatform.CanCollide then
        seaPlatform.CanCollide = false
        seaPlatform.Transparency = 1
        seaPlatform.CFrame = CFrame.new(0, -5000, 0)
    end
end

local oldHL = Workspace:FindFirstChild("EPHS_TargetHighlight")
if oldHL then oldHL:Destroy() end

local targetHighlight = Instance.new("Highlight")
targetHighlight.Name = "EPHS_TargetHighlight"
targetHighlight.FillColor = Color3.fromRGB(255, 70, 70)
targetHighlight.OutlineColor = Color3.fromRGB(255, 235, 120)
targetHighlight.FillTransparency = 0.65
targetHighlight.OutlineTransparency = 0
targetHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
targetHighlight.Enabled = false
targetHighlight.Parent = Workspace

local function updateTargetHighlight(targetModel)
    if CONFIG.TargetESP and targetModel and targetModel.Parent then
        if targetHighlight.Adornee ~= targetModel then
            targetHighlight.Adornee = targetModel
        end
        targetHighlight.Enabled = true
    else
        targetHighlight.Enabled = false
        targetHighlight.Adornee = nil
    end
end

-- ============================================================================
-- Skill & Mac-Safe Click Helpers (Cached)
-- ============================================================================

local cachedSkillToolName = nil
local cachedSkillFolder = nil
local vimBroken = false

local function findSkillFolderForTool(toolName)
    if not toolName then return nil end
    if toolName == cachedSkillToolName and cachedSkillFolder and cachedSkillFolder.Parent then
        return cachedSkillFolder
    end
    cachedSkillToolName = toolName
    cachedSkillFolder = nil
    for _, folderName in ipairs(CONFIG.SkillFolders) do
        local category = ReplicatedStorage:FindFirstChild(folderName)
        if category then
            local toolFolder = category:FindFirstChild(toolName)
            if toolFolder then
                cachedSkillFolder = toolFolder
                return toolFolder
            end
        end
    end
    return nil
end

local function sendLeftClick()
    if type(mouse1click) == "function" then
        local ok = pcall(mouse1click)
        if ok then return end
    end
    if VirtualInputManager and not vimBroken then
        local cam = Workspace.CurrentCamera
        local x, y = 200, 200
        if cam then
            x = math.floor(cam.ViewportSize.X * 0.5)
            y = math.floor(cam.ViewportSize.Y * 0.5)
        end
        local ok = pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)
        if not ok then
            vimBroken = true
        end
    end
end

-- ============================================================================
-- Target Finders & Dough King Spawner Helper
-- ============================================================================

local function findDragon()
    local container = resolveFolder(Workspace, CONFIG.DragonFolderPath)
    if not container then return nil end

    for _, child in ipairs(container:GetChildren()) do
        if child.Name == CONFIG.DragonName and child:IsA("Model") then
            local hum = child:FindFirstChildOfClass("Humanoid")
            local hrp = getModelRootPart(child)
            if hum and hum.Health > 0 and hrp and isValidPos(hrp.Position) then
                CONFIG.SavedSpots.Dragon = hrp.Position
                return child, hrp, hum
            end
        end
    end
    return nil
end

local cachedJimbei = nil
local lastJimbeiScan = 0

local function isJimbeiModel(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local lower = string.lower(model.Name)
    if not (string.find(lower, "jimb", 1, true) or string.find(lower, "jinb", 1, true)) then
        return false
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum.MaxHealth <= 0 or hum.MaxHealth > 1e8 then
        return false
    end
    local hrp = getModelRootPart(model)
    if not hrp or not isValidPos(hrp.Position) then
        return false
    end
    return true, hrp, hum
end

local function findJimbei()
    if cachedJimbei and cachedJimbei.Parent then
        local ok, hrp, hum = isJimbeiModel(cachedJimbei)
        if ok then
            CONFIG.SavedSpots.Jimbei = hrp.Position
            return cachedJimbei, hrp, hum
        end
    end
    cachedJimbei = nil

    local now = os.clock()
    if now - lastJimbeiScan < 1.0 then return nil end
    lastJimbeiScan = now

    local containers = { "Bosses", "Islands", "FruitRaids" }
    for _, folderName in ipairs(containers) do
        local folder = Workspace:FindFirstChild(folderName)
        if folder then
            for _, inst in ipairs(folder:GetDescendants()) do
                local ok, hrp, hum = isJimbeiModel(inst)
                if ok then
                    cachedJimbei = inst
                    CONFIG.SavedSpots.Jimbei = hrp.Position
                    return inst, hrp, hum
                end
            end
        end
    end

    for _, inst in ipairs(Workspace:GetChildren()) do
        local ok, hrp, hum = isJimbeiModel(inst)
        if ok then
            cachedJimbei = inst
            CONFIG.SavedSpots.Jimbei = hrp.Position
            return inst, hrp, hum
        end
    end
    return nil
end

local function getDoughSpawnerParts()
    local spawner = resolveFolder(Workspace, CONFIG.DoughKingSpawnerPath)
    if not spawner then return nil end
    local clickPart = spawner:FindFirstChild("ClickPart") or getModelRootPart(spawner)
    return spawner, clickPart
end

local function findDoughKing()
    local exact = Workspace:FindFirstChild(CONFIG.DoughKingName)
    if exact and exact:IsA("Model") then
        local hum = exact:FindFirstChildOfClass("Humanoid")
        local hrp = getModelRootPart(exact)
        if hum and hum.Health > 0 and hrp and isValidPos(hrp.Position) then
            return exact, hrp, hum
        end
    end

    for _, inst in ipairs(Workspace:GetChildren()) do
        if inst:IsA("Model") and not Players:GetPlayerFromCharacter(inst) then
            local lower = string.lower(inst.Name)
            if string.find(lower, "dough king", 1, true) then
                local hum = inst:FindFirstChildOfClass("Humanoid")
                local hrp = getModelRootPart(inst)
                if hum and hum.Health > 0 and hrp and isValidPos(hrp.Position) then
                    return inst, hrp, hum
                end
            end
        end
    end

    return nil
end

local cachedPerfectCell = nil
local perfectCellPatrolIdx = 1

local function isPerfectCellModel(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if model.Name ~= CONFIG.PerfectCellName then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum.MaxHealth <= 0 or hum.MaxHealth > 1e8 then
        return false
    end
    local hrp = getModelRootPart(model)
    if not hrp or not isValidPos(hrp.Position) then
        return false
    end
    return true, hrp, hum
end

local function findPerfectCell()
    if cachedPerfectCell and cachedPerfectCell.Parent then
        local ok, hrp, hum = isPerfectCellModel(cachedPerfectCell)
        if ok then
            return cachedPerfectCell, hrp, hum
        end
    end
    cachedPerfectCell = nil

    local container = resolveFolder(Workspace, CONFIG.PerfectCellFolderPath)
    if not container then return nil end

    local _, myHRP = getCharacterParts()
    local myPos = myHRP and myHRP.Position or nil

    local bestModel, bestHRP, bestHum = nil, nil, nil
    local bestDist = math.huge

    for _, child in ipairs(container:GetChildren()) do
        local ok, hrp, hum = isPerfectCellModel(child)
        if ok then
            local d = myPos and (hrp.Position - myPos).Magnitude or 0
            if d < bestDist then
                bestDist = d
                bestModel, bestHRP, bestHum = child, hrp, hum
            end
        end
    end

    if bestModel then
        cachedPerfectCell = bestModel
        return bestModel, bestHRP, bestHum
    end
    return nil
end

local cachedSeaBeast = nil
local lastSeaBeastScan = 0

local function isSeaBeastModel(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local lower = string.lower(model.Name)
    if not (string.find(lower, "seabeast", 1, true) or string.find(lower, "sea beast", 1, true)) then
        return false
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum.MaxHealth <= 0 or hum.MaxHealth > 1e8 then
        return false
    end
    local hrp = getModelRootPart(model)
    if not hrp or not isValidPos(hrp.Position) then
        return false
    end
    return true, hrp, hum
end

local function findSeaBeast()
    if cachedSeaBeast and cachedSeaBeast.Parent then
        local ok, hrp, hum = isSeaBeastModel(cachedSeaBeast)
        if ok then
            return cachedSeaBeast, hrp, hum
        end
    end
    cachedSeaBeast = nil

    local now = os.clock()
    if now - lastSeaBeastScan < 0.75 then return nil end
    lastSeaBeastScan = now

    for _, inst in ipairs(Workspace:GetChildren()) do
        local ok, hrp, hum = isSeaBeastModel(inst)
        if ok then
            cachedSeaBeast = inst
            return inst, hrp, hum
        end
    end

    for _, folderName in ipairs({ "SeaBeasts", "Bosses" }) do
        local folder = Workspace:FindFirstChild(folderName)
        if folder then
            for _, inst in ipairs(folder:GetChildren()) do
                local ok, hrp, hum = isSeaBeastModel(inst)
                if ok then
                    cachedSeaBeast = inst
                    return inst, hrp, hum
                end
            end
        end
    end

    return nil
end

local function isValidPlayerTarget(plr, ignoreFilters)
    if not plr or plr == LocalPlayer then return false end
    if not ignoreFilters then
        if CONFIG.SkipFriends and friendCache[plr.UserId] == true then return false end
        if isSameTeam(plr) then return false end
        if CONFIG.AutoSkipSafeZone then
            local skipUntil = skippedPlayers[plr.UserId]
            if skipUntil and os.clock() < skipUntil then return false end
        end
    end
    local char = plr.Character
    if not char or not char.Parent then return false end
    if not ignoreFilters and hasSafeZoneFlag(plr, char) then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local hrp = getModelRootPart(char)
    if not hrp or not isValidPos(hrp.Position) then return false end
    return true, char, hrp, hum
end

local function findPlayerTarget()
    if CONFIG.SelectedPlayerName then
        local plr = Players:FindFirstChild(CONFIG.SelectedPlayerName)
        if plr then
            local ok, char, hrp, hum = isValidPlayerTarget(plr, true)
            if ok then
                return char, hrp, hum, plr.Name, plr
            end
        end
        return nil
    end

    local _, myHRP = getCharacterParts()
    local bestChar, bestHRP, bestHum, bestName, bestPlr = nil, nil, nil, nil, nil
    local bestDist = math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        local ok, char, hrp, hum = isValidPlayerTarget(plr, false)
        if ok then
            local dist = myHRP and (hrp.Position - myHRP.Position).Magnitude or 0
            if dist < bestDist then
                bestDist = dist
                bestChar, bestHRP, bestHum, bestName, bestPlr = char, hrp, hum, plr.Name, plr
            end
        end
    end

    return bestChar, bestHRP, bestHum, bestName, bestPlr
end

local function findSelectedTarget()
    if CONFIG.CurrentTarget == "Jimbei" then
        return findJimbei()
    elseif CONFIG.CurrentTarget == "DoughKing" then
        return findDoughKing()
    elseif CONFIG.CurrentTarget == "PerfectCell" then
        return findPerfectCell()
    elseif CONFIG.CurrentTarget == "SeaBeast" then
        return findSeaBeast()
    elseif CONFIG.CurrentTarget == "Player" then
        return findPlayerTarget()
    end
    return findDragon()
end

local function getEngageDistance()
    if CONFIG.CurrentTarget == "SeaBeast" then
        return CONFIG.SeaBeastEngageDistance
    elseif CONFIG.CurrentTarget == "Player" then
        return CONFIG.PlayerEngageDistance
    end
    return CONFIG.EngageDistance
end

local function getPredictedPosition(targetHRP, isPlayer)
    local pos = targetHRP.Position
    if not isPlayer then return pos end
    local vel = targetHRP.AssemblyLinearVelocity
    if typeof(vel) == "Vector3" and vel.Magnitude > 1 then
        local lead = vel * CONFIG.PlayerLeadTime
        if lead.Magnitude > CONFIG.PlayerMaxLead then
            lead = lead.Unit * CONFIG.PlayerMaxLead
        end
        local predicted = pos + lead
        if isValidPos(predicted) then
            return predicted
        end
    end
    return pos
end

local function computePlayerFarmPos(targetHRP, predictedPos)
    local mode = CONFIG.PlayerPosMode
    if mode == "Above" then
        return predictedPos + Vector3.new(0, 7.5, 0)
    elseif mode == "Under" then
        return predictedPos + Vector3.new(0, -6.5, 0)
    elseif mode == "Orbit" then
        local angle = os.clock() * CONFIG.PlayerOrbitSpeed
        local r = CONFIG.PlayerOrbitRadius
        return predictedPos + Vector3.new(math.cos(angle) * r, 2.5, math.sin(angle) * r)
    end
    local backDir = -targetHRP.CFrame.LookVector
    local flatBack = Vector3.new(backDir.X, 0, backDir.Z)
    if flatBack.Magnitude > 0.01 then
        flatBack = flatBack.Unit
    else
        flatBack = Vector3.new(0, 0, 1)
    end
    return predictedPos + flatBack * 4.5 + Vector3.new(0, 2.0, 0)
end

local function fireSkillRemote(remote, targetHRP, isPlayer)
    pcall(function()
        if CONFIG.SkillArgMode == "cframe" and targetHRP then
            local aimPos = getPredictedPosition(targetHRP, isPlayer)
            remote:FireServer(CFrame.new(aimPos))
        elseif CONFIG.SkillArgMode == "position" and targetHRP then
            local aimPos = getPredictedPosition(targetHRP, isPlayer)
            remote:FireServer(aimPos)
        else
            remote:FireServer()
        end
    end)
end

local function naturalSort(a, b)
    local numA = tonumber(string.match(a.Name, "%d+"))
    local numB = tonumber(string.match(b.Name, "%d+"))
    if numA and numB and numA ~= numB then
        return numA < numB
    end
    return a.Name < b.Name
end

-- ============================================================================
-- State, Mac Anti-AFK, Noclip & Instant Flight Stepper
-- ============================================================================

local farming = false
local alive = true
local retreating = false
local inAttackRange = false
local lastAttackTime = 0
local lastGlobalSkillTime = 0
local lastSkillTimes = {}
local lastToolName = nil

local cachedIslandPos = {}
local origCollide = setmetatable({}, { __mode = "k" })
local noclipActive = false

local function restoreNoclip()
    if not noclipActive then return end
    noclipActive = false
    for part, wasCollidable in pairs(origCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide = wasCollidable end)
        end
    end
    table.clear(origCollide)
end

table.insert(connections, RunService.Stepped:Connect(function()
    if not alive then return end
    if farming and CONFIG.Noclip then
        local char = LocalPlayer.Character
        if char then
            noclipActive = true
            for _, inst in ipairs(char:GetDescendants()) do
                if inst:IsA("BasePart") then
                    if origCollide[inst] == nil then
                        origCollide[inst] = inst.CanCollide
                    end
                    if inst.CanCollide then
                        inst.CanCollide = false
                    end
                end
            end
        end
    elseif noclipActive then
        restoreNoclip()
    end
end))

local antiAfkEnabled = false
if type(getconnections) == "function" then
    local ok = pcall(function()
        for _, conn in ipairs(getconnections(LocalPlayer.Idled)) do
            if type(conn.Disable) == "function" then
                conn:Disable()
            end
        end
    end)
    if ok then antiAfkEnabled = true end
end
if not antiAfkEnabled and VirtualUser then
    antiAfkEnabled = true
    table.insert(connections, LocalPlayer.Idled:Connect(function()
        if not alive then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end))
end

table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
    retreating = false
    inAttackRange = false
    table.clear(origCollide)
    noclipActive = false
    cachedSkillToolName = nil
    cachedSkillFolder = nil
end))

local function teleportTo(targetPos)
    local _, myHRP = getCharacterParts()
    if not myHRP or not isValidPos(targetPos) then return false end
    myHRP.AssemblyLinearVelocity = Vector3.zero
    myHRP.AssemblyAngularVelocity = Vector3.zero
    myHRP.CFrame = CFrame.new(targetPos)
    return true
end

local function stepToward(myHRP, destPos, dt, lookAtPos)
    if not isValidPos(destPos) then return false end
    local delta = destPos - myHRP.Position
    local dist = delta.Magnitude

    myHRP.AssemblyLinearVelocity = Vector3.zero
    myHRP.AssemblyAngularVelocity = Vector3.zero

    local maxStep = math.max(CONFIG.FlySpeed, 50) * math.min(dt, 0.1)
    if CONFIG.TravelMode == "teleport" or dist <= maxStep or dist < 6 then
        if CONFIG.FaceBoss and lookAtPos and (lookAtPos - destPos).Magnitude > 0.25 then
            myHRP.CFrame = CFrame.lookAt(destPos, lookAtPos)
        else
            myHRP.CFrame = CFrame.new(destPos)
        end
        return true
    end

    local nextPos = myHRP.Position + delta.Unit * maxStep
    if CONFIG.FaceBoss and lookAtPos and (lookAtPos - nextPos).Magnitude > 0.25 then
        myHRP.CFrame = CFrame.lookAt(nextPos, lookAtPos)
    else
        myHRP.CFrame = CFrame.new(nextPos)
    end
    return false
end

local function getActiveTool(char, hum)
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then
        if equipped.Name ~= lastToolName then
            lastToolName = equipped.Name
            table.clear(lastSkillTimes)
        end
        return equipped
    end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not backpack then return nil end

    if lastToolName then
        local tool = backpack:FindFirstChild(lastToolName)
        if tool and tool:IsA("Tool") then
            hum:EquipTool(tool)
            return tool
        end
    end
    if farming then
        local firstTool = backpack:FindFirstChildOfClass("Tool")
        if firstTool then
            lastToolName = firstTool.Name
            hum:EquipTool(firstTool)
            return firstTool
        end
    end
    return nil
end

-- Farm Movement, Prediction, Sea-Safe Platform & Lock on Heartbeat
table.insert(connections, RunService.Heartbeat:Connect(function(dt)
    if not alive or not farming then
        retreating = false
        inAttackRange = false
        hidePlatform()
        updateTargetHighlight(nil)
        return
    end

    local char, myHRP, myHum = getCharacterParts()
    if not char then
        inAttackRange = false
        return
    end

    local targetModel, targetHRP = findSelectedTarget()
    updateTargetHighlight(targetModel)

    local isSeaMode = (CONFIG.CurrentTarget == "SeaBeast")
    local isPlayerMode = (CONFIG.CurrentTarget == "Player")
    local isDoughMode = (CONFIG.CurrentTarget == "DoughKing")
    local isPerfectCellMode = (CONFIG.CurrentTarget == "PerfectCell")
    local isWaterDipWaiting = isSeaMode and CONFIG.SeaWaterDip and (targetHRP == nil) and (myHum.SeatPart == nil)

    local retreatActive = CONFIG.LowHpRetreat or isWaterDipWaiting
    local retreatAt = isWaterDipWaiting and CONFIG.WaterDipRetreatPercent or CONFIG.RetreatAtPercent
    local resumeAt = isWaterDipWaiting and CONFIG.WaterDipResumePercent or CONFIG.ResumeAtPercent

    if retreatActive and myHum.MaxHealth > 0 then
        local hpRatio = myHum.Health / myHum.MaxHealth
        if not retreating and hpRatio <= retreatAt then
            retreating = true
        elseif retreating and hpRatio >= resumeAt then
            retreating = false
        end
    else
        retreating = false
    end

    if retreating then
        inAttackRange = false
        local anchor = (targetHRP and targetHRP.Position)
            or (isSeaMode and CONFIG.SavedSpots.SeaBeast)
            or myHRP.Position
        local height = isWaterDipWaiting and CONFIG.WaterDipSafeHeight or CONFIG.RetreatHeight
        local safePos = Vector3.new(anchor.X, anchor.Y + height, anchor.Z)
        myHRP.CFrame = CFrame.new(safePos)
        myHRP.AssemblyLinearVelocity = Vector3.zero
        myHRP.AssemblyAngularVelocity = Vector3.zero
        setPlatformUnder(safePos)
        return
    end

    if targetHRP then
        if myHum.SeatPart then
            myHum.Sit = false
        end

        local predictedPos = getPredictedPosition(targetHRP, isPlayerMode)
        local destPos
        if isSeaMode then
            destPos = targetHRP.Position + CONFIG.SeaBeastOffset
        elseif isPlayerMode then
            destPos = computePlayerFarmPos(targetHRP, predictedPos)
        else
            destPos = targetHRP.CFrame:PointToWorldSpace(CONFIG.Offset)
        end

        local arrived = stepToward(myHRP, destPos, dt, predictedPos)
        local distToTarget = (targetHRP.Position - myHRP.Position).Magnitude
        inAttackRange = arrived or (distToTarget <= getEngageDistance())

        if isSeaMode and arrived then
            setPlatformUnder(destPos)
        else
            hidePlatform()
        end
    else
        inAttackRange = false
        if isSeaMode then
            if myHum.SeatPart then
                hidePlatform()
                return
            end

            local seaSpot = CONFIG.SavedSpots.SeaBeast or myHRP.Position
            if CONFIG.SeaWaterDip then
                hidePlatform()
                if (seaSpot - myHRP.Position).Magnitude > 18 then
                    stepToward(myHRP, seaSpot, dt, nil)
                end
            else
                local floatPos = Vector3.new(seaSpot.X, seaSpot.Y + CONFIG.WaterDipSafeHeight, seaSpot.Z)
                if (floatPos - myHRP.Position).Magnitude > 15 then
                    hidePlatform()
                    stepToward(myHRP, floatPos, dt, nil)
                else
                    setPlatformUnder(myHRP.Position)
                end
            end
        elseif isDoughMode then
            hidePlatform()
            local _, clickPart = getDoughSpawnerParts()
            local spawnerPos = (clickPart and isValidPos(clickPart.Position))
                and (clickPart.Position + Vector3.new(0, 4, 4))
                or (CONFIG.SavedSpots.DoughKing + Vector3.new(0, 4, 4))
            if (spawnerPos - myHRP.Position).Magnitude > 10 then
                stepToward(myHRP, spawnerPos, dt, nil)
            end
        elseif isPerfectCellMode and #CONFIG.PerfectCellSpawns > 0 then
            hidePlatform()
            local patrolPos = CONFIG.PerfectCellSpawns[perfectCellPatrolIdx] + Vector3.new(0, 12, 0)
            local reached = stepToward(myHRP, patrolPos, dt, nil)
            if reached or (patrolPos - myHRP.Position).Magnitude <= 14 then
                perfectCellPatrolIdx = (perfectCellPatrolIdx % #CONFIG.PerfectCellSpawns) + 1
            end
        elseif not isPlayerMode then
            hidePlatform()
            local savedSpot = CONFIG.SavedSpots[CONFIG.CurrentTarget]
            if savedSpot then
                local hoverPos = savedSpot + Vector3.new(0, 12, 0)
                if (hoverPos - myHRP.Position).Magnitude > 20 then
                    stepToward(myHRP, hoverPos, dt, nil)
                end
            end
        else
            hidePlatform()
        end
    end
end))

-- ============================================================================
-- Modern Tabbed UI (Mac/Desktop + Mobile Compatible)
-- ============================================================================

local THEME = {
    Bg        = Color3.fromRGB(16, 19, 25),
    Surface   = Color3.fromRGB(23, 27, 36),
    Elevated  = Color3.fromRGB(31, 37, 49),
    Border    = Color3.fromRGB(46, 54, 72),
    Text      = Color3.fromRGB(238, 242, 248),
    Subtext   = Color3.fromRGB(148, 160, 182),
    Accent    = Color3.fromRGB(72, 138, 245),
    Green     = Color3.fromRGB(46, 172, 102),
    Red       = Color3.fromRGB(205, 65, 70),
    Amber     = Color3.fromRGB(220, 155, 55),
    ToggleOff = Color3.fromRGB(52, 60, 76),
}

local FAST_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function addCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = inst
    return c
end

local function addStroke(inst, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function tweenProp(inst, props)
    pcall(function()
        TweenService:Create(inst, FAST_TWEEN, props):Play()
    end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "EPHS_SunPieceHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mountGui(gui, gui.Name)

local PANEL_WIDTH = 296
local FULL_HEIGHT = 414
local MINI_HEIGHT = 36
local minimized = false

local mainFrame = Instance.new("Frame", gui)
mainFrame.Size = UDim2.new(0, PANEL_WIDTH, 0, FULL_HEIGHT)
mainFrame.Position = UDim2.new(0, 18, 0.12, 0)
mainFrame.BackgroundColor3 = THEME.Bg
mainFrame.ClipsDescendants = true
mainFrame.Active = true
addCorner(mainFrame, 10)
addStroke(mainFrame, THEME.Border, 1)

-- Header Bar
local headerBar = Instance.new("Frame", mainFrame)
headerBar.Size = UDim2.new(1, 0, 0, 36)
headerBar.BackgroundColor3 = THEME.Surface
headerBar.BorderSizePixel = 0
makeDraggable(mainFrame, headerBar)

local headerDivider = Instance.new("Frame", headerBar)
headerDivider.Size = UDim2.new(1, 0, 0, 1)
headerDivider.Position = UDim2.new(0, 0, 1, -1)
headerDivider.BackgroundColor3 = THEME.Border
headerDivider.BorderSizePixel = 0

local statusDot = Instance.new("Frame", headerBar)
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 12, 0.5, -4)
statusDot.BackgroundColor3 = THEME.Subtext
statusDot.BorderSizePixel = 0
addCorner(statusDot, 4)

local titleLbl = Instance.new("TextLabel", headerBar)
titleLbl.Size = UDim2.new(1, -92, 1, 0)
titleLbl.Position = UDim2.new(0, 26, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.TextColor3 = THEME.Text
titleLbl.TextSize = 13
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Text = "Sun Piece Hub"

local versionTag = Instance.new("TextLabel", headerBar)
versionTag.Size = UDim2.new(0, 34, 0, 16)
versionTag.Position = UDim2.new(0, 124, 0.5, -8)
versionTag.BackgroundColor3 = THEME.Elevated
versionTag.TextColor3 = THEME.Subtext
versionTag.TextSize = 10
versionTag.Font = Enum.Font.GothamBold
versionTag.Text = "v3.6"
addCorner(versionTag, 4)

local minBtn = Instance.new("TextButton", headerBar)
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -58, 0.5, -12)
minBtn.BackgroundColor3 = THEME.Elevated
minBtn.TextColor3 = THEME.Text
minBtn.TextSize = 14
minBtn.Font = Enum.Font.GothamBold
minBtn.Text = "-"
minBtn.AutoButtonColor = true
addCorner(minBtn, 6)

local closeBtn = Instance.new("TextButton", headerBar)
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(165, 48, 54)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "X"
closeBtn.AutoButtonColor = true
addCorner(closeBtn, 6)

-- Content Wrapper (hidden when minimized)
local contentWrap = Instance.new("Frame", mainFrame)
contentWrap.Size = UDim2.new(1, 0, 1, -36)
contentWrap.Position = UDim2.new(0, 0, 0, 36)
contentWrap.BackgroundTransparency = 1

-- Persistent Top Status Card + Primary Start/Stop Button
local topCard = Instance.new("Frame", contentWrap)
topCard.Size = UDim2.new(1, -16, 0, 86)
topCard.Position = UDim2.new(0, 8, 0, 8)
topCard.BackgroundColor3 = THEME.Surface
addCorner(topCard, 8)
addStroke(topCard, THEME.Border, 1)

local toolLabel = Instance.new("TextLabel", topCard)
toolLabel.Size = UDim2.new(0.52, -10, 0, 16)
toolLabel.Position = UDim2.new(0, 10, 0, 6)
toolLabel.BackgroundTransparency = 1
toolLabel.TextColor3 = Color3.fromRGB(130, 185, 255)
toolLabel.TextSize = 11
toolLabel.Font = Enum.Font.GothamMedium
toolLabel.TextXAlignment = Enum.TextXAlignment.Left
toolLabel.TextTruncate = Enum.TextTruncate.AtEnd
toolLabel.Text = "Tool: (equip any)"

local activeTargetBadge = Instance.new("TextLabel", topCard)
activeTargetBadge.Size = UDim2.new(0.48, -10, 0, 16)
activeTargetBadge.Position = UDim2.new(0.52, 0, 0, 6)
activeTargetBadge.BackgroundTransparency = 1
activeTargetBadge.TextColor3 = THEME.Subtext
activeTargetBadge.TextSize = 11
activeTargetBadge.Font = Enum.Font.GothamBold
activeTargetBadge.TextXAlignment = Enum.TextXAlignment.Right
activeTargetBadge.TextTruncate = Enum.TextTruncate.AtEnd
activeTargetBadge.Text = "TARGET: DRAGON"

local statusLabel = Instance.new("TextLabel", topCard)
statusLabel.Size = UDim2.new(1, -20, 0, 15)
statusLabel.Position = UDim2.new(0, 10, 0, 23)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = THEME.Text
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Text = "Dragon: idle"

local hpBarBg = Instance.new("Frame", topCard)
hpBarBg.Size = UDim2.new(1, -20, 0, 6)
hpBarBg.Position = UDim2.new(0, 10, 0, 41)
hpBarBg.BackgroundColor3 = THEME.Bg
hpBarBg.BorderSizePixel = 0
addCorner(hpBarBg, 3)

local hpBarFill = Instance.new("Frame", hpBarBg)
hpBarFill.Size = UDim2.new(0, 0, 1, 0)
hpBarFill.BackgroundColor3 = THEME.Green
hpBarFill.BorderSizePixel = 0
addCorner(hpBarFill, 3)

local toggleBtn = Instance.new("TextButton", topCard)
toggleBtn.Size = UDim2.new(1, -20, 0, 28)
toggleBtn.Position = UDim2.new(0, 10, 0, 52)
toggleBtn.BackgroundColor3 = THEME.Green
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 12
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Text = "START FARM  [G]"
toggleBtn.AutoButtonColor = true
addCorner(toggleBtn, 6)

-- Tab Bar
local tabBar = Instance.new("Frame", contentWrap)
tabBar.Size = UDim2.new(1, -16, 0, 28)
tabBar.Position = UDim2.new(0, 8, 0, 102)
tabBar.BackgroundColor3 = THEME.Surface
addCorner(tabBar, 7)
addStroke(tabBar, THEME.Border, 1)

local tabPad = Instance.new("UIPadding", tabBar)
tabPad.PaddingLeft = UDim.new(0, 3)
tabPad.PaddingRight = UDim.new(0, 3)
tabPad.PaddingTop = UDim.new(0, 3)
tabPad.PaddingBottom = UDim.new(0, 3)

local tabGrid = Instance.new("UIGridLayout", tabBar)
tabGrid.CellSize = UDim2.new(0.25, -3, 1, 0)
tabGrid.CellPadding = UDim2.new(0, 4, 0, 0)
tabGrid.SortOrder = Enum.SortOrder.LayoutOrder

-- Pages Host
local pagesHost = Instance.new("Frame", contentWrap)
pagesHost.Size = UDim2.new(1, -16, 1, -158)
pagesHost.Position = UDim2.new(0, 8, 0, 136)
pagesHost.BackgroundTransparency = 1

-- Footer
local footerLbl = Instance.new("TextLabel", contentWrap)
footerLbl.Size = UDim2.new(1, -16, 0, 16)
footerLbl.Position = UDim2.new(0, 8, 1, -20)
footerLbl.BackgroundTransparency = 1
footerLbl.TextColor3 = THEME.Subtext
footerLbl.TextSize = 10
footerLbl.Font = Enum.Font.Gotham
footerLbl.TextXAlignment = Enum.TextXAlignment.Center
footerLbl.Text = (antiAfkEnabled and "Anti-AFK: ON" or "Anti-AFK: N/A")
    .. "  |  "
    .. (hasFS and "Config: Saved" or "Config: RAM")
    .. "  |  RShift: Hide"

-- Helper Constructors for Cards, Switches & Segmented Controls
local function makePage()
    local sf = Instance.new("ScrollingFrame", pagesHost)
    sf.Size = UDim2.new(1, 0, 1, 0)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = THEME.Border
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.Visible = false

    local layout = Instance.new("UIListLayout", sf)
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local pad = Instance.new("UIPadding", sf)
    pad.PaddingRight = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 4)
    return sf
end

local function makeSectionCard(parent, titleText, layoutOrder)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = THEME.Surface
    card.LayoutOrder = layoutOrder or 0
    addCorner(card, 8)
    addStroke(card, THEME.Border, 1)

    local pad = Instance.new("UIPadding", card)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 10)

    local list = Instance.new("UIListLayout", card)
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    if titleText and titleText ~= "" then
        local hdr = Instance.new("TextLabel", card)
        hdr.Size = UDim2.new(1, 0, 0, 14)
        hdr.BackgroundTransparency = 1
        hdr.TextColor3 = THEME.Subtext
        hdr.TextSize = 10
        hdr.Font = Enum.Font.GothamBold
        hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.Text = string.upper(titleText)
        hdr.LayoutOrder = 0
    end

    return card
end

local switchSyncers = {}

local function addToggleSwitch(parent, labelText, getVal, onToggle, layoutOrder)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, 0, 0, 26)
    row.BackgroundTransparency = 1
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = layoutOrder or 1

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -46, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = THEME.Text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = labelText

    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(0, 36, 0, 18)
    track.Position = UDim2.new(1, -36, 0.5, -9)
    track.BackgroundColor3 = THEME.ToggleOff
    track.BorderSizePixel = 0
    addCorner(track, 9)

    local knob = Instance.new("Frame", track)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
    knob.BorderSizePixel = 0
    addCorner(knob, 7)

    local function sync(instant)
        local on = getVal()
        local targetColor = on and THEME.Green or THEME.ToggleOff
        local targetPos = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        if instant then
            track.BackgroundColor3 = targetColor
            knob.Position = targetPos
        else
            tweenProp(track, { BackgroundColor3 = targetColor })
            tweenProp(knob, { Position = targetPos })
        end
    end

    sync(true)
    table.insert(switchSyncers, sync)

    bindTap(row, function()
        onToggle()
        for _, fn in ipairs(switchSyncers) do fn(false) end
    end)

    return row
end

local function addSegmentedRow(parent, labelText, options, getVal, onSelect, layoutOrder)
    local wrap = Instance.new("Frame", parent)
    wrap.Size = UDim2.new(1, 0, 0, labelText and 46 or 26)
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = layoutOrder or 1

    if labelText then
        local lbl = Instance.new("TextLabel", wrap)
        lbl.Size = UDim2.new(1, 0, 0, 15)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = THEME.Text
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = labelText
    end

    local bar = Instance.new("Frame", wrap)
    bar.Size = UDim2.new(1, 0, 0, 26)
    bar.Position = UDim2.new(0, 0, 0, labelText and 19 or 0)
    bar.BackgroundColor3 = THEME.Bg
    addCorner(bar, 6)
    addStroke(bar, THEME.Border, 1)

    local pad = Instance.new("UIPadding", bar)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 2)
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 2)

    local grid = Instance.new("UIGridLayout", bar)
    grid.CellSize = UDim2.new(1 / #options, -2, 1, 0)
    grid.CellPadding = UDim2.new(0, 2, 0, 0)
    grid.SortOrder = Enum.SortOrder.LayoutOrder

    local buttons = {}
    for i, opt in ipairs(options) do
        local b = Instance.new("TextButton", bar)
        b.BackgroundColor3 = THEME.Bg
        b.TextColor3 = THEME.Subtext
        b.TextSize = 11
        b.Font = Enum.Font.GothamBold
        b.Text = opt.label
        b.LayoutOrder = i
        b.AutoButtonColor = false
        addCorner(b, 5)
        buttons[opt.value] = b

        bindTap(b, function()
            onSelect(opt.value)
            for _, fn in ipairs(switchSyncers) do fn(false) end
        end)
    end

    local function sync()
        local current = getVal()
        for val, b in pairs(buttons) do
            local active = (val == current)
            b.BackgroundColor3 = active and THEME.Accent or Color3.fromRGB(16, 19, 25)
            b.TextColor3 = active and Color3.fromRGB(255, 255, 255) or THEME.Subtext
        end
    end

    sync()
    table.insert(switchSyncers, sync)
    return wrap
end

-- Create 4 Tabs & Pages
local farmPage    = makePage()
local configPage  = makePage()
local tpPage      = makePage()
local playersPage = makePage()

local activeTab = "Farm"
local tabButtons = {}
local tabPages = {
    Farm    = farmPage,
    Config  = configPage,
    TP      = tpPage,
    Players = playersPage,
}

local rebuildTpList
local rebuildPlayersList

local function selectTab(tabName)
    activeTab = tabName
    for name, page in pairs(tabPages) do
        page.Visible = (name == tabName)
    end
    for name, btn in pairs(tabButtons) do
        local isAct = (name == tabName)
        btn.BackgroundColor3 = isAct and THEME.Accent or THEME.Surface
        btn.TextColor3 = isAct and Color3.fromRGB(255, 255, 255) or THEME.Subtext
    end
    if tabName == "TP" and rebuildTpList then
        rebuildTpList()
    elseif tabName == "Players" and rebuildPlayersList then
        rebuildPlayersList()
    end
end

for idx, name in ipairs({ "Farm", "Config", "TP", "Players" }) do
    local tb = Instance.new("TextButton", tabBar)
    tb.BackgroundColor3 = THEME.Surface
    tb.TextColor3 = THEME.Subtext
    tb.TextSize = 11
    tb.Font = Enum.Font.GothamBold
    tb.Text = name
    tb.LayoutOrder = idx
    tb.AutoButtonColor = false
    addCorner(tb, 5)
    tabButtons[name] = tb

    bindTap(tb, function()
        selectTab(name)
    end)
end

-- ============================================================================
-- TAB 1: FARM (Direct 2x3 Target Grid, Skills Row, Contextual Controls)
-- ============================================================================

local targetCard = makeSectionCard(farmPage, "Target", 1)

local targetGridWrap = Instance.new("Frame", targetCard)
targetGridWrap.Size = UDim2.new(1, 0, 0, 96)
targetGridWrap.BackgroundTransparency = 1
targetGridWrap.LayoutOrder = 1

local targetGrid = Instance.new("UIGridLayout", targetGridWrap)
targetGrid.CellSize = UDim2.new(0.5, -3, 0, 28)
targetGrid.CellPadding = UDim2.new(0, 6, 0, 6)
targetGrid.SortOrder = Enum.SortOrder.LayoutOrder

local targetChips = {}
local targetStrokes = {}

local function syncTargetUI()
    local activeDef = TARGET_DEFS[1]
    for _, def in ipairs(TARGET_DEFS) do
        local isSelected = (CONFIG.CurrentTarget == def.id)
        if isSelected then activeDef = def end
        local chip = targetChips[def.id]
        local stroke = targetStrokes[def.id]
        if chip then
            chip.BackgroundColor3 = isSelected and def.accent or THEME.Elevated
            chip.TextColor3 = isSelected and Color3.fromRGB(255, 255, 255) or THEME.Subtext
        end
        if stroke then
            stroke.Color = isSelected and Color3.fromRGB(255, 255, 255) or THEME.Border
            stroke.Transparency = isSelected and 0.65 or 0
        end
    end

    if CONFIG.CurrentTarget == "Player" then
        activeTargetBadge.Text = CONFIG.SelectedPlayerName
            and ("LOCKED: " .. CONFIG.SelectedPlayerName)
            or "TARGET: NEAREST PLR"
    else
        activeTargetBadge.Text = "TARGET: " .. string.upper(activeDef.label)
    end
    activeTargetBadge.TextColor3 = activeDef.accent
end

local skillsCard = makeSectionCard(farmPage, "Active Skills", 2)

local skillRow = Instance.new("Frame", skillsCard)
skillRow.Size = UDim2.new(1, 0, 0, 30)
skillRow.BackgroundTransparency = 1
skillRow.LayoutOrder = 1

local skillGrid = Instance.new("UIGridLayout", skillRow)
skillGrid.CellSize = UDim2.new(0.2, -4, 1, 0)
skillGrid.CellPadding = UDim2.new(0, 5, 0, 0)
skillGrid.SortOrder = Enum.SortOrder.LayoutOrder

for i, keyName in ipairs(CONFIG.SkillOrder) do
    local sBtn = Instance.new("TextButton", skillRow)
    sBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sBtn.TextSize = 12
    sBtn.Font = Enum.Font.GothamBold
    sBtn.Text = keyName
    sBtn.LayoutOrder = i
    sBtn.AutoButtonColor = false
    addCorner(sBtn, 6)
    local sStroke = addStroke(sBtn, THEME.Border, 1)

    local function syncSkill()
        local on = CONFIG.EnabledSkills[keyName]
        sBtn.BackgroundColor3 = on and THEME.Green or THEME.Elevated
        sBtn.TextColor3 = on and Color3.fromRGB(255, 255, 255) or THEME.Subtext
        sStroke.Color = on and Color3.fromRGB(120, 235, 165) or THEME.Border
        sStroke.Transparency = on and 0.55 or 0
    end
    syncSkill()

    bindTap(sBtn, function()
        CONFIG.EnabledSkills[keyName] = not CONFIG.EnabledSkills[keyName]
        syncSkill()
        saveConfig()
    end)
end

-- Contextual Card (adapts to selected Target)
local contextCard = makeSectionCard(farmPage, "Quick Actions", 3)

local playerQuickWrap = Instance.new("Frame", contextCard)
playerQuickWrap.Size = UDim2.new(1, 0, 0, 0)
playerQuickWrap.AutomaticSize = Enum.AutomaticSize.Y
playerQuickWrap.BackgroundTransparency = 1
playerQuickWrap.LayoutOrder = 1

local pqLayout = Instance.new("UIListLayout", playerQuickWrap)
pqLayout.Padding = UDim.new(0, 6)
pqLayout.SortOrder = Enum.SortOrder.LayoutOrder

local pickPlayerBtn = Instance.new("TextButton", playerQuickWrap)
pickPlayerBtn.Size = UDim2.new(1, 0, 0, 28)
pickPlayerBtn.BackgroundColor3 = Color3.fromRGB(130, 55, 130)
pickPlayerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
pickPlayerBtn.TextSize = 11
pickPlayerBtn.Font = Enum.Font.GothamBold
pickPlayerBtn.Text = "Pick Player (Nearest Auto)"
pickPlayerBtn.LayoutOrder = 1
addCorner(pickPlayerBtn, 6)

addSegmentedRow(
    playerQuickWrap,
    "Player Position",
    {
        { label = "Behind", value = "Behind" },
        { label = "Above",  value = "Above"  },
        { label = "Under",  value = "Under"  },
        { label = "Orbit",  value = "Orbit"  },
    },
    function() return CONFIG.PlayerPosMode end,
    function(val)
        CONFIG.PlayerPosMode = val
        saveConfig()
    end,
    2
)

local seaQuickSwitch = addToggleSwitch(
    contextCard,
    "Sea Water Dip (Auto-Heal)",
    function() return CONFIG.SeaWaterDip end,
    function()
        CONFIG.SeaWaterDip = not CONFIG.SeaWaterDip
        saveConfig()
    end,
    2
)

local saveTargetBtn = Instance.new("TextButton", contextCard)
saveTargetBtn.Size = UDim2.new(1, 0, 0, 28)
saveTargetBtn.BackgroundColor3 = THEME.Elevated
saveTargetBtn.TextColor3 = THEME.Text
saveTargetBtn.TextSize = 11
saveTargetBtn.Font = Enum.Font.GothamBold
saveTargetBtn.Text = "Save Current Spot for Target"
saveTargetBtn.LayoutOrder = 3
addCorner(saveTargetBtn, 6)
addStroke(saveTargetBtn, THEME.Border, 1)

local function syncContextVisibility()
    local isPlr = (CONFIG.CurrentTarget == "Player")
    local isSea = (CONFIG.CurrentTarget == "SeaBeast")
    playerQuickWrap.Visible = isPlr
    seaQuickSwitch.Visible = isSea
    saveTargetBtn.Visible = not isPlr
    pickPlayerBtn.Text = CONFIG.SelectedPlayerName
        and ("Locked: " .. CONFIG.SelectedPlayerName .. "  (Change)")
        or "Pick Player  (Currently: Nearest)"
end

for idx, def in ipairs(TARGET_DEFS) do
    local chip = Instance.new("TextButton", targetGridWrap)
    chip.BackgroundColor3 = THEME.Elevated
    chip.TextColor3 = THEME.Subtext
    chip.TextSize = 11
    chip.Font = Enum.Font.GothamBold
    chip.Text = def.label
    chip.LayoutOrder = idx
    chip.AutoButtonColor = false
    addCorner(chip, 6)
    targetChips[def.id] = chip
    targetStrokes[def.id] = addStroke(chip, THEME.Border, 1)

    bindTap(chip, function()
        retreating = false
        inAttackRange = false
        hidePlatform()
        dmgTrackUserId = nil
        safeZoneWarn = false
        CONFIG.CurrentTarget = def.id
        if def.id == "Jimbei" then lastJimbeiScan = 0 end
        if def.id == "SeaBeast" then lastSeaBeastScan = 0 end
        if def.id == "PerfectCell" then perfectCellPatrolIdx = 1 end
        syncTargetUI()
        syncContextVisibility()
    end)
end

-- ============================================================================
-- TAB 2: CONFIG (Movement, Survivability & Player Filters)
-- ============================================================================

local moveCard = makeSectionCard(configPage, "Movement & Visuals", 1)

addSegmentedRow(
    moveCard,
    "Travel Mode",
    {
        { label = "Fly (Smooth)", value = "fly" },
        { label = "Teleport",     value = "teleport" },
    },
    function() return CONFIG.TravelMode end,
    function(val)
        CONFIG.TravelMode = val
        saveConfig()
    end,
    1
)

addSegmentedRow(
    moveCard,
    "Fly Speed",
    {
        { label = "200", value = 200 },
        { label = "280", value = 280 },
        { label = "360", value = 360 },
        { label = "450", value = 450 },
    },
    function() return CONFIG.FlySpeed end,
    function(val)
        CONFIG.FlySpeed = val
        saveConfig()
    end,
    2
)

addToggleSwitch(
    moveCard,
    "Noclip while Farming",
    function() return CONFIG.Noclip end,
    function()
        CONFIG.Noclip = not CONFIG.Noclip
        if not CONFIG.Noclip then restoreNoclip() end
        saveConfig()
    end,
    3
)

addToggleSwitch(
    moveCard,
    "Target Highlight ESP",
    function() return CONFIG.TargetESP end,
    function()
        CONFIG.TargetESP = not CONFIG.TargetESP
        if not CONFIG.TargetESP then updateTargetHighlight(nil) end
        saveConfig()
    end,
    4
)

local survCard = makeSectionCard(configPage, "Survivability", 2)

addToggleSwitch(
    survCard,
    "Low-HP Retreat Platform",
    function() return CONFIG.LowHpRetreat end,
    function()
        CONFIG.LowHpRetreat = not CONFIG.LowHpRetreat
        saveConfig()
    end,
    1
)

addToggleSwitch(
    survCard,
    "Sea Beast Water Dip",
    function() return CONFIG.SeaWaterDip end,
    function()
        CONFIG.SeaWaterDip = not CONFIG.SeaWaterDip
        saveConfig()
    end,
    2
)

local filterCard = makeSectionCard(configPage, "Player Target Filters", 3)

addToggleSwitch(
    filterCard,
    "Auto-Skip SafeZone",
    function() return CONFIG.AutoSkipSafeZone end,
    function()
        CONFIG.AutoSkipSafeZone = not CONFIG.AutoSkipSafeZone
        table.clear(skippedPlayers)
        safeZoneWarn = false
        saveConfig()
    end,
    1
)

addToggleSwitch(
    filterCard,
    "Skip Friends",
    function() return CONFIG.SkipFriends end,
    function()
        CONFIG.SkipFriends = not CONFIG.SkipFriends
        saveConfig()
    end,
    2
)

addToggleSwitch(
    filterCard,
    "Skip Same Team",
    function() return CONFIG.SkipSameTeam end,
    function()
        CONFIG.SkipSameTeam = not CONFIG.SkipSameTeam
        saveConfig()
    end,
    3
)

addToggleSwitch(
    filterCard,
    "Skip ForceField",
    function() return CONFIG.SkipForceField end,
    function()
        CONFIG.SkipForceField = not CONFIG.SkipForceField
        saveConfig()
    end,
    4
)

-- ============================================================================
-- TAB 3: TELEPORTS (Key Spots, Custom Bookmarks & Islands)
-- ============================================================================

local tpTopBar = Instance.new("Frame", tpPage)
tpTopBar.Size = UDim2.new(1, 0, 0, 28)
tpTopBar.BackgroundTransparency = 1
tpTopBar.LayoutOrder = 0

local tpCountLbl = Instance.new("TextLabel", tpTopBar)
tpCountLbl.Size = UDim2.new(1, -138, 1, 0)
tpCountLbl.BackgroundTransparency = 1
tpCountLbl.TextColor3 = THEME.Subtext
tpCountLbl.TextSize = 11
tpCountLbl.Font = Enum.Font.GothamBold
tpCountLbl.TextXAlignment = Enum.TextXAlignment.Left
tpCountLbl.Text = "Islands"

local saveSpotBtn = Instance.new("TextButton", tpTopBar)
saveSpotBtn.Size = UDim2.new(0, 66, 0, 24)
saveSpotBtn.Position = UDim2.new(1, -134, 0.5, -12)
saveSpotBtn.BackgroundColor3 = Color3.fromRGB(130, 88, 42)
saveSpotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveSpotBtn.TextSize = 10
saveSpotBtn.Font = Enum.Font.GothamBold
saveSpotBtn.Text = "+ Bookmark"
addCorner(saveSpotBtn, 5)

local tpRefreshBtn = Instance.new("TextButton", tpTopBar)
tpRefreshBtn.Size = UDim2.new(0, 62, 0, 24)
tpRefreshBtn.Position = UDim2.new(1, -62, 0.5, -12)
tpRefreshBtn.BackgroundColor3 = THEME.Accent
tpRefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpRefreshBtn.TextSize = 10
tpRefreshBtn.Font = Enum.Font.GothamBold
tpRefreshBtn.Text = "Refresh"
addCorner(tpRefreshBtn, 5)

local tpListWrap = Instance.new("Frame", tpPage)
tpListWrap.Size = UDim2.new(1, 0, 0, 0)
tpListWrap.AutomaticSize = Enum.AutomaticSize.Y
tpListWrap.BackgroundTransparency = 1
tpListWrap.LayoutOrder = 1

local tpListLayout = Instance.new("UIListLayout", tpListWrap)
tpListLayout.Padding = UDim.new(0, 5)
tpListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- ============================================================================
-- TAB 4: PLAYERS (Nearest Auto + Per-Player FARM / TP Rows)
-- ============================================================================

local plrTopBar = Instance.new("Frame", playersPage)
plrTopBar.Size = UDim2.new(1, 0, 0, 28)
plrTopBar.BackgroundTransparency = 1
plrTopBar.LayoutOrder = 0

local plrCountLbl = Instance.new("TextLabel", plrTopBar)
plrCountLbl.Size = UDim2.new(1, -70, 1, 0)
plrCountLbl.BackgroundTransparency = 1
plrCountLbl.TextColor3 = THEME.Subtext
plrCountLbl.TextSize = 11
plrCountLbl.Font = Enum.Font.GothamBold
plrCountLbl.TextXAlignment = Enum.TextXAlignment.Left
plrCountLbl.Text = "Players (0)"

local plrRefreshBtn = Instance.new("TextButton", plrTopBar)
plrRefreshBtn.Size = UDim2.new(0, 62, 0, 24)
plrRefreshBtn.Position = UDim2.new(1, -62, 0.5, -12)
plrRefreshBtn.BackgroundColor3 = THEME.Accent
plrRefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plrRefreshBtn.TextSize = 10
plrRefreshBtn.Font = Enum.Font.GothamBold
plrRefreshBtn.Text = "Refresh"
addCorner(plrRefreshBtn, 5)

local nearestPlrBtn = Instance.new("TextButton", playersPage)
nearestPlrBtn.Size = UDim2.new(1, 0, 0, 28)
nearestPlrBtn.BackgroundColor3 = THEME.Green
nearestPlrBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
nearestPlrBtn.TextSize = 11
nearestPlrBtn.Font = Enum.Font.GothamBold
nearestPlrBtn.Text = "FARM NEAREST PLAYER (AUTO)"
nearestPlrBtn.LayoutOrder = 1
addCorner(nearestPlrBtn, 6)

local plrListWrap = Instance.new("Frame", playersPage)
plrListWrap.Size = UDim2.new(1, 0, 0, 0)
plrListWrap.AutomaticSize = Enum.AutomaticSize.Y
plrListWrap.BackgroundTransparency = 1
plrListWrap.LayoutOrder = 2

local plrListLayout = Instance.new("UIListLayout", plrListWrap)
plrListLayout.Padding = UDim.new(0, 5)
plrListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- ============================================================================
-- Shared State Helpers & List Builders
-- ============================================================================

local function setFarmingState(state)
    farming = state
    if not farming then
        retreating = false
        inAttackRange = false
        hidePlatform()
        restoreNoclip()
        updateTargetHighlight(nil)
    end
    toggleBtn.Text = farming and "STOP FARM  [G]" or "START FARM  [G]"
    tweenProp(toggleBtn, { BackgroundColor3 = farming and THEME.Red or THEME.Green })
    statusDot.BackgroundColor3 = farming and THEME.Green or THEME.Subtext
end

local tpRows = {}
local function clearTpRows()
    for _, row in ipairs(tpRows) do row:Destroy() end
    table.clear(tpRows)
end

local function addTpHeader(text, order)
    local lbl = Instance.new("TextLabel", tpListWrap)
    lbl.Size = UDim2.new(1, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = THEME.Subtext
    lbl.TextSize = 10
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = string.upper(text)
    lbl.LayoutOrder = order
    table.insert(tpRows, lbl)
end

local function addTpRow(label, onTap, accentColor, order)
    local row = Instance.new("TextButton", tpListWrap)
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundColor3 = THEME.Surface
    row.TextColor3 = onTap and THEME.Text or THEME.Subtext
    row.TextSize = 11
    row.Font = Enum.Font.GothamMedium
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.Text = "    " .. label
    row.AutoButtonColor = (onTap ~= nil)
    row.LayoutOrder = order
    addCorner(row, 6)
    addStroke(row, THEME.Border, 1)

    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(0, 4, 1, -8)
    bar.Position = UDim2.new(0, 4, 0, 4)
    bar.BackgroundColor3 = accentColor or THEME.Border
    bar.BorderSizePixel = 0
    addCorner(bar, 2)

    table.insert(tpRows, row)

    if onTap then
        bindTap(row, function()
            setFarmingState(false)
            onTap()
        end)
    end
end

rebuildTpList = function()
    clearTpRows()
    local order = 1

    addTpHeader("Key Locations", order); order += 1
    if CONFIG.SavedSpots.Dragon then
        local p = CONFIG.SavedSpots.Dragon + Vector3.new(0, 6, 0)
        addTpRow("Dragon Secret Room (Island19)", function() teleportTo(p) end, Color3.fromRGB(210, 95, 50), order); order += 1
    end
    if CONFIG.SavedSpots.DoughKing then
        local p = CONFIG.SavedSpots.DoughKing + Vector3.new(0, 6, 0)
        addTpRow("Dough King Spawner (Island16)", function() teleportTo(p) end, Color3.fromRGB(205, 140, 55), order); order += 1
    end
    if CONFIG.SavedSpots.V3AwkRoom then
        local p = CONFIG.SavedSpots.V3AwkRoom + Vector3.new(0, 2, 0)
        addTpRow("V3 Awk Room", function() teleportTo(p) end, Color3.fromRGB(145, 85, 205), order); order += 1
    end
    if CONFIG.SavedSpots.PerfectCell then
        local p = CONFIG.SavedSpots.PerfectCell + Vector3.new(0, 6, 0)
        addTpRow("Perfect Cell (Island19)", function() teleportTo(p) end, Color3.fromRGB(70, 175, 95), order); order += 1
    end
    if CONFIG.SavedSpots.Jimbei then
        local p = CONFIG.SavedSpots.Jimbei + Vector3.new(0, 6, 0)
        addTpRow("Jimbei Spawn (Saved)", function() teleportTo(p) end, Color3.fromRGB(50, 145, 185), order); order += 1
    end
    if CONFIG.SavedSpots.SeaBeast then
        local p = CONFIG.SavedSpots.SeaBeast + Vector3.new(0, 15, 0)
        addTpRow("Sea Beast Spot (Saved)", function() teleportTo(p) end, Color3.fromRGB(65, 110, 215), order); order += 1
    end

    if #customBookmarks > 0 then
        addTpHeader("Bookmarks", order); order += 1
        for _, bm in ipairs(customBookmarks) do
            local p = bm.Pos + Vector3.new(0, 6, 0)
            addTpRow(bm.Name, function() teleportTo(p) end, THEME.Amber, order); order += 1
        end
    end

    local islandsFolder = Workspace:FindFirstChild("Islands")
    if not islandsFolder then
        tpCountLbl.Text = "Islands N/A"
        return
    end

    local islands = {}
    for _, island in ipairs(islandsFolder:GetChildren()) do
        local pos = getInstancePosition(island)
        if isValidPos(pos) then
            cachedIslandPos[island.Name] = pos
        end
        table.insert(islands, { Name = island.Name, Pos = cachedIslandPos[island.Name] })
    end
    table.sort(islands, naturalSort)

    local readyCount = 0
    for _, isl in ipairs(islands) do
        if isl.Pos then readyCount += 1 end
    end
    tpCountLbl.Text = ("Islands Ready: %d/%d"):format(readyCount, #islands)

    addTpHeader("All Islands", order); order += 1
    for _, isl in ipairs(islands) do
        if isl.Pos then
            local p = isl.Pos + Vector3.new(0, 40, 0)
            addTpRow(isl.Name, function() teleportTo(p) end, THEME.Accent, order); order += 1
        else
            addTpRow(isl.Name .. " (streamed out)", nil, THEME.ToggleOff, order); order += 1
        end
    end
end

local plrRows = {}
rebuildPlayersList = function()
    for _, row in ipairs(plrRows) do row:Destroy() end
    table.clear(plrRows)

    local _, myHRP = getCharacterParts()
    local others = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(others, plr)
        end
    end
    table.sort(others, function(a, b)
        local ha = a.Character and getModelRootPart(a.Character)
        local hb = b.Character and getModelRootPart(b.Character)
        local da = (ha and myHRP) and (ha.Position - myHRP.Position).Magnitude or 1e9
        local db = (hb and myHRP) and (hb.Position - myHRP.Position).Magnitude or 1e9
        if math.abs(da - db) > 1 then return da < db end
        return a.Name < b.Name
    end)

    plrCountLbl.Text = ("Players Online: %d"):format(#others)

    for idx, plr in ipairs(others) do
        local row = Instance.new("Frame", plrListWrap)
        row.Size = UDim2.new(1, 0, 0, 32)
        local isLocked = (CONFIG.SelectedPlayerName == plr.Name)
        row.BackgroundColor3 = isLocked and Color3.fromRGB(58, 32, 76) or THEME.Surface
        row.LayoutOrder = idx
        addCorner(row, 6)
        addStroke(row, isLocked and Color3.fromRGB(175, 65, 145) or THEME.Border, 1)
        table.insert(plrRows, row)

        local char = plr.Character
        local hrp = char and getModelRootPart(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local inSafe = char and hasSafeZoneFlag(plr, char)

        local info = plr.Name
        if hrp and myHRP then
            info = info .. (" [%dm]"):format(math.floor((hrp.Position - myHRP.Position).Magnitude))
        else
            info = info .. " [Far]"
        end
        if hum and hum.MaxHealth > 0 then
            info = info .. (" %d%%"):format(math.floor((hum.Health / hum.MaxHealth) * 100))
        end
        if inSafe then info = info .. " [Safe]" end
        if friendCache[plr.UserId] then info = info .. " [Fr]" end

        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -98, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = hrp and THEME.Text or THEME.Subtext
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Text = info

        local farmBtn = Instance.new("TextButton", row)
        farmBtn.Size = UDim2.new(0, 44, 0, 22)
        farmBtn.Position = UDim2.new(1, -88, 0.5, -11)
        farmBtn.BackgroundColor3 = Color3.fromRGB(165, 55, 125)
        farmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        farmBtn.TextSize = 10
        farmBtn.Font = Enum.Font.GothamBold
        farmBtn.Text = "FARM"
        addCorner(farmBtn, 5)

        bindTap(farmBtn, function()
            CONFIG.CurrentTarget = "Player"
            CONFIG.SelectedPlayerName = plr.Name
            dmgTrackUserId = nil
            safeZoneWarn = false
            table.clear(skippedPlayers)
            syncTargetUI()
            syncContextVisibility()
            setFarmingState(true)
            selectTab("Farm")
        end)

        local tpBtn = Instance.new("TextButton", row)
        tpBtn.Size = UDim2.new(0, 36, 0, 22)
        tpBtn.Position = UDim2.new(1, -40, 0.5, -11)
        tpBtn.BackgroundColor3 = hrp and THEME.Accent or THEME.Elevated
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.TextSize = 10
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.Text = "TP"
        addCorner(tpBtn, 5)

        bindTap(tpBtn, function()
            local c = plr.Character
            local r = c and getModelRootPart(c)
            if r and isValidPos(r.Position) then
                setFarmingState(false)
                teleportTo(r.Position + Vector3.new(0, 5, 4))
            else
                plrCountLbl.Text = plr.Name .. " is streamed out!"
            end
        end)
    end
end

-- Initial UI Sync
syncTargetUI()
syncContextVisibility()
selectTab("Farm")

-- ============================================================================
-- Non-Blocking Combat & Status Loop
-- ============================================================================

task.spawn(function()
    while alive do
        local char, myHRP, myHum = getCharacterParts()
        local tool = char and getActiveTool(char, myHum) or nil
        toolLabel.Text = "Tool: " .. (tool and tool.Name or "(equip any)")

        local target, targetHRP, targetHum, targetLabel, targetPlr = findSelectedTarget()
        local isPlayerMode = (CONFIG.CurrentTarget == "Player")

        if retreating then
            statusLabel.Text = "SAFE PLATFORM (Healing...)"
            statusLabel.TextColor3 = Color3.fromRGB(255, 115, 115)
            statusDot.BackgroundColor3 = THEME.Red
            tweenProp(hpBarFill, { Size = UDim2.new(0, 0, 1, 0) })
        elseif target and targetHRP and targetHum and myHRP then
            local d = math.floor((targetHRP.Position - myHRP.Position).Magnitude)
            local displayName = targetLabel or CONFIG.CurrentTarget
            local warn = safeZoneWarn and " [Safe?]" or ""
            statusLabel.Text = ("%s  |  %dm  |  %d HP%s"):format(displayName, d, math.floor(targetHum.Health), warn)
            statusLabel.TextColor3 = safeZoneWarn and THEME.Amber or THEME.Text
            statusDot.BackgroundColor3 = farming and THEME.Green or THEME.Subtext

            local ratio = (targetHum.MaxHealth > 0) and math.clamp(targetHum.Health / targetHum.MaxHealth, 0, 1) or 0
            local barColor = ratio > 0.5 and THEME.Green or (ratio > 0.25 and THEME.Amber or THEME.Red)
            tweenProp(hpBarFill, { Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = barColor })
        else
            safeZoneWarn = false
            statusDot.BackgroundColor3 = farming and THEME.Amber or THEME.Subtext
            tweenProp(hpBarFill, { Size = UDim2.new(0, 0, 1, 0) })

            if CONFIG.CurrentTarget == "SeaBeast" and farming then
                if myHum and myHum.SeatPart then
                    statusLabel.Text = "SeaBeast: waiting in boat..."
                elseif CONFIG.SeaWaterDip then
                    statusLabel.Text = "SeaBeast: water-dipping..."
                else
                    statusLabel.Text = "SeaBeast: floating safely..."
                end
            elseif CONFIG.CurrentTarget == "DoughKing" and farming then
                statusLabel.Text = "DoughKing: waiting at spawner..."
            elseif CONFIG.CurrentTarget == "PerfectCell" and farming then
                statusLabel.Text = ("PerfectCell: patrolling %d/%d..."):format(perfectCellPatrolIdx, #CONFIG.PerfectCellSpawns)
            elseif isPlayerMode then
                if farming then
                    statusLabel.Text = CONFIG.SelectedPlayerName
                        and ("Waiting/Far: " .. CONFIG.SelectedPlayerName)
                        or "Player: no valid target..."
                else
                    statusLabel.Text = "Player: idle"
                end
            elseif farming and CONFIG.SavedSpots[CONFIG.CurrentTarget] == nil then
                statusLabel.Text = CONFIG.CurrentTarget .. ": go near spawn once"
            elseif farming then
                statusLabel.Text = CONFIG.CurrentTarget .. ": moving / waiting..."
            else
                statusLabel.Text = CONFIG.CurrentTarget .. ": idle"
            end
            statusLabel.TextColor3 = THEME.Subtext
        end

        if farming and not retreating and inAttackRange and char and myHRP and tool and target and targetHRP then
            local now = os.clock()

            if isPlayerMode and CONFIG.AutoSkipSafeZone and targetPlr and targetHum then
                if dmgTrackUserId ~= targetPlr.UserId then
                    dmgTrackUserId = targetPlr.UserId
                    dmgTrackLastHp = targetHum.Health
                    dmgTrackStartTime = now
                    safeZoneWarn = false
                else
                    if targetHum.Health < dmgTrackLastHp - 0.5 then
                        dmgTrackLastHp = targetHum.Health
                        dmgTrackStartTime = now
                        safeZoneWarn = false
                    elseif now - dmgTrackStartTime >= CONFIG.NoDamageTimeout then
                        if CONFIG.SelectedPlayerName == nil then
                            skippedPlayers[targetPlr.UserId] = now + CONFIG.SafeZoneSkipDuration
                            dmgTrackUserId = nil
                            safeZoneWarn = false
                            statusLabel.Text = "Skipped SafeZone: " .. targetPlr.Name
                        else
                            safeZoneWarn = true
                        end
                    end
                end
            else
                dmgTrackUserId = nil
                safeZoneWarn = false
            end

            if now - lastAttackTime >= CONFIG.AttackInterval then
                lastAttackTime = now
                if CONFIG.UseToolActivate then
                    pcall(function() tool:Activate() end)
                end
                if CONFIG.UseLeftClick then
                    sendLeftClick()
                end
            end

            if now - lastGlobalSkillTime >= CONFIG.BetweenSkillsDelay then
                local skillFolder = findSkillFolderForTool(tool.Name)
                if skillFolder then
                    for _, keyName in ipairs(CONFIG.SkillOrder) do
                        if CONFIG.EnabledSkills[keyName] then
                            local remote = skillFolder:FindFirstChild(keyName)
                            if remote and remote:IsA("RemoteEvent") then
                                local lastUsed = lastSkillTimes[keyName] or 0
                                if now - lastUsed >= CONFIG.SkillCooldown then
                                    lastSkillTimes[keyName] = now
                                    lastGlobalSkillTime = now
                                    fireSkillRemote(remote, targetHRP, isPlayerMode)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        else
            dmgTrackUserId = nil
        end

        task.wait(0.05)
    end
end)

-- ============================================================================
-- Mac Keyboard Hotkeys & Button Handlers
-- ============================================================================

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not alive or gameProcessed then return end
    if input.KeyCode == CONFIG.ToggleUIKey then
        mainFrame.Visible = not mainFrame.Visible
    elseif input.KeyCode == CONFIG.ToggleFarmKey then
        setFarmingState(not farming)
    end
end))

bindTap(minBtn, function()
    minimized = not minimized
    contentWrap.Visible = not minimized
    tweenProp(mainFrame, { Size = UDim2.new(0, PANEL_WIDTH, 0, minimized and MINI_HEIGHT or FULL_HEIGHT) })
    minBtn.Text = minimized and "+" or "-"
end)

bindTap(toggleBtn, function()
    setFarmingState(not farming)
end)

bindTap(pickPlayerBtn, function()
    selectTab("Players")
end)

bindTap(saveTargetBtn, function()
    if CONFIG.CurrentTarget == "Player" then return end
    local _, myHRP = getCharacterParts()
    if myHRP and isValidPos(myHRP.Position) then
        CONFIG.SavedSpots[CONFIG.CurrentTarget] = myHRP.Position
        saveConfig()
        saveTargetBtn.Text = "Saved " .. CONFIG.CurrentTarget .. " Spot!"
        if activeTab == "TP" then rebuildTpList() end
        task.delay(1.5, function()
            if alive then saveTargetBtn.Text = "Save Current Spot for Target" end
        end)
    end
end)

bindTap(tpRefreshBtn, rebuildTpList)
bindTap(plrRefreshBtn, rebuildPlayersList)

bindTap(nearestPlrBtn, function()
    CONFIG.CurrentTarget = "Player"
    CONFIG.SelectedPlayerName = nil
    dmgTrackUserId = nil
    safeZoneWarn = false
    table.clear(skippedPlayers)
    syncTargetUI()
    syncContextVisibility()
    setFarmingState(true)
    selectTab("Farm")
end)

bindTap(saveSpotBtn, function()
    local _, myHRP = getCharacterParts()
    if myHRP and isValidPos(myHRP.Position) then
        local idx = #customBookmarks + 1
        table.insert(customBookmarks, {
            Name = ("Spot %d (%d, %d)"):format(idx, math.floor(myHRP.Position.X), math.floor(myHRP.Position.Z)),
            Pos = myHRP.Position,
        })
        saveConfig()
        rebuildTpList()
    end
end)

bindTap(closeBtn, function()
    setFarmingState(false)
    alive = false
    for _, conn in ipairs(connections) do
        conn:Disconnect()
    end
    table.clear(connections)
    if targetHighlight then targetHighlight:Destroy() end
    if seaPlatform then seaPlatform:Destroy() end
    gui:Destroy()
end)