local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP_Enabled = true,
    Fullbright_Enabled = false,
    HITBOX_SIZE = 10,
    CUBE_TRANSPARENCY = 0.5,
    HelmetMode = "helmet",
    AutoFarm_Enabled = false,
    FarmPos = Vector3.new(0, -15000, 0),
    FarmSavedPos = nil,
    FarmSavedParts = {},
    MinutesBeforeFarm = 0,
    Whitelist = {},
    AdminNames = {
        "xiao_mamacaco","ls223366nn","Koshka543234","AM_BOGUS","Tfodgad","Hatter_DENDI656",
        "Ceyanitaro","denis_1234432121","exxformed","KRML111","Mr_Klyk","thomas96183","Thomas96183",
        "CUMLL111mm","a0eRI3456666","WolElyde","bezrukii199","keti200011yes","Maks472800",
        "Deradaz1919","fgrhdrzgt","ggggggggggweds","sadfg3214","Thank_ID","Serias227","Ablivion_2503",
        "Alotesd","Egorlol43","hrdmvk","Lodi_ss","viropro_dodatop","Adablanco_47","Japan1137",
        "PROHAKER26gh","no_name324564","okulaleon","russiangamero","Uwas_228","MakaR_T13",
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
            if TeamToggles[teamName] then TeamToggles[teamName]:Set(isEnemyByDefault) end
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

local Window = Rayfield:CreateWindow({ Name = "Virus RP | Ultimate", LoadingTitle = "Загрузка...", ConfigurationSaving = { Enabled = false }, KeySystem = false })

local MainTab = Window:CreateTab("Основное", nil)
local VisualTab = Window:CreateTab("Визуал", nil)
local RadioTab = Window:CreateTab("Рация", nil)
local AllTeamsTab = Window:CreateTab("CUSTOM TEAMS", nil)
local WhitelistTab = Window:CreateTab("Whitelist", nil)
local ChatTab = Window:CreateTab("Чат", nil)
local AutoFarmTab = Window:CreateTab("Автофарм", nil)

local HelmetToggle, NoHelmetToggle
local helmetEnabled = true
local noHelmetEnabled = false

HelmetToggle = MainTab:CreateToggle({
   Name = "ESP + Hitbox (Шлем)", CurrentValue = true, Flag = "Helmet_Toggle",
   Callback = function(Value)
       helmetEnabled = Value
       if Value then
           Config.HelmetMode = "helmet"
           if noHelmetEnabled then
               noHelmetEnabled = false
               if NoHelmetToggle then NoHelmetToggle:Set(false) end
           end
       end
       Config.ESP_Enabled = helmetEnabled or noHelmetEnabled
   end,
})

NoHelmetToggle = MainTab:CreateToggle({
   Name = "ESP + Hitbox (NO Шлем)", CurrentValue = false, Flag = "NoHelmet_Toggle",
   Callback = function(Value)
       noHelmetEnabled = Value
       if Value then
           Config.HelmetMode = "nohelmet"
           if helmetEnabled then
               helmetEnabled = false
               if HelmetToggle then HelmetToggle:Set(false) end
           end
       end
       Config.ESP_Enabled = helmetEnabled or noHelmetEnabled
   end,
})

VisualTab:CreateToggle({ Name = "Fullbright", CurrentValue = false, Flag = "Fullbright_Toggle", Callback = function(Value) Config.Fullbright_Enabled = Value; SetFullbright(Value) end })

local function PressKey(keyCode)
    VirtualInputManager:SendKeyEvent(true, keyCode, false, game); task.wait(0.1); VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
end
RadioTab:CreateButton({ Name = "BBL Рация (F3)", Callback = function() PressKey(Enum.KeyCode.F3) end })
RadioTab:CreateButton({ Name = "COR Рация (F4)", Callback = function() PressKey(Enum.KeyCode.F4) end })

for _, teamName in ipairs(AllTeams) do
    local toggle = AllTeamsTab:CreateToggle({
        Name = teamName, CurrentValue = false,
        Callback = function(Value) if not isUpdatingUI then ManualOverrides[teamName] = Value end end,
    })
    TeamToggles[teamName] = toggle
end

local whitelistTextBox = WhitelistTab:CreateTextBox({
    Name = "Ник игрока", PlaceholderText = "Введите ник...", CurrentValue = "", Flag = "Whitelist_Input", Callback = function(Value) end,
})
local whitelistParagraph = WhitelistTab:CreateParagraph({ Title = "Текущий Whitelist", Content = "Whitelist: (пусто)" })

local function UpdateWhitelistLabel()
    local names = {}
    for name, _ in pairs(Config.Whitelist) do table.insert(names, name) end
    if whitelistParagraph then
        whitelistParagraph:Set("Whitelist: " .. (#names > 0 and table.concat(names, ", ") or "(пусто)"))
    end
end

WhitelistTab:CreateButton({
    Name = "Добавить в Whitelist",
    Callback = function()
        local name = whitelistTextBox:Get()
        if name and name ~= "" then Config.Whitelist[name] = true; UpdateWhitelistLabel() end
    end,
})
WhitelistTab:CreateButton({
    Name = "Удалить из Whitelist",
    Callback = function()
        local name = whitelistTextBox:Get()
        if name and name ~= "" then Config.Whitelist[name] = nil; UpdateWhitelistLabel() end
    end,
})
WhitelistTab:CreateButton({
    Name = "Очистить Whitelist",
    Callback = function() Config.Whitelist = {}; UpdateWhitelistLabel() end,
})

task.spawn(function() task.wait(1); UpdateTeamUI() end)
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(UpdateTeamUI)
local ESP_Cache = {}
local OriginalData = {}

local ESP_Container = Instance.new("Folder")
ESP_Container.Name = "ESP_Container"
ESP_Container.Parent = Workspace

local function ResetHitbox(player)
    if OriginalData[player] then
        local d = OriginalData[player]
        if d.Head and d.Head.Parent then
            d.Head.Size = d.HeadSize
            d.Head.Transparency = d.HeadTransparency
            d.Head.Color = d.HeadColor
        end
        if d.HelmetHandle and d.HelmetHandle.Parent then
            d.HelmetHandle.Size = d.HelmetSize
            d.HelmetHandle.Transparency = d.HelmetTransparency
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

local function CreateESP(player)
    if player == LocalPlayer then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight_" .. player.Name
    highlight.FillTransparency = 1
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = ESP_Container

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Billboard_" .. player.Name
    billboard.Size = UDim2.new(0, 200, 0, 30)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 500
    billboard.Parent = ESP_Container

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.TextStrokeTransparency = 0
    text.TextStrokeColor3 = Color3.fromRGB(0,0,0)
    text.TextColor3 = Color3.fromRGB(255,255,255)
    text.TextScaled = true
    text.Font = Enum.Font.SourceSansBold
    text.Text = player.Name
    text.Parent = billboard

    ESP_Cache[player] = {Highlight=highlight, Billboard=billboard, Text=text, Conn=nil}

    local function updateAdornee(character)
        if not character then return end
        highlight.Adornee = character
        local head = character:FindFirstChild("Head")
        if head then billboard.Adornee = head end
        local humanoid = character:WaitForChild("Humanoid", 5)
        if humanoid then
            humanoid.Died:Connect(function()
                ResetHitbox(player)
                highlight.Enabled = false
                billboard.Enabled = false
            end)
        end
    end

    if player.Character then updateAdornee(player.Character) end
    player.CharacterAdded:Connect(function(character)
        task.wait(0.3)
        updateAdornee(character)
    end)

    ESP_Cache[player].Conn = RunService.RenderStepped:Connect(function()
        local char = player.Character
        if not char then return end
        if highlight.Adornee ~= char then highlight.Adornee = char end
        local head = char:FindFirstChild("Head")
        if head and billboard.Adornee ~= head then billboard.Adornee = head end

        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not Config.ESP_Enabled or not humanoid or humanoid.Health <= 0 then
            highlight.Enabled = false; billboard.Enabled = false; return
        end
        if not IsEnemy(player) then
            highlight.Enabled = false; billboard.Enabled = false; return
        end
        highlight.Enabled = true; billboard.Enabled = true
        local teamColor = player.Team and player.Team.TeamColor.Color or Color3.new(1,1,1)
        highlight.OutlineColor = teamColor
        text.TextColor3 = teamColor
        local teamName = player.Team and player.Team.Name or "No Team"
        text.Text = player.Name .. " [" .. teamName .. "]"
    end)
end

RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not Config.ESP_Enabled or not IsEnemy(player) or not char or not head or not humanoid or humanoid.Health <= 0 then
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
        if Config.HelmetMode == "helmet" then
            if data.HelmetHandle and data.HelmetHandle.Parent then
                data.HelmetHandle.Size = Vector3.new(Config.HITBOX_SIZE + 0.5, Config.HITBOX_SIZE + 0.5, Config.HITBOX_SIZE + 0.5)
                data.HelmetHandle.Transparency = 1
            end
        else
            if data.HelmetHandle and data.HelmetHandle.Parent then
                if data.HelmetHandle.Size ~= data.HelmetSize or data.HelmetHandle.Transparency ~= data.HelmetTransparency then
                    data.HelmetHandle.Size = data.HelmetSize
                    data.HelmetHandle.Transparency = data.HelmetTransparency
                end
            end
        end
    end
end)

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(player)
    if ESP_Cache[player] then
        if ESP_Cache[player].Highlight then ESP_Cache[player].Highlight:Destroy() end
        if ESP_Cache[player].Billboard then ESP_Cache[player].Billboard:Destroy() end
        if ESP_Cache[player].Conn then ESP_Cache[player].Conn:Disconnect() end
        ESP_Cache[player] = nil
    end
    ResetHitbox(player)
end)

local ChatUI = nil
local function SendMeMessage(text)
    if not text or text == "" then return false end
    local msg = "/me " .. text
    local success = false
    pcall(function()
        local TextChatService = game:GetService("TextChatService")
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TextChatService:FindFirstChild("TextChannels")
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
    ChatUI.Name = "CustomChatUI"
    ChatUI.Parent = game:GetService("CoreGui")
    ChatUI.ResetOnSpawn = false
    ChatUI.IgnoreGuiInset = true

    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.new(0, 60, 0, 60)
    openBtn.Position = UDim2.new(1, -75, 0, 60)
    openBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
    openBtn.BackgroundTransparency = 0.3
    openBtn.TextColor3 = Color3.fromRGB(255,255,255)
    openBtn.Font = Enum.Font.SourceSansBold
    openBtn.TextSize = 13
    openBtn.Text = "ЧАТ"
    openBtn.ZIndex = 100
    openBtn.Parent = ChatUI
    local corner = Instance.new("UICorner"); corner.CornerRadius=UDim.new(1,0); corner.Parent=openBtn

    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(0, 370, 0, 50)
    inputFrame.Position = UDim2.new(0.5, -185, 1, -120)
    inputFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
    inputFrame.BackgroundTransparency = 0.1
    inputFrame.Visible = false
    inputFrame.ZIndex = 101
    inputFrame.Parent = ChatUI
    local ifCorner = Instance.new("UICorner"); ifCorner.CornerRadius=UDim.new(0,8); ifCorner.Parent=inputFrame

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -85, 1, -10)
    textBox.Position = UDim2.new(0, 5, 0, 5)
    textBox.BackgroundColor3 = Color3.fromRGB(60,60,60)
    textBox.TextColor3 = Color3.fromRGB(255,255,255)
    textBox.PlaceholderText = "Текст для /me ..."
    textBox.PlaceholderColor3 = Color3.fromRGB(150,150,150)
    textBox.Text = ""
    textBox.TextSize = 14
    textBox.Font = Enum.Font.SourceSans
    textBox.ZIndex = 102
    textBox.ClearTextOnFocus = false
    textBox.Parent = inputFrame

    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0, 70, 1, -10)
    sendBtn.Position = UDim2.new(1, -75, 0, 5)
    sendBtn.BackgroundColor3 = Color3.fromRGB(0,130,0)
    sendBtn.TextColor3 = Color3.fromRGB(255,255,255)
    sendBtn.Text = "→"
    sendBtn.TextSize = 22
    sendBtn.Font = Enum.Font.SourceSansBold
    sendBtn.ZIndex = 102
    sendBtn.Parent = inputFrame

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, -1, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(120,0,0)
    closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    closeBtn.Text = "X"
    closeBtn.TextSize = 14
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.ZIndex = 102
    closeBtn.Parent = inputFrame

    local function CloseInput()
        pcall(function() textBox:ReleaseFocus() end)
        inputFrame.Visible = false; textBox.Text = ""; openBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
    end
    local function SendAndClose()
        local text = textBox.Text
        if text and text ~= "" then SendMeMessage(text) end
        CloseInput()
    end
    openBtn.MouseButton1Click:Connect(function()
        inputFrame.Visible = not inputFrame.Visible
        if inputFrame.Visible then
            openBtn.BackgroundColor3 = Color3.fromRGB(0,130,0)
            task.wait()
            pcall(function() textBox:CaptureFocus() end)
        else CloseInput() end
    end)
    sendBtn.MouseButton1Click:Connect(SendAndClose)
    closeBtn.MouseButton1Click:Connect(CloseInput)
    textBox.FocusLost:Connect(function(enterPressed) if enterPressed then SendAndClose() end end)
end

local function DestroyChatUI() if ChatUI then ChatUI:Destroy(); ChatUI=nil end end

ChatTab:CreateToggle({
    Name = "Показать кнопку чата на экране", CurrentValue = false, Flag = "ChatUI_Toggle",
    Callback = function(Value) if Value then CreateChatUI() else DestroyChatUI() end end,
})
local FarmUI = nil
local FarmLabels = {}
local FarmToggle = nil
local isSettingToggle = false

local function IsAdmin(name)
    for _, adminName in ipairs(Config.AdminNames) do
        if name == adminName then return true end
    end
    return false
end

local function GetAdminsOnServer()
    local admins = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if IsAdmin(p.Name) then table.insert(admins, p.Name) end
    end
    return admins
end

local function Notify(title, text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = title, Text = text, Duration = duration or 5 })
    end)
end

local function KickForAdmin(adminName)
    print("[Автофарм] АДМИН ЗАШЁЛ: " .. tostring(adminName) .. " -> Кик")
    pcall(function() LocalPlayer:Kick("anti ban") end)
    task.wait(0.2)
    pcall(function() game:Shutdown() end)
end

local function CreateFarmUI()
    if FarmUI then return end
    FarmUI = Instance.new("ScreenGui")
    FarmUI.Name = "AutoFarmUI"
    FarmUI.Parent = game:GetService("CoreGui")
    FarmUI.ResetOnSpawn = false
    FarmUI.IgnoreGuiInset = true

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 180, 0, 105)
    frame.Position = UDim2.new(1, -195, 0.5, -52)
    frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
    frame.BackgroundTransparency = 0.35
    frame.Active = false
    frame.Parent = FarmUI

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, -10, 0, 20)
    header.Position = UDim2.new(0, 5, 0, 3)
    header.BackgroundTransparency = 1
    header.TextColor3 = Color3.fromRGB(0,255,0)
    header.Text = "АВТОФАРМ"
    header.TextSize = 14
    header.Font = Enum.Font.SourceSansBold
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Parent = frame

    local nowLbl = Instance.new("TextLabel")
    nowLbl.Size = UDim2.new(1, -10, 0, 18)
    nowLbl.Position = UDim2.new(0, 5, 0, 25)
    nowLbl.BackgroundTransparency = 1
    nowLbl.TextColor3 = Color3.fromRGB(255,255,255)
    nowLbl.TextSize = 13
    nowLbl.Font = Enum.Font.SourceSans
    nowLbl.TextXAlignment = Enum.TextXAlignment.Left
    nowLbl.Text = "Сейчас: ..."
    nowLbl.Parent = frame

    local beforeLbl = Instance.new("TextLabel")
    beforeLbl.Size = UDim2.new(1, -10, 0, 18)
    beforeLbl.Position = UDim2.new(0, 5, 0, 45)
    beforeLbl.BackgroundTransparency = 1
    beforeLbl.TextColor3 = Color3.fromRGB(180,180,180)
    beforeLbl.TextSize = 13
    beforeLbl.Font = Enum.Font.SourceSans
    beforeLbl.TextXAlignment = Enum.TextXAlignment.Left
    beforeLbl.Text = "Было: ..."
    beforeLbl.Parent = frame

    local gainedLbl = Instance.new("TextLabel")
    gainedLbl.Size = UDim2.new(1, -10, 0, 18)
    gainedLbl.Position = UDim2.new(0, 5, 0, 65)
    gainedLbl.BackgroundTransparency = 1
    gainedLbl.TextColor3 = Color3.fromRGB(0,255,0)
    gainedLbl.TextSize = 13
    gainedLbl.Font = Enum.Font.SourceSansBold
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

FarmToggle = AutoFarmTab:CreateToggle({
    Name = "Автофарм минут (невидимый)", CurrentValue = false, Flag = "AutoFarm_Toggle",
    Callback = function(Value)
        if isSettingToggle then return end
        if Value then
            local admins = GetAdminsOnServer()
            if #admins > 0 then
                local shown = admins
                if #shown > 5 then
                    shown = {}
                    for i = 1, 5 do table.insert(shown, admins[i]) end
                    table.insert(shown, "...+" .. (#admins - 5))
                end
                local msg = #admins .. " админ(ов): " .. table.concat(shown, ", ")
                Notify("❌ НЕЛЬЗЯ ВКЛЮЧИТЬ", msg, 10)
                warn("[Автофарм] Заблокировано. " .. msg)
                isSettingToggle = true
                task.wait(0.05)
                if FarmToggle then pcall(function() FarmToggle:Set(false) end) end
                isSettingToggle = false
                Config.AutoFarm_Enabled = false
                return
            end
            Config.AutoFarm_Enabled = true
            Notify("✅ Автофарм запущен", "Админов на сервере нет. Персонаж спрятан.", 5)
            StartFarm()
        else
            Config.AutoFarm_Enabled = false
            StopFarm()
            Notify("Автофарм выключен", "Персонаж возвращён на место.", 5)
        end
    end,
})

Players.PlayerAdded:Connect(function(player)
    if Config.AutoFarm_Enabled and IsAdmin(player.Name) then KickForAdmin(player.Name) end
end)

LocalPlayer.CharacterAdded:Connect(function(newChar)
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
                local gained = cur - before
                FarmLabels.Now.Text = "Сейчас: " .. tostring(cur)
                FarmLabels.Before.Text = "Было: " .. tostring(before)
                FarmLabels.Gained.Text = "Получено: " .. tostring(gained)
            end
        end
    end
end)

Rayfield:Notify({ Title = "Скрипт загружен!", Content = "ESP/Hitbox разделены. Добавлен Whitelist. Обводка исправлена.", Duration = 5, Image = 4483362458 })
