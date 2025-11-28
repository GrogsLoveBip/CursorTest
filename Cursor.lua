local IAPortable = Instance.new("ScreenGui")
local Cursor = Instance.new("ImageLabel")
local Hitmarker = Instance.new("ImageLabel")

IAPortable.Name = "IA Portable"
IAPortable.Parent = game:GetService("CoreGui")
IAPortable.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

Cursor.Name = "Cursor"
Cursor.Parent = IAPortable
Cursor.AnchorPoint = Vector2.new(0.5,0.5)
Cursor.BackgroundTransparency = 1
Cursor.Size = UDim2.new(0,256,0,256)
Cursor.Image = "rbxassetid://3355815697"
Cursor.ScaleType = Enum.ScaleType.Fit

Hitmarker.Name = "Hitmarker"
Hitmarker.AnchorPoint = Vector2.new(0.5,0.5)
Hitmarker.BackgroundTransparency = 1
Hitmarker.Position = UDim2.new(0.5,0,0.5,0)
Hitmarker.Size = UDim2.new(0,45,0,45)
Hitmarker.Image = "rbxassetid://890801299"

local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local clickHeld = false
local lastHitTime = 0
local hitCooldown = 0.1

local function createSoundEffect(id, volume)
    coroutine.wrap(function()
        local s = Instance.new("Sound")
        s.SoundId = id
        s.Volume = volume or 1
        SoundService:PlayLocalSound(s)
        s.Ended:Wait()
        s:Destroy()
    end)()
end

local function getBulletHit()
    local origin = Camera.CFrame.Position
    local direction = (Mouse.Hit.Position - origin).Unit * 5000
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    params.FilterType = Enum.RaycastFilterType.Blacklist
    return workspace:Raycast(origin, direction, params)
end

UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        clickHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        clickHeld = false
    end
end)

RunService.RenderStepped:Connect(function()
    UserInputService.MouseIconEnabled = false
    Cursor.Position = UDim2.new(0,Mouse.X,0,Mouse.Y)

    local t = Mouse.Target
    if t then
        local c = t.Parent
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then
            local plr = Players:GetPlayerFromCharacter(c)
            if plr then
                Cursor.ImageColor3 = plr.TeamColor == LocalPlayer.TeamColor and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
            end
        else
            Cursor.ImageColor3 = Color3.fromRGB(255,255,255)
        end
    else
        Cursor.ImageColor3 = Color3.fromRGB(255,255,255)
    end

    if clickHeld then
        local result = getBulletHit()
        if result and tick() - lastHitTime >= hitCooldown then
            local model = result.Instance.Parent
            local h = model:FindFirstChildOfClass("Humanoid")
            if h then
                local plr = Players:GetPlayerFromCharacter(model)
                if plr and plr.TeamColor ~= LocalPlayer.TeamColor then
                    lastHitTime = tick()
                    createSoundEffect("rbxassetid://1347140027",1)
                    local clone = Hitmarker:Clone()
                    clone.Position = UDim2.new(0,Mouse.X,0,Mouse.Y)
                    clone.Parent = IAPortable
                    clone.Rotation = math.random(0,90)
                    game:GetService("Debris"):AddItem(clone,0.05)
                end
            end
        end
    end
end)
