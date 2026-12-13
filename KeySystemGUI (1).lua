--[[
    Key System GUI
    -------------------------------------------------
    Paste this whole thing into a LocalScript.
    Edit the CONFIG section below to set your link and valid key(s).
]]

----------------------------------------------------------------
-- CONFIG (edit this)
----------------------------------------------------------------
local CONFIG = {
    Title        = "BLOX FRUITS",
    Subtitle     = "Key System",
    CopyLinkURL  = "https://www.roblox.com.pt/communities/249770978884/script-hub", -- <-- change this anytime
    ValidKeys    = { "MY-KEY-123" },               -- <-- add valid keys here (or hook up to an HTTP check)
    AccentColor  = Color3.fromRGB(0, 170, 255),
}

----------------------------------------------------------------
-- SERVICES
----------------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

----------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------
local function create(class, props, children)
    local inst = Instance.new(class)
    for prop, value in pairs(props or {}) do
        inst[prop] = value
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

local function tween(obj, time, props, style, dir)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local function copyToClipboard(text)
    local ok = pcall(function()
        setclipboard(text)
    end)
    if not ok then
        warn("[KeySystem] Clipboard not supported by this environment. Link: " .. text)
    end
    return ok
end

----------------------------------------------------------------
-- GUI ROOT
----------------------------------------------------------------
-- remove previous instance if re-running the script
local existing = playerGui:FindFirstChild("KeySystemGUI")
if existing then existing:Destroy() end

local screenGui = create("ScreenGui", {
    Name = "KeySystemGUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
}, {})
screenGui.Parent = playerGui

----------------------------------------------------------------
-- BACKDROP (dim background, click-through disabled so it feels modal)
----------------------------------------------------------------
local backdrop = create("Frame", {
    Name = "Backdrop",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 1,
    ZIndex = 1,
}, {})
backdrop.Parent = screenGui
tween(backdrop, 0.25, { BackgroundTransparency = 0.45 })

----------------------------------------------------------------
-- MAIN WINDOW
----------------------------------------------------------------
local main = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(520, 300),
    BackgroundColor3 = Color3.fromRGB(22, 23, 28),
    BorderSizePixel = 0,
    ZIndex = 2,
    ClipsDescendants = true,
}, {
    create("UICorner", { CornerRadius = UDim.new(0, 14) }),
    create("UIStroke", {
        Color = Color3.fromRGB(45, 47, 56),
        Thickness = 1.5,
    }),
})
main.Parent = screenGui

-- subtle gradient overlay
create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 36)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 24)),
    }),
    Rotation = 90,
}).Parent = main

-- pop-in animation
main.Size = UDim2.fromOffset(460, 260)
main.BackgroundTransparency = 1
for _, d in ipairs(main:GetDescendants()) do end
tween(main, 0.3, { Size = UDim2.fromOffset(520, 300), BackgroundTransparency = 0 }, Enum.EasingStyle.Back)

----------------------------------------------------------------
-- DRAG LOGIC
----------------------------------------------------------------
do
    local dragging, dragInput, dragStart, startPos
    local header -- declared later, assigned below after header is created

    local function connectDrag(handle)
        handle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        handle.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                main.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    main:SetAttribute("_dragReady", true)
    _G.__connectKeySystemDrag = connectDrag
end

----------------------------------------------------------------
-- HEADER (title + close button)
----------------------------------------------------------------
local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundTransparency = 1,
    ZIndex = 3,
}, {})
header.Parent = main
_G.__connectKeySystemDrag(header)

create("TextLabel", {
    Name = "Title",
    Position = UDim2.fromOffset(20, 10),
    Size = UDim2.new(1, -60, 0, 24),
    BackgroundTransparency = 1,
    Text = CONFIG.Title,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
}).Parent = header

create("TextLabel", {
    Name = "Subtitle",
    Position = UDim2.fromOffset(20, 32),
    Size = UDim2.new(1, -60, 0, 18),
    BackgroundTransparency = 1,
    Text = CONFIG.Subtitle,
    TextColor3 = Color3.fromRGB(150, 153, 163),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
}).Parent = header

local closeBtn = create("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -16, 0, 14),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Color3.fromRGB(40, 41, 48),
    Text = "✕",
    TextColor3 = Color3.fromRGB(220, 220, 220),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    ZIndex = 3,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
closeBtn.Parent = header

closeBtn.MouseEnter:Connect(function()
    tween(closeBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(200, 60, 60) })
end)
closeBtn.MouseLeave:Connect(function()
    tween(closeBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(40, 41, 48) })
end)
closeBtn.MouseButton1Click:Connect(function()
    local t1 = tween(main, 0.2, { Size = UDim2.fromOffset(460, 260), BackgroundTransparency = 1 })
    tween(backdrop, 0.2, { BackgroundTransparency = 1 })
    t1.Completed:Connect(function()
        screenGui:Destroy()
    end)
end)

----------------------------------------------------------------
-- DIVIDER
----------------------------------------------------------------
create("Frame", {
    Name = "Divider",
    Position = UDim2.fromOffset(0, 56),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = Color3.fromRGB(45, 47, 56),
    BorderSizePixel = 0,
    ZIndex = 3,
}).Parent = main

----------------------------------------------------------------
-- BODY: two side-by-side panels
----------------------------------------------------------------
local body = create("Frame", {
    Name = "Body",
    Position = UDim2.fromOffset(0, 70),
    Size = UDim2.new(1, 0, 1, -70),
    BackgroundTransparency = 1,
    ZIndex = 3,
}, {
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 16),
    }),
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 20),
        PaddingRight = UDim.new(0, 20),
    }),
})
body.Parent = main

----------------------------------------------------------------
-- helper: build a panel card
----------------------------------------------------------------
local function buildPanel(name, labelText)
    local panel = create("Frame", {
        Name = name,
        Size = UDim2.fromOffset(230, 170),
        BackgroundColor3 = Color3.fromRGB(28, 29, 36),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, {
        create("UICorner", { CornerRadius = UDim.new(0, 12) }),
        create("UIStroke", { Color = Color3.fromRGB(42, 44, 52), Thickness = 1 }),
        create("UIPadding", {
            PaddingTop = UDim.new(0, 16),
            PaddingBottom = UDim.new(0, 16),
            PaddingLeft = UDim.new(0, 16),
            PaddingRight = UDim.new(0, 16),
        }),
    })

    create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Color3.fromRGB(200, 202, 210),
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }).Parent = panel

    return panel
end

----------------------------------------------------------------
-- LEFT PANEL: Check Key
----------------------------------------------------------------
local leftPanel = buildPanel("CheckKeyPanel", "Check Key")
leftPanel.Parent = body

local keyBox = create("TextBox", {
    Name = "KeyInput",
    Position = UDim2.fromOffset(0, 30),
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(18, 19, 24),
    PlaceholderText = "Enter key...",
    PlaceholderColor3 = Color3.fromRGB(110, 112, 122),
    Text = "",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Gotham,
    TextSize = 14,
    ClearTextOnFocus = false,
    ZIndex = 3,
}, {
    create("UICorner", { CornerRadius = UDim.new(0, 8) }),
    create("UIStroke", { Color = Color3.fromRGB(42, 44, 52), Thickness = 1 }),
    create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
})
keyBox.Parent = leftPanel

local statusLabel = create("TextLabel", {
    Name = "Status",
    Position = UDim2.fromOffset(0, 76),
    Size = UDim2.new(1, 0, 0, 18),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Color3.fromRGB(150, 153, 163),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
})
statusLabel.Parent = leftPanel

local checkBtn = create("TextButton", {
    Name = "CheckButton",
    Position = UDim2.fromOffset(0, 102),
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = CONFIG.AccentColor,
    Text = "Check Key",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    ZIndex = 3,
}, {
    create("UICorner", { CornerRadius = UDim.new(0, 8) }),
})
checkBtn.Parent = leftPanel

checkBtn.MouseEnter:Connect(function()
    tween(checkBtn, 0.15, { BackgroundColor3 = CONFIG.AccentColor:Lerp(Color3.new(1, 1, 1), 0.15) })
end)
checkBtn.MouseLeave:Connect(function()
    tween(checkBtn, 0.15, { BackgroundColor3 = CONFIG.AccentColor })
end)

local function setStatus(text, color)
    statusLabel.Text = text
    statusLabel.TextColor3 = color
end

local function isValidKey(key)
    for _, validKey in ipairs(CONFIG.ValidKeys) do
        if key == validKey then
            return true
        end
    end
    return false
end

checkBtn.MouseButton1Click:Connect(function()
    local key = keyBox.Text
    if key == "" then
        setStatus("Please enter a key.", Color3.fromRGB(230, 180, 60))
        return
    end

    setStatus("Checking...", Color3.fromRGB(150, 153, 163))

    -- quick visual "checking" pulse
    tween(checkBtn, 0.1, { Size = UDim2.new(1, 0, 0, 34) })
    task.wait(0.3)
    tween(checkBtn, 0.1, { Size = UDim2.new(1, 0, 0, 38) })

    if isValidKey(key) then
        setStatus("✓ Key valid! Access granted.", Color3.fromRGB(80, 200, 120))
        -- Hook your unlock logic here, e.g.:
        -- loadKeySystemAccessGranted()
    else
        setStatus("✗ Invalid key.", Color3.fromRGB(230, 90, 90))
    end
end)

----------------------------------------------------------------
-- RIGHT PANEL: Copy Link
----------------------------------------------------------------
local rightPanel = buildPanel("CopyLinkPanel", "Get Key")
rightPanel.Parent = body

create("TextLabel", {
    Name = "Description",
    Position = UDim2.fromOffset(0, 30),
    Size = UDim2.new(1, 0, 0, 60),
    BackgroundTransparency = 1,
    Text = "Click below to copy the link to your clipboard, then open it in your browser to get a key.",
    TextWrapped = true,
    TextColor3 = Color3.fromRGB(150, 153, 163),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 3,
}).Parent = rightPanel

local copyBtn = create("TextButton", {
    Name = "CopyButton",
    Position = UDim2.fromOffset(0, 102),
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(40, 41, 48),
    Text = "Copy Link",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    ZIndex = 3,
}, {
    create("UICorner", { CornerRadius = UDim.new(0, 8) }),
    create("UIStroke", { Color = CONFIG.AccentColor, Thickness = 1.5 }),
})
copyBtn.Parent = rightPanel

copyBtn.MouseEnter:Connect(function()
    tween(copyBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(50, 51, 60) })
end)
copyBtn.MouseLeave:Connect(function()
    tween(copyBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(40, 41, 48) })
end)

copyBtn.MouseButton1Click:Connect(function()
    local success = copyToClipboard(CONFIG.CopyLinkURL)
    local originalText = "Copy Link"
    copyBtn.Text = success and "Copied!" or "Copy unsupported — see output"
    tween(copyBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(80, 200, 120) })
    task.delay(1.4, function()
        copyBtn.Text = originalText
        tween(copyBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(40, 41, 48) })
    end)
end)

----------------------------------------------------------------
-- DONE
----------------------------------------------------------------
print("[KeySystem] GUI loaded. Edit CONFIG.CopyLinkURL and CONFIG.ValidKeys at the top of the script.")
