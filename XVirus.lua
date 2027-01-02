local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")
local StatsService = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Unloaded = false
local AllConnections = {}
local ShimmerGradients = {}

local function Track(conn)
    table.insert(AllConnections, conn)
    return conn
end

local Theme = {
    bg = Color3.fromRGB(8, 4, 6),
    bg1 = Color3.fromRGB(26, 6, 10),
    bg2 = Color3.fromRGB(8, 4, 6),
    bg3 = Color3.fromRGB(16, 4, 8),
    red = Color3.fromRGB(255, 32, 48),
    redSoft = Color3.fromRGB(255, 95, 110),
    redDark = Color3.fromRGB(120, 8, 20),
    text = Color3.fromRGB(240, 240, 245),
    sub = Color3.fromRGB(175, 150, 158),
    dim = Color3.fromRGB(120, 100, 108),
    green = Color3.fromRGB(0, 235, 140),
    orange = Color3.fromRGB(255, 150, 0),
    row = Color3.fromRGB(16, 8, 12),
}

local Config = {
    ESP_Enabled = true,
    Hitbox_Enabled = true,
    Fullbright_Enabled = false,
    HITBOX_SIZE = 10,
    CUBE_TRANSPARENCY = 0.5,
    HelmetMode = "helmet",
    AutoFarm_Enabled = false,
    FarmPos = Vector3.new(0, -15000, 0),
    FarmSavedPos = nil,
    FarmSavedParts = {},
    MinutesBeforeFarm = 0,
    FClassCraft_Enabled = false,
    Medkit_Enabled = false,
    ReactorMonitor_Enabled = false,
    PingFPS_Enabled = true,
    Whitelist = {},
    WhitelistOpen = false,
    AdminNames = {
        "xiao_mamacaco","ls223366nn","Koshka543234","AM_BOGUS","Tfodgad","Hatter_DENDI656",
        "Ceyanitaro","denis_1234432121","exxformed","KRML111","Mr_Klyk","thomas96183","Thomas96183",
        "CUMLL111mm","a0eRI3456666","WolElyde","bezrukii199","keti200011yes","Maks472800",
        "Deradaz1919","fgrhdrzgt","ggggggggggweds","sadfg3214","Thank_ID","Serias227","Ablivion_2503",
        "Alotesd","Egorlol43","hrdmvk","Lodi_ss","viropro_dodatop","Adablanco_47","Japan1137",
        "PROHAKER26gh","no_name324564","okulaleon","russiangamer0","Uwas_228","MakaR_T13",
        "art498gfff","Foggi_frog434","TheLittleWarz","Limon4ik_46574","catmack710",
        "Liwawy","Vincent_Wordswort","Danila_Kover","GloryToERP","chacols1"
    }
}

local AllTeams = {
    "Security Cadet","Security Lieutenant","Security Commander","S.F.G. Cadet","S.F.G. Commander",
    "Technical Staff","Senior Researcher","Researcher","Medical staff","Janitor","Facility Manager",
    "Doctor of Science","Containment Specialist","Containment Commander","S.B.A.","Административное Дело",
    "B.H.S.","Aurum","United Raiders Union","MWA","C.o.R.","C.o.R Commander","C.o.R. Juggernaut",
    "Test Subject","Elite Test Subject","Leader Test Subject"
}
local FoundationTeams = {
    ["Security Cadet"]=true, ["Security Lieutenant"]=true, ["Security Commander"]=true,
    ["S.F.G. Cadet"]=true, ["S.F.G. Commander"]=true, ["Technical Staff"]=true,
    ["Senior Researcher"]=true, ["Researcher"]=true, ["Medical staff"]=true, ["Janitor"]=true,
    ["Facility Manager"]=true, ["Doctor of Science"]=true, ["Containment Specialist"]=true,
    ["Containment Commander"]=true, ["S.B.A."]=true, ["Административное Дело"]=true,
    ["B.H.S."]=true, ["Aurum"]=true
}
local ChaosTeams = {
    ["United Raiders Union"]=true, ["MWA"]=true, ["C.o.R."]=true, ["C.o.R Commander"]=true,
    ["C.o.R. Juggernaut"]=true, ["Test Subject"]=true, ["Elite Test Subject"]=true,
    ["Leader Test Subject"]=true
}

local ManualOverrides = {}
local isUpdatingUI = false
local TeamToggles = {}

local function IsEnemy(player)
    if Config.Whitelist[player.Name] then return false end
    local myTeam = LocalPlayer.Team and LocalPlayer.Team.Name
    local pTeam = player.Team and player.Team.Name
    if not pTeam then return false end
    if ManualOverrides[pTeam] ~= nil then return ManualOverrides[pTeam] end
    if myTeam == pTeam then return false end
    if not myTeam then return true end
    if FoundationTeams[myTeam] then return ChaosTeams[pTeam] or false end
    if ChaosTeams[myTeam] then return FoundationTeams[pTeam] or false end
    return true
end

local function UpdateTeamUI()
    local myTeam = LocalPlayer.Team and LocalPlayer.Team.Name
    if not myTeam then return end
    isUpdatingUI = true
    for _, teamName in ipairs(AllTeams) do
        if ManualOverrides[teamName] == nil then
            local isEnemyByDefault = false
            if myTeam ~= teamName then
                if FoundationTeams[myTeam] and ChaosTeams[teamName] then isEnemyByDefault = true
                elseif ChaosTeams[myTeam] and FoundationTeams[teamName] then isEnemyByDefault = true
                end
            end
            if TeamToggles[teamName] then pcall(function() TeamToggles[teamName]:Set(isEnemyByDefault, true) end) end
        end
    end
    isUpdatingUI = false
end

local originalLighting = {
    Brightness=Lighting.Brightness, ClockTime=Lighting.ClockTime,
    FogEnd=Lighting.FogEnd, GlobalShadows=Lighting.GlobalShadows,
    OutdoorAmbient=Lighting.OutdoorAmbient
}
local function SetFullbright(state)
    if state then
        Lighting.Brightness=2; Lighting.ClockTime=12; Lighting.FogEnd=100000
        Lighting.GlobalShadows=false; Lighting.OutdoorAmbient=Color3.fromRGB(128,128,128)
    else
        Lighting.Brightness=originalLighting.Brightness; Lighting.ClockTime=originalLighting.ClockTime
        Lighting.FogEnd=originalLighting.FogEnd; Lighting.GlobalShadows=originalLighting.GlobalShadows
        Lighting.OutdoorAmbient=originalLighting.OutdoorAmbient
    end
end

local function MakeGradient(colors, speed, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, colors[1]),
        ColorSequenceKeypoint.new(0.5, colors[2]),
        ColorSequenceKeypoint.new(1, colors[3]),
    })
    g.Rotation = rotation or 45
    if speed and speed > 0 then
        table.insert(ShimmerGradients, { gradient = g, speed = speed })
    end
    return g
end

local LOGO_NEON = { Theme.red, Theme.redSoft, Theme.redDark }

local function BuildLogoX(parent, sizePx, glow)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, sizePx, 0, sizePx)
    box.BackgroundColor3 = Color3.fromRGB(14, 4, 8)
    box.BorderSizePixel = 0
    box.Parent = parent
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, math.floor(sizePx * 0.24)); bc.Parent = box

    local bgGrad = MakeGradient({Color3.fromRGB(46, 8, 16), Theme.bg, Color3.fromRGB(24, 4, 10)}, 80, 45)
    bgGrad.Parent = box

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = math.max(1.5, sizePx * 0.04)
    stroke.Transparency = 0.05
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = box
    local sGrad = MakeGradient(LOGO_NEON, 150, 0)
    sGrad.Parent = stroke

    local clip = Instance.new("Frame")
    clip.Size = UDim2.new(1, 0, 1, 0)
    clip.BackgroundTransparency = 1
    clip.ClipsDescendants = true
    clip.Parent = box
    local clipCorner = Instance.new("UICorner"); clipCorner.CornerRadius = bc.CornerRadius; clipCorner.Parent = clip

    local barLen = sizePx * 0.68
    local barThick = sizePx * 0.14

    local function makeBar(rot, offsetX, offsetY, col1, col2, col3, transp, z)
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, barLen, 0, barThick)
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Position = UDim2.new(0.5, offsetX, 0.5, offsetY)
        bar.Rotation = rot
        bar.BackgroundColor3 = col1
        bar.BorderSizePixel = 0
        bar.Transparency = transp or 0
        bar.ZIndex = z or 2
        bar.Parent = clip
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = bar
        local gr = MakeGradient({col1, col2, col3}, 170, 0)
        gr.Parent = bar
        return bar
    end

    makeBar(45, 2, 2, Color3.fromRGB(90, 4, 12), Color3.fromRGB(46, 2, 8), Color3.fromRGB(70, 4, 10), 0.3, 1)
    makeBar(-45, 2, 2, Color3.fromRGB(90, 4, 12), Color3.fromRGB(46, 2, 8), Color3.fromRGB(70, 4, 10), 0.3, 1)
    makeBar(45, 0, 0, Theme.red, Theme.redSoft, Color3.fromRGB(200, 16, 34), 0, 2)
    makeBar(-45, 0, 0, Color3.fromRGB(200, 16, 34), Theme.redSoft, Theme.red, 0, 2)
    makeBar(45, -0.5, -0.5, Color3.fromRGB(255,255,255), Color3.fromRGB(255,200,205), Color3.fromRGB(255,170,180), 0.55, 3)
    makeBar(-45, -0.5, -0.5, Color3.fromRGB(255,255,255), Color3.fromRGB(255,210,215), Color3.fromRGB(255,255,255), 0.7, 3)

    if glow then
        local pulseStroke = Instance.new("UIStroke")
        pulseStroke.Thickness = 1.5
        pulseStroke.Color = Theme.red
        pulseStroke.Transparency = 0.5
        pulseStroke.Parent = box
    end

    return box
end
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "XVirusHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 2

local WIN_FINAL_SIZE = UDim2.new(0, 600, 0, 420)
local WIN_FINAL_POS = UDim2.new(0.5, -300, 0.5, -210)

local Window = Instance.new("Frame")
Window.Name = "MainWindow"
Window.Size = WIN_FINAL_SIZE
Window.Position = WIN_FINAL_POS
Window.BackgroundColor3 = Theme.bg
Window.BorderSizePixel = 0
Window.ClipsDescendants = true
Window.Parent = ScreenGui
local WinCorner = Instance.new("UICorner"); WinCorner.CornerRadius = UDim.new(0, 16); WinCorner.Parent = Window

local WinBgGrad = MakeGradient({Theme.bg1, Theme.bg2, Theme.bg3}, 25, 135)
WinBgGrad.Parent = Window

local WinStroke = Instance.new("UIStroke")
WinStroke.Thickness = 1.8
WinStroke.Transparency = 0.08
WinStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
WinStroke.Parent = Window
local WinStrokeGrad = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 100, 0)
WinStrokeGrad.Parent = WinStroke

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 64)
Header.BackgroundTransparency = 1
Header.Parent = Window

local LogoContainer = Instance.new("Frame")
LogoContainer.Size = UDim2.new(0, 44, 0, 44)
LogoContainer.Position = UDim2.new(0, 12, 0, 10)
LogoContainer.BackgroundTransparency = 1
LogoContainer.Parent = Header
local LogoX = BuildLogoX(LogoContainer, 44, true)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 220, 0, 24)
TitleLbl.Position = UDim2.new(0, 66, 0, 11)
TitleLbl.BackgroundTransparency = 1
TitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 20
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "X-VIRUS"
TitleLbl.Parent = Header

local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 95, 110)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 60)),
})
TitleGrad.Parent = TitleLbl
table.insert(ShimmerGradients, { gradient = TitleGrad, speed = 70 })

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(0, 260, 0, 16)
SubTitle.Position = UDim2.new(0, 66, 0, 35)
SubTitle.BackgroundTransparency = 1
SubTitle.TextColor3 = Theme.sub
SubTitle.Font = Enum.Font.GothamMedium
SubTitle.TextSize = 10
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.Text = "ZERO-DAY VIRUS  //  PRIVATE BUILD"
SubTitle.Parent = Header

local OnlineDot = Instance.new("Frame")
OnlineDot.Size = UDim2.new(0, 7, 0, 7)
OnlineDot.Position = UDim2.new(1, -158, 0, 27)
OnlineDot.BackgroundColor3 = Theme.green
OnlineDot.Parent = Header
local DotCorner = Instance.new("UICorner"); DotCorner.CornerRadius = UDim.new(1, 0); DotCorner.Parent = OnlineDot

local OnlineLbl = Instance.new("TextLabel")
OnlineLbl.Size = UDim2.new(0, 80, 0, 16)
OnlineLbl.Position = UDim2.new(1, -146, 0, 22)
OnlineLbl.BackgroundTransparency = 1
OnlineLbl.TextColor3 = Theme.green
OnlineLbl.Font = Enum.Font.GothamBold
OnlineLbl.TextSize = 10
OnlineLbl.TextXAlignment = Enum.TextXAlignment.Left
OnlineLbl.Text = "ACTIVE"
OnlineLbl.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -70, 0, 16)
MinBtn.BackgroundColor3 = Color3.fromRGB(24, 10, 14)
MinBtn.TextColor3 = Color3.fromRGB(230, 220, 225)
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.TextSize = 16
MinBtn.Text = "—"
MinBtn.Parent = Header
local MinCorner = Instance.new("UICorner"); MinCorner.CornerRadius = UDim.new(0, 7); MinCorner.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0, 16)
CloseBtn.BackgroundColor3 = Color3.fromRGB(90, 12, 22)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 13
CloseBtn.Text = "X"
CloseBtn.Parent = Header
local CloseCorner = Instance.new("UICorner"); CloseCorner.CornerRadius = UDim.new(0, 7); CloseCorner.Parent = CloseBtn

local HeaderLine = Instance.new("Frame")
HeaderLine.Size = UDim2.new(1, -20, 0, 1)
HeaderLine.Position = UDim2.new(0, 10, 0, 63)
HeaderLine.BackgroundColor3 = Theme.red
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header
local HLGrad = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 150, 0)
HLGrad.Parent = HeaderLine

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 170, 1, -64)
Sidebar.Position = UDim2.new(0, 0, 0, 64)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = Window

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -170, 1, -64)
ContentArea.Position = UDim2.new(0, 170, 0, 64)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = Window

local FooterLbl = Instance.new("TextLabel")
FooterLbl.Size = UDim2.new(1, -20, 0, 16)
FooterLbl.Position = UDim2.new(0, 10, 1, -17)
FooterLbl.BackgroundTransparency = 1
FooterLbl.TextColor3 = Theme.dim
FooterLbl.Font = Enum.Font.Code
FooterLbl.TextSize = 10
FooterLbl.TextXAlignment = Enum.TextXAlignment.Right
FooterLbl.Text = "X-VIRUS CORE 3.0 // ZERO-DAY"
FooterLbl.Parent = Window

local TabContents = {}
local TabButtons = {}
local TabOrder = {}
local CurrentTab = nil

local MiniDock = Instance.new("Frame")
MiniDock.Size = UDim2.new(0, 54, 0, 54)
MiniDock.Position = UDim2.new(0.5, 250, 0, 20)
MiniDock.BackgroundTransparency = 1
MiniDock.Visible = false
MiniDock.Parent = ScreenGui
local MiniLogo = BuildLogoX(MiniDock, 54, true)
local MiniBtn = Instance.new("TextButton")
MiniBtn.Size = UDim2.new(1, 0, 1, 0)
MiniBtn.BackgroundTransparency = 1
MiniBtn.Text = ""
MiniBtn.Parent = MiniDock

local ConfirmOverlay = Instance.new("Frame")
ConfirmOverlay.Size = UDim2.new(1, 0, 1, 0)
ConfirmOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfirmOverlay.BackgroundTransparency = 0.4
ConfirmOverlay.Visible = false
ConfirmOverlay.ZIndex = 50
ConfirmOverlay.Parent = ScreenGui

local ConfirmBox = Instance.new("Frame")
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Size = UDim2.new(0, 300, 0, 150)
ConfirmBox.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmBox.BackgroundColor3 = Color3.fromRGB(12, 5, 8)
ConfirmBox.ZIndex = 51
ConfirmBox.Parent = ConfirmOverlay
local CBc = Instance.new("UICorner"); CBc.CornerRadius = UDim.new(0, 12); CBc.Parent = ConfirmBox
local CBs = Instance.new("UIStroke"); CBs.Thickness = 1.5; CBs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; CBs.Parent = ConfirmBox
local CBg = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 100, 0); CBg.Parent = CBs

local CBTitle = Instance.new("TextLabel")
CBTitle.Size = UDim2.new(1, -20, 0, 28)
CBTitle.Position = UDim2.new(0, 10, 0, 12)
CBTitle.BackgroundTransparency = 1
CBTitle.TextColor3 = Theme.redSoft
CBTitle.Font = Enum.Font.GothamBlack
CBTitle.TextSize = 15
CBTitle.Text = "ВЫГРУЗИТЬ X-VIRUS?"
CBTitle.ZIndex = 52
CBTitle.Parent = ConfirmBox

local CBDesc = Instance.new("TextLabel")
CBDesc.Size = UDim2.new(1, -20, 0, 34)
CBDesc.Position = UDim2.new(0, 10, 0, 42)
CBDesc.BackgroundTransparency = 1
CBDesc.TextColor3 = Theme.sub
CBDesc.Font = Enum.Font.GothamMedium
CBDesc.TextSize = 11
CBDesc.TextWrapped = true
CBDesc.Text = "Все функции, ESP, хитбоксы и интерфейс будут полностью отключены."
CBDesc.ZIndex = 52
CBDesc.Parent = ConfirmBox

local CBNo = Instance.new("TextButton")
CBNo.Size = UDim2.new(0, 125, 0, 32)
CBNo.Position = UDim2.new(0, 12, 1, -44)
CBNo.BackgroundColor3 = Color3.fromRGB(30, 14, 20)
CBNo.TextColor3 = Color3.fromRGB(225, 210, 215)
CBNo.Font = Enum.Font.GothamBold
CBNo.TextSize = 11
CBNo.Text = "ОТМЕНА"
CBNo.ZIndex = 53
CBNo.Parent = ConfirmBox
local cbNoC = Instance.new("UICorner"); cbNoC.CornerRadius = UDim.new(0, 7); cbNoC.Parent = CBNo

local CBYes = Instance.new("TextButton")
CBYes.Size = UDim2.new(0, 125, 0, 32)
CBYes.Position = UDim2.new(1, -137, 1, -44)
CBYes.BackgroundColor3 = Color3.fromRGB(140, 16, 36)
CBYes.TextColor3 = Color3.fromRGB(255, 255, 255)
CBYes.Font = Enum.Font.GothamBold
CBYes.TextSize = 11
CBYes.Text = "ВЫГРУЗИТЬ"
CBYes.ZIndex = 53
CBYes.Parent = ConfirmBox
local cbYesC = Instance.new("UICorner"); cbYesC.CornerRadius = UDim.new(0, 7); cbYesC.Parent = CBYes
local function SelectTab(name)
    if CurrentTab == name then return end
    CurrentTab = name
    for tabName, frame in pairs(TabContents) do
        frame.Visible = (tabName == name)
    end
    for tabName, btn in pairs(TabButtons) do
        local active = (tabName == name)
        local ind = btn:FindFirstChild("Indicator")
        if ind then
            TweenService:Create(ind, TweenInfo.new(0.18), { BackgroundTransparency = active and 0 or 1 }):Play()
        end
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(34, 12, 20) or Theme.row,
            BackgroundTransparency = active and 0.05 or 0.45,
        }):Play()
        local lbl = btn:FindFirstChild("Label")
        if lbl then
            TweenService:Create(lbl, TweenInfo.new(0.15), {
                TextColor3 = active and Color3.fromRGB(255, 255, 255) or Theme.sub,
            }):Play()
        end
    end
end

local function CreateTab(name, codeTag, default)
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(1, -10, 1, -10)
    container.Position = UDim2.new(0, 5, 0, 5)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ScrollBarThickness = 3
    container.ScrollBarImageColor3 = Theme.red
    container.CanvasSize = UDim2.new(0, 0, 0, 0)
    container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    container.Visible = false
    container.Parent = ContentArea
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 6); pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = container
    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 5)
    list.Parent = container
    TabContents[name] = container

    table.insert(TabOrder, name)
    local idx = #TabOrder

    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. name
    btn.Size = UDim2.new(1, -16, 0, 22)
    btn.Position = UDim2.new(0, 8, 0, 5 + (idx - 1) * 25)
    btn.BackgroundColor3 = Theme.row
    btn.BackgroundTransparency = 0.45
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = Sidebar
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = btn

    local ind = Instance.new("Frame")
    ind.Name = "Indicator"
    ind.Size = UDim2.new(0, 3, 1, -6)
    ind.Position = UDim2.new(0, 4, 0, 3)
    ind.BackgroundColor3 = Theme.red
    ind.BorderSizePixel = 0
    ind.BackgroundTransparency = 1
    ind.Parent = btn
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(1, 0); ic.Parent = ind

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(0, 26, 1, 0)
    tag.Position = UDim2.new(0, 10, 0, 0)
    tag.BackgroundTransparency = 1
    tag.Text = codeTag
    tag.TextColor3 = Theme.redSoft
    tag.Font = Enum.Font.Code
    tag.TextSize = 10
    tag.TextXAlignment = Enum.TextXAlignment.Center
    tag.Parent = btn

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(1, -38, 1, 0)
    label.Position = UDim2.new(0, 36, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Theme.sub
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.Text = name
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = btn

    TabButtons[name] = btn
    btn.MouseButton1Click:Connect(function()
        if not Unloaded then SelectTab(name) end
    end)

    if default then task.defer(function() SelectTab(name) end) end
    return container
end

local function MakeToggle(parent, name, default, callback)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Theme.row
    row.BackgroundTransparency = 0.35
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 8); rc.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -72, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(228, 228, 240)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.Text = name
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local swBg = Instance.new("Frame")
    swBg.Size = UDim2.new(0, 42, 0, 22)
    swBg.Position = UDim2.new(1, -54, 0, 8)
    swBg.BackgroundColor3 = Color3.fromRGB(44, 24, 32)
    swBg.Parent = row
    local swc = Instance.new("UICorner"); swc.CornerRadius = UDim.new(1, 0); swc.Parent = swBg

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = Color3.fromRGB(190, 170, 178)
    knob.Parent = swBg
    local knc = Instance.new("UICorner"); knc.CornerRadius = UDim.new(1, 0); knc.Parent = knob

    local state = default or false
    local obj = {}

    local function visual(v)
        if v then
            TweenService:Create(swBg, TweenInfo.new(0.15), { BackgroundColor3 = Theme.red }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), { Position = UDim2.new(1, -19, 0, 3), BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play()
        else
            TweenService:Create(swBg, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(44, 24, 32) }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), { Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = Color3.fromRGB(190, 170, 178) }):Play()
        end
    end

    function obj:Set(v, silent)
        state = v
        visual(v)
        if not silent and callback then callback(v) end
    end
    function obj:Get() return state end

    local downPos = nil
    local moved = false
    row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            downPos = input.Position
            moved = false
        end
    end)
    row.InputChanged:Connect(function(input)
        if downPos and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            if (input.Position - downPos).Magnitude > 10 then
                moved = true
            end
        end
    end)
    row.MouseButton1Click:Connect(function()
        if moved then moved = false; return end
        if not Unloaded then obj:Set(not state) end
    end)

    visual(state)
    return obj
end

local function MakeButton(parent, name, callback, isDanger)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = isDanger and Color3.fromRGB(95, 16, 32) or Color3.fromRGB(26, 12, 18)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = btn
    local st = Instance.new("UIStroke")
    st.Thickness = 1
    st.Color = isDanger and Theme.red or Theme.redDark
    st.Transparency = 0.4
    st.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Text = name
    lbl.Parent = btn

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = isDanger and Color3.fromRGB(130, 22, 44) or Color3.fromRGB(48, 20, 30)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = isDanger and Color3.fromRGB(95, 16, 32) or Color3.fromRGB(26, 12, 18)
        }):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        if not Unloaded then callback() end
    end)
    return btn
end

local function MakeParagraph(parent, title, content)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 64)
    frame.BackgroundColor3 = Theme.row
    frame.BackgroundTransparency = 0.4
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 8); fc.Parent = frame

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -20, 0, 18)
    t.Position = UDim2.new(0, 10, 0, 6)
    t.BackgroundTransparency = 1
    t.TextColor3 = Theme.redSoft
    t.Font = Enum.Font.GothamBold
    t.TextSize = 11
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = title
    t.Parent = frame

    local c = Instance.new("TextLabel")
    c.Size = UDim2.new(1, -20, 0, 34)
    c.Position = UDim2.new(0, 10, 0, 24)
    c.BackgroundTransparency = 1
    c.TextColor3 = Color3.fromRGB(175, 160, 168)
    c.Font = Enum.Font.GothamMedium
    c.TextSize = 10
    c.TextXAlignment = Enum.TextXAlignment.Left
    c.TextWrapped = true
    c.Text = content
    c.Parent = frame

    local obj = {}
    function obj:Set(newContent) c.Text = newContent end
    return obj
end

local function MakeSection(parent, name)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Theme.red
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = "// " .. name
    lbl.Parent = parent
    return lbl
end

local function MakeHint(parent, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundColor3 = Color3.fromRGB(18, 8, 12)
    lbl.BackgroundTransparency = 0.35
    lbl.BorderSizePixel = 0
    lbl.TextColor3 = Theme.sub
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.Text = "• " .. text
    lbl.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = lbl

    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 5)
    p.PaddingBottom = UDim.new(0, 5)
    p.PaddingLeft = UDim.new(0, 8)
    p.PaddingRight = UDim.new(0, 8)
    p.Parent = lbl
    return lbl
end

local function PlayOpenAnim()
    Window.Visible = true
    Window.Size = UDim2.new(0, 0, 0, 0)
    Window.Position = UDim2.new(0.5, 0, 0.5, 0)
    local tw = TweenService:Create(Window, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = WIN_FINAL_SIZE, Position = WIN_FINAL_POS
    })
    tw:Play()
end

local function AnimateToDock()
    if not Window.Visible then return end
    local tw = TweenService:Create(Window, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)
    })
    tw:Play()
    tw.Completed:Wait()
    Window.Visible = false
    Window.Size = WIN_FINAL_SIZE
    Window.Position = WIN_FINAL_POS
    MiniDock.Visible = true
end

local function RestoreFromDock()
    MiniDock.Visible = false
    PlayOpenAnim()
end

local function AnimateCloseWindow()
    if not Window.Visible then return end
    local tw = TweenService:Create(Window, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)
    })
    tw:Play()
    tw.Completed:Wait()
end

local function OpenConfirm()
    ConfirmOverlay.Visible = true
    ConfirmOverlay.BackgroundTransparency = 1
    TweenService:Create(ConfirmOverlay, TweenInfo.new(0.15), {BackgroundTransparency = 0.4}):Play()
    ConfirmBox.Size = UDim2.new(0, 260, 0, 130)
    TweenService:Create(ConfirmBox, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 300, 0, 150)
    }):Play()
end

local function CloseConfirm()
    ConfirmOverlay.Visible = false
end

CloseBtn.MouseButton1Click:Connect(function()
    if not Unloaded then OpenConfirm() end
end)
CBNo.MouseButton1Click:Connect(CloseConfirm)
MinBtn.MouseButton1Click:Connect(function()
    if not Unloaded then AnimateToDock() end
end)
MiniBtn.MouseButton1Click:Connect(function()
    if not Unloaded then RestoreFromDock() end
end)

local dragStartPos, dragStartMouse
Track(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if ConfirmOverlay.Visible then return end
        if input.Position.X >= Window.AbsolutePosition.X + Window.AbsoluteSize.X - 90 then return end
        dragStartPos = Window.Position
        dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
    end
end))
Track(UserInputService.InputChanged:Connect(function(input)
    if dragStartPos and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartMouse
        Window.Position = UDim2.new(dragStartPos.X.Scale, dragStartPos.X.Offset + delta.X, dragStartPos.Y.Scale, dragStartPos.Y.Offset + delta.Y)
    end
end))
Track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStartPos = nil
    end
end))

Track(RunService.RenderStepped:Connect(function(dt)
    for _, item in ipairs(ShimmerGradients) do
        item.gradient.Rotation = (item.gradient.Rotation + item.speed * dt) % 360
    end
end))

task.spawn(function()
    while not Unloaded and task.wait(1.2) do
        TweenService:Create(OnlineDot, TweenInfo.new(0.55), { BackgroundTransparency = 0.65 }):Play()
        TweenService:Create(OnlineLbl, TweenInfo.new(0.55), { TextTransparency = 0.45 }):Play()
        task.wait(0.55)
        TweenService:Create(OnlineDot, TweenInfo.new(0.55), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(OnlineLbl, TweenInfo.new(0.55), { TextTransparency = 0 }):Play()
    end
end)

local ESPTab = CreateTab("ESP", "01", true)
local HitboxTab = CreateTab("HITBOX", "02")
local HackTab = CreateTab("HACKS", "03")
local VisualTab = CreateTab("ВИЗУАЛ", "04")
local RadioTab = CreateTab("РАЦИЯ", "05")
local TeamsTab = CreateTab("КОМАНДЫ", "06")
local WLTab = CreateTab("WHITELIST", "07")
local ChatTab = CreateTab("ЧАТ", "08")
local FarmTab = CreateTab("АВТОФАРМ", "09")
local ExtraTab = CreateTab("ДОПОЛНИТЕЛЬНОЕ", "10")
local FClassTab = CreateTab("F CLASS", "11")
local TimersTab = CreateTab("ПОКАЗАТЕЛИ", "12")
local SettingsTab = CreateTab("НАСТРОЙКИ", "13")

PlayOpenAnim()
MakeSection(ESPTab, "ESP (WALLHACK)")
MakeToggle(ESPTab, "ESP (обводка + ник)", true, function(v)
    Config.ESP_Enabled = v
end)
MakeHint(ESPTab, "ESP: обводка модели игрока цветом его команды + ник с названием команды над головой. Видно сквозь стены (Highlight AlwaysOnTop). Отключается для союзников, игроков из Whitelist и тех, кто вне зоны стриминга.")

local ESP_Cache = {}
local ESP_Folder = Instance.new("Folder")
ESP_Folder.Name = "XVirusESP"
ESP_Folder.Parent = Workspace

local function CreateESP(player)
    if player == LocalPlayer then return end
    local highlight = Instance.new("Highlight")
    highlight.FillTransparency = 1
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = ESP_Folder

    local nameText = nil
    if Drawing then
        nameText = Drawing.new("Text")
        nameText.Size = 15; nameText.Center = true; nameText.Outline = true; nameText.Visible = false
    end

    ESP_Cache[player] = { Highlight = highlight, NameText = nameText, Conn = nil }

    ESP_Cache[player].Conn = Track(RunService.RenderStepped:Connect(function()
        if Unloaded then return end
        local cache = ESP_Cache[player]
        if not cache then return end
        local char = player.Character
        local loaded = char and char.Parent ~= nil
        local humanoid = loaded and char:FindFirstChildOfClass("Humanoid") or nil

        if not Config.ESP_Enabled or not loaded or not humanoid or humanoid.Health <= 0 then
            highlight.Enabled = false; if nameText then nameText.Visible = false end; return
        end
        if not IsEnemy(player) then
            highlight.Enabled = false; if nameText then nameText.Visible = false end; return
        end
        local head = char:FindFirstChild("Head")
        if not head then highlight.Enabled = false; if nameText then nameText.Visible = false end; return end

        highlight.Adornee = char
        highlight.Enabled = true
        local teamColor = player.Team and player.Team.TeamColor.Color or Color3.fromRGB(255,255,255)
        highlight.OutlineColor = teamColor

        if nameText then
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 3, 0))
            if onScreen then
                nameText.Visible = true
                nameText.Position = Vector2.new(pos.X, pos.Y)
                nameText.Color = teamColor
                local teamName = player.Team and player.Team.Name or "No Team"
                nameText.Text = player.Name .. " [" .. teamName .. "]"
            else
                nameText.Visible = false
            end
        end
    end))
end

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Track(Players.PlayerAdded:Connect(CreateESP))
Track(Players.PlayerRemoving:Connect(function(player)
    if ESP_Cache[player] then
        if ESP_Cache[player].Highlight then ESP_Cache[player].Highlight:Destroy() end
        if ESP_Cache[player].NameText then ESP_Cache[player].NameText:Remove() end
        if ESP_Cache[player].Conn then ESP_Cache[player].Conn:Disconnect() end
        ESP_Cache[player] = nil
    end
end))

local OriginalData = {}

local function ResetHitbox(player)
    if OriginalData[player] then
        local d = OriginalData[player]
        if d.Head and d.Head.Parent then
            d.Head.Size = d.HeadSize; d.Head.Transparency = d.HeadTransparency; d.Head.Color = d.HeadColor
        end
        if d.HelmetHandle and d.HelmetHandle.Parent then
            d.HelmetHandle.Size = d.HelmetSize; d.HelmetHandle.Transparency = d.HelmetTransparency
        end
        OriginalData[player] = nil
    end
end

local function ResetAllHitbox()
    for p, _ in pairs(OriginalData) do ResetHitbox(p) end
end

local function IsVisible(character, targetPart)
    local parts = Camera:GetPartsObscuringTarget({targetPart.Position}, {LocalPlayer.Character, character})
    return #parts == 0
end

local function GetHelmetHandle(character)
    local protection = character:FindFirstChild("Protection")
    if protection and protection:IsA("Accessory") then
        local handle = protection:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then return handle end
    end
    for _, obj in ipairs(character:GetChildren()) do
        if obj:IsA("Accessory") then
            local handle = obj:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") then return handle end
        end
    end
    return nil
end

local helmetEnabled = true
local noHelmetEnabled = false
local HelmetToggle, NoHelmetToggle

local function UpdateHitboxEnabled()
    Config.Hitbox_Enabled = helmetEnabled or noHelmetEnabled
    if not Config.Hitbox_Enabled then
        ResetAllHitbox()
    end
end

MakeSection(HitboxTab, "HITBOX MODE")

HelmetToggle = MakeToggle(HitboxTab, "Hitbox (Шлем)", true, function(v)
    helmetEnabled = v
    if v then
        Config.HelmetMode = "helmet"
        if noHelmetEnabled then
            noHelmetEnabled = false
            if NoHelmetToggle then pcall(function() NoHelmetToggle:Set(false, true) end) end
        end
    end
    UpdateHitboxEnabled()
end)
MakeHint(HitboxTab, "Хитбокс раздувает голову (куб 10x10x10) и невидимый шлем (10.5x10.5x10.5). Пуля сначала врезается в шлем (снимает броню), потом в голову. Wall Check: если цель за стеной — хитбокс выключается.")

NoHelmetToggle = MakeToggle(HitboxTab, "Hitbox (NO Шлем)", false, function(v)
    noHelmetEnabled = v
    if v then
        Config.HelmetMode = "nohelmet"
        if helmetEnabled then
            helmetEnabled = false
            if HelmetToggle then pcall(function() HelmetToggle:Set(false, true) end) end
        end
    end
    UpdateHitboxEnabled()
end)
MakeHint(HitboxTab, "Хитбокс раздувает ТОЛЬКО голову. Шлем не трогается — урон идёт сразу в голову, броня не защищает. ОПАСНО: игроки заметят, что ты не снимаешь шлем первым выстрелом.")

Track(RunService.RenderStepped:Connect(function()
    if Unloaded or not Config.Hitbox_Enabled then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")

        if not IsEnemy(player) or not char or not head or not humanoid or humanoid.Health <= 0 then
            ResetHitbox(player); continue
        end
        if not IsVisible(char, head) then ResetHitbox(player); continue end

        local helmetHandle = GetHelmetHandle(char)
        if not OriginalData[player] then
            OriginalData[player] = {
                Head = head, HeadSize = head.Size, HeadTransparency = head.Transparency, HeadColor = head.Color,
                HelmetHandle = helmetHandle, HelmetSize = helmetHandle and helmetHandle.Size or nil,
                HelmetTransparency = helmetHandle and helmetHandle.Transparency or nil
            }
        end
        local data = OriginalData[player]
        local teamColor = player.Team and player.Team.TeamColor.Color or Color3.fromRGB(255,255,255)

        head.Size = Vector3.new(Config.HITBOX_SIZE, Config.HITBOX_SIZE, Config.HITBOX_SIZE)
        head.Transparency = Config.CUBE_TRANSPARENCY
        head.Color = teamColor

        if data.HelmetHandle and data.HelmetHandle.Parent then
            if Config.HelmetMode == "helmet" then
                data.HelmetHandle.Size = Vector3.new(Config.HITBOX_SIZE + 0.5, Config.HITBOX_SIZE + 0.5, Config.HITBOX_SIZE + 0.5)
                data.HelmetHandle.Transparency = 1
            else
                if data.HelmetHandle.Size ~= data.HelmetSize or data.HelmetHandle.Transparency ~= data.HelmetTransparency then
                    data.HelmetHandle.Size = data.HelmetSize
                    data.HelmetHandle.Transparency = data.HelmetTransparency
                end
            end
        end
    end
end))

Track(LocalPlayer.CharacterAdded:Connect(function()
    for p, _ in pairs(OriginalData) do ResetHitbox(p) end
end))

Track(Players.PlayerRemoving:Connect(function(player)
    ResetHitbox(player)
end))

MakeSection(VisualTab, "VISUAL ENGINE")
MakeToggle(VisualTab, "Fullbright", false, function(v)
    Config.Fullbright_Enabled = v
    SetFullbright(v)
end)
MakeHint(VisualTab, "Делает карту яркой: полдень, нет тумана, теней и тёмных углов. Полезно в тёмных коридорах и бункерах.")
MakeSection(RadioTab, "RADIO FREQUENCY")
MakeHint(RadioTab, "Быстрое открытие/закрытие рации через виртуальное нажатие клавиш F3 (BBL) и F4 (COR).")

local function PressKey(keyCode)
    VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
end

MakeButton(RadioTab, "BBL РАЦИЯ [F3]", function() PressKey(Enum.KeyCode.F3) end)
MakeHint(RadioTab, "Имитирует нажатие F3 — открывает/закрывает рацию BBL (Безопасность Фонда).")

MakeButton(RadioTab, "COR РАЦИЯ [F4]", function() PressKey(Enum.KeyCode.F4) end, false)
MakeHint(RadioTab, "Имитирует нажатие F4 — открывает/закрывает рацию C.o.R. (Хаос).")

MakeSection(TeamsTab, "TEAM OVERRIDES")
MakeHint(TeamsTab, "Клик по команде включает ESP/Hitbox на всех её игроках — даже если по логике игры они союзники. Авто-галочки выставляются по твоей стороне. Ручные правки сохраняются.")

for _, teamName in ipairs(AllTeams) do
    local toggle = MakeToggle(TeamsTab, teamName, false, function(v)
        if not isUpdatingUI then
            ManualOverrides[teamName] = v
        end
    end)
    TeamToggles[teamName] = toggle
end

task.spawn(function() task.wait(0.5); if not Unloaded then UpdateTeamUI() end end)
Track(LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
    if not Unloaded then UpdateTeamUI() end
end))

local WLGui = nil
local WLPlayersList = nil
local WLList = nil
local WLToggle = nil
local lastWLSig = ""

local function CloseWLGui()
    Config.WhitelistOpen = false
    if WLToggle then pcall(function() WLToggle:Set(false, true) end) end
    if WLGui then WLGui:Destroy(); WLGui = nil end
    WLPlayersList = nil
    WLList = nil
    lastWLSig = ""
end

local function RefreshWhitelistUI(force)
    if not WLGui or not WLPlayersList or not WLList then return end
    local sigParts = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(sigParts, p.Name) end
    end
    for name, _ in pairs(Config.Whitelist) do table.insert(sigParts, "WL:" .. name) end
    table.sort(sigParts)
    local sig = table.concat(sigParts, ",")
    if not force and sig == lastWLSig then return end
    lastWLSig = sig

    for _, ch in ipairs(WLPlayersList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    for _, ch in ipairs(WLList:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end

    local i = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and not Config.Whitelist[p.Name] then
            i = i + 1
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, -8, 0, 26)
            b.Position = UDim2.new(0, 4, 0, (i - 1) * 28)
            b.BackgroundColor3 = Color3.fromRGB(22, 10, 16)
            b.TextColor3 = Color3.fromRGB(225, 215, 220)
            b.TextSize = 11
            b.Font = Enum.Font.GothamMedium
            b.Text = "  " .. p.Name
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Parent = WLPlayersList
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
            b.MouseButton1Click:Connect(function()
                Config.Whitelist[p.Name] = true
                RefreshWhitelistUI(true)
            end)
        end
    end
    WLPlayersList.CanvasSize = UDim2.new(0, 0, 0, math.max(0, i * 28))

    local j = 0
    for name, _ in pairs(Config.Whitelist) do
        j = j + 1
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 26)
        row.Position = UDim2.new(0, 4, 0, (j - 1) * 28)
        row.BackgroundColor3 = Color3.fromRGB(42, 12, 20)
        row.Parent = WLList
        local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = row

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -32, 1, 0)
        nameLbl.Position = UDim2.new(0, 8, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.TextColor3 = Color3.fromRGB(255, 180, 190)
        nameLbl.TextSize = 11
        nameLbl.Font = Enum.Font.GothamMedium
        nameLbl.Text = name
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Parent = row

        local xBtn = Instance.new("TextButton")
        xBtn.Size = UDim2.new(0, 22, 0, 22)
        xBtn.Position = UDim2.new(1, -25, 0, 2)
        xBtn.BackgroundColor3 = Color3.fromRGB(120, 22, 38)
        xBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        xBtn.Font = Enum.Font.GothamBlack
        xBtn.TextSize = 11
        xBtn.Text = "X"
        xBtn.Parent = row
        local xc = Instance.new("UICorner"); xc.CornerRadius = UDim.new(0, 6); xc.Parent = xBtn
        xBtn.MouseButton1Click:Connect(function()
            Config.Whitelist[name] = nil
            RefreshWhitelistUI(true)
        end)
    end
    WLList.CanvasSize = UDim2.new(0, 0, 0, math.max(0, j * 28))
end

local function CreateWLGui()
    if WLGui then return end
    WLGui = Instance.new("ScreenGui")
    WLGui.Name = "XVirusWhitelist"
    WLGui.Parent = CoreGui
    WLGui.ResetOnSpawn = false
    WLGui.IgnoreGuiInset = true
    WLGui.DisplayOrder = 10

    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 540, 0, 310)
    f.Position = UDim2.new(0.5, -270, 0.5, -155)
    f.BackgroundColor3 = Theme.bg
    f.Parent = WLGui
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 14); fc.Parent = f
    local fs = Instance.new("UIStroke")
    fs.Thickness = 1.6; fs.Transparency = 0.1; fs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; fs.Parent = f
    local fsg = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 120, 0); fsg.Parent = fs

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -50, 0, 28)
    title.Position = UDim2.new(0, 12, 0, 8)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 14
    title.Text = "WHITELIST CONTROL"
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = f

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 26, 0, 26)
    closeBtn.Position = UDim2.new(1, -34, 0, 8)
    closeBtn.BackgroundColor3 = Color3.fromRGB(110, 20, 34)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.TextSize = 12
    closeBtn.Text = "X"
    closeBtn.ZIndex = 5
    closeBtn.Active = true
    closeBtn.Parent = f
    local clc = Instance.new("UICorner"); clc.CornerRadius = UDim.new(0, 6); clc.Parent = closeBtn
    closeBtn.MouseButton1Click:Connect(function()
        CloseWLGui()
    end)

    local leftLbl = Instance.new("TextLabel")
    leftLbl.Size = UDim2.new(0.5, -15, 0, 18)
    leftLbl.Position = UDim2.new(0, 12, 0, 38)
    leftLbl.BackgroundTransparency = 1
    leftLbl.TextColor3 = Theme.green
    leftLbl.TextSize = 10
    leftLbl.Font = Enum.Font.Code
    leftLbl.Text = "SERVER PLAYERS"
    leftLbl.TextXAlignment = Enum.TextXAlignment.Left
    leftLbl.Parent = f

    local rightLbl = Instance.new("TextLabel")
    rightLbl.Size = UDim2.new(0.5, -15, 0, 18)
    rightLbl.Position = UDim2.new(0.5, 5, 0, 38)
    rightLbl.BackgroundTransparency = 1
    rightLbl.TextColor3 = Theme.redSoft
    rightLbl.TextSize = 10
    rightLbl.Font = Enum.Font.Code
    rightLbl.Text = "IGNORED / WHITELIST"
    rightLbl.TextXAlignment = Enum.TextXAlignment.Left
    rightLbl.Parent = f

    WLPlayersList = Instance.new("ScrollingFrame")
    WLPlayersList.Size = UDim2.new(0.5, -15, 1, -70)
    WLPlayersList.Position = UDim2.new(0, 10, 0, 60)
    WLPlayersList.BackgroundColor3 = Color3.fromRGB(16, 8, 12)
    WLPlayersList.BackgroundTransparency = 0.35
    WLPlayersList.BorderSizePixel = 0
    WLPlayersList.ScrollBarThickness = 3
    WLPlayersList.ScrollBarImageColor3 = Theme.red
    WLPlayersList.CanvasSize = UDim2.new(0, 0, 0, 0)
    WLPlayersList.Parent = f
    local lc = Instance.new("UICorner"); lc.CornerRadius = UDim.new(0, 8); lc.Parent = WLPlayersList

    WLList = Instance.new("ScrollingFrame")
    WLList.Size = UDim2.new(0.5, -15, 1, -70)
    WLList.Position = UDim2.new(0.5, 5, 0, 60)
    WLList.BackgroundColor3 = Color3.fromRGB(16, 8, 12)
    WLList.BackgroundTransparency = 0.35
    WLList.BorderSizePixel = 0
    WLList.ScrollBarThickness = 3
    WLList.ScrollBarImageColor3 = Theme.red
    WLList.CanvasSize = UDim2.new(0, 0, 0, 0)
    WLList.Parent = f
    local rc2 = Instance.new("UICorner"); rc2.CornerRadius = UDim.new(0, 8); rc2.Parent = WLList

    RefreshWhitelistUI(true)
end

WLToggle = MakeToggle(WLTab, "Показать окно Whitelist", false, function(v) Config.WhitelistOpen = v end)
MakeHint(WLTab, "Открывает окно Whitelist: слева все игроки на сервере, клик — добавить. Справа активный белый список, крестик — убрать. Игроки из Whitelist не получают ESP/Hitbox. Закрыть окно — крестиком в его правом верхнем углу.")
MakeParagraph(WLTab, "WHITELIST SYSTEM",
    "Белый список = исключения. На этих игроков не действует ESP и хитбокс.")

task.spawn(function()
    while not Unloaded and task.wait(1) do
        if Config.WhitelistOpen then
            if not WLGui then CreateWLGui() end
            RefreshWhitelistUI(false)
        else
            if WLGui then CloseWLGui() end
        end
    end
end)

local ChatUI = nil
local ChatModes = {
    { key = "/me", label = "/me", hint = "Твоё действие от первого лица. Пример: /me осмотрел шкаф." },
    { key = "/do", label = "/do", hint = "Действие без привязки к персонажу. Пример: /do дверь медленно скрипнула." },
    { key = "/try", label = "/try", hint = "Попытка с исходом (удачно/неудачно). Пример: /try взломал замок." },
    { key = "/b", label = "/b", hint = "Вне-ролевое (OOC) сообщение." },
    { key = "CHAT", label = "Chat", hint = "Обычный чат. Видно только рядом или через рацию." },
}
local currentMode = 1

local function SendRawMessage(fullText)
    if not fullText or fullText == "" then return false end
    local success = false
    pcall(function()
        local TCS = game:GetService("TextChatService")
        if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TCS:FindFirstChild("TextChannels")
            if channels then
                local general = channels:FindFirstChild("RBXGeneral")
                if general then general:SendAsync(fullText); success = true end
            end
        end
    end)
    if not success then
        pcall(function()
            local Chat = game:GetService("Chat")
            if LocalPlayer.Character then
                local head = LocalPlayer.Character:FindFirstChild("Head")
                if head then Chat:Chat(head, fullText, Enum.ChatColor.White); success = true end
            end
        end)
    end
    return success
end

local function CreateChatUI()
    if ChatUI or Unloaded then return end
    ChatUI = Instance.new("ScreenGui")
    ChatUI.Name = "XVirusChat"
    ChatUI.Parent = CoreGui
    ChatUI.ResetOnSpawn = false
    ChatUI.IgnoreGuiInset = true
    ChatUI.DisplayOrder = 5

    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.new(0, 52, 0, 52)
    openBtn.Position = UDim2.new(1, -64, 0, 56)
    openBtn.BackgroundColor3 = Color3.fromRGB(14, 5, 9)
    openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    openBtn.Font = Enum.Font.GothamBlack
    openBtn.TextSize = 11
    openBtn.Text = "ЧАТ"
    openBtn.Parent = ChatUI
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = openBtn
    local st = Instance.new("UIStroke"); st.Thickness = 1.5; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = openBtn
    local sg = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 120, 0); sg.Parent = st

    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(0, 410, 0, 118)
    inputFrame.Position = UDim2.new(0.5, -205, 1, -160)
    inputFrame.BackgroundColor3 = Theme.bg
    inputFrame.Visible = false
    inputFrame.Parent = ChatUI
    local ifc = Instance.new("UICorner"); ifc.CornerRadius = UDim.new(0, 10); ifc.Parent = inputFrame
    local ifs = Instance.new("UIStroke"); ifs.Thickness = 1.4; ifs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; ifs.Parent = inputFrame
    local ifsg = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 100, 0); ifsg.Parent = ifs

    local modeBar = Instance.new("Frame")
    modeBar.Size = UDim2.new(1, -40, 0, 22)
    modeBar.Position = UDim2.new(0, 6, 0, 6)
    modeBar.BackgroundTransparency = 1
    modeBar.Parent = inputFrame

    local modeBarLayout = Instance.new("UIListLayout")
    modeBarLayout.FillDirection = Enum.FillDirection.Horizontal
    modeBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
    modeBarLayout.Padding = UDim.new(0, 3)
    modeBarLayout.Parent = modeBar

    local modeButtons = {}
    for i, mode in ipairs(ChatModes) do
        local mbtn = Instance.new("TextButton")
        mbtn.Name = "Mode_" .. mode.key
        mbtn.Size = UDim2.new(0, 64, 1, 0)
        mbtn.BackgroundColor3 = Color3.fromRGB(30, 14, 20)
        mbtn.TextColor3 = Color3.fromRGB(190, 170, 178)
        mbtn.TextSize = 11
        mbtn.Font = Enum.Font.GothamBold
        mbtn.Text = mode.label
        mbtn.AutoButtonColor = false
        mbtn.LayoutOrder = i
        mbtn.Parent = modeBar
        local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 5); mc.Parent = mbtn
        modeButtons[i] = mbtn
    end

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -90, 0, 30)
    textBox.Position = UDim2.new(0, 6, 0, 34)
    textBox.BackgroundColor3 = Color3.fromRGB(24, 12, 18)
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.PlaceholderText = "Текст сообщения..."
    textBox.PlaceholderColor3 = Color3.fromRGB(120, 100, 108)
    textBox.Text = ""
    textBox.TextSize = 13
    textBox.Font = Enum.Font.GothamMedium
    textBox.ClearTextOnFocus = false
    textBox.Parent = inputFrame
    local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 6); tbc.Parent = textBox

    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0, 70, 0, 30)
    sendBtn.Position = UDim2.new(1, -76, 0, 34)
    sendBtn.BackgroundColor3 = Color3.fromRGB(22, 110, 72)
    sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sendBtn.Text = "SEND"
    sendBtn.TextSize = 11
    sendBtn.Font = Enum.Font.GothamBlack
    sendBtn.Parent = inputFrame
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 6); sbc.Parent = sendBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -30, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(105, 20, 36)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "X"
    closeBtn.TextSize = 11
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.Parent = inputFrame
    local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 6); cbc.Parent = closeBtn

    local hintLbl = Instance.new("TextLabel")
    hintLbl.Size = UDim2.new(1, -12, 0, 42)
    hintLbl.Position = UDim2.new(0, 6, 0, 68)
    hintLbl.BackgroundColor3 = Color3.fromRGB(18, 8, 12)
    hintLbl.BackgroundTransparency = 0.35
    hintLbl.TextColor3 = Theme.sub
    hintLbl.Font = Enum.Font.GothamMedium
    hintLbl.TextSize = 10
    hintLbl.TextWrapped = true
    hintLbl.TextXAlignment = Enum.TextXAlignment.Left
    hintLbl.TextYAlignment = Enum.TextYAlignment.Top
    hintLbl.Text = ""
    hintLbl.Parent = inputFrame
    local hlc = Instance.new("UICorner"); hlc.CornerRadius = UDim.new(0, 6); hlc.Parent = hintLbl
    local hlp = Instance.new("UIPadding")
    hlp.PaddingTop = UDim.new(0, 4); hlp.PaddingBottom = UDim.new(0, 4)
    hlp.PaddingLeft = UDim.new(0, 8); hlp.PaddingRight = UDim.new(0, 8)
    hlp.Parent = hintLbl

    local function RefreshModes()
        for i, btn in ipairs(modeButtons) do
            if i == currentMode then
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.red, TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
            else
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(30, 14, 20), TextColor3 = Color3.fromRGB(190, 170, 178) }):Play()
            end
        end
        hintLbl.Text = ChatModes[currentMode].hint
    end

    for i, btn in ipairs(modeButtons) do
        btn.MouseButton1Click:Connect(function()
            currentMode = i
            RefreshModes()
        end)
    end
    RefreshModes()

    local function CloseInput()
        pcall(function() textBox:ReleaseFocus() end)
        inputFrame.Visible = false
        textBox.Text = ""
    end
    local function SendAndClose()
        local text = textBox.Text
        if text and text ~= "" then
            local mode = ChatModes[currentMode]
            if mode.key == "CHAT" then
                SendRawMessage(text)
            else
                SendRawMessage(mode.key .. " " .. text)
            end
        end
        CloseInput()
    end
    openBtn.MouseButton1Click:Connect(function()
        inputFrame.Visible = not inputFrame.Visible
        if inputFrame.Visible then
            task.wait()
            pcall(function() textBox:CaptureFocus() end)
        else CloseInput() end
    end)
    sendBtn.MouseButton1Click:Connect(SendAndClose)
    closeBtn.MouseButton1Click:Connect(CloseInput)
    textBox.FocusLost:Connect(function(enterPressed) if enterPressed then SendAndClose() end end)
end

MakeToggle(ChatTab, "Показать кнопку чата на экране", false, function(v)
    if v then CreateChatUI()
    else if ChatUI then ChatUI:Destroy(); ChatUI = nil end end
end)
MakeHint(ChatTab, "Круглая кнопка «ЧАТ» справа сверху экрана. Клик — открывает окно ввода. Вверху — выбор команды: /me, /do, /try, /b или Chat. Обычный Chat видят только рядом или в рации.")

MakeParagraph(ChatTab, "ЧТО ДЕЛАЕТ КАЖДАЯ КОМАНДА",
    "/me — действие от твоего персонажа. /do — событие в мире. /try — попытка с исходом. /b — вне-ролевое (OOC). Chat — обычное сообщение без команды.")
local function Notify(title, text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title, Text = text, Duration = duration or 5
        })
    end)
end

local FarmUI = nil
local FarmLabels = {}
local FarmToggle = nil
local isSettingToggle = false

local function IsAdmin(name)
    for _, a in ipairs(Config.AdminNames) do
        if name == a then return true end
    end
    return false
end

local function GetAdminsOnServer()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if IsAdmin(p.Name) then table.insert(list, p.Name) end
    end
    return list
end

local function KickForAdmin(name)
    print("[X-VIRUS] ADMIN DETECTED: " .. tostring(name))
    pcall(function() LocalPlayer:Kick("anti ban") end)
    task.wait(0.2)
    pcall(function() game:Shutdown() end)
end

local function CreateFarmUI()
    if FarmUI or Unloaded then return end
    FarmUI = Instance.new("ScreenGui")
    FarmUI.Name = "XVirusFarm"
    FarmUI.Parent = CoreGui
    FarmUI.ResetOnSpawn = false
    FarmUI.IgnoreGuiInset = true
    FarmUI.DisplayOrder = 4

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 190, 0, 108)
    frame.Position = UDim2.new(1, -202, 0.5, -54)
    frame.BackgroundColor3 = Color3.fromRGB(10, 4, 7)
    frame.BackgroundTransparency = 0.45
    frame.Active = false
    frame.Parent = FarmUI
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 10); fc.Parent = frame
    local fs = Instance.new("UIStroke"); fs.Thickness = 1.3; fs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; fs.Parent = frame
    local fsg = MakeGradient({Theme.green, Theme.redSoft, Theme.green}, 90, 0)
    fsg.Parent = fs

    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, -12, 0, 20)
    h.Position = UDim2.new(0, 6, 0, 4)
    h.BackgroundTransparency = 1
    h.TextColor3 = Theme.green
    h.Text = "FARM MONITOR"
    h.TextSize = 11
    h.Font = Enum.Font.Code
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = frame

    local nowLbl = Instance.new("TextLabel")
    nowLbl.Size = UDim2.new(1, -12, 0, 18)
    nowLbl.Position = UDim2.new(0, 6, 0, 26)
    nowLbl.BackgroundTransparency = 1
    nowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nowLbl.TextSize = 11
    nowLbl.Font = Enum.Font.GothamBold
    nowLbl.TextXAlignment = Enum.TextXAlignment.Left
    nowLbl.Text = "NOW: ..."
    nowLbl.Parent = frame

    local beforeLbl = Instance.new("TextLabel")
    beforeLbl.Size = UDim2.new(1, -12, 0, 18)
    beforeLbl.Position = UDim2.new(0, 6, 0, 46)
    beforeLbl.BackgroundTransparency = 1
    beforeLbl.TextColor3 = Theme.sub
    beforeLbl.TextSize = 11
    beforeLbl.Font = Enum.Font.GothamMedium
    beforeLbl.TextXAlignment = Enum.TextXAlignment.Left
    beforeLbl.Text = "START: ..."
    beforeLbl.Parent = frame

    local gainedLbl = Instance.new("TextLabel")
    gainedLbl.Size = UDim2.new(1, -12, 0, 18)
    gainedLbl.Position = UDim2.new(0, 6, 0, 66)
    gainedLbl.BackgroundTransparency = 1
    gainedLbl.TextColor3 = Theme.green
    gainedLbl.TextSize = 11
    gainedLbl.Font = Enum.Font.GothamBold
    gainedLbl.TextXAlignment = Enum.TextXAlignment.Left
    gainedLbl.Text = "EARNED: 0"
    gainedLbl.Parent = frame

    FarmLabels.Now = nowLbl
    FarmLabels.Before = beforeLbl
    FarmLabels.Gained = gainedLbl
end

local function DestroyFarmUI()
    if FarmUI then FarmUI:Destroy(); FarmUI = nil end
    FarmLabels = {}
end

local function StartFarm()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not Config.FarmSavedPos then Config.FarmSavedPos = hrp.CFrame end

    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            if not Config.FarmSavedParts[obj] then
                Config.FarmSavedParts[obj] = { Transparency = obj.Transparency, CanCollide = obj.CanCollide, Anchored = obj.Anchored }
            end
            obj.Transparency = 1
            obj.CanCollide = false
            obj.Anchored = true
        end
    end
    hrp.CFrame = CFrame.new(Config.FarmPos)

    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local mins = ls and ls:FindFirstChild("Minutes")
    if mins then Config.MinutesBeforeFarm = mins.Value end
    CreateFarmUI()
end

local function StopFarm()
    local char = LocalPlayer.Character
    if char then
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BasePart") and Config.FarmSavedParts[obj] then
                local s = Config.FarmSavedParts[obj]
                obj.Transparency = s.Transparency
                obj.CanCollide = s.CanCollide
                obj.Anchored = s.Anchored
            end
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and Config.FarmSavedPos then hrp.CFrame = Config.FarmSavedPos end
    end
    Config.FarmSavedParts = {}
    Config.FarmSavedPos = nil
    Config.MinutesBeforeFarm = 0
    DestroyFarmUI()
end

FarmToggle = MakeToggle(FarmTab, "Автофарм минут (невидимый)", false, function(v)
    if isSettingToggle or Unloaded then return end
    if v then
        local admins = GetAdminsOnServer()
        if #admins > 0 then
            local shown = admins
            if #shown > 5 then
                shown = {}
                for i = 1, 5 do table.insert(shown, admins[i]) end
                table.insert(shown, "...+" .. (#admins - 5))
            end
            Notify("НЕЛЬЗЯ ВКЛЮЧИТЬ", #admins .. " админ(ов): " .. table.concat(shown, ", "), 10)
            isSettingToggle = true
            task.wait(0.05)
            if FarmToggle then pcall(function() FarmToggle:Set(false, true) end) end
            isSettingToggle = false
            Config.AutoFarm_Enabled = false
            return
        end
        Config.AutoFarm_Enabled = true
        Notify("АВТОФАРМ ЗАПУЩЕН", "Админов нет. Персонаж скрыт.", 5)
        StartFarm()
    else
        Config.AutoFarm_Enabled = false
        StopFarm()
        Notify("АВТОФАРМ ВЫКЛЮЧЕН", "Персонаж возвращён.", 5)
    end
end)
MakeHint(FarmTab, "Невидимый фарм минут. Персонаж улетает на (0, -15000, 0), становится Anchored и Transparency=1 — даже :view от HD Admin не найдёт. Включить нельзя, если на сервере есть админ. При заходе админа — Kick('anti ban') + выход.")

Track(Players.PlayerAdded:Connect(function(player)
    if Config.AutoFarm_Enabled and IsAdmin(player.Name) then KickForAdmin(player.Name) end
end))

Track(LocalPlayer.CharacterAdded:Connect(function()
    if Config.AutoFarm_Enabled and not Unloaded then
        task.wait(1)
        Config.FarmSavedPos = nil
        Config.FarmSavedParts = {}
        StartFarm()
    end
end))

task.spawn(function()
    while not Unloaded and task.wait(1) do
        if Config.AutoFarm_Enabled and FarmLabels.Now then
            local ls = LocalPlayer:FindFirstChild("leaderstats")
            local mins = ls and ls:FindFirstChild("Minutes")
            if mins then
                local cur = mins.Value
                local before = Config.MinutesBeforeFarm
                FarmLabels.Now.Text = "NOW: " .. tostring(cur)
                FarmLabels.Before.Text = "START: " .. tostring(before)
                FarmLabels.Gained.Text = "EARNED: " .. tostring(cur - before)
            end
        end
    end
end)

MakeSection(FClassTab, "F CLASS AUTO CRAFT")

local CraftState = { Running = false, Cancelled = false, Thread = nil }

local FCLASS_CONFIG = {
    AFTER_OPEN = 0.5,
    AFTER_DRAG = 0.5,
    HAMMER_WAIT = 4.3,
    AFTER_G4 = 5.0,
    AFTER_BOX = 1.2,
    SHELF_WAIT = 1.0,
    BOX_CD = 3.0,
    GUI_CLOSE_TIMEOUT = 8,
    MAX_BOXES = 45,
    MAX_FAILS = 3,
}

local function CraftLog(s) print("[FCLASS] " .. tostring(s)) end

local function GetCraftCounter()
    local WB = Workspace:FindFirstChild("workbench_box")
    if not WB then return nil, nil end
    local shelf = WB:FindFirstChild("Part_Prox_Sclad")
    local prompt = shelf and shelf:FindFirstChild("ProximityPrompt")
    if not prompt then return nil, nil end
    local t = prompt.ActionText
    if not t then return nil, nil end
    local c, m = t:match("(%d+)/(%d+)")
    return tonumber(c), tonumber(m)
end

local function IsNearWorkbench()
    local WB = Workspace:FindFirstChild("workbench_box")
    if not WB then return false, nil end
    local partProx = WB:FindFirstChild("Part_Prox")
    if not partProx then return false, nil end
    local ch = LocalPlayer.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return false, nil end
    return (hrp.Position - partProx.Position).Magnitude <= 10, WB
end

local function UnfreezeChar()
    local ch = LocalPlayer.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        hum.JumpHeight = 7.2
        hum.PlatformStand = false
        hum.Sit = false
    end
    for _, p in ipairs(ch:GetDescendants()) do
        if p:IsA("BasePart") and p.Anchored then p.Anchored = false end
    end
end

local function CraftFirePrompt(prompt, waitSec)
    if not prompt then return end
    local o = prompt.HoldDuration
    prompt.HoldDuration = 0
    pcall(fireproximityprompt, prompt)
    task.wait(waitSec or 0.4)
    pcall(function() prompt.HoldDuration = o end)
end

local function CraftFindGui()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    for _, ch in ipairs(pg:GetChildren()) do
        if ch:IsA("ScreenGui") and ch.Name == "Boxs_Fclass" and ch.Enabled then
            return ch
        end
    end
    return nil
end

local function CraftFindBox()
    local ch = LocalPlayer.Character
    if ch then
        for _, t in ipairs(ch:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                if n:find("box") or n:find("crate") or n:find("короб") then
                    return "Character/" .. t.Name
                end
            end
        end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                if n:find("box") or n:find("crate") or n:find("короб") then
                    return "Backpack/" .. t.Name
                end
            end
        end
    end
    return nil
end

local function CraftProcessOneBox(WB)
    local SPrompt = WB.Part_Prox:FindFirstChild("ProximityPrompt")
    local ShelfPart = WB:FindFirstChild("Part_Prox_Sclad")
    local ShelfPrompt = ShelfPart and ShelfPart:FindFirstChild("ProximityPrompt")
    if not SPrompt or not ShelfPrompt then return false end

    CraftFirePrompt(SPrompt, 0.4)
    local gui = nil
    local t = 0
    repeat
        task.wait(0.1); t = t + 0.1
        gui = CraftFindGui()
    until gui or t > 4
    if not gui then CraftLog("GUI не открылась"); return false end
    CraftLog("GUI открыта")
    task.wait(FCLASS_CONFIG.AFTER_OPEN)

    local up = gui:FindFirstChild("box_up")
    local dn = gui:FindFirstChild("box_down")
    local gv = gui:FindFirstChild("Gvozdi_Frame")
    if not (up and dn and gv) then CraftLog("нет частей GUI"); return false end

    up.Position = dn.Position
    local drag = up:FindFirstChildOfClass("UIDragDetector")
    if drag then drag.Enabled = false end

    gv.Visible = true
    for _, n in ipairs({"g1","g2","g3","g4"}) do
        local b = gv:FindFirstChild(n)
        if b and b:IsA("ImageButton") then
            b.Interactable = true
            b.Visible = true
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then st.Enabled = true end
            b.ImageTransparency = 1
        end
    end
    task.wait(FCLASS_CONFIG.AFTER_DRAG)

    for _, n in ipairs({"g1","g2","g3","g4"}) do
        if CraftState.Cancelled then CraftLog("Отменено"); return false end
        local b = gv:FindFirstChild(n)
        if b and b:IsA("ImageButton") and b.Interactable then
            pcall(function() firesignal(b.MouseButton1Up) end)
            CraftLog("клик " .. n .. " → ждём " .. FCLASS_CONFIG.HAMMER_WAIT .. "с")
            task.wait(FCLASS_CONFIG.HAMMER_WAIT)
        else
            CraftLog(n .. " неактивен")
            task.wait(FCLASS_CONFIG.HAMMER_WAIT)
        end
    end

    if CraftState.Cancelled then CraftLog("Отменено"); return false end

    local t2 = 0
    while gui and gui.Parent and gui.Enabled and t2 < FCLASS_CONFIG.GUI_CLOSE_TIMEOUT do
        task.wait(0.2); t2 = t2 + 0.2
    end
    CraftLog("GUI закрылась: " .. tostring(not (gui and gui.Enabled)))

    task.wait(FCLASS_CONFIG.AFTER_G4)
    local where = CraftFindBox()
    CraftLog("Коробка: " .. tostring(where))

    if not where then
        CraftLog("Коробки нет — разблокирую персонажа")
        UnfreezeChar()
        return false
    end

    task.wait(FCLASS_CONFIG.AFTER_BOX)
    CraftFirePrompt(ShelfPrompt, FCLASS_CONFIG.SHELF_WAIT)
    CraftLog("полка нажата → " .. tostring(ShelfPrompt.ActionText))
    return true
end

local function CraftStop()
    CraftState.Cancelled = true
    if CraftState.Thread then
        pcall(task.cancel, CraftState.Thread)
        CraftState.Thread = nil
    end
    CraftState.Running = false
    Config.FClassCraft_Enabled = false
    CraftLog("Остановлено")
end

local function CraftStart()
    if CraftState.Running then return end
    CraftState.Running = true
    CraftState.Cancelled = false
    Config.FClassCraft_Enabled = true

    CraftState.Thread = task.spawn(function()
        pcall(function() AnimateToDock() end)
        task.wait(0.8)
        CraftLog("=== Старт авто-крафта ===")

        local okNear, WB = IsNearWorkbench()
        if not okNear then
            CraftLog("❌ Не у верстака (<=10 стадов). Отмена.")
            CraftState.Running = false
            Config.FClassCraft_Enabled = false
            pcall(function() if not Window.Visible then PlayOpenAnim() end end)
            return
        end

        local cur, mx = GetCraftCounter()
        CraftLog("Старт: " .. tostring(cur) .. "/" .. tostring(mx))

        local fails = 0
        for i = 1, FCLASS_CONFIG.MAX_BOXES do
            if CraftState.Cancelled or Unloaded then break end
            if not Config.FClassCraft_Enabled then CraftLog("Флаг снят — стоп"); break end

            local c2, m2 = GetCraftCounter()
            if c2 and m2 and c2 >= m2 then CraftLog("MAX: " .. c2 .. "/" .. m2); break end

            local okNear2 = IsNearWorkbench()
            if not okNear2 then CraftLog("Отошёл от верстака — стоп"); break end

            local before = c2
            CraftLog("=== Коробка " .. i .. " (до: " .. tostring(before) .. ") ===")

            local ok = CraftProcessOneBox(WB)
            task.wait(0.5)
            local after = GetCraftCounter()
            CraftLog("счётчик: " .. tostring(before) .. " → " .. tostring(after))

            if ok and after and before and after > before then
                fails = 0
                CraftLog("✓ Успех. КД " .. FCLASS_CONFIG.BOX_CD .. "с")
                task.wait(FCLASS_CONFIG.BOX_CD)
            else
                fails = fails + 1
                CraftLog("✗ Фейл " .. fails)
                task.wait(3)
                if fails >= FCLASS_CONFIG.MAX_FAILS then CraftLog("3 фейла — стоп"); break end
            end
        end

        task.wait(1)
        local fc, fm = GetCraftCounter()
        CraftLog("ИТОГ: " .. tostring(fc) .. "/" .. tostring(fm))

        if fc and fm and fc >= fm then
            local boxPart = WB:FindFirstChild("Part_Prox_Box")
            local bp = boxPart and boxPart:FindFirstChild("ProximityPrompt")
            if bp then
                CraftLog("Забираю финальный ящик")
                CraftFirePrompt(bp, 0.8)
            end
        end

        CraftState.Running = false
        Config.FClassCraft_Enabled = false
        if not Unloaded then
            pcall(function() if not Window.Visible then PlayOpenAnim() end end)
        end
    end)
end

local FClassToggle = MakeToggle(FClassTab, "Авто-крафт ящиков (F CLASS)", false, function(v)
    if Unloaded then return end
    if v then
        if not firesignal then
            Notify("F CLASS недоступен", "Только для телефонов (Delta X). На ПК нельзя.", 7)
            task.wait(0.05)
            if FClassToggle then pcall(function() FClassToggle:Set(false, true) end) end
            Config.FClassCraft_Enabled = false
            return
        end
        CraftStart()
    else
        CraftStop()
        if not Window.Visible then PlayOpenAnim() end
    end
end)

MakeHint(FClassTab, "Работает ТОЛЬКО на телефоне (Delta X), где есть firesignal. На ПК тумблер сразу вернётся и придёт уведомление. Стоять в 10 стадах от Part_Prox. Хаб сам свернётся на время крафта. 4.3 сек между гвоздями, 40/40 → забирает финальный ящик.")

MakeParagraph(FClassTab, "ЧТО ЭТО ТАКОЕ (F CLASS)",
    "F-класс — тестовики (Test Subject / Elite / Leader). На верстаке workbench_box: перетащи крышку, забей 4 гвоздя (звук молотка ~4 сек = КД), получи коробку, положи на полку Part_Prox_Sclad. 40 коробок = ящик с оружием.")
-- ==========================================
-- HACKS: АВТО-ПОДБОР АПТЕЧЕК
-- ==========================================
MakeSection(HackTab, "АПТЕЧКИ")

local MedkitState = {
    Running = false,
    Cancelled = false,
    Thread = nil,
    Tracked = {},
}

local MEDKIT_CONFIG = {
    SCAN_INTERVAL = 1.0,
    AFTER_TELEPORT = 0.25,
    AFTER_CLICK = 0.4,
    WAIT_FOR_TOOL = 2.5,
    NAME_PATTERN = "medkit",
    TARGET_OFFSET = 3,
}

local function MedkitLog(s) print("[MEDKIT] " .. tostring(s)) end

local function HasMedkit()
    local function check(cont)
        if not cont then return false end
        for _, obj in ipairs(cont:GetChildren()) do
            if obj:IsA("Tool") and obj.Name:lower():find("medkit", 1, true) then
                return true
            end
        end
        return false
    end
    if check(LocalPlayer:FindFirstChild("Backpack")) then return true end
    if check(LocalPlayer.Character) then return true end
    return false
end

local function FindAllMedkits()
    local list, seen = {}, {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ClickDetector") then
            local cur = obj.Parent
            while cur and cur ~= Workspace do
                if cur:IsA("Model") and cur.Name:lower():find(MEDKIT_CONFIG.NAME_PATTERN, 1, true) then
                    if not seen[cur] then
                        seen[cur] = true
                        table.insert(list, { model = cur, detector = obj })
                    end
                    break
                end
                cur = cur.Parent
            end
        end
    end
    return list
end

local function HideMedkit(model)
    if MedkitState.Tracked[model] then return end
    local tracked = { pivot = model:GetPivot(), parts = {} }
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            tracked.parts[p] = {
                Transparency = p.Transparency,
                CanCollide = p.CanCollide,
                CanTouch = p.CanTouch,
                CanQuery = p.CanQuery,
                Anchored = p.Anchored,
            }
            p.Transparency = 1
            p.CanCollide = false
            p.CanTouch = false
            p.CanQuery = false
            p.Anchored = true
        end
    end
    MedkitState.Tracked[model] = tracked
end

local function RestoreMedkit(model)
    local tracked = MedkitState.Tracked[model]
    if not tracked then return end
    if model.Parent then
        for p, props in pairs(tracked.parts) do
            if p.Parent then
                p.Transparency = props.Transparency
                p.CanCollide = props.CanCollide
                p.CanTouch = props.CanTouch
                p.CanQuery = props.CanQuery
                p.Anchored = props.Anchored
            end
        end
        model:PivotTo(tracked.pivot)
    end
    MedkitState.Tracked[model] = nil
end

local function RestoreAllMedkits()
    for model, _ in pairs(MedkitState.Tracked) do
        RestoreMedkit(model)
    end
end

local function CollectNearestMedkit()
    if HasMedkit() then
        MedkitLog("Аптечка уже есть (макс 1) — жду")
        return false
    end

    local all = FindAllMedkits()
    if #all == 0 then
        MedkitLog("Аптечки не найдены")
        return false
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local best, bestDist = nil, math.huge
    for _, info in ipairs(all) do
        local part = info.model:FindFirstChildWhichIsA("BasePart")
        if part then
            local d = (part.Position - hrp.Position).Magnitude
            if d < bestDist then bestDist = d; best = info end
        end
    end
    if not best then return false end

    MedkitLog(string.format("Ближайшая: %s (%.1f стадов)", best.model:GetFullName(), bestDist))

    HideMedkit(best.model)

    local targetCFrame = CFrame.new(hrp.Position + hrp.CFrame.LookVector * MEDKIT_CONFIG.TARGET_OFFSET)
    best.model:PivotTo(targetCFrame)
    task.wait(MEDKIT_CONFIG.AFTER_TELEPORT)

    if not fireclickdetector then
        MedkitLog("❌ fireclickdetector недоступен")
        RestoreMedkit(best.model)
        return false
    end

    local ok = pcall(fireclickdetector, best.detector)
    MedkitLog("fireclickdetector: ok=" .. tostring(ok))
    task.wait(MEDKIT_CONFIG.AFTER_CLICK)

    local got = false
    for i = 1, math.ceil(MEDKIT_CONFIG.WAIT_FOR_TOOL / 0.4) do
        if HasMedkit() then got = true; break end
        task.wait(0.4)
    end

    if got then
        MedkitLog("✓ Аптечка получена")
        return true
    else
        MedkitLog("✗ Сервер отклонил. Откат модели.")
        RestoreMedkit(best.model)
        return false
    end
end

local function MedkitStop()
    MedkitState.Cancelled = true
    if MedkitState.Thread then
        pcall(task.cancel, MedkitState.Thread)
        MedkitState.Thread = nil
    end
    MedkitState.Running = false
    RestoreAllMedkits()
    MedkitLog("Остановлено")
end

local function MedkitStart()
    if MedkitState.Running then return end
    MedkitState.Running = true
    MedkitState.Cancelled = false

    MedkitState.Thread = task.spawn(function()
        task.wait(1)
        MedkitLog("=== Старт авто-подбора аптечек ===")

        while not Unloaded and not MedkitState.Cancelled do
            if HasMedkit() then
                task.wait(MEDKIT_CONFIG.SCAN_INTERVAL)
                continue
            end
            local ok = CollectNearestMedkit()
            task.wait(ok and 0.5 or MEDKIT_CONFIG.SCAN_INTERVAL)
        end

        MedkitState.Running = false
        MedkitLog("=== Остановлен ===")
    end)
end

local MedkitToggle = MakeToggle(HackTab, "Авто-подбор аптечек (макс 1)", false, function(v)
    if Unloaded then return end
    if v then MedkitStart() else MedkitStop() end
end)

MakeHint(HackTab, "Автоматически находит ближайшую аптечку MedKit в Workspace, делает её невидимой и нетрогаемой (Transparency=1, CanCollide=false, CanTouch=false), клиентски телепортирует к себе (PivotTo) и вызывает fireclickdetector. После этого ждёт появления MedKit в Backpack. Если аптечка уже есть (1 шт.) — не берёт. При выключении тумблера все аптечки возвращаются.")

MakeParagraph(HackTab, "ЧТО ЭТО ТАКОЕ (HACKS)",
    "Здесь собираются автоматические действия: автоподбор аптечек (сейчас), позже — автоподбор оружия, патронов и другого лута. Все действия клиентские — телепорт, скрытие, клик — сервер получает легитимный пакет, как если бы ты сам подобрал предмет.")

MakeParagraph(HackTab, "АВТО-ПОДБОР АПТЕЧЕК (MedKit)",
    "Логика: проверка Backpack → поиск моделей с 'medkit' → выбор ближайшей → скрытие → телепорт к персонажу → fireclickdetector → ожидание Tool в Backpack. Максимум 1 аптечка в инвентаре.")

-- ==========================================
-- ПОКАЗАТЕЛИ: РЕАКТОР
-- ==========================================
MakeSection(TimersTab, "REACTOR TEMPERATURE")

local WARN_TEMP = 5000
local DANGER_TEMP = 8000
local OVERHEAT_TEMP = 8000
local HYSTERESIS = 7500

local ReactorState = { Value = nil, Object = nil, Warned = false }

local function FindReactorObject()
    local function scan(container)
        for _, obj in ipairs(container:GetDescendants()) do
            if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and obj.Name:lower():find("temp", 1, true) then
                local v = obj.Value
                if obj:GetFullName():lower():find("reactor", 1, true) or (type(v) == "number" and v > 100) then
                    return obj
                end
            end
        end
        return nil
    end
    return scan(Workspace) or scan(ReplicatedStorage)
end

local reactorTabText = MakeParagraph(TimersTab, "СЕЙЧАС", "Температура реактора: --")
local networkTabText = MakeParagraph(TimersTab, "СЕТЬ", "PING: -- | FPS: --")

MakeHint(TimersTab, "Здесь все числовые показатели. Температура реактора обновляется в реальном времени. При >8000°C — уведомление о перегреве и совет бежать в бункер. Экранный монитор реактора по умолчанию выключен (включается в Настройках).")

local MonitorGui = Instance.new("ScreenGui")
MonitorGui.Name = "XVirusMonitors"
MonitorGui.Parent = CoreGui
MonitorGui.ResetOnSpawn = false
MonitorGui.IgnoreGuiInset = true
MonitorGui.DisplayOrder = 9

-- PING/FPS (прозрачность 0.7)
local PingFrame = Instance.new("Frame")
PingFrame.Size = UDim2.new(0, 170, 0, 54)
PingFrame.Position = UDim2.new(1, -186, 0, 70)
PingFrame.BackgroundColor3 = Color3.fromRGB(10, 4, 7)
PingFrame.BackgroundTransparency = 0.7
PingFrame.Active = false
PingFrame.Parent = MonitorGui
local PFc = Instance.new("UICorner"); PFc.CornerRadius = UDim.new(0, 10); PFc.Parent = PingFrame
local PFs = Instance.new("UIStroke"); PFs.Thickness = 1.2; PFs.Transparency = 0.4; PFs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; PFs.Parent = PingFrame
local PFsg = MakeGradient({Theme.red, Theme.redSoft, Theme.redDark}, 100, 0); PFsg.Parent = PFs

local PingTitle = Instance.new("TextLabel")
PingTitle.Size = UDim2.new(1, -10, 0, 14)
PingTitle.Position = UDim2.new(0, 6, 0, 3)
PingTitle.BackgroundTransparency = 1
PingTitle.TextColor3 = Theme.redSoft
PingTitle.Font = Enum.Font.Code
PingTitle.TextSize = 10
PingTitle.TextXAlignment = Enum.TextXAlignment.Left
PingTitle.Text = "// CONNECTION"
PingTitle.Parent = PingFrame

local PingLabel = Instance.new("TextLabel")
PingLabel.Size = UDim2.new(0.5, -4, 0, 30)
PingLabel.Position = UDim2.new(0, 6, 0, 18)
PingLabel.BackgroundTransparency = 1
PingLabel.TextColor3 = Theme.green
PingLabel.Font = Enum.Font.GothamBlack
PingLabel.TextSize = 15
PingLabel.TextXAlignment = Enum.TextXAlignment.Left
PingLabel.Text = "PING --"
PingLabel.Parent = PingFrame

local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.new(0.5, -4, 0, 30)
FpsLabel.Position = UDim2.new(0.5, 0, 0, 18)
FpsLabel.BackgroundTransparency = 1
FpsLabel.TextColor3 = Theme.green
FpsLabel.Font = Enum.Font.GothamBlack
FpsLabel.TextSize = 15
FpsLabel.TextXAlignment = Enum.TextXAlignment.Right
FpsLabel.Text = "FPS --"
FpsLabel.Parent = PingFrame

local ReactorFrame = Instance.new("Frame")
ReactorFrame.Size = UDim2.new(0, 170, 0, 54)
ReactorFrame.Position = UDim2.new(1, -186, 0, 128)
ReactorFrame.BackgroundColor3 = Color3.fromRGB(10, 4, 7)
ReactorFrame.BackgroundTransparency = 0.7
ReactorFrame.Active = false
ReactorFrame.Visible = false
ReactorFrame.Parent = MonitorGui
local RFc = Instance.new("UICorner"); RFc.CornerRadius = UDim.new(0, 10); RFc.Parent = ReactorFrame
local RFs = Instance.new("UIStroke"); RFs.Thickness = 1.2; RFs.Transparency = 0.4; RFs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; RFs.Parent = ReactorFrame
local RFsg = MakeGradient({Theme.orange, Theme.red, Theme.redDark}, 90, 0); RFsg.Parent = RFs

local ReactorTitle = Instance.new("TextLabel")
ReactorTitle.Size = UDim2.new(1, -10, 0, 14)
ReactorTitle.Position = UDim2.new(0, 6, 0, 3)
ReactorTitle.BackgroundTransparency = 1
ReactorTitle.TextColor3 = Theme.redSoft
ReactorTitle.Font = Enum.Font.Code
ReactorTitle.TextSize = 10
ReactorTitle.TextXAlignment = Enum.TextXAlignment.Left
ReactorTitle.Text = "// REACTOR TEMP"
ReactorTitle.Parent = ReactorFrame

local ReactorValue = Instance.new("TextLabel")
ReactorValue.Size = UDim2.new(0.6, -4, 0, 30)
ReactorValue.Position = UDim2.new(0, 6, 0, 18)
ReactorValue.BackgroundTransparency = 1
ReactorValue.TextColor3 = Theme.orange
ReactorValue.Font = Enum.Font.GothamBlack
ReactorValue.TextSize = 18
ReactorValue.TextXAlignment = Enum.TextXAlignment.Left
ReactorValue.Text = "--"
ReactorValue.Parent = ReactorFrame

local ReactorStatus = Instance.new("TextLabel")
ReactorStatus.Size = UDim2.new(0.4, -4, 0, 30)
ReactorStatus.Position = UDim2.new(0.6, 0, 0, 18)
ReactorStatus.BackgroundTransparency = 1
ReactorStatus.TextColor3 = Theme.green
ReactorStatus.Font = Enum.Font.Code
ReactorStatus.TextSize = 11
ReactorStatus.TextXAlignment = Enum.TextXAlignment.Right
ReactorStatus.Text = "OK"
ReactorStatus.Parent = ReactorFrame

MakeSection(SettingsTab, "ЭКРАННЫЕ МОНИТОРЫ")
MakeToggle(SettingsTab, "PING / FPS на экране", true, function(v)
    Config.PingFPS_Enabled = v
    PingFrame.Visible = v
end)
MakeHint(SettingsTab, "Показывает PING и FPS в правом верхнем углу. Позиция фиксированная — двигать нельзя. Отключается этим тумблером.")

MakeToggle(SettingsTab, "Реактор температура на экране", false, function(v)
    Config.ReactorMonitor_Enabled = v
    if not v then ReactorFrame.Visible = false end
end)
MakeHint(SettingsTab, "Показывает температуру реактора в правом верхнем углу под PING/FPS. По умолчанию выключено. При >8000°C — уведомление «перегрев реактора — беги в бункер».")

task.spawn(function()
    while not Unloaded and task.wait(0.2) do
        if not Config.ReactorMonitor_Enabled then
            ReactorFrame.Visible = false
            continue
        end
        if not ReactorState.Object or not ReactorState.Object.Parent then
            ReactorState.Object = FindReactorObject()
        end
        if ReactorState.Object and ReactorState.Object.Parent then
            local v = ReactorState.Object.Value
            ReactorState.Value = v
            ReactorFrame.Visible = true
            ReactorValue.Text = string.format("%.0f°C", v)
            if reactorTabText then reactorTabText:Set(string.format("Температура реактора: %.0f°C", v)) end

            if v >= OVERHEAT_TEMP then
                ReactorValue.TextColor3 = Color3.fromRGB(255, 40, 60)
                ReactorStatus.Text = "OVERHEAT"
                ReactorStatus.TextColor3 = Color3.fromRGB(255, 40, 60)
                if not ReactorState.Warned then
                    ReactorState.Warned = true
                    Notify("ПЕРЕГРЕВ РЕАКТОРА", string.format("Температура: %.0f°C! БЕГИ В БУНКЕР!", v), 12)
                end
            elseif v >= WARN_TEMP then
                ReactorValue.TextColor3 = Theme.orange
                ReactorStatus.Text = "WARN"
                ReactorStatus.TextColor3 = Theme.orange
                if v < HYSTERESIS then ReactorState.Warned = false end
            else
                ReactorValue.TextColor3 = Theme.orange
                ReactorStatus.Text = "OK"
                ReactorStatus.TextColor3 = Theme.green
                ReactorState.Warned = false
            end
        else
            ReactorFrame.Visible = false
        end
    end
end)

task.spawn(function()
    local frames = 0
    local lastTime = tick()
    local fps = 0
    local conn = RunService.RenderStepped:Connect(function()
        frames = frames + 1
        if tick() - lastTime >= 1 then
            fps = frames
            frames = 0
            lastTime = tick()
        end
    end)
    Track(conn)

    while not Unloaded and task.wait(1) do
        if not Config.PingFPS_Enabled then
            PingFrame.Visible = false
            continue
        end
        PingFrame.Visible = true

        local ping = 0
        pcall(function()
            ping = StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        ping = math.floor(ping + 0.5)

        PingLabel.Text = string.format("PING %d", ping)
        FpsLabel.Text = string.format("FPS %d", fps)
        if networkTabText then
            networkTabText:Set(string.format("PING: %d | FPS: %d", ping, fps))
        end

        if ping > 150 or fps < 30 then
            PingLabel.TextColor3 = Color3.fromRGB(255, 40, 60)
            FpsLabel.TextColor3 = Color3.fromRGB(255, 40, 60)
        elseif ping > 80 or fps < 50 then
            PingLabel.TextColor3 = Theme.orange
            FpsLabel.TextColor3 = Theme.orange
        else
            PingLabel.TextColor3 = Theme.green
            FpsLabel.TextColor3 = Theme.green
        end
    end
end)

MakeSection(ExtraTab, "RESET CHARACTER")
MakeButton(ExtraTab, "RESET ПЕРСОНАЖА", function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.Health = 0 end) end
    task.wait(0.1)
    pcall(function() char:BreakJoints() end)
end, true)
MakeHint(ExtraTab, "Принудительный ресет. Полезно если: (1) в детейне (наручники) — стандартный Reset заблокирован; (2) забагался. ВНИМАНИЕ: ресет во время RP-сцены = 'уход от РП' — могут наказать.")

local function UnloadHub()
    if Unloaded then return end
    Unloaded = true

    pcall(function() MedkitStop() end)
    pcall(function() CraftStop() end)
    pcall(function() StopFarm() end)
    pcall(function() SetFullbright(false) end)
    for p, _ in pairs(OriginalData) do ResetHitbox(p) end
    for _, cache in pairs(ESP_Cache) do
        if cache.Highlight then cache.Highlight:Destroy() end
        if cache.NameText then cache.NameText:Remove() end
    end
    if ESP_Folder then ESP_Folder:Destroy() end

    for _, conn in ipairs(AllConnections) do
        pcall(function() conn:Disconnect() end)
    end
    AllConnections = {}

    if WLGui then WLGui:Destroy(); WLGui = nil end
    if ChatUI then ChatUI:Destroy(); ChatUI = nil end
    if FarmUI then FarmUI:Destroy(); FarmUI = nil end
    if MonitorGui then MonitorGui:Destroy(); MonitorGui = nil end
    if ScreenGui then ScreenGui:Destroy(); ScreenGui = nil end

    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "X-VIRUS", Text = "Скрипт полностью выгружен.", Duration = 4
        })
    end)
end

CBYes.MouseButton1Click:Connect(function()
    ConfirmOverlay.Visible = false
    task.spawn(function()
        AnimateCloseWindow()
        UnloadHub()
    end)
end)

Notify("X-VIRUS", "UPDATE 1.4 ⚕️.", 5)
