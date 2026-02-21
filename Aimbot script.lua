-- Skeleton ESP + Aimbot + WalkSpeed + JumpPower + Crosshair
-- LocalScript (place inside StarterPlayerScripts)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ============================================================
-- CONFIG
-- ============================================================
local Config = {
    Enabled           = true,
    TeamCheck         = false,
    MaxDistance       = math.huge,

    BoxEnabled        = true,
    BoxColor          = Color3.fromRGB(0, 255, 0),
    BoxThickness      = 1,
    BoxRainbow        = false,

    SkeletonEnabled   = true,
    SkeletonColor     = Color3.fromRGB(255, 255, 255),
    SkeletonThickness = 1,
    SkeletonRainbow   = false,

    NametagEnabled    = true,
    NametagColor      = Color3.fromRGB(255, 255, 255),
    NametagSize       = 13,

    ShowDistance      = true,
    DistanceColor     = Color3.fromRGB(255, 255, 255),

    ShowTool          = true,
    ToolColor         = Color3.fromRGB(255, 255, 255),

    AimbotEnabled     = false,
    AimbotActive      = false,
    AimbotSmoothing   = 0.15,
    AimbotFOV         = 150,
    AimbotHitpart     = "Head",
    AimbotTeamCheck   = true,
    ShowFOVCircle     = true,
    FOVColor          = Color3.fromRGB(255, 255, 255),
    FOVThickness      = 1,
    FOVRainbow        = false,

    -- Movement
    WalkSpeed         = 16,
    JumpPower         = 50,
    SpeedEnabled      = false,
    JumpEnabled       = false,

    -- Crosshair
    CrosshairEnabled  = true,
    CrosshairSize     = 20,
    CrosshairThick    = 2,
    CrosshairGap      = 6,
    CrosshairSpin     = true,
    CrosshairSpinSpeed= 120, -- degrees per second
}

-- ============================================================
-- RAINBOW
-- ============================================================
local RainbowHue = 0
RunService.Heartbeat:Connect(function(dt)
    RainbowHue = (RainbowHue + dt * 0.15) % 1
end)
local function GetRainbow() return Color3.fromHSV(RainbowHue, 1, 1) end

-- ============================================================
-- GUI
-- ============================================================
local GUI_W    = IsMobile and 460 or 560
local COL_W    = GUI_W / 2
local ROW_H    = IsMobile and 40 or 30
local HEADER_H = 28
local SEP_H    = 20
local PAD      = 10

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ESP_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game:GetService("CoreGui")

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 70, 0, 24)
ToggleBtn.Position = IsMobile
    and UDim2.new(0.5, -35, 0, 8)
    or  UDim2.new(0, 16, 0.35, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Text = "MENU ▾"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 100)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 11
ToggleBtn.ZIndex = 20
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)
local TStroke = Instance.new("UIStroke", ToggleBtn)
TStroke.Color = Color3.fromRGB(0, 255, 100)
TStroke.Thickness = 1

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, GUI_W, 0, 0)
Frame.Position = IsMobile
    and UDim2.new(0.5, -GUI_W/2, 0, 36)
    or  UDim2.new(0, 16, 0.35, 28)
Frame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.ClipsDescendants = true
Frame.Visible = false
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(0, 255, 100)
Stroke.Thickness = 1
Stroke.Transparency = 0.4

-- ── Primitive helpers ────────────────────────────────────────
local function Div(x, y, w, h, color, trans)
    local f = Instance.new("Frame")
    f.Position = UDim2.new(0, x, 0, y)
    f.Size     = UDim2.new(0, w, 0, h)
    f.BackgroundColor3 = color or Color3.new(0,0,0)
    f.BackgroundTransparency = trans or (color and 0 or 1)
    f.BorderSizePixel = 0
    f.Parent = Frame
    return f
end

local function Lbl(parent, x, y, w, h, text, color, size, align)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.new(0, x, 0, y)
    l.Size     = UDim2.new(0, w, 0, h)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color
    l.Font = Enum.Font.GothamBold
    l.TextSize = size or 11
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function RowBg(x, y, idx, w)
    w = w or COL_W - 4
    local col = idx % 2 == 0
        and Color3.fromRGB(16,16,22)
        or  Color3.fromRGB(13,13,18)
    return Div(x, y, w, ROW_H, col)
end

local function SectionHdr(x, y, text, w)
    w = w or COL_W - 4
    local hdr = Div(x, y, w, SEP_H, Color3.fromRGB(22,22,32))
    Lbl(hdr, PAD, 0, w, SEP_H, text, Color3.fromRGB(0,220,255), 9)
    return hdr
end

-- ── Toggle widget ─────────────────────────────────────────────
local function MakeToggle(parent, x, y, state, cb)
    local TW = IsMobile and 44 or 36
    local TH = IsMobile and 22 or 16
    local KS = IsMobile and 16 or 11

    local Track = Instance.new("Frame")
    Track.Position = UDim2.new(0, x, 0, y + (ROW_H-TH)/2)
    Track.Size = UDim2.new(0, TW, 0, TH)
    Track.BackgroundColor3 = state and Color3.fromRGB(0,200,80) or Color3.fromRGB(45,45,55)
    Track.BorderSizePixel = 0
    Track.Parent = parent
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1,0)

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0,KS,0,KS)
    Knob.Position = state and UDim2.new(1,-(KS+3),0.5,-KS/2) or UDim2.new(0,3,0.5,-KS/2)
    Knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    Knob.BorderSizePixel = 0
    Knob.Parent = Track
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1,0)

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1,0,1,0)
    Btn.BackgroundTransparency = 1
    Btn.Text = ""
    Btn.Parent = Track

    local cur = state
    Btn.MouseButton1Click:Connect(function()
        cur = not cur; cb(cur)
        TweenService:Create(Knob, TweenInfo.new(0.12,Enum.EasingStyle.Quad), {
            Position = cur and UDim2.new(1,-(KS+3),0.5,-KS/2) or UDim2.new(0,3,0.5,-KS/2)
        }):Play()
        TweenService:Create(Track, TweenInfo.new(0.12,Enum.EasingStyle.Quad), {
            BackgroundColor3 = cur and Color3.fromRGB(0,200,80) or Color3.fromRGB(45,45,55)
        }):Play()
    end)
    return TW
end

-- ── Number input (+ / - buttons + display) ───────────────────
local function MakeNumInput(parent, x, y, value, step, minV, maxV, cb)
    local BW = IsMobile and 28 or 22
    local DW = IsMobile and 52 or 44
    local H  = IsMobile and 26 or 18
    local yOff = (ROW_H - H) / 2

    local minus = Instance.new("TextButton")
    minus.Position = UDim2.new(0, x, 0, y + yOff)
    minus.Size = UDim2.new(0, BW, 0, H)
    minus.BackgroundColor3 = Color3.fromRGB(40,20,20)
    minus.BorderSizePixel = 0
    minus.Text = "−"
    minus.TextColor3 = Color3.fromRGB(255,80,80)
    minus.Font = Enum.Font.GothamBold
    minus.TextSize = 14
    minus.Parent = parent
    Instance.new("UICorner", minus).CornerRadius = UDim.new(0,4)

    local display = Instance.new("TextLabel")
    display.Position = UDim2.new(0, x + BW + 2, 0, y + yOff)
    display.Size = UDim2.new(0, DW, 0, H)
    display.BackgroundColor3 = Color3.fromRGB(20,20,28)
    display.BorderSizePixel = 0
    display.Text = tostring(value)
    display.TextColor3 = Color3.fromRGB(220,230,255)
    display.Font = Enum.Font.GothamBold
    display.TextSize = 11
    display.Parent = parent
    Instance.new("UICorner", display).CornerRadius = UDim.new(0,4)

    local plus = Instance.new("TextButton")
    plus.Position = UDim2.new(0, x + BW + DW + 4, 0, y + yOff)
    plus.Size = UDim2.new(0, BW, 0, H)
    plus.BackgroundColor3 = Color3.fromRGB(20,40,20)
    plus.BorderSizePixel = 0
    plus.Text = "+"
    plus.TextColor3 = Color3.fromRGB(0,220,80)
    plus.Font = Enum.Font.GothamBold
    plus.TextSize = 14
    plus.Parent = parent
    Instance.new("UICorner", plus).CornerRadius = UDim.new(0,4)

    local cur = value
    local function Update(v)
        cur = math.clamp(v, minV, maxV)
        display.Text = tostring(cur)
        cb(cur)
    end

    minus.MouseButton1Click:Connect(function() Update(cur - step) end)
    plus.MouseButton1Click:Connect(function()  Update(cur + step) end)

    return BW*2 + DW + 4
end

local function MakeBtn(parent, x, y, w, h, text, textCol, bgCol, cb)
    local b = Instance.new("TextButton")
    b.Position = UDim2.new(0, x, 0, y + (ROW_H - h)/2)
    b.Size     = UDim2.new(0, w, 0, h)
    b.BackgroundColor3 = bgCol or Color3.fromRGB(30,30,42)
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = textCol or Color3.fromRGB(0,220,255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,4)
    b.MouseButton1Click:Connect(cb)
    return b
end

local function ToggleRow(x, y, idx, text, default, cb, w)
    local TW = IsMobile and 44 or 36
    local row = RowBg(x, y, idx, w)
    Lbl(row, PAD, 0, (w or COL_W-4) - TW - PAD*2 - 8, ROW_H,
        text, Color3.fromRGB(190,200,210), IsMobile and 13 or 11)
    MakeToggle(row, (w or COL_W-4) - TW - PAD - 4, 0, default, cb)
end

local function ToggleRowRB(x, y, idx, text, default, cb, rbCb, w)
    local TW = IsMobile and 44 or 36
    local row = RowBg(x, y, idx, w)
    Lbl(row, PAD, 0, (w or COL_W-4) - TW*2 - PAD*2 - 20, ROW_H,
        text, Color3.fromRGB(190,200,210), IsMobile and 13 or 11)
    Lbl(row, (w or COL_W-4) - TW*2 - PAD - 18, 0, 20, ROW_H,
        "RB", Color3.fromRGB(100,100,120), 8, Enum.TextXAlignment.Center)
    MakeToggle(row, (w or COL_W-4) - TW*2 - PAD - 4, 0, false, rbCb)
    MakeToggle(row, (w or COL_W-4) - TW - PAD - 4,   0, default, cb)
end

-- ============================================================
-- BUILD GUI LAYOUT
-- ============================================================
-- Header
local HeaderBar = Div(0, 0, GUI_W, HEADER_H, Color3.fromRGB(18,18,26))
Lbl(HeaderBar, 12, 0, GUI_W, HEADER_H,
    "SKELETON ESP  +  AIMBOT  +  MOVEMENT  +  CROSSHAIR",
    Color3.fromRGB(0,255,100), 10)

local LX = 2
local RX = COL_W + 2
local ly = HEADER_H
local ry = HEADER_H

-- ── Left col: ESP ────────────────────────────────────────────
SectionHdr(LX, ly, "  — ESP —")
ly = ly + SEP_H

ToggleRow(LX, ly, 1, "ESP Enabled", Config.Enabled,
    function(v) Config.Enabled = v end)
ly = ly + ROW_H

ToggleRowRB(LX, ly, 2, "Box", Config.BoxEnabled,
    function(v) Config.BoxEnabled = v end,
    function(v) Config.BoxRainbow = v end)
ly = ly + ROW_H

ToggleRowRB(LX, ly, 3, "Skeleton", Config.SkeletonEnabled,
    function(v) Config.SkeletonEnabled = v end,
    function(v) Config.SkeletonRainbow = v end)
ly = ly + ROW_H

ToggleRow(LX, ly, 4, "Nametag", Config.NametagEnabled,
    function(v) Config.NametagEnabled = v end)
ly = ly + ROW_H

ToggleRow(LX, ly, 5, "Distance", Config.ShowDistance,
    function(v) Config.ShowDistance = v end)
ly = ly + ROW_H

ToggleRow(LX, ly, 6, "Tool", Config.ShowTool,
    function(v) Config.ShowTool = v end)
ly = ly + ROW_H

-- ── Left col: MOVEMENT ───────────────────────────────────────
SectionHdr(LX, ly, "  — MOVEMENT —")
ly = ly + SEP_H

-- WalkSpeed row
local wsRow = RowBg(LX, ly, 1)
Lbl(wsRow, PAD, 0, 70, ROW_H, "WalkSpeed", Color3.fromRGB(190,200,210), IsMobile and 12 or 11)
MakeNumInput(wsRow, 80, 0, Config.WalkSpeed, 2, 2, 500, function(v)
    Config.WalkSpeed = v
    if Config.SpeedEnabled then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
end)
MakeToggle(wsRow, COL_W - (IsMobile and 52 or 44), 0, Config.SpeedEnabled, function(v)
    Config.SpeedEnabled = v
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v and Config.WalkSpeed or 16 end
end)
ly = ly + ROW_H

-- JumpPower row
local jpRow = RowBg(LX, ly, 2)
Lbl(jpRow, PAD, 0, 70, ROW_H, "JumpPower", Color3.fromRGB(190,200,210), IsMobile and 12 or 11)
MakeNumInput(jpRow, 80, 0, Config.JumpPower, 5, 0, 500, function(v)
    Config.JumpPower = v
    if Config.JumpEnabled then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = v end
    end
end)
MakeToggle(jpRow, COL_W - (IsMobile and 52 or 44), 0, Config.JumpEnabled, function(v)
    Config.JumpEnabled = v
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = v and Config.JumpPower or 50 end
end)
ly = ly + ROW_H

-- ── Right col: AIMBOT ────────────────────────────────────────
SectionHdr(RX, ry, "  — AIMBOT —")
ry = ry + SEP_H

ToggleRow(RX, ry, 1, "Aimbot", Config.AimbotEnabled,
    function(v) Config.AimbotEnabled = v end)
ry = ry + ROW_H

ToggleRowRB(RX, ry, 2, "FOV Circle", Config.ShowFOVCircle,
    function(v) Config.ShowFOVCircle = v end,
    function(v) Config.FOVRainbow = v end)
ry = ry + ROW_H

ToggleRow(RX, ry, 3, "Team Check", Config.AimbotTeamCheck,
    function(v) Config.AimbotTeamCheck = v end)
ry = ry + ROW_H

local swapRow = RowBg(RX, ry, 4)
local hitLbl = Lbl(swapRow, PAD, 0, COL_W-80, ROW_H,
    "Target: Head", Color3.fromRGB(190,200,210), IsMobile and 12 or 11)
MakeBtn(swapRow, COL_W-74, 0, 60, IsMobile and 26 or 18, "SWAP",
    Color3.fromRGB(0,220,255), Color3.fromRGB(30,30,42), function()
    Config.AimbotHitpart = Config.AimbotHitpart == "Head" and "HumanoidRootPart" or "Head"
    hitLbl.Text = "Target: " .. (Config.AimbotHitpart == "Head" and "Head" or "Body")
end)
ry = ry + ROW_H

local aimRow = RowBg(RX, ry, 5)
Lbl(aimRow, PAD, 0, COL_W-80, ROW_H,
    IsMobile and "Aim Active" or "Aim  [RightAlt]",
    Color3.fromRGB(190,200,210), IsMobile and 12 or 11)

local AimActiveBtn = Instance.new("TextButton")
AimActiveBtn.Position = UDim2.new(0, COL_W-74, 0, (ROW_H-(IsMobile and 26 or 18))/2)
AimActiveBtn.Size = UDim2.new(0, 60, 0, IsMobile and 26 or 18)
AimActiveBtn.BackgroundColor3 = Color3.fromRGB(60,20,20)
AimActiveBtn.BorderSizePixel = 0
AimActiveBtn.Text = "OFF"
AimActiveBtn.TextColor3 = Color3.fromRGB(255,80,80)
AimActiveBtn.Font = Enum.Font.GothamBold
AimActiveBtn.TextSize = 11
AimActiveBtn.Parent = aimRow
Instance.new("UICorner", AimActiveBtn).CornerRadius = UDim.new(0,4)

local function SetAimActive(state)
    Config.AimbotActive = state
    AimActiveBtn.Text = state and "ON" or "OFF"
    AimActiveBtn.TextColor3 = state and Color3.fromRGB(0,255,100) or Color3.fromRGB(255,80,80)
    TweenService:Create(AimActiveBtn, TweenInfo.new(0.1), {
        BackgroundColor3 = state and Color3.fromRGB(20,60,20) or Color3.fromRGB(60,20,20)
    }):Play()
end
AimActiveBtn.MouseButton1Click:Connect(function() SetAimActive(not Config.AimbotActive) end)
ry = ry + ROW_H

local infoRow = RowBg(RX, ry, 6)
Lbl(infoRow, PAD, 0, COL_W-PAD*2, ROW_H,
    string.format("FOV: %d  Smooth: %.2f", Config.AimbotFOV, Config.AimbotSmoothing),
    Color3.fromRGB(100,110,130), 9)
ry = ry + ROW_H

-- ── Right col: CROSSHAIR ─────────────────────────────────────
SectionHdr(RX, ry, "  — CROSSHAIR —")
ry = ry + SEP_H

ToggleRow(RX, ry, 1, "Crosshair", Config.CrosshairEnabled,
    function(v) Config.CrosshairEnabled = v end)
ry = ry + ROW_H

ToggleRow(RX, ry, 2, "Spin", Config.CrosshairSpin,
    function(v) Config.CrosshairSpin = v end)
ry = ry + ROW_H

-- Size row
local szRow = RowBg(RX, ry, 3)
Lbl(szRow, PAD, 0, 50, ROW_H, "Size", Color3.fromRGB(190,200,210), IsMobile and 12 or 11)
MakeNumInput(szRow, 55, 0, Config.CrosshairSize, 2, 4, 80, function(v)
    Config.CrosshairSize = v
end)
ry = ry + ROW_H

-- Gap row
local gpRow = RowBg(RX, ry, 4)
Lbl(gpRow, PAD, 0, 50, ROW_H, "Gap", Color3.fromRGB(190,200,210), IsMobile and 12 or 11)
MakeNumInput(gpRow, 55, 0, Config.CrosshairGap, 1, 0, 40, function(v)
    Config.CrosshairGap = v
end)
ry = ry + ROW_H

-- Divider
Div(COL_W, HEADER_H, 1, math.max(ly, ry) - HEADER_H, Color3.fromRGB(30,30,42))

local TOTAL_H = math.max(ly, ry) + 6
Frame.Size = UDim2.new(0, GUI_W, 0, 0)

-- ── Panel open/close ──────────────────────────────────────────
local guiOpen = false
local function SetGuiOpen(state)
    guiOpen = state
    ToggleBtn.Text = state and "MENU ▴" or "MENU ▾"
    if state then
        Frame.Visible = true
        TweenService:Create(Frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, GUI_W, 0, TOTAL_H)
        }):Play()
    else
        TweenService:Create(Frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, GUI_W, 0, 0)
        }):Play()
        task.delay(0.21, function()
            if not guiOpen then Frame.Visible = false end
        end)
    end
end
ToggleBtn.MouseButton1Click:Connect(function() SetGuiOpen(not guiOpen) end)

if not IsMobile then
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightAlt then
            SetAimActive(not Config.AimbotActive)
        end
        if input.KeyCode == Enum.KeyCode.RightShift then
            SetGuiOpen(not guiOpen)
        end
    end)
end

RunService.Heartbeat:Connect(function()
    local rb = Config.BoxRainbow or Config.SkeletonRainbow or Config.FOVRainbow
    local col = rb and GetRainbow() or Color3.fromRGB(0,255,100)
    Stroke.Color = col; TStroke.Color = col
end)

-- ============================================================
-- CROSSHAIR (Drawing lines, rainbow, spinning)
-- ============================================================
local CrossLines = {}
for i = 1, 4 do
    local l = Drawing.new("Line")
    l.Thickness = Config.CrosshairThick
    l.Color = Color3.fromRGB(255,0,0)
    l.Visible = false
    l.ZIndex = 10
    table.insert(CrossLines, l)
end

local CrosshairAngle = 0

local function UpdateCrosshair(dt)
    if not Config.CrosshairEnabled then
        for _, l in ipairs(CrossLines) do l.Visible = false end
        return
    end

    if Config.CrosshairSpin then
        CrosshairAngle = (CrosshairAngle + Config.CrosshairSpinSpeed * dt) % 360
    end

    local cx = Camera.ViewportSize.X / 2
    local cy = Camera.ViewportSize.Y / 2
    local center = Vector2.new(cx, cy)
    local size   = Config.CrosshairSize
    local gap    = Config.CrosshairGap
    local color  = GetRainbow()

    -- 4 lines: right, left, down, up — rotated by CrosshairAngle
    local dirs = {0, 180, 90, 270}

    for i, baseAngle in ipairs(dirs) do
        local angle = math.rad(baseAngle + CrosshairAngle)
        local dx = math.cos(angle)
        local dy = math.sin(angle)

        local from = center + Vector2.new(dx * gap,  dy * gap)
        local to   = center + Vector2.new(dx * (gap + size), dy * (gap + size))

        CrossLines[i].From      = from
        CrossLines[i].To        = to
        CrossLines[i].Color     = color
        CrossLines[i].Thickness = Config.CrosshairThick
        CrossLines[i].Visible   = true
    end
end

-- ============================================================
-- BONE MAPS
-- ============================================================
local BoneMaps = {
    R15 = {
        {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"LowerTorso","RootPart"},
        {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
        {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
        {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
        {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    },
    R6 = {
        {"Head","Torso"},{"Torso","HumanoidRootPart"},
        {"Torso","Right Arm"},{"Torso","Left Arm"},
        {"HumanoidRootPart","Right Leg"},{"HumanoidRootPart","Left Leg"},
    },
}
local MAX_LINES = math.max(#BoneMaps.R15, #BoneMaps.R6)

local function GetBoneMap(character)
    if character:FindFirstChild("UpperTorso") then return BoneMaps.R15 end
    if character:FindFirstChild("Torso") then return BoneMaps.R6 end
    return {}
end

-- ============================================================
-- UTILITY
-- ============================================================
local function W2V(pos)
    local s, on = Camera:WorldToViewportPoint(pos)
    return Vector2.new(s.X, s.Y), on, s.Z
end

local function GetDistance(character)
    local lc = LocalPlayer.Character
    if not lc then return math.huge end
    local r1 = lc:FindFirstChild("HumanoidRootPart")
    local r2 = character:FindFirstChild("HumanoidRootPart")
    if not r1 or not r2 then return math.huge end
    return (r1.Position - r2.Position).Magnitude
end

local function GetCharacterBounds(character)
    local parts = {
        "Head","HumanoidRootPart","UpperTorso","LowerTorso","Torso",
        "RightUpperArm","RightLowerArm","RightHand",
        "LeftUpperArm","LeftLowerArm","LeftHand",
        "RightUpperLeg","RightLowerLeg","RightFoot",
        "LeftUpperLeg","LeftLowerLeg","LeftFoot",
        "Right Arm","Left Arm","Right Leg","Left Leg"
    }
    local minX,minY,maxX,maxY = math.huge,math.huge,-math.huge,-math.huge
    local any = false
    for _, name in ipairs(parts) do
        local p = character:FindFirstChild(name)
        if p then
            local pos, on = W2V(p.Position)
            if on then
                any = true
                if pos.X < minX then minX = pos.X end
                if pos.Y < minY then minY = pos.Y end
                if pos.X > maxX then maxX = pos.X end
                if pos.Y > maxY then maxY = pos.Y end
            end
        end
    end
    if not any then return nil end
    return Vector2.new(minX-6,minY-6), Vector2.new(maxX+6,maxY+6)
end

local function GetHeldTool(character)
    for _, obj in ipairs(character:GetChildren()) do
        if obj:IsA("Tool") then return obj.Name end
    end
    return "No tool"
end

local function IsTeammate(player)
    return Config.AimbotTeamCheck
        and LocalPlayer.Team ~= nil
        and player.Team == LocalPlayer.Team
end

-- ============================================================
-- DRAWING
-- ============================================================
local function NewLine(thickness, color)
    local l = Drawing.new("Line")
    l.Thickness = thickness; l.Color = color
    l.Visible = false; l.ZIndex = 2
    return l
end

local function NewText(size, color)
    local t = Drawing.new("Text")
    t.Font = Drawing.Fonts.Plex; t.Size = size
    t.Center = true; t.Outline = true
    t.Color = color; t.Visible = false; t.ZIndex = 3
    return t
end

local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = Config.FOVThickness
FOVCircle.Color = Config.FOVColor
FOVCircle.Filled = false
FOVCircle.Visible = false
FOVCircle.ZIndex = 5

-- ============================================================
-- ESP STORE
-- ============================================================
local ESPObjects = {}

local function BuildESP(player)
    local esp = {
        Lines     = {},
        BoxTop    = NewLine(Config.BoxThickness,    Config.BoxColor),
        BoxBottom = NewLine(Config.BoxThickness,    Config.BoxColor),
        BoxLeft   = NewLine(Config.BoxThickness,    Config.BoxColor),
        BoxRight  = NewLine(Config.BoxThickness,    Config.BoxColor),
        NameLabel = NewText(Config.NametagSize,     Config.NametagColor),
        DistLabel = NewText(Config.NametagSize - 1, Config.DistanceColor),
        ToolLabel = NewText(Config.NametagSize - 1, Config.ToolColor),
    }
    for _ = 1, MAX_LINES do
        table.insert(esp.Lines, NewLine(Config.SkeletonThickness, Config.SkeletonColor))
    end
    ESPObjects[player] = esp
end

local function RemoveESP(player)
    local esp = ESPObjects[player]
    if not esp then return end
    for _, l in pairs(esp.Lines) do l:Remove() end
    esp.BoxTop:Remove(); esp.BoxBottom:Remove()
    esp.BoxLeft:Remove(); esp.BoxRight:Remove()
    esp.NameLabel:Remove(); esp.DistLabel:Remove(); esp.ToolLabel:Remove()
    ESPObjects[player] = nil
end

-- ============================================================
-- ESP UPDATE
-- ============================================================
local function HideAll(esp)
    for _, l in pairs(esp.Lines) do l.Visible = false end
    esp.BoxTop.Visible=false; esp.BoxBottom.Visible=false
    esp.BoxLeft.Visible=false; esp.BoxRight.Visible=false
    esp.NameLabel.Visible=false; esp.DistLabel.Visible=false; esp.ToolLabel.Visible=false
end

local function UpdateESP(player, esp)
    local character = player.Character
    if not Config.Enabled or not character then return HideAll(esp) end
    if player == LocalPlayer then return HideAll(esp) end
    if Config.TeamCheck and player.Team == LocalPlayer.Team then return HideAll(esp) end

    local dist = GetDistance(character)
    if dist > Config.MaxDistance then return HideAll(esp) end

    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return HideAll(esp) end

    local _, onScreen, depth = W2V(rootPart.Position)
    if not onScreen or depth < 0 then return HideAll(esp) end

    local boxColor  = Config.BoxRainbow      and GetRainbow() or Config.BoxColor
    local skelColor = Config.SkeletonRainbow and GetRainbow() or Config.SkeletonColor

    if Config.BoxEnabled then
        local tl, br = GetCharacterBounds(character)
        if tl and br then
            local tr = Vector2.new(br.X,tl.Y)
            local bl = Vector2.new(tl.X,br.Y)
            esp.BoxTop.From=tl;    esp.BoxTop.To=tr
            esp.BoxBottom.From=bl; esp.BoxBottom.To=br
            esp.BoxLeft.From=tl;   esp.BoxLeft.To=bl
            esp.BoxRight.From=tr;  esp.BoxRight.To=br
            for _, ln in ipairs({esp.BoxTop,esp.BoxBottom,esp.BoxLeft,esp.BoxRight}) do
                ln.Color=boxColor; ln.Visible=true
            end
        else
            esp.BoxTop.Visible=false; esp.BoxBottom.Visible=false
            esp.BoxLeft.Visible=false; esp.BoxRight.Visible=false
        end
    else
        esp.BoxTop.Visible=false; esp.BoxBottom.Visible=false
        esp.BoxLeft.Visible=false; esp.BoxRight.Visible=false
    end

    local boneMap = GetBoneMap(character)
    if Config.SkeletonEnabled then
        for i = 1, MAX_LINES do
            local line = esp.Lines[i]
            local pair = boneMap[i]
            if pair then
                local pA = character:FindFirstChild(pair[1])
                local pB = character:FindFirstChild(pair[2])
                if pA and pB then
                    local posA,onA = W2V(pA.Position)
                    local posB,onB = W2V(pB.Position)
                    if onA or onB then
                        line.From=posA; line.To=posB
                        line.Color=skelColor; line.Visible=true
                    else line.Visible=false end
                else line.Visible=false end
            else line.Visible=false end
        end
    else
        for _, l in pairs(esp.Lines) do l.Visible=false end
    end

    local head = character:FindFirstChild("Head")
    if head then
        local headPos, headOn = W2V(head.Position + Vector3.new(0,1.2,0))
        if Config.NametagEnabled and headOn then
            esp.NameLabel.Text     = player.DisplayName
            esp.NameLabel.Position = headPos
            esp.NameLabel.Visible  = true
        else esp.NameLabel.Visible=false end

        if Config.ShowDistance and headOn then
            esp.DistLabel.Text     = string.format("[%dM]", math.floor(dist))
            esp.DistLabel.Position = headPos + Vector2.new(0, Config.NametagSize+2)
            esp.DistLabel.Visible  = true
        else esp.DistLabel.Visible=false end

        if Config.ShowTool and headOn then
            esp.ToolLabel.Text     = string.format("[Holding: %s]", GetHeldTool(character))
            esp.ToolLabel.Position = headPos + Vector2.new(0,(Config.NametagSize+2)*2)
            esp.ToolLabel.Visible  = true
        else esp.ToolLabel.Visible=false end
    else
        esp.NameLabel.Visible=false
        esp.DistLabel.Visible=false
        esp.ToolLabel.Visible=false
    end
end

-- ============================================================
-- AIMBOT
-- ============================================================
local function GetClosestTarget()
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local closestDist, closestPart = math.huge, nil

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if IsTeammate(player) then continue end
        local character = player.Character
        if not character then continue end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end
        local targetPart = character:FindFirstChild(Config.AimbotHitpart)
            or character:FindFirstChild("HumanoidRootPart")
        if not targetPart then continue end
        local screenPos, onScreen, depth = W2V(targetPart.Position)
        if not onScreen or depth < 0 then continue end
        local dist = (screenPos - center).Magnitude
        if dist < Config.AimbotFOV and dist < closestDist then
            closestDist = dist
            closestPart = targetPart
        end
    end

    return closestPart
end

-- ============================================================
-- MOVEMENT: keep speed/jump applied on character respawn
-- ============================================================
local function ApplyMovement(character)
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if Config.SpeedEnabled then hum.WalkSpeed = Config.WalkSpeed end
    if Config.JumpEnabled  then hum.JumpPower  = Config.JumpPower  end
end

-- ============================================================
-- PLAYER LIFECYCLE
-- ============================================================
local function OnPlayerAdded(player)
    BuildESP(player)
    player.CharacterAdded:Connect(function(char)
        task.wait(0.1)
        if player == LocalPlayer then ApplyMovement(char) end
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then OnPlayerAdded(p)
    else
        p.CharacterAdded:Connect(function(char)
            task.wait(0.1)
            ApplyMovement(char)
        end)
    end
end

Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then OnPlayerAdded(p) end
end)
Players.PlayerRemoving:Connect(RemoveESP)

-- ============================================================
-- RENDER LOOP
-- ============================================================
local lastDt = 0
RunService.RenderStepped:Connect(function(dt)
    lastDt = dt

    for player, esp in pairs(ESPObjects) do
        UpdateESP(player, esp)
    end

    -- Crosshair
    UpdateCrosshair(dt)

    -- FOV circle
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    if Config.ShowFOVCircle and Config.AimbotEnabled then
        FOVCircle.Position = center
        FOVCircle.Radius   = Config.AimbotFOV
        FOVCircle.Color    = Config.FOVRainbow and GetRainbow() or Config.FOVColor
        FOVCircle.Visible  = true
    else
        FOVCircle.Visible = false
    end

    -- Aimbot
    if Config.AimbotEnabled and Config.AimbotActive then
        local targetPart = GetClosestTarget()
        if targetPart then
            local targetPos, onScreen = W2V(targetPart.Position)
            if onScreen then
                if IsMobile then
                    local char = LocalPlayer.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if root then
                        local currentCF = Camera.CFrame
                        local goalCF    = CFrame.lookAt(currentCF.Position, targetPart.Position)
                        Camera.CFrame   = currentCF:Lerp(goalCF, 1 - Config.AimbotSmoothing)
                    end
                else
                    local cur      = UserInputService:GetMouseLocation()
                    local smoothed = cur:Lerp(targetPos, 1 - Config.AimbotSmoothing)
                    mousemoverel(smoothed.X - cur.X, smoothed.Y - cur.Y)
                end
            end
        end
    end

    -- Keep movement applied every frame (handles games that reset it)
    local char = LocalPlayer.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if Config.SpeedEnabled then hum.WalkSpeed = Config.WalkSpeed end
        if Config.JumpEnabled  then hum.JumpPower  = Config.JumpPower  end
    end
end)

print("[ESP + Aimbot + Movement + Crosshair] Loaded")