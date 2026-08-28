-- ==========================================
-- NURGISA HUB - ULTIMATE MM2 SCRIPT (ALL-IN-ONE)
-- ==========================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Удаляем старый UI если есть
if CoreGui:FindFirstChild("Nurgisa_Hub_Gui") then
    CoreGui.Nurgisa_Hub_Gui:Destroy()
end

-- Звук клика
local function PlayClickSound()
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9114220090"
    sound.Volume = 0.5
    sound.Parent = CoreGui
    sound:Play()
    Debris:AddItem(sound, 1)
end

-- Настройки функций
local Settings = {
    -- ESP
    BoxESP = false,
    NameESP = false,
    DistanceESP = false,
    HideInnocents = false,
    GunESP = false,
    GunTracer = false,
    CoinESP = false,
    -- Player
    WalkSpeed = 16,
    JumpPower = 50,
    Noclip = false,
    BunnyHop = false,
    SpinBot = false,
    SpinSpeed = 10,
    -- Combat (Aim & AutoShot)
    SheriffAimMurderer = false,
    MurdererAimSheriff = false,
    MurdererAimInnocent = false,
    AutoShot = false,
    AutoPickupGun = false,
    FOVCircle = false,
    FOVSize = 100,
    -- World
    FullBright = false,
    -- Theme & Scale
    Theme = "Purple",
    MenuScale = 1
}

-- Палитра тем
local Themes = {
    Purple = { Accent = Color3.fromRGB(120, 90, 255), Glow = Color3.fromRGB(140, 110, 255) },
    Red    = { Accent = Color3.fromRGB(255, 50, 50),   Glow = Color3.fromRGB(255, 80, 80) },
    Blue   = { Accent = Color3.fromRGB(0, 150, 255),   Glow = Color3.fromRGB(50, 180, 255) },
    Green  = { Accent = Color3.fromRGB(50, 230, 100),  Glow = Color3.fromRGB(80, 255, 130) },
    Cyan   = { Accent = Color3.fromRGB(0, 240, 255),   Glow = Color3.fromRGB(50, 255, 255) },
    Gold   = { Accent = Color3.fromRGB(255, 215, 0),   Glow = Color3.fromRGB(255, 235, 100) },
    Pink   = { Accent = Color3.fromRGB(255, 50, 150),  Glow = Color3.fromRGB(255, 100, 180) },
    Matrix = { Accent = Color3.fromRGB(0, 255, 100),   Glow = Color3.fromRGB(50, 255, 150) },
    Orange = { Accent = Color3.fromRGB(255, 140, 0),   Glow = Color3.fromRGB(255, 170, 50) },
    Rainbow= { Accent = Color3.fromRGB(255, 255, 255), Glow = Color3.fromRGB(255, 255, 255) }
}

-- FOV Circle (Безопасная инициализация для разных экзекьюторов)
local FOVDrawing = (pcall(function() return Drawing.new("Circle") end) and Drawing.new("Circle")) or {Visible = false}
if FOVDrawing and typeof(FOVDrawing) == "userdata" then
    pcall(function()
        FOVDrawing.Visible = false
        FOVDrawing.Transparency = 0.7
        FOVDrawing.Color = Color3.fromRGB(255, 255, 255)
        FOVDrawing.Thickness = 1.5
        FOVDrawing.Filled = false
    end)
end

-- ------------------------------------------
-- 1. ЛОГИКА ФУНКЦИЙ
-- ------------------------------------------
local function GetPlayerRole(player)
    if not player then return "Innocent", Color3.fromRGB(60, 255, 60) end
    local backpack = player:FindFirstChild("Backpack")
    local character = player.Character
    local hasKnife = (backpack and backpack:FindFirstChild("Knife")) or (character and character:FindFirstChild("Knife"))
    local hasGun = (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver"))) or (character and (character:FindFirstChild("Gun") or character:FindFirstChild("Revolver")))

    if hasKnife then
        return "Murderer", Color3.fromRGB(255, 60, 60)
    elseif hasGun then
        return "Sheriff", Color3.fromRGB(0, 150, 255)
    else
        return "Innocent", Color3.fromRGB(60, 255, 60)
    end
end

local function ClearPlayerESP(character)
    if not character then return end
    local box = character:FindFirstChild("Nurgisa_BoxESP")
    local nameTag = character:FindFirstChild("Nurgisa_NameESP")
    local infoTag = character:FindFirstChild("Nurgisa_InfoESP")
    if box then box:Destroy() end
    if nameTag then nameTag:Destroy() end
    if infoTag then infoTag:Destroy() end
end

local function UpdatePlayerESP(player)
    if player == LocalPlayer then return end
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")
    if not hrp or not head then ClearPlayerESP(character) return end

    local role, roleColor = GetPlayerRole(player)
    if Settings.HideInnocents and role == "Innocent" then
        ClearPlayerESP(character)
        return
    end

    if Settings.BoxESP then
        local box = character:FindFirstChild("Nurgisa_BoxESP")
        if not box then
            box = Instance.new("BoxHandleAdornment")
            box.Name = "Nurgisa_BoxESP"
            box.Size = Vector3.new(4, 6, 2)
            box.Adornee = hrp
            box.AlwaysOnTop = true
            box.ZIndex = 10
            box.Transparency = 0.5
            box.Parent = character
        end
        box.Color3 = roleColor
        box.Visible = true
    else
        local box = character:FindFirstChild("Nurgisa_BoxESP")
        if box then box:Destroy() end
    end

    if Settings.NameESP then
        local tag = character:FindFirstChild("Nurgisa_NameESP")
        local textLabel
        if not tag then
            tag = Instance.new("BillboardGui")
            tag.Name = "Nurgisa_NameESP"
            tag.Size = UDim2.new(0, 200, 0, 30)
            tag.StudsOffset = Vector3.new(0, 2.8, 0)
            tag.AlwaysOnTop = true
            tag.Adornee = head
            textLabel = Instance.new("TextLabel")
            textLabel.Name = "NameLabel"
            textLabel.Size = UDim2.new(1, 0, 1, 0)
            textLabel.BackgroundTransparency = 1
            textLabel.Font = Enum.Font.GothamBold
            textLabel.TextSize = 13
            textLabel.TextStrokeTransparency = 0.3
            textLabel.Parent = tag
            tag.Parent = character
        else
            textLabel = tag:FindFirstChild("NameLabel")
        end
        if textLabel then
            textLabel.Text = player.DisplayName
            textLabel.TextColor3 = roleColor
        end
    else
        local tag = character:FindFirstChild("Nurgisa_NameESP")
        if tag then tag:Destroy() end
    end

    if Settings.DistanceESP then
        local tag = character:FindFirstChild("Nurgisa_InfoESP")
        local textLabel
        if not tag then
            tag = Instance.new("BillboardGui")
            tag.Name = "Nurgisa_InfoESP"
            tag.Size = UDim2.new(0, 100, 0, 30)
            tag.StudsOffset = Vector3.new(0, -1.2, 0)
            tag.AlwaysOnTop = true
            tag.Adornee = hrp
            textLabel = Instance.new("TextLabel")
            textLabel.Name = "InfoLabel"
            textLabel.Size = UDim2.new(1, 0, 1, 0)
            textLabel.BackgroundTransparency = 1
            textLabel.Font = Enum.Font.GothamBold
            textLabel.TextSize = 12
            textLabel.TextXAlignment = Enum.TextXAlignment.Center
            textLabel.TextStrokeTransparency = 0.3
            textLabel.Parent = tag
            tag.Parent = character
        else
            textLabel = tag:FindFirstChild("InfoLabel")
        end
        if textLabel and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude)
            textLabel.Text = dist .. "m"
            textLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
        end
    else
        local tag = character:FindFirstChild("Nurgisa_InfoESP")
        if tag then tag:Destroy() end
    end
end

local function UpdateWorldESP()
    local gunDrop = workspace:FindFirstChild("GunDrop")
    if Settings.GunESP then
        if gunDrop and not gunDrop:FindFirstChild("Nurgisa_GunHighlight") then
            local hl = Instance.new("Highlight")
            hl.Name = "Nurgisa_GunHighlight"
            hl.FillColor = Color3.fromRGB(0, 200, 255)
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = gunDrop
        end
    else
        if gunDrop and gunDrop:FindFirstChild("Nurgisa_GunHighlight") then
            gunDrop.Nurgisa_GunHighlight:Destroy()
        end
    end

    if Settings.CoinESP then
        for _, item in pairs(workspace:GetDescendants()) do
            if item:IsA("BasePart") and (item.Name == "CoinVisual" or item.Name == "Coin" or item.Name == "Snowflake" or item.Name == "Candy") then
                if not item:FindFirstChild("Nurgisa_CoinBox") then
                    local box = Instance.new("BoxHandleAdornment")
                    box.Name = "Nurgisa_CoinBox"
                    box.Size = item.Size + Vector3.new(0.2, 0.2, 0.2)
                    box.Adornee = item
                    box.AlwaysOnTop = true
                    box.ZIndex = 5
                    box.Color3 = Color3.fromRGB(255, 215, 0)
                    box.Transparency = 0.3
                    box.Parent = item
                end
            end
        end
    else
        for _, item in pairs(workspace:GetDescendants()) do
            if item:FindFirstChild("Nurgisa_CoinBox") then item.Nurgisa_CoinBox:Destroy() end
        end
    end

    if Settings.FullBright then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
    end
end

local function RunAutoPickupGun()
    if not Settings.AutoPickupGun then return end
    local gunDrop = workspace:FindFirstChild("GunDrop")
    if gunDrop and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        if (hrp.Position - gunDrop.Position).Magnitude < 25 then
            hrp.CFrame = CFrame.new(gunDrop.Position + Vector3.new(0, 1, 0))
        end
    end
end

local function RunAutoShot()
    if not Settings.AutoShot then return end
    pcall(function()
        local character = LocalPlayer.Character
        if not character then return end
        local backpack = LocalPlayer.Backpack
        local gun = character:FindFirstChild("Gun") or backpack:FindFirstChild("Gun") or character:FindFirstChild("Revolver") or backpack:FindFirstChild("Revolver")
        if gun then
            for _, target in ipairs(Players:GetPlayers()) do
                if target ~= LocalPlayer and target.Character then
                    local targetChar = target.Character
                    local targetBp = target.Backpack
                    local hasKnife = targetChar:FindFirstChild("Knife") or targetBp:FindFirstChild("Knife")
                    if hasKnife and targetChar:FindFirstChild("HumanoidRootPart") then
                        local shootEvent = workspace:FindFirstChild("Shoot", true)
                        if shootEvent then
                            local args = { [1] = 1, [2] = targetChar.HumanoidRootPart.Position, [3] = "Gun" }
                            shootEvent:FireServer(unpack(args))
                        end
                    end
                end
            end
        end
    end)
end

local function RunAimBot()
    if Settings.FOVCircle and FOVDrawing and typeof(FOVDrawing) == "userdata" then
        pcall(function()
            FOVDrawing.Visible = true
            FOVDrawing.Radius = Settings.FOVSize
            FOVDrawing.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            if Settings.Theme == "Rainbow" then
                FOVDrawing.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
            else
                FOVDrawing.Color = Themes[Settings.Theme].Accent
            end
        end)
    elseif FOVDrawing and typeof(FOVDrawing) == "userdata" then
        pcall(function() FOVDrawing.Visible = false end)
    end

    if not (Settings.SheriffAimMurderer or Settings.MurdererAimSheriff or Settings.MurdererAimInnocent) then return end
    
    local targetPart = nil
    local shortestDist = math.huge
    local mousePos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local role, _ = GetPlayerRole(player)
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local upperTorso = player.Character:FindFirstChild("UpperTorso") or hrp
            if hrp then
                local shouldAim = false
                if Settings.SheriffAimMurderer and role == "Murderer" then shouldAim = true end
                if Settings.MurdererAimSheriff and role == "Sheriff" then shouldAim = true end
                if Settings.MurdererAimInnocent and role == "Innocent" then shouldAim = true end

                if shouldAim then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(upperTorso.Position)
                    if onScreen then
                        local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                        if screenDist <= Settings.FOVSize and screenDist < shortestDist then
                            shortestDist = screenDist
                            targetPart = upperTorso
                        end
                    end
                end
            end
        end
    end

    if targetPart then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
    end
end

-- Списки активных элементов для динамического обновления цвета темы
local ActiveThemeElements = {}
local MainFrame, MainStroke, OpenStroke
local Categories = {}
local AllItems = {}
local activeCategory = nil

RunService.RenderStepped:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then UpdatePlayerESP(player) end
    end
    UpdateWorldESP()
    RunAimBot()
    RunAutoPickupGun()
    RunAutoShot()
    
    if Settings.Theme == "Rainbow" then
        local rainbowColor = Color3.fromHSV(tick() % 5 / 5, 1, 1)
        if MainStroke then MainStroke.Color = rainbowColor end
        if OpenStroke then OpenStroke.Color = rainbowColor end
        for _, obj in ipairs(ActiveThemeElements) do
            if obj and obj.Parent then obj.BackgroundColor3 = rainbowColor end
        end
        for name, data in pairs(Categories) do
            if data.Button.BackgroundTransparency == 0 then
                data.Button.BackgroundColor3 = rainbowColor
            end
        end
    end

    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        local hum = char.Humanoid
        hum.WalkSpeed = Settings.WalkSpeed
        hum.JumpPower = Settings.JumpPower
        if Settings.BunnyHop and hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if Settings.SpinBot and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Settings.SpinSpeed), 0)
        end
    end

    if Settings.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- ------------------------------------------
-- 2. ИНТЕРФЕЙС
-- ------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Nurgisa_Hub_Gui"
ScreenGui.ResetOnSpawn = false
if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = CoreGui end

-- Передвигаемая кнопка открытия
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenButton"
OpenBtn.Size = UDim2.new(0, 45, 0, 45)
OpenBtn.Position = UDim2.new(1, -60, 0.85, 0)
OpenBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
OpenBtn.Text = "⚡"
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.TextSize = 18
OpenBtn.Visible = false
OpenBtn.Active = true
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(1, 0)
OpenCorner.Parent = OpenBtn

OpenStroke = Instance.new("UIStroke")
OpenStroke.Thickness = 2
OpenStroke.Color = Themes.Purple.Accent
OpenStroke.Parent = OpenBtn

-- Логика перетаскивания OpenBtn
local dragging, dragInput, dragStart, startPos
OpenBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = OpenBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
OpenBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        OpenBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 620, 0, 380)
MainFrame.Position = UDim2.new(0.5, -310, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Масштабирование меню (UIScale)
local MenuScale = Instance.new("UIScale")
MenuScale.Scale = 1
MenuScale.Parent = MainFrame

MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.5
MainStroke.Color = Themes.Purple.Accent
MainStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame

local LogoTitle = Instance.new("TextLabel")
LogoTitle.Size = UDim2.new(0, 160, 1, 0)
LogoTitle.Position = UDim2.new(0, 15, 0, 0)
LogoTitle.BackgroundTransparency = 1
LogoTitle.Text = "⚡ Nurgisa Hub"
LogoTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoTitle.TextSize = 15
LogoTitle.Font = Enum.Font.GothamBold
LogoTitle.TextXAlignment = Enum.TextXAlignment.Left
LogoTitle.Parent = TopBar

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(0, 200, 0, 28)
SearchBox.Position = UDim2.new(0, 180, 0.5, -14)
SearchBox.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
SearchBox.PlaceholderText = "Search functions..."
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(220, 220, 240)
SearchBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 140)
SearchBox.TextSize = 12
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.Parent = TopBar

local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 6)
SearchCorner.Parent = SearchBox

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0.5, -15)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(180, 180, 200)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 165, 1, -45)
Sidebar.Position = UDim2.new(0, 0, 0, 45)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.Parent = Sidebar

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -165, 1, -45)
ContentArea.Position = UDim2.new(0, 165, 0, 45)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local function CreateCategory(name, order)
    local CatBtn = Instance.new("TextButton")
    CatBtn.Size = UDim2.new(0.9, 0, 0, 36)
    CatBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    CatBtn.BackgroundTransparency = 1
    CatBtn.Text = "   " .. name
    CatBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
    CatBtn.TextSize = 12
    CatBtn.Font = Enum.Font.GothamMedium
    CatBtn.TextXAlignment = Enum.TextXAlignment.Left
    CatBtn.LayoutOrder = order
    CatBtn.Parent = Sidebar

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = CatBtn

    local Page = Instance.new("ScrollingFrame")
    Page.Name = name .. "Page"
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.Visible = false
    Page.CanvasSize = UDim2.new(0, 0, 2, 0)
    Page.Parent = ContentArea

    local PageLayout = Instance.new("UIListLayout")
    PageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PageLayout.Padding = UDim.new(0, 6)
    PageLayout.Parent = Page

    Categories[name] = {Button = CatBtn, Page = Page}

    CatBtn.MouseButton1Click:Connect(function()
        for catName, data in pairs(Categories) do
            data.Page.Visible = false
            TweenService:Create(data.Button, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(160, 160, 180)}):Play()
        end
        Page.Visible = true
        activeCategory = name
        PlayClickSound()
        local activeColor = Settings.Theme == "Rainbow" and Color3.fromHSV(tick() % 5 / 5, 1, 1) or Themes[Settings.Theme].Accent
        TweenService:Create(CatBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0, BackgroundColor3 = activeColor, TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)

    return Page
end

local MainSection = CreateCategory("Main", 1)
local CombatSection = CreateCategory("Combat", 2)
local AutoFarmSection = CreateCategory("Auto Farm", 3)
local TeleportSection = CreateCategory("Teleport", 4)
local VisualsSection = CreateCategory("Visuals", 5)
local SkinchangerSection = CreateCategory("Skinchanger", 6)
local SettingsSection = CreateCategory("Settings", 7)

local function AddToggle(parent, name, settingKey)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.95, 0, 0, 40)
    Frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Frame.BorderSizePixel = 0
    Frame.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.65, 0, 1, 0)
    Label.Position = UDim2.new(0.04, 0, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 220, 230)
    Label.TextSize = 12
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 40, 0, 22)
    ToggleBtn.Position = UDim2.new(1, -48, 0.5, -11)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    ToggleBtn.Text = ""
    ToggleBtn.AutoButtonColor = false
    ToggleBtn.Parent = Frame

    local TCorner = Instance.new("UICorner")
    TCorner.CornerRadius = UDim.new(1, 0)
    TCorner.Parent = ToggleBtn

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = UDim2.new(0, 3, 0.5, -8)
    Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Circle.Parent = ToggleBtn

    local CCircle = Instance.new("UICorner")
    CCircle.CornerRadius = UDim.new(1, 0)
    CCircle.Parent = Circle

    ToggleBtn.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        PlayClickSound()
        local accent = Settings.Theme == "Rainbow" and Color3.fromHSV(tick() % 5 / 5, 1, 1) or Themes[Settings.Theme].Accent
        if Settings[settingKey] then
            TweenService:Create(ToggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = accent}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.2), {Position = UDim2.new(1, -19, 0.5, -8)}):Play()
            table.insert(ActiveThemeElements, ToggleBtn)
        else
            TweenService:Create(ToggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(45, 45, 58)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 3, 0.5, -8)}):Play()
            for i, v in ipairs(ActiveThemeElements) do if v == ToggleBtn then table.remove(ActiveThemeElements, i) end end
        end
    end)

    table.insert(AllItems, {Name = name:lower(), Frame = Frame, Category = parent.Name})
end

local function AddSlider(parent, name, min, max, default, settingKey)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.95, 0, 0, 52)
    Frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Frame.BorderSizePixel = 0
    Frame.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 0, 24)
    Label.Position = UDim2.new(0.04, 0, 0, 2)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 220, 230)
    Label.TextSize = 12
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ValLbl = Instance.new("TextLabel")
    ValLbl.Size = UDim2.new(0.3, 0, 0, 24)
    ValLbl.Position = UDim2.new(0.66, 0, 0, 2)
    ValLbl.BackgroundTransparency = 1
    ValLbl.Text = tostring(default)
    ValLbl.TextColor3 = Themes.Purple.Accent
    ValLbl.TextSize = 12
    ValLbl.Font = Enum.Font.GothamBold
    ValLbl.TextXAlignment = Enum.TextXAlignment.Right
    ValLbl.Parent = Frame
    table.insert(ActiveThemeElements, ValLbl)

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0.92, 0, 0, 6)
    Bar.Position = UDim2.new(0.04, 0, 0, 36)
    Bar.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    Bar.BorderSizePixel = 0
    Bar.Parent = Frame

    local BCorner = Instance.new("UICorner")
    BCorner.CornerRadius = UDim.new(1, 0)
    BCorner.Parent = Bar

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Themes.Purple.Accent
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar
    table.insert(ActiveThemeElements, Fill)

    local FCorner = Instance.new("UICorner")
    FCorner.CornerRadius = UDim.new(1, 0)
    FCorner.Parent = Fill

    local draggingBar = false
    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingBar = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingBar = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingBar and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local pos = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * pos)
            Fill.Size = UDim2.new(pos, 0, 1, 0)
            ValLbl.Text = tostring(val)
            Settings[settingKey] = val
        end
    end)

    table.insert(AllItems, {Name = name:lower(), Frame = Frame, Category = parent.Name})
end

local function AddDropdown(parent, name, options, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.95, 0, 0, 38)
    Frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Frame.BorderSizePixel = 0
    Frame.ClipsDescendants = true
    Frame.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -30, 0, 38)
    Label.Position = UDim2.new(0.04, 0, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name .. ": Default"
    Label.TextColor3 = Color3.fromRGB(220, 220, 230)
    Label.TextSize = 12
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Arrow = Instance.new("TextLabel")
    Arrow.Size = UDim2.new(0, 20, 0, 38)
    Arrow.Position = UDim2.new(1, -25, 0, 0)
    Arrow.BackgroundTransparency = 1
    Arrow.Text = "▼"
    Arrow.TextColor3 = Color3.fromRGB(160, 160, 180)
    Arrow.TextSize = 10
    Arrow.Font = Enum.Font.GothamBold
    Arrow.Parent = Frame

    local isOpen = false
    local dropdownHeight = 38 + (#options * 30)

    local DropdownBtn = Instance.new("TextButton")
    DropdownBtn.Size = UDim2.new(1, 0, 0, 38)
    DropdownBtn.BackgroundTransparency = 1
    DropdownBtn.Text = ""
    DropdownBtn.Parent = Frame

    local OptionContainer = Instance.new("ScrollingFrame")
    OptionContainer.Size = UDim2.new(1, 0, 0, #options * 30)
    OptionContainer.Position = UDim2.new(0, 0, 0, 38)
    OptionContainer.BackgroundTransparency = 1
    OptionContainer.BorderSizePixel = 0
    OptionContainer.CanvasSize = UDim2.new(0, 0, 0, #options * 30)
    OptionContainer.ScrollBarThickness = 2
    OptionContainer.Parent = Frame

    local OptionLayout = Instance.new("UIListLayout")
    OptionLayout.SortOrder = Enum.SortOrder.LayoutOrder
    OptionLayout.Parent = OptionContainer

    for _, opt in ipairs(options) do
        local OptBtn = Instance.new("TextButton")
        OptBtn.Size = UDim2.new(1, 0, 0, 30)
        OptBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        OptBtn.BackgroundTransparency = 0.5
        OptBtn.Text = "  " .. opt
        OptBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        OptBtn.TextSize = 11
        OptBtn.Font = Enum.Font.Gotham
        OptBtn.TextXAlignment = Enum.TextXAlignment.Left
        OptBtn.Parent = OptionContainer

        OptBtn.MouseButton1Click:Connect(function()
            Label.Text = name .. ": " .. opt
            isOpen = false
            TweenService:Create(Frame, TweenInfo.new(0.2), {Size = UDim2.new(0.95, 0, 0, 38)}):Play()
            Arrow.Text = "▼"
            PlayClickSound()
            callback(opt)
        end)
    end

    DropdownBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        PlayClickSound()
        if isOpen then
            TweenService:Create(Frame, TweenInfo.new(0.2), {Size = UDim2.new(0.95, 0, 0, dropdownHeight)}):Play()
            Arrow.Text = "▲"
        else
            TweenService:Create(Frame, TweenInfo.new(0.2), {Size = UDim2.new(0.95, 0, 0, 38)}):Play()
            Arrow.Text = "▼"
        end
    end)

    table.insert(AllItems, {Name = name:lower(), Frame = Frame, Category = parent.Name})
end

-- --- НАПОЛНЕНИЕ ВКЛАДОК ---
AddToggle(MainSection, "FullBright (No Darkness)", "FullBright")
AddToggle(MainSection, "Noclip", "Noclip")
AddToggle(MainSection, "BunnyHop", "BunnyHop")
AddToggle(MainSection, "SpinBot", "SpinBot")
AddSlider(MainSection, "Spin Speed", 1, 50, 10, "SpinSpeed")
AddSlider(MainSection, "WalkSpeed", 16, 100, 16, "WalkSpeed")
AddSlider(MainSection, "JumpPower", 50, 100, 50, "JumpPower")

AddToggle(CombatSection, "Auto Shot (Auto Shoot Murderer)", "AutoShot")
AddToggle(CombatSection, "Auto Pickup Gun", "AutoPickupGun")
AddToggle(CombatSection, "FOV Circle", "FOVCircle")
AddSlider(CombatSection, "FOV Size", 30, 300, 100, "FOVSize")
AddToggle(CombatSection, "Sheriff -> Aim Murderer", "SheriffAimMurderer")
AddToggle(CombatSection, "Murderer -> Aim Sheriff", "MurdererAimSheriff")
AddToggle(CombatSection, "Murderer -> Aim Innocent", "MurdererAimInnocent")

AddToggle(AutoFarmSection, "Coin ESP (All Coins)", "CoinESP")

AddToggle(VisualsSection, "Box ESP", "BoxESP")
AddToggle(VisualsSection, "Name ESP", "NameESP")
AddToggle(VisualsSection, "Distance ESP", "DistanceESP")
AddToggle(VisualsSection, "Hide Innocents", "HideInnocents")
AddToggle(VisualsSection, "Dropped Gun ESP", "GunESP")

-- Скинченджер со списком топовых скинов
local KnifeSkins = {"Default", "Harvester", "Corrupt", "Bat", "Elderwood Scythe", "Sakura", "Icebreaker", "Candy", "Sugar", "Chromas (All)", "Flowering"}
local GunSkins = {"Default", "Luger", "Darkbringer", "Ew Revolver", "Laser", "Logchopper", "Candy Gun", "Blaster", "Virtual"}

AddDropdown(SkinchangerSection, "Knife Skin", KnifeSkins, function(selected)
    print("Выбран скин ножа: " .. selected)
end)

AddDropdown(SkinchangerSection, "Gun Skin", GunSkins, function(selected)
    print("Выбран скин пистолета: " .. selected)
end)

-- Настройки: Ползунок масштаба и Темы
AddSlider(SettingsSection, "Menu Scale Size (%)", 70, 150, 100, "MenuScale")
-- Динамический апдейт масштаба UI
RunService.RenderStepped:Connect(function()
    MenuScale.Scale = Settings.MenuScale / 100
end)

local function AddThemeButton(themeName, color)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.95, 0, 0, 35)
    Btn.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Btn.Text = "  🎨 Theme: " .. themeName
    Btn.TextColor3 = Color3.fromRGB(220, 220, 230)
    Btn.TextSize = 12
    Btn.Font = Enum.Font.GothamMedium
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Parent = SettingsSection

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Btn

    local Ind = Instance.new("Frame")
    Ind.Size = UDim2.new(0, 18, 0, 18)
    Ind.Position = UDim2.new(1, -26, 0.5, -9)
    Ind.BackgroundColor3 = color
    Ind.Parent = Btn

    local ICorner = Instance.new("UICorner")
    ICorner.CornerRadius = UDim.new(1, 0)
    ICorner.Parent = Ind

    Btn.MouseButton1Click:Connect(function()
        Settings.Theme = themeName
        PlayClickSound()
        if themeName ~= "Rainbow" then
            local tData = Themes[themeName]
            MainStroke.Color = tData.Accent
            OpenStroke.Color = tData.Accent
            for _, obj in ipairs(ActiveThemeElements) do
                if obj and obj.Parent then obj.BackgroundColor3 = tData.Accent end
            end
            if activeCategory and Categories[activeCategory] then
                Categories[activeCategory].Button.BackgroundColor3 = tData.Accent
            end
        end
    end)
end

AddThemeButton("Purple", Themes.Purple.Accent)
AddThemeButton("Red", Themes.Red.Accent)
AddThemeButton("Blue", Themes.Blue.Accent)
AddThemeButton("Green", Themes.Green.Accent)
AddThemeButton("Cyan", Themes.Cyan.Accent)
AddThemeButton("Gold", Themes.Gold.Accent)
AddThemeButton("Pink", Themes.Pink.Accent)
AddThemeButton("Matrix", Themes.Matrix.Accent)
AddThemeButton("Orange", Themes.Orange.Accent)
AddThemeButton("Rainbow", Color3.fromRGB(255, 100, 255))

-- Умный поиск с телепортацией и подсветкой
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local query = SearchBox.Text:lower()
    if query == "" then return end

    for _, item in ipairs(AllItems) do
        if item.Name:find(query) then
            local targetCategory = item.Category
            for catName, data in pairs(Categories) do
                data.Page.Visible = false
                TweenService:Create(data.Button, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(160, 160, 180)}):Play()
            end
            if Categories[targetCategory] then
                Categories[targetCategory].Page.Visible = true
                activeCategory = targetCategory
                local activeColor = Settings.Theme == "Rainbow" and Color3.fromHSV(tick() % 5 / 5, 1, 1) or Themes[Settings.Theme].Accent
                TweenService:Create(Categories[targetCategory].Button, TweenInfo.new(0.2), {BackgroundTransparency = 0, BackgroundColor3 = activeColor, TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
            end

            -- Эффект мигания на 2 секунды
            task.spawn(function()
                local origColor = item.Frame.BackgroundColor3
                for i = 1, 4 do
                    item.Frame.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
                    task.wait(0.25)
                    item.Frame.BackgroundColor3 = origColor
                    task.wait(0.25)
                end
            end)
            break
        end
    end
end)

-- Инициализация первой вкладки
Categories["Main"].Page.Visible = true
activeCategory = "Main"
Categories["Main"].Button.BackgroundColor3 = Themes.Purple.Accent
Categories["Main"].Button.BackgroundTransparency = 0
Categories["Main"].Button.TextColor3 = Color3.fromRGB(255, 255, 255)

-- Кнопки сворачивания/открытия
CloseBtn.MouseButton1Click:Connect(function()
    PlayClickSound()
    TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1}):Play()
    task.wait(0.25)
    MainFrame.Visible = false
    OpenBtn.Visible = true
end)

OpenBtn.MouseButton1Click:Connect(function()
    PlayClickSound()
    OpenBtn.Visible = false
    MainFrame.Visible = true
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 620, 0, 380), BackgroundTransparency = 0}):Play()
end)
