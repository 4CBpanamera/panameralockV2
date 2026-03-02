-- Aimbot with Player Selector by ymolishenni
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- === НАСТРОЙКИ ===
local AIMBOT_KEY = Enum.KeyCode.Q
local CLOSE_GUI_KEY = Enum.KeyCode.N

local config = {
    aimbotEnabled = false,
    aimSmoothness = 0.1,
    fovRadius = 120,  -- Теперь 120 по умолчанию
    wallCheckAimbot = true,
    teamCheck = true
}

-- === ПЕРЕМЕННЫЕ ДЛЯ ВЫБОРА ЦЕЛИ ===
local selectedTarget = nil  -- Выбранный конкретный игрок (nil = все игроки)
local playerListGui = nil   -- Для хранения GUI списка игроков
local isPlayerListOpen = false

-- === СОЗДАНИЕ ГЛАВНОГО МЕНЮ ===
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false
screenGui.Enabled = true

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 350)  -- Немного шире для списка
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
frame.Parent = screenGui

-- Заголовок
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -10, 0, 25)
titleLabel.Position = UDim2.new(0, 5, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Text = "Aimbot by ymolishenni"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.Parent = frame

-- Кнопка сворачивания
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0, 30, 0, 20)
minimizeButton.Position = UDim2.new(1, -35, 0, 5)
minimizeButton.Text = "_"
minimizeButton.TextColor3 = Color3.fromRGB(255,255,255)
minimizeButton.BackgroundColor3 = Color3.fromRGB(70,70,70)
minimizeButton.Parent = frame

local minimized = false
minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, child in pairs(frame:GetChildren()) do
        if child ~= minimizeButton and child ~= titleLabel then
            child.Visible = not minimized
        end
    end
    frame.Size = minimized and UDim2.new(0, 280, 0, 30) or UDim2.new(0, 280, 0, 350)
    titleLabel.Visible = not minimized
end)

-- Функция создания кнопок
local function createButton(name, positionY)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 30)
    button.Position = UDim2.new(0, 5, 0, positionY)
    button.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Text = name
    button.Parent = frame
    return button
end

-- Кнопки меню
local aimbotButton = createButton("Aimbot: OFF (Q)", 35)
local teamCheckButton = createButton("Team Check: ON", 70)
local playersButton = createButton("👥 Players List", 105)
local closeButton = createButton("Close GUI (N)", 140)

-- Информация о текущей цели
local targetInfoLabel = Instance.new("TextLabel")
targetInfoLabel.Size = UDim2.new(1, -10, 0, 25)
targetInfoLabel.Position = UDim2.new(0, 5, 0, 175)
targetInfoLabel.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
targetInfoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
targetInfoLabel.Text = "🎯 Aiming at: All players"
targetInfoLabel.Font = Enum.Font.Gotham
targetInfoLabel.TextSize = 12
targetInfoLabel.Parent = frame

-- === ФУНКЦИИ ДЛЯ РАБОТЫ СО СПИСКОМ ИГРОКОВ ===
local function updateTargetInfo()
    if selectedTarget then
        local displayName = selectedTarget.DisplayName or selectedTarget.Name
        targetInfoLabel.Text = "🎯 Aiming at: " .. displayName
        targetInfoLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        targetInfoLabel.Text = "🎯 Aiming at: All players"
        targetInfoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end

-- Функция создания окна со списком игроков
local function createPlayerList()
    if playerListGui then
        playerListGui:Destroy()
    end
playerListGui = Instance.new("ScreenGui")
    playerListGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    playerListGui.ResetOnSpawn = false
    playerListGui.Enabled = true
    
    local listFrame = Instance.new("Frame")
    listFrame.Size = UDim2.new(0, 200, 0, 300)
    listFrame.Position = UDim2.new(0, 320, 0, 20)
    listFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    listFrame.BorderSizePixel = 2
    listFrame.BorderColor3 = Color3.fromRGB(100, 100, 100)
    listFrame.Parent = playerListGui
    
    -- Заголовок списка
    local listTitle = Instance.new("TextLabel")
    listTitle.Size = UDim2.new(1, 0, 0, 30)
    listTitle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    listTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    listTitle.Text = "Players List"
    listTitle.Font = Enum.Font.GothamBold
    listTitle.TextSize = 14
    listTitle.Parent = listFrame
    
    -- Кнопка закрытия списка
    local closeListBtn = Instance.new("TextButton")
    closeListBtn.Size = UDim2.new(0, 25, 0, 25)
    closeListBtn.Position = UDim2.new(1, -30, 0, 2)
    closeListBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeListBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeListBtn.Text = "X"
    closeListBtn.Font = Enum.Font.GothamBold
    closeListBtn.TextSize = 14
    closeListBtn.Parent = listFrame
    closeListBtn.MouseButton1Click:Connect(function()
        if playerListGui then
            playerListGui.Enabled = false
            isPlayerListOpen = false
        end
    end)
    
    -- ScrollingFrame для списка игроков
    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Size = UDim2.new(1, -10, 1, -70)
    scrollingFrame.Position = UDim2.new(0, 5, 0, 35)
    scrollingFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    scrollingFrame.ScrollBarThickness = 8
    scrollingFrame.Parent = listFrame
    
    -- UIListLayout для автоматического расположения
    local listLayout = Instance.new("UIListLayout")
    listLayout.Parent = scrollingFrame
    listLayout.SortOrder = Enum.SortOrder.Name
    listLayout.Padding = UDim.new(0, 2)
    
    -- Функция обновления списка игроков
    local function refreshPlayerList()
        -- Очищаем старые кнопки
        for _, child in pairs(scrollingFrame:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
        
        -- Добавляем кнопку "All Players"
        local allPlayersBtn = Instance.new("TextButton")
        allPlayersBtn.Size = UDim2.new(1, -5, 0, 25)
        allPlayersBtn.BackgroundColor3 = selectedTarget == nil and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(55, 55, 55)
        allPlayersBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        allPlayersBtn.Text = "🌍 All Players"
        allPlayersBtn.Font = Enum.Font.Gotham
        allPlayersBtn.TextSize = 12
        allPlayersBtn.Parent = scrollingFrame
        allPlayersBtn.MouseButton1Click:Connect(function()
            selectedTarget = nil
            updateTargetInfo()
            refreshPlayerList()
        end)
        
        -- Добавляем всех игроков
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local displayName = player.DisplayName or player.Name
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, -5, 0, 25)
                btn.BackgroundColor3 = player == selectedTarget and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(55, 55, 55)
                btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                btn.Text = displayName
                btn.Font = Enum.Font.Gotham
                btn.TextSize = 12
                btn.Parent = scrollingFrame
                
                btn.MouseButton1Click:Connect(function()
                    selectedTarget = player
                    updateTargetInfo()
                    refreshPlayerList()
                end)
            end
  end
        
        -- Обновляем размер ScrollingFrame
        scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
    end
    
    -- Обновляем список при открытии
    refreshPlayerList()
    
    -- Автообновление при добавлении/удалении игроков
    Players.PlayerAdded:Connect(function()
        task.wait(0.5)
        refreshPlayerList()
    end)
    
    Players.PlayerRemoving:Connect(function()
        task.wait(0.5)
        refreshPlayerList()
        -- Если удалили выбранного игрока, сбрасываем выбор
        if selectedTarget and not Players:FindFirstChild(selectedTarget.Name) then
            selectedTarget = nil
            updateTargetInfo()
        end
    end)
    
    isPlayerListOpen = true
end

-- === ОБРАБОТЧИКИ КНОПОК ===
aimbotButton.MouseButton1Click:Connect(function()
    config.aimbotEnabled = not config.aimbotEnabled
    aimbotButton.Text = config.aimbotEnabled and "Aimbot: ON (Q)" or "Aimbot: OFF (Q)"
    fovCircle.Color = config.aimbotEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
end)

teamCheckButton.MouseButton1Click:Connect(function()
    config.teamCheck = not config.teamCheck
    teamCheckButton.Text = config.teamCheck and "Team Check: ON" or "Team Check: OFF"
end)

playersButton.MouseButton1Click:Connect(function()
    if isPlayerListOpen then
        if playerListGui then
            playerListGui.Enabled = not playerListGui.Enabled
            isPlayerListOpen = playerListGui.Enabled
        else
            createPlayerList()
        end
    else
        createPlayerList()
    end
end)

closeButton.MouseButton1Click:Connect(function()
    screenGui.Enabled = false
    if playerListGui then
        playerListGui.Enabled = false
        isPlayerListOpen = false
    end
end)

-- === СЛАЙДЕР FOV ===
local sliderLabel = Instance.new("TextLabel")
sliderLabel.Size = UDim2.new(1, -10, 0, 20)
sliderLabel.Position = UDim2.new(0, 5, 0, 205)
sliderLabel.BackgroundTransparency = 1
sliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderLabel.Text = "FOV: "..config.fovRadius
sliderLabel.Parent = frame

local slider = Instance.new("Frame")
slider.Size = UDim2.new(1, -10, 0, 20)
slider.Position = UDim2.new(0, 5, 0, 225)
slider.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
slider.Parent = frame

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 10, 1, 0)
knob.Position = UDim2.new(config.fovRadius/500, 0, 0, 0)
knob.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
knob.Parent = slider

local dragging = false
local function updateFOV(inputPositionX)
    local mouseX = math.clamp(inputPositionX - slider.AbsolutePosition.X, 0, slider.AbsoluteSize.X)
    config.fovRadius = math.floor((mouseX / slider.AbsoluteSize.X) * 500)
    sliderLabel.Text = "FOV: "..config.fovRadius
    knob.Position = UDim2.new(mouseX / slider.AbsoluteSize.X, 0, 0, 0)
end

local function connectSliderInput(inputType)
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == inputType then
            dragging = true
            updateFOV(input.Position.X)
        end
    end)
    slider.InputEnded:Connect(function(input)
        if input.UserInputType == inputType then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == inputType then
            updateFOV(input.Position.X)
        end
    end)
end

connectSliderInput(Enum.UserInputType.MouseButton1)
connectSliderInput(Enum.UserInputType.Touch)

-- === СЛАЙДЕР СКОРОСТИ ===
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -10, 0, 20)
speedLabel.Position = UDim2.new(0, 5, 0, 250)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.Text = "Aimbot Speed: "..config.aimSmoothness
speedLabel.Parent = frame

local speedSlider = Instance.new("Frame")
speedSlider.Size = UDim2.new(1, -10, 0, 20)
speedSlider.Position = UDim2.new(0,
5, 0, 270)
speedSlider.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
speedSlider.Parent = frame

local speedKnob = Instance.new("Frame")
speedKnob.Size = UDim2.new(0, 10, 1, 0)
speedKnob.Position = UDim2.new(config.aimSmoothness, 0, 0, 0)
speedKnob.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
speedKnob.Parent = speedSlider

local speedDragging = false
local function updateSpeed(inputPositionX)
    local mouseX = math.clamp(inputPositionX - speedSlider.AbsolutePosition.X, 0, speedSlider.AbsoluteSize.X)
    config.aimSmoothness = math.clamp(mouseX / speedSlider.AbsoluteSize.X, 0.01, 1)
    speedLabel.Text = "Aimbot Speed: "..string.format("%.2f", config.aimSmoothness)
    speedKnob.Position = UDim2.new(mouseX / speedSlider.AbsoluteSize.X, 0, 0, 0)
end

speedSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        speedDragging = true
        updateSpeed(input.Position.X)
    end
end)
speedSlider.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        speedDragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if speedDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSpeed(input.Position.X)
    end
end)

-- === ПОДПИСЬ ===
local creditText = Instance.new("TextLabel")
creditText.Size = UDim2.new(1, 0, 0, 20)
creditText.Position = UDim2.new(0, 0, 1, -20)
creditText.BackgroundTransparency = 1
creditText.Text = "ymolishenni"
creditText.TextColor3 = Color3.new(1, 1, 1)
creditText.TextScaled = true
creditText.Parent = frame

-- === FOV КРУГ ===
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = true
fovCircle.Transparency = 0.5
fovCircle.Color = Color3.fromRGB(255, 0, 0)
fovCircle.Thickness = 2
fovCircle.Radius = config.fovRadius
fovCircle.Filled = false

-- === ФУНКЦИИ ЛОГИКИ ===
local function getNearestPlayer()
    local closestPlayer = nil
    local closestMagnitude = math.huge
    
    -- Если выбран конкретный игрок, проверяем только его
    if selectedTarget then
        if selectedTarget.Character and selectedTarget.Character:FindFirstChild("Head") then
            if not config.teamCheck or (LocalPlayer.Team ~= selectedTarget.Team) then
                local headPos, onScreen = Camera:WorldToViewportPoint(selectedTarget.Character.Head.Position)
                if onScreen then
                    local mousePos = Camera.ViewportSize / 2
                    local magnitude = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                    if magnitude < config.fovRadius then
                        return selectedTarget
                    end
                end
            end
        end
        return nil
    end
    
    -- Если нет выбранного, ищем ближайшего
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if not config.teamCheck or (LocalPlayer.Team ~= player.Team) then
                local headPos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
                if onScreen then
                    local mousePos = Camera.ViewportSize / 2
                    local magnitude = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                    if magnitude < closestMagnitude and magnitude < config.fovRadius then
                        closestMagnitude = magnitude
                        closestPlayer = player
                    end
                end
            end
        end
    end
    return closestPlayer
end

local function canHit(target)
    local origin = Camera.CFrame.Position
    local direction = target.Character.Head.Position - origin
    local rayParams = RaycastParams.new()
    rayParams.FilterType
= Enum.RaycastFilterType.Blacklist
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    local rayResult = workspace:Raycast(origin, direction, rayParams)
    return rayResult and rayResult.Instance and rayResult.Instance:IsDescendantOf(target.Character)
end

-- === БИНДЫ КЛАВИШ ===
local function onInputBegan(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == AIMBOT_KEY then
        config.aimbotEnabled = not config.aimbotEnabled
        aimbotButton.Text = config.aimbotEnabled and "Aimbot: ON (Q)" or "Aimbot: OFF (Q)"
        fovCircle.Color = config.aimbotEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    end
    
    if input.KeyCode == CLOSE_GUI_KEY then
        screenGui.Enabled = not screenGui.Enabled
        fovCircle.Visible = screenGui.Enabled
        if not screenGui.Enabled and playerListGui then
            playerListGui.Enabled = false
            isPlayerListOpen = false
        end
    end
end

UserInputService.InputBegan:Connect(onInputBegan)

-- === ГЛАВНЫЙ ЦИКЛ ===
RunService.RenderStepped:Connect(function()
    local target = getNearestPlayer()
    
    if fovCircle.Visible then
        local viewportSize = Camera.ViewportSize
        fovCircle.Position = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
        fovCircle.Radius = config.fovRadius
    end

    if config.aimbotEnabled and target and target.Character and target.Character:FindFirstChild("Head") then
        if canHit(target) then
            local headPos = target.Character.Head.Position
            local camCFrame = Camera.CFrame
            local direction = (headPos - camCFrame.Position).Unit
            Camera.CFrame = camCFrame:Lerp(CFrame.new(camCFrame.Position, camCFrame.Position + direction), config.aimSmoothness)
        end
    end
end)

print("✅ Aimbot with Player Selector loaded!")
print("🎯 Q - toggle aimbot")
print("📱 N - toggle menu (and FOV circle)")
print("👥 Click 'Players List' to select target")
print("👤 panamera")
