-- Сервисы
local Players = game:GetService("Players")
local RunService = game:GetService("RenderStepped")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Состояния
local ESP_Enabled = false
local Fly_Enabled = false
local WalkSpeed = 16
local JumpPower = 50

--------------------------------------------------------------------------------
-- ГРАФИЧЕСКИЙ ИНТЕРФЕЙС (GUI)
--------------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 200, 0, 260)
Frame.Position = UDim2.new(0.5, -100, 0.5, -130)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Frame.Active = true
Frame.Draggable = true

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "MM2 Pro Menu"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.Bold
Title.TextSize = 18

-- Функция создания кнопок
local function createButton(name, pos, onClick)
    local btn = Instance.new("TextButton", Frame)
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 100, 100)
    btn.MouseButton1Click:Connect(function()
        local newState = onClick()
        btn.Text = name .. (newState and ": ON" or ": OFF")
        btn.TextColor3 = newState and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    end)
end

-- Функция создания полей ввода (для скорости и прыжка)
local function createInput(placeholder, pos, callback)
    local box = Instance.new("TextBox", Frame)
    box.Size = UDim2.new(0.9, 0, 0, 30)
    box.Position = pos
    box.PlaceholderText = placeholder
    box.Text = ""
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then callback(tonumber(box.Text)) end
    end)
end

-- Управление
createButton("ESP", UDim2.new(0.05, 0, 0.15, 0), function()
    ESP_Enabled = not ESP_Enabled
    return ESP_Enabled
end)

createButton("Fly", UDim2.new(0.05, 0, 0.3, 0), function()
    Fly_Enabled = not Fly_Enabled
    return Fly_Enabled
end)

createInput("Speed (Enter to set)", UDim2.new(0.05, 0, 0.45, 0), function(val)
    if val then WalkSpeed = val; if LocalPlayer.Character then LocalPlayer.Character.Humanoid.WalkSpeed = val end end
end)

createInput("Jump (Enter to set)", UDim2.new(0.05, 0, 0.6, 0), function(val)
    if val then JumpPower = val; if LocalPlayer.Character then LocalPlayer.Character.Humanoid.JumpPower = val end end
end)

--------------------------------------------------------------------------------
-- ОСНОВНОЙ ЦИКЛ
--------------------------------------------------------------------------------
game:GetService("RunService").RenderStepped:Connect(function()
    -- Полет
    if Fly_Enabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += Camera.CFrame.RightVector end
        hrp.Velocity = moveDir * 50
    end
    
    -- ESP
    if ESP_Enabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hl = p.Character:FindFirstChild("MM2_ESP") or Instance.new("Highlight", p.Character)
                hl.Name = "MM2_ESP"
                hl.Adornee = p.Character
                hl.FillColor = (p.Character:FindFirstChild("Knife") or p.Backpack:FindFirstChild("Knife")) and Color3.new(1, 0, 0) or Color3.new(0, 1, 0)
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("MM2_ESP") then p.Character.MM2_ESP:Destroy() end
        end
    end
end)
