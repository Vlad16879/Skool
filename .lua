--[[
    Map Destroyer v1.0
    Для своих VIP-серверов и игр
    Delta Executor (Android)
--]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- GUI
local gui = Instance.new("ScreenGui", player:FindFirstChild("PlayerGui") or game:GetService("CoreGui"))
gui.Name = "MapDestroyer"

-- Кнопка меню
local mainBtn = Instance.new("TextButton")
mainBtn.Size = UDim2.new(0, 55, 0, 55)
mainBtn.Position = UDim2.new(0.5, -27, 0.8, 0)
mainBtn.Text = "💣"
mainBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
mainBtn.TextColor3 = Color3.new(1, 1, 1)
mainBtn.Font = Enum.Font.SourceSansBold
mainBtn.TextSize = 24
mainBtn.BorderSizePixel = 0
mainBtn.ZIndex = 100
mainBtn.Parent = gui
Instance.new("UICorner", mainBtn).CornerRadius = UDim.new(0, 27)

-- Меню
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 200, 0, 220)
menu.Position = UDim2.new(0.5, -100, 0.5, -110)
menu.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
menu.BorderSizePixel = 0
menu.Visible = false
menu.ZIndex = 99
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
title.Text = "💣 Map Destroyer"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 14
title.BorderSizePixel = 0
title.ZIndex = 99
title.Parent = menu
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 12)

-- Кнопки меню
local function addButton(text, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 36)
    btn.Position = UDim2.new(0, 8, 0, yPos)
    btn.Text = text
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    btn.ZIndex = 99
    btn.Parent = menu
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(callback)
    btn.Activated:Connect(callback)
    return btn
end

-- Режимы
local deleteMode = false
local explosionRadius = 20
local digDepth = 5

-- Удаление объекта по клику
addButton("🧹 Удалить объект (тап)", 36, function()
    deleteMode = not deleteMode
    if deleteMode then
        -- Ждём клик по объекту
        local con = UIS.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                local ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
                local part = Workspace:FindPartOnRay(ray, player.Character, false, true)
                if part and part:IsA("BasePart") and not part:IsDescendantOf(player.Character) then
                    part:Destroy()
                end
            end
        end)
        -- Через 10 секунд автовыключение, чтобы не мешало
        task.delay(10, function()
            deleteMode = false
            con:Disconnect()
        end)
    end
end)

-- Взрыв вокруг игрока
addButton("💥 Взрыв (радиус 20)", 76, function()
    local char = player.Character
    if not char or not char.PrimaryPart then return end
    local pos = char.PrimaryPart.Position
    for _, part in ipairs(Workspace:GetDescendants()) do
        if part:IsA("BasePart") and part ~= char.PrimaryPart then
            if (part.Position - pos).Magnitude <= explosionRadius then
                part:Destroy()
            end
        end
    end
    -- Эффект (по желанию)
    local explosion = Instance.new("Explosion")
    explosion.Position = pos
    explosion.BlastRadius = explosionRadius
    explosion.Parent = Workspace
end)

-- Копать terrain
addButton("🕳️ Копать под собой", 116, function()
    local char = player.Character
    if not char or not char.PrimaryPart then return end
    local pos = char.PrimaryPart.Position
    local region = Region3.new(pos - Vector3.new(5, digDepth, 5), pos + Vector3.new(5, 0, 5))
    Workspace:FillRegion(region, Enum.Material.Air)
end)

-- Спавн стены
addButton("🧱 Спавн стены", 156, function()
    local char = player.Character
    if not char or not char.PrimaryPart then return end
    local cf = char.PrimaryPart.CFrame * CFrame.new(0, 0, -10)
    local wall = Instance.new("Part")
    wall.Size = Vector3.new(10, 5, 1)
    wall.CFrame = cf
    wall.Anchored = true
    wall.Parent = Workspace
end)

-- Огненный шар
addButton("🔥 Огненный шар", 196, function()
    local char = player.Character
    if not char or not char.PrimaryPart then return end
    local ball = Instance.new("Part")
    ball.Shape = Enum.PartType.Ball
    ball.Size = Vector3.new(2, 2, 2)
    ball.Position = char.PrimaryPart.Position + Vector3.new(0, 2, 0)
    ball.Anchored = true
    ball.CanCollide = false
    ball.Material = Enum.Material.Neon
    ball.Color = Color3.fromRGB(255, 100, 0)
    ball.Parent = Workspace

    -- Движение вперёд
    local direction = char.PrimaryPart.CFrame.LookVector * 50
    for i = 1, 30 do
        ball.Position += direction * 0.1
        -- Удаляем объекты на пути
        for _, part in ipairs(Workspace:GetDescendants()) do
            if part:IsA("BasePart") and part ~= ball and (part.Position - ball.Position).Magnitude < 3 then
                part:Destroy()
            end
        end
        task.wait(0.05)
    end
    ball:Destroy()
end)

-- Перемещение кнопки
local dragObj, dragStart, objStart, pressTime = nil, nil, nil, 0
local isDrag = false

mainBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        pressTime, isDrag = tick(), false
        dragObj, dragStart, objStart = mainBtn, i.Position or UIS:GetMouseLocation(), mainBtn.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if dragObj and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local pos = i.Position or UIS:GetMouseLocation()
        local d = pos - dragStart
        if d.Magnitude > 8 then isDrag = true end
        if isDrag then
            dragObj.Position = UDim2.new(objStart.X.Scale, objStart.X.Offset + d.X, objStart.Y.Scale, objStart.Y.Offset + d.Y)
        end
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        if not isDrag and tick() - pressTime < 0.35 then
            menu.Visible = not menu.Visible
        end
        dragObj, isDrag = nil, false
    end
end)

print("💣 Map Destroyer готов! Используй только на своих серверах.")
