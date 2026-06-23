-- Delta Mobile Mega Script v5.0 - ПОЛНАЯ ТЕЛЕФОННАЯ ВЕРСИЯ
-- ВСЕ ФУНКЦИИ РАБОТАЮТ НА ТЕЛЕФОНЕ

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Delta Mobile Pro", "DarkTheme")
Window:SetDraggable(true)

local player = game.Players.LocalPlayer
local char = player.Character
local UserInput = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- ===== ПЕРЕМЕННЫЕ =====
local flying = false
local speed = 50
local walkSpeed = 16
local jumpPower = 50
local pushForce = 100
local wallHopForce = 80
local speedActive = false
local jumpActive = false
local pushActive = false
local wallHopActive = false
local noclipActive = false
local teleportActive = false

-- ===== СОЗДАНИЕ ДЖОЙСТИКА =====
local joystickActive = false
local joystickPos = Vector2.new(0, 0)
local joystickRadius = 100
local joystickGUI, joystickBg, joystickCenter

local function CreateJoystick()
    local gui = Instance.new("ScreenGui")
    gui.Name = "JoystickGUI"
    gui.Parent = player.PlayerGui
    gui.ResetOnSpawn = false
    
    local bg = Instance.new("ImageLabel")
    bg.Size = UDim2.new(0, 160, 0, 160)
    bg.Position = UDim2.new(0.03, 0, 0.7, 0)
    bg.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    bg.BackgroundTransparency = 0.7
    bg.BorderSizePixel = 3
    bg.BorderColor3 = Color3.fromRGB(0, 150, 255)
    bg.Parent = gui
    bg.Name = "JoystickBg"
    bg.ZIndex = 10
    
    local ring = Instance.new("ImageLabel")
    ring.Size = UDim2.new(0, 120, 0, 120)
    ring.Position = UDim2.new(0.5, -60, 0.5, -60)
    ring.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ring.BackgroundTransparency = 0.9
    ring.BorderSizePixel = 2
    ring.BorderColor3 = Color3.fromRGB(100, 200, 255)
    ring.Parent = bg
    ring.Name = "Ring"
    ring.ZIndex = 11
    
    local center = Instance.new("ImageLabel")
    center.Size = UDim2.new(0, 50, 0, 50)
    center.Position = UDim2.new(0.5, -25, 0.5, -25)
    center.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    center.BackgroundTransparency = 0.2
    center.BorderSizePixel = 0
    center.Parent = bg
    center.Name = "JoystickCenter"
    center.ZIndex = 12
    
    local dot = Instance.new("ImageLabel")
    dot.Size = UDim2.new(0, 15, 0, 15)
    dot.Position = UDim2.new(0.5, -7.5, 0.5, -7.5)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dot.BackgroundTransparency = 0
    dot.BorderSizePixel = 0
    dot.Parent = center
    dot.Name = "Dot"
    dot.ZIndex = 13
    
    return gui, bg, center
end

joystickGUI, joystickBg, joystickCenter = CreateJoystick()

-- ОБРАБОТКА КАСАНИЙ ДЛЯ ДЖОЙСТИКА
UserInput.TouchBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not flying then return end
    
    local pos = input.Position
    local bgPos = joystickBg.AbsolutePosition
    local bgSize = joystickBg.AbsoluteSize
    local center = bgPos + bgSize / 2
    local dist = (pos - center).Magnitude
    
    if dist < joystickRadius + 80 then
        joystickActive = true
        joystickPos = Vector2.new(0, 0)
    end
end)

UserInput.TouchMoved:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not joystickActive or not flying then return end
    
    local pos = input.Position
    local bgPos = joystickBg.AbsolutePosition
    local bgSize = joystickBg.AbsoluteSize
    local center = bgPos + bgSize / 2
    local delta = pos - center
    local dist = delta.Magnitude
    
    if dist > joystickRadius then
        delta = delta / dist * joystickRadius
    end
    
    joystickPos = Vector2.new(delta.X / joystickRadius, delta.Y / joystickRadius)
    joystickCenter.Position = UDim2.new(0.5, delta.X - 25, 0.5, delta.Y - 25)
end)

UserInput.TouchEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    joystickActive = false
    joystickPos = Vector2.new(0, 0)
    joystickCenter.Position = UDim2.new(0.5, -25, 0.5, -25)
end)

-- ===== СОЗДАНИЕ МОБИЛЬНЫХ КНОПОК =====
local btnGUI, upBtn, downBtn, jumpBtn, speedBtn

local function CreateMobileButtons()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MobileButtons"
    gui.Parent = player.PlayerGui
    gui.ResetOnSpawn = false
    
    -- Кнопка ВВЕРХ
    upBtn = Instance.new("TextButton")
    upBtn.Size = UDim2.new(0, 75, 0, 75)
    upBtn.Position = UDim2.new(0.5, -37.5, 0.7, -37.5)
    upBtn.Text = "▲"
    upBtn.TextSize = 35
    upBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    upBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    upBtn.BorderSizePixel = 0
    upBtn.Parent = gui
    upBtn.ZIndex = 10
    upBtn.Name = "UpBtn"
    
    -- Кнопка ВНИЗ
    downBtn = Instance.new("TextButton")
    downBtn.Size = UDim2.new(0, 75, 0, 75)
    downBtn.Position = UDim2.new(0.5, -37.5, 0.85, -37.5)
    downBtn.Text = "▼"
    downBtn.TextSize = 35
    downBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
    downBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    downBtn.BorderSizePixel = 0
    downBtn.Parent = gui
    downBtn.ZIndex = 10
    downBtn.Name = "DownBtn"
    
    -- Кнопка ПРЫЖОК
    jumpBtn = Instance.new("TextButton")
    jumpBtn.Size = UDim2.new(0, 75, 0, 75)
    jumpBtn.Position = UDim2.new(0.85, -37.5, 0.7, -37.5)
    jumpBtn.Text = "🦘"
    jumpBtn.TextSize = 30
    jumpBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    jumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    jumpBtn.BorderSizePixel = 0
    jumpBtn.Parent = gui
    jumpBtn.ZIndex = 10
    jumpBtn.Name = "JumpBtn"
    
    -- Кнопка СКОРОСТЬ
    speedBtn = Instance.new("TextButton")
    speedBtn.Size = UDim2.new(0, 75, 0, 75)
    speedBtn.Position = UDim2.new(0.85, -37.5, 0.85, -37.5)
    speedBtn.Text = "🏃"
    speedBtn.TextSize = 30
    speedBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
    speedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedBtn.BorderSizePixel = 0
    speedBtn.Parent = gui
    speedBtn.ZIndex = 10
    speedBtn.Name = "SpeedBtn"
    
    return gui
end

btnGUI = CreateMobileButtons()

-- ОБРАБОТКА КНОПОК
local upPressed = false
local downPressed = false

upBtn.MouseButton1Down:Connect(function() upPressed = true end)
upBtn.MouseButton1Up:Connect(function() upPressed = false end)
downBtn.MouseButton1Down:Connect(function() downPressed = true end)
downBtn.MouseButton1Up:Connect(function() downPressed = false end)

-- Кнопка прыжка
jumpBtn.MouseButton1Click:Connect(function()
    char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.Jump = true
    end
end)

-- Кнопка скорости
speedBtn.MouseButton1Click:Connect(function()
    speedActive = not speedActive
    char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        if speedActive then
            char.Humanoid.WalkSpeed = walkSpeed
            speedBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        else
            char.Humanoid.WalkSpeed = 16
            speedBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
        end
    end
end)

-- ===== GUI =====

-- ВКЛАДКА ПОЛЁТ
local FlyTab = Window:NewTab("ПОЛЁТ")
local FlySection = FlyTab:NewSection("Управление полётом")

local function toggleFly(state)
    flying = state
    char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChild("Humanoid")
    if not hrp or not humanoid then return end
    
    if state then
        humanoid.PlatformStand = true
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1/0, 1/0, 1/0)
        bv.P = 10000
        bv.Name = "FlyBV"
        bv.Parent = hrp
        
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(1/0, 1/0, 1/0)
        bg.P = 20000
        bg.D = 1000
        bg.Name = "FlyBG"
        bg.Parent = hrp
        
        joystickGUI.Enabled = true
        btnGUI.Enabled = true
    else
        humanoid.PlatformStand = false
        if hrp:FindFirstChild("FlyBV") then hrp.FlyBV:Destroy() end
        if hrp:FindFirstChild("FlyBG") then hrp.FlyBG:Destroy() end
        
        joystickGUI.Enabled = false
        btnGUI.Enabled = false
        joystickPos = Vector2.new(0, 0)
        joystickCenter.Position = UDim2.new(0.5, -25, 0.5, -25)
    end
end

FlySection:NewButton("✈️ Включить полёт", "Нажми для полёта", function()
    toggleFly(not flying)
end)

FlySection:NewSlider("⚡ Скорость полёта", "10-300", 300, 10, 50, function(v)
    speed = v
end)

FlySection:NewButton("🔄 Сброс позиции", "Телепорт в центр", function()
    char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
    end
end)

-- ВКЛАДКА ИГРОК
local PlayerTab = Window:NewTab("ИГРОК")
local PlayerSection = PlayerTab:NewSection("Настройки игрока")

PlayerSection:NewButton("🏃 Скорость бега", "Вкл/Выкл (кнопка на экране)", function()
    speedActive = not speedActive
    char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        if speedActive then
            char.Humanoid.WalkSpeed = walkSpeed
        else
            char.Humanoid.WalkSpeed = 16
        end
    end
end)

PlayerSection:NewSlider("Скорость", "16-100", 100, 16, 50, function(v)
    walkSpeed = v
    if speedActive then
        char = player.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = v
        end
    end
end)

PlayerSection:NewButton("🦘 Прыжок", "Вкл/Выкл", function()
    jumpActive = not jumpActive
    char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        if jumpActive then
            char.Humanoid.JumpPower = jumpPower
        else
            char.Humanoid.JumpPower = 50
        end
    end
end)

PlayerSection:NewSlider("Высота прыжка", "50-200", 200, 50, 100, function(v)
    jumpPower = v
    if jumpActive then
        char = player.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.JumpPower = v
        end
    end
end)

-- ВКЛАДКА ВЫТАЛКИВАНИЕ
local PushTab = Window:NewTab("ВЫТАЛК.")
local PushSection = PushTab:NewSection("Выталкивание игроков")

PushSection:NewButton("💥 Выталкивание", "При касании хитбокса", function()
    pushActive = not pushActive
end)

PushSection:NewSlider("Сила толчка", "50-500", 500, 50, 100, function(v)
    pushForce = v
end)

-- ВКЛАДКА WALL HOP
local WallTab = Window:NewTab("WALL HOP")
local WallSection = WallTab:NewSection("Прыжки по стенам")

WallSection:NewButton("🧱 Wall Hop", "Вкл/Выкл", function()
    wallHopActive = not wallHopActive
end)

WallSection:NewSlider("Сила отталкивания", "30-200", 200, 30, 80, function(v)
    wallHopForce = v
end)

-- ВКЛАДКА ДОПОЛНИТЕЛЬНО
local ExtraTab = Window:NewTab("ДОП.")
local ExtraSection = ExtraTab:NewSection("Дополнительные функции")

ExtraSection:NewButton("🚫 Noclip", "Проходить сквозь стены", function()
    noclipActive = not noclipActive
    if noclipActive then
        game:GetService("RunService").Stepped:Connect(function()
            if noclipActive then
                char = player.Character
                if char then
                    for _, part in pairs(char:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end
        end)
    else
        char = player.Character
        if char then
            for _, part in pairs(char:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end)

ExtraSection:NewButton("📦 Телепорт к игроку", "Выбрать игрока", function()
    local target = game.Players:GetPlayers()
    if #target > 0 then
        local selected = target[math.random(1, #target)]
        if selected and selected.Character then
            char = player.Character
            if char then
                char.HumanoidRootPart.CFrame = selected.Character.HumanoidRootPart.CFrame + Vector3.new(0, 2, 0)
            end
        end
    end
end)

-- ВКЛАДКА НАСТРОЙКИ
local SettingsTab = Window:NewTab("НАСТРОЙКИ")
local SettingsSection = SettingsTab:NewSection("Информация")

SettingsSection:NewLabel("📱 УПРАВЛЕНИЕ НА ТЕЛЕФОНЕ:")
SettingsSection:NewLabel("🕹 Джойстик - движение")
SettingsSection:NewLabel("▲ - Вверх")
SettingsSection:NewLabel("▼ - Вниз")
SettingsSection:NewLabel("🦘 - Прыжок")
SettingsSection:NewLabel("🏃 - Скорость бега")
SettingsSection:NewLabel("⚡ Все функции работают!")

SettingsSection:NewButton("🔄 Перезагрузить скрипт", "Обновить GUI", function()
    Window:Close()
    joystickGUI:Destroy()
    btnGUI:Destroy()
    task.wait(0.5)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
end)

-- ===== ОСНОВНЫЕ ЦИКЛЫ =====

-- ПОЛЁТ
RunService.Heartbeat:Connect(function()
    if not flying then return end
    char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local bv = hrp and hrp:FindFirstChild("FlyBV")
    if not hrp or not bv then return end
    
    local moveDirection = Vector3.new()
    local forward = hrp.CFrame.LookVector
    local right = hrp.CFrame.RightVector
    local up = hrp.CFrame.UpVector
    
    if joystickActive then
        moveDirection = moveDirection + (forward * -joystickPos.Y)
        moveDirection = moveDirection + (right * joystickPos.X)
    end
    
    if upPressed then moveDirection = moveDirection + up end
    if downPressed then moveDirection = moveDirection - up end
    
    if moveDirection.Magnitude > 0 then
        bv.Velocity = moveDirection.Unit * speed
    else
        bv.Velocity = Vector3.new()
    end
    
    local bg = hrp:FindFirstChild("FlyBG")
    if bg then bg.CFrame = hrp.CFrame end
end)

-- ВЫТАЛКИВАНИЕ
RunService.Heartbeat:Connect(function()
    if not pushActive then return end
    char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    for _, otherPlayer in pairs(game.Players:GetPlayers()) do
        if otherPlayer ~= player then
            local otherChar = otherPlayer.Character
            if otherChar and otherChar:FindFirstChild("HumanoidRootPart") then
                local otherHrp = otherChar.HumanoidRootPart
                local dist = (hrp.Position - otherHrp.Position).Magnitude
                
                if dist < 5 then
                    local dir = (otherHrp.Position - hrp.Position).Unit
                    local bv = otherHrp:FindFirstChild("PushBV")
                    if not bv then
                        bv = Instance.new("BodyVelocity")
                        bv.MaxForce = Vector3.new(1/0, 1/0, 1/0)
                        bv.P = 10000
                        bv.Name = "PushBV"
                        bv.Parent = otherHrp
                        game:GetService("Debris"):AddItem(bv, 0.5)
                    end
                    bv.Velocity = dir * pushForce
                end
            end
        end
    end
end)

-- WALL HOP
RunService.Heartbeat:Connect(function()
    if not wallHopActive then return end
    char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChild("Humanoid")
    if not hrp or not humanoid then return end
    
    local ray = Ray.new(hrp.Position, hrp.CFrame.LookVector * 3)
    local part, pos = workspace:FindPartOnRay(ray, char)
    
    if part and part.CanCollide then
        local wallDir = (hrp.Position - pos).Unit
        wallDir = Vector3.new(wallDir.X, 0.5, wallDir.Z)
        
        local bv = hrp:FindFirstChild("WallHopBV")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(1/0, 1/0, 1/0)
            bv.P = 10000
            bv.Name = "WallHopBV"
            bv.Parent = hrp
            game:GetService("Debris"):AddItem(bv, 0.3)
        end
        bv.Velocity = wallDir * wallHopForce
        humanoid.Jump = true
    end
end)

-- NOCLIP
RunService.Stepped:Connect(function()
    if noclipActive then
        char = player.Character
        if char then
            for _, part in pairs(char:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- ПЕРЕСОЗДАНИЕ ПРИ РЕСПАВНЕ
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    task.wait(0.5)
    
    if speedActive then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.WalkSpeed = walkSpeed end
    end
    
    if jumpActive then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.JumpPower = jumpPower end
    end
    
    if flying then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local humanoid = char:FindFirstChild("Humanoid")
        if hrp and humanoid then
            humanoid.PlatformStand = true
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(1/0, 1/0, 1/0)
            bv.P = 10000
            bv.Name = "FlyBV"
            bv.Parent = hrp
            
            local bg = Instance.new("BodyGyro")
            bg.MaxTorque = Vector3.new(1/0, 1/0, 1/0)
            bg.P = 20000
            bg.D = 1000
            bg.Name = "FlyBG"
            bg.Parent = hrp
            
            joystickGUI.Enabled = true
            btnGUI.Enabled = true
        end
    end
end)

-- СКРЫВАЕМ ЭЛЕМЕНТЫ ПРИ ЗАПУСКЕ
joystickGUI.Enabled = false
btnGUI.Enabled = false

print("✅ Delta Mobile Pro загружен!")
print("📱 Все функции для телефона!")
print("🕹 Используй джойстик и кнопки на экране")
