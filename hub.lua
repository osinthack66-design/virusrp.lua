--[[
    VIRUS RP ULTIMATE SCRIPT (v2.4)
    + Вкладка "Чат" с кнопкой в верхнем правом углу
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Config = { ESP_Enabled = true, Fullbright_Enabled = false, HITBOX_SIZE = 10, CUBE_TRANSPARENCY = 0.5 }

local AllTeams = {
    "Security Cadet", "Security Lieutenant", "Security Commander", "S.F.G. Cadet", "S.F.G. Commander",
    "Technical Staff", "Senior Researcher", "Researcher", "Medical staff", "Janitor", "Facility Manager",
    "Doctor of Science", "Containment Specialist", "Containment Commander", "S.B.A.", "Административное Дело", "B.H.S.",
    "Aurum", "United Raiders Union", "MWA", "C.o.R.", "C.o.R Commander", "C.o.R. Juggernaut",
    "Test Subject", "Elite Test Subject", "Leader Test Subject"
}

local FoundationTeams = {
    ["Security Cadet"] = true, ["Security Lieutenant"] = true, ["Security Commander"] = true, ["S.F.G. Cadet"] = true, ["S.F.G. Commander"] = true,
    ["Technical Staff"] = true, ["Senior Researcher"] = true, ["Researcher"] = true, ["Medical staff"] = true, ["Janitor"] = true, ["Facility Manager"] = true,
    ["Doctor of Science"] = true, ["Containment Specialist"] = true, ["Containment Commander"] = true, ["S.B.A."] = true, ["Административное Дело"] = true, ["B.H.S."] = true, ["Aurum"] = true
}
local ChaosTeams = {
    ["United Raiders Union"] = true, ["MWA"] = true, ["C.o.R."] = true, ["C.o.R Commander"] = true, ["C.o.R. Juggernaut"] = true,
    ["Test Subject"] = true, ["Elite Test Subject"] = true, ["Leader Test Subject"] = true
}

local ManualOverrides = {}
local isUpdatingUI = false
local TeamToggles = {}

local function IsEnemy(player)
    local myTeam = LocalPlayer.Team and LocalPlayer.Team.Name
    local pTeam = player.Team and player.Team.Name
    if not pTeam then return false end
    if myTeam == pTeam then return false end 
    if ManualOverrides[pTeam] ~= nil then return ManualOverrides[pTeam] end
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

local originalLighting = { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, OutdoorAmbient = Lighting.OutdoorAmbient }
local function SetFullbright(state)
    if state then
        Lighting.Brightness = 2; Lighting.ClockTime = 12; Lighting.FogEnd = 100000; Lighting.GlobalShadows = false; Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    else
        Lighting.Brightness = originalLighting.Brightness; Lighting.ClockTime = originalLighting.ClockTime; Lighting.FogEnd = originalLighting.FogEnd; Lighting.GlobalShadows = originalLighting.GlobalShadows; Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
    end
end

local Window = Rayfield:CreateWindow({ Name = "Virus RP | Ultimate", LoadingTitle = "Загрузка...", ConfigurationSaving = { Enabled = false }, KeySystem = false })

local MainTab = Window:CreateTab("Основное", nil)
local VisualTab = Window:CreateTab("Визуал", nil)
local RadioTab = Window:CreateTab("Рация", nil)
local CustomTab = Window:CreateTab("Кастом команды", nil)
local AllTeamsTab = Window:CreateTab("CUSTOM TEAMS", nil)
local ChatTab = Window:CreateTab("Чат", nil)

MainTab:CreateToggle({
   Name = "ESP + Hitbox (Шлем)", CurrentValue = true, Flag = "ESP_Toggle",
   Callback = function(Value)
       Config.ESP_Enabled = Value
       if not Value then
           for _, p in ipairs(Players:GetPlayers()) do
               if p.Character then
                   local head = p.Character:FindFirstChild("Head")
                   if head then head.Size = Vector3.new(1.2, 1.2, 1.2) end
                   local prot = p.Character:FindFirstChild("Protection")
                   if prot and prot:FindFirstChild("Handle") then prot.Handle.Size = Vector3.new(1.5, 1, 0.2); prot.Handle.Transparency = 0 end
               end
           end
       end
   end,
})

VisualTab:CreateToggle({ Name = "Fullbright", CurrentValue = false, Flag = "Fullbright_Toggle", Callback = function(Value) Config.Fullbright_Enabled = Value; SetFullbright(Value) end })

local function PressKey(keyCode)
    VirtualInputManager:SendKeyEvent(true, keyCode, false, game); task.wait(0.1); VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
end
RadioTab:CreateButton({ Name = "BBL Рация (F3)", Callback = function() PressKey(Enum.KeyCode.F3) end })
RadioTab:CreateButton({ Name = "COR Рация (F4)", Callback = function() PressKey(Enum.KeyCode.F4) end })

CustomTab:CreateToggle({
   Name = "COR + URU (Всегда враги)", CurrentValue = false,
   Callback = function(Value)
       local teams = {"United Raiders Union", "C.o.R.", "C.o.R Commander", "C.o.R. Juggernaut"}
       isUpdatingUI = true
       for _, t in ipairs(teams) do ManualOverrides[t] = Value; if TeamToggles[t] then TeamToggles[t]:Set(Value) end end
       isUpdatingUI = false
   end,
})
CustomTab:CreateToggle({
   Name = "F CLASS (Все тестовики)", CurrentValue = false,
   Callback = function(Value)
       local teams = {"Test Subject", "Elite Test Subject", "Leader Test Subject"}
       isUpdatingUI = true
       for _, t in ipairs(teams) do ManualOverrides[t] = Value; if TeamToggles[t] then TeamToggles[t]:Set(Value) end end
       isUpdatingUI = false
   end,
})

for _, teamName in ipairs(AllTeams) do
    local toggle = AllTeamsTab:CreateToggle({
        Name = teamName, CurrentValue = false,
        Callback = function(Value) if not isUpdatingUI then ManualOverrides[teamName] = Value end end,
    })
    TeamToggles[teamName] = toggle
end

task.spawn(function() task.wait(1); UpdateTeamUI() end)
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(UpdateTeamUI)
-- ==========================================
-- === ESP СИСТЕМА И ХИТБОКС ===
-- ==========================================
local ESP_Cache = {}
local OriginalData = {}

local function ResetHitbox(player)
    if OriginalData[player] then
        local d = OriginalData[player]
        if d.Head and d.Head.Parent then d.Head.Size = d.HeadSize; d.Head.Transparency = d.HeadTransparency; d.Head.Color = d.HeadColor end
        if d.HelmetHandle and d.HelmetHandle.Parent then d.HelmetHandle.Size = d.HelmetSize; d.HelmetHandle.Transparency = d.HelmetTransparency end
        OriginalData[player] = nil
    end
end

local function CreateESP(player)
    if player == LocalPlayer then return end
    local highlight = Instance.new("Highlight"); highlight.FillTransparency = 1; highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    local nameText = Drawing.new("Text"); nameText.Size = 16; nameText.Center = true; nameText.Outline = true; nameText.Visible = false
    ESP_Cache[player] = {Highlight = highlight, NameText = nameText, Conn = nil}
    
    local function OnCharacterAdded(character)
        local humanoid = character:WaitForChild("Humanoid", 5)
        if humanoid then
            humanoid.Died:Connect(function()
                ResetHitbox(player)
                highlight.Enabled = false
                nameText.Visible = false
            end)
        end
    end
    if player.Character then OnCharacterAdded(player.Character) end
    player.CharacterAdded:Connect(OnCharacterAdded)

    ESP_Cache[player].Conn = RunService.RenderStepped:Connect(function()
        local char = player.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not Config.ESP_Enabled or not char or not humanoid or humanoid.Health <= 0 or not char:FindFirstChild("Head") then 
            highlight.Enabled = false; nameText.Visible = false; return 
        end
        if not IsEnemy(player) then highlight.Enabled = false; nameText.Visible = false; return end
        
        highlight.Enabled = true; highlight.Adornee = char
        local teamColor = player.Team and player.Team.TeamColor.Color or Color3.new(1,1,1)
        highlight.OutlineColor = teamColor
        local pos, onScreen = Camera:WorldToViewportPoint(char.Head.Position + Vector3.new(0,3,0))
        if onScreen then
            nameText.Visible = true; nameText.Position = Vector2.new(pos.X, pos.Y); nameText.Color = teamColor
            local teamName = player.Team and player.Team.Name or "No Team"
            nameText.Text = player.Name .. " [" .. teamName .. "]"
        else nameText.Visible = false end
    end)
    highlight.Parent = player.Character or player.CharacterAdded:Wait()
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
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")

        if not Config.ESP_Enabled or not IsEnemy(player) or not char or not head or not humanoid or humanoid.Health <= 0 then
            ResetHitbox(player)
            continue
        end
        if not IsVisible(char, head) then ResetHitbox(player); continue end

        local helmetHandle = GetHelmetHandle(char)
        if not OriginalData[player] then
            OriginalData[player] = { Head = head, HeadSize = head.Size, HeadTransparency = head.Transparency, HeadColor = head.Color, HelmetHandle = helmetHandle, HelmetSize = helmetHandle and helmetHandle.Size or nil, HelmetTransparency = helmetHandle and helmetHandle.Transparency or nil }
        end
        local data = OriginalData[player]
        head.Size = Vector3.new(Config.HITBOX_SIZE, Config.HITBOX_SIZE, Config.HITBOX_SIZE)
        head.Transparency = Config.CUBE_TRANSPARENCY
        head.Color = player.Team and player.Team.TeamColor.Color or Color3.new(1,1,1)
        if data.HelmetHandle and data.HelmetHandle.Parent then
            data.HelmetHandle.Size = Vector3.new(Config.HITBOX_SIZE + 0.5, Config.HITBOX_SIZE + 0.5, Config.HITBOX_SIZE + 0.5)
            data.HelmetHandle.Transparency = 1
        end
    end
end)

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(player)
    if ESP_Cache[player] then ESP_Cache[player].Highlight:Destroy(); ESP_Cache[player].NameText:Remove(); ESP_Cache[player].Conn:Disconnect(); ESP_Cache[player] = nil end
    ResetHitbox(player)
end)

-- ==========================================
-- === СИСТЕМА ЧАТА (/me) ===
-- ==========================================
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
                if general then
                    general:SendAsync(msg)
                    success = true
                end
            end
        end
    end)
    
    if not success then
        pcall(function()
            local Chat = game:GetService("Chat")
            if LocalPlayer.Character then
                local head = LocalPlayer.Character:FindFirstChild("Head")
                if head then
                    Chat:Chat(head, msg, Enum.ChatColor.White)
                    success = true
                end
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
    
    -- Кнопка "ЧАТ" в ВЕРХНЕМ ПРАВОМ УГЛУ
    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.new(0, 60, 0, 60)
    openBtn.Position = UDim2.new(1, -75, 0, 60)
    openBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    openBtn.BackgroundTransparency = 0.3
    openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    openBtn.Font = Enum.Font.SourceSansBold
    openBtn.TextSize = 13
    openBtn.Text = "ЧАТ"
    openBtn.ZIndex = 100
    openBtn.Parent = ChatUI
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = openBtn
    
    -- Панель ввода (внизу по центру)
    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(0, 370, 0, 50)
    inputFrame.Position = UDim2.new(0.5, -185, 1, -120)
    inputFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    inputFrame.BackgroundTransparency = 0.1
    inputFrame.Visible = false
    inputFrame.ZIndex = 101
    inputFrame.Parent = ChatUI
    local ifCorner = Instance.new("UICorner")
    ifCorner.CornerRadius = UDim.new(0, 8)
    ifCorner.Parent = inputFrame
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -85, 1, -10)
    textBox.Position = UDim2.new(0, 5, 0, 5)
    textBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.PlaceholderText = "Текст для /me ..."
    textBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
    textBox.Text = ""
    textBox.TextSize = 14
    textBox.Font = Enum.Font.SourceSans
    textBox.ZIndex = 102
    textBox.ClearTextOnFocus = false
    textBox.TextWrapped = false
    textBox.Parent = inputFrame
    
    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0, 70, 1, -10)
    sendBtn.Position = UDim2.new(1, -75, 0, 5)
    sendBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 0)
    sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sendBtn.Text = "→"
    sendBtn.TextSize = 22
    sendBtn.Font = Enum.Font.SourceSansBold
    sendBtn.ZIndex = 102
    sendBtn.Parent = inputFrame
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, -1, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "X"
    closeBtn.TextSize = 14
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.ZIndex = 102
    closeBtn.Parent = inputFrame
    
    local function CloseInput()
        pcall(function() textBox:ReleaseFocus() end)
        inputFrame.Visible = false
        textBox.Text = ""
        openBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    end
    
    local function SendAndClose()
        local text = textBox.Text
        if text and text ~= "" then SendMeMessage(text) end
        CloseInput()
    end
    
    openBtn.MouseButton1Click:Connect(function()
        inputFrame.Visible = not inputFrame.Visible
        if inputFrame.Visible then
            openBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 0)
            task.wait()
            pcall(function() textBox:CaptureFocus() end)
        else
            CloseInput()
        end
    end)
    
    sendBtn.MouseButton1Click:Connect(SendAndClose)
    closeBtn.MouseButton1Click:Connect(CloseInput)
    
    textBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then SendAndClose() end
    end)
end

local function DestroyChatUI()
    if ChatUI then ChatUI:Destroy(); ChatUI = nil end
end

ChatTab:CreateToggle({
    Name = "Показать кнопку чата на экране",
    CurrentValue = false,
    Flag = "ChatUI_Toggle",
    Callback = function(Value)
        if Value then CreateChatUI() else DestroyChatUI() end
    end,
})

Rayfield:Notify({ Title = "Скрипт загружен!", Content = "Кнопка чата в верхнем правом углу", Duration = 5, Image = 4483362458 })
