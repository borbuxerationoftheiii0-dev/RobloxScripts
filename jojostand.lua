-- LocalScript
-- Place in StarterPlayer > StarterPlayerScripts
-- Studio test prototype

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "StandFollowerUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local ownerName = ""
local following = false
local minimized = false
local followConnection

local function getCharacter(plr)
    return plr and plr.Character
end

local function getRoot(plr)
    local char = getCharacter(plr)
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getOwner()
    local wanted = ownerName:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Name:lower() == wanted then
            return plr
        end
    end
end

local function myRoot()
    return getRoot(player)
end

local function teleportTo(cf)
    local root = myRoot()
    if root then
        root.CFrame = cf
    end
end

local function stopFollowing()
    following = false
    if followConnection then
        followConnection:Disconnect()
        followConnection = nil
    end
end

local function startFollowing()
    local owner = getOwner()
    if not owner or not getRoot(owner) then
        status.Text = "Owner not found"
        return
    end

    stopFollowing()
    following = true
    status.Text = "Following " .. owner.Name

    followConnection = RunService.RenderStepped:Connect(function()
        if not following then return end

        local ownerRoot = getRoot(getOwner())
        if not ownerRoot or not myRoot() then return end

        local offset = ownerRoot.CFrame.RightVector * 3
            - ownerRoot.CFrame.LookVector * 3
            + Vector3.new(0, 1.5, 0)

        teleportTo(CFrame.new(ownerRoot.Position + offset, ownerRoot.Position))
    end)
end

local function chaseNearest()
    local owner = getOwner()
    local ownerRoot = getRoot(owner)

    if not ownerRoot then
        status.Text = "Choose a valid owner first"
        return
    end

    local closestRoot
    local closestDistance = math.huge

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other ~= owner then
            local root = getRoot(other)
            local humanoid = getCharacter(other)
                and getCharacter(other):FindFirstChildOfClass("Humanoid")

            if root and humanoid and humanoid.Health > 0 then
                local distance = (root.Position - ownerRoot.Position).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestRoot = root
                end
            end
        end
    end

    if closestRoot then
        stopFollowing()
        local behind = closestRoot.Position
            - closestRoot.CFrame.LookVector * 3
            + Vector3.new(0, 1.5, 0)

        teleportTo(CFrame.new(behind, closestRoot.Position))
        status.Text = "Chased nearest opponent"
    else
        status.Text = "No opponent found"
    end
end

local function returnToOwner()
    local owner = getOwner()
    local root = getRoot(owner)

    if not root then
        status.Text = "Owner not found"
        return
    end

    stopFollowing()

    local position = root.Position
        + root.CFrame.RightVector * 3
        - root.CFrame.LookVector * 3
        + Vector3.new(0, 1.5, 0)

    teleportTo(CFrame.new(position, root.Position))
    status.Text = "Returned to owner"
end

-- Main panel
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(245, 270)
panel.Position = UDim2.new(0, 20, 0.35, 0)
panel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local function makeButton(parent, text, y, callback, height)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, height or 35)
    button.Position = UDim2.new(0, 10, 0, y)
    button.BackgroundColor3 = Color3.fromRGB(55, 65, 95)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 7)
    c.Parent = button

    button.Activated:Connect(callback)
    return button
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 35)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "STAND CONTROL"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = panel

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 28)
minimize.Position = UDim2.new(1, -36, 0, 7)
minimize.Text = "-"
minimize.TextScaled = true
minimize.Parent = panel

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(1, -20, 0, 35)
nameBox.Position = UDim2.fromOffset(10, 45)
nameBox.PlaceholderText = "Owner username"
nameBox.Text = ""
nameBox.ClearTextOnFocus = false
nameBox.TextScaled = true
nameBox.Parent = panel

nameBox.FocusLost:Connect(function()
    ownerName = nameBox.Text
end)

status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 25)
status.Position = UDim2.fromOffset(10, 85)
status.BackgroundTransparency = 1
status.Text = "Choose an owner"
status.TextColor3 = Color3.fromRGB(220, 220, 220)
status.TextScaled = true
status.Parent = panel

makeButton(panel, "START FOLLOW", 115, startFollowing)
makeButton(panel, "CHASE NEAREST", 155, chaseNearest)
makeButton(panel, "RETURN TO OWNER", 195, returnToOwner)
makeButton(panel, "STOP", 235, function()
    stopFollowing()
    status.Text = "Stopped"
end)

local restore = Instance.new("TextButton")
restore.Size = UDim2.fromOffset(115, 38)
restore.Position = UDim2.new(0, 20, 0.35, 0)
restore.Text = "STAND MENU"
restore.TextScaled = true
restore.BackgroundColor3 = Color3.fromRGB(35, 45, 75)
restore.TextColor3 = Color3.new(1, 1, 1)
restore.Visible = false
restore.Parent = gui

minimize.Activated:Connect(function()
    panel.Visible = false
    restore.Visible = true
end)

restore.Activated:Connect(function()
    panel.Visible = true
    restore.Visible = false
end)

-- Drag panel on touch or mouse
local function makeDraggable(frame, handle)
    local dragging = false
    local dragStart, startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(panel, title)
makeDraggable(restore, restore)

gui.Destroying:Connect(stopFollowing)
