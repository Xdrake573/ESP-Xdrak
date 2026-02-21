--[[

    Advanced Health Display System
    - Overhead health bar
    - Highlight visible through walls
    - Dynamic color based on health
    - Ignores local player
    - Auto cleanup on respawn

    Place as LocalScript in:
    StarterPlayer > StarterPlayerScripts
    
]]

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

--------------------------------------------------
-- CONFIG
--------------------------------------------------

local COLORS = {
    HIGH = Color3.fromRGB(0, 255, 0),      -- >60%
    MID  = Color3.fromRGB(255, 200, 0),    -- 30-60%
    LOW  = Color3.fromRGB(255, 140, 0)     -- <30%
}

local HIGHLIGHT_FILL_TRANSPARENCY = 0.5
local OUTLINE_TRANSPARENCY = 0
local OUTLINE_COLOR = Color3.new(0,0,0)

--------------------------------------------------
-- UTIL
--------------------------------------------------

local function getHealthColor(percent)
    if percent > 0.6 then
        return COLORS.HIGH
    elseif percent > 0.3 then
        return COLORS.MID
    else
        return COLORS.LOW
    end
end

local function cleanupExisting(character)
    local oldHighlight = character:FindFirstChild("HealthHighlight")
    if oldHighlight then
        oldHighlight:Destroy()
    end

    local head = character:FindFirstChild("Head")
    if head then
        local oldGui = head:FindFirstChild("HealthBillboard")
        if oldGui then
            oldGui:Destroy()
        end
    end
end

--------------------------------------------------
-- MAIN SYSTEM
--------------------------------------------------

local function setupCharacter(player, character)
    if player == localPlayer then return end

    local humanoid = character:WaitForChild("Humanoid")
    local head = character:WaitForChild("Head")

    cleanupExisting(character)

    ----------------------------------------
    -- BILLBOARD GUI
    ----------------------------------------

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "HealthBillboard"
    billboard.Size = UDim2.new(4, 0, 0.6, 0)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local background = Instance.new("Frame")
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    background.BorderSizePixel = 0
    background.Parent = billboard

    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 1, 0)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = background

    ----------------------------------------
    -- HIGHLIGHT (THROUGH WALLS)
    ----------------------------------------

    local highlight = Instance.new("Highlight")
    highlight.Name = "HealthHighlight"
    highlight.Parent = character
    highlight.FillTransparency = HIGHLIGHT_FILL_TRANSPARENCY
    highlight.OutlineTransparency = OUTLINE_TRANSPARENCY
    highlight.OutlineColor = OUTLINE_COLOR
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

    ----------------------------------------
    -- UPDATE FUNCTION
    ----------------------------------------

    local function update()
        if humanoid.Health <= 0 then
            billboard.Enabled = false
            highlight.Enabled = false
            return
        end

        local percent = humanoid.Health / humanoid.MaxHealth
        local color = getHealthColor(percent)

        healthBar.Size = UDim2.new(percent, 0, 1, 0)
        healthBar.BackgroundColor3 = color
        highlight.FillColor = color
    end

    humanoid.HealthChanged:Connect(update)
    update()
end

--------------------------------------------------
-- PLAYER CONNECTIONS
--------------------------------------------------

local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(character)
        setupCharacter(player, character)
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
    if player.Character then
        setupCharacter(player, player.Character)
    end
end

Players.PlayerAdded:Connect(onPlayerAdded)
