--[[
    AURA LONG ROAD
    by Chebyrek1337
    ESP + Ускорение + Автосбор + Неуязвимость
]]

-- ========== ЗАЩИТА ==========
pcall(function() 
    for _, v in pairs(game:GetService("CoreGui"):GetChildren()) do 
        if v.Name:find("AuraRoad") then v:Destroy() end 
    end 
end)

-- ========== СЕРВИСЫ ==========
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Workspace = game:GetService("Workspace")

-- ========== НАСТРОЙКИ ==========
local settings = {
    -- Основное
    menuKey = Enum.KeyCode.Insert,
    themeColor = Color3.fromRGB(0, 200, 255),  -- Голубой (как небо)
    
    -- ESP
    espCoins = true,
    espObstacles = true,
    espPowerups = true,
    
    -- Авто
    autoCollect = false,
    autoAvoid = false,
    infiniteFuel = false,
    
    -- Движение
    speed = 50,
    speedEnabled = false,
    
    -- Защита
    godMode = false,
    noDamage = false
}

-- ========== ESP ==========
local function addESP(instance, color, name)
    if not instance then return end
    if instance:FindFirstChild("RoadESP") then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "RoadESP"
    highlight.Adornee = instance
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = color
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.new(1,1,1)
    highlight.Parent = instance
    
    if name then
        local bill = Instance.new("BillboardGui")
        bill.Name = "RoadText"
        bill.Adornee = instance
        bill.Size = UDim2.new(0, 100, 0, 30)
        bill.StudsOffset = Vector3.new(0, 3, 0)
        bill.AlwaysOnTop = true
        bill.Parent = instance
        
        local label = Instance.new("TextLabel", bill)
        label.Size = UDim2.new(1,0,1,0)
        label.Text = name
        label.TextColor3 = Color3.new(1,1,1)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.TextStrokeTransparency = 0
    end
end

-- ========== СКАНИРОВАНИЕ ==========
local function scanItems()
    for _, v in pairs(Workspace:GetDescendants()) do
        -- Монеты
        if v:IsA("Part") and (v.Name:find("Coin") or v.Name:find("coin")) and settings.espCoins then
            addESP(v, Color3.fromRGB(255, 215, 0), "💰 МОНЕТА")
        end
        
        -- Препятствия
        if v:IsA("Part") and (v.Name:find("Obstacle") or v.Name:find("obstacle") or v.Name:find("Rock") or v.Name:find("rock")) and settings.espObstacles then
            addESP(v, Color3.fromRGB(255, 0, 0), "⚠️ ПРЕПЯТСТВИЕ")
        end
        
        -- Усилители
        if v:IsA("Part") and (v.Name:find("Power") or v.Name:find("power") or v.Name:find("Boost") or v.Name:find("boost")) and settings.espPowerups then
            addESP(v, Color3.fromRGB(0, 255, 0), "⚡ УСКОРЕНИЕ")
        end
    end
end

-- ========== АВТОСБОР МОНЕТ ==========
local function autoCollectCoins()
    if not settings.autoCollect then return end
    if not LP.Character then return end
    
    local root = LP.Character:FindFirstChild("HumanoidRootPart") or LP.Character:FindFirstChild("VehicleSeat")
    if not root then return end
    
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Part") and (v.Name:find("Coin") or v.Name:find("coin")) then
            local dist = (v.Position - root.Position).Magnitude
            if dist < 20 then
                root.CFrame = CFrame.new(v.Position)
                break
            end
        end
    end
end

-- ========== АВТО-УВОРОТ ==========
local function autoAvoidObstacles()
    if not settings.autoAvoid then return end
    if not LP.Character then return end
    
    local root = LP.Character:FindFirstChild("HumanoidRootPart") or LP.Character:FindFirstChild("VehicleSeat")
    if not root then return end
    
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Part") and (v.Name:find("Obstacle") or v.Name:find("obstacle")) then
            local dist = (v.Position - root.Position).Magnitude
            if dist < 15 then
                -- Уворачиваемся в сторону
                root.CFrame = root.CFrame * CFrame.new(5, 0, 0)
                task.wait(0.1)
                break
            end
        end
    end
end

-- ========== БЕСКОНЕЧНОЕ ТОПЛИВО ==========
local function infiniteFuel()
    if not settings.infiniteFuel then return end
    if not LP.Character then return end
    
    local fuel = LP.Character:FindFirstChild("Fuel") or LP.Character:FindFirstChild("Gas")
    if fuel and fuel:IsA("NumberValue") then
        fuel.Value = 100
    end
end

-- ========== РЕЖИМ БОГА ==========
local function godMode()
    if not settings.godMode then return end
    if not LP.Character then return end
    
    local humanoid = LP.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.MaxHealth = 9e9
        humanoid.Health = 9e9
    end
    
    local vehicle = LP.Character:FindFirstChild("VehicleSeat")
    if vehicle then
        vehicle.Health = 9e9
    end
end

-- ========== НЕТ УРОНА ==========
local function noDamage()
    if not settings.noDamage then return end
    if not LP.Character then return end
    
    for _, v in pairs(LP.Character:GetDescendants()) do
        if v:IsA("Script") and (v.Name:find("Damage") or v.Name:find("Hit")) then
            v.Disabled = true
        end
    end
end

-- ========== УСКОРЕНИЕ ==========
Run.Stepped:Connect(function()
    if settings.speedEnabled and LP.Character then
        local vehicle = LP.Character:FindFirstChild("VehicleSeat")
        if vehicle then
            -- Для машин
            vehicle.MaxSpeed = settings.speed
        else
            -- Для пешком
            local humanoid = LP.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = settings.speed
            end
        end
    end
end)

-- ========== ОСНОВНОЙ ЦИКЛ ==========
Run.RenderStepped:Connect(function()
    autoCollectCoins()
    autoAvoidObstacles()
    infiniteFuel()
    godMode()
    noDamage()
end)

-- ========== ЗАПУСК ESP ==========
scanItems()

Workspace.DescendantAdded:Connect(function(v)
    task.wait(0.1)
    if v:IsA("Part") and (v.Name:find("Coin") or v.Name:find("coin")) and settings.espCoins then
        addESP(v, Color3.fromRGB(255, 215, 0), "💰 МОНЕТА")
    end
    if v:IsA("Part") and (v.Name:find("Obstacle") or v.Name:find("obstacle")) and settings.espObstacles then
        addESP(v, Color3.fromRGB(255, 0, 0), "⚠️ ПРЕПЯТСТВИЕ")
    end
    if v:IsA("Part") and (v.Name:find("Power") or v.Name:find("power") or v.Name:find("Boost")) and settings.espPowerups then
        addESP(v, Color3.fromRGB(0, 255, 0), "⚡ УСКОРЕНИЕ")
    end
end)

-- ========== МЕНЮ ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AuraRoad"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.DisplayOrder = 9999
ScreenGui.IgnoreGuiInset = true

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 280, 0, 380)
Main.Position = UDim2.new(0.5, -140, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Visible = true

local MainCorner = Instance.new("UICorner", Main)
MainCorner.CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = settings.themeColor
MainStroke.Thickness = 2

-- Шапка
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = settings.themeColor
Header.BorderSizePixel = 0

local HeaderCorner = Instance.new("UICorner", Header)
HeaderCorner.CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(1, -35, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.Text = "AURA LONG ROAD"
Title.TextColor3 = Color3.new(0, 0, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.BackgroundTransparency = 1

local Close = Instance.new("TextButton", Header)
Close.Size = UDim2.new(0, 25, 0, 25)
Close.Position = UDim2.new(1, -30, 0, 7.5)
Close.Text = "✕"
Close.TextColor3 = Color3.new(0, 0, 0)
Close.BackgroundColor3 = Color3.fromRGB(255,255,255)
Close.BackgroundTransparency = 0.3
Close.BorderSizePixel = 0

local CloseCorner = Instance.new("UICorner", Close)
CloseCorner.CornerRadius = UDim.new(0, 6)
Close.MouseButton1Click:Connect(function() Main.Visible = false end)

-- Контейнер
local Container = Instance.new("ScrollingFrame", Main)
Container.Size = UDim2.new(1, -20, 1, -50)
Container.Position = UDim2.new(0, 10, 0, 45)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 2, 0)
Container.ScrollBarThickness = 4
Container.ScrollBarImageColor3 = settings.themeColor

local Layout = Instance.new("UIListLayout", Container)
Layout.Padding = UDim.new(0, 5)

-- Функция переключателя
local function createToggle(text, var)
    local btn = Instance.new("TextButton", Container)
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Text = ""
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    btn.BorderSizePixel = 0
    
    local btnCorner = Instance.new("UICorner", btn)
    btnCorner.CornerRadius = UDim.new(0, 6)
    
    local label = Instance.new("TextLabel", btn)
    label.Size = UDim2.new(1, -40, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.BackgroundTransparency = 1
    
    local toggle = Instance.new("Frame", btn)
    toggle.Size = UDim2.new(0, 18, 0, 18)
    toggle.Position = UDim2.new(1, -28, 0.5, -9)
    toggle.BackgroundColor3 = settings[var] and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
    
    local toggleCorner = Instance.new("UICorner", toggle)
    toggleCorner.CornerRadius = UDim.new(1, 0)
    
    btn.MouseButton1Click:Connect(function()
        settings[var] = not settings[var]
        toggle.BackgroundColor3 = settings[var] and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
        
        -- Пересканируем ESP
        if var:find("esp") then
            for _, v in pairs(Workspace:GetDescendants()) do
                local esp = v:FindFirstChild("RoadESP")
                if esp then esp:Destroy() end
                local text = v:FindFirstChild("RoadText")
                if text then text:Destroy() end
            end
            scanItems()
        end
    end)
end

-- Заполняем меню
createToggle("💰 ESP Монеты", "espCoins")
createToggle("⚠️ ESP Препятствия", "espObstacles")
createToggle("⚡ ESP Усилители", "espPowerups")
createToggle("🤖 Автосбор", "autoCollect")
createToggle("🔄 Автоуворот", "autoAvoid")
createToggle("⛽ Беск. топливо", "infiniteFuel")
createToggle("⚡ Ускорение", "speedEnabled")
createToggle("🛡️ Режим бога", "godMode")
createToggle("💊 Нет урона", "noDamage")

-- Слайдер скорости
local speedFrame = Instance.new("Frame", Container)
speedFrame.Size = UDim2.new(1, 0, 0, 35)
speedFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)

local speedCorner = Instance.new("UICorner", speedFrame)
speedCorner.CornerRadius = UDim.new(0, 6)

local speedLabel = Instance.new("TextLabel", speedFrame)
speedLabel.Size = UDim2.new(0.5, -5, 1, 0)
speedLabel.Position = UDim2.new(0, 10, 0, 0)
speedLabel.Text = "Скорость: " .. settings.speed
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 14
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.BackgroundTransparency = 1

local speedMinus = Instance.new("TextButton", speedFrame)
speedMinus.Size = UDim2.new(0.15, 0, 0, 25)
speedMinus.Position = UDim2.new(0.7, 0, 0.5, -12.5)
speedMinus.Text = "-"
speedMinus.BackgroundColor3 = Color3.fromRGB(200,0,0)
speedMinus.TextColor3 = Color3.new(1,1,1)
speedMinus.BorderSizePixel = 0

local speedPlus = Instance.new("TextButton", speedFrame)
speedPlus.Size = UDim2.new(0.15, 0, 0, 25)
speedPlus.Position = UDim2.new(0.85, 0, 0.5, -12.5)
speedPlus.Text = "+"
speedPlus.BackgroundColor3 = Color3.fromRGB(0,200,0)
speedPlus.TextColor3 = Color3.new(0,0,0)
speedPlus.BorderSizePixel = 0

speedMinus.MouseButton1Click:Connect(function()
    settings.speed = math.max(20, settings.speed - 5)
    speedLabel.Text = "Скорость: " .. settings.speed
end)

speedPlus.MouseButton1Click:Connect(function()
    settings.speed = math.min(200, settings.speed + 5)
    speedLabel.Text = "Скорость: " .. settings.speed
end)

-- Открытие меню
UIS.InputBegan:Connect(function(input)
    if input.KeyCode == settings.menuKey then
        Main.Visible = not Main.Visible
    end
end)

print("✅ AURA LONG ROAD")
print("👑 by Chebyrek1337 | Езжай и собирай!")
