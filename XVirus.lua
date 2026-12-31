local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP_Enabled = true, Fullbright_Enabled = false,
    HITBOX_SIZE = 10, CUBE_TRANSPARENCY = 0.5, HelmetMode = "helmet",
    AutoFarm_Enabled = false, FarmPos = Vector3.new(0, -15000, 0),
    FarmSavedPos = nil, FarmSavedParts = {}, MinutesBeforeFarm = 0,
    Whitelist = {}, WhitelistOpen = false,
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

local originalLighting = { Brightness=Lighting.Brightness, ClockTime=Lighting.ClockTime, FogEnd=Lighting.FogEnd, GlobalShadows=Lighting.GlobalShadows, OutdoorAmbient=Lighting.OutdoorAmbient }
local function SetFullbright(state)
    if state then
        Lighting.Brightness=2; Lighting.ClockTime=12; Lighting.FogEnd=100000; Lighting.GlobalShadows=false; Lighting.OutdoorAmbient=Color3.fromRGB(128,128,128)
    else
        Lighting.Brightness=originalLighting.Brightness; Lighting.ClockTime=originalLighting.ClockTime; Lighting.FogEnd=originalLighting.FogEnd; Lighting.GlobalShadows=originalLighting.GlobalShadows; Lighting.OutdoorAmbient=originalLighting.OutdoorAmbient
    end
end
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "XVirusHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Window = Instance.new("Frame")
Window.Size = UDim2.new(0, 600, 0, 430)
Window.Position = UDim2.new(0.5, -300, 0.5, -215)
Window.BackgroundColor3 = Color3.fromRGB(10, 6, 16)
Window.BorderSizePixel = 0
Window.Parent = ScreenGui
local WinCorner = Instance.new("UICorner"); WinCorner.CornerRadius = UDim.new(0, 14); WinCorner.Parent = Window
local WinGrad = Instance.new("UIGradient")
WinGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 8, 34)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 6, 16)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 12, 22)),
})
WinGrad.Rotation = 135
WinGrad.Parent = Window
local WinStroke = Instance.new("UIStroke")
WinStroke.Thickness = 1.5; WinStroke.Transparency = 0.15
WinStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
WinStroke.Parent = Window
local StrokeGrad = Instance.new("UIGradient")
StrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 23, 68)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(168, 85, 247)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 229, 255)),
})
StrokeGrad.Rotation = 45
StrokeGrad.Parent = WinStroke

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 62)
Header.BackgroundTransparency = 1
Header.Parent = Window

local LogoX = Instance.new("TextLabel")
LogoX.Size = UDim2.new(0, 42, 0, 42)
LogoX.Position = UDim2.new(0, 14, 0, 10)
LogoX.BackgroundColor3 = Color3.fromRGB(255, 23, 68)
LogoX.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoX.Font = Enum.Font.GothamBlack
LogoX.TextSize = 26
LogoX.Text = "X"
LogoX.Parent = Header
local LogoCorner = Instance.new("UICorner"); LogoCorner.CornerRadius = UDim.new(0, 10); LogoCorner.Parent = LogoX

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 200, 0, 24)
TitleLbl.Position = UDim2.new(0, 64, 0, 12)
TitleLbl.BackgroundTransparency = 1
TitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 18
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "X-VIRUS"
TitleLbl.Parent = Header

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(0, 240, 0, 16)
SubTitle.Position = UDim2.new(0, 64, 0, 34)
SubTitle.BackgroundTransparency = 1
SubTitle.TextColor3 = Color3.fromRGB(168, 85, 247)
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextSize = 11
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.Text = "zero-day virus | private build"
SubTitle.Parent = Header

local OnlineDot = Instance.new("Frame")
OnlineDot.Size = UDim2.new(0, 8, 0, 8)
OnlineDot.Position = UDim2.new(1, -170, 0, 26)
OnlineDot.BackgroundColor3 = Color3.fromRGB(0, 255, 136)
OnlineDot.Parent = Header
local DotCorner = Instance.new("UICorner"); DotCorner.CornerRadius = UDim.new(1, 0); DotCorner.Parent = OnlineDot

local OnlineLbl = Instance.new("TextLabel")
OnlineLbl.Size = UDim2.new(0, 90, 0, 16)
OnlineLbl.Position = UDim2.new(1, -158, 0, 22)
OnlineLbl.BackgroundTransparency = 1
OnlineLbl.TextColor3 = Color3.fromRGB(0, 255, 136)
OnlineLbl.Font = Enum.Font.GothamBold
OnlineLbl.TextSize = 11
OnlineLbl.TextXAlignment = Enum.TextXAlignment.Left
OnlineLbl.Text = "ONLINE"
OnlineLbl.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -70, 0, 16)
MinBtn.BackgroundColor3 = Color3.fromRGB(30, 20, 42)
MinBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.TextSize = 16
MinBtn.Text = "—"
MinBtn.Parent = Header
local MinCorner = Instance.new("UICorner"); MinCorner.CornerRadius = UDim.new(0, 6); MinCorner.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0, 16)
CloseBtn.BackgroundColor3 = Color3.fromRGB(80, 15, 25)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 14
CloseBtn.Text = "X"
CloseBtn.Parent = Header
local CloseCorner = Instance.new("UICorner"); CloseCorner.CornerRadius = UDim.new(0, 6); CloseCorner.Parent = CloseBtn

local HeaderLine = Instance.new("Frame")
HeaderLine.Size = UDim2.new(1, -20, 0, 1)
HeaderLine.Position = UDim2.new(0, 10, 0, 61)
HeaderLine.BackgroundColor3 = Color3.fromRGB(255, 23, 68)
HeaderLine.BackgroundTransparency = 0.6
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header
local HLGrad = Instance.new("UIGradient")
HLGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 23, 68)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(168, 85, 247)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 229, 255)),
})
HLGrad.Parent = HeaderLine

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 160, 1, -62)
Sidebar.Position = UDim2.new(0, 0, 0, 62)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = Window

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -160, 1, -62)
ContentArea.Position = UDim2.new(0, 160, 0, 62)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = Window

local FooterLbl = Instance.new("TextLabel")
FooterLbl.Size = UDim2.new(1, -20, 0, 16)
FooterLbl.Position = UDim2.new(0, 10, 1, -18)
FooterLbl.BackgroundTransparency = 1
FooterLbl.TextColor3 = Color3.fromRGB(120, 120, 140)
FooterLbl.Font = Enum.Font.Gotham
FooterLbl.TextSize = 10
FooterLbl.TextXAlignment = Enum.TextXAlignment.Right
FooterLbl.Text = "v3.0 · zero-day · private"
FooterLbl.Parent = Window

local TabContents = {}
local TabButtons = {}
local CurrentTab = nil
local function SelectTab(name)
    if CurrentTab == name then return end
    CurrentTab = name
    for tabName, frame in pairs(TabContents) do frame.Visible = (tabName == name) end
    for tabName, btn in pairs(TabButtons) do
        local active = (tabName == name)
        local ind = btn:FindFirstChild("Indicator")
        if ind then TweenService:Create(ind, TweenInfo.new(0.2), { BackgroundTransparency = active and 0 or 1 }):Play() end
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(40, 20, 55) or Color3.fromRGB(22, 14, 32),
            BackgroundTransparency = active and 0.05 or 0.4,
        }):Play()
        local lbl = btn:FindFirstChild("Label")
        if lbl then TweenService:Create(lbl, TweenInfo.new(0.15), {
            TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 180),
        }):Play() end
    end
end

local function CreateTab(name, icon, default)
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(1, -10, 1, -10)
    container.Position = UDim2.new(0, 5, 0, 5)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ScrollBarThickness = 4
    container.ScrollBarImageColor3 = Color3.fromRGB(255, 23, 68)
    container.CanvasSize = UDim2.new(0, 0, 0, 0)
    container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    container.Visible = false
    container.Parent = ContentArea
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = container
    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 4)
    list.Parent = container
    TabContents[name] = container

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 36)
    btn.Position = UDim2.new(0, 8, 0, 8 + (#TabButtons * 40))
    btn.BackgroundColor3 = Color3.fromRGB(22, 14, 32)
    btn.BackgroundTransparency = 0.4
    btn.Text = ""
    btn.Parent = Sidebar
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = btn

    local ind = Instance.new("Frame")
    ind.Name = "Indicator"
    ind.Size = UDim2.new(0, 3, 1, -8)
    ind.Position = UDim2.new(0, 4, 0, 4)
    ind.BackgroundColor3 = Color3.fromRGB(255, 23, 68)
    ind.BorderSizePixel = 0
    ind.BackgroundTransparency = 1
    ind.Parent = btn
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(1, 0); ic.Parent = ind

    local iconLbl = Instance.new("TextLabel")
    iconLbl.Size = UDim2.new(0, 22, 1, 0)
    iconLbl.Position = UDim2.new(0, 12, 0, 0)
    iconLbl.BackgroundTransparency = 1
    iconLbl.Text = icon
    iconLbl.TextColor3 = Color3.fromRGB(255, 23, 68)
    iconLbl.Font = Enum.Font.SourceSansBold
    iconLbl.TextSize = 14
    iconLbl.Parent = btn

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(1, -36, 1, 0)
    label.Position = UDim2.new(0, 36, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(160, 160, 180)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.Text = name
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = btn

    TabButtons[name] = btn
    btn.MouseButton1Click:Connect(function() SelectTab(name) end)

    if default then task.defer(function() SelectTab(name) end) end
    return container
end
local function MakeToggle(parent, name, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(18, 12, 26)
    row.BackgroundTransparency = 0.35
    row.Parent = parent
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 8); rc.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.Text = name
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local swBg = Instance.new("Frame")
    swBg.Size = UDim2.new(0, 42, 0, 22)
    swBg.Position = UDim2.new(1, -54, 0, 8)
    swBg.BackgroundColor3 = Color3.fromRGB(50, 40, 60)
    swBg.Parent = row
    local swc = Instance.new("UICorner"); swc.CornerRadius = UDim.new(1, 0); swc.Parent = swBg

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = Color3.fromRGB(200, 200, 210)
    knob.Parent = swBg
    local knc = Instance.new("UICorner"); knc.CornerRadius = UDim.new(1, 0); knc.Parent = knob

    local state = default or false
    local obj = {}
    local function visual(v)
        if v then
            TweenService:Create(swBg, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(255, 23, 68) }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), { Position = UDim2.new(1, -19, 0, 3), BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play()
        else
            TweenService:Create(swBg, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(50, 40, 60) }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), { Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = Color3.fromRGB(200, 200, 210) }):Play()
        end
    end
    function obj:Set(v, silent)
        state = v
        visual(v)
        if not silent and callback then callback(v) end
    end
    function obj:Get() return state end
    row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            obj:Set(not state)
        end
    end)
    visual(state)
    return obj
end

local function MakeButton(parent, name, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = color or Color3.fromRGB(255, 23, 68)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = btn
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.Text = name
    lbl.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(255, 60, 100) }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = color or Color3.fromRGB(255, 23, 68) }):Play()
    end)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function MakeParagraph(parent, title, content)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 60)
    frame.BackgroundColor3 = Color3.fromRGB(18, 12, 26)
    frame.BackgroundTransparency = 0.45
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 8); fc.Parent = frame
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -20, 0, 20)
    t.Position = UDim2.new(0, 10, 0, 6)
    t.BackgroundTransparency = 1
    t.TextColor3 = Color3.fromRGB(255, 23, 68)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = title
    t.Parent = frame
    local c = Instance.new("TextLabel")
    c.Size = UDim2.new(1, -20, 0, 30)
    c.Position = UDim2.new(0, 10, 0, 26)
    c.BackgroundTransparency = 1
    c.TextColor3 = Color3.fromRGB(180, 180, 190)
    c.Font = Enum.Font.Gotham
    c.TextSize = 11
    c.TextXAlignment = Enum.TextXAlignment.Left
    c.TextWrapped = true
    c.Text = content
    c.Parent = frame
end

local function MakeSection(parent, name)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 22)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 23, 68)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = name
    lbl.Parent = parent
    return lbl
end
local dragStartPos, dragStartMouse
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if input.Position.X >= Window.AbsolutePosition.X + 500 then return end
        dragStartPos = Window.Position
        dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragStartPos and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartMouse
        Window.Position = UDim2.new(dragStartPos.X.Scale, dragStartPos.X.Offset + delta.X, dragStartPos.Y.Scale, dragStartPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStartPos = nil
    end
end)

local MiniBtn = Instance.new("TextButton")
MiniBtn.Size = UDim2.new(0, 50, 0, 50)
MiniBtn.Position = UDim2.new(0.5, 280, 0, 10)
MiniBtn.BackgroundColor3 = Color3.fromRGB(255, 23, 68)
MiniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniBtn.Font = Enum.Font.GothamBlack
MiniBtn.TextSize = 20
MiniBtn.Text = "X"
MiniBtn.Visible = false
MiniBtn.Parent = ScreenGui
local MiniCorner = Instance.new("UICorner"); MiniCorner.CornerRadius = UDim.new(0, 12); MiniCorner.Parent = MiniBtn

CloseBtn.MouseButton1Click:Connect(function() Window.Visible = false; MiniBtn.Visible = true end)
MiniBtn.MouseButton1Click:Connect(function() Window.Visible = true; MiniBtn.Visible = false end)
MinBtn.MouseButton1Click:Connect(function() Window.Visible = false; MiniBtn.Visible = true end)

task.spawn(function()
    while task.wait(1.2) do
        TweenService:Create(OnlineDot, TweenInfo.new(0.6), { BackgroundTransparency = 0.6 }):Play()
        TweenService:Create(OnlineLbl, TweenInfo.new(0.6), { TextTransparency = 0.5 }):Play()
        task.wait(0.6)
        TweenService:Create(OnlineDot, TweenInfo.new(0.6), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(OnlineLbl, TweenInfo.new(0.6), { TextTransparency = 0 }):Play()
    end
end)

local MainTab = CreateTab("Основное", "⚡", true)
local VisualTab = CreateTab("Визуал", "👁")
local RadioTab = CreateTab("Рация", "📡")
local TeamsTab = CreateTab("CUSTOM TEAMS", "👥")
local WLTab = CreateTab("Whitelist", "🛡")
local ChatTab = CreateTab("Чат", "💬")
local FarmTab = CreateTab("Автофарм", "🤖")
MakeSection(MainTab, "HITBOX MODE")

local HelmetToggle, NoHelmetToggle
local helmetEnabled = true
local noHelmetEnabled = false

HelmetToggle = MakeToggle(MainTab, "ESP + Hitbox (Шлем)", true, function(v)
    helmetEnabled = v
    if v then
        Config.HelmetMode = "helmet"
        if noHelmetEnabled then
            noHelmetEnabled = false
            if NoHelmetToggle then pcall(function() NoHelmetToggle:Set(false, true) end) end
        end
    end
    Config.ESP_Enabled = helmetEnabled or noHelmetEnabled
end)

NoHelmetToggle = MakeToggle(MainTab, "ESP + Hitbox (NO Шлем)", false, function(v)
    noHelmetEnabled = v
    if v then
        Config.HelmetMode = "nohelmet"
        if helmetEnabled then
            helmetEnabled = false
            if HelmetToggle then pcall(function() HelmetToggle:Set(false, true) end) end
        end
    end
    Config.ESP_Enabled = helmetEnabled or noHelmetEnabled
end)

MakeSection(VisualTab, "VISUALS")
MakeToggle(VisualTab, "Fullbright", false, function(v)
    Config.Fullbright_Enabled = v
    SetFullbright(v)
end)

MakeSection(RadioTab, "RADIO")
local function PressKey(keyCode)
    VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
end
MakeButton(RadioTab, "📡 BBL Рация (F3)", function() PressKey(Enum.KeyCode.F3) end)
MakeButton(RadioTab, "📡 COR Рация (F4)", function() PressKey(Enum.KeyCode.F4) end, Color3.fromRGB(168, 85, 247))
MakeSection(TeamsTab, "TEAM OVERRIDES — клик включит ESP/Hitbox на команде")

for _, teamName in ipairs(AllTeams) do
    local toggle = MakeToggle(TeamsTab, teamName, false, function(v)
        if not isUpdatingUI then
            ManualOverrides[teamName] = v
        end
    end)
    TeamToggles[teamName] = toggle
end

task.spawn(function() task.wait(0.5); UpdateTeamUI() end)
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(UpdateTeamUI)
local WLGui = nil
local WLPlayersList = nil
local WLList = nil

local function RefreshWhitelistUI()
    if not WLGui or not WLPlayersList or not WLList then return end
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
            b.Size = UDim2.new(1, -10, 0, 26)
            b.Position = UDim2.new(0, 5, 0, (i - 1) * 28)
            b.BackgroundColor3 = Color3.fromRGB(24, 16, 36)
            b.TextColor3 = Color3.fromRGB(220, 220, 230)
            b.TextSize = 12
            b.Font = Enum.Font.GothamMedium
            b.Text = "  " .. p.Name
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Parent = WLPlayersList
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
            b.MouseButton1Click:Connect(function()
                Config.Whitelist[p.Name] = true
                RefreshWhitelistUI()
            end)
        end
    end
    WLPlayersList.CanvasSize = UDim2.new(0, 0, 0, math.max(0, i * 28))

    local j = 0
    for name, _ in pairs(Config.Whitelist) do
        j = j + 1
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 26)
        row.Position = UDim2.new(0, 5, 0, (j - 1) * 28)
        row.BackgroundColor3 = Color3.fromRGB(36, 16, 24)
        row.Parent = WLList
        local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = row

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -34, 1, 0)
        nameLbl.Position = UDim2.new(0, 8, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.TextColor3 = Color3.fromRGB(255, 180, 180)
        nameLbl.TextSize = 12
        nameLbl.Font = Enum.Font.GothamMedium
        nameLbl.Text = name
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Parent = row

        local xBtn = Instance.new("TextButton")
        xBtn.Size = UDim2.new(0, 22, 0, 22)
        xBtn.Position = UDim2.new(1, -26, 0, 2)
        xBtn.BackgroundColor3 = Color3.fromRGB(120, 25, 35)
        xBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        xBtn.Font = Enum.Font.GothamBlack
        xBtn.TextSize = 12
        xBtn.Text = "X"
        xBtn.Parent = row
        local xc = Instance.new("UICorner"); xc.CornerRadius = UDim.new(0, 6); xc.Parent = xBtn
        xBtn.MouseButton1Click:Connect(function()
            Config.Whitelist[name] = nil
            RefreshWhitelistUI()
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

    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 560, 0, 320)
    f.Position = UDim2.new(0.5, -280, 0.5, -160)
    f.BackgroundColor3 = Color3.fromRGB(10, 6, 16)
    f.Parent = WLGui
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 14); fc.Parent = f
    local fs = Instance.new("UIStroke")
    fs.Thickness = 1.5; fs.Transparency = 0.15; fs.Parent = f
    local fsg = Instance.new("UIGradient")
    fsg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 23, 68)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(168, 85, 247)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 229, 255)),
    })
    fsg.Parent = fs

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 28)
    title.Position = UDim2.new(0, 10, 0, 6)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 15
    title.Text = "WHITELIST — клик по игроку добавит, X уберёт"
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = f

    local leftLbl = Instance.new("TextLabel")
    leftLbl.Size = UDim2.new(0.5, -15, 0, 20)
    leftLbl.Position = UDim2.new(0, 10, 0, 38)
    leftLbl.BackgroundTransparency = 1
    leftLbl.TextColor3 = Color3.fromRGB(0, 255, 136)
    leftLbl.TextSize = 12
    leftLbl.Font = Enum.Font.GothamBold
    leftLbl.Text = "Игроки на сервере"
    leftLbl.TextXAlignment = Enum.TextXAlignment.Left
    leftLbl.Parent = f

    local rightLbl = Instance.new("TextLabel")
    rightLbl.Size = UDim2.new(0.5, -15, 0, 20)
    rightLbl.Position = UDim2.new(0.5, 5, 0, 38)
    rightLbl.BackgroundTransparency = 1
    rightLbl.TextColor3 = Color3.fromRGB(255, 100, 120)
    rightLbl.TextSize = 12
    rightLbl.Font = Enum.Font.GothamBold
    rightLbl.Text = "В Whitelist"
    rightLbl.TextXAlignment = Enum.TextXAlignment.Left
    rightLbl.Parent = f

    WLPlayersList = Instance.new("ScrollingFrame")
    WLPlayersList.Size = UDim2.new(0.5, -15, 1, -70)
    WLPlayersList.Position = UDim2.new(0, 10, 0, 62)
    WLPlayersList.BackgroundColor3 = Color3.fromRGB(18, 12, 26)
    WLPlayersList.BackgroundTransparency = 0.4
    WLPlayersList.BorderSizePixel = 0
    WLPlayersList.ScrollBarThickness = 4
    WLPlayersList.ScrollBarImageColor3 = Color3.fromRGB(255, 23, 68)
    WLPlayersList.CanvasSize = UDim2.new(0, 0, 0, 0)
    WLPlayersList.Parent = f
    local lc = Instance.new("UICorner"); lc.CornerRadius = UDim.new(0, 8); lc.Parent = WLPlayersList

    WLList = Instance.new("ScrollingFrame")
    WLList.Size = UDim2.new(0.5, -15, 1, -70)
    WLList.Position = UDim2.new(0.5, 5, 0, 62)
    WLList.BackgroundColor3 = Color3.fromRGB(18, 12, 26)
    WLList.BackgroundTransparency = 0.4
    WLList.BorderSizePixel = 0
    WLList.ScrollBarThickness = 4
    WLList.ScrollBarImageColor3 = Color3.fromRGB(255, 23, 68)
    WLList.CanvasSize = UDim2.new(0, 0, 0, 0)
    WLList.Parent = f
    local rc2 = Instance.new("UICorner"); rc2.CornerRadius = UDim.new(0, 8); rc2.Parent = WLList

    RefreshWhitelistUI()
end

MakeToggle(WLTab, "Показать окно Whitelist", false, function(v) Config.WhitelistOpen = v end)
MakeParagraph(WLTab, "Как это работает",
    "Слева список игроков на сервере. Клик по нику — добавить в WL. В WL они не получат ESP/Hitbox. Справа список WL с крестиком X для удаления. Обновляется раз в секунду.")

task.spawn(function()
    while task.wait(1) do
        if Config.WhitelistOpen then
            if not WLGui then CreateWLGui() end
            RefreshWhitelistUI()
        else
            if WLGui then WLGui:Destroy(); WLGui = nil; WLPlayersList = nil; WLList = nil end
        end
    end
end)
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

    local nameText = Drawing.new("Text")
    nameText.Size = 15; nameText.Center = true; nameText.Outline = true; nameText.Visible = false

    ESP_Cache[player] = { Highlight = highlight, NameText = nameText, Conn = nil }

    ESP_Cache[player].Conn = RunService.RenderStepped:Connect(function()
        local cache = ESP_Cache[player]
        if not cache then return end
        local char = player.Character
        local loaded = char and char.Parent ~= nil
        local humanoid = loaded and char:FindFirstChildOfClass("Humanoid") or nil

        if not Config.ESP_Enabled or not loaded or not humanoid or humanoid.Health <= 0 then
            highlight.Enabled = false; nameText.Visible = false; return
        end
        if not IsEnemy(player) then
            highlight.Enabled = false; nameText.Visible = false; return
        end
        local head = char:FindFirstChild("Head")
        if not head then highlight.Enabled = false; nameText.Visible = false; return end

        highlight.Adornee = char
        highlight.Enabled = true
        local teamColor = player.Team and player.Team.TeamColor.Color or Color3.new(1,1,1)
        highlight.OutlineColor = teamColor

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
    end)
end

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(player)
    if ESP_Cache[player] then
        if ESP_Cache[player].Highlight then ESP_Cache[player].Highlight:Destroy() end
        if ESP_Cache[player].NameText then ESP_Cache[player].NameText:Remove() end
        if ESP_Cache[player].Conn then ESP_Cache[player].Conn:Disconnect() end
        ESP_Cache[player] = nil
    end
end)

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

RunService.RenderStepped:Connect(function()
    if not Config.ESP_Enabled then return end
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
        local teamColor = player.Team and player.Team.TeamColor.Color or Color3.new(1,1,1)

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
end)

LocalPlayer.CharacterAdded:Connect(function()
    for p, _ in pairs(OriginalData) do ResetHitbox(p) end
end)
local ChatUI = nil

local function SendMeMessage(text)
    if not text or text == "" then return false end
    local msg = "/me " .. text
    local success = false
    pcall(function()
        local TCS = game:GetService("TextChatService")
        if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TCS:FindFirstChild("TextChannels")
            if channels then
                local general = channels:FindFirstChild("RBXGeneral")
                if general then general:SendAsync(msg); success = true end
            end
        end
    end)
    if not success then
        pcall(function()
            local Chat = game:GetService("Chat")
            if LocalPlayer.Character then
                local head = LocalPlayer.Character:FindFirstChild("Head")
                if head then Chat:Chat(head, msg, Enum.ChatColor.White); success = true end
            end
        end)
    end
    return success
end

local function CreateChatUI()
    if ChatUI then return end
    ChatUI = Instance.new("ScreenGui")
    ChatUI.Name = "XVirusChat"
    ChatUI.Parent = CoreGui
    ChatUI.ResetOnSpawn = false
    ChatUI.IgnoreGuiInset = true

    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.new(0, 58, 0, 58)
    openBtn.Position = UDim2.new(1, -70, 0, 60)
    openBtn.BackgroundColor3 = Color3.fromRGB(255, 23, 68)
    openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    openBtn.Font = Enum.Font.GothamBlack
    openBtn.TextSize = 12
    openBtn.Text = "ЧАТ"
    openBtn.Parent = ChatUI
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = openBtn

    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(0, 370, 0, 50)
    inputFrame.Position = UDim2.new(0.5, -185, 1, -120)
    inputFrame.BackgroundColor3 = Color3.fromRGB(14, 10, 22)
    inputFrame.Visible = false
    inputFrame.Parent = ChatUI
    local ifc = Instance.new("UICorner"); ifc.CornerRadius = UDim.new(0, 10); ifc.Parent = inputFrame
    local ifs = Instance.new("UIStroke"); ifs.Color = Color3.fromRGB(255, 23, 68); ifs.Thickness = 1.5; ifs.Parent = inputFrame

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -85, 1, -10)
    textBox.Position = UDim2.new(0, 5, 0, 5)
    textBox.BackgroundColor3 = Color3.fromRGB(30, 20, 42)
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.PlaceholderText = "Текст для /me ..."
    textBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 140)
    textBox.Text = ""
    textBox.TextSize = 14
    textBox.Font = Enum.Font.Gotham
    textBox.ClearTextOnFocus = false
    textBox.Parent = inputFrame
    local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 6); tbc.Parent = textBox

    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0, 70, 1, -10)
    sendBtn.Position = UDim2.new(1, -75, 0, 5)
    sendBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
    sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sendBtn.Text = "→"
    sendBtn.TextSize = 22
    sendBtn.Font = Enum.Font.GothamBlack
    sendBtn.Parent = inputFrame
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 6); sbc.Parent = sendBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 26, 0, 26)
    closeBtn.Position = UDim2.new(1, -30, -1, 4)
    closeBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 40)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "X"
    closeBtn.TextSize = 12
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.Parent = inputFrame
    local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 6); cbc.Parent = closeBtn

    local function CloseInput()
        pcall(function() textBox:ReleaseFocus() end)
        inputFrame.Visible = false
        textBox.Text = ""
        openBtn.BackgroundColor3 = Color3.fromRGB(255, 23, 68)
    end
    local function SendAndClose()
        local text = textBox.Text
        if text and text ~= "" then SendMeMessage(text) end
        CloseInput()
    end
    openBtn.MouseButton1Click:Connect(function()
        inputFrame.Visible = not inputFrame.Visible
        if inputFrame.Visible then
            openBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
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

local function Notify(title, text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title, Text = text, Duration = duration or 5
        })
    end)
end

local function KickForAdmin(name)
    print("[X-VIRUS] ADMIN DETECTED: " .. tostring(name))
    pcall(function() LocalPlayer:Kick("anti ban") end)
    task.wait(0.2)
    pcall(function() game:Shutdown() end)
end

local function CreateFarmUI()
    if FarmUI then return end
    FarmUI = Instance.new("ScreenGui")
    FarmUI.Name = "XVirusFarm"
    FarmUI.Parent = CoreGui
    FarmUI.ResetOnSpawn = false
    FarmUI.IgnoreGuiInset = true

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 180, 0, 105)
    frame.Position = UDim2.new(1, -195, 0.5, -52)
    frame.BackgroundColor3 = Color3.fromRGB(10, 6, 16)
    frame.BackgroundTransparency = 0.2
    frame.Active = false
    frame.Parent = FarmUI
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 10); fc.Parent = frame
    local fs = Instance.new("UIStroke"); fs.Color = Color3.fromRGB(0, 255, 136); fs.Thickness = 1; fs.Transparency = 0.4; fs.Parent = frame

    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, -10, 0, 20)
    h.Position = UDim2.new(0, 5, 0, 3)
    h.BackgroundTransparency = 1
    h.TextColor3 = Color3.fromRGB(0, 255, 136)
    h.Text = "АВТОФАРМ"
    h.TextSize = 13
    h.Font = Enum.Font.GothamBlack
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = frame

    local nowLbl = Instance.new("TextLabel")
    nowLbl.Size = UDim2.new(1, -10, 0, 18)
    nowLbl.Position = UDim2.new(0, 5, 0, 26)
    nowLbl.BackgroundTransparency = 1
    nowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nowLbl.TextSize = 12
    nowLbl.Font = Enum.Font.Gotham
    nowLbl.TextXAlignment = Enum.TextXAlignment.Left
    nowLbl.Text = "Сейчас: ..."
    nowLbl.Parent = frame

    local beforeLbl = Instance.new("TextLabel")
    beforeLbl.Size = UDim2.new(1, -10, 0, 18)
    beforeLbl.Position = UDim2.new(0, 5, 0, 46)
    beforeLbl.BackgroundTransparency = 1
    beforeLbl.TextColor3 = Color3.fromRGB(160, 160, 180)
    beforeLbl.TextSize = 12
    beforeLbl.Font = Enum.Font.Gotham
    beforeLbl.TextXAlignment = Enum.TextXAlignment.Left
    beforeLbl.Text = "Было: ..."
    beforeLbl.Parent = frame

    local gainedLbl = Instance.new("TextLabel")
    gainedLbl.Size = UDim2.new(1, -10, 0, 18)
    gainedLbl.Position = UDim2.new(0, 5, 0, 66)
    gainedLbl.BackgroundTransparency = 1
    gainedLbl.TextColor3 = Color3.fromRGB(0, 255, 136)
    gainedLbl.TextSize = 12
    gainedLbl.Font = Enum.Font.GothamBold
    gainedLbl.TextXAlignment = Enum.TextXAlignment.Left
    gainedLbl.Text = "Получено: 0"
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
    if isSettingToggle then return end
    if v then
        local admins = GetAdminsOnServer()
        if #admins > 0 then
            local shown = admins
            if #shown > 5 then
                shown = {}
                for i = 1, 5 do table.insert(shown, admins[i]) end
                table.insert(shown, "...+" .. (#admins - 5))
            end
            Notify("❌ НЕЛЬЗЯ ВКЛЮЧИТЬ", #admins .. " админ(ов): " .. table.concat(shown, ", "), 10)
            isSettingToggle = true
            task.wait(0.05)
            if FarmToggle then pcall(function() FarmToggle:Set(false, true) end) end
            isSettingToggle = false
            Config.AutoFarm_Enabled = false
            return
        end
        Config.AutoFarm_Enabled = true
        Notify("✅ Автофарм запущен", "Админов нет. Персонаж спрятан.", 5)
        StartFarm()
    else
        Config.AutoFarm_Enabled = false
        StopFarm()
        Notify("Автофарм выключен", "Персонаж возвращён на место.", 5)
    end
end)

Players.PlayerAdded:Connect(function(player)
    if Config.AutoFarm_Enabled and IsAdmin(player.Name) then KickForAdmin(player.Name) end
end)

LocalPlayer.CharacterAdded:Connect(function()
    if Config.AutoFarm_Enabled then
        task.wait(1)
        Config.FarmSavedPos = nil
        Config.FarmSavedParts = {}
        StartFarm()
    end
end)

task.spawn(function()
    while task.wait(1) do
        if Config.AutoFarm_Enabled and FarmLabels.Now then
            local ls = LocalPlayer:FindFirstChild("leaderstats")
            local mins = ls and ls:FindFirstChild("Minutes")
            if mins then
                local cur = mins.Value
                local before = Config.MinutesBeforeFarm
                FarmLabels.Now.Text = "Сейчас: " .. tostring(cur)
                FarmLabels.Before.Text = "Было: " .. tostring(before)
                FarmLabels.Gained.Text = "Получено: " .. (cur - before)
            end
        end
    end
end)

Notify("X-VIRUS [Zero-day virus]", "Private build loaded. Добро пожаловать.", 6)
