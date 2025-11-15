--[[
    Project Iskandar (مشروع الإسكندر) - Sovereign Script
    Programmed by: بوحصـه (الإسكندر الدبعي)
    Purpose: Integrated control system for Roblox environment manipulation.
    Phase: 8 - Integrating Drag-and-Drop Shortcuts
    
    This phase adds the final, crucial feature: the ability to drag any button
    from the main window to the screen to create a persistent, floating shortcut.
--]]

-- 1. Initialization and Setup
local Player = game:GetService("Players").LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Mouse = Player:GetMouse()
local Lighting = game:GetService("Lighting")

-- Configuration
local GUI_TITLE = "مشروع الإسكندر"
local GUI_SIGNATURE = "مبرمج بواسطة بوحصـه (الإسكندر الدبعي)"
local ICON_SIZE = UDim2.new(0, 50, 0, 50)
local ICON_COLOR = Color3.fromRGB(150, 0, 0) -- Royal Red
local ICON_TEXT = "A"
local SECRET_ROOM_POS = Vector3.new(0, -1000, 0)
local SecretRoom = nil
local SelectedPart = nil
local AnimatedParts = {}

-- 2. Utility Functions for Arabic Text Alignment and GUI Creation
local function createTextLabel(parent, text, size, position, textSize, font)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = font or Enum.Font.SourceSans
    label.TextSize = textSize or 14
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Right -- Right alignment for Arabic
    label.Parent = parent
    return label
end

local function createTextButton(parent, text, size, position, callback)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.SourceSansBold
    button.TextSize = 14
    button.TextXAlignment = Enum.TextXAlignment.Center
    button.Parent = parent
    if callback then
        button.MouseButton1Click:Connect(callback)
    end
    return button
end

-- 3. Core Functionality: Secret Room and Teleportation (From Phase 3)
local function createSecretRoom()
    if SecretRoom and SecretRoom.Parent then
        return SecretRoom
    end

    local RoomModel = Instance.new("Model")
    RoomModel.Name = "Iskandar_Secret_Room"
    RoomModel.Parent = Workspace

    local Floor = Instance.new("Part")
    Floor.Name = "Floor"
    Floor.Size = Vector3.new(50, 1, 50)
    Floor.CFrame = CFrame.new(SECRET_ROOM_POS)
    Floor.Anchored = true
    Floor.CanCollide = true
    Floor.Color = Color3.fromRGB(50, 50, 50)
    Floor.Parent = RoomModel

    local Wall1 = Instance.new("Part")
    Wall1.Name = "Wall1"
    Wall1.Size = Vector3.new(50, 20, 1)
    Wall1.CFrame = CFrame.new(SECRET_ROOM_POS + Vector3.new(0, 10, 25))
    Wall1.Anchored = true
    Wall1.CanCollide = true
    Wall1.Color = Color3.fromRGB(100, 0, 0)
    Wall1.Parent = RoomModel

    SecretRoom = RoomModel
    
    return RoomModel
end

local function teleportPlayerToRoom(targetPlayer)
    if targetPlayer == Player then return end
    
    local targetCharacter = targetPlayer.Character
    if targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart") then
        local room = createSecretRoom()
        local teleportPos = room.Floor.CFrame * CFrame.new(0, 5, 0)
        
        targetCharacter.HumanoidRootPart.CFrame = teleportPos
        
        print("Successfully teleported " .. targetPlayer.Name .. " to the Secret Room.")
    end
end

-- 4. Core Functionality: Hand of Creation (Map Control) - From Phase 5
local function selectPart()
    if SelectedPart then
        SelectedPart.Color = SelectedPart:GetAttribute("OriginalColor") or Color3.fromRGB(255, 255, 255)
        SelectedPart = nil
    end
    
    local target = Mouse.Target
    if target and target:IsA("BasePart") and target.Parent ~= SecretRoom and target.Parent ~= Player.Character then
        SelectedPart = target
        SelectedPart:SetAttribute("OriginalColor", SelectedPart.Color)
        SelectedPart.Color = Color3.fromRGB(0, 255, 255)
        print("Part selected: " .. SelectedPart.Name)
    end
end

local function deleteSelectedPart()
    if SelectedPart then
        SelectedPart.Transparency = 1
        SelectedPart.CanCollide = false
        SelectedPart = nil
        print("Part deleted/hidden.")
    end
end

local function recolorSelectedPart(color)
    if SelectedPart then
        SelectedPart.Color = color
        SelectedPart:SetAttribute("OriginalColor", color)
        print("Part recolored.")
    end
end

-- 5. Core Functionality: Breath of Nature (Environment Control) - From Phase 6
local function setTimeOfDay(time)
    Lighting.ClockTime = time
    print("Time of Day set to: " .. tostring(time))
end

local function setGravity(gravity)
    Workspace.Gravity = gravity
    print("Gravity set to: " .. tostring(gravity))
end

-- 6. Core Functionality: Soul of the Machine (Interactive Control) - From Phase 7
local function animatePartToChase(part, targetPlayer)
    if AnimatedParts[part] then
        AnimatedParts[part]:Disconnect()
        AnimatedParts[part] = nil
        part.Color = part:GetAttribute("OriginalColor") or Color3.fromRGB(255, 255, 255)
        print("Stopped animation for " .. part.Name)
        return
    end

    if not part.Anchored then
        part.Anchored = true
    end
    
    part:SetAttribute("OriginalColor", part.Color)
    part.Color = Color3.fromRGB(255, 0, 255)
    
    local speed = 0.1
    
    local connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        local targetCharacter = targetPlayer.Character
        if targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart") then
            local targetPosition = targetCharacter.HumanoidRootPart.Position
            local direction = (targetPosition - part.Position).unit
            
            part.CFrame = part.CFrame + direction * speed
        else
            if AnimatedParts[part] then
                AnimatedParts[part]:Disconnect()
                AnimatedParts[part] = nil
                part.Color = part:GetAttribute("OriginalColor") or Color3.fromRGB(255, 255, 255)
                print("Target lost, stopped animation for " .. part.Name)
            end
        end
    end)
    
    AnimatedParts[part] = connection
    print("Started animation for " .. part.Name .. " chasing " .. targetPlayer.Name)
end

-- 7. Shortcut System (New)
local function createShortcut(buttonText, buttonCallback)
    local shortcut = Instance.new("TextButton")
    shortcut.Name = "Shortcut_" .. buttonText:gsub("[^%w_]", "")
    shortcut.Size = UDim2.new(0, 80, 0, 30)
    shortcut.Position = UDim2.new(0.5, 0, 0.5, 0) -- Default position
    shortcut.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
    shortcut.Text = buttonText
    shortcut.TextColor3 = Color3.fromRGB(255, 255, 255)
    shortcut.Font = Enum.Font.SourceSansBold
    shortcut.TextSize = 14
    shortcut.Active = true
    shortcut.Draggable = true
    shortcut.Parent = CoreGui:FindFirstChild("Iskandar_Sovereign_GUI")
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = shortcut
    
    shortcut.MouseButton1Click:Connect(buttonCallback)
    
    -- Add a small close button to the shortcut
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 15, 0, 15)
    closeBtn.Position = UDim2.new(1, -7, 0, -7)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.TextSize = 10
    closeBtn.Parent = shortcut
    
    closeBtn.MouseButton1Click:Connect(function()
        shortcut:Destroy()
    end)
    
    print("Shortcut created for: " .. buttonText)
end

-- 8. GUI Creation (Reusing Structure)
local ScreenGui = CoreGui:FindFirstChild("Iskandar_Sovereign_GUI") or Instance.new("ScreenGui")
ScreenGui.Name = "Iskandar_Sovereign_GUI"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

local MainWindow = ScreenGui:FindFirstChild("MainWindow") or Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.new(0.3, 0, 0.6, 0)
MainWindow.Position = UDim2.new(0.35, 0, 0.2, 0)
MainWindow.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainWindow.BorderSizePixel = 0
MainWindow.Active = true
MainWindow.Draggable = true
MainWindow.Visible = false
MainWindow.Parent = ScreenGui

local UICorner = MainWindow:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainWindow

local TitleBar = MainWindow:FindFirstChild("TitleBar") or Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainWindow

local TitleLabel = TitleBar:FindFirstChild("TitleLabel") or Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Size = UDim2.new(1, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = GUI_TITLE
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.SourceSansBold
TitleLabel.TextSize = 18
TitleLabel.TextWrapped = true
TitleLabel.TextXAlignment = Enum.TextXAlignment.Center
TitleLabel.Parent = TitleBar

local SignatureLabel = MainWindow:FindFirstChild("SignatureLabel") or Instance.new("TextLabel")
SignatureLabel.Name = "SignatureLabel"
SignatureLabel.Size = UDim2.new(1, 0, 0, 20)
SignatureLabel.Position = UDim2.new(0, 0, 1, -20)
SignatureLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
SignatureLabel.BackgroundTransparency = 1
SignatureLabel.Text = GUI_SIGNATURE
SignatureLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
SignatureLabel.Font = Enum.Font.SourceSans
SignatureLabel.TextSize = 12
SignatureLabel.TextWrapped = true
SignatureLabel.TextXAlignment = Enum.TextXAlignment.Center
SignatureLabel.Parent = MainWindow

local CloseButton = TitleBar:FindFirstChild("CloseButton") or Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 30, 1, 0)
CloseButton.Position = UDim2.new(1, -30, 0, 0)
CloseButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.TextSize = 18
CloseButton.Parent = TitleBar

CloseButton.MouseButton1Click:Connect(function()
    MainWindow.Visible = false
end)

local IconFrame = ScreenGui:FindFirstChild("SovereignIcon") or Instance.new("TextButton")
IconFrame.Name = "SovereignIcon"
IconFrame.Size = ICON_SIZE
IconFrame.Position = UDim2.new(0.8, 0, 0.8, 0)
IconFrame.BackgroundColor3 = ICON_COLOR
IconFrame.BorderSizePixel = 0
IconFrame.Text = ICON_TEXT
IconFrame.TextColor3 = Color3.fromRGB(255, 255, 255)
IconFrame.Font = Enum.Font.SourceSansBold
IconFrame.TextSize = 24
IconFrame.Active = true
IconFrame.Draggable = true
IconFrame.Parent = ScreenGui

local IconCorner = IconFrame:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(0.5, 0)
IconCorner.Parent = IconFrame

IconFrame.MouseButton1Click:Connect(function()
    MainWindow.Visible = not MainWindow.Visible
end)

local ContentFrame = MainWindow:FindFirstChild("ContentFrame") or Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, 0, 1, -50)
ContentFrame.Position = UDim2.new(0, 0, 0, 30)
ContentFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainWindow

-- 9. Tab System Setup
local TabFrame = ContentFrame:FindFirstChild("TabFrame") or Instance.new("Frame")
TabFrame.Name = "TabFrame"
TabFrame.Size = UDim2.new(1, 0, 0, 30)
TabFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
TabFrame.Parent = ContentFrame

local TabContentFrame = ContentFrame:FindFirstChild("TabContentFrame") or Instance.new("Frame")
TabContentFrame.Name = "TabContentFrame"
TabContentFrame.Size = UDim2.new(1, 0, 1, -30)
TabContentFrame.Position = UDim2.new(0, 0, 0, 30)
TabContentFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TabContentFrame.Parent = ContentFrame

local TabNames = {"قبضة القدر", "يد الخلق", "نَفَس الطبيعة", "روح الآلة"}
local TabButtons = {}

local function switchTab(tabName)
    for _, frame in ipairs(TabContentFrame:GetChildren()) do
        if frame:IsA("Frame") then
            frame.Visible = (frame.Name == tabName)
        end
    end
    for name, button in pairs(TabButtons) do
        button.BackgroundColor3 = (name == tabName) and Color3.fromRGB(100, 0, 0) or Color3.fromRGB(50, 50, 50)
    end
end

local tabWidth = 1 / #TabNames
for i, name in ipairs(TabNames) do
    local TabButton = TabFrame:FindFirstChild(name .. "Tab") or createTextButton(TabFrame, name, UDim2.new(tabWidth, 0, 1, 0), UDim2.new((i - 1) * tabWidth, 0, 0, 0), function()
        switchTab(name)
    end)
    TabButton.Name = name .. "Tab"
    TabButtons[name] = TabButton
end

-- 10. Building the Hand of Fate Tab (قبضة القدر) - Re-parenting and Refinement
local HandOfFateFrame = TabContentFrame:FindFirstChild("قبضة القدر") or Instance.new("ScrollingFrame")
HandOfFateFrame.Name = "قبضة القدر"
HandOfFateFrame.Size = UDim2.new(1, 0, 1, 0)
HandOfFateFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
HandOfFateFrame.BorderSizePixel = 0
HandOfFateFrame.Parent = TabContentFrame
HandOfFateFrame.Visible = false

local HandOfFateLayout = HandOfFateFrame:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
HandOfFateLayout.Padding = UDim.new(0, 5)
HandOfFateLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HandOfFateLayout.Parent = HandOfFateFrame

-- Title for the section
local HandOfFateTitle = HandOfFateFrame:FindFirstChild("HandOfFateTitle") or createTextLabel(HandOfFateFrame, "العمود الرابع: قبضة القدر", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 5), 16, Enum.Font.SourceSansBold)
HandOfFateTitle.Name = "HandOfFateTitle"

-- Button to create the Secret Room
local CreateRoomButton = HandOfFateFrame:FindFirstChild("CreateRoomButton") or createTextButton(HandOfFateFrame, "بناء الغرفة السرية", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    local room = createSecretRoom()
    if room then
        print("تم بناء الغرفة السرية بنجاح في: " .. tostring(SECRET_ROOM_POS))
    end
end)
CreateRoomButton.Name = "CreateRoomButton"

-- Drag-and-Drop Integration for CreateRoomButton
local function dragStart(btn)
    local drag = false
    local startPos = btn.Position
    local startMouse = Mouse.X, Mouse.Y
    
    local moveConn = Mouse.Move:Connect(function()
        if not drag and (Mouse.X - startMouse[1])^2 + (Mouse.Y - startMouse[2])^2 > 100 then
            drag = true
        end
        if drag then
            btn.Position = UDim2.new(0, Mouse.X - btn.Size.X.Offset/2, 0, Mouse.Y - btn.Size.Y.Offset/2)
        end
    end)
    
    local upConn = Mouse.Button1Up:Connect(function()
        moveConn:Disconnect()
        upConn:Disconnect()
        if drag then
            -- Check if dragged outside the main window
            if not MainWindow.AbsolutePosition:IsInside(Vector2.new(Mouse.X, Mouse.Y), MainWindow.AbsoluteSize) then
                createShortcut(btn.Text, btn.MouseButton1Click)
                btn.Position = startPos -- Reset button position in the main window
            end
        end
    end)
end

CreateRoomButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(CreateRoomButton)
    end
end)

-- Player List Container
local PlayerListContainer = HandOfFateFrame:FindFirstChild("PlayerListContainer") or Instance.new("Frame")
PlayerListContainer.Name = "PlayerListContainer"
PlayerListContainer.Size = UDim2.new(0.9, 0, 0, 300)
PlayerListContainer.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
PlayerListContainer.BorderSizePixel = 0
PlayerListContainer.Parent = HandOfFateFrame

local PlayerListLayout = PlayerListContainer:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
PlayerListLayout.Padding = UDim.new(0, 5)
PlayerListLayout.Parent = PlayerListContainer

-- Function to refresh the player list (re-defined for clarity)
local function refreshPlayerList()
    for _, child in ipairs(PlayerListContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local players = Players:GetPlayers()
    
    for _, targetPlayer in ipairs(players) do
        if targetPlayer ~= Player then
            local PlayerFrame = Instance.new("Frame")
            PlayerFrame.Size = UDim2.new(1, 0, 0, 30)
            PlayerFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            PlayerFrame.BorderSizePixel = 0
            PlayerFrame.Parent = PlayerListContainer

            createTextLabel(PlayerFrame, targetPlayer.Name, UDim2.new(0.5, 0, 1, 0), UDim2.new(0.05, 0, 0, 0), 14, Enum.Font.SourceSans)

            local TeleportButton = createTextButton(PlayerFrame, "انفِهِ", UDim2.new(0.3, 0, 0.8, 0), UDim2.new(0.65, 0, 0.1, 0), function()
                teleportPlayerToRoom(targetPlayer)
            end)
            
            -- Drag-and-Drop Integration for TeleportButton (Example)
            TeleportButton.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragStart(TeleportButton)
                end
            end)
        end
    end
end

-- Button to refresh the list
local RefreshButton = HandOfFateFrame:FindFirstChild("RefreshButton") or createTextButton(HandOfFateFrame, "تحديث قائمة اللاعبين", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), refreshPlayerList)
RefreshButton.Name = "RefreshButton"

-- Initial list refresh
refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)

-- 11. Building the Hand of Creation Tab (يد الخلق) - Re-parenting and Refinement
local HandOfCreationFrame = TabContentFrame:FindFirstChild("يد الخلق") or Instance.new("ScrollingFrame")
HandOfCreationFrame.Name = "يد الخلق"
HandOfCreationFrame.Size = UDim2.new(1, 0, 1, 0)
HandOfCreationFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
HandOfCreationFrame.BorderSizePixel = 0
HandOfCreationFrame.Parent = TabContentFrame
HandOfCreationFrame.Visible = false

local HandOfCreationLayout = HandOfCreationFrame:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
HandOfCreationLayout.Padding = UDim.new(0, 5)
HandOfCreationLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HandOfCreationLayout.Parent = HandOfCreationFrame

-- Title for the section
local HandOfCreationTitle = HandOfCreationFrame:FindFirstChild("HandOfCreationTitle") or createTextLabel(HandOfCreationFrame, "العمود الأول: يد الخلق", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 5), 16, Enum.Font.SourceSansBold)
HandOfCreationTitle.Name = "HandOfCreationTitle"

-- Status Label for Selected Part
local PartStatusLabel = HandOfCreationFrame:FindFirstChild("PartStatusLabel") or createTextLabel(HandOfCreationFrame, "الجزء المحدد: لا يوجد", UDim2.new(0.9, 0, 0, 20), UDim2.new(0.05, 0, 0, 0), 14, Enum.Font.SourceSans)
PartStatusLabel.Name = "PartStatusLabel"

-- Button to Select Part
local SelectButton = HandOfCreationFrame:FindFirstChild("SelectButton") or createTextButton(HandOfCreationFrame, "تحديد جزء (انقر على العالم)", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    selectPart()
    PartStatusLabel.Text = "الجزء المحدد: " .. (SelectedPart and SelectedPart.Name or "لا يوجد")
end)
SelectButton.Name = "SelectButton"

-- Drag-and-Drop Integration for SelectButton
SelectButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(SelectButton)
    end
end)

-- Button to Delete/Hide Part
local DeleteButton = HandOfCreationFrame:FindFirstChild("DeleteButton") or createTextButton(HandOfCreationFrame, "حذف/إخفاء الجزء المحدد", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    deleteSelectedPart()
    PartStatusLabel.Text = "الجزء المحدد: لا يوجد"
end)
DeleteButton.Name = "DeleteButton"

-- Drag-and-Drop Integration for DeleteButton
DeleteButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(DeleteButton)
    end
end)

-- Button to Recolor Part (Example: Royal Gold)
local RecolorButton = HandOfCreationFrame:FindFirstChild("RecolorButton") or createTextButton(HandOfCreationFrame, "تلوين (ذهبي ملكي)", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    recolorSelectedPart(Color3.fromRGB(255, 215, 0)) -- Gold
end)
RecolorButton.Name = "RecolorButton"

-- Drag-and-Drop Integration for RecolorButton
RecolorButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(RecolorButton)
    end
end)

-- 12. Building the Breath of Nature Tab (نَفَس الطبيعة) - Re-parenting and Refinement
local BreathOfNatureFrame = TabContentFrame:FindFirstChild("نَفَس الطبيعة") or Instance.new("ScrollingFrame")
BreathOfNatureFrame.Name = "نَفَس الطبيعة"
BreathOfNatureFrame.Size = UDim2.new(1, 0, 1, 0)
BreathOfNatureFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
BreathOfNatureFrame.BorderSizePixel = 0
BreathOfNatureFrame.Parent = TabContentFrame
BreathOfNatureFrame.Visible = false

local BreathOfNatureLayout = BreathOfNatureFrame:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
BreathOfNatureLayout.Padding = UDim.new(0, 5)
BreathOfNatureLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
BreathOfNatureLayout.Parent = BreathOfNatureFrame

-- Title for the section
createTextLabel(BreathOfNatureFrame, "العمود الثاني: نَفَس الطبيعة", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 5), 16, Enum.Font.SourceSansBold)

-- Time of Day Controls
createTextLabel(BreathOfNatureFrame, "التحكم في الوقت:", UDim2.new(0.9, 0, 0, 20), UDim2.new(0.05, 0, 0, 0), 14, Enum.Font.SourceSansBold)

local NightButton = createTextButton(BreathOfNatureFrame, "الليل (0:00)", UDim2.new(0.4, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    setTimeOfDay(0)
end)
NightButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(NightButton)
    end
end)

local DayButton = createTextButton(BreathOfNatureFrame, "النهار (12:00)", UDim2.new(0.4, 0, 0, 30), UDim2.new(0.55, 0, 0, 0), function()
    setTimeOfDay(12)
end)
DayButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(DayButton)
    end
end)

-- Gravity Controls
createTextLabel(BreathOfNatureFrame, "التحكم في الجاذبية:", UDim2.new(0.9, 0, 0, 20), UDim2.new(0.05, 0, 0, 0), 14, Enum.Font.SourceSansBold)

local NormalGravityButton = createTextButton(BreathOfNatureFrame, "جاذبية عادية (196.2)", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    setGravity(196.2)
end)
NormalGravityButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(NormalGravityButton)
    end
end)

local ZeroGravityButton = createTextButton(BreathOfNatureFrame, "انعدام الجاذبية (0)", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), function()
    setGravity(0)
end)
ZeroGravityButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(ZeroGravityButton)
    end
end)

-- 13. Building the Soul of the Machine Tab (روح الآلة) - New Content
local SoulOfTheMachineFrame = TabContentFrame:FindFirstChild("روح الآلة") or Instance.new("ScrollingFrame")
SoulOfTheMachineFrame.Name = "روح الآلة"
SoulOfTheMachineFrame.Size = UDim2.new(1, 0, 1, 0)
SoulOfTheMachineFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SoulOfTheMachineFrame.BorderSizePixel = 0
SoulOfTheMachineFrame.Parent = TabContentFrame
SoulOfTheMachineFrame.Visible = false

local SoulOfTheMachineLayout = SoulOfTheMachineFrame:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
SoulOfTheMachineLayout.Padding = UDim.new(0, 5)
SoulOfTheMachineLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SoulOfTheMachineLayout.Parent = SoulOfTheMachineFrame

-- Title for the section
createTextLabel(SoulOfTheMachineFrame, "العمود الثالث: روح الآلة", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 5), 16, Enum.Font.SourceSansBold)

-- Animate Object Controls
createTextLabel(SoulOfTheMachineFrame, "إحياء الجماد (مطاردة):", UDim2.new(0.9, 0, 0, 20), UDim2.new(0.05, 0, 0, 0), 14, Enum.Font.SourceSansBold)

-- Player List for Chasing
local ChasePlayerListContainer = Instance.new("Frame")
ChasePlayerListContainer.Name = "ChasePlayerListContainer"
ChasePlayerListContainer.Size = UDim2.new(0.9, 0, 0, 150)
ChasePlayerListContainer.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
ChasePlayerListContainer.BorderSizePixel = 0
ChasePlayerListContainer.Parent = SoulOfTheMachineFrame

local ChasePlayerListLayout = Instance.new("UIListLayout")
ChasePlayerListLayout.Padding = UDim.new(0, 5)
ChasePlayerListLayout.Parent = ChasePlayerListContainer

local function refreshChasePlayerList()
    for _, child in ipairs(ChasePlayerListContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local players = Players:GetPlayers()
    
    for _, targetPlayer in ipairs(players) do
        if targetPlayer ~= Player then
            local PlayerFrame = Instance.new("Frame")
            PlayerFrame.Size = UDim2.new(1, 0, 0, 30)
            PlayerFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            PlayerFrame.BorderSizePixel = 0
            PlayerFrame.Parent = ChasePlayerListContainer

            createTextLabel(PlayerFrame, targetPlayer.Name, UDim2.new(0.5, 0, 1, 0), UDim2.new(0.05, 0, 0, 0), 14, Enum.Font.SourceSans)

            local ChaseButton = createTextButton(PlayerFrame, "مطاردة", UDim2.new(0.3, 0, 0.8, 0), UDim2.new(0.65, 0, 0.1, 0), function()
                if SelectedPart then
                    animatePartToChase(SelectedPart, targetPlayer)
                else
                    print("يجب تحديد جزء أولاً!")
                end
            end)
            
            -- Drag-and-Drop Integration for ChaseButton
            ChaseButton.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragStart(ChaseButton)
                end
            end)
        end
    end
end

-- Button to refresh the list
local RefreshChaseButton = createTextButton(SoulOfTheMachineFrame, "تحديث قائمة المطاردة", UDim2.new(0.9, 0, 0, 30), UDim2.new(0.05, 0, 0, 0), refreshChasePlayerList)
RefreshChaseButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart(RefreshChaseButton)
    end
end)

-- Initial list refresh
refreshChasePlayerList()
Players.PlayerAdded:Connect(refreshChasePlayerList)
Players.PlayerRemoving:Connect(refreshChasePlayerList)

-- 14. Final Setup
switchTab(TabNames[1]) -- Default to the first tab

-- Connect Mouse.Button1Down to the selectPart function for a more intuitive selection process
Mouse.Button1Down:Connect(function()
    if MainWindow.Visible and HandOfCreationFrame.Visible then
        selectPart()
        PartStatusLabel.Text = "الجزء المحدد: " .. (SelectedPart and SelectedPart.Name or "لا يوجد")
    end
end)
