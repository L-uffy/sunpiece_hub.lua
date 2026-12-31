-- Sun Piece Hub v5.0 (Key System + Living UI + Hardcoded Islands | PC & Mobile)

-- >>> EDIT ONLY THESE TWO URLS BEFORE OBFUSCATING <<<
local KEY_SYSTEM = {
    Enabled = true,
    KeyURL = "https://raw.githubusercontent.com/L-uffy/sunpiece_hub.lua/refs/heads/main/key.txt",       -- Raw GitHub URL to your key.txt file
    GetKeyLink = "https://direct-link.net/2722732/vtaMdJzWkYZV", -- Your Linkvertise Text post containing the key
    SaveFile = "EPHS_SunPieceHub_v5_Key.txt",
    Note = "Complete the Linkvertise step to get today's key.",
}

local cloneref = (type(cloneref) == "function") and cloneref or function(obj) return obj end

local Services = {
    Players           = cloneref(game:GetService("Players")),
    Workspace         = cloneref(game:GetService("Workspace")),
    ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage")),
    RunService        = cloneref(game:GetService("RunService")),
    UserInputService  = cloneref(game:GetService("UserInputService")),
    TweenService      = cloneref(game:GetService("TweenService")),
    HttpService       = cloneref(game:GetService("HttpService")),
    CoreGui           = cloneref(game:GetService("CoreGui")),
}

local okVIM, VirtualInputManager = pcall(function() return cloneref(game:GetService("VirtualInputManager")) end)
if not okVIM then VirtualInputManager = nil end

local okVU, VirtualUser = pcall(function() return cloneref(game:GetService("VirtualUser")) end)
if not okVU then VirtualUser = nil end

local LocalPlayer = Services.Players.LocalPlayer
local CONFIG_FILE = "EPHS_SunPieceHub_v5.json"
local IS_MOBILE = Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled

local PLAYER_POS_MODES = { "Behind", "Above", "Under", "Orbit" }

local ACCENT_THEMES = {
    Ocean    = { primary = Color3.fromRGB(56, 139, 253),  secondary = Color3.fromRGB(129, 140, 248) },
    Amethyst = { primary = Color3.fromRGB(168, 85, 247),  secondary = Color3.fromRGB(236, 72, 153)  },
    Crimson  = { primary = Color3.fromRGB(239, 68, 68),   secondary = Color3.fromRGB(249, 115, 22)  },
    Emerald  = { primary = Color3.fromRGB(16, 185, 129),  secondary = Color3.fromRGB(6, 182, 212)   },
    Gold     = { primary = Color3.fromRGB(245, 158, 11),  secondary = Color3.fromRGB(251, 113, 133) },
}

local BOSS_HUNT_ORDER = {
    "Soul King [Lvl 7000]",
    "Shadow Manipulator [Lvl 5000]",
    "Hunt Boss [Lvl 3000]",
    "Law [Lvl 3000]",
    "SeaBeast [Lvl 3500]",
    "Aizen [Lvl 2800]",
    "Donut [Lvl 2500]",
    "Ego [Lvl 2400]",
    "Jinbei [Lvl 2300]",
    "Dragon [Lvl 2000]",
    "Sjw [Lvl 2000]",
    "Dough King [Lvl 2000]",
}

local TARGET_CATALOG = {
    { id = "BossHunt",       label = "Auto Boss Hunt",           isBossHunt = true },
    { id = "Player",         label = "Players (PvP)",            isPlayer = true },

    { id = "SoulKing",       label = "Soul King [7000]",         name = "Soul King [Lvl 7000]",          path = { "Islands", "Island24" },            pos = Vector3.new(30045.7, 896.7, -30734.6) },
    { id = "ShadowManip",    label = "Shadow Manip [5000]",      name = "Shadow Manipulator [Lvl 5000]", path = { "Islands", "Island26", "Bandits" }, pos = Vector3.new(31835.1, 2939.2, -35470.6) },
    { id = "SeaBeast",       label = "Sea Beast [3500]",         name = "SeaBeast [Lvl 3500]",           path = {},                                   pos = Vector3.new(72.5, -31.1, 650.1), isSea = true },
    { id = "HuntBoss",       label = "Hunt Boss [3000]",         name = "Hunt Boss [Lvl 3000]",          path = { "HuntEvent" },                      pos = Vector3.new(13850.6, 728.2, -12672.5) },
    { id = "Law",            label = "Law [3000]",               name = "Law [Lvl 3000]",                path = { "Islands", "Island24" },            pos = Vector3.new(33284.6, 896.6, -34068.1) },
    { id = "BatGuard",       label = "Bat Guardians [3000]",     name = "Bat Guardians [Lvl 3000]",      path = { "Islands", "Island26", "Bandits" }, pos = Vector3.new(28393.2, 2502.8, -32767.9) },
    { id = "Aizen",          label = "Aizen [2800]",             name = "Aizen [Lvl 2800]",              path = { "Islands", "Island19", "Bandits" }, pos = Vector3.new(5798.2, 40.7, 40622.5) },
    { id = "AngelGuard",     label = "Angel Guardians [2700]",   name = "Angel Guardians [Lvl 2700]",    path = { "Islands", "Island24", "Bandits" }, pos = Vector3.new(27387.8, 1070.0, -28736.9) },
    { id = "Donut",          label = "Donut [2500]",             name = "Donut [Lvl 2500]",              path = { "Bosses" },                         pos = Vector3.new(2015.0, 5.3, -4114.6) },
    { id = "Fishman",        label = "Fishman [2500]",           name = "Fishman [Lvl 2500]",            path = { "Islands", "Island21", "Bandits" }, pos = Vector3.new(-3102.8, 44.7, 40677.7) },
    { id = "Wanda",          label = "Wanda [2500]",             name = "Wanda [Lvl 2500]",              path = { "Islands", "Island22" },            pos = Vector3.new(-4190.0, 3.6, 34888.0) },
    { id = "Ego",            label = "Ego [2400]",               name = "Ego [Lvl 2400]",                path = { "Islands", "Island18", "Bandits" }, pos = Vector3.new(2460.9, 478.3, 33195.6) },
    { id = "Jinbei",         label = "Jinbei [2300]",            name = "Jinbei [Lvl 2300]",             path = { "Islands", "Island18", "Bandits" }, pos = Vector3.new(1041.1, 26.8, 33206.2) },
    { id = "Itashi",         label = "Itashi [2300]",            name = "Itashi [Lvl 2300]",             path = { "Islands", "Island21", "Bandits" }, pos = Vector3.new(-4931.1, 44.7, 42023.1) },
    { id = "Dragon",         label = "Dragon [2000]",            name = "Dragon [Lvl 2000]",             path = { "Islands", "Island19", "Dimension" }, pos = Vector3.new(20422, 728, 23034) },
    { id = "DoughKing",      label = "Dough King [2000]",        name = "Dough King [Lvl 2000]",         path = {},                                   pos = Vector3.new(-17860.8, 728, 18520.8) },
    { id = "PerfectCell",    label = "Perfect Cell [2000]",      name = "Perfect Cell [Lvl 2000]",       path = { "Islands", "Island19", "Bandits" }, pos = Vector3.new(3835, 13, 38419), isPatrol = true },
    { id = "Omni",           label = "Omni [2000]",              name = "Omni [Lvl 2000]",               path = { "Islands", "Island14" },            pos = Vector3.new(32493.8, 574.0, 1345.4) },
    { id = "GokuBlak",       label = "Goku Blak [2000]",         name = "Goku Blak [Lvl 2000]",          path = { "Islands", "Island20", "Bandits" }, pos = Vector3.new(-1355.5, 40.7, 32609.7) },
    { id = "Sjw",            label = "Sjw [2000]",               name = "Sjw [Lvl 2000]",                path = {},                                   pos = Vector3.new(28164.7, 15.0, 266.2) },
    { id = "Shanks",         label = "Shanks [1900]",            name = "Shanks [Lvl 1900]",             path = { "Islands", "Island18", "Bandits" }, pos = Vector3.new(2830.7, 25.0, 35254.8) },
    { id = "Zorojiro",       label = "Zorojiro [1800]",          name = "Zorojiro [Lvl 1800]",           path = { "Islands", "Island13" },            pos = Vector3.new(29625.2, 5.0, 3902.7) },
    { id = "MirrorLady",     label = "Mirror Lady [1800]",       name = "Mirror Lady [Lvl 1800]",        path = { "Islands", "Island16", "Bandits" }, pos = Vector3.new(-981.8, 10.2, 35899.8) },
    { id = "Fuji",           label = "Fuji [1200]",              name = "Fuji [Lvl 1200]",               path = { "Islands", "Island15" },            pos = Vector3.new(32102.4, 2.6, 3903.3) },
    { id = "Doflamingo",     label = "Doflamingo [1000]",        name = "Doflamingo [Lvl 1000]",         path = { "Islands", "Island10", "Bandits" }, pos = Vector3.new(27982.5, 10.3, 1338.8) },
    { id = "Yuji",           label = "Yuji [1000]",              name = "Yuji [Lvl 1000]",               path = { "Islands", "Island12", "Bandits" }, pos = Vector3.new(31840.4, 5.0, -1253.7) },
    { id = "Aokiji",         label = "Aokiji [1000]",            name = "Aokiji [Lvl 1000]",             path = { "Islands", "Island12", "Bandits" }, pos = Vector3.new(30398.5, 5.0, -1250.8) },
    { id = "Knights",        label = "Knights [900]",            name = "Knights [Lvl 900]",             path = { "Islands", "Island10", "Bandits" }, pos = Vector3.new(28611.6, 10.2, 136.6) },
    { id = "Sakura",         label = "Sakura [900]",             name = "Sakura [Lvl 900]",              path = { "Islands", "Island11", "Bandits" }, pos = Vector3.new(26750.0, 5.0, -1610.8) },
    { id = "Admiral",        label = "Admiral [800]",            name = "Admiral [Lvl 800]",             path = { "Islands", "Island8", "Bandits" },  pos = Vector3.new(-147.0, 9.7, -4496.7) },
    { id = "GodOfThunder",   label = "God Of Thunder [700]",     name = "God Of Thunder [Lvl 700]",      path = { "Islands", "Island7", "Bandits" },  pos = Vector3.new(3514.9, 15.0, 9526.1) },
    { id = "SkyGuard",       label = "Sky Guardians [600]",      name = "Sky Guardians [Lvl 600]",       path = { "Islands", "Island7", "Bandits" },  pos = Vector3.new(3393.2, 9.7, 5309.9) },
    { id = "Yeti",           label = "Yeti [500]",               name = "Yeti [Lvl 500]",                path = { "Islands", "Island5", "IceDimension" }, pos = Vector3.new(2490.7, 19717.3, -58890.6) },
    { id = "Pillager",       label = "Pillager [500]",           name = "Pillager [Lvl 500]",            path = { "Islands", "Island5", "Bandits" },  pos = Vector3.new(5536.4, 108.5, -3770.3) },
    { id = "BlackLeg",       label = "Black Leg [300]",          name = "Black Leg[Lvl 300]",            path = { "Islands", "Island4", "Bandits" },  pos = Vector3.new(-7283.4, 166.2, 5518.9) },
    { id = "Pirates",        label = "Pirates [200]",            name = "Pirates[Lvl 200]",              path = { "Islands", "Island4", "Bandits" },  pos = Vector3.new(-7249.9, 12.7, 5456.9) },
    { id = "Marine",         label = "Marine [100]",             name = "Marine[Lvl 100]",               path = { "Islands", "Island3", "Bandits" },  pos = Vector3.new(-2476.7, 246.7, 4308.0) },
    { id = "Monkey",         label = "Monkey [50]",              name = "Monkey[Lvl 50]",                path = { "Islands", "Island2", "Bandits" },  pos = Vector3.new(2228.8, 24.4, 819.7) },
    { id = "Bandit",         label = "Bandit [1]",               name = "Bandit[Lvl 1]",                 path = { "Islands", "Island1", "Bandits" },  pos = Vector3.new(71.0, 0.6, -890.4) },
}

local TARGET_BY_ID = {}
for _, t in ipairs(TARGET_CATALOG) do TARGET_BY_ID[t.id] = t end

local STATIC_TELEPORTS = {
    Spawners = {
        { Name = "Dough King Spawner (I16)", Pos = Vector3.new(-17860.8, 728.0, 18520.8) },
        { Name = "Hunt Boss Spawner",        Pos = Vector3.new(13850.6, 730.0, -12672.5) },
        { Name = "Dragon Room (I19)",        Pos = Vector3.new(20422.0, 732.0, 23034.0) },
        { Name = "Mihawk Spawner (I4)",      Pos = Vector3.new(-6909.0, 20.0, 6014.5) },
        { Name = "Cid Spawner (I6)",         Pos = Vector3.new(-3041.6, 16.0, -1922.5) },
        { Name = "Sukuna Spawner (I6)",      Pos = Vector3.new(-3020.9, 16.0, -1922.5) },
    },
    Raids = {
        { Name = "Goku Raid",   Pos = Vector3.new(30881.7, 8.0, -3388.4) },
        { Name = "Dark Raid",   Pos = Vector3.new(30881.7, 8.0, -3434.4) },
        { Name = "Gum V2 Raid", Pos = Vector3.new(30881.7, 8.0, -3476.3) },
    },
    Dealers = {
        { Name = "V3 Awk Room (I12)",         Pos = Vector3.new(31654.5, 760.0, -18916.4) },
        { Name = "Race Awakener (I12)",       Pos = Vector3.new(31203.5, 8.0, -3851.9) },
        { Name = "Dragon Race Dealer (I19)",  Pos = Vector3.new(5281.6, 447.0, 40046.2) },
        { Name = "Leviathan Race (I21)",      Pos = Vector3.new(-3735.8, 51.0, 41904.1) },
        { Name = "Ghoul Race Dealer (I26)",   Pos = Vector3.new(27889.5, 2950.0, -32601.6) },
        { Name = "Superhuman Dealer (I29)",   Pos = Vector3.new(8138.6, 52.0, 31122.4) },
        { Name = "CDK Dealer (I16)",          Pos = Vector3.new(-654.5, 18.0, 35091.6) },
        { Name = "TTK Dealer (I22)",          Pos = Vector3.new(-5827.8, 1019.0, 34332.7) },
        { Name = "Kikoku Dealer (I24)",       Pos = Vector3.new(29356.7, 903.0, -30360.1) },
        { Name = "Enma Dealer (I10)",         Pos = Vector3.new(28212.6, 16.0, 1093.6) },
        { Name = "Buso V2 Dealer (I22)",      Pos = Vector3.new(-7522.7, 2.0, 35763.5) },
        { Name = "Haki Stats Dealer (I19)",   Pos = Vector3.new(4087.2, 337.0, 41677.0) },
        { Name = "Haki Color (I13)",          Pos = Vector3.new(27555.1, 17.0, 512.6) },
        { Name = "Ability Teacher (I8)",      Pos = Vector3.new(-1124.9, 102.0, -6258.5) },
        { Name = "Third Sea Expert (I15)",    Pos = Vector3.new(31565.9, 6.0, 4108.5) },
        { Name = "Second Sea NPC (I9)",       Pos = Vector3.new(6203.1, 103.0, 844.3) },
        { Name = "Fruit Dealer Sea 1 (I1)",   Pos = Vector3.new(-1084.9, 7.0, 50.8) },
        { Name = "Fruit Dealer Sea 2 (I10)",  Pos = Vector3.new(27707.8, 17.0, 696.3) },
        { Name = "Fruit Dealer Sea 3 (I16)",  Pos = Vector3.new(-1624.6, 16.0, 35940.0) },
    },
}

local CONFIG = {
    Theme = "Ocean",
    CurrentTargetId = "BossHunt",
    PerfectCellSpawns = {
        Vector3.new(3835, 13, 38419), Vector3.new(3836, 13, 38686),
        Vector3.new(3836, 13, 38931), Vector3.new(3835, 13, 39152),
        Vector3.new(4117, 13, 39152), Vector3.new(4117, 13, 38931),
        Vector3.new(4117, 13, 38682), Vector3.new(4157, 13, 38419),
    },
    ToggleUIKey = Enum.KeyCode.RightShift,
    ToggleFarmKey = Enum.KeyCode.G,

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

    TravelMode = "fly",
    FlySpeed = 300,
    Noclip = true,
    EngageDistance = 24,
    Offset = Vector3.new(0, 7, 3),
    FaceBoss = true,

    SeaBeastOffset = Vector3.new(0, 22, 8),
    SeaBeastEngageDistance = 42,
    SeaWaterDip = false,
    WaterDipRetreatPercent = 0.45,
    WaterDipResumePercent = 0.85,
    WaterDipSafeHeight = 20,

    LowHpRetreat = true,
    RetreatAtPercent = 0.25,
    ResumeAtPercent = 0.65,
    RetreatHeight = 65,

    UseToolActivate = true,
    UseLeftClick = not IS_MOBILE,
    AttackInterval = 0.11,
    SkillFolders = { "FruitSkills", "SwordSkills", "FightingSkills", "GunSkills", "BloodlineSkills" },
    SkillOrder = { "Z", "X", "C", "V", "F" },
    EnabledSkills = { Z = true, X = true, C = true, V = false, F = true },
    SkillArgMode = "cframe",
    SkillCooldown = 3.5,
    BetweenSkillsDelay = 0.22,

    AutoCollectItems = false,
    FruitsOnly = true,
    MinItemValue = 100000,

    TargetESP = true,
    ItemESP = true,
    BossESP = false,
    PlayerESP = false,

    AutoBuso = false,
    AutoKen = false,
    SavedSpots = {},
}

-- Shared Runtime State (with all 24 verified islands pre-cached)
local State = {
    alive = true,
    farming = false,
    windowOpen = true,
    baseScale = 1.0,
    retreating = false,
    inAttackRange = false,
    lastAttackTime = 0,
    lastGlobalSkillTime = 0,
    lastSkillTimes = {},
    lastToolName = nil,
    cachedTargetModel = nil,
    perfectCellPatrolIdx = 1,
    cachedSkillToolName = nil,
    cachedSkillFolder = nil,
    vimBroken = false,
    noclipActive = false,
    origCollide = setmetatable({}, { __mode = "k" }),
    cachedIslandPos = {
        Island1  = Vector3.new(71.0, 10.0, -890.4),
        Island2  = Vector3.new(2228.8, 25.0, 819.7),
        Island3  = Vector3.new(-2476.7, 247.0, 4308.0),
        Island4  = Vector3.new(-7249.9, 15.0, 5456.9),
        Island5  = Vector3.new(5536.4, 109.0, -3770.3),
        Island6  = Vector3.new(-3041.6, 16.0, -1922.5),
        Island7  = Vector3.new(3393.2, 12.0, 5309.9),
        Island8  = Vector3.new(-147.0, 12.0, -4496.7),
        Island9  = Vector3.new(6203.1, 103.0, 844.3),
        Island10 = Vector3.new(27982.5, 12.0, 1338.8),
        Island11 = Vector3.new(26750.0, 8.0, -1610.8),
        Island12 = Vector3.new(31203.5, 10.0, -3851.9),
        Island13 = Vector3.new(29625.2, 8.0, 3902.7),
        Island14 = Vector3.new(32493.8, 574.0, 1345.4),
        Island15 = Vector3.new(32102.4, 6.0, 3903.3),
        Island16 = Vector3.new(-981.8, 12.0, 35899.8),
        Island18 = Vector3.new(1041.1, 27.0, 33206.2),
        Island19 = Vector3.new(3835.0, 15.0, 38419.0),
        Island20 = Vector3.new(-1355.5, 41.0, 32609.7),
        Island21 = Vector3.new(-3102.8, 45.0, 40677.7),
        Island22 = Vector3.new(-4190.0, 6.0, 34888.0),
        Island24 = Vector3.new(30045.7, 897.0, -30734.6),
        Island26 = Vector3.new(28393.2, 2503.0, -32767.9),
        Island29 = Vector3.new(8138.6, 52.0, 31122.4),
    },
    customBookmarks = {},
    friendCache = {},
    skippedPlayers = {},
    dmgTrackUserId = nil,
    dmgTrackLastHp = nil,
    dmgTrackStartTime = 0,
    safeZoneWarn = false,
    activeCollectItem = nil,
    connections = {},
    tpSearch = "",
    fpsFrames = 0,
    fpsLast = os.clock(),
    fpsValue = 60,
}

-- ============================================================================
-- Helpers & Persistence
-- ============================================================================

local function isValidPos(pos)
    return typeof(pos) == "Vector3"
        and pos.X == pos.X and pos.Y == pos.Y and pos.Z == pos.Z
        and math.abs(pos.X) < 1e7 and math.abs(pos.Y) < 1e7 and math.abs(pos.Z) < 1e7
end

local function isNonZeroPos(pos)
    return isValidPos(pos) and pos.Magnitude > 5
end

local function formatNumber(n)
    n = math.floor(tonumber(n) or 0)
    if n >= 1e9 then return ("%.1fB"):format(n / 1e9)
    elseif n >= 1e6 then return ("%.1fM"):format(n / 1e6)
    elseif n >= 1e3 then return ("%.1fK"):format(n / 1e3)
    end
    return tostring(n)
end

local hasFS = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function")

local function saveConfig()
    if not hasFS then return end
    local payload = {
        Theme = CONFIG.Theme,
        CurrentTargetId = CONFIG.CurrentTargetId,
        TravelMode = CONFIG.TravelMode,
        FlySpeed = CONFIG.FlySpeed,
        PlayerPosMode = CONFIG.PlayerPosMode,
        LowHpRetreat = CONFIG.LowHpRetreat,
        SeaWaterDip = CONFIG.SeaWaterDip,
        Noclip = CONFIG.Noclip,
        TargetESP = CONFIG.TargetESP,
        ItemESP = CONFIG.ItemESP,
        BossESP = CONFIG.BossESP,
        PlayerESP = CONFIG.PlayerESP,
        AutoCollectItems = CONFIG.AutoCollectItems,
        FruitsOnly = CONFIG.FruitsOnly,
        MinItemValue = CONFIG.MinItemValue,
        AutoBuso = CONFIG.AutoBuso,
        AutoKen = CONFIG.AutoKen,
        SkipForceField = CONFIG.SkipForceField,
        SkipFriends = CONFIG.SkipFriends,
        SkipSameTeam = CONFIG.SkipSameTeam,
        AutoSkipSafeZone = CONFIG.AutoSkipSafeZone,
        EnabledSkills = CONFIG.EnabledSkills,
        Bookmarks = {},
    }
    for _, bm in ipairs(State.customBookmarks) do
        if isValidPos(bm.Pos) then
            table.insert(payload.Bookmarks, { Name = bm.Name, Pos = { x = bm.Pos.X, y = bm.Pos.Y, z = bm.Pos.Z } })
        end
    end
    pcall(function() writefile(CONFIG_FILE, Services.HttpService:JSONEncode(payload)) end)
end

local function loadConfig()
    if not hasFS then return end
    local okE, exists = pcall(isfile, CONFIG_FILE)
    if not okE or not exists then return end
    local okR, raw = pcall(readfile, CONFIG_FILE)
    if not okR or type(raw) ~= "string" then return end
    local okD, data = pcall(function() return Services.HttpService:JSONDecode(raw) end)
    if not okD or type(data) ~= "table" then return end

    if type(data.Theme) == "string" and ACCENT_THEMES[data.Theme] then CONFIG.Theme = data.Theme end
    if type(data.CurrentTargetId) == "string" and TARGET_BY_ID[data.CurrentTargetId] then CONFIG.CurrentTargetId = data.CurrentTargetId end
    if data.TravelMode == "fly" or data.TravelMode == "teleport" then CONFIG.TravelMode = data.TravelMode end
    if type(data.FlySpeed) == "number" and data.FlySpeed >= 50 and data.FlySpeed <= 1000 then CONFIG.FlySpeed = data.FlySpeed end
    if type(data.PlayerPosMode) == "string" then
        for _, m in ipairs(PLAYER_POS_MODES) do if m == data.PlayerPosMode then CONFIG.PlayerPosMode = m break end end
    end
    for _, k in ipairs({
        "LowHpRetreat", "SeaWaterDip", "Noclip", "TargetESP", "ItemESP", "BossESP", "PlayerESP",
        "AutoCollectItems", "FruitsOnly", "AutoBuso", "AutoKen",
        "SkipForceField", "SkipFriends", "SkipSameTeam", "AutoSkipSafeZone"
    }) do
        if type(data[k]) == "boolean" then CONFIG[k] = data[k] end
    end
    if type(data.MinItemValue) == "number" then CONFIG.MinItemValue = data.MinItemValue end
    if type(data.EnabledSkills) == "table" then
        for _, key in ipairs(CONFIG.SkillOrder) do
            if type(data.EnabledSkills[key]) == "boolean" then CONFIG.EnabledSkills[key] = data.EnabledSkills[key] end
        end
    end
    if type(data.Bookmarks) == "table" then
        table.clear(State.customBookmarks)
        for _, bm in ipairs(data.Bookmarks) do
            if type(bm) == "table" and type(bm.Name) == "string" and type(bm.Pos) == "table" then
                local v = Vector3.new(bm.Pos.x or 0, bm.Pos.y or 0, bm.Pos.z or 0)
                if isValidPos(v) then table.insert(State.customBookmarks, { Name = bm.Name, Pos = v }) end
            end
        end
    end
end
loadConfig()

local function mountGui(screenGui, guiName)
    local candidates = {}
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" then table.insert(candidates, hui) end
    end
    table.insert(candidates, Services.CoreGui)
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
    if pg then table.insert(candidates, pg) end
    for _, parent in ipairs(candidates) do
        pcall(function() local old = parent:FindFirstChild(guiName); if old then old:Destroy() end end)
    end
    for _, parent in ipairs(candidates) do
        local ok = pcall(function() screenGui.Parent = parent end)
        if ok and screenGui.Parent == parent then return parent end
    end
    return nil
end

local function bindTap(btn, fn)
    local lastTap = 0
    btn.Activated:Connect(function()
        local now = os.clock()
        if now - lastTap < 0.14 then return end
        lastTap = now
        fn()
    end)
end

local function makeDraggable(frame, dragHandle, onTapCallback)
    local handle = dragHandle or frame
    local dragging, moved, dragInput, dragStart, startPos = false, false, nil, nil, nil
    table.insert(State.connections, handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, dragStart, startPos = true, false, input.Position, frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    if dragging and not moved and onTapCallback then onTapCallback() end
                    dragging = false
                end
            end)
        end
    end))
    table.insert(State.connections, handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))
    table.insert(State.connections, Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput and dragStart and startPos then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then moved = true end
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end

-- Shared Theme & UI Styling Helpers (used by both Key System and Main Hub)
local THEME = {
    Bg        = Color3.fromRGB(11, 14, 21),
    Sidebar   = Color3.fromRGB(16, 20, 30),
    Card      = Color3.fromRGB(22, 27, 40),
    Elevated  = Color3.fromRGB(30, 38, 56),
    Hover     = Color3.fromRGB(38, 48, 70),
    Border    = Color3.fromRGB(44, 55, 78),
    Text      = Color3.fromRGB(243, 246, 252),
    Subtext   = Color3.fromRGB(142, 158, 182),
    Accent    = ACCENT_THEMES[CONFIG.Theme].primary,
    Accent2   = ACCENT_THEMES[CONFIG.Theme].secondary,
    Green     = Color3.fromRGB(16, 185, 129),
    Red       = Color3.fromRGB(239, 68, 68),
    Amber     = Color3.fromRGB(245, 158, 11),
    Purple    = Color3.fromRGB(168, 85, 247),
    ToggleOff = Color3.fromRGB(48, 60, 82),
}

local FAST_TWEEN   = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local SPRING_IN    = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SPRING_OUT   = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
local SLIDE_TWEEN  = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function addCorner(i, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = i; return c end
local function addStroke(i, col, th, tr) local s = Instance.new("UIStroke"); s.Color = col or THEME.Border; s.Thickness = th or 1; s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = i; return s end
local function addGradient(i, c1, c2, rot) local g = Instance.new("UIGradient"); g.Color = ColorSequence.new(c1, c2); g.Rotation = rot or 45; g.Parent = i; return g end
local function tweenProp(i, p, info) pcall(function() Services.TweenService:Create(i, info or FAST_TWEEN, p):Play() end) end

-- ============================================================================
-- GitHub Key System Gate (Runs before the hub, ESP, or loops load)
-- ============================================================================

if KEY_SYSTEM.Enabled then
    local unlocked = false
    local closed = false
    local checking = false
    local keyConns = {}

    local function trimKey(s)
        if type(s) ~= "string" then return "" end
        s = s:gsub("^\239\187\191", "") -- strip UTF-8 BOM if present
        return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function copyToClipboard(text)
        if type(setclipboard) == "function" then
            if pcall(setclipboard, text) then return true end
        end
        if type(toclipboard) == "function" then
            if pcall(toclipboard, text) then return true end
        end
        if type(setrbxclipboard) == "function" then
            if pcall(setrbxclipboard, text) then return true end
        end
        return false
    end

    local function fetchCurrentKey()
        local url = trimKey(KEY_SYSTEM.KeyURL)
        if url == "" or url == "YOUR_GITHUB_RAW_KEY_TXT_URL" then
            return nil, "KeyURL not configured in script yet."
        end
        local sep = string.find(url, "?", 1, true) and "&" or "?"
        local ok, body = pcall(function() return game:HttpGet(url .. sep .. "t=" .. tostring(os.time())) end)
        if not ok or type(body) ~= "string" then
            ok, body = pcall(function() return game:HttpGet(url) end)
        end
        if not ok or type(body) ~= "string" then
            return nil, "Failed to reach GitHub. Check your internet."
        end
        local clean = trimKey(body)
        if clean == "" or string.find(clean, "404: Not Found", 1, true) then
            return nil, "key.txt not found (check Raw GitHub URL)."
        end
        return clean, nil
    end

    local initialStatus = KEY_SYSTEM.Note
    local initialColor = THEME.Subtext

    -- Auto-check locally saved key against GitHub raw key.txt
    if hasFS then
        local okE, exists = pcall(isfile, KEY_SYSTEM.SaveFile)
        if okE and exists then
            local okR, rawSaved = pcall(readfile, KEY_SYSTEM.SaveFile)
            local savedKey = okR and trimKey(rawSaved) or ""
            if savedKey ~= "" then
                local serverKey, err = fetchCurrentKey()
                if serverKey and savedKey == serverKey then
                    unlocked = true
                elseif serverKey then
                    if type(delfile) == "function" then pcall(delfile, KEY_SYSTEM.SaveFile) end
                    initialStatus = "Saved key expired. Get today's new key."
                    initialColor = THEME.Amber
                elseif err then
                    initialStatus = err
                    initialColor = THEME.Red
                end
            end
        end
    end

    if not unlocked then
        local keyGui = Instance.new("ScreenGui")
        keyGui.Name = "EPHS_SunPieceHub_v5_Key"
        keyGui.ResetOnSpawn = false
        keyGui.IgnoreGuiInset = true
        keyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        mountGui(keyGui, keyGui.Name)

        local K_W, K_H = 360, 224
        local keyFrame = Instance.new("Frame", keyGui)
        keyFrame.Size = UDim2.new(0, K_W, 0, K_H)
        keyFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        keyFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        keyFrame.BackgroundColor3 = THEME.Bg
        keyFrame.BackgroundTransparency = 0.04
        keyFrame.ClipsDescendants = true
        keyFrame.Active = true
        addCorner(keyFrame, 13)

        local keyStroke = addStroke(keyFrame, Color3.fromRGB(255, 255, 255), 1.4, 0.25)
        local keyBorderGrad = addGradient(keyStroke, THEME.Accent, THEME.Accent2, 0)

        local keyScale = Instance.new("UIScale", keyFrame)
        local keyBaseScale = 1.0
        local function updateKeyScale()
            local cam = Services.Workspace.CurrentCamera
            if not cam then return end
            local vp = cam.ViewportSize
            keyBaseScale = math.clamp(math.min((vp.X - 24) / K_W, (vp.Y - 36) / K_H), 0.72, 1.0)
            keyScale.Scale = keyBaseScale
        end
        updateKeyScale()
        if Services.Workspace.CurrentCamera then
            table.insert(keyConns, Services.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateKeyScale))
        end

        -- Top Bar (transparent so outer rounded corners stay smooth)
        local keyTop = Instance.new("Frame", keyFrame)
        keyTop.Size = UDim2.new(1, 0, 0, 52)
        keyTop.BackgroundTransparency = 1

        -- Draggable header tracked in keyConns
        do
            local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
            table.insert(keyConns, keyTop.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging, dragStart, startPos = true, input.Position, keyFrame.Position
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then dragging = false end
                    end)
                end
            end))
            table.insert(keyConns, keyTop.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    dragInput = input
                end
            end))
            table.insert(keyConns, Services.UserInputService.InputChanged:Connect(function(input)
                if dragging and input == dragInput and dragStart and startPos then
                    local delta = input.Position - dragStart
                    keyFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end))
        end

        local keyTopDiv = Instance.new("Frame", keyFrame)
        keyTopDiv.Size = UDim2.new(1, -28, 0, 1)
        keyTopDiv.Position = UDim2.new(0, 14, 0, 52)
        keyTopDiv.BackgroundColor3 = THEME.Border
        keyTopDiv.BorderSizePixel = 0

        local kLogo = Instance.new("Frame", keyTop)
        kLogo.Size = UDim2.new(0, 30, 0, 30)
        kLogo.Position = UDim2.new(0, 14, 0.5, -15)
        kLogo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        addCorner(kLogo, 9)
        local kLogoGrad = addGradient(kLogo, THEME.Accent, THEME.Accent2, 45)

        local kLogoTxt = Instance.new("TextLabel", kLogo)
        kLogoTxt.Size = UDim2.new(1, 0, 1, 0)
        kLogoTxt.BackgroundTransparency = 1
        kLogoTxt.Text = "SP"
        kLogoTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
        kLogoTxt.Font = Enum.Font.GothamBlack
        kLogoTxt.TextSize = 13

        local kTitle = Instance.new("TextLabel", keyTop)
        kTitle.Size = UDim2.new(1, -98, 0, 17)
        kTitle.Position = UDim2.new(0, 52, 0, 10)
        kTitle.BackgroundTransparency = 1
        kTitle.Text = "Sun Piece Hub"
        kTitle.TextColor3 = THEME.Text
        kTitle.Font = Enum.Font.GothamBold
        kTitle.TextSize = 14
        kTitle.TextXAlignment = Enum.TextXAlignment.Left

        local kSub = Instance.new("TextLabel", keyTop)
        kSub.Size = UDim2.new(1, -98, 0, 13)
        kSub.Position = UDim2.new(0, 52, 0, 27)
        kSub.BackgroundTransparency = 1
        kSub.Text = "v5.0  •  Key System"
        kSub.TextColor3 = THEME.Subtext
        kSub.Font = Enum.Font.Gotham
        kSub.TextSize = 10
        kSub.TextXAlignment = Enum.TextXAlignment.Left

        local kCloseBtn = Instance.new("TextButton", keyTop)
        kCloseBtn.Size = UDim2.new(0, 26, 0, 26)
        kCloseBtn.Position = UDim2.new(1, -40, 0.5, -13)
        kCloseBtn.BackgroundColor3 = Color3.fromRGB(165, 45, 55)
        kCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        kCloseBtn.TextSize = 12
        kCloseBtn.Font = Enum.Font.GothamBold
        kCloseBtn.Text = "X"
        addCorner(kCloseBtn, 7)

        local statusLbl = Instance.new("TextLabel", keyFrame)
        statusLbl.Size = UDim2.new(1, -28, 0, 32)
        statusLbl.Position = UDim2.new(0, 14, 0, 62)
        statusLbl.BackgroundTransparency = 1
        statusLbl.Text = initialStatus
        statusLbl.TextColor3 = initialColor
        statusLbl.Font = Enum.Font.GothamMedium
        statusLbl.TextSize = 11
        statusLbl.TextWrapped = true
        statusLbl.TextXAlignment = Enum.TextXAlignment.Left

        local keyBox = Instance.new("TextBox", keyFrame)
        keyBox.Size = UDim2.new(1, -28, 0, 36)
        keyBox.Position = UDim2.new(0, 14, 0, 102)
        keyBox.BackgroundColor3 = THEME.Card
        keyBox.TextColor3 = THEME.Text
        keyBox.PlaceholderColor3 = THEME.Subtext
        keyBox.PlaceholderText = "Paste your key here..."
        keyBox.Text = ""
        keyBox.TextSize = 12
        keyBox.Font = Enum.Font.GothamMedium
        keyBox.TextXAlignment = Enum.TextXAlignment.Left
        keyBox.ClearTextOnFocus = false
        addCorner(keyBox, 8)
        local keyBoxStroke = addStroke(keyBox, THEME.Border, 1, 0.25)
        local keyBoxPad = Instance.new("UIPadding", keyBox)
        keyBoxPad.PaddingLeft, keyBoxPad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)

        keyBox.Focused:Connect(function() tweenProp(keyBoxStroke, { Color = THEME.Accent, Transparency = 0 }) end)
        keyBox.FocusLost:Connect(function() tweenProp(keyBoxStroke, { Color = THEME.Border, Transparency = 0.25 }) end)

        local getKeyBtn = Instance.new("TextButton", keyFrame)
        getKeyBtn.Size = UDim2.new(0.5, -18, 0, 36)
        getKeyBtn.Position = UDim2.new(0, 14, 1, -52)
        getKeyBtn.BackgroundColor3 = THEME.Elevated
        getKeyBtn.TextColor3 = THEME.Text
        getKeyBtn.TextSize = 12
        getKeyBtn.Font = Enum.Font.GothamBold
        getKeyBtn.Text = "Get Key"
        getKeyBtn.AutoButtonColor = false
        addCorner(getKeyBtn, 8)
        addStroke(getKeyBtn, THEME.Border, 1, 0.3)

        local unlockBtn = Instance.new("TextButton", keyFrame)
        unlockBtn.Size = UDim2.new(0.5, -18, 0, 36)
        unlockBtn.Position = UDim2.new(0.5, 4, 1, -52)
        unlockBtn.BackgroundColor3 = THEME.Green
        unlockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        unlockBtn.TextSize = 12
        unlockBtn.Font = Enum.Font.GothamBold
        unlockBtn.Text = "Unlock"
        unlockBtn.AutoButtonColor = false
        addCorner(unlockBtn, 8)

        table.insert(keyConns, Services.RunService.Heartbeat:Connect(function()
            local t = os.clock()
            keyBorderGrad.Rotation = (t * 28) % 360
            kLogoGrad.Rotation = (t * 40) % 360
        end))

        local function setStatus(msg, col)
            statusLbl.Text = msg
            statusLbl.TextColor3 = col or THEME.Subtext
        end

        local function cleanupKeyUI()
            for _, c in ipairs(keyConns) do c:Disconnect() end
            table.clear(keyConns)
            if keyGui and keyGui.Parent then keyGui:Destroy() end
        end

        local function verifyKey()
            if checking or unlocked or closed then return end
            local entered = trimKey(keyBox.Text)
            if entered == "" then
                setStatus("Please paste your key first.", THEME.Amber)
                return
            end
            checking = true
            unlockBtn.Text = "Checking..."
            setStatus("Verifying key with GitHub...", THEME.Amber)

            task.spawn(function()
                local serverKey, err = fetchCurrentKey()
                if closed then return end
                if err then
                    setStatus(err, THEME.Red)
                    unlockBtn.Text = "Unlock"
                    checking = false
                    return
                end
                if entered == serverKey then
                    if hasFS then
                        pcall(function() writefile(KEY_SYSTEM.SaveFile, entered) end)
                    end
                    setStatus("Key valid! Loading Sun Piece Hub...", THEME.Green)
                    unlockBtn.Text = "Unlocked"
                    tweenProp(keyScale, { Scale = keyBaseScale * 0.88 }, SPRING_OUT)
                    task.delay(0.18, function()
                        if closed then return end
                        cleanupKeyUI()
                        unlocked = true
                    end)
                else
                    setStatus("Invalid key. Click 'Get Key' for today's key.", THEME.Red)
                    unlockBtn.Text = "Unlock"
                    checking = false
                end
            end)
        end

        bindTap(getKeyBtn, function()
            local link = trimKey(KEY_SYSTEM.GetKeyLink)
            if link == "" or link == "YOUR_LINKVERTISE_KEY_POST_LINK" then
                setStatus("GetKeyLink not configured in script yet.", THEME.Red)
                return
            end
            if copyToClipboard(link) then
                setStatus("Link copied! Open it in your browser to get the key.", THEME.Green)
            else
                keyBox.Text = link
                setStatus("Clipboard blocked. Copy the link from the box above.", THEME.Amber)
            end
        end)

        bindTap(unlockBtn, verifyKey)
        keyBox.FocusLost:Connect(function(enterPressed)
            if enterPressed then verifyKey() end
        end)

        bindTap(kCloseBtn, function()
            if closed or unlocked then return end
            closed = true
            tweenProp(keyScale, { Scale = keyBaseScale * 0.88 }, SPRING_OUT)
            task.delay(0.18, function() cleanupKeyUI() end)
        end)

        keyScale.Scale = keyBaseScale * 0.88
        tweenProp(keyScale, { Scale = keyBaseScale }, SPRING_IN)

        while not unlocked and not closed do
            task.wait(0.05)
        end
        if not unlocked then
            return
        end
    end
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
    if not hrp or not hum or hum.Health <= 0 then return nil end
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

local function getToolPos(tool)
    local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
    if handle and isNonZeroPos(handle.Position) then return handle.Position, handle end
    return nil, nil
end

local function getInstancePosition(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        if inst.PrimaryPart and isValidPos(inst.PrimaryPart.Position) then return inst.PrimaryPart.Position end
        local ok, cf = pcall(function() return inst:GetBoundingBox() end)
        if ok and cf and isNonZeroPos(cf.Position) then return cf.Position end
    end
    local part = inst:FindFirstChildWhichIsA("BasePart", true)
    return (part and isNonZeroPos(part.Position)) and part.Position or nil
end

-- ============================================================================
-- Friend Cache, Platform, ESP & Anti-AFK
-- ============================================================================

local function cacheFriendStatus(plr)
    if not plr or plr == LocalPlayer then return end
    task.spawn(function()
        local ok, isFriend = pcall(function() return LocalPlayer:IsFriendsWith(plr.UserId) end)
        if ok then State.friendCache[plr.UserId] = isFriend end
    end)
end
for _, plr in ipairs(Services.Players:GetPlayers()) do cacheFriendStatus(plr) end
table.insert(State.connections, Services.Players.PlayerAdded:Connect(cacheFriendStatus))
table.insert(State.connections, Services.Players.PlayerRemoving:Connect(function(plr)
    State.friendCache[plr.UserId] = nil
    State.skippedPlayers[plr.UserId] = nil
end))

local SAFE_ATTR_NAMES = { "SafeZone", "InSafeZone", "Protected", "Safe" }
local function hasSafeZoneFlag(plr, char)
    if CONFIG.SkipForceField and char:FindFirstChildOfClass("ForceField") then return true end
    for _, name in ipairs(SAFE_ATTR_NAMES) do
        if char:GetAttribute(name) == true or plr:GetAttribute(name) == true then return true end
        local v1 = char:FindFirstChild(name)
        if v1 and v1:IsA("BoolValue") and v1.Value == true then return true end
        local v2 = plr:FindFirstChild(name)
        if v2 and v2:IsA("BoolValue") and v2.Value == true then return true end
    end
    return false
end

local seaPlatform
do
    local old = Services.Workspace:FindFirstChild("EPHS_SeaPlatform")
    if old then old:Destroy() end
    seaPlatform = Instance.new("Part")
    seaPlatform.Name = "EPHS_SeaPlatform"
    seaPlatform.Size = Vector3.new(26, 2, 26)
    seaPlatform.Anchored = true
    seaPlatform.CanCollide = false
    seaPlatform.Transparency = 1
    seaPlatform.Material = Enum.Material.ForceField
    seaPlatform.Color = Color3.fromRGB(59, 130, 246)
    seaPlatform.CFrame = CFrame.new(0, -5000, 0)
    seaPlatform.Parent = Services.Workspace
end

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

local targetHighlight
do
    local old = Services.Workspace:FindFirstChild("EPHS_TargetHighlight")
    if old then old:Destroy() end
    targetHighlight = Instance.new("Highlight")
    targetHighlight.Name = "EPHS_TargetHighlight"
    targetHighlight.FillColor = Color3.fromRGB(239, 68, 68)
    targetHighlight.OutlineColor = Color3.fromRGB(251, 191, 36)
    targetHighlight.FillTransparency = 0.65
    targetHighlight.OutlineTransparency = 0
    targetHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    targetHighlight.Enabled = false
    targetHighlight.Parent = Services.Workspace
end

local function updateTargetHighlight(targetModel)
    if CONFIG.TargetESP and targetModel and targetModel.Parent then
        if targetHighlight.Adornee ~= targetModel then targetHighlight.Adornee = targetModel end
        targetHighlight.Enabled = true
    else
        targetHighlight.Enabled = false
        targetHighlight.Adornee = nil
    end
end

local espFolder = Instance.new("Folder")
espFolder.Name = "EPHS_ESP_Billboards"
mountGui(espFolder, espFolder.Name)
local espPool = {}

local function setBillboard(adornee, text, color)
    local entry = espPool[adornee]
    if not entry or not entry.bb or not entry.bb.Parent then
        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 180, 0, 26)
        bb.StudsOffset = Vector3.new(0, 3.5, 0)
        bb.Adornee = adornee
        bb.Parent = espFolder
        local lbl = Instance.new("TextLabel", bb)
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextStrokeTransparency = 0.25
        entry = { bb = bb, lbl = lbl }
        espPool[adornee] = entry
    end
    entry.lbl.Text = text
    entry.lbl.TextColor3 = color
    entry.bb.Enabled = true
end

local function pruneBillboards(activeSet)
    for adornee, entry in pairs(espPool) do
        if not activeSet[adornee] or not adornee.Parent then
            if entry.bb then entry.bb:Destroy() end
            espPool[adornee] = nil
        end
    end
end

local antiAfkEnabled = false
if type(getconnections) == "function" then
    local ok = pcall(function()
        for _, conn in ipairs(getconnections(LocalPlayer.Idled)) do
            if type(conn.Disable) == "function" then conn:Disable() end
        end
    end)
    if ok then antiAfkEnabled = true end
end
if not antiAfkEnabled and VirtualUser then
    antiAfkEnabled = true
    table.insert(State.connections, LocalPlayer.Idled:Connect(function()
        if not State.alive then return end
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end))
end

-- ============================================================================
-- Scanners, Combat & Movement Engine
-- ============================================================================

local function scanDroppedItems(ignoreFilters)
    local results = {}
    local _, myHRP = getCharacterParts()
    local myPos = myHRP and myHRP.Position or nil
    for _, child in ipairs(Services.Workspace:GetChildren()) do
        if child:IsA("Tool") then
            local itemFlag = child:FindFirstChild("Item")
            if itemFlag and itemFlag:IsA("BoolValue") and itemFlag.Value == true then
                local pos, handle = getToolPos(child)
                if pos and handle then
                    local valObj = child:FindFirstChild("ItemValue")
                    local val = (valObj and valObj:IsA("NumberValue")) and valObj.Value or 0
                    local isFruit = child:FindFirstChild("FruitNumber") ~= nil or string.find(string.lower(child.Name), "fruit", 1, true) ~= nil
                    if ignoreFilters or (val >= CONFIG.MinItemValue and (not CONFIG.FruitsOnly or isFruit)) then
                        table.insert(results, {
                            Tool = child, Handle = handle, Name = child.Name,
                            Value = val, IsFruit = isFruit, Pos = pos,
                            Dist = myPos and (pos - myPos).Magnitude or 0,
                        })
                    end
                end
            end
        end
    end
    table.sort(results, function(a, b)
        if a.Value ~= b.Value then return a.Value > b.Value end
        return a.Dist < b.Dist
    end)
    return results
end

local function isValidMob(model, expectedName)
    if not model or not model:IsA("Model") or Services.Players:GetPlayerFromCharacter(model) then return false end
    if expectedName and model.Name ~= expectedName then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum.MaxHealth <= 0 or hum.MaxHealth > 1e8 then return false end
    local hrp = getModelRootPart(model)
    if not hrp or not isValidPos(hrp.Position) then return false end
    return true, hrp, hum
end

local function findMobByDef(def)
    if not def or not def.name then return nil end
    if State.cachedTargetModel and State.cachedTargetModel.Parent and State.cachedTargetModel.Name == def.name then
        local ok, hrp, hum = isValidMob(State.cachedTargetModel, def.name)
        if ok then return State.cachedTargetModel, hrp, hum, def.label end
    end
    local container = (#def.path > 0) and resolveFolder(Services.Workspace, def.path) or Services.Workspace
    if not container then return nil end
    local _, myHRP = getCharacterParts()
    local myPos = myHRP and myHRP.Position or nil
    local bestM, bestH, bestHum, bestDist = nil, nil, nil, math.huge
    for _, child in ipairs(container:GetChildren()) do
        local ok, hrp, hum = isValidMob(child, def.name)
        if ok then
            local d = myPos and (hrp.Position - myPos).Magnitude or 0
            if d < bestDist then bestDist, bestM, bestH, bestHum = d, child, hrp, hum end
        end
    end
    if bestM then State.cachedTargetModel = bestM; return bestM, bestH, bestHum, def.label end
    return nil
end

local function findBossHuntTarget()
    for _, bossName in ipairs(BOSS_HUNT_ORDER) do
        for _, def in ipairs(TARGET_CATALOG) do
            if def.name == bossName then
                local m, hrp, hum, lbl = findMobByDef(def)
                if m then return m, hrp, hum, lbl, nil, def end
            end
        end
    end
    return nil
end

local function isValidPlayerTarget(plr, ignoreFilters)
    if not plr or plr == LocalPlayer then return false end
    if not ignoreFilters then
        if CONFIG.SkipFriends and State.friendCache[plr.UserId] == true then return false end
        if CONFIG.SkipSameTeam and LocalPlayer.Team ~= nil and plr.Team == LocalPlayer.Team then return false end
        if CONFIG.AutoSkipSafeZone then
            local skipUntil = State.skippedPlayers[plr.UserId]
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
        local plr = Services.Players:FindFirstChild(CONFIG.SelectedPlayerName)
        if plr then
            local ok, char, hrp, hum = isValidPlayerTarget(plr, true)
            if ok then return char, hrp, hum, plr.Name, plr end
        end
        return nil
    end
    local _, myHRP = getCharacterParts()
    local bestC, bestH, bestHum, bestN, bestP, bestDist = nil, nil, nil, nil, nil, math.huge
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        local ok, char, hrp, hum = isValidPlayerTarget(plr, false)
        if ok then
            local dist = myHRP and (hrp.Position - myHRP.Position).Magnitude or 0
            if dist < bestDist then bestDist, bestC, bestH, bestHum, bestN, bestP = dist, char, hrp, hum, plr.Name, plr end
        end
    end
    return bestC, bestH, bestHum, bestN, bestP
end

local function findSelectedTarget()
    local def = TARGET_BY_ID[CONFIG.CurrentTargetId] or TARGET_CATALOG[1]
    if def.isBossHunt then return findBossHuntTarget()
    elseif def.isPlayer then
        local c, h, hum, n, p = findPlayerTarget()
        return c, h, hum, n, p, def
    else
        local m, h, hum, lbl = findMobByDef(def)
        return m, h, hum, lbl, nil, def
    end
end

local function findSkillFolderForTool(toolName)
    if not toolName then return nil end
    if toolName == State.cachedSkillToolName and State.cachedSkillFolder and State.cachedSkillFolder.Parent then
        return State.cachedSkillFolder
    end
    State.cachedSkillToolName, State.cachedSkillFolder = toolName, nil
    for _, folderName in ipairs(CONFIG.SkillFolders) do
        local cat = Services.ReplicatedStorage:FindFirstChild(folderName)
        if cat then
            local tf = cat:FindFirstChild(toolName)
            if tf then State.cachedSkillFolder = tf; return tf end
        end
    end
    return nil
end

local function sendLeftClick()
    if type(mouse1click) == "function" then
        if pcall(mouse1click) then return end
    end
    if VirtualInputManager and not State.vimBroken then
        local cam = Services.Workspace.CurrentCamera
        local x = cam and math.floor(cam.ViewportSize.X * 0.5) or 200
        local y = cam and math.floor(cam.ViewportSize.Y * 0.5) or 200
        local ok = pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)
        if not ok then State.vimBroken = true end
    end
end

local function getPredictedPosition(targetHRP, isPlayer)
    local pos = targetHRP.Position
    if not isPlayer then return pos end
    local vel = targetHRP.AssemblyLinearVelocity
    if typeof(vel) == "Vector3" and vel.Magnitude > 1 then
        local lead = vel * CONFIG.PlayerLeadTime
        if lead.Magnitude > CONFIG.PlayerMaxLead then lead = lead.Unit * CONFIG.PlayerMaxLead end
        local predicted = pos + lead
        if isValidPos(predicted) then return predicted end
    end
    return pos
end

local function computePlayerFarmPos(targetHRP, predictedPos)
    local mode = CONFIG.PlayerPosMode
    if mode == "Above" then return predictedPos + Vector3.new(0, 7.5, 0)
    elseif mode == "Under" then return predictedPos + Vector3.new(0, -6.5, 0)
    elseif mode == "Orbit" then
        local angle = os.clock() * CONFIG.PlayerOrbitSpeed
        return predictedPos + Vector3.new(math.cos(angle) * CONFIG.PlayerOrbitRadius, 2.5, math.sin(angle) * CONFIG.PlayerOrbitRadius)
    end
    local backDir = -targetHRP.CFrame.LookVector
    local flatBack = Vector3.new(backDir.X, 0, backDir.Z)
    flatBack = (flatBack.Magnitude > 0.01) and flatBack.Unit or Vector3.new(0, 0, 1)
    return predictedPos + flatBack * 4.5 + Vector3.new(0, 2.0, 0)
end

local function fireSkillRemote(remote, targetHRP, isPlayer)
    pcall(function()
        if CONFIG.SkillArgMode == "cframe" and targetHRP then
            remote:FireServer(CFrame.new(getPredictedPosition(targetHRP, isPlayer)))
        elseif CONFIG.SkillArgMode == "position" and targetHRP then
            remote:FireServer(getPredictedPosition(targetHRP, isPlayer))
        else
            remote:FireServer()
        end
    end)
end

local function restoreNoclip()
    if not State.noclipActive then return end
    State.noclipActive = false
    for part, wasCollidable in pairs(State.origCollide) do
        if part and part.Parent then pcall(function() part.CanCollide = wasCollidable end) end
    end
    table.clear(State.origCollide)
end

table.insert(State.connections, Services.RunService.Stepped:Connect(function()
    if not State.alive then return end
    if (State.farming or CONFIG.AutoCollectItems) and CONFIG.Noclip then
        local char = LocalPlayer.Character
        if char then
            State.noclipActive = true
            for _, inst in ipairs(char:GetDescendants()) do
                if inst:IsA("BasePart") then
                    if State.origCollide[inst] == nil then State.origCollide[inst] = inst.CanCollide end
                    if inst.CanCollide then inst.CanCollide = false end
                end
            end
        end
    elseif State.noclipActive then
        restoreNoclip()
    end
end))

table.insert(State.connections, LocalPlayer.CharacterAdded:Connect(function()
    State.retreating, State.inAttackRange, State.noclipActive = false, false, false
    table.clear(State.origCollide)
    State.cachedSkillToolName, State.cachedSkillFolder = nil, nil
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
        myHRP.CFrame = (CONFIG.FaceBoss and lookAtPos and (lookAtPos - destPos).Magnitude > 0.25)
            and CFrame.lookAt(destPos, lookAtPos) or CFrame.new(destPos)
        return true
    end
    local nextPos = myHRP.Position + delta.Unit * maxStep
    myHRP.CFrame = (CONFIG.FaceBoss and lookAtPos and (lookAtPos - nextPos).Magnitude > 0.25)
        and CFrame.lookAt(nextPos, lookAtPos) or CFrame.new(nextPos)
    return false
end

local function getActiveTool(char, hum)
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then
        if equipped.Name ~= State.lastToolName then
            State.lastToolName = equipped.Name
            table.clear(State.lastSkillTimes)
        end
        return equipped
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not bp then return nil end
    if State.lastToolName then
        local t = bp:FindFirstChild(State.lastToolName)
        if t and t:IsA("Tool") then hum:EquipTool(t); return t end
    end
    if State.farming then
        local first = bp:FindFirstChildOfClass("Tool")
        if first then State.lastToolName = first.Name; hum:EquipTool(first); return first end
    end
    return nil
end

-- ============================================================================
-- Living UI (Animated Gradients, Spring Open/Close, Hover Lift, Themes, Avatar)
-- ============================================================================

local UI = {
    switchSyncers = {},
    tabButtons = {},
    tabPages = {},
    targetButtons = {},
    accentGradients = {},
    accentBgs = {},
    activeTab = "Farm",
}

local function applyTheme(themeName)
    local t = ACCENT_THEMES[themeName]
    if not t then return end
    CONFIG.Theme = themeName
    THEME.Accent = t.primary
    THEME.Accent2 = t.secondary
    for _, g in ipairs(UI.accentGradients) do
        if g and g.Parent then g.Color = ColorSequence.new(t.primary, t.secondary) end
    end
    for _, obj in ipairs(UI.accentBgs) do
        if obj and obj.Parent then tweenProp(obj, { BackgroundColor3 = t.primary }) end
    end
    if UI.floatStroke and not State.farming then UI.floatStroke.Color = t.primary end
    if UI.syncTargetUI then UI.syncTargetUI() end
    for _, fn in ipairs(UI.switchSyncers) do fn(false) end
    saveConfig()
end

local function addHoverFeel(btn, getBaseColor, stroke)
    if IS_MOBILE then return end
    btn.MouseEnter:Connect(function()
        local base = getBaseColor()
        local lighter = Color3.new(math.min(base.R + 0.05, 1), math.min(base.G + 0.05, 1), math.min(base.B + 0.06, 1))
        tweenProp(btn, { BackgroundColor3 = lighter })
        if stroke then tweenProp(stroke, { Transparency = 0.1 }) end
    end)
    btn.MouseLeave:Connect(function()
        tweenProp(btn, { BackgroundColor3 = getBaseColor() })
        if stroke then tweenProp(stroke, { Transparency = 0.35 }) end
    end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "EPHS_SunPieceHub_v5"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mountGui(gui, gui.Name)

-- Animated Toast Stack (with shrinking progress bar)
local toastHost = Instance.new("Frame", gui)
toastHost.Size = UDim2.new(0, 250, 0, 220)
toastHost.Position = UDim2.new(1, -264, 1, -234)
toastHost.BackgroundTransparency = 1
local toastLayout = Instance.new("UIListLayout", toastHost)
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
toastLayout.Padding = UDim.new(0, 7)

local function notify(msg, accentColor)
    task.spawn(function()
        local col = accentColor or THEME.Accent
        local wrap = Instance.new("Frame", toastHost)
        wrap.Size = UDim2.new(1, 0, 0, 36)
        wrap.BackgroundTransparency = 1
        wrap.ClipsDescendants = true

        local toast = Instance.new("Frame", wrap)
        toast.Size = UDim2.new(1, 0, 1, 0)
        toast.Position = UDim2.new(1, 20, 0, 0)
        toast.BackgroundColor3 = THEME.Sidebar
        toast.BackgroundTransparency = 0.06
        addCorner(toast, 8)
        addStroke(toast, col, 1, 0.25)

        local bar = Instance.new("Frame", toast)
        bar.Size = UDim2.new(0, 3, 1, -12)
        bar.Position = UDim2.new(0, 6, 0, 6)
        bar.BackgroundColor3 = col
        addCorner(bar, 2)

        local lbl = Instance.new("TextLabel", toast)
        lbl.Size = UDim2.new(1, -20, 1, -4)
        lbl.Position = UDim2.new(0, 15, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = THEME.Text
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Text = msg

        local prog = Instance.new("Frame", toast)
        prog.Size = UDim2.new(1, -12, 0, 2)
        prog.Position = UDim2.new(0, 6, 1, -2)
        prog.BackgroundColor3 = col
        prog.BorderSizePixel = 0
        addCorner(prog, 1)

        tweenProp(toast, { Position = UDim2.new(0, 0, 0, 0) }, SLIDE_TWEEN)
        tweenProp(prog, { Size = UDim2.new(0, 0, 0, 2) }, TweenInfo.new(2.3, Enum.EasingStyle.Linear))
        task.wait(2.3)
        if wrap and wrap.Parent then
            tweenProp(toast, { Position = UDim2.new(1, 20, 0, 0), BackgroundTransparency = 1 }, FAST_TWEEN)
            task.wait(0.2)
            wrap:Destroy()
        end
    end)
end

-- Main Translucent Acrylic Window
local BASE_W, BASE_H = 580, 380
local mainFrame = Instance.new("Frame", gui)
mainFrame.Size = UDim2.new(0, BASE_W, 0, BASE_H)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.BackgroundColor3 = THEME.Bg
mainFrame.BackgroundTransparency = 0.05
mainFrame.ClipsDescendants = true
mainFrame.Active = true
addCorner(mainFrame, 13)

-- Animated Ambient Border Stroke
local mainStroke = addStroke(mainFrame, Color3.fromRGB(255, 255, 255), 1.4, 0.25)
local borderGrad = addGradient(mainStroke, THEME.Accent, THEME.Accent2, 0)
table.insert(UI.accentGradients, borderGrad)

local uiScale = Instance.new("UIScale", mainFrame)
local function updateResponsiveScale()
    local cam = Services.Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    State.baseScale = math.clamp(math.min((vp.X - 24) / BASE_W, (vp.Y - 36) / BASE_H), 0.62, 1.0)
    if State.windowOpen then uiScale.Scale = State.baseScale end
end
updateResponsiveScale()
if Services.Workspace.CurrentCamera then
    table.insert(State.connections, Services.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
end

local function setWindowVisible(open)
    State.windowOpen = open
    if open then
        mainFrame.Visible = true
        uiScale.Scale = State.baseScale * 0.88
        tweenProp(uiScale, { Scale = State.baseScale }, SPRING_IN)
    else
        tweenProp(uiScale, { Scale = State.baseScale * 0.88 }, SPRING_OUT)
        task.delay(0.18, function()
            if not State.windowOpen and mainFrame then mainFrame.Visible = false end
        end)
    end
end

-- Floating Draggable Toggle Pill (with live pulsing aura)
local floatBtn = Instance.new("Frame", gui)
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 14, 0.42, 0)
floatBtn.BackgroundColor3 = THEME.Sidebar
floatBtn.BackgroundTransparency = 0.06
floatBtn.Active = true
addCorner(floatBtn, 23)
UI.floatStroke = addStroke(floatBtn, THEME.Accent, 2, 0.1)

local floatLbl = Instance.new("TextLabel", floatBtn)
floatLbl.Size = UDim2.new(1, 0, 1, 0)
floatLbl.BackgroundTransparency = 1
floatLbl.Text = "SP"
floatLbl.TextColor3 = THEME.Text
floatLbl.Font = Enum.Font.GothamBlack
floatLbl.TextSize = 15

makeDraggable(floatBtn, floatBtn, function()
    setWindowVisible(not State.windowOpen)
end)

-- ============================================================================
-- Left Sidebar (Brand, Sliding Nav, Profile Card, Live Status + Start Button)
-- ============================================================================

local SIDEBAR_W = 154
local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, SIDEBAR_W, 1, 0)
sidebar.BackgroundColor3 = THEME.Sidebar
sidebar.BackgroundTransparency = 0
sidebar.BorderSizePixel = 0
addCorner(sidebar, 13)
makeDraggable(mainFrame, sidebar)

local sidebarMask = Instance.new("Frame", sidebar)
sidebarMask.Size = UDim2.new(0, 13, 1, 0)
sidebarMask.Position = UDim2.new(1, -13, 0, 0)
sidebarMask.BackgroundColor3 = THEME.Sidebar
sidebarMask.BackgroundTransparency = 0
sidebarMask.BorderSizePixel = 0
sidebarMask.ZIndex = 0

local sideDivider = Instance.new("Frame", sidebar)
sideDivider.Size = UDim2.new(0, 1, 1, 0)
sideDivider.Position = UDim2.new(1, -1, 0, 0)
sideDivider.BackgroundColor3 = THEME.Border
sideDivider.BorderSizePixel = 0
sideDivider.ZIndex = 2

-- Brand Header
local brandWrap = Instance.new("Frame", sidebar)
brandWrap.Size = UDim2.new(1, -16, 0, 38)
brandWrap.Position = UDim2.new(0, 8, 0, 10)
brandWrap.BackgroundTransparency = 1

local logoBadge = Instance.new("Frame", brandWrap)
logoBadge.Size = UDim2.new(0, 30, 0, 30)
logoBadge.Position = UDim2.new(0, 0, 0.5, -15)
logoBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
addCorner(logoBadge, 9)
local logoGrad = addGradient(logoBadge, THEME.Accent, THEME.Accent2, 45)
table.insert(UI.accentGradients, logoGrad)

local logoTxt = Instance.new("TextLabel", logoBadge)
logoTxt.Size = UDim2.new(1, 0, 1, 0)
logoTxt.BackgroundTransparency = 1
logoTxt.Text = "SP"
logoTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
logoTxt.Font = Enum.Font.GothamBlack
logoTxt.TextSize = 13

local brandTitle = Instance.new("TextLabel", brandWrap)
brandTitle.Size = UDim2.new(1, -36, 0, 16)
brandTitle.Position = UDim2.new(0, 36, 0, 4)
brandTitle.BackgroundTransparency = 1
brandTitle.Text = "Sun Piece"
brandTitle.TextColor3 = THEME.Text
brandTitle.Font = Enum.Font.GothamBold
brandTitle.TextSize = 13
brandTitle.TextXAlignment = Enum.TextXAlignment.Left

local brandSub = Instance.new("TextLabel", brandWrap)
brandSub.Size = UDim2.new(1, -36, 0, 13)
brandSub.Position = UDim2.new(0, 36, 0, 19)
brandSub.BackgroundTransparency = 1
brandSub.Text = "v5.0  •  " .. (IS_MOBILE and "Mobile" or "PC")
brandSub.TextColor3 = THEME.Subtext
brandSub.Font = Enum.Font.Gotham
brandSub.TextSize = 10
brandSub.TextXAlignment = Enum.TextXAlignment.Left

-- Nav Container with Smooth Sliding Active Pill
local navArea = Instance.new("Frame", sidebar)
navArea.Size = UDim2.new(1, -16, 0, 174)
navArea.Position = UDim2.new(0, 8, 0, 54)
navArea.BackgroundTransparency = 1

local navIndicator = Instance.new("Frame", navArea)
navIndicator.Size = UDim2.new(0, 3, 0, 18)
navIndicator.Position = UDim2.new(0, 2, 0, 6)
navIndicator.BackgroundColor3 = THEME.Accent
navIndicator.ZIndex = 3
addCorner(navIndicator, 2)
table.insert(UI.accentBgs, navIndicator)

local navList = Instance.new("Frame", navArea)
navList.Size = UDim2.new(1, 0, 1, 0)
navList.BackgroundTransparency = 1
local navLayout = Instance.new("UIListLayout", navList)
navLayout.Padding = UDim.new(0, 4)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Player Mini Profile + Live Status Card
local sideStatusCard = Instance.new("Frame", sidebar)
sideStatusCard.Size = UDim2.new(1, -16, 0, 138)
sideStatusCard.Position = UDim2.new(0, 8, 1, -146)
sideStatusCard.BackgroundColor3 = THEME.Card
sideStatusCard.BackgroundTransparency = 0.08
addCorner(sideStatusCard, 9)
addStroke(sideStatusCard, THEME.Border, 1, 0.25)

local avatarImg = Instance.new("ImageLabel", sideStatusCard)
avatarImg.Size = UDim2.new(0, 24, 0, 24)
avatarImg.Position = UDim2.new(0, 7, 0, 7)
avatarImg.BackgroundColor3 = THEME.Elevated
avatarImg.Image = ""
addCorner(avatarImg, 12)
addStroke(avatarImg, THEME.Border, 1)

task.spawn(function()
    local ok, thumb = pcall(function()
        return Services.Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
    end)
    if ok and thumb and avatarImg and avatarImg.Parent then avatarImg.Image = thumb end
end)

UI.statusDot = Instance.new("Frame", sideStatusCard)
UI.statusDot.Size = UDim2.new(0, 7, 0, 7)
UI.statusDot.Position = UDim2.new(1, -14, 0, 10)
UI.statusDot.BackgroundColor3 = THEME.Subtext
addCorner(UI.statusDot, 4)

local userLbl = Instance.new("TextLabel", sideStatusCard)
userLbl.Size = UDim2.new(1, -52, 0, 13)
userLbl.Position = UDim2.new(0, 36, 0, 6)
userLbl.BackgroundTransparency = 1
userLbl.Text = LocalPlayer.DisplayName
userLbl.TextColor3 = THEME.Text
userLbl.Font = Enum.Font.GothamBold
userLbl.TextSize = 10
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.TextTruncate = Enum.TextTruncate.AtEnd

UI.toolLabel = Instance.new("TextLabel", sideStatusCard)
UI.toolLabel.Size = UDim2.new(1, -44, 0, 12)
UI.toolLabel.Position = UDim2.new(0, 36, 0, 19)
UI.toolLabel.BackgroundTransparency = 1
UI.toolLabel.TextColor3 = Color3.fromRGB(125, 211, 252)
UI.toolLabel.TextSize = 9
UI.toolLabel.Font = Enum.Font.GothamMedium
UI.toolLabel.TextXAlignment = Enum.TextXAlignment.Left
UI.toolLabel.TextTruncate = Enum.TextTruncate.AtEnd
UI.toolLabel.Text = "Tool: --"

UI.targetBadge = Instance.new("TextLabel", sideStatusCard)
UI.targetBadge.Size = UDim2.new(1, -14, 0, 14)
UI.targetBadge.Position = UDim2.new(0, 7, 0, 37)
UI.targetBadge.BackgroundTransparency = 1
UI.targetBadge.TextColor3 = THEME.Amber
UI.targetBadge.TextSize = 10
UI.targetBadge.Font = Enum.Font.GothamBold
UI.targetBadge.TextXAlignment = Enum.TextXAlignment.Left
UI.targetBadge.TextTruncate = Enum.TextTruncate.AtEnd
UI.targetBadge.Text = "AUTO BOSS HUNT"

UI.statusLabel = Instance.new("TextLabel", sideStatusCard)
UI.statusLabel.Size = UDim2.new(1, -14, 0, 26)
UI.statusLabel.Position = UDim2.new(0, 7, 0, 52)
UI.statusLabel.BackgroundTransparency = 1
UI.statusLabel.TextColor3 = THEME.Subtext
UI.statusLabel.TextSize = 10
UI.statusLabel.Font = Enum.Font.Gotham
UI.statusLabel.TextXAlignment = Enum.TextXAlignment.Left
UI.statusLabel.TextYAlignment = Enum.TextYAlignment.Top
UI.statusLabel.TextWrapped = true
UI.statusLabel.Text = "Idle"

local hpBg = Instance.new("Frame", sideStatusCard)
hpBg.Size = UDim2.new(1, -14, 0, 5)
hpBg.Position = UDim2.new(0, 7, 0, 84)
hpBg.BackgroundColor3 = THEME.Bg
addCorner(hpBg, 3)

UI.hpFill = Instance.new("Frame", hpBg)
UI.hpFill.Size = UDim2.new(0, 0, 1, 0)
UI.hpFill.BackgroundColor3 = THEME.Green
addCorner(UI.hpFill, 3)

UI.toggleBtn = Instance.new("TextButton", sideStatusCard)
UI.toggleBtn.Size = UDim2.new(1, -14, 0, 34)
UI.toggleBtn.Position = UDim2.new(0, 7, 1, -41)
UI.toggleBtn.BackgroundColor3 = THEME.Green
UI.toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
UI.toggleBtn.TextSize = 11
UI.toggleBtn.Font = Enum.Font.GothamBold
UI.toggleBtn.Text = IS_MOBILE and "START FARM" or "START FARM [G]"
addCorner(UI.toggleBtn, 7)

-- ============================================================================
-- Right Content Area (Topbar + Pages)
-- ============================================================================

local rightArea = Instance.new("Frame", mainFrame)
rightArea.Size = UDim2.new(1, -SIDEBAR_W, 1, 0)
rightArea.Position = UDim2.new(0, SIDEBAR_W, 0, 0)
rightArea.BackgroundTransparency = 1

local topBar = Instance.new("Frame", rightArea)
topBar.Size = UDim2.new(1, 0, 0, 44)
topBar.BackgroundTransparency = 1
makeDraggable(mainFrame, topBar)

local topDivider = Instance.new("Frame", topBar)
topDivider.Size = UDim2.new(1, 0, 0, 1)
topDivider.Position = UDim2.new(0, 0, 1, -1)
topDivider.BackgroundColor3 = THEME.Border
topDivider.BorderSizePixel = 0

UI.pageTitle = Instance.new("TextLabel", topBar)
UI.pageTitle.Size = UDim2.new(0, 96, 1, 0)
UI.pageTitle.Position = UDim2.new(0, 14, 0, 0)
UI.pageTitle.BackgroundTransparency = 1
UI.pageTitle.Text = "Farm"
UI.pageTitle.TextColor3 = THEME.Text
UI.pageTitle.Font = Enum.Font.GothamBold
UI.pageTitle.TextSize = 14
UI.pageTitle.TextXAlignment = Enum.TextXAlignment.Left

UI.statsBar = Instance.new("TextLabel", topBar)
UI.statsBar.Size = UDim2.new(1, -182, 0, 24)
UI.statsBar.Position = UDim2.new(0, 108, 0.5, -12)
UI.statsBar.BackgroundColor3 = THEME.Card
UI.statsBar.BackgroundTransparency = 0.1
UI.statsBar.TextColor3 = THEME.Subtext
UI.statsBar.TextSize = 10
UI.statsBar.Font = Enum.Font.GothamBold
UI.statsBar.Text = "Lv: -- | Beli: -- | 60 FPS"
addCorner(UI.statsBar, 7)
addStroke(UI.statsBar, THEME.Border, 1, 0.4)

local hideBtn = Instance.new("TextButton", topBar)
hideBtn.Size = UDim2.new(0, 26, 0, 26)
hideBtn.Position = UDim2.new(1, -64, 0.5, -13)
hideBtn.BackgroundColor3 = THEME.Card
hideBtn.TextColor3 = THEME.Text
hideBtn.TextSize = 14
hideBtn.Font = Enum.Font.GothamBold
hideBtn.Text = "-"
addCorner(hideBtn, 7)
addHoverFeel(hideBtn, function() return THEME.Card end)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(165, 45, 55)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "X"
addCorner(closeBtn, 7)

local pagesHost = Instance.new("Frame", rightArea)
pagesHost.Size = UDim2.new(1, -16, 1, -56)
pagesHost.Position = UDim2.new(0, 8, 0, 50)
pagesHost.BackgroundTransparency = 1
pagesHost.ClipsDescendants = true

-- Component Builders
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
    pad.PaddingRight, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
    return sf
end

local function makeCard(parent, titleText, order)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = THEME.Card
    card.BackgroundTransparency = 0.08
    card.LayoutOrder = order or 0
    addCorner(card, 10)
    addStroke(card, THEME.Border, 1, 0.3)
    local pad = Instance.new("UIPadding", card)
    pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 9), UDim.new(0, 10)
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

local function addSearchBox(parent, placeholder, onChanged, order)
    local box = Instance.new("TextBox", parent)
    box.Size = UDim2.new(1, 0, 0, 29)
    box.BackgroundColor3 = THEME.Bg
    box.BackgroundTransparency = 0.1
    box.TextColor3 = THEME.Text
    box.PlaceholderColor3 = THEME.Subtext
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextSize = 11
    box.Font = Enum.Font.Gotham
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.LayoutOrder = order or 1
    addCorner(box, 7)
    local st = addStroke(box, THEME.Border, 1, 0.3)
    local pad = Instance.new("UIPadding", box)
    pad.PaddingLeft = UDim.new(0, 9)
    box.Focused:Connect(function() tweenProp(st, { Color = THEME.Accent, Transparency = 0 }) end)
    box.FocusLost:Connect(function() tweenProp(st, { Color = THEME.Border, Transparency = 0.3 }) end)
    box:GetPropertyChangedSignal("Text"):Connect(function() onChanged(box.Text) end)
    return box
end

local function addToggle(parent, labelText, getVal, onToggle, order)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, 0, 0, 26)
    row.BackgroundTransparency = 1
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = order or 1
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -46, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = THEME.Text
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = labelText
    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(0, 36, 0, 18)
    track.Position = UDim2.new(1, -36, 0.5, -9)
    track.BackgroundColor3 = THEME.ToggleOff
    addCorner(track, 9)
    local knob = Instance.new("Frame", track)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    addCorner(knob, 7)

    local function sync(instant)
        local on = getVal()
        local c = on and THEME.Green or THEME.ToggleOff
        local p = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        if instant then track.BackgroundColor3 = c; knob.Position = p
        else tweenProp(track, { BackgroundColor3 = c }); tweenProp(knob, { Position = p }) end
    end
    sync(true)
    table.insert(UI.switchSyncers, sync)
    bindTap(row, function() onToggle(); for _, fn in ipairs(UI.switchSyncers) do fn(false) end end)
    return row
end

local function addSegmented(parent, labelText, options, getVal, onSelect, order)
    local wrap = Instance.new("Frame", parent)
    wrap.Size = UDim2.new(1, 0, 0, labelText and 46 or 26)
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = order or 1
    if labelText then
        local lbl = Instance.new("TextLabel", wrap)
        lbl.Size = UDim2.new(1, 0, 0, 14)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = THEME.Text
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = labelText
    end
    local bar = Instance.new("Frame", wrap)
    bar.Size = UDim2.new(1, 0, 0, 26)
    bar.Position = UDim2.new(0, 0, 0, labelText and 18 or 0)
    bar.BackgroundColor3 = THEME.Bg
    addCorner(bar, 7)
    addStroke(bar, THEME.Border, 1, 0.35)
    local pad = Instance.new("UIPadding", bar)
    pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 2), UDim.new(0, 2), UDim.new(0, 2), UDim.new(0, 2)
    local grid = Instance.new("UIGridLayout", bar)
    grid.CellSize = UDim2.new(1 / #options, -2, 1, 0)
    grid.CellPadding = UDim2.new(0, 2, 0, 0)
    grid.SortOrder = Enum.SortOrder.LayoutOrder

    local buttons = {}
    for i, opt in ipairs(options) do
        local b = Instance.new("TextButton", bar)
        b.TextSize = 10
        b.Font = Enum.Font.GothamBold
        b.Text = opt.label
        b.LayoutOrder = i
        b.AutoButtonColor = false
        addCorner(b, 5)
        buttons[opt.value] = b
        bindTap(b, function() onSelect(opt.value); for _, fn in ipairs(UI.switchSyncers) do fn(false) end end)
    end
    local function sync()
        local cur = getVal()
        for val, b in pairs(buttons) do
            local act = (val == cur)
            tweenProp(b, { BackgroundColor3 = act and THEME.Accent or THEME.Bg })
            b.TextColor3 = act and Color3.fromRGB(255, 255, 255) or THEME.Subtext
        end
    end
    sync()
    table.insert(UI.switchSyncers, sync)
    return wrap
end

-- Navigation Tabs
local TAB_DEFS = {
    { id = "Farm",      label = "Farm" },
    { id = "Items",     label = "Items" },
    { id = "Teleports", label = "Teleports" },
    { id = "Players",   label = "Players" },
    { id = "Settings",  label = "Settings" },
}
for _, td in ipairs(TAB_DEFS) do UI.tabPages[td.id] = makePage() end

local rebuildItemsList, rebuildTpList, rebuildPlayersList, setFarmingState

local function selectTab(tabId)
    UI.activeTab = tabId
    UI.pageTitle.Text = tabId
    for id, page in pairs(UI.tabPages) do
        if id == tabId then
            page.Visible = true
            page.Position = UDim2.new(0, 12, 0, 0)
            tweenProp(page, { Position = UDim2.new(0, 0, 0, 0) }, SLIDE_TWEEN)
        else
            page.Visible = false
        end
    end
    for idx, td in ipairs(TAB_DEFS) do
        local btn = UI.tabButtons[td.id]
        local act = (td.id == tabId)
        tweenProp(btn, { BackgroundColor3 = act and THEME.Card or THEME.Sidebar })
        btn.TextColor3 = act and THEME.Text or THEME.Subtext
        if act then
            tweenProp(navIndicator, { Position = UDim2.new(0, 2, 0, (idx - 1) * 35 + 6) }, SLIDE_TWEEN)
        end
    end
    if tabId == "Items" and rebuildItemsList then rebuildItemsList()
    elseif tabId == "Teleports" and rebuildTpList then rebuildTpList()
    elseif tabId == "Players" and rebuildPlayersList then rebuildPlayersList() end
end

for idx, td in ipairs(TAB_DEFS) do
    local btn = Instance.new("TextButton", navList)
    btn.Size = UDim2.new(1, 0, 0, 31)
    btn.BackgroundColor3 = THEME.Sidebar
    btn.TextColor3 = THEME.Subtext
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Text = "    " .. td.label
    btn.LayoutOrder = idx
    btn.AutoButtonColor = false
    addCorner(btn, 7)
    UI.tabButtons[td.id] = btn
    addHoverFeel(btn, function() return (UI.activeTab == td.id) and THEME.Card or THEME.Sidebar end)
    bindTap(btn, function() selectTab(td.id) end)
end

-- ============================================================================
-- PAGE 1: FARM
-- ============================================================================
do
    local page = UI.tabPages.Farm
    local skillsCard = makeCard(page, "Active Skills (Fruit / Sword / Fight / Gun / Bloodline)", 1)
    local skillRow = Instance.new("Frame", skillsCard)
    skillRow.Size = UDim2.new(1, 0, 0, 30)
    skillRow.BackgroundTransparency = 1
    local sg = Instance.new("UIGridLayout", skillRow)
    sg.CellSize = UDim2.new(0.2, -4, 1, 0)
    sg.CellPadding = UDim2.new(0, 5, 0, 0)

    for i, keyName in ipairs(CONFIG.SkillOrder) do
        local sBtn = Instance.new("TextButton", skillRow)
        sBtn.TextSize = 12
        sBtn.Font = Enum.Font.GothamBold
        sBtn.Text = keyName
        sBtn.LayoutOrder = i
        sBtn.AutoButtonColor = false
        addCorner(sBtn, 7)
        local function syncSkill()
            local on = CONFIG.EnabledSkills[keyName]
            tweenProp(sBtn, { BackgroundColor3 = on and THEME.Green or THEME.Elevated })
            sBtn.TextColor3 = on and Color3.fromRGB(255, 255, 255) or THEME.Subtext
        end
        syncSkill()
        bindTap(sBtn, function() CONFIG.EnabledSkills[keyName] = not CONFIG.EnabledSkills[keyName]; syncSkill(); saveConfig() end)
    end

    local targetCard = makeCard(page, "Target Selector (40+ Mobs & Bosses)", 2)
    local targetGridWrap = Instance.new("Frame", targetCard)
    targetGridWrap.Size = UDim2.new(1, 0, 0, 0)
    targetGridWrap.AutomaticSize = Enum.AutomaticSize.Y
    targetGridWrap.BackgroundTransparency = 1
    targetGridWrap.LayoutOrder = 2

    local tg = Instance.new("UIGridLayout", targetGridWrap)
    tg.CellSize = UDim2.new(0.5, -3, 0, 28)
    tg.CellPadding = UDim2.new(0, 6, 0, 5)
    tg.SortOrder = Enum.SortOrder.LayoutOrder

    local function syncTargetUI()
        local def = TARGET_BY_ID[CONFIG.CurrentTargetId] or TARGET_CATALOG[1]
        for id, btn in pairs(UI.targetButtons) do
            local isSel = (id == CONFIG.CurrentTargetId)
            tweenProp(btn, { BackgroundColor3 = isSel and THEME.Accent or THEME.Elevated })
            btn.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or THEME.Subtext
        end
        UI.targetBadge.Text = string.upper(def.label)
    end
    UI.syncTargetUI = syncTargetUI

    for idx, def in ipairs(TARGET_CATALOG) do
        local b = Instance.new("TextButton", targetGridWrap)
        b.TextSize = 11
        b.Font = Enum.Font.GothamBold
        b.Text = def.label
        b.TextTruncate = Enum.TextTruncate.AtEnd
        b.LayoutOrder = idx
        b.AutoButtonColor = false
        addCorner(b, 6)
        UI.targetButtons[def.id] = b
        addHoverFeel(b, function() return (CONFIG.CurrentTargetId == def.id) and THEME.Accent or THEME.Elevated end)
        bindTap(b, function()
            CONFIG.CurrentTargetId = def.id
            State.cachedTargetModel = nil
            State.retreating, State.inAttackRange = false, false
            hidePlatform()
            syncTargetUI()
            saveConfig()
            notify("Target: " .. def.label, THEME.Accent)
        end)
    end

    addSearchBox(targetCard, "Search mobs or bosses...", function(query)
        local q = string.lower(query)
        for _, def in ipairs(TARGET_CATALOG) do
            local b = UI.targetButtons[def.id]
            if b then b.Visible = (q == "" or string.find(string.lower(def.label), q, 1, true) ~= nil) end
        end
    end, 1)

    syncTargetUI()
end

-- ============================================================================
-- PAGE 2: ITEMS
-- ============================================================================
do
    local page = UI.tabPages.Items
    local cfgCard = makeCard(page, "Fruit & Item Sniper", 1)
    addToggle(cfgCard, "Auto-Collect Dropped Items", function() return CONFIG.AutoCollectItems end, function()
        CONFIG.AutoCollectItems = not CONFIG.AutoCollectItems; saveConfig()
        notify("Auto-Collect: " .. (CONFIG.AutoCollectItems and "ON" or "OFF"), THEME.Amber)
    end, 1)
    addToggle(cfgCard, "Fruits Only (Skip Bones / Metal)", function() return CONFIG.FruitsOnly end, function()
        CONFIG.FruitsOnly = not CONFIG.FruitsOnly; saveConfig(); if rebuildItemsList then rebuildItemsList() end
    end, 2)
    addSegmented(cfgCard, "Minimum Item Value", {
        { label = "All", value = 0 }, { label = "100K", value = 100000 },
        { label = "500K", value = 500000 }, { label = "1M+", value = 1000000 },
    }, function() return CONFIG.MinItemValue end, function(v)
        CONFIG.MinItemValue = v; saveConfig(); if rebuildItemsList then rebuildItemsList() end
    end, 3)

    local listCard = makeCard(page, "Dropped Items in Server", 2)
    local refreshBtn = Instance.new("TextButton", listCard)
    refreshBtn.Size = UDim2.new(1, 0, 0, 27)
    refreshBtn.BackgroundColor3 = THEME.Accent
    refreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    refreshBtn.TextSize = 11
    refreshBtn.Font = Enum.Font.GothamBold
    refreshBtn.Text = "Refresh Dropped Items"
    refreshBtn.LayoutOrder = 1
    addCorner(refreshBtn, 6)
    table.insert(UI.accentBgs, refreshBtn)

    local rows = {}
    rebuildItemsList = function()
        for _, r in ipairs(rows) do r:Destroy() end
        table.clear(rows)
        local items = scanDroppedItems(false)
        if #items == 0 then
            local empty = Instance.new("TextLabel", listCard)
            empty.Size = UDim2.new(1, 0, 0, 22)
            empty.BackgroundTransparency = 1
            empty.TextColor3 = THEME.Subtext
            empty.TextSize = 11
            empty.Font = Enum.Font.Gotham
            empty.Text = "No matching items on the ground."
            empty.LayoutOrder = 2
            table.insert(rows, empty)
            return
        end
        for i, it in ipairs(items) do
            if i > 25 then break end
            local row = Instance.new("TextButton", listCard)
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundColor3 = THEME.Elevated
            row.TextColor3 = it.IsFruit and Color3.fromRGB(253, 224, 71) or THEME.Text
            row.TextSize = 11
            row.Font = Enum.Font.GothamMedium
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.Text = ("  %s  [%s]  (%dm)"):format(it.Name, formatNumber(it.Value), math.floor(it.Dist))
            row.LayoutOrder = i + 1
            addCorner(row, 6)
            addHoverFeel(row, function() return THEME.Elevated end)
            table.insert(rows, row)
            bindTap(row, function()
                teleportTo(it.Pos + Vector3.new(0, 2, 0))
                notify("Teleported to " .. it.Name, THEME.Amber)
            end)
        end
    end
    bindTap(refreshBtn, rebuildItemsList)
end

-- ============================================================================
-- PAGE 3: TELEPORTS (All 24 Islands Hardcoded + Spawners, Raids, Dealers)
-- ============================================================================
do
    local page = UI.tabPages.Teleports
    local ctrlCard = makeCard(page, "Navigation & Bookmarks", 1)
    addSearchBox(ctrlCard, "Search islands, spawners, dealers, raids...", function(q)
        State.tpSearch = string.lower(q)
        if rebuildTpList then rebuildTpList() end
    end, 1)

    local btnRow = Instance.new("Frame", ctrlCard)
    btnRow.Size = UDim2.new(1, 0, 0, 27)
    btnRow.BackgroundTransparency = 1
    btnRow.LayoutOrder = 2

    local saveSpotBtn = Instance.new("TextButton", btnRow)
    saveSpotBtn.Size = UDim2.new(0.5, -3, 1, 0)
    saveSpotBtn.BackgroundColor3 = Color3.fromRGB(160, 102, 35)
    saveSpotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveSpotBtn.TextSize = 11
    saveSpotBtn.Font = Enum.Font.GothamBold
    saveSpotBtn.Text = "+ Save Bookmark"
    addCorner(saveSpotBtn, 6)

    local refreshBtn = Instance.new("TextButton", btnRow)
    refreshBtn.Size = UDim2.new(0.5, -3, 1, 0)
    refreshBtn.Position = UDim2.new(0.5, 3, 0, 0)
    refreshBtn.BackgroundColor3 = THEME.Accent
    refreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    refreshBtn.TextSize = 11
    refreshBtn.Font = Enum.Font.GothamBold
    refreshBtn.Text = "Refresh Islands"
    addCorner(refreshBtn, 6)
    table.insert(UI.accentBgs, refreshBtn)

    local listWrap = Instance.new("Frame", page)
    listWrap.Size = UDim2.new(1, 0, 0, 0)
    listWrap.AutomaticSize = Enum.AutomaticSize.Y
    listWrap.BackgroundTransparency = 1
    listWrap.LayoutOrder = 2
    local ll = Instance.new("UIListLayout", listWrap)
    ll.Padding = UDim.new(0, 5)
    ll.SortOrder = Enum.SortOrder.LayoutOrder

    local rows = {}
    rebuildTpList = function()
        for _, r in ipairs(rows) do r:Destroy() end
        table.clear(rows)
        local q = State.tpSearch
        local order = 1

        local function addSection(title, list, accent)
            local matched = {}
            for _, item in ipairs(list) do
                if q == "" or string.find(string.lower(item.Name), q, 1, true) then table.insert(matched, item) end
            end
            if #matched == 0 then return end
            local hdr = Instance.new("TextLabel", listWrap)
            hdr.Size = UDim2.new(1, 0, 0, 16)
            hdr.BackgroundTransparency = 1
            hdr.TextColor3 = THEME.Subtext
            hdr.TextSize = 10
            hdr.Font = Enum.Font.GothamBold
            hdr.TextXAlignment = Enum.TextXAlignment.Left
            hdr.Text = string.upper(title)
            hdr.LayoutOrder = order; order += 1
            table.insert(rows, hdr)

            for _, item in ipairs(matched) do
                local row = Instance.new("TextButton", listWrap)
                row.Size = UDim2.new(1, 0, 0, 29)
                row.BackgroundColor3 = THEME.Card
                row.TextColor3 = item.Pos and THEME.Text or THEME.Subtext
                row.TextSize = 11
                row.Font = Enum.Font.GothamMedium
                row.TextXAlignment = Enum.TextXAlignment.Left
                row.Text = "    " .. item.Name
                row.LayoutOrder = order; order += 1
                addCorner(row, 7)
                local st = addStroke(row, THEME.Border, 1, 0.35)
                addHoverFeel(row, function() return THEME.Card end, st)
                local bar = Instance.new("Frame", row)
                bar.Size = UDim2.new(0, 4, 1, -10)
                bar.Position = UDim2.new(0, 4, 0, 5)
                bar.BackgroundColor3 = accent
                addCorner(bar, 2)
                table.insert(rows, row)
                if item.Pos then
                    bindTap(row, function()
                        if setFarmingState then setFarmingState(false) end
                        teleportTo(item.Pos)
                        notify("TP: " .. item.Name, accent)
                    end)
                end
            end
        end

        if #State.customBookmarks > 0 then
            local bms = {}
            for _, bm in ipairs(State.customBookmarks) do table.insert(bms, { Name = bm.Name, Pos = bm.Pos + Vector3.new(0, 4, 0) }) end
            addSection("Bookmarks", bms, THEME.Amber)
        end
        addSection("Boss Spawners", STATIC_TELEPORTS.Spawners, THEME.Red)
        addSection("Fruit Raids", STATIC_TELEPORTS.Raids, THEME.Purple)
        addSection("Dealers & NPCs", STATIC_TELEPORTS.Dealers, THEME.Green)

        -- Merge hardcoded + live Workspace islands so none of the 24 mapped islands show streamed out
        local seen, islands = {}, {}
        local islandsFolder = Services.Workspace:FindFirstChild("Islands")
        if islandsFolder then
            for _, isl in ipairs(islandsFolder:GetChildren()) do
                seen[isl.Name] = true
                local p = getInstancePosition(isl)
                if isNonZeroPos(p) and not State.cachedIslandPos[isl.Name] then State.cachedIslandPos[isl.Name] = p end
                local cached = State.cachedIslandPos[isl.Name]
                table.insert(islands, { Name = cached and isl.Name or (isl.Name .. " (unmapped)"), Pos = cached and (cached + Vector3.new(0, 25, 0)) or nil })
            end
        end
        for name, pos in pairs(State.cachedIslandPos) do
            if not seen[name] then
                table.insert(islands, { Name = name, Pos = pos + Vector3.new(0, 25, 0) })
            end
        end
        table.sort(islands, function(a, b)
            local na, nb = tonumber(string.match(a.Name, "%d+")), tonumber(string.match(b.Name, "%d+"))
            if na and nb and na ~= nb then return na < nb end
            return a.Name < b.Name
        end)
        addSection("Islands", islands, THEME.Accent)
    end

    bindTap(refreshBtn, rebuildTpList)
    bindTap(saveSpotBtn, function()
        local _, myHRP = getCharacterParts()
        if myHRP and isValidPos(myHRP.Position) then
            local name = ("Spot %d (%d, %d)"):format(#State.customBookmarks + 1, math.floor(myHRP.Position.X), math.floor(myHRP.Position.Z))
            table.insert(State.customBookmarks, { Name = name, Pos = myHRP.Position })
            saveConfig()
            rebuildTpList()
            notify("Saved " .. name, THEME.Amber)
        end
    end)
end

-- ============================================================================
-- PAGE 4: PLAYERS
-- ============================================================================
do
    local page = UI.tabPages.Players
    local topCard = makeCard(page, "PvP Target Controls", 1)
    local nearestBtn = Instance.new("TextButton", topCard)
    nearestBtn.Size = UDim2.new(1, 0, 0, 28)
    nearestBtn.BackgroundColor3 = THEME.Green
    nearestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    nearestBtn.TextSize = 11
    nearestBtn.Font = Enum.Font.GothamBold
    nearestBtn.Text = "FARM NEAREST PLAYER (AUTO)"
    nearestBtn.LayoutOrder = 1
    addCorner(nearestBtn, 6)

    bindTap(nearestBtn, function()
        CONFIG.CurrentTargetId = "Player"
        CONFIG.SelectedPlayerName = nil
        UI.syncTargetUI()
        setFarmingState(true)
        selectTab("Farm")
    end)

    local listWrap = Instance.new("Frame", page)
    listWrap.Size = UDim2.new(1, 0, 0, 0)
    listWrap.AutomaticSize = Enum.AutomaticSize.Y
    listWrap.BackgroundTransparency = 1
    listWrap.LayoutOrder = 2
    local ll = Instance.new("UIListLayout", listWrap)
    ll.Padding = UDim.new(0, 5)

    local rows = {}
    rebuildPlayersList = function()
        for _, r in ipairs(rows) do r:Destroy() end
        table.clear(rows)
        local _, myHRP = getCharacterParts()
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local row = Instance.new("Frame", listWrap)
                row.Size = UDim2.new(1, 0, 0, 32)
                row.BackgroundColor3 = (CONFIG.SelectedPlayerName == plr.Name) and Color3.fromRGB(58, 32, 76) or THEME.Card
                addCorner(row, 7)
                addStroke(row, THEME.Border, 1, 0.3)
                table.insert(rows, row)

                local c = plr.Character
                local h = c and getModelRootPart(c)
                local distStr = (h and myHRP) and (" [%dm]"):format(math.floor((h.Position - myHRP.Position).Magnitude)) or " [Far]"

                local lbl = Instance.new("TextLabel", row)
                lbl.Size = UDim2.new(1, -100, 1, 0)
                lbl.Position = UDim2.new(0, 10, 0, 0)
                lbl.BackgroundTransparency = 1
                lbl.TextColor3 = THEME.Text
                lbl.TextSize = 11
                lbl.Font = Enum.Font.GothamMedium
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Text = plr.Name .. distStr

                local fBtn = Instance.new("TextButton", row)
                fBtn.Size = UDim2.new(0, 46, 0, 22)
                fBtn.Position = UDim2.new(1, -92, 0.5, -11)
                fBtn.BackgroundColor3 = THEME.Purple
                fBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                fBtn.TextSize = 10
                fBtn.Font = Enum.Font.GothamBold
                fBtn.Text = "FARM"
                addCorner(fBtn, 5)
                bindTap(fBtn, function()
                    CONFIG.CurrentTargetId = "Player"
                    CONFIG.SelectedPlayerName = plr.Name
                    UI.syncTargetUI()
                    setFarmingState(true)
                    selectTab("Farm")
                end)

                local tBtn = Instance.new("TextButton", row)
                tBtn.Size = UDim2.new(0, 38, 0, 22)
                tBtn.Position = UDim2.new(1, -42, 0.5, -11)
                tBtn.BackgroundColor3 = THEME.Accent
                tBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                tBtn.TextSize = 10
                tBtn.Font = Enum.Font.GothamBold
                tBtn.Text = "TP"
                addCorner(tBtn, 5)
                bindTap(tBtn, function()
                    local cr = plr.Character and getModelRootPart(plr.Character)
                    if cr and isValidPos(cr.Position) then
                        setFarmingState(false)
                        teleportTo(cr.Position + Vector3.new(0, 5, 4))
                        notify("TP to " .. plr.Name, THEME.Accent)
                    end
                end)
            end
        end
    end
end

-- ============================================================================
-- PAGE 5: SETTINGS (Live Theme Picker, Movement, ESP, Auto-Haki, PvP)
-- ============================================================================
do
    local page = UI.tabPages.Settings

    local themeCard = makeCard(page, "Hub Appearance", 1)
    addSegmented(themeCard, "Accent Theme", {
        { label = "Ocean",    value = "Ocean" },
        { label = "Amethyst", value = "Amethyst" },
        { label = "Crimson",  value = "Crimson" },
        { label = "Emerald",  value = "Emerald" },
        { label = "Gold",     value = "Gold" },
    }, function() return CONFIG.Theme end, function(v)
        applyTheme(v)
        notify("Theme: " .. v, ACCENT_THEMES[v].primary)
    end, 1)

    local moveCard = makeCard(page, "Movement & Survivability", 2)
    addSegmented(moveCard, "Travel Mode", {
        { label = "Fly (Smooth)", value = "fly" }, { label = "Teleport", value = "teleport" },
    }, function() return CONFIG.TravelMode end, function(v) CONFIG.TravelMode = v; saveConfig() end, 1)

    addSegmented(moveCard, "Fly Speed", {
        { label = "200", value = 200 }, { label = "300", value = 300 },
        { label = "400", value = 400 }, { label = "500", value = 500 },
    }, function() return CONFIG.FlySpeed end, function(v) CONFIG.FlySpeed = v; saveConfig() end, 2)

    addToggle(moveCard, "Noclip while Active", function() return CONFIG.Noclip end, function()
        CONFIG.Noclip = not CONFIG.Noclip; if not CONFIG.Noclip then restoreNoclip() end; saveConfig()
    end, 3)
    addToggle(moveCard, "Low-HP Retreat Platform", function() return CONFIG.LowHpRetreat end, function()
        CONFIG.LowHpRetreat = not CONFIG.LowHpRetreat; saveConfig()
    end, 4)
    addToggle(moveCard, "Sea Beast Water Dip", function() return CONFIG.SeaWaterDip end, function()
        CONFIG.SeaWaterDip = not CONFIG.SeaWaterDip; saveConfig()
    end, 5)

    local espCard = makeCard(page, "Visuals & Auto-Haki", 3)
    addToggle(espCard, "Target Highlight ESP", function() return CONFIG.TargetESP end, function()
        CONFIG.TargetESP = not CONFIG.TargetESP; if not CONFIG.TargetESP then updateTargetHighlight(nil) end; saveConfig()
    end, 1)
    addToggle(espCard, "Dropped Fruit / Item ESP", function() return CONFIG.ItemESP end, function()
        CONFIG.ItemESP = not CONFIG.ItemESP; saveConfig()
    end, 2)
    addToggle(espCard, "Alive Bosses ESP", function() return CONFIG.BossESP end, function()
        CONFIG.BossESP = not CONFIG.BossESP; saveConfig()
    end, 3)
    addToggle(espCard, "Player ESP", function() return CONFIG.PlayerESP end, function()
        CONFIG.PlayerESP = not CONFIG.PlayerESP; saveConfig()
    end, 4)
    addToggle(espCard, "Auto Buso Haki", function() return CONFIG.AutoBuso end, function()
        CONFIG.AutoBuso = not CONFIG.AutoBuso; saveConfig()
    end, 5)
    addToggle(espCard, "Auto Ken (Observation)", function() return CONFIG.AutoKen end, function()
        CONFIG.AutoKen = not CONFIG.AutoKen; saveConfig()
    end, 6)

    local pvpCard = makeCard(page, "PvP Filters", 4)
    addSegmented(pvpCard, "Player Position", {
        { label = "Behind", value = "Behind" }, { label = "Above", value = "Above" },
        { label = "Under", value = "Under" }, { label = "Orbit", value = "Orbit" },
    }, function() return CONFIG.PlayerPosMode end, function(v) CONFIG.PlayerPosMode = v; saveConfig() end, 1)
    addToggle(pvpCard, "Auto-Skip SafeZone", function() return CONFIG.AutoSkipSafeZone end, function()
        CONFIG.AutoSkipSafeZone = not CONFIG.AutoSkipSafeZone; table.clear(State.skippedPlayers); saveConfig()
    end, 2)
    addToggle(pvpCard, "Skip Friends", function() return CONFIG.SkipFriends end, function()
        CONFIG.SkipFriends = not CONFIG.SkipFriends; saveConfig()
    end, 3)
end

-- Farm State Controller
setFarmingState = function(on)
    State.farming = on
    if not on then
        State.retreating, State.inAttackRange = false, false
        hidePlatform()
        restoreNoclip()
        updateTargetHighlight(nil)
    end
    UI.toggleBtn.Text = on and (IS_MOBILE and "STOP FARM" or "STOP FARM [G]") or (IS_MOBILE and "START FARM" or "START FARM [G]")
    tweenProp(UI.toggleBtn, { BackgroundColor3 = on and THEME.Red or THEME.Green })
    UI.floatStroke.Color = on and THEME.Green or THEME.Accent
    UI.statusDot.BackgroundColor3 = on and THEME.Green or THEME.Subtext
    notify(on and "Farm Started" or "Farm Stopped", on and THEME.Green or THEME.Red)
end

selectTab("Farm")

-- ============================================================================
-- Heartbeat: Movement + Ambient UI Animations (Border Glow, Pulse, FPS)
-- ============================================================================

table.insert(State.connections, Services.RunService.Heartbeat:Connect(function(dt)
    if not State.alive then return end

    -- Ambient Living UI Motion
    local t = os.clock()
    borderGrad.Rotation = (t * 28) % 360
    logoGrad.Rotation = (t * 40) % 360
    if State.farming then
        local pulse = 0.1 + 0.45 * (0.5 + 0.5 * math.sin(t * 5))
        UI.floatStroke.Transparency = pulse
        UI.statusDot.BackgroundTransparency = pulse * 0.8
    else
        UI.floatStroke.Transparency = 0.15
        UI.statusDot.BackgroundTransparency = 0
    end

    State.fpsFrames += 1
    if t - State.fpsLast >= 1 then
        State.fpsValue = State.fpsFrames
        State.fpsFrames = 0
        State.fpsLast = t
    end

    -- Farm & Collector Movement
    local char, myHRP, myHum = getCharacterParts()
    if not char then State.inAttackRange = false; return end

    if CONFIG.AutoCollectItems and State.activeCollectItem and State.activeCollectItem.Tool and State.activeCollectItem.Tool.Parent == Services.Workspace then
        State.inAttackRange = false
        hidePlatform()
        stepToward(myHRP, State.activeCollectItem.Pos + Vector3.new(0, 1.5, 0), dt, nil)
        return
    end

    if not State.farming then
        State.retreating, State.inAttackRange = false, false
        hidePlatform()
        updateTargetHighlight(nil)
        return
    end

    local targetModel, targetHRP, _, _, _, activeDef = findSelectedTarget()
    updateTargetHighlight(targetModel)

    local def = activeDef or TARGET_BY_ID[CONFIG.CurrentTargetId] or TARGET_CATALOG[1]
    local isSeaMode = def.isSea == true
    local isPlayerMode = def.isPlayer == true
    local isWaterDipWaiting = isSeaMode and CONFIG.SeaWaterDip and (targetHRP == nil) and (myHum.SeatPart == nil)

    local retreatActive = CONFIG.LowHpRetreat or isWaterDipWaiting
    local retreatAt = isWaterDipWaiting and CONFIG.WaterDipRetreatPercent or CONFIG.RetreatAtPercent
    local resumeAt = isWaterDipWaiting and CONFIG.WaterDipResumePercent or CONFIG.ResumeAtPercent

    if retreatActive and myHum.MaxHealth > 0 then
        local hpRatio = myHum.Health / myHum.MaxHealth
        if not State.retreating and hpRatio <= retreatAt then State.retreating = true
        elseif State.retreating and hpRatio >= resumeAt then State.retreating = false end
    else
        State.retreating = false
    end

    if State.retreating then
        State.inAttackRange = false
        local anchor = (targetHRP and targetHRP.Position) or myHRP.Position
        local height = isWaterDipWaiting and CONFIG.WaterDipSafeHeight or CONFIG.RetreatHeight
        local safePos = Vector3.new(anchor.X, anchor.Y + height, anchor.Z)
        myHRP.CFrame = CFrame.new(safePos)
        myHRP.AssemblyLinearVelocity = Vector3.zero
        myHRP.AssemblyAngularVelocity = Vector3.zero
        setPlatformUnder(safePos)
        return
    end

    if targetHRP then
        if myHum.SeatPart then myHum.Sit = false end
        local predictedPos = getPredictedPosition(targetHRP, isPlayerMode)
        local destPos = isSeaMode and (targetHRP.Position + CONFIG.SeaBeastOffset)
            or (isPlayerMode and computePlayerFarmPos(targetHRP, predictedPos)
            or targetHRP.CFrame:PointToWorldSpace(CONFIG.Offset))

        local arrived = stepToward(myHRP, destPos, dt, predictedPos)
        local engageDist = isSeaMode and CONFIG.SeaBeastEngageDistance or (isPlayerMode and CONFIG.PlayerEngageDistance or CONFIG.EngageDistance)
        State.inAttackRange = arrived or ((targetHRP.Position - myHRP.Position).Magnitude <= engageDist)
        if isSeaMode and arrived then setPlatformUnder(destPos) else hidePlatform() end
    else
        State.inAttackRange = false
        if isSeaMode then
            if myHum.SeatPart then hidePlatform(); return end
            local seaSpot = CONFIG.SavedSpots.SeaBeast or def.pos or myHRP.Position
            if CONFIG.SeaWaterDip then
                hidePlatform()
                if (seaSpot - myHRP.Position).Magnitude > 18 then stepToward(myHRP, seaSpot, dt, nil) end
            else
                local floatPos = Vector3.new(seaSpot.X, seaSpot.Y + CONFIG.WaterDipSafeHeight, seaSpot.Z)
                if (floatPos - myHRP.Position).Magnitude > 15 then hidePlatform(); stepToward(myHRP, floatPos, dt, nil)
                else setPlatformUnder(myHRP.Position) end
            end
        elseif def.isPatrol and #CONFIG.PerfectCellSpawns > 0 then
            hidePlatform()
            local patrolPos = CONFIG.PerfectCellSpawns[State.perfectCellPatrolIdx] + Vector3.new(0, 12, 0)
            local reached = stepToward(myHRP, patrolPos, dt, nil)
            if reached or (patrolPos - myHRP.Position).Magnitude <= 14 then
                State.perfectCellPatrolIdx = (State.perfectCellPatrolIdx % #CONFIG.PerfectCellSpawns) + 1
            end
        elseif not isPlayerMode and not def.isBossHunt then
            hidePlatform()
            local spot = CONFIG.SavedSpots[def.id] or def.pos
            if spot then
                local hoverPos = spot + Vector3.new(0, 12, 0)
                if (hoverPos - myHRP.Position).Magnitude > 18 then stepToward(myHRP, hoverPos, dt, nil) end
            end
        else
            hidePlatform()
        end
    end
end))

-- ============================================================================
-- Background Loops: Combat, Stats, Auto-Collect, ESP, Auto-Haki
-- ============================================================================

task.spawn(function()
    while State.alive do
        local char, myHRP, myHum = getCharacterParts()
        local tool = char and getActiveTool(char, myHum) or nil
        UI.toolLabel.Text = "Tool: " .. (tool and tool.Name or "(equip)")

        local target, targetHRP, targetHum, targetLabel, targetPlr, activeDef = findSelectedTarget()
        local isPlayerMode = activeDef and activeDef.isPlayer == true

        if CONFIG.AutoCollectItems and State.activeCollectItem then
            UI.statusLabel.Text = "Collecting: " .. State.activeCollectItem.Name
            UI.statusLabel.TextColor3 = THEME.Amber
        elseif State.retreating then
            UI.statusLabel.Text = "Healing on Safe Platform..."
            UI.statusLabel.TextColor3 = THEME.Red
            tweenProp(UI.hpFill, { Size = UDim2.new(0, 0, 1, 0) })
        elseif target and targetHRP and targetHum and myHRP then
            local d = math.floor((targetHRP.Position - myHRP.Position).Magnitude)
            UI.statusLabel.Text = ("%s\n%dm | %s HP"):format(targetLabel or target.Name, d, formatNumber(targetHum.Health))
            UI.statusLabel.TextColor3 = State.safeZoneWarn and THEME.Amber or THEME.Text
            local ratio = (targetHum.MaxHealth > 0) and math.clamp(targetHum.Health / targetHum.MaxHealth, 0, 1) or 0
            tweenProp(UI.hpFill, { Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = ratio > 0.5 and THEME.Green or THEME.Amber })
        else
            UI.statusLabel.Text = State.farming and "Searching for target..." or "Idle"
            UI.statusLabel.TextColor3 = THEME.Subtext
            tweenProp(UI.hpFill, { Size = UDim2.new(0, 0, 1, 0) })
        end

        if State.farming and not State.retreating and State.inAttackRange and char and myHRP and tool and target and targetHRP then
            local now = os.clock()
            if isPlayerMode and CONFIG.AutoSkipSafeZone and targetPlr and targetHum then
                if State.dmgTrackUserId ~= targetPlr.UserId then
                    State.dmgTrackUserId, State.dmgTrackLastHp, State.dmgTrackStartTime, State.safeZoneWarn = targetPlr.UserId, targetHum.Health, now, false
                elseif targetHum.Health < State.dmgTrackLastHp - 0.5 then
                    State.dmgTrackLastHp, State.dmgTrackStartTime, State.safeZoneWarn = targetHum.Health, now, false
                elseif now - State.dmgTrackStartTime >= CONFIG.NoDamageTimeout then
                    if CONFIG.SelectedPlayerName == nil then
                        State.skippedPlayers[targetPlr.UserId] = now + CONFIG.SafeZoneSkipDuration
                        State.dmgTrackUserId = nil
                    else
                        State.safeZoneWarn = true
                    end
                end
            end

            if now - State.lastAttackTime >= CONFIG.AttackInterval then
                State.lastAttackTime = now
                if CONFIG.UseToolActivate then pcall(function() tool:Activate() end) end
                if CONFIG.UseLeftClick then sendLeftClick() end
            end

            if now - State.lastGlobalSkillTime >= CONFIG.BetweenSkillsDelay then
                local skillFolder = findSkillFolderForTool(tool.Name)
                if skillFolder then
                    for _, keyName in ipairs(CONFIG.SkillOrder) do
                        if CONFIG.EnabledSkills[keyName] then
                            local remote = skillFolder:FindFirstChild(keyName)
                            if remote and remote:IsA("RemoteEvent") and (now - (State.lastSkillTimes[keyName] or 0) >= CONFIG.SkillCooldown) then
                                State.lastSkillTimes[keyName] = now
                                State.lastGlobalSkillTime = now
                                fireSkillRemote(remote, targetHRP, isPlayerMode)
                                break
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.05)
    end
end)

local lastHakiTime = 0
task.spawn(function()
    while State.alive do
        local vals = LocalPlayer:FindFirstChild("values")
        if vals then
            local lv = vals:FindFirstChild("Level") and vals.Level.Value or 0
            local beli = vals:FindFirstChild("Beli") and vals.Beli.Value or 0
            local ruby = vals:FindFirstChild("Ruby") and vals.Ruby.Value or 0
            UI.statsBar.Text = ("Lv %d  •  Beli %s  •  Ruby %s  •  %d FPS"):format(lv, formatNumber(beli), formatNumber(ruby), State.fpsValue)
        end

        local items = (CONFIG.AutoCollectItems or CONFIG.ItemESP) and scanDroppedItems(false) or {}
        State.activeCollectItem = (CONFIG.AutoCollectItems and #items > 0) and items[1] or nil

        local activeSet = {}
        local _, myHRP = getCharacterParts()
        local myPos = myHRP and myHRP.Position or nil

        if CONFIG.ItemESP then
            for _, it in ipairs(items) do
                activeSet[it.Handle] = true
                setBillboard(it.Handle, ("%s [%s] %dm"):format(it.Name, formatNumber(it.Value), math.floor(it.Dist)), Color3.fromRGB(253, 224, 71))
            end
        end

        if CONFIG.BossESP then
            for _, bossName in ipairs(BOSS_HUNT_ORDER) do
                for _, def in ipairs(TARGET_CATALOG) do
                    if def.name == bossName then
                        local m, hrp, hum = findMobByDef(def)
                        if m and hrp and hum then
                            local d = myPos and math.floor((hrp.Position - myPos).Magnitude) or 0
                            activeSet[hrp] = true
                            setBillboard(hrp, ("%s | %s HP | %dm"):format(def.label, formatNumber(hum.Health), d), Color3.fromRGB(248, 113, 113))
                        end
                    end
                end
            end
        end

        if CONFIG.PlayerESP then
            for _, plr in ipairs(Services.Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local hrp = getModelRootPart(plr.Character)
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        local d = myPos and math.floor((hrp.Position - myPos).Magnitude) or 0
                        activeSet[hrp] = true
                        setBillboard(hrp, ("%s | %d%% | %dm"):format(plr.Name, math.floor((hum.Health / math.max(hum.MaxHealth, 1)) * 100), d), Color3.fromRGB(192, 132, 252))
                    end
                end
            end
        end
        pruneBillboards(activeSet)

        local now = os.clock()
        if (CONFIG.AutoBuso or CONFIG.AutoKen) and now - lastHakiTime >= 6.0 then
            lastHakiTime = now
            local char = LocalPlayer.Character
            if char then
                if CONFIG.AutoBuso then
                    local re = char:FindFirstChild("Buso") and char.Buso:FindFirstChild("RemoteEvent")
                    if re and re:IsA("RemoteEvent") then pcall(function() re:FireServer() end) end
                end
                if CONFIG.AutoKen then
                    local re = char:FindFirstChild("Ken") and char.Ken:FindFirstChild("RemoteEvent")
                    if re and re:IsA("RemoteEvent") then pcall(function() re:FireServer() end) end
                end
            end
        end
        task.wait(0.5)
    end
end)

-- Hotkeys & Topbar Controls
table.insert(State.connections, Services.UserInputService.InputBegan:Connect(function(input, gp)
    if not State.alive or gp then return end
    if input.KeyCode == CONFIG.ToggleUIKey then setWindowVisible(not State.windowOpen)
    elseif input.KeyCode == CONFIG.ToggleFarmKey then setFarmingState(not State.farming) end
end))

bindTap(UI.toggleBtn, function() setFarmingState(not State.farming) end)
bindTap(hideBtn, function() setWindowVisible(false) end)
bindTap(closeBtn, function()
    setFarmingState(false)
    State.alive = false
    for _, c in ipairs(State.connections) do c:Disconnect() end
    table.clear(State.connections)
    if targetHighlight then targetHighlight:Destroy() end
    if seaPlatform then seaPlatform:Destroy() end
    if espFolder then espFolder:Destroy() end
    gui:Destroy()
end)

-- Spring Entrance on Load
setWindowVisible(true)
notify("Sun Piece Hub v5.0 Loaded (" .. (IS_MOBILE and "Mobile" or "PC") .. ")", THEME.Accent)
