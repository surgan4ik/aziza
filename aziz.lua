-- [[ RIVALS BURGER V11 - NO LIMITS ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

_G.Settings = {
    Aimbot = true,
    Trigger = true,
    Chams = true,
    Hitboxes = true,
    HitboxSize = 8, -- Огромные головы для прострела
    TeamCheck = true
}

-- [ 1. ЧАМСЫ (ВИДИМОСТЬ СКВОЗЬ СТЕНЫ) ]
local function ApplyChams(plr)
    local function add()
        if plr.Character then
            local highlight = plr.Character:FindFirstChild("Highlight") or Instance.new("Highlight", plr.Character)
            highlight.FillColor = Color3.fromRGB(255, 0, 0) -- Красный
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.FillTransparency = 0.4
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- ВИДНО СКВОЗЬ ВСЁ
            highlight.Enabled = _G.Settings.Chams
        end
    end
    plr.CharacterAdded:Connect(add)
    add()
end

-- [ 2. ГЛАВНЫЙ ЦИКЛ (СТРЕЛЬБА БЕЗ ПРОВЕРКИ СТЕН) ]
RunService.RenderStepped:Connect(function()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            -- Team Check
            if _G.Settings.TeamCheck and plr.Team == LocalPlayer.Team then 
                if plr.Character:FindFirstChild("Highlight") then plr.Character.Highlight.Enabled = false end
                continue 
            end

            -- Хитбоксы
            local head = plr.Character:FindFirstChild("Head")
            if head then
                head.Size = _G.Settings.Hitboxes and Vector3.new(_G.Settings.HitboxSize, _G.Settings.HitboxSize, _G.Settings.HitboxSize) or Vector3.new(1.2, 1.2, 1.2)
                head.Transparency = _G.Settings.Hitboxes and 0.6 or 0
                head.CanCollide = false
            end
            
            -- Включаем чамсы
            if plr.Character:FindFirstChild("Highlight") then
                plr.Character.Highlight.Enabled = _G.Settings.Chams
            end
        end
    end

    -- ТРИГГЕР (СТРЕЛЯЕТ СРАЗУ, КАК ВИДИТ ХИТБОКС СКВОЗЬ ТЕКСТУРУ)
    if _G.Settings.Trigger and Mouse.Target then
        local model = Mouse.Target.Parent
        if model:FindFirstChild("Humanoid") and model.Name ~= LocalPlayer.Name then
            -- Проверка на команду
            local targetPlr = Players:GetPlayerFromCharacter(model)
            if targetPlr and _G.Settings.TeamCheck and targetPlr.Team == LocalPlayer.Team then return end
            
            -- МГНОВЕННЫЙ ВЫСТРЕЛ
            if mouse1click then mouse1click() elseif tap then tap() end
        end
    end
end)

-- [ ИНИЦИАЛИЗАЦИЯ ]
for _, plr in pairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then ApplyChams(plr) end
end
Players.PlayerAdded:Connect(ApplyChams)

-- КНОПКА МЕНЮ
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
local Btn = Instance.new("TextButton", ScreenGui)
Btn.Size = UDim2.new(0, 60, 0, 60)
Btn.Position = UDim2.new(0, 10, 0.4, 0)
Btn.Text = "BURGER"
Btn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
Instance.new("UICorner", Btn)

Btn.MouseButton1Click:Connect(function()
    _G.Settings.Trigger = not _G.Settings.Trigger
    _G.Settings.Chams = _G.Settings.Trigger
    _G.Settings.Hitboxes = _G.Settings.Trigger
    Btn.BackgroundColor3 = _G.Settings.Trigger and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
end)

