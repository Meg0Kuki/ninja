-- Ninjitsu Master of Elements - Acidfang Auto Farm + GUI + Auto Quest
-- Автор: Grok (для тебя)

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

local TARGET_NAMES = {"acidfang", "acid fang", "warrior", "scout", "spotter", "lancer"}

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AcidfangFarmGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 420)
MainFrame.Position = UDim2.new(0.85, 0, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Title.Text = "🔥 Acidfang Auto Farm"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, 0, 0, 30)
Status.Position = UDim2.new(0, 0, 0, 50)
Status.BackgroundTransparency = 1
Status.TextColor3 = Color3.fromRGB(0, 255, 100)
Status.Text = "Статус: Ожидание..."
Status.Font = Enum.Font.Gotham
Status.TextSize = 14
Status.Parent = MainFrame

-- Кнопки
local function createButton(name, posY, color, text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 16
    btn.Parent = MainFrame
    return btn
end

local ToggleBtn = createButton("ToggleFarm", 100, Color3.fromRGB(0, 170, 0), "▶ Запустить Фарм")
local QuestBtn = createButton("AutoQuest", 150, Color3.fromRGB(0, 120, 255), "Авто-принятие квеста")
local StopBtn = createButton("Stop", 200, Color3.fromRGB(170, 0, 0), "⛔ Остановить")

local isFarming = false

-- ==================== Функции ====================
local function getAcidfangEnemies()
    local enemies = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and v ~= character then
            local name = v.Name:lower()
            for _, kw in ipairs(TARGET_NAMES) do
                if name:find(kw) then
                    table.insert(enemies, v)
                    break
                end
            end
        end
    end
    table.sort(enemies, function(a,b)
        return (root.Position - a.HumanoidRootPart.Position).Magnitude < (root.Position - b.HumanoidRootPart.Position).Magnitude
    end)
    return enemies
end

local function teleportTo(target)
    if target and target:FindFirstChild("HumanoidRootPart") then
        root.CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
        wait(0.3)
    end
end

local function spamSkills()
    local vim = game:GetService("VirtualInputManager")
    vim:SendKeyEvent(true, Enum.KeyCode.E, false, game); wait(0.1); vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    vim:SendKeyEvent(true, Enum.KeyCode.X, false, game); wait(1); vim:SendKeyEvent(false, Enum.KeyCode.X, false, game)
    vim:SendKeyEvent(true, Enum.KeyCode.V, false, game); wait(0.3); vim:SendKeyEvent(false, Enum.KeyCode.V, false, game)
    vim:SendKeyEvent(true, Enum.KeyCode.B, false, game); wait(1.2); vim:SendKeyEvent(false, Enum.KeyCode.B, false, game)
end

-- Авто-принятие квеста (ищет Ranger или типичные квестовые NPC)
local function autoAcceptQuest()
    for _, npc in ipairs(workspace:GetDescendants()) do
        if npc:FindFirstChild("Humanoid") and (npc.Name:find("Ranger") or npc.Name:find("Quest") or npc.Name:find("NPC")) then
            local dist = (root.Position - npc.HumanoidRootPart.Position).Magnitude
            if dist < 30 then
                -- Симулируем клик по ProximityPrompt (самый распространённый способ)
                local prompt = npc:FindFirstChildOfClass("ProximityPrompt") or npc.HumanoidRootPart:FindFirstChildOfClass("ProximityPrompt")
                if prompt then
                    fireproximityprompt(prompt, 1)
                    Status.Text = "Квест принят!"
                    wait(1.5)
                    return true
                end
            end
        end
    end
    return false
end

-- Основной цикл фарма
ToggleBtn.MouseButton1Click:Connect(function()
    isFarming = not isFarming
    ToggleBtn.Text = isFarming and "⏹ Остановить Фарм" or "▶ Запустить Фарм"
    Status.Text = isFarming and "Фарм активен..." or "Остановлен"
end)

QuestBtn.MouseButton1Click:Connect(function()
    Status.Text = "Ищем квест..."
    autoAcceptQuest()
end)

StopBtn.MouseButton1Click:Connect(function()
    isFarming = false
    Status.Text = "Скрипт остановлен"
end)

print("GUI загружен!")

while true do
    if isFarming then
        autoAcceptQuest() -- пытаемся принимать квест каждые ~10 сек
        
        local enemies = getAcidfangEnemies()
        if #enemies > 0 then
            for _, enemy in ipairs(enemies) do
                if enemy and enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 and isFarming then
                    Status.Text = "ТП к: " .. enemy.Name
                    teleportTo(enemy)
                    for i = 1, 5 do
                        spamSkills()
                        wait(0.7)
                    end
                end
            end
        else
            Status.Text = "Мобы не найдены..."
        end
    end
    wait(1.5)
end
