local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local currentSpeed = 80
local scriptEnabled = true

-- Keep speed applied on respawn
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    local humanoid = newCharacter:WaitForChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = currentSpeed
    end
end)

-- ✅ No throttle — runs every frame for instant correction, guard clause keeps it cheap
local heartbeatConnection = RunService.Heartbeat:Connect(function()
    if scriptEnabled and character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.WalkSpeed ~= currentSpeed then
            humanoid.WalkSpeed = currentSpeed
        end
    end
end)

-- ==================== GUI ====================

local CoreGui = game:GetService("CoreGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedGUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 260, 0, 100)
mainFrame.Position = UDim2.new(0.5, -130, 0, 20)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = false
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 12)

local titleFix = Instance.new("Frame")
titleFix.Size = UDim2.new(1, 0, 0, 12)
titleFix.Position = UDim2.new(0, 0, 1, -12)
titleFix.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
titleFix.BorderSizePixel = 0
titleFix.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ SPEED CONTROL"
titleLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
titleLabel.TextSize = 13
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 25, 0, 25)
closeButton.Position = UDim2.new(1, -30, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.BorderSizePixel = 0
closeButton.Text = "×"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 18
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = titleBar

Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 6)

-- Speed Container
local speedContainer = Instance.new("Frame")
speedContainer.Size = UDim2.new(1, -20, 0, 35)
speedContainer.Position = UDim2.new(0, 10, 0, 45)
speedContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
speedContainer.BorderSizePixel = 0
speedContainer.Parent = mainFrame

Instance.new("UICorner", speedContainer).CornerRadius = UDim.new(0, 8)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 55, 1, 0)
speedLabel.Position = UDim2.new(0, 8, 0, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed:"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedLabel.TextSize = 12
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = speedContainer

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(1, -110, 0, 24)
speedInput.Position = UDim2.new(0, 63, 0, 5)
speedInput.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
speedInput.BorderSizePixel = 0
speedInput.Text = "40"
speedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
speedInput.TextSize = 12
speedInput.Font = Enum.Font.Gotham
speedInput.ClearTextOnFocus = false
speedInput.Parent = speedContainer

Instance.new("UICorner", speedInput).CornerRadius = UDim.new(0, 6)

local speedSetButton = Instance.new("TextButton")
speedSetButton.Size = UDim2.new(0, 38, 0, 24)
speedSetButton.Position = UDim2.new(1, -42, 0, 5)
speedSetButton.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
speedSetButton.BorderSizePixel = 0
speedSetButton.Text = "Set"
speedSetButton.TextColor3 = Color3.fromRGB(255, 255, 255)
speedSetButton.TextSize = 11
speedSetButton.Font = Enum.Font.GothamBold
speedSetButton.Parent = speedContainer

Instance.new("UICorner", speedSetButton).CornerRadius = UDim.new(0, 6)

-- ==================== DRAG ====================

local dragging, dragInput, mousePos, framePos = false, nil, nil, nil

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        mousePos = input.Position
        framePos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - mousePos
        mainFrame.Position = UDim2.new(
            framePos.X.Scale, framePos.X.Offset + delta.X,
            framePos.Y.Scale, framePos.Y.Offset + delta.Y
        )
    end
end)

-- ==================== HANDLERS ====================

local function applySpeed(value)
    local num = tonumber(value)
    if num and num >= 0 then
        currentSpeed = num
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid.WalkSpeed = currentSpeed end
        end
        return true
    end
    return false
end

local function flash(btn, success)
    btn.BackgroundColor3 = success and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    task.wait(0.2)
    btn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
end

speedSetButton.MouseButton1Click:Connect(function()
    task.spawn(flash, speedSetButton, applySpeed(speedInput.Text))
end)

speedInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then applySpeed(speedInput.Text) end
end)

local function doQuit()
    scriptEnabled = false
    heartbeatConnection:Disconnect() -- ✅ Clean disconnect, no lingering loop
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = 16 end
    end
    screenGui:Destroy()
end

closeButton.MouseButton1Click:Connect(doQuit)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not scriptEnabled or gameProcessed then return end
    if UserInputService:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.P then doQuit() end
end)