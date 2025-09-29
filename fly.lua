local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local isFlying = false
local speed = 50
local boostMultiplier = 1.5
local velocity = Vector3.new(0,0,0)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SuperFlyGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 210)
frame.Position = UDim2.new(0.5, -180, 0.1, 0)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.AnchorPoint = Vector2.new(0.5,0)
frame.BackgroundTransparency = 0.05
frame.Parent = screenGui

local shadow = Instance.new("ImageLabel")
shadow.Size = UDim2.new(1, 10, 1, 10)
shadow.Position = UDim2.new(0, -5, 0, -5)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://5056007645"
shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
shadow.ImageTransparency = 0.7
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(10, 10, 118, 118)
shadow.Parent = frame

local dragFrame = Instance.new("Frame")
dragFrame.Size = UDim2.new(1,0,0,35)
dragFrame.Position = UDim2.new(0,0,0,0)
dragFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
dragFrame.BorderSizePixel = 0
dragFrame.Parent = frame
dragFrame.Active = true
dragFrame.Selectable = true

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,1,0)
title.BackgroundTransparency = 1
title.Text = "Fly"
title.Font = Enum.Font.GothamBold
title.TextSize = 24
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Parent = dragFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1,-20,0,20)
statusLabel.Position = UDim2.new(0,10,0,45)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: OFF"
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 16
statusLabel.TextColor3 = Color3.fromRGB(200,200,200)
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = frame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1,-20,0,20)
speedLabel.Position = UDim2.new(0,10,0,70)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed: 0"
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 16
speedLabel.TextColor3 = Color3.fromRGB(255,255,255)
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = frame

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.9,0,0,40)
toggleButton.Position = UDim2.new(0.05,0,0,100)
toggleButton.BackgroundColor3 = Color3.fromRGB(0,180,255)
toggleButton.TextColor3 = Color3.fromRGB(255,255,255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 17
toggleButton.Text = "Enable Fly (F)"
toggleButton.Parent = frame
toggleButton.AutoButtonColor = false
toggleButton.BackgroundTransparency = 0.05
toggleButton.BorderSizePixel = 0
local uicorner = Instance.new("UICorner")
uicorner.CornerRadius = UDim.new(0,14)
uicorner.Parent = toggleButton

local sliderFrame = Instance.new("Frame")
sliderFrame.Size = UDim2.new(0.9,0,0,20)
sliderFrame.Position = UDim2.new(0.05,0,0,150)
sliderFrame.BackgroundColor3 = Color3.fromRGB(60,60,60)
sliderFrame.BorderSizePixel = 0
sliderFrame.Parent = frame
local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(0,10)
sliderCorner.Parent = sliderFrame
local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(speed/200,0,1,0)
sliderFill.BackgroundColor3 = Color3.fromRGB(0,180,255)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderFrame
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0,10)
fillCorner.Parent = sliderFill

local dragging = false
local dragInput, dragStart, startPos
dragFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
dragFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

sliderFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local moveConn
        moveConn = UserInputService.InputChanged:Connect(function(moveInput)
            if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
                local relativeX = math.clamp(moveInput.Position.X - sliderFrame.AbsolutePosition.X,0,sliderFrame.AbsoluteSize.X)
                speed = math.floor((relativeX/sliderFrame.AbsoluteSize.X)*200)
                sliderFill:TweenSize(UDim2.new(speed/200,0,1,0), "Out", "Quad", 0.1, true)
            end
        end)
        local endConn
        endConn = UserInputService.InputEnded:Connect(function(endInput)
            if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
                moveConn:Disconnect()
                endConn:Disconnect()
            end
        end)
    end
end)

local function toggleFly()
    isFlying = not isFlying
    if isFlying then
        humanoid.PlatformStand = true
        rootPart.CanCollide = false
        statusLabel.Text = "Status: ON"
        toggleButton.Text = "Disable Fly (F)"
    else
        humanoid.PlatformStand = false
        rootPart.CanCollide = true
        velocity = Vector3.new(0,0,0)
        rootPart.Velocity = Vector3.new(0,0,0)
        statusLabel.Text = "Status: OFF"
        toggleButton.Text = "Enable Fly (F)"
    end
end
toggleButton.MouseButton1Click:Connect(toggleFly)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F then toggleFly() end
end)

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    if isFlying then
        humanoid.PlatformStand = true
        rootPart.CanCollide = false
    else
        humanoid.PlatformStand = false
        rootPart.CanCollide = true
    end
end)

RunService.Heartbeat:Connect(function()
    if not isFlying then return end
    local moveDir = Vector3.new(0,0,0)
    local cam = workspace.CurrentCamera
    local currentSpeed = speed

    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        currentSpeed = speed * boostMultiplier
        sliderFill.BackgroundColor3 = Color3.fromRGB(255,50,50)
    else
        sliderFill.BackgroundColor3 = Color3.fromRGB(0,180,255)
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0,1,0) end

    if moveDir.Magnitude > 0 then
        moveDir = moveDir.Unit
        velocity = moveDir * currentSpeed
    else
        velocity = Vector3.new(0,0,0)
    end

    rootPart.Velocity = velocity
    speedLabel.Text = "Speed: "..math.floor(velocity.Magnitude)
end)
