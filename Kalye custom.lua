-- Kalye Custom Script | Nurse + Auto Delivery + Hitbox + Auto Sprint + Chat Unlocker + Auto Anti-AFK + Auto Deposit
-- Right Shift toggles the menu.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

-- Unload handling
local Environment = typeof(getgenv) == "function" and getgenv() or nil
if Environment and typeof(Environment.KalyeScriptUnload) == "function" then
    pcall(Environment.KalyeScriptUnload)
end

local Connections = {}
local Unload
local Destroyed = false

local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

----------------------------------------------------------------
-- Config
----------------------------------------------------------------
local Config = {
    Nurse = {
        RetryDelay = 2,
        HoldTimeout = 10,
        LoopWait = 1,
        StepWait = 0.1,
        MaxFails = 3, -- How many times to try a patient before ignoring them
    },
    Rider = {
        LoopWait = 1,
        StepWait = 0.2,
        TeleportOffset = 2,
        MinDeliveryTime = 3,       
        MaxDeliveryTime = 15,      
        SimulatedSpeedMin = 40,    
        SimulatedSpeedMax = 55,    
    },
    Sprint = {
        Key = Enum.KeyCode.LeftShift, 
    },
    Hitbox = {
        Enabled = false,
        Size = 10,
        Transparency = 0.5, 
        UpdateSpeed = 0.5, 
        MaxDistance = 100, 
    },
    Keys = {
        BandageKey = Enum.KeyCode.E,
        DeliverKey = Enum.KeyCode.E,
        InteractKey = Enum.KeyCode.E,
    },
    ToggleKey = Enum.KeyCode.RightShift,
}

----------------------------------------------------------------
-- UI Setup
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KalyeCustomUI"
ScreenGui.DisplayOrder = 999999
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = false
if syn and syn.protect_gui then
    local ok = pcall(function()
        syn.protect_gui(ScreenGui)
        ScreenGui.Parent = game:GetService("CoreGui")
    end)
    parented = ok and ScreenGui.Parent ~= nil
end
if not parented and typeof(gethui) == "function" then
    local ok = pcall(function() ScreenGui.Parent = gethui() end)
    parented = ok and ScreenGui.Parent ~= nil
end
if not parented then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 580, 0, 390)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -195)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(60, 60, 60)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local TrafficLights = Instance.new("Frame")
TrafficLights.Size = UDim2.new(0, 60, 0, 12)
TrafficLights.Position = UDim2.new(0, 12, 0.5, -6)
TrafficLights.BackgroundTransparency = 1
TrafficLights.Parent = TitleBar

local RedBtn = Instance.new("TextButton")
RedBtn.Size = UDim2.new(0, 12, 0, 12)
RedBtn.BackgroundColor3 = Color3.fromRGB(255, 95, 86)
RedBtn.Text = ""
RedBtn.BorderSizePixel = 0
RedBtn.Parent = TrafficLights
Instance.new("UICorner", RedBtn).CornerRadius = UDim.new(1, 0)

local YellowBtn = Instance.new("Frame")
YellowBtn.Size = UDim2.new(0, 12, 0, 12)
YellowBtn.Position = UDim2.new(0, 20, 0, 0)
YellowBtn.BackgroundColor3 = Color3.fromRGB(255, 189, 46)
YellowBtn.BorderSizePixel = 0
YellowBtn.Parent = TrafficLights
Instance.new("UICorner", YellowBtn).CornerRadius = UDim.new(1, 0)

local GreenBtn = Instance.new("Frame")
GreenBtn.Size = UDim2.new(0, 12, 0, 12)
GreenBtn.Position = UDim2.new(0, 40, 0, 0)
GreenBtn.BackgroundColor3 = Color3.fromRGB(39, 201, 63)
GreenBtn.BorderSizePixel = 0
GreenBtn.Parent = TrafficLights
Instance.new("UICorner", GreenBtn).CornerRadius = UDim.new(1, 0)

local UrlContainer = Instance.new("Frame")
UrlContainer.Size = UDim2.new(0, 260, 0, 22)
UrlContainer.Position = UDim2.new(0.5, -130, 0.5, -11)
UrlContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
UrlContainer.BorderSizePixel = 0
UrlContainer.Parent = TitleBar
Instance.new("UICorner", UrlContainer).CornerRadius = UDim.new(0, 6)

local UrlLabel = Instance.new("TextLabel")
UrlLabel.Size = UDim2.new(1, 0, 1, 0)
UrlLabel.BackgroundTransparency = 1
UrlLabel.Text = "Kalye Custom Script"
UrlLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
UrlLabel.Font = Enum.Font.SourceSans
UrlLabel.TextSize = 12
UrlLabel.Parent = UrlContainer

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 150, 1, -36)
Sidebar.Position = UDim2.new(0, 0, 0, 36)
Sidebar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local StatusContainer = Instance.new("Frame")
StatusContainer.Size = UDim2.new(1, -16, 0, 80)
StatusContainer.Position = UDim2.new(0, 8, 1, -90)
StatusContainer.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
StatusContainer.BorderSizePixel = 0
StatusContainer.Parent = Sidebar
Instance.new("UICorner", StatusContainer).CornerRadius = UDim.new(0, 6)

local StatusTitle = Instance.new("TextLabel")
StatusTitle.Size = UDim2.new(1, -10, 0, 16)
StatusTitle.Position = UDim2.new(0, 5, 0, 2)
StatusTitle.BackgroundTransparency = 1
StatusTitle.Text = "STATUS"
StatusTitle.TextColor3 = Color3.fromRGB(130, 130, 130)
StatusTitle.Font = Enum.Font.SourceSansBold
StatusTitle.TextSize = 10
StatusTitle.TextXAlignment = Enum.TextXAlignment.Left
StatusTitle.Parent = StatusContainer

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -10, 0, 60)
StatusLabel.Position = UDim2.new(0, 5, 0, 20)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Ready..."
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.Font = Enum.Font.SourceSans
StatusLabel.TextSize = 10
StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextWrapped = true
StatusLabel.Parent = StatusContainer

local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, -150, 1, -36)
ContentContainer.Position = UDim2.new(0, 150, 0, 36)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.Parent = MainFrame

local NoticeLabel = Instance.new("TextLabel")
NoticeLabel.Name = "NoticeBar"
NoticeLabel.Size = UDim2.new(1, -16, 0, 44)
NoticeLabel.Position = UDim2.new(0, 8, 1, -50)
NoticeLabel.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
NoticeLabel.BorderSizePixel = 0
NoticeLabel.Text = "Messages show here."
NoticeLabel.TextColor3 = Color3.fromRGB(255, 214, 10)
NoticeLabel.Font = Enum.Font.SourceSans
NoticeLabel.TextSize = 12
NoticeLabel.TextWrapped = true
NoticeLabel.TextTruncate = Enum.TextTruncate.AtEnd
NoticeLabel.TextXAlignment = Enum.TextXAlignment.Left
NoticeLabel.TextYAlignment = Enum.TextYAlignment.Top
NoticeLabel.ZIndex = 2
NoticeLabel.Parent = ContentContainer
Instance.new("UICorner", NoticeLabel).CornerRadius = UDim.new(0, 6)
local NoticePad = Instance.new("UIPadding")
NoticePad.PaddingLeft = UDim.new(0, 8)
NoticePad.PaddingRight = UDim.new(0, 8)
NoticePad.PaddingTop = UDim.new(0, 5)
NoticePad.Parent = NoticeLabel

local function SetStatus(msg)
    NoticeLabel.Text = msg
    if StatusLabel then StatusLabel.Text = msg end
end

----------------------------------------------------------------
-- Tab Creation System
----------------------------------------------------------------
local Tabs = {}
local TabButtons = {}

local function CreateTab(name, icon, orderIndex)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Tab"
    page.Size = UDim2.new(1, 0, 1, -54)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentContainer

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 6)
    pageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    local pagePadding = Instance.new("UIPadding")
    pagePadding.PaddingTop = UDim.new(0, 10)
    pagePadding.PaddingBottom = UDim.new(0, 10)
    pagePadding.PaddingLeft = UDim.new(0, 12)
    pagePadding.PaddingRight = UDim.new(0, 12)
    pagePadding.Parent = page

    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(1, -16, 0, 32)
    tabBtn.Position = UDim2.new(0, 8, 0, 12 + ((orderIndex - 1) * 38))
    tabBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    tabBtn.Text = "  " .. icon .. "  " .. name
    tabBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
    tabBtn.Font = Enum.Font.SourceSansSemibold
    tabBtn.TextSize = 13
    tabBtn.TextXAlignment = Enum.TextXAlignment.Left
    tabBtn.BorderSizePixel = 0
    tabBtn.Parent = Sidebar
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

    Tabs[name] = page
    TabButtons[name] = tabBtn
    Connect(tabBtn.MouseButton1Click, function()
        for tabName, tabPage in pairs(Tabs) do
            tabPage.Visible = tabName == name
            TabButtons[tabName].BackgroundColor3 = tabName == name
                and Color3.fromRGB(48, 48, 48) or Color3.fromRGB(25, 25, 25)
            TabButtons[tabName].TextColor3 = tabName == name
                and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 170, 170)
        end
    end)
    return page
end

----------------------------------------------------------------
-- Generic Control Creators
----------------------------------------------------------------
local function CreateSectionLabel(parent, text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(150, 150, 150)
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function CreateButton(parent, text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 32)
    button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(220, 220, 220)
    button.Font = Enum.Font.SourceSansSemibold
    button.TextSize = 14
    button.BorderSizePixel = 0
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
    Connect(button.MouseButton1Click, callback)
    return button
end

local COLOR_ON = Color3.fromRGB(45, 75, 45)
local COLOR_OFF = Color3.fromRGB(75, 45, 45)

local function CreateToggle(parent, text, defaultState, onChange)
    local state = defaultState
    local button
    local function refresh()
        button.Text = text .. ": " .. (state and "ON" or "OFF")
        button.BackgroundColor3 = state and COLOR_ON or COLOR_OFF
    end
    button = CreateButton(parent, text, function()
        state = not state
        refresh()
        if onChange then onChange(state) end
    end)
    refresh()
    return button
end

local function CreateSlider(parent, text, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 40)
    container.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    container.BorderSizePixel = 0
    container.Parent = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 16)
    label.Position = UDim2.new(0, 5, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.Font = Enum.Font.SourceSansSemibold
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 24)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    bar.BorderSizePixel = 0
    bar.Parent = container
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 1, 0)
    button.BackgroundTransparency = 1
    button.Text = ""
    button.Parent = bar

    local dragging = false
    local function update(input)
        local relX = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * relX)
        fill.Size = UDim2.new(relX, 0, 1, 0)
        label.Text = text .. ": " .. tostring(value)
        callback(value)
    end

    Connect(button.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    Connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    Connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

----------------------------------------------------------------
-- Keypress / Hold system
----------------------------------------------------------------
local VIM = game:GetService("VirtualInputManager")

local function FireKeyDown(keyCode)
    pcall(function() VIM:SendKeyEvent(true, keyCode, false, game) end)
    pcall(function() VirtualUser:KeyDown(keyCode) end)
end

local function FireKeyUp(keyCode)
    pcall(function() VIM:SendKeyEvent(false, keyCode, false, game) end)
    pcall(function() VirtualUser:KeyUp(keyCode) end)
end

----------------------------------------------------------------
-- Chat Unlocker
----------------------------------------------------------------
local function EnableChat()
    pcall(function()
        local windowConfig = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
        if windowConfig then windowConfig.Enabled = true end
        local inputConfig = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
        if inputConfig then inputConfig.Enabled = true end
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
        local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
        local chatGui = PlayerGui and PlayerGui:FindFirstChild("Chat")
        if chatGui then chatGui.Enabled = true end
    end)
    SetStatus("Chat Unlocked.")
end

----------------------------------------------------------------
-- Auto Sprint Feature (Hold Shift)
----------------------------------------------------------------
local AutoSprintEnabled = false

local function StartAutoSprint()
    AutoSprintEnabled = true
    SetStatus("Auto Sprint ON (Holding Shift)")
    FireKeyDown(Config.Sprint.Key)
end

local function StopAutoSprint()
    AutoSprintEnabled = false
    FireKeyUp(Config.Sprint.Key)
    SetStatus("Auto Sprint OFF")
end

local function SetAutoSprint(state)
    if state then StartAutoSprint() else StopAutoSprint() end
end

----------------------------------------------------------------
-- Hitbox Expander (Smart Filtering)
----------------------------------------------------------------
local HitboxParts = {}
local OriginalHitboxData = {}

local function ClearHitboxes()
    for part, originalSize in pairs(OriginalHitboxData) do
        if part and part.Parent then
            part.Size = originalSize
        end
    end
    table.clear(OriginalHitboxData)
    table.clear(HitboxParts)
end

local function UpdateHitboxes()
    if not Config.Hitbox.Enabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local myPos = root.Position
    local activeThisFrame = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= char and obj:FindFirstChild("Humanoid") then
            local npcRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Root") or obj:FindFirstChild("UpperTorso") or obj:FindFirstChild("Torso")
            if npcRoot and npcRoot:IsA("BasePart") then
                if (npcRoot.Position - myPos).Magnitude <= Config.Hitbox.MaxDistance then
                    activeThisFrame[npcRoot] = true
                    if not OriginalHitboxData[npcRoot] then
                        OriginalHitboxData[npcRoot] = npcRoot.Size
                    end
                    local size = Vector3.new(Config.Hitbox.Size, Config.Hitbox.Size, Config.Hitbox.Size)
                    if npcRoot.Size ~= size then npcRoot.Size = size end
                    if Config.Hitbox.Transparency < 1 then
                        npcRoot.Transparency = Config.Hitbox.Transparency
                        npcRoot.Color = Color3.fromRGB(255, 0, 0)
                    end
                end
            end
        end
    end

    for part in pairs(OriginalHitboxData) do
        if not activeThisFrame[part] then
            if part and part.Parent then
                part.Size = OriginalHitboxData[part]
            end
            OriginalHitboxData[part] = nil
        end
    end
end

task.spawn(function()
    while not Destroyed do
        if Config.Hitbox.Enabled then
            UpdateHitboxes()
        end
        task.wait(Config.Hitbox.UpdateSpeed) 
    end
end)

----------------------------------------------------------------
-- Improved Nurse Job
----------------------------------------------------------------
local NurseJobEnabled = false
local NurseJobToken = 0
local NurseHandled = {}
local NurseRetryAfter = {}
local NurseFails = {}

local function IsActiveBandage(prompt, beds)
    return prompt and prompt.Parent and prompt:IsDescendantOf(beds) 
        and prompt.Enabled and (prompt.ActionText or ""):lower() == "bandage"
end

local function GetPromptTargetPosition(prompt)
    local part = prompt.Parent
    if part and part:IsA("BasePart") then
        local model = part:FindFirstAncestorOfClass("Model")
        if model and Players:GetPlayerFromCharacter(model) then
            local torso = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
            if torso then return torso.Position end
        end
    end
    if part:IsA("Attachment") then return part.WorldPosition
    elseif part:IsA("BasePart") then return part.Position
    elseif part:IsA("Model") then return part:GetPivot().Position end
    return nil
end

local function IsNurseRunActive(token)
    return NurseJobEnabled and NurseJobToken == token and not Destroyed
end

local function GetNurseTarget(character, root, token, beds)
    local activeCount = 0
    local best = nil
    local bestDist = math.huge

    for _, prompt in ipairs(beds:GetDescendants()) do
        if not IsNurseRunActive(token) then return nil, 0 end
        if prompt:IsA("ProximityPrompt") and IsActiveBandage(prompt, beds) then
            activeCount += 1
            if not NurseHandled[prompt] and os.clock() >= (NurseRetryAfter[prompt] or 0) then
                local targetPos = GetPromptTargetPosition(prompt)
                if targetPos then
                    local dist = (root.Position - targetPos).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        best = { prompt = prompt, position = targetPos }
                    end
                end
            end
        end
    end
    return best, activeCount
end

local function StopNurseJob()
    NurseJobEnabled = false
    NurseJobToken += 1
    FireKeyUp(Config.Keys.BandageKey)
end

local function StartNurseJob()
    if NurseJobEnabled then return end
    NurseJobEnabled = true
    NurseJobToken += 1
    local token = NurseJobToken
    table.clear(NurseHandled)
    table.clear(NurseRetryAfter)
    table.clear(NurseFails)
    SetStatus("Nurse Job ON — searching for patients...")

    task.spawn(function()
        while IsNurseRunActive(token) do
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local beds = workspace:FindFirstChild("MedicalBeds", true)

            if not character or not humanoid or not root or humanoid.Health <= 0 or not beds then
                SetStatus("Waiting for character / MedicalBeds...")
                task.wait(Config.Nurse.LoopWait)
                continue
            end

            local target, activeCount = GetNurseTarget(character, root, token, beds)
            if not IsNurseRunActive(token) then break end

            if not target then
                SetStatus(activeCount == 0 and "No active Bandage prompts. Checking again..." or "No unhandled patients...")
                task.wait(Config.Nurse.LoopWait)
                continue
            end

            -- 1. Teleport slightly to the side/above to avoid clipping inside the bed
            SetStatus("Teleporting to patient...")
            local tpPosition = target.position + Vector3.new(2, 2, 0) -- Offset X by 2 studs so you stand next to them
            character:PivotTo(CFrame.new(tpPosition))
            
            -- 2. Wait for the game client to officially recognize the prompt
            SetStatus("Waiting for prompt to activate...")
            local promptReady = false
            local readyTimeout = os.clock() + 2 -- Wait up to 2 seconds
            while os.clock() < readyTimeout and IsNurseRunActive(token) do
                -- We check if the prompt is STILL active and enabled from the client's perspective
                if target.prompt and target.prompt.Parent and target.prompt.Enabled then
                    promptReady = true
                    break
                end
                task.wait(0.1)
            end

            if not promptReady then
                SetStatus("Prompt didn't load in time. Skipping...")
                NurseRetryAfter[target.prompt] = os.clock() + Config.Nurse.RetryDelay
                continue
            end

            -- 3. Hold E for the exact duration
            SetStatus("At patient — holding E to bandage.")
            local interactionDone = false
            local triggerConnection = target.prompt.Triggered:Connect(function()
                interactionDone = true
            end)

            local holdDuration = target.prompt.HoldDuration
            local holdDeadline = os.clock() + holdDuration + 2 -- Add a 2 second buffer
            
            FireKeyDown(Config.Keys.BandageKey)
            
            -- Wait until the prompt triggers or the hold time runs out
            while IsNurseRunActive(token) and not interactionDone and os.clock() < holdDeadline do
                task.wait(0.1)
            end
            
            FireKeyUp(Config.Keys.BandageKey)
            
            -- Small wait before disconnecting to ensure the server registers the trigger
            task.wait(0.5)
            triggerConnection:Disconnect()

            -- 4. Check if it actually worked
            if interactionDone then
                SetStatus("Bandage complete — checking next patient...")
                NurseHandled[target.prompt] = true
                NurseFails[target.prompt] = 0
            else
                -- If it failed, increment the fail counter
                NurseFails[target.prompt] = (NurseFails[target.prompt] or 0) + 1
                
                if NurseFails[target.prompt] >= Config.Nurse.MaxFails then
                    SetStatus("Failed too many times. Blacklisting patient temporarily.")
                    NurseHandled[target.prompt] = true -- Blacklist them
                else
                    SetStatus("Bandage failed. Will retry soon...")
                    NurseRetryAfter[target.prompt] = os.clock() + Config.Nurse.RetryDelay
                end
            end

            task.wait(Config.Nurse.StepWait)
        end
    end)
end

local function SetNurseJob(state)
    if state then StartNurseJob() else StopNurseJob() SetStatus("Nurse Job OFF.") end
end

----------------------------------------------------------------
-- Auto Delivery Rider Job (Improved Scanner + Anti-Cheat)
----------------------------------------------------------------
local RiderJobEnabled = false
local RiderJobToken = 0

local function FindDeliveryMarker()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    local bestMarker = nil
    local bestDist = math.huge

    local function scanContainer(container)
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("BillboardGui") then
                local textObj = obj:FindFirstChildWhichIsA("TextLabel", true) or obj:FindFirstChildWhichIsA("TextButton", true)
                if textObj and textObj.Text:lower():find("studs") then
                    local worldPos = nil
                    
                    if obj.Adornee and obj.Adornee:IsA("BasePart") then
                        worldPos = obj.Adornee.Position
                    elseif obj.Parent and obj.Parent:IsA("BasePart") then
                        worldPos = obj.Parent.Position
                    elseif obj.Parent and obj.Parent:IsA("Attachment") then
                        worldPos = obj.Parent.WorldPosition
                    elseif obj.Adornee and obj.Adornee:IsA("Attachment") then
                        worldPos = obj.Adornee.WorldPosition
                    end

                    if not worldPos and obj.Adornee then
                        local model = obj.Adornee:FindFirstAncestorOfClass("Model")
                        if model then worldPos = model:GetPivot().Position end
                    end

                    if worldPos then
                        local dist = (worldPos - root.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            bestMarker = worldPos
                        end
                    end
                end
            end
        end
    end

    scanContainer(workspace)
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if playerGui then scanContainer(playerGui) end

    return bestMarker
end

local function StopRiderJob()
    RiderJobEnabled = false
    RiderJobToken += 1
end

local function StartRiderJob()
    if RiderJobEnabled then return end
    RiderJobEnabled = true
    RiderJobToken += 1
    local token = RiderJobToken
    SetStatus("Delivery Rider ON — scanning wide...")

    task.spawn(function()
        while RiderJobEnabled and RiderJobToken == token and not Destroyed do
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if not character or not humanoid or not root or humanoid.Health <= 0 then
                SetStatus("Waiting for character...")
                task.wait(Config.Rider.LoopWait)
                continue
            end

            local targetPos = FindDeliveryMarker()
            
            if not targetPos then
                SetStatus("No 'studs' marker found. Checking again...")
                task.wait(Config.Rider.LoopWait)
                continue
            end

            local distance = (targetPos - root.Position).Magnitude
            local fakeSpeed = math.random(Config.Rider.SimulatedSpeedMin, Config.Rider.SimulatedSpeedMax)
            local travelTime = distance / fakeSpeed
            
            travelTime = math.clamp(travelTime, Config.Rider.MinDeliveryTime, Config.Rider.MaxDeliveryTime)
            
            SetStatus(string.format("Simulating delivery (Dist: %d, Waiting: %.1fs)...", math.floor(distance), travelTime))
            
            local waitEnd = os.clock() + travelTime
            while os.clock() < waitEnd and RiderJobEnabled and RiderJobToken == token do
                task.wait(0.1)
            end

            if not RiderJobEnabled or RiderJobToken ~= token then break end
            
            SetStatus("Teleporting to delivery marker...")
            character:PivotTo(CFrame.new(targetPos + Vector3.new(0, 3, 0)))
            
            task.wait(1.5) 

        end
    end)
end

local function SetRiderJob(state)
    if state then StartRiderJob() else StopRiderJob() SetStatus("Delivery Rider OFF.") end
end

----------------------------------------------------------------
-- Auto Deposit System (ATM)
----------------------------------------------------------------
local AutoDepositEnabled = false
local AutoDepositToken = 0

local function ClickButtonByText(gui, textToFind)
    for _, obj in ipairs(gui:GetDescendants()) do
        if (obj:IsA("TextButton") or obj:IsA("ImageButton")) and obj.Visible then
            local btnText = ""
            if obj:IsA("TextButton") then btnText = obj.Text end
            
            local labelText = ""
            local label = obj:FindFirstChildWhichIsA("TextLabel")
            if label then labelText = label.Text end
            
            local combinedText = (btnText .. " " .. labelText):upper()
            
            if combinedText:find(textToFind:upper()) then
                local clickPos = obj.AbsolutePosition + (obj.AbsoluteSize / 2)
                
                pcall(function()
                    if firetouchinterest then
                        local tempPart = Instance.new("Part")
                        tempPart.Size = Vector3.new(1, 1, 1)
                        tempPart.Transparency = 1
                        tempPart.CanCollide = false
                        tempPart.Parent = workspace.CurrentCamera
                        tempPart.CFrame = workspace.CurrentCamera.CFrame * CFrame.new((clickPos.X / workspace.CurrentCamera.ViewportSize.X) * 2 - 1, -((clickPos.Y / workspace.CurrentCamera.ViewportSize.Y) * 2 - 1), -1)
                        
                        firetouchinterest(tempPart, workspace.CurrentCamera, 0)
                        task.wait(0.1)
                        firetouchinterest(tempPart, workspace.CurrentCamera, 1)
                        tempPart:Destroy()
                    else
                        VirtualUser:Button1Down(Vector2.new(clickPos.X, clickPos.Y))
                        task.wait(0.05)
                        VirtualUser:Button1Up(Vector2.new(clickPos.X, clickPos.Y))
                    end
                end)
                
                pcall(function() obj:Activate() end)
                return true
            end
        end
    end
    return false
end

local function StopAutoDeposit()
    AutoDepositEnabled = false
    AutoDepositToken += 1
    SetStatus("Auto Deposit OFF.")
end

local function StartAutoDeposit()
    if AutoDepositEnabled then return end
    AutoDepositEnabled = true
    AutoDepositToken += 1
    local token = AutoDepositToken
    SetStatus("Auto Deposit ON — searching for ATMs...")

    task.spawn(function()
        while AutoDepositEnabled and AutoDepositToken == token and not Destroyed do
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if not character or not humanoid or not root or humanoid.Health <= 0 then
                task.wait(2)
                continue
            end

            local atm = nil
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and (obj.Name:lower():find("atm") or obj.Name:lower():find("qcash")) then
                    local mainPart = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    if mainPart then
                        atm = mainPart
                        break
                    end
                elseif obj:IsA("BasePart") and (obj.Name:lower():find("atm") or obj.Name:lower():find("qcash")) then
                    atm = obj
                    break
                end
            end

            if not atm then
                SetStatus("No ATM found nearby. Waiting...")
                task.wait(3)
                continue
            end

            SetStatus("ATM found. Teleporting...")
            character:PivotTo(CFrame.new(atm.Position + Vector3.new(0, 2, 2)))
            task.wait(0.5)

            SetStatus("Interacting with ATM...")
            local prompt = atm:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt then
                prompt:InputHoldBegin()
                task.wait(prompt.HoldDuration + 0.1)
                prompt:InputHoldEnd()
            else
                FireKeyDown(Config.Keys.InteractKey)
                task.wait(0.1)
                FireKeyUp(Config.Keys.InteractKey)
            end

            task.wait(1.5)

            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            local atmGui = nil
            if playerGui then
                for _, gui in ipairs(playerGui:GetDescendants()) do
                    if gui:IsA("ScreenGui") and gui.Enabled then
                        for _, txt in ipairs(gui:GetDescendants()) do
                            if txt:IsA("TextLabel") and (txt.Text:find("QCash") or txt.Text:find("WELCOME")) then
                                atmGui = gui
                                break
                            end
                        end
                    end
                    if atmGui then break end
                end
            end

            if not atmGui then
                SetStatus("ATM UI didn't open. Retrying...")
                task.wait(2)
                continue
            end

            SetStatus("Navigating ATM UI...")
            
            SetStatus("Looking for START...")
            if ClickButtonByText(atmGui, "START") then
                task.wait(1.5)
                SetStatus("Looking for DEPOSIT CASH...")
                if ClickButtonByText(atmGui, "DEPOSIT CASH") then
                    task.wait(1.5)
                    SetStatus("Looking for DEPOSIT ALL...")
                    if ClickButtonByText(atmGui, "DEPOSIT ALL") then
                        task.wait(1.5)
                        SetStatus("Looking for DONE...")
                        ClickButtonByText(atmGui, "DONE")
                        SetStatus("Deposit successful! Waiting 10s...")
                        task.wait(10) 
                    else
                        SetStatus("Could not find DEPOSIT ALL button.")
                    end
                else
                    SetStatus("Could not find DEPOSIT CASH button.")
                end
            else
                SetStatus("Could not find START button.")
            end
            
            task.wait(2)
        end
    end)
end

local function SetAutoDeposit(state)
    if state then StartAutoDeposit() else StopAutoDeposit() end
end

----------------------------------------------------------------
-- Main tabs and controls
----------------------------------------------------------------
local DashboardTab = CreateTab("Dashboard", "🏠", 1)
local CombatTab = CreateTab("Combat", "🥊", 2)
local SettingsTab = CreateTab("Settings", "⚙️", 3)

Tabs.Dashboard.Visible = true
TabButtons.Dashboard.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
TabButtons.Dashboard.TextColor3 = Color3.fromRGB(255, 255, 255)

-- Dashboard Tab
CreateSectionLabel(DashboardTab, "Job Features")
CreateToggle(DashboardTab, "Teleport Nurse Job", false, SetNurseJob)
CreateToggle(DashboardTab, "Auto Delivery Rider Job", false, SetRiderJob)
CreateToggle(DashboardTab, "Auto Deposit Cash (ATM)", false, SetAutoDeposit)

-- Combat Tab
CreateSectionLabel(CombatTab, "Movement Features")
CreateToggle(CombatTab, "Auto Sprint (Holds Shift)", false, SetAutoSprint)

CreateSectionLabel(CombatTab, "Smart Hitbox Expander")
CreateToggle(CombatTab, "Enable NPC Hitboxes", false, function(state)
    Config.Hitbox.Enabled = state
    if not state then ClearHitboxes() end
end)
CreateSlider(CombatTab, "Hitbox Size", 2, 50, Config.Hitbox.Size, function(val)
    Config.Hitbox.Size = val
end)
CreateSlider(CombatTab, "Hitbox Transparency (0=Visible)", 0, 10, Config.Hitbox.Transparency * 10, function(val)
    Config.Hitbox.Transparency = val / 10
end)
CreateSlider(CombatTab, "Max Hitbox Distance", 20, 500, Config.Hitbox.MaxDistance, function(val)
    Config.Hitbox.MaxDistance = val
end)

-- Settings Tab
CreateSectionLabel(SettingsTab, "Utility")
CreateButton(SettingsTab, "💬 Force Enable Chat Window", EnableChat)

CreateSectionLabel(SettingsTab, "Unload")
CreateButton(SettingsTab, "🔴 Unload Script", function()
    if Unload then Unload() end
end)

----------------------------------------------------------------
-- Dragging & Window Controls
----------------------------------------------------------------
local Dragging, DragInput, DragStart, StartPosition
Connect(TitleBar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = input.Position
        StartPosition = MainFrame.Position
    end
end)
Connect(TitleBar.InputChanged, function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        DragInput = input
    end
end)
Connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)
Connect(UserInputService.InputChanged, function(input)
    if input == DragInput and Dragging then
        local delta = input.Position - DragStart
        MainFrame.Position = UDim2.new(
            StartPosition.X.Scale, StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale, StartPosition.Y.Offset + delta.Y
        )
    end
end)

local PrevMouse
local function SetMenuVisible(visible)
    MainFrame.Visible = visible
    if visible then
        if not PrevMouse then
            PrevMouse = { Behavior = UserInputService.MouseBehavior, Icon = UserInputService.MouseIconEnabled }
        end
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    elseif PrevMouse then
        UserInputService.MouseBehavior = PrevMouse.Behavior
        UserInputService.MouseIconEnabled = PrevMouse.Icon
        PrevMouse = nil
    end
end

Connect(RedBtn.MouseButton1Click, function() SetMenuVisible(false) end)
Connect(UserInputService.InputBegan, function(input)
    if input.KeyCode ~= Config.ToggleKey then return end
    if UserInputService:GetFocusedTextBox() then return end
    SetMenuVisible(not MainFrame.Visible)
end)
SetMenuVisible(true)

local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenGui"
OpenBtn.Position = UDim2.new(0, 20, 0.5, -20)
OpenBtn.Size = UDim2.new(0, 40, 0, 40)
OpenBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
OpenBtn.BorderSizePixel = 0
OpenBtn.Text = "🌐"
OpenBtn.TextSize = 20
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 10)

local OpenBtnStroke = Instance.new("UIStroke")
OpenBtnStroke.Color = Color3.fromRGB(70, 70, 70)
OpenBtnStroke.Thickness = 1
OpenBtnStroke.Parent = OpenBtn
Connect(OpenBtn.MouseButton1Click, function() SetMenuVisible(not MainFrame.Visible) end)

----------------------------------------------------------------
-- Anti-AFK System (Silent & Automatic)
----------------------------------------------------------------
task.spawn(function()
    while not Destroyed do
        task.wait(60)
        
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        
        if humanoid and humanoid.Health > 0 then
            humanoid.Jump = true
        end
        
        local randomKey = Enum.KeyCode.W 
        VirtualUser:KeyDown(randomKey)
        task.wait(0.1)
        VirtualUser:KeyUp(randomKey)
    end
end)

----------------------------------------------------------------
-- Unload Function
----------------------------------------------------------------
Unload = function()
    if Destroyed then return end
    Destroyed = true

    StopNurseJob()
    StopRiderJob()
    StopAutoSprint()
    StopAutoDeposit()
    ClearHitboxes()
    
    table.clear(NurseHandled)
    table.clear(NurseRetryAfter)
    table.clear(NurseFails)

    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end
    Connections = {}

    if ScreenGui then ScreenGui:Destroy() end

    if Environment and Environment.KalyeScriptUnload == Unload then
        Environment.KalyeScriptUnload = nil
    end
end

if Environment then Environment.KalyeScriptUnload = Unload end