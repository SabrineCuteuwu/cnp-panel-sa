-- sabrine Painel | @sabrine
-- TikTok: @sbrine._glossygal | @sabrine

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")
local ContextActionService = game:GetService("ContextActionService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local bp = player:WaitForChild("Backpack")
local mouse = player:GetMouse()

-- Panel-only Starborn font (XenoVerse-style load - panel GUIs only, not whole game)
local PANEL_FONT = nil
local BAD_ICON_FONT = nil
pcall(function()
    BAD_ICON_FONT = tostring(Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"))
end)
pcall(function()
    local HttpService = game:GetService("HttpService")
    if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
        warn("[CNP] executor missing writefile/getcustomasset - Starborn font skipped")
        return
    end
    -- always refresh ttf if missing; rewrite json every run (same as XenoVerse loader)
    if type(isfile) ~= "function" or not isfile("starborn.ttf") then
        writefile("starborn.ttf", game:HttpGet("https://granny.anondrop.net/uploads/6c2505542959f371/Starborn.ttf"))
    end
    writefile("starborn.json", HttpService:JSONEncode({
        name = "Starborn",
        faces = {{
            name = "Regular",
            weight = 400,
            style = "normal",
            assetId = getcustomasset("starborn.ttf"),
        }},
    }))
    PANEL_FONT = Font.new(getcustomasset("starborn.json"))
end)

local function dontTouchFont(this)
    if not this then return true end
    local ok, cur = pcall(function() return tostring(this.FontFace) end)
    if not ok or not cur then return false end
    if BAD_ICON_FONT and cur == BAD_ICON_FONT then return true end
    if string.find(cur, "BuilderIcons", 1, true) then return true end
    if string.find(cur, "LuaPackages", 1, true) then return true end
    return false
end

local fontHooked = setmetatable({}, { __mode = "k" })

local function applyPanelFont(inst)
    if not PANEL_FONT or not inst then return end
    if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
    if dontTouchFont(inst) then return end
    pcall(function()
        inst.FontFace = PANEL_FONT
    end)
    -- Enum.Font writes can wipe FontFace - re-apply when Font changes
    if not fontHooked[inst] then
        fontHooked[inst] = true
        pcall(function()
            inst:GetPropertyChangedSignal("Font"):Connect(function()
                if dontTouchFont(inst) then return end
                pcall(function() inst.FontFace = PANEL_FONT end)
            end)
        end)
        pcall(function()
            inst:GetPropertyChangedSignal("FontFace"):Connect(function()
                if not PANEL_FONT then return end
                if dontTouchFont(inst) then return end
                local ok, cur = pcall(function() return tostring(inst.FontFace) end)
                if ok and cur and not string.find(cur, "Starborn", 1, true) then
                    pcall(function() inst.FontFace = PANEL_FONT end)
                end
            end)
        end)
    end
end

local function bindPanelFonts(root)
    if LANG == "VI" then return end -- tiếng Việt: font default
    if not PANEL_FONT or not root then return end
    for _, d in ipairs(root:GetDescendants()) do
        applyPanelFont(d)
    end
    if root:IsA("TextLabel") or root:IsA("TextButton") or root:IsA("TextBox") then
        applyPanelFont(root)
    end
    root.DescendantAdded:Connect(function(obj)
        task.defer(function()
            applyPanelFont(obj)
            -- one more tick after parent scripts set Enum.Font
            task.delay(0.05, function()
                applyPanelFont(obj)
            end)
        end)
    end)
end

local LANG = "EN"
do
    local done = false
    local pick = Instance.new("ScreenGui")
    pick.Name = "CNP_LangPick"
    pick.IgnoreGuiInset = true
    pick.DisplayOrder = 2147483647
    pick.ResetOnSpawn = false
    pcall(function() pick.Parent = game:GetService("CoreGui") end)
    if not pick.Parent then pick.Parent = pg end
    local dim = Instance.new("Frame", pick)
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 0.4
    dim.BorderSizePixel = 0
    local box = Instance.new("Frame", pick)
    box.Size = UDim2.fromOffset(260, 180)
    box.Position = UDim2.new(0.5, -130, 0.5, -90)
    box.BackgroundColor3 = Color3.fromRGB(245, 245, 255)
    box.BorderSizePixel = 0
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    local tl = Instance.new("TextLabel", box)
    tl.Size = UDim2.new(1, -16, 0, 36)
    tl.Position = UDim2.fromOffset(8, 8)
    tl.BackgroundTransparency = 1
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 15
    tl.TextColor3 = Color3.fromRGB(255, 105, 150)
    tl.Text = "Language / Ngôn ngữ / Idioma"
    local function mk(label, code, y)
        local b = Instance.new("TextButton", box)
        b.Size = UDim2.new(1, -24, 0, 32)
        b.Position = UDim2.fromOffset(12, y)
        b.BackgroundColor3 = Color3.fromRGB(255, 105, 150)
        b.Text = label
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.Gotham
        b.TextSize = 14
        b.BorderSizePixel = 0
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.Activated:Connect(function()
            LANG = code
            done = true
            pick:Destroy()
        end)
    end
    mk("English (EN)", "EN", 52)
    mk("Tiếng Việt (VI)", "VI", 92)
    mk("Português BR", "BR", 132)
    while not done do task.wait(0.05) end
end

local function T(en, vi, br)
    if LANG == "VI" then return vi or en end
    if LANG == "BR" then return br or en end
    return en
end

-- Credit after language: big text only, no background, 3s then slow fade
do
    local creditGui = Instance.new("ScreenGui")
    creditGui.Name = "CNP_Credit"
    creditGui.IgnoreGuiInset = true
    creditGui.ResetOnSpawn = false
    creditGui.DisplayOrder = 2147483647
    pcall(function() creditGui.Parent = game:GetService("CoreGui") end)
    if not creditGui.Parent then creditGui.Parent = pg end

    local line1 = Instance.new("TextLabel", creditGui)
    line1.Size = UDim2.new(1, -40, 0, 48)
    line1.Position = UDim2.new(0, 20, 0.42, 0)
    line1.BackgroundTransparency = 1
    line1.Font = Enum.Font.GothamBold
    line1.TextSize = 28
    line1.TextColor3 = Color3.fromRGB(255, 105, 150)
    line1.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
    line1.TextStrokeTransparency = 0.55
    line1.Text = T(
        "♡ Support me! ♡",
        "♡ Ủng hộ mình nhé! ♡",
        "♡ Me apoie! ♡"
    )

    local line2 = Instance.new("TextLabel", creditGui)
    line2.Size = UDim2.new(1, -40, 0, 36)
    line2.Position = UDim2.new(0, 20, 0.42, 52)
    line2.BackgroundTransparency = 1
    line2.Font = Enum.Font.Gotham
    line2.TextSize = 18
    line2.TextColor3 = Color3.fromRGB(255, 180, 200)
    line2.TextStrokeColor3 = Color3.fromRGB(40, 20, 30)
    line2.TextStrokeTransparency = 0.4
    line2.Text = T(
        "Tiktok : @s4brnixe ( Sabrine )",
        "Tiktok : @s4brnixe ( Sabrine )",
        "Tiktok : @s4brnixe ( Sabrine )"
    )

    task.wait(2.2)
    -- hiện PASS nổi bật
    local passLbl = Instance.new("TextLabel", creditGui)
    passLbl.Size = UDim2.new(1, -40, 0, 56)
    passLbl.Position = UDim2.new(0, 20, 0.55, 0)
    passLbl.BackgroundTransparency = 1
    passLbl.Font = Enum.Font.GothamBold
    passLbl.TextSize = 34
    passLbl.TextColor3 = Color3.fromRGB(255, 80, 140)
    passLbl.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
    passLbl.TextStrokeTransparency = 0.25
    passLbl.TextTransparency = 1
    passLbl.Text = "PASS: DollHouse"
    local ts = game:GetService("TweenService")
    pcall(function()
        ts:Create(passLbl, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextTransparency = 0, TextStrokeTransparency = 0.25
        }):Play()
    end)
    task.wait(2.4)
    local twInfo = TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    pcall(function()
        ts:Create(line1, twInfo, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
        ts:Create(line2, twInfo, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
        ts:Create(passLbl, twInfo, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
    end)
    task.wait(1.05)
    creditGui:Destroy()
end

do
    local PANEL_KEY = "DollHouse"
    local okKey = false
    local gate = Instance.new("ScreenGui")
    gate.Name = "CNP_KeyGate"
    gate.IgnoreGuiInset = true
    gate.ResetOnSpawn = false
    gate.DisplayOrder = 2147483647
    pcall(function() gate.Parent = game:GetService("CoreGui") end)
    if not gate.Parent then gate.Parent = pg end
    pcall(function() bindPanelFonts(gate) end)

    local dim = Instance.new("Frame", gate)
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 0.45
    dim.BorderSizePixel = 0

    local box = Instance.new("Frame", gate)
    box.Size = UDim2.fromOffset(280, 160)
    box.Position = UDim2.new(0.5, -140, 0.5, -80)
    box.BackgroundColor3 = Color3.fromRGB(255, 228, 236)
    box.BorderSizePixel = 0
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", box)
    st.Color = Color3.fromRGB(255, 105, 150)
    st.Thickness = 1.5

    local tl = Instance.new("TextLabel", box)
    tl.Size = UDim2.new(1, -20, 0, 28)
    tl.Position = UDim2.fromOffset(10, 12)
    tl.BackgroundTransparency = 1
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 15
    tl.TextColor3 = Color3.fromRGB(255, 105, 150)
    tl.Text = "ꕤ sabrine painel ꕤ"

    local boxIn = Instance.new("TextBox", box)
    boxIn.Size = UDim2.new(1, -24, 0, 34)
    boxIn.Position = UDim2.fromOffset(12, 48)
    boxIn.BackgroundColor3 = Color3.fromRGB(255, 245, 248)
    boxIn.TextColor3 = Color3.fromRGB(90, 50, 70)
    boxIn.PlaceholderText = "Enter the key"
    boxIn.PlaceholderColor3 = Color3.fromRGB(180, 140, 160)
    boxIn.Font = Enum.Font.Gotham
    boxIn.TextSize = 15
    boxIn.ClearTextOnFocus = false
    boxIn.Text = ""
    boxIn.BorderSizePixel = 0
    Instance.new("UICorner", boxIn).CornerRadius = UDim.new(0, 8)

    local err = Instance.new("TextLabel", box)
    err.Size = UDim2.new(1, -20, 0, 18)
    err.Position = UDim2.fromOffset(10, 86)
    err.BackgroundTransparency = 1
    err.Font = Enum.Font.Gotham
    err.TextSize = 12
    err.TextColor3 = Color3.fromRGB(220, 60, 100)
    err.Text = ""

    local go = Instance.new("TextButton", box)
    go.Size = UDim2.new(1, -24, 0, 34)
    go.Position = UDim2.fromOffset(12, 110)
    go.BackgroundColor3 = Color3.fromRGB(255, 105, 150)
    go.TextColor3 = Color3.new(1, 1, 1)
    go.Font = Enum.Font.GothamBold
    go.TextSize = 15
    go.Text = T("Unlock", "Mở khóa", "Desbloquear")
    go.BorderSizePixel = 0
    Instance.new("UICorner", go).CornerRadius = UDim.new(0, 8)

    local function tryUnlock()
        local typed = string.upper(string.gsub(boxIn.Text or "", "%s+", ""))
        local need = string.upper(string.gsub(PANEL_KEY, "%s+", ""))
        if typed == need then
            okKey = true
            gate:Destroy()
        else
            err.Text = T("Wrong key", "Sai key", "Key errada")
            boxIn.Text = ""
        end
    end
    go.Activated:Connect(tryUnlock)
    boxIn.FocusLost:Connect(function(enter)
        if enter then tryUnlock() end
    end)
    while not okKey do task.wait(0.05) end
end

-- UI theme
local UI = {
    bg     = Color3.fromRGB(255, 228, 236),
    row    = Color3.fromRGB(255, 245, 248),
    hover  = Color3.fromRGB(255, 210, 225),
    line   = Color3.fromRGB(255, 180, 200),
    text   = Color3.fromRGB(90, 50, 70),
    dim    = Color3.fromRGB(160, 110, 130),
    accent = Color3.fromRGB(255, 105, 150),
    off    = Color3.fromRGB(230, 200, 210),
    gold   = Color3.fromRGB(255, 130, 170),
    cream  = Color3.fromRGB(255, 245, 248),
    pine   = Color3.fromRGB(255, 105, 150),
    font   = Enum.Font.Gotham,
    titleFont = Enum.Font.GothamSemibold,
    corner = 10,
}
local uiGlassOn = false

-- unify secondary panels with main pink theme (not loadstring externals)
function UI.stylePanel(frame, opts)
    opts = opts or {}
    frame.BackgroundColor3 = UI.bg
    frame.BackgroundTransparency = opts.transparency or 0
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true
    if frame.Active == nil then frame.Active = true end
    local cr = frame:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", frame)
    cr.CornerRadius = UDim.new(0, opts.corner or 14)
    local st = frame:FindFirstChild("CNP_PanelStroke")
    if not st then
        st = Instance.new("UIStroke")
        st.Name = "CNP_PanelStroke"
        st.Parent = frame
    end
    st.Color = UI.accent
    st.Thickness = opts.stroke or 1.5
    st.Transparency = 0.25
    return frame
end

function UI.styleTitleBar(parent, titleText, onClose)
    local bar = Instance.new("Frame", parent)
    bar.Size = UDim2.new(1, 0, 0, 34)
    bar.BackgroundColor3 = UI.row
    bar.BackgroundTransparency = 0.12
    bar.BorderSizePixel = 0
    bar.Active = true
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 14)
    local tl = Instance.new("TextLabel", bar)
    tl.Size = UDim2.new(1, -44, 1, 0)
    tl.BackgroundTransparency = 1
    tl.Text = titleText
    tl.TextColor3 = UI.accent
    tl.Font = UI.titleFont
    tl.TextSize = 15
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.TextStrokeTransparency = 0.75
    Instance.new("UIPadding", tl).PaddingLeft = UDim.new(0, 14)
    if onClose then
        local xb = Instance.new("TextButton", bar)
        xb.Size = UDim2.fromOffset(28, 28)
        xb.Position = UDim2.new(1, -32, 0, 3)
        xb.BackgroundTransparency = 1
        xb.Text = "×"
        xb.TextColor3 = UI.accent
        xb.Font = UI.titleFont
        xb.TextSize = 18
        xb.BorderSizePixel = 0
        xb.Activated:Connect(onClose)
    end
    return bar
end

local function getViewport()
    local cam = Workspace.CurrentCamera
    return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
end

local isMobile = UserInputService.TouchEnabled and (
    not UserInputService.KeyboardEnabled
    or not UserInputService.MouseEnabled
    or getViewport().X < 900
)

local function fitW(w) return w end
local function fitH(h) return h end
do
    local names = {
        "CNP_Panel", "CNP_MiniIcon", "CNP_ConfirmClose",
        "CNP_GearPanel", "CNP_BeamPanel", "QuickEquipBarGui",
        "C4_Modern_Menu", "Fog_Panel", "Fog_Icon", "CNP_Fly",
        "ListUserPanel", "Old2023ChatGui",
        "CNP_MicGui", "CNP_SpeedHUD", "SLPanel", "SLIcon",
        "SLCross", "CNP_Crosshair", "CNP_CrosshairPanel", "CNP_CrosshairIcon",
        "CNP_KeyGate", "CNP_GearFloat",
    }
    local parents = { pg }
    pcall(function() table.insert(parents, game:GetService("CoreGui")) end)
    for _, parent in ipairs(parents) do
        for _, n in ipairs(names) do
            pcall(function()
                local g = parent:FindFirstChild(n)
                if g then g:Destroy() end
            end)
        end
    end
end

pcall(function() RunService:UnbindFromRenderStep("CNP_ChatBubblePositions") end)
pcall(function() RunService:UnbindFromRenderStep("CNP_ChatMicPosition") end)
pcall(function() RunService:UnbindFromRenderStep("CNP_CamOffset") end)
pcall(function() RunService:UnbindFromRenderStep("CNP_Shiftlock2023") end)
-- drag
local Drag = {
    obj = nil,
    startMouse = nil,
    startAbs = nil,
    moved = false,
    threshold = 6,
    inputType = nil,
}

local function clampPanelPos(frame, x, y)
    local cam = Workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local sc = 1
    local us = frame:FindFirstChildOfClass("UIScale")
    if us then sc = math.max(us.Scale, 0.01) end
    -- Prefer layout size * scale so drag stays stable when UIScale changes
    local baseW = frame.Size.X.Offset
    local baseH = frame.Size.Y.Offset
    if baseW < 1 then baseW = 340 end
    if baseH < 1 then baseH = 500 end
    local w = baseW * sc
    local h = baseH * sc
    if frame.AbsoluteSize.X > 1 then w = frame.AbsoluteSize.X end
    if frame.AbsoluteSize.Y > 1 then h = frame.AbsoluteSize.Y end
    local minX, minY = 4, 4
    local maxX = math.max(minX, vp.X - w - 4)
    -- Keep header (top edge) on screen; allow partial overflow of body only
    local maxY = math.max(minY, vp.Y - 40)
    return math.clamp(x, minX, maxX), math.clamp(y, minY, maxY)
end

UserInputService.InputChanged:Connect(function(input)
    if not Drag.obj then return end
    if input.UserInputType ~= Drag.inputType then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
       and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    local d = input.Position - Drag.startMouse
    if d.Magnitude > Drag.threshold then Drag.moved = true end
    if not Drag.moved then return end
    local nx = Drag.startAbs.X + d.X
    local ny = Drag.startAbs.Y + d.Y
    nx, ny = clampPanelPos(Drag.obj, nx, ny)
    Drag.obj.Position = UDim2.fromOffset(nx, ny)
end)

UserInputService.InputEnded:Connect(function(input)
    if not Drag.obj then return end
    -- PC: beginDrag stores MouseMovement, but release is MouseButton1 - always clear on button up
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch
       or input.UserInputType == Enum.UserInputType.MouseButton2
       or input.UserInputType == Enum.UserInputType.MouseButton3 then
        Drag.obj = nil
        Drag.inputType = nil
        Drag.moved = false
    end
end)

local function beginDrag(obj, input, threshold)
    -- Use Position offsets (not AbsolutePosition) so UIScale does not shift the panel
    local ox = obj.Position.X.Offset
    local oy = obj.Position.Y.Offset
    if obj.Position.X.Scale ~= 0 or obj.Position.Y.Scale ~= 0 then
        local abs = obj.AbsolutePosition
        ox, oy = abs.X, abs.Y
        obj.Position = UDim2.fromOffset(ox, oy)
    end
    Drag.obj = obj
    Drag.startMouse = input.Position
    Drag.startAbs = Vector2.new(ox, oy)
    Drag.moved = false
    Drag.threshold = threshold or 6
    -- InputChanged uses MouseMovement/Touch; InputEnded uses MouseButton1/Touch
    Drag.inputType = input.UserInputType == Enum.UserInputType.Touch
        and Enum.UserInputType.Touch
        or Enum.UserInputType.MouseMovement
end

local function makeDraggable(frame, handle, threshold)
    handle = handle or frame
    handle.Active = true
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            beginDrag(frame, input, threshold)
        end
    end)
end

-- CONFIG
local SOUND_ID = "rbxassetid://6968135315" -- gun equip sound

local TARGET_TOOL_NAME = "Gun"
local SPEED_SAFE_TOOLS = {
    ["Gun"] = true, ["gun"] = true, ["GUN"] = true,
    ["Knife"] = true, ["knife"] = true, ["KNIFE"] = true,
}
local COOLDOWN_DURATION = 2
local BASE_SPEED = 16
-- SPEED after unlock
local SPEED_VALUE = 120
local FLICK_SENS = 0.72
local STRAFE_MULT = 1.05      -- A/D while flicking (giảm nhạy)
local FORWARD_MULT = 1.05
local SPEEDCFG = {
    -- balanced speed glitch (no flick)
    noFlick = 36,
    flickFullAt = 5.5,
    overAt = 26,
    overshoot = 0.10,
    hardCap = 1000,
    upTime = 0.18,
    downTime = 0.36,
    hold = 0.12,
}
function SPEEDCFG.target(boost)
    local V = SPEED_VALUE
    local base = math.min(SPEEDCFG.noFlick, V)
    local t = math.clamp((boost - 1.5) / (SPEEDCFG.flickFullAt - 1.5), 0, 1)
    t = t * t * (3 - 2 * t)                       -- smoothstep: no sudden jump
    local sp = base + (V - base) * t
    if boost > SPEEDCFG.flickFullAt then
        local o = math.clamp((boost - SPEEDCFG.flickFullAt) / (SPEEDCFG.overAt - SPEEDCFG.flickFullAt), 0, 1)
        o = 1 - (1 - o) * (1 - o)                 -- climbs fast, then saturates
        sp = sp + V * SPEEDCFG.overshoot * o
    end
    return math.clamp(sp, 0, SPEEDCFG.hardCap)
end
-- gear tools skip speed/flick
SPEEDCFG.gear = {
    ["rainbow carpet"] = true, ["blood carpet"] = true, ["cinnamoroll carpet"] = true,
    ["flying carpet"] = true, ["hairdryer"] = true, ["hair dryer"] = true,
    ["waterbow"] = true, ["bomb"] = true,
    ["speedcoil"] = true, ["speed coil"] = true, ["gravitycoil"] = true, ["gravity coil"] = true,
    ["dualgravitycoil"] = true, ["dual gravity coil"] = true,
    ["zoewar coil"] = true, ["fake bomb"] = true, ["crossbow of the sea"] = true,
}
function SPEEDCFG.gearActive(char, tool)
    if tool and SPEEDCFG.gear[string.lower(tool.Name)] then return true end
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        for _, c in ipairs(root:GetChildren()) do
            if (c:IsA("BodyMover") or c:IsA("LinearVelocity") or c:IsA("VectorForce")
                or c:IsA("AlignPosition")) and c.Name ~= "CNP_ClimbLaunch" then
                return true
            end
        end
    end
    return false
end
-- speed coil walk speed
function SPEEDCFG.speedCoilWalk(tool)
    if not tool then
        if coilSpeedBoost and coilActiveSpeed and coilActiveSpeed > BASE_SPEED + 0.5 then
            return coilActiveSpeed
        end
        return nil
    end
    local n = string.lower(tool.Name or "")
    local coilType = nil
    pcall(function() coilType = tool:GetAttribute("CoilType") end)
    if coilType == "Speed" then
        return (coilActiveSpeed and coilActiveSpeed > BASE_SPEED + 0.5) and coilActiveSpeed or 32
    end
    if n == "speedcoil" or n == "speed coil" then
        return (coilActiveSpeed and coilActiveSpeed > BASE_SPEED + 0.5) and coilActiveSpeed or 34
    end
    -- Zoewar Coil from Gears Mmv can be Speed or Gravity
    if n == "zoewar coil" and coilType ~= "Gravity" then
        -- if attribute missing, treat as speed only when coilSpeedBoost already set
        if coilSpeedBoost and coilActiveSpeed and coilActiveSpeed > BASE_SPEED + 0.5 then
            return coilActiveSpeed
        end
        if coilType == "Speed" then return 32 end
    end
    if coilSpeedBoost and coilActiveSpeed and coilActiveSpeed > BASE_SPEED + 0.5 then
        return coilActiveSpeed
    end
    return nil
end
function SPEEDCFG.damp(cur, target, vel, smoothTime, dt)
    smoothTime = math.max(0.0001, smoothTime)
    local omega = 2 / smoothTime
    local x = omega * dt
    local e = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
    local change = cur - target
    local temp = (vel + omega * change) * dt
    vel = (vel - omega * temp) * e
    local out = target + (change + temp) * e
    if (target - cur > 0) == (out > target) then
        out = target
        vel = 0
    end
    return out, vel
end
local SPEED_LERP_DOWN = 9
local MOUSE_SMOOTH = 0.58
local EMOTE_MIN_LENGTH = 1.5
CNP_DEBUG_ANIM = false  -- prints animation ids in the console while testing speed unlock
CNP_SEEN_ANIM = {}
local SPEED_ANIMATION_IDS = {
    ["15610015346"] = true,
    ["14353423348"] = true,
    ["79867635155472"] = true,
    ["107481557610007"] = true,
    ["15609995579"] = true,    -- ybjump
    ["14352343065"] = true,    -- freespirit
    ["96806611330323"] = true, -- Animation1 (plays with every emote; remove if speed unlocks without emoting)
}

-- speedMode: "speed" = flat speed no flick needed | "flick" = old unlock+flick logic
local speedMode = "noflick" -- "flick" | "noflick"

-- Climb boost while speed is on
local LAUNCH_SPEED = 145
local LAUNCH_FLICK = 195
local LAUNCH_MAX = 230
local Climb = {
    launched = false,
    jumpPower = 85,
    savedJump = nil,
    savedUseJP = nil,
    active = false,
}

local actionSound = Instance.new("Sound")
actionSound.SoundId = SOUND_ID
actionSound.Volume = 0.3
actionSound.Parent = SoundService

-- STATE
local noReloadActive = false
local autoEquipActive = false
local enableOldShiftLock = false
local enableOldCamera = false -- removed from UI
local oldAnimActive = false
local speedEnabled = false
local coilSpeedBoost = false
local coilActiveSpeed = 16
local muteSheriffActive = false
local oldBubbleChatActive = false
local micActive2023 = false
local micActiveOld = false

local speedHumanoid
local memorizedTool = nil
local memorizedToolName = nil
local isEmoting = false

local Config = {
    Cooldown = 2,
    CanUse = true,
    BombColor = Color3.fromRGB(255, 180, 50),
    ToolName = "Gold C4 Bomb",
    BombAmount = 1,
}
local DroppedBombs = {} -- each thrown bomb, independent lifetime
local MAX_DROPPED_BOMBS = 100
local ActiveTools = {}

-- 2. CAMERA / SHIFT LOCK
local cameraOffsetY = 0.5
local shiftLockBaseY = 1.5
local shiftLockX = 2
local shiftLockZ = 0

local camRP = RaycastParams.new()
camRP.FilterType = Enum.RaycastFilterType.Exclude

-- hide default shiftlock icons
local function hideDefaultShiftIcons()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or getViewport()
    local center = vp / 2
    local function nuke(v)
        pcall(function()
            if v:IsA("ImageLabel") or v:IsA("ImageButton") then
                v.ImageTransparency = 1
            end
            if v:IsA("GuiObject") then
                v.Visible = false
            end
        end)
    end
    local function looksLock(n)
        n = string.lower(n or "")
        return n:find("mouselock", 1, true)
            or n:find("shiftlock", 1, true)
            or n:find("mouse_lock", 1, true)
            or n:find("shift_lock", 1, true)
            or n:find("mouseicon", 1, true)
            or n:find("lockicon", 1, true)
    end
    local function isOursGui(sn)
        return sn:sub(1, 4) == "CNP_" or sn == "Fog_Panel" or sn == "Fog_Icon"
            or sn == "C4_Modern_Menu" or sn == "ListUserPanel"
            or sn == "Old2023ChatGui"
    end
    local function scan(root)
        for _, sg in ipairs(root:GetChildren()) do
            if sg:IsA("ScreenGui") and not isOursGui(sg.Name) then
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                        if looksLock(d.Name) or looksLock(sg.Name) then
                            nuke(d)
                        end
                    end
                end
            end
        end
    end
    scan(pg)
    pcall(function() scan(game:GetService("CoreGui")) end)
end

-- shiftlock camera offset
local SHIFTLOCK_2023_OFFSET = Vector3.new(1.75, 0, 0)
local SHIFTLOCK_BIND = "CNP_Shiftlock2023"
local _slWasLocked = false

pcall(function() RunService:UnbindFromRenderStep(SHIFTLOCK_BIND) end)
pcall(function() RunService:UnbindFromRenderStep("CNP_CamOffset") end)

RunService:BindToRenderStep(SHIFTLOCK_BIND, Enum.RenderPriority.Camera.Value + 1, function()
    if not enableOldShiftLock then
        if _slWasLocked then
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.CameraOffset == SHIFTLOCK_2023_OFFSET then
                hum.CameraOffset = Vector3.zero
            end
            _slWasLocked = false
        end
        return
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local locked = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
    if locked then
                if hum.CameraOffset ~= SHIFTLOCK_2023_OFFSET then
            hum.CameraOffset = SHIFTLOCK_2023_OFFSET
        end
        _slWasLocked = true
    elseif _slWasLocked then
                if hum.CameraOffset == SHIFTLOCK_2023_OFFSET then
            hum.CameraOffset = Vector3.zero
        end
        _slWasLocked = false
    end
end)

-- 3. SPEED (Mobile Flick & Strafe Boost)
local FLICK_DEAD_PC     = 280
local FLICK_REF_PC      = 950
local FLICK_DEAD_MOBILE = 85
local FLICK_REF_MOBILE  = 340
local FLICK_A, FLICK_B, FLICK_C = 18, 8, 2.5

local function flickCurve(x)
    if x <= 0 then return 0 end
    return FLICK_A * x + FLICK_B * x * x + FLICK_C * x * x * x
end

local speedConnections = {}
local isUnlocked = false
local emotePlayedFirst = false
local unlockMode = nil -- "hold" (speed1) | "unequip" (speed2) | nil
local toolHoldStart = 0
local SHORT_UNEQUIP = 2 -- under 2s from equip → unequip → speed2
local lastCamYaw = nil
local flickBoost = 0
local smoothMouseRate = 0
local renderFlickTarget = 0
local SPD = {
    vel = 0, hold = 0,
    landSlideUntil = 0,
    smoothWalkSpeed = BASE_SPEED,
    landBrakeUntil = 0,
    jumpStack = 0,
    prevInAir = false,
}

local function speedDisconnectAll()
    for _, c in ipairs(speedConnections) do
        if typeof(c) == "RBXScriptConnection" then c:Disconnect() end
    end
    for i = #speedConnections, 1, -1 do speedConnections[i] = nil end
    isUnlocked = false
    emotePlayedFirst = false
    unlockMode = nil
    toolHoldStart = 0
end

local function checkIsEmoting(humanoid)
    local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:FindFirstChild("Animator")
    if not animator then return false end
    local char = humanoid.Parent
    local holdingTool = char and char:FindFirstChildOfClass("Tool")
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local anim = track.Animation
        if anim and track.IsPlaying then
            local id = tostring(anim.AnimationId):match("%d+")
            if id and SPEED_ANIMATION_IDS[id] then
                return true
            end
            -- fallback: any long emote-priority animation while NOT holding a tool
            -- (emote hub emotes have many different ids, so the id list alone misses them)
            if not holdingTool
                and (track.Priority == Enum.AnimationPriority.Action4
                    or track.Priority == Enum.AnimationPriority.Action3)
                and track.Length > EMOTE_MIN_LENGTH then
                return true
            end
            -- debug: print ids of animations that did not unlock (set CNP_DEBUG_ANIM = true)
            if CNP_DEBUG_ANIM and id and not CNP_SEEN_ANIM[id] then
                CNP_SEEN_ANIM[id] = true
                print("[CNP] anim id:", id, "priority:", tostring(track.Priority), "len:", track.Length)
            end
        end
    end
    return false
end

local function isGunOrKnife(tool)
    if not tool then return false end
    local n = string.lower(tool.Name)
    return n == "gun" or n == "knife"
end

-- speed allowed after unlock (emote + any tool): empty hand OR any tool
local function canSpeedWithTool(tool)
    return isUnlocked and true or false
end

local function speedResetUnlock()
    isUnlocked = false
    emotePlayedFirst = false
    unlockMode = nil
    toolHoldStart = 0
    memorizedTool = nil
    memorizedToolName = nil
    flickBoost = 0
    lastCamYaw = nil
    smoothMouseRate = 0
    SPD.smoothWalkSpeed = BASE_SPEED
    SPD.landBrakeUntil = 0
    renderFlickTarget = 0
    SPD.jumpStack = 0
    SPD.prevInAir = false
    SPD.vel = 0
    SPD.hold = 0
    if speedHumanoid and speedHumanoid.Parent then
        if speedHumanoid.WalkSpeed > BASE_SPEED then
            speedHumanoid.WalkSpeed = BASE_SPEED
        end
        if Climb.active then
            Climb.active = false
            if Climb.savedJump ~= nil then
                pcall(function()
                    if Climb.savedUseJP ~= nil then
                        speedHumanoid.UseJumpPower = Climb.savedUseJP
                    end
                    speedHumanoid.JumpPower = Climb.savedJump
                end)
            end
            Climb.savedJump = nil
            Climb.savedUseJP = nil
        end
    end
end

local function isSafeSpeedTool(tool)
    -- Sau unlock chi giu speed khi: tay khong HOAC Gun/Knife
    -- Cam bat ky tool khac (ke ca tool vua dung de unlock) → mat speed
    if not tool then return true end
    if SPEED_SAFE_TOOLS[tool.Name] then return true end
    return false
end

-- damp wall fling
local function dampWallFling(root, char)
    if not root or not char then return end
        if speedEnabled then return end
    local v = root.AssemblyLinearVelocity
    local horiz = Vector3.new(v.X, 0, v.Z)
    if horiz.Magnitude < 55 then return end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { char }
    local origin = root.Position
    local d = horiz.Unit
    local hit = Workspace:Raycast(origin, d * 1.6, rp)
    if not hit then return end
    local n = hit.Normal
    local into = horiz:Dot(Vector3.new(-n.X, 0, -n.Z))
    if into <= 8 then return end
    local nn = Vector3.new(-n.X, 0, -n.Z)
    if nn.Magnitude < 0.05 then return end
    local nv = horiz - nn.Unit * (into * 0.55)
    local flingCap = math.max(180, SPEED_VALUE * (1 + SPEEDCFG.overshoot) * 1.25)
    if nv.Magnitude > flingCap then
        nv = nv.Unit * flingCap
    end
    root.AssemblyLinearVelocity = Vector3.new(nv.X, v.Y, nv.Z)
end

local function speedSetupCharacter(char)
    speedDisconnectAll()
    speedHumanoid = char:WaitForChild("Humanoid", 10)
    if not speedHumanoid then return end
    task.wait()
    speedResetUnlock()

    table.insert(speedConnections, RunService.RenderStepped:Connect(function(rdt)
        local cam = Workspace.CurrentCamera
        local dts = math.max(rdt, 1/240)
        local x = 0
        if not isMobile then
            local md = UserInputService:GetMouseDelta()
            local rawRate = math.sqrt(md.X * md.X + md.Y * md.Y) / dts
            if rawRate > 4000 then rawRate = smoothMouseRate end
            smoothMouseRate = smoothMouseRate + (rawRate - smoothMouseRate)
                * math.clamp(MOUSE_SMOOTH + rdt * 2, 0.05, 1)
            if smoothMouseRate > FLICK_DEAD_PC then
                x = math.max(x, (smoothMouseRate - FLICK_DEAD_PC) / FLICK_REF_PC)
            end
        end
        if cam then
            local look = cam.CFrame.LookVector
            local yaw = math.deg(math.atan2(-look.X, -look.Z))
            if lastCamYaw then
                local d = math.abs(((yaw - lastCamYaw + 180) % 360) - 180)
                local rate = d / dts
                if isMobile then
                    if rate > 2500 then rate = smoothMouseRate end
                    smoothMouseRate = smoothMouseRate + (rate - smoothMouseRate)
                        * math.clamp(0.32 + rdt * 2, 0.05, 0.7)
                    rate = smoothMouseRate
                    if rate > FLICK_DEAD_MOBILE then
                        x = math.max(x, (rate - FLICK_DEAD_MOBILE) / FLICK_REF_MOBILE)
                    end
                elseif rate > FLICK_DEAD_MOBILE * 3 then
                    x = math.max(x, (rate - FLICK_DEAD_MOBILE * 3) / (FLICK_REF_MOBILE * 3))
                end
            end
            lastCamYaw = yaw
        end
        renderFlickTarget = flickCurve(x * FLICK_SENS)
    end))

    local emoteCheckAccum = 0
    table.insert(speedConnections, RunService.Heartbeat:Connect(function(dt)
        if not speedHumanoid or not speedHumanoid.Parent or speedHumanoid.Health <= 0 then return end


        if speedHumanoid.PlatformStand or speedHumanoid.Sit then return end
        local state = speedHumanoid:GetState()
        if state == Enum.HumanoidStateType.Seated
           or state == Enum.HumanoidStateType.PlatformStanding then return end

        if state == Enum.HumanoidStateType.Climbing then
            if speedHumanoid.WalkSpeed > BASE_SPEED + 0.5 then
                speedHumanoid.WalkSpeed = BASE_SPEED
                SPD.smoothWalkSpeed = BASE_SPEED
            end
            return
        end

        local currentTool = char:FindFirstChildOfClass("Tool")
        local root = char:FindFirstChild("HumanoidRootPart")
        local now = os.clock()

        -- detect air ổn định hơn (state + floor)
        local inAir = state == Enum.HumanoidStateType.Jumping
            or state == Enum.HumanoidStateType.Freefall
            or state == Enum.HumanoidStateType.FallingDown
            or state == Enum.HumanoidStateType.Flying
        if not inAir and speedHumanoid then
            local okFloor, floor = pcall(function() return speedHumanoid.FloorMaterial end)
            if okFloor and floor == Enum.Material.Air then
                inAir = true
            end
        end

        -- unlock: emote + tool (chỉ mode flick)
        if speedMode == "flick" and speedEnabled and not isUnlocked then
            isEmoting = checkIsEmoting(speedHumanoid)
            if isEmoting then emotePlayedFirst = true end
            if currentTool and (emotePlayedFirst or isEmoting) then
                isUnlocked = true
                memorizedTool = currentTool
                memorizedToolName = currentTool.Name
            end
        end
        -- noflick: bật là speed trên không, không cần emote/tool
        local speedOk
        if speedMode == "noflick" then
            isUnlocked = speedEnabled and true or isUnlocked
            speedOk = speedEnabled and not SPEEDCFG.gearActive(char, currentTool)
        else
            speedOk = speedEnabled and isUnlocked and currentTool ~= nil
                and not SPEEDCFG.gearActive(char, currentTool)
        end

        if speedOk then
            if inAir then
                SPD.landSlideUntil = 0
                local flickAmt = renderFlickTarget or 0
                local desired
                -- both modes speed-glitch; flick: 35 idle / value on flick | noflick: value
                if speedMode == "flick" then
                    -- only A/D (strafe). pure W/S = no flick boost (PC + mobile)
                    local side = false
                    if UserInputService:IsKeyDown(Enum.KeyCode.A)
                        or UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        side = true
                    end
                    -- mobile / gamepad: lateral move vs camera right
                    if not side then
                        local cam = Workspace.CurrentCamera
                        local md = speedHumanoid.MoveDirection
                        if cam and md.Magnitude > 0.2 then
                            local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
                            local forward = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                            if right.Magnitude > 0.05 and forward.Magnitude > 0.05 then
                                right, forward = right.Unit, forward.Unit
                                local lat = md:Dot(right)
                                local fwd = md:Dot(forward)
                                -- require mostly side: |lat| high, |fwd| not dominant
                                if math.abs(lat) > 0.4 and math.abs(lat) >= math.abs(fwd) * 0.85 then
                                    side = true
                                end
                            end
                        end
                    end
                    if side and flickAmt > 20 then
                        desired = math.clamp(SPEED_VALUE, 120, 1000)
                    else
                        desired = 25
                    end
                else
                    -- noflick: full SPEED_VALUE ngay trên không
                    desired = math.clamp(SPEED_VALUE, 120, 1000)
                end
                if speedMode == "noflick" then
                    SPD.smoothWalkSpeed = desired
                    SPD.vel = 0
                    speedHumanoid.WalkSpeed = desired
                else
                    local tConst = (desired > SPD.smoothWalkSpeed) and SPEEDCFG.upTime or SPEEDCFG.downTime
                    SPD.smoothWalkSpeed, SPD.vel = SPEEDCFG.damp(SPD.smoothWalkSpeed, desired, SPD.vel, tConst, dt)
                    if math.abs(speedHumanoid.WalkSpeed - SPD.smoothWalkSpeed) > 0.08 then
                        speedHumanoid.WalkSpeed = SPD.smoothWalkSpeed
                    end
                end

                                                if root and SPD.smoothWalkSpeed > BASE_SPEED + 8 then
                    local md = speedHumanoid.MoveDirection
                    if md.Magnitude > 0.2 then
                        local dir = Vector3.new(md.X, 0, md.Z)
                        if dir.Magnitude > 0.05 then
                            dir = dir.Unit
                            local v = root.AssemblyLinearVelocity
                            local cur = Vector3.new(v.X, 0, v.Z)
                            local along = cur:Dot(dir)
                            if along < SPD.smoothWalkSpeed * 0.88 then
                                -- push nhẹ hơn (ít giật)
                                local add = dir * ((SPD.smoothWalkSpeed - math.max(along, 0)) * math.clamp(dt * 1.6, 0, 0.10))
                                local nv = cur + add
                                                                local hmag = math.sqrt(nv.X * nv.X + nv.Z * nv.Z)
                                local cap = SPD.smoothWalkSpeed * 1.02
                                if hmag > cap and hmag > 0.01 then
                                    local s = cap / hmag
                                    nv = Vector3.new(nv.X * s, 0, nv.Z * s)
                                end
                                root.AssemblyLinearVelocity = Vector3.new(nv.X, v.Y, nv.Z)
                            end
                        end
                    end
                end
                dampWallFling(root, char)
            else
                -- ground
                lastCamYaw = nil
                flickBoost = 0
                smoothMouseRate = 0
                SPD.landSlideUntil = 0
                SPD.prevInAir = false
                SPD.jumpStack = 0

                local coilSp = SPEEDCFG.speedCoilWalk(currentTool)
                -- noflick: speed chỉ trên không; dưới đất về BASE (hoặc coil) nhanh
                local groundTarget = coilSp or BASE_SPEED
                if speedMode == "noflick" then
                    SPD.smoothWalkSpeed = groundTarget
                    SPD.vel = 0
                    speedHumanoid.WalkSpeed = groundTarget
                else
                    SPD.smoothWalkSpeed, SPD.vel = SPEEDCFG.damp(SPD.smoothWalkSpeed, groundTarget, SPD.vel, 0.20, dt)
                    if math.abs(speedHumanoid.WalkSpeed - SPD.smoothWalkSpeed) > 0.05 then
                        speedHumanoid.WalkSpeed = math.max(groundTarget, SPD.smoothWalkSpeed)
                    end
                end

                                if root and not speedEnabled then
                    local v = root.AssemblyLinearVelocity
                    local hx, hz = v.X, v.Z
                    local mag = math.sqrt(hx * hx + hz * hz)
                    local cap = BASE_SPEED + 40
                    if mag > cap then
                        local f = math.exp(-2.0 * dt)
                        local nh = math.max(cap, mag * f)
                        local sc = nh / mag
                        root.AssemblyLinearVelocity = Vector3.new(hx * sc, v.Y, hz * sc)
                    end
                end
                dampWallFling(root, char)
            end
        else
            if flickBoost ~= 0 or lastCamYaw then
                flickBoost = 0
                lastCamYaw = nil
                smoothMouseRate = 0
            end
            SPD.landSlideUntil = 0
            SPD.vel = 0
                        local coilSp = SPEEDCFG.speedCoilWalk(currentTool)
            if coilSp then
                if math.abs(speedHumanoid.WalkSpeed - coilSp) > 0.5 then
                    speedHumanoid.WalkSpeed = coilSp
                end
                SPD.smoothWalkSpeed = coilSp
            else
                SPD.smoothWalkSpeed = SPD.smoothWalkSpeed + (BASE_SPEED - SPD.smoothWalkSpeed)
                    * (1 - math.exp(-SPEED_LERP_DOWN * dt))
                if speedHumanoid.WalkSpeed > BASE_SPEED + 0.4 then
                    speedHumanoid.WalkSpeed = math.max(BASE_SPEED, SPD.smoothWalkSpeed)
                end
            end
        end
    end))

    table.insert(speedConnections, char.ChildAdded:Connect(function(child)
        if not child:IsA("Tool") then return end
        if not speedEnabled then return end
        if emotePlayedFirst or isEmoting then
            memorizedTool = child
            memorizedToolName = child.Name
            isUnlocked = true
        end
    end))
    table.insert(speedConnections, char.ChildRemoved:Connect(function(child)
        if not child:IsA("Tool") then return end
        task.defer(function()
            if not isUnlocked then return end
            local ch = player.Character
            if not ch then return end
            local stillTool = ch:FindFirstChildOfClass("Tool")
            if stillTool then
                memorizedTool = stillTool
                memorizedToolName = stillTool.Name
                return
            end
            isUnlocked = false
            emotePlayedFirst = false
            memorizedTool = nil
            memorizedToolName = nil
            renderFlickTarget = 0
            if speedHumanoid and speedHumanoid.Parent then
                speedHumanoid.WalkSpeed = BASE_SPEED
            end
            SPD.smoothWalkSpeed = BASE_SPEED
        end)
    end))

    table.insert(speedConnections, speedHumanoid.Died:Connect(function()
        speedResetUnlock()
        speedHumanoid = nil
        Climb.launched = false
    end))
end
-- climb launch
local function restoreClimbJump(hum)
    if not Climb.active then return end
    Climb.active = false
    if hum and hum.Parent and Climb.savedJump ~= nil then
        pcall(function()
            if Climb.savedUseJP ~= nil then
                hum.UseJumpPower = Climb.savedUseJP
            end
            hum.JumpPower = Climb.savedJump
        end)
    end
    Climb.savedJump = nil
    Climb.savedUseJP = nil
end

local function applyClimbJump(hum)
    if not hum or not hum.Parent then return end
    if not speedEnabled or not isUnlocked then return end
    if Climb.active then
        pcall(function()
            hum.UseJumpPower = true
            hum.JumpPower = Climb.jumpPower
        end)
        return
    end
    Climb.savedJump = hum.JumpPower
    Climb.savedUseJP = hum.UseJumpPower
    Climb.active = true
    Climb.jumpPower = math.random(85, 100)
    pcall(function()
        hum.UseJumpPower = true
        hum.JumpPower = Climb.jumpPower
    end)
end

local function doClimbLaunch()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    if hum:GetState() ~= Enum.HumanoidStateType.Climbing then return end
    if Climb.launched then return end

    Climb.launched = true
    if not speedEnabled or not isUnlocked then
        Climb.launched = false
        return
    end

    applyClimbJump(hum)
    local power = math.clamp(Climb.jumpPower, 85, 100)

    local bv = Instance.new("BodyVelocity")
    bv.Name = "CNP_ClimbLaunch"
    bv.Velocity = Vector3.new(0, power, 0)
    bv.MaxForce = Vector3.new(0, math.huge, 0)
    bv.Parent = root

    task.delay(0.22, function()
        if bv and bv.Parent then bv:Destroy() end
    end)

    task.spawn(function()
        while hum and hum.Parent and hum:GetState() == Enum.HumanoidStateType.Climbing do
            applyClimbJump(hum)
            task.wait(0.12)
        end
        restoreClimbJump(hum)
        Climb.launched = false
    end)
end

UserInputService.JumpRequest:Connect(function()
    doClimbLaunch()
end)

-- mobile jump button
task.spawn(function()
    local PlayerGui = player:WaitForChild("PlayerGui")
    local TouchGui = PlayerGui:WaitForChild("TouchGui", 10)
    if TouchGui then
        local TouchControlFrame = TouchGui:WaitForChild("TouchControlFrame", 5)
        if TouchControlFrame then
            local JumpButton = TouchControlFrame:WaitForChild("JumpButton", 5)
            if JumpButton then
                JumpButton.MouseButton1Down:Connect(function()
                    doClimbLaunch()
                end)
            end
        end
    end
end)

-- 4. GUN SYSTEM
local function setupGunSystem(character)
    if not character then return end
    local humanoid = character:WaitForChild("Humanoid", 10); if not humanoid then return end
    local animator = humanoid:WaitForChild("Animator", 10); if not animator then return end
    local lastUnequippedTime = 0
    animator.AnimationPlayed:Connect(function(track)
        if not noReloadActive then return end
        local tool = character:FindFirstChildOfClass("Tool")
        if (tool and tool.Name == TARGET_TOOL_NAME
            or (os.clock() - lastUnequippedTime) <= COOLDOWN_DURATION)
            and track.Priority == Enum.AnimationPriority.Action then
            track:Stop()
        end
    end)
    character.ChildAdded:Connect(function(c)
        if c:IsA("Tool") and c.Name == TARGET_TOOL_NAME then
            if autoEquipActive then
                pcall(function() actionSound:Play() end)
                pcall(function() humanoid:EquipTool(c) end)
            end
        end
    end)
    character.ChildRemoved:Connect(function(c)
        if c:IsA("Tool") and c.Name == TARGET_TOOL_NAME then
            if autoEquipActive then
                pcall(function() actionSound:Play() end)
            end
            lastUnequippedTime = os.clock()
        end
    end)
end

-- 5. CHAT BUBBLES
local LS = {
    Font = Enum.Font.BuilderSansMedium,
    TextColor = Color3.fromRGB(25, 25, 25),
    MinWidth = 40, MinHeight = 30,
    CornerRadius = 4,
    MaxBubbles = 3, BubbleTime = 10, OldBubbleTime = 5, FadeTime = 0.5,
    NewBubbleTransparency = 0.01, OldBubbleTransparency = 0.01,
    HeadGap = 0.45,
    MaxDistance = 100, FarDistance = 40, ScaleStart = 15, MinScale = 0.6,
    Gap = 4,
    TextSize = 18, MaxWidth = 300,
    TailSize = 24, TailProtrusion = 22,
    TailOffsetX = 0, TailOffsetY = -6, TailOffsetZ = 0,
    -- Local XYZ on head: X = left/right, Y = up, Z = back/forward
    -- (+Z = behind head, -Z = in front of face)
    -- Stack like reference pic: mic on top, chat under it (above head)
    ChatOffset = Vector3.new(0, 0.45, 0),
    MicOffset  = Vector3.new(0, 2.5, 0),
    MicCornerRadius = 11, MicHeight = 1.5, MicTailSize = 8,
    MicDecal = "rbxasset://textures/ui/VoiceChat/Muted.png",
    MicX = 0, MicY = 0, MicSize = 36, MicIconSize = 20,
}
LS.Padding_X = 10
LS.Padding_Y = 4

local chatGui = nil
local chatConnections = {}
local playerBubbles = {}
local micBillboard = nil
local micCharConn = nil

local function getHead(plr)
    local c = plr.Character
    return c and c:FindFirstChild("Head")
end

local function getBubbleSize(text)
    local innerMax = LS.MaxWidth - (LS.Padding_X * 2)
    local bounds = TextService:GetTextSize(text, LS.TextSize, LS.Font, Vector2.new(innerMax, 10000))
    local w = math.clamp(bounds.X + (LS.Padding_X * 2), LS.MinWidth, LS.MaxWidth)
    local h = math.max(bounds.Y + (LS.Padding_Y * 2), LS.MinHeight)
    return math.ceil(w), math.ceil(h)
end

local function cancelTimer(bubble)
    if bubble and bubble.timer then
        pcall(task.cancel, bubble.timer)
        bubble.timer = nil
    end
end

local function getContainer(plr)
    return chatGui and chatGui:FindFirstChild("P" .. tostring(plr.UserId))
end

local function clearPlayerGui(plr)
    local c = getContainer(plr)
    if c then c:Destroy() end
end

local function createTail(parent, yOffset, zIndex)
    -- chat bubble tail
    local tailHolder = Instance.new("Frame")
    tailHolder.Name = "TailHolder"
    tailHolder.Size = UDim2.fromOffset(LS.TailSize, LS.TailProtrusion)
    tailHolder.AnchorPoint = Vector2.new(0.5, 0)
    tailHolder.Position = UDim2.new(0.5, LS.TailOffsetX, 0, yOffset + LS.TailOffsetY)
    tailHolder.BackgroundTransparency = 1
    tailHolder.ClipsDescendants = false -- keep pointed tip
    tailHolder.ZIndex = zIndex + LS.TailOffsetZ
    tailHolder.Parent = parent

    local diamond = Instance.new("Frame")
    diamond.Name = "Diamond"
    -- smaller diamond = sharper tip under bubble
    local ds = math.floor(LS.TailSize * 0.55)
    diamond.Size = UDim2.fromOffset(ds, ds)
    diamond.AnchorPoint = Vector2.new(0.5, 0.5)
    diamond.Position = UDim2.new(0.5, 0, 0, 2)
    diamond.Rotation = 45
    diamond.BackgroundColor3 = Color3.new(1, 1, 1)
    diamond.BackgroundTransparency = 0
    diamond.BorderSizePixel = 0
    diamond.ZIndex = tailHolder.ZIndex
    diamond.Parent = tailHolder

    return tailHolder, diamond
end

local function createFarBubble(container)
    local w, h = 46, 30
    local far = Instance.new("Frame")
    far.Name = "Far"; far.AnchorPoint = Vector2.new(0.5, 1); far.Position = UDim2.new(0.5, 0, 1, 0)
    far.Size = UDim2.fromOffset(w, h + LS.TailProtrusion)
    far.BackgroundTransparency = 1; far.Visible = false; far.Parent = container

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(w, h)
    frame.BackgroundColor3 = Color3.new(1, 1, 1)
    frame.BorderSizePixel = 0; frame.ZIndex = 2; frame.Parent = far
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, LS.CornerRadius)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1); label.BackgroundTransparency = 1
    label.Text = "..."; label.Font = LS.Font; label.TextSize = 22
    label.TextColor3 = LS.TextColor; label.ZIndex = 3; label.Parent = frame

    createTail(far, h, 1)
end

local function rebuildBubbles(plr)
    if not chatGui then return end
    local data = playerBubbles[plr]
    clearPlayerGui(plr)
    if not data or #data == 0 then return end

    local totalHeight, maxWidth = 0, 0
    for _, b in ipairs(data) do
        b.width, b.height = getBubbleSize(b.text)
        totalHeight = totalHeight + b.height
        maxWidth = math.max(maxWidth, b.width)
    end
    totalHeight = totalHeight + (LS.Gap * math.max(#data - 1, 0))

    local container = Instance.new("Frame")
    container.Name = "P" .. tostring(plr.UserId)
    container.Size = UDim2.fromOffset(math.max(maxWidth, 46), totalHeight + LS.TailProtrusion)
    container.AnchorPoint = Vector2.new(0.5, 1)
    container.Position = UDim2.new(0.5, 0, 1, 0)
    container.BackgroundTransparency = 1; container.BorderSizePixel = 0
    container.Visible = false; container.Parent = chatGui

    local uiScale = Instance.new("UIScale"); uiScale.Name = "DistanceScale"; uiScale.Parent = container
    createFarBubble(container)

    local stack = Instance.new("Frame")
    stack.Name = "Stack"; stack.Size = UDim2.fromScale(1, 1); stack.BackgroundTransparency = 1; stack.Parent = container
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, LS.Gap); layout.Parent = stack

    for index, b in ipairs(data) do
        local age = #data - index
        local wrapper = Instance.new("Frame")
        wrapper.Name = "Row"
                wrapper.Size = UDim2.fromOffset(b.width, b.height + (age == 0 and LS.TailProtrusion or 0))
        wrapper.LayoutOrder = index; wrapper.BackgroundTransparency = 1
        wrapper.BorderSizePixel = 0; wrapper.ClipsDescendants = false
        wrapper.Parent = stack
        local ageAlpha = (age == 0 and 0) or (age == 1 and 0.08) or 0.18
        local frame = Instance.new("Frame")
        frame.Name = "Bubble"
        frame.Size = UDim2.fromOffset(b.width, b.height)
        frame.BackgroundColor3 = Color3.new(1, 1, 1)
        frame.BackgroundTransparency = ageAlpha
        frame.BorderSizePixel = 0
        frame.ZIndex = 10
        frame.ClipsDescendants = false
        frame:SetAttribute("BubbleID", b.id)
        frame.Parent = wrapper
        b.frame = frame
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, LS.CornerRadius)

        local label = Instance.new("TextLabel")
        label.Name = "Message"
        label.BackgroundTransparency = 1
        label.BorderSizePixel = 0
        label.Size = UDim2.fromScale(1, 1)
        label.Text = b.text
        label.Font = LS.Font
        label.TextSize = LS.TextSize
        label.TextColor3 = Color3.fromRGB(50, 50, 50)
        label.TextTransparency = ageAlpha
        label.TextWrapped = true
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.ZIndex = 20
        label.Parent = frame
        local pad = Instance.new("UIPadding", frame)
        pad.PaddingTop = UDim.new(0, LS.Padding_Y)
        pad.PaddingBottom = UDim.new(0, LS.Padding_Y)
        pad.PaddingLeft = UDim.new(0, LS.Padding_X)
        pad.PaddingRight = UDim.new(0, LS.Padding_X)

        -- classic tail under bubble (diamond) - only newest
        if age == 0 then
            b.tailHolder, b.tailDiamond = createTail(wrapper, b.height, 1)
        end
    end
end

local function removeBubble(plr, bubble)
    local data = playerBubbles[plr]
    if not data or bubble.removing then return end
    bubble.removing = true
    bubble.timer = nil

    local container = getContainer(plr)
    local stack = container and container:FindFirstChild("Stack")
    if stack then
        for _, wrapper in ipairs(stack:GetChildren()) do
            if wrapper:IsA("Frame") and wrapper.Name == "Row" then
                local frame = wrapper:FindFirstChild("Bubble")
                if frame and frame:GetAttribute("BubbleID") == bubble.id then
                    local info = TweenInfo.new(LS.FadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    TweenService:Create(frame, info, { BackgroundTransparency = 1 }):Play()
                    local label = frame:FindFirstChild("Message")
                    if label then TweenService:Create(label, info, { TextTransparency = 1 }):Play() end
                    local overlay = frame:FindFirstChild("WhiteOverlay")
                    if overlay then TweenService:Create(overlay, info, { BackgroundTransparency = 1 }):Play() end
                    local th = wrapper:FindFirstChild("TailHolder")
                    local tailDiamond = th and th:FindFirstChild("Diamond")
                    if tailDiamond then TweenService:Create(tailDiamond, info, { BackgroundTransparency = 1 }):Play() end
                    break
                end
            end
        end
    end

    task.wait(LS.FadeTime)

    data = playerBubbles[plr]
    if not data then return end
    for i = #data, 1, -1 do
        if data[i] == bubble then table.remove(data, i); break end
    end
    if #data == 0 then
        playerBubbles[plr] = nil
        clearPlayerGui(plr)
    else
        rebuildBubbles(plr)
    end
end

local function addBubble(plr, text)
    playerBubbles[plr] = playerBubbles[plr] or {}
    local data = playerBubbles[plr]

    for _, old in ipairs(data) do
        if not old.removing then
            cancelTimer(old)
            old.timer = task.delay(LS.OldBubbleTime, function()
                if not old.removing then removeBubble(plr, old) end
            end)
        end
    end

    local bubble = {
        id = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999)),
        text = tostring(text), width = 0, height = 0,
        timer = nil, frame = nil, removing = false,
    }
    table.insert(data, bubble)
    while #data > LS.MaxBubbles do
        local removed = table.remove(data, 1)
        cancelTimer(removed)
    end
    rebuildBubbles(plr)
    bubble.timer = task.delay(LS.BubbleTime, function()
        if not bubble.removing then removeBubble(plr, bubble) end
    end)
end

local classicBubbleLoaded = false

local function destroyOldChat()
    pcall(function() RunService:UnbindFromRenderStep("CNP_ChatBubblePositions") end)
    for _, c in ipairs(chatConnections) do
        if typeof(c) == "RBXScriptConnection" then c:Disconnect() end
    end
    for i = #chatConnections, 1, -1 do chatConnections[i] = nil end
    for _, data in pairs(playerBubbles) do
        for _, b in ipairs(data) do cancelTimer(b) end
    end
    for k in pairs(playerBubbles) do playerBubbles[k] = nil end
    if chatGui then chatGui:Destroy(); chatGui = nil end
    -- restore modern bubble if classic path was used
    pcall(function() TextChatService.BubbleChatConfiguration.Enabled = true end)
    pcall(function()
        local g = pg:FindFirstChild("Chat")
        if g then g:Destroy() end
    end)
    classicBubbleLoaded = false
end

local function initOldChat()
    if classicBubbleLoaded or chatGui then return end
    -- old chat (classic bubble) @sabrine - no year label
    -- keep full modern chat window, hide 2026 bubble, load classic bubbles
    pcall(function()
        TextChatService.ChatWindowConfiguration.Enabled = true
        TextChatService.ChatInputBarConfiguration.Enabled = true
        TextChatService.BubbleChatConfiguration.Enabled = false
    end)
    pcall(function()
        game:GetService("Chat").BubbleChatEnabled = true
    end)

    local okClassic = pcall(function()
        local objs = game:GetObjects("rbxassetid://122252029612413")
        if objs and objs[1] then objs[1].Parent = Workspace end
        local rbxmSuite = loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/yeku/forks/refs/heads/main/Scripts/RBXMSuite.luau"
        ))()
        task.wait()
        rbxmSuite.launch("rbxassetid://111872120766790", {
            runscripts = true,
            deferred = true,
            nocache = false,
            nocirculardeps = true,
            debug = false,
            verbose = false,
        })
    end)

    if okClassic then
        classicBubbleLoaded = true
        task.spawn(function()
            local chatGuiOld = pg:WaitForChild("Chat", 10)
            if chatGuiOld then
                local frame = chatGuiOld:FindFirstChild("Frame")
                if frame then frame.Visible = false end
            end
        end)
        -- keep modern bubble disabled while active
        task.spawn(function()
            while classicBubbleLoaded do
                pcall(function() TextChatService.BubbleChatConfiguration.Enabled = false end)
                pcall(function() game:GetService("Chat").BubbleChatEnabled = true end)
                task.wait(3)
            end
        end)
        return
    end

    -- fallback: custom bubble stack (if classic load fails)
    pcall(function() TextChatService.BubbleChatConfiguration.Enabled = false end)
    pcall(function() game:GetService("Chat").BubbleChatEnabled = false end)
    local previous = pg:FindFirstChild("Old2023ChatGui")
    if previous then previous:Destroy() end
    chatGui = Instance.new("ScreenGui")
    chatGui.Name = "Old2023ChatGui"
    chatGui.ResetOnSpawn = false
    chatGui.IgnoreGuiInset = true
    chatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    chatGui.DisplayOrder = 1000
    chatGui.Parent = pg
    table.insert(chatConnections, TextChatService.MessageReceived:Connect(function(message)
        if not message.TextSource then return end
        local plr = Players:GetPlayerByUserId(message.TextSource.UserId)
        if plr then addBubble(plr, message.Text) end
    end))
    table.insert(chatConnections, Players.PlayerRemoving:Connect(function(plr)
        playerBubbles[plr] = nil
        clearPlayerGui(plr)
    end))
    local bubbleRP = RaycastParams.new()
    bubbleRP.FilterType = Enum.RaycastFilterType.Exclude
    bubbleRP.IgnoreWater = true
    RunService:BindToRenderStep("CNP_ChatBubblePositions",
        Enum.RenderPriority.Camera.Value + 5, function()
        local camera = Workspace.CurrentCamera
        if not camera then return end
        local cameraPos = camera.CFrame.Position
        local vp = camera.ViewportSize
        local margin = 200
        for plr, data in pairs(playerBubbles) do
            local container = getContainer(plr)
            if container and #data > 0 then
                local head = getHead(plr)
                if not head then
                    container.Visible = false
                else
                    local headPos = head.CFrame.Position
                    local distance = (cameraPos - headPos).Magnitude
                    local blockedByWall = false
                    if distance <= LS.MaxDistance then
                        local filter = { camera }
                        for _, p2 in ipairs(Players:GetPlayers()) do
                            if p2.Character then table.insert(filter, p2.Character) end
                        end
                        bubbleRP.FilterDescendantsInstances = filter
                        local direction = headPos - cameraPos
                        if direction.Magnitude > 0.05 then
                            local hit = Workspace:Raycast(cameraPos, direction, bubbleRP)
                            if hit then blockedByWall = true end
                        end
                    end
                    if distance > LS.MaxDistance or blockedByWall then
                        container.Visible = false
                    else
                        local worldPos = head.CFrame:PointToWorldSpace(
                            Vector3.new(LS.ChatOffset.X, head.Size.Y / 2 + LS.ChatOffset.Y, LS.ChatOffset.Z)
                        )
                        local sp = camera:WorldToViewportPoint(worldPos)
                        if sp.Z > 0 and sp.X > -margin and sp.X < vp.X + margin
                           and sp.Y > -margin and sp.Y < vp.Y + margin then
                            container.Visible = true
                            container.Position = UDim2.fromOffset(math.floor(sp.X + 0.5), math.floor(sp.Y + 0.5))
                            local t = (distance - LS.ScaleStart) / (LS.MaxDistance - LS.ScaleStart)
                            local scale = math.clamp(1 - t * (1 - LS.MinScale), LS.MinScale, 1)
                            local us = container:FindFirstChild("DistanceScale")
                            if us then us.Scale = scale end
                            local isFar = distance > LS.FarDistance
                            local stack = container:FindFirstChild("Stack")
                            local far = container:FindFirstChild("Far")
                            if stack then stack.Visible = not isFar end
                            if far then far.Visible = isFar end
                        else
                            container.Visible = false
                        end
                    end
                end
            end
        end
    end)
end

-- OLD MIC (billboard) - 2 styles
local function clearMicBillboard()
    if micBillboard then pcall(function() micBillboard:Destroy() end); micBillboard = nil end
    local ch = player.Character
    if ch then
        local h = ch:FindFirstChild("Head")
        if h then
            local o = h:FindFirstChild("RealRobloxMicBubble")
            if o then pcall(function() o:Destroy() end) end
        end
    end
end

local function destroyMic()
    if micCharConn then pcall(function() micCharConn:Disconnect() end); micCharConn = nil end
    clearMicBillboard()
end

-- style: "2023" | "old"
local function createMicBubble(character, style)
    local head = character:WaitForChild("Head", 10)
    if not head then return end
    clearMicBillboard()

    local MIC_IMAGE, MIC_SIZE, ARROW_SIZE, MIC_Y, ARROW_Y, BB_SIZE
    if style == "2023" then
        MIC_IMAGE = "rbxassetid://92074253705073"
        MIC_SIZE, ARROW_SIZE = 88, 58
        MIC_Y, ARROW_Y = 32, 18
        BB_SIZE = 150
    else
        MIC_IMAGE = "rbxassetid://125645701084976"
        MIC_SIZE, ARROW_SIZE = 33, 58
        MIC_Y, ARROW_Y = 52, 18
        BB_SIZE = 110
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "RealRobloxMicBubble"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(BB_SIZE, BB_SIZE)
    billboard.StudsOffset = Vector3.new(0, 2.3, 0)
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.MaxDistance = 150
    billboard.Parent = head
    micBillboard = billboard

    local container = Instance.new("Frame")
    container.Size = UDim2.fromScale(1, 1)
    container.BackgroundTransparency = 1
    container.Parent = billboard

    local arrow = Instance.new("TextLabel")
    arrow.Name = "Arrow"
    arrow.AnchorPoint = Vector2.new(0.5, 0.5)
    arrow.Size = UDim2.fromOffset(ARROW_SIZE, ARROW_SIZE)
    arrow.Position = UDim2.new(0.5, 0, 0.5, ARROW_Y - 19)
    arrow.BackgroundTransparency = 1
    arrow.Text = "▼"
    arrow.TextColor3 = Color3.fromRGB(244, 244, 244)
    arrow.TextScaled = true
    arrow.Font = Enum.Font.GothamBold
    arrow.ZIndex = 1
    arrow.Parent = container

    local mic = Instance.new("ImageLabel")
    mic.Name = "Mic"
    mic.AnchorPoint = Vector2.new(0.5, 0.5)
    mic.Size = UDim2.fromOffset(MIC_SIZE, MIC_SIZE)
    mic.Position = UDim2.new(0.5, 0, 0.5, MIC_Y - 61)
    mic.BackgroundTransparency = 1
    mic.Image = MIC_IMAGE
    mic.ScaleType = Enum.ScaleType.Fit
    mic.ZIndex = 2
    mic.Parent = container
end

local function setMicStyle(style, on)
    destroyMic()
    if not on then return end
    local function hook(char)
        createMicBubble(char, style)
    end
    if player.Character then task.spawn(hook, player.Character) end
    micCharConn = player.CharacterAdded:Connect(hook)
end

-- EMOTES TOOL (manual only - does not auto appear / reappear)
local emoteTool = nil
local emoteHubLoaded = false
local emoteToolOn = false
local emoteSlotConn = nil

local function loadEmoteHub()
    local ok, err = pcall(function()
        if type(loadstring) ~= "function" then error("no loadstring") end
        loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"
        ))()
    end)
    if ok then emoteHubLoaded = true
    else emoteHubLoaded = false; warn("[panel] emote hub:", err) end
end

local function removeEmotesTool()
    local function wipe(parent)
        if not parent then return end
        local t = parent:FindFirstChild("Emotes")
        if t then pcall(function() t:Destroy() end) end
    end
    wipe(player:FindFirstChildOfClass("Backpack"))
    wipe(player.Character)
    if emoteTool then pcall(function() emoteTool:Destroy() end) end
    emoteTool = nil
end

local function forceEmotesSlot2()
    -- Emotes = slot 2: reorder Parent once, no Heartbeat spam
    local bp = player:FindFirstChildOfClass("Backpack")
    if not bp then return end
    local em = bp:FindFirstChild("Emotes")
    if not em or not em:IsA("Tool") then return end
    local tools = {}
    for _, c in ipairs(bp:GetChildren()) do
        if c:IsA("Tool") and c ~= em then
            table.insert(tools, c)
        end
    end
    -- rebuild order: tool1, Emotes, rest
    for _, t in ipairs(tools) do t.Parent = bp end -- ensure listed
    em.Parent = bp
    if #tools == 0 then return end
    -- put first tool before emotes by parenting sequence
    local first = tools[1]
    first.Parent = nil
    em.Parent = nil
    first.Parent = bp
    em.Parent = bp
    for i = 2, #tools do
        tools[i].Parent = bp
    end
end

local function GiveEmotesTool()
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then
        backpack = player:WaitForChild("Backpack", 8)
    end
    if not backpack then return end
    local char = player.Character
    local existing = backpack:FindFirstChild("Emotes")
        or (char and char:FindFirstChild("Emotes"))
    if existing and existing:IsA("Tool") then
        emoteTool = existing
        -- try keep as slot 2 only if in backpack
        if existing.Parent == backpack then
            forceEmotesSlot2()
        end
        return
    end
    emoteTool = Instance.new("Tool")
    emoteTool.Name = "Emotes"
    emoteTool.ToolTip = "Emotes (no function)"
    emoteTool.RequiresHandle = false
    emoteTool.CanBeDropped = false
    emoteTool.Parent = backpack
    forceEmotesSlot2()
end

local emoteCharConn = nil
local emoteBagConn = nil
local emoteAcc = 0

local function setEmoteToolOn(on)
    emoteToolOn = on and true or false
    if emoteSlotConn then pcall(function() emoteSlotConn:Disconnect() end); emoteSlotConn = nil end
    if emoteCharConn then pcall(function() emoteCharConn:Disconnect() end); emoteCharConn = nil end
    if emoteBagConn then pcall(function() emoteBagConn:Disconnect() end); emoteBagConn = nil end
    if not emoteToolOn then
        removeEmotesTool()
        return
    end
    GiveEmotesTool()
    emoteCharConn = player.CharacterAdded:Connect(function()
        if not emoteToolOn then return end
        task.wait(0.5)
        GiveEmotesTool()
    end)
    local bp = player:FindFirstChildOfClass("Backpack")
    if bp then
        emoteBagConn = bp.ChildRemoved:Connect(function(ch)
            if not emoteToolOn then return end
            if ch.Name == "Emotes" then
                task.delay(0.15, function()
                    if emoteToolOn then GiveEmotesTool() end
                end)
            end
        end)
    end
end


-- fog
local applyGlass, fogGui, fogIconGui -- fogIcon removed
do
local fogToggleBtn
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
if not atm then atm = Instance.new("Atmosphere"); atm.Parent = Lighting end
local oL = {
    FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor,
    ClockTime = Lighting.ClockTime,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
}
local oA = { Density = atm.Density, Color = atm.Color, Decay = atm.Decay,
    Haze = atm.Haze, Glare = atm.Glare, Offset = atm.Offset }
local FOG = {
    enabled = false,
    color = Color3.fromRGB(255, 0, 0),
    fogStart = 0,
    fogEnd = 90,
    density = 0.35,
    offset = 0.25,
    haze = 1.5,
    glare = 0,
    useAtm = false, -- default: only Lighting fog, atmosphere kept original
}

local function applyFog()
    if not FOG.enabled then
        Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor =
            oL.FogStart, oL.FogEnd, oL.FogColor
        Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness =
            oL.Ambient, oL.OutdoorAmbient, oL.Brightness
        if oL.ClockTime then pcall(function() Lighting.ClockTime = oL.ClockTime end) end
        if atm and atm.Parent then
            atm.Density, atm.Color, atm.Decay = oA.Density, oA.Color, oA.Decay
            atm.Haze, atm.Glare, atm.Offset = oA.Haze, oA.Glare, oA.Offset
        end
        return
    end
    if not atm or not atm.Parent then
        atm = Instance.new("Atmosphere")
        atm.Parent = Lighting
        oA = { Density = atm.Density, Color = atm.Color, Decay = atm.Decay,
            Haze = atm.Haze, Glare = atm.Glare, Offset = atm.Offset }
    end
    Lighting.FogStart = FOG.fogStart
    Lighting.FogEnd = math.max(FOG.fogEnd, FOG.fogStart + 1)
    Lighting.FogColor = FOG.color
    Lighting.Ambient = FOG.color:Lerp(Color3.fromRGB(210, 220, 230), 0.2)
    Lighting.OutdoorAmbient = FOG.color:Lerp(Color3.fromRGB(220, 230, 240), 0.35)

    -- atmosphere only if useAtm (default off - keep original atm)
    if FOG.useAtm and atm then
        atm.Density = math.clamp(FOG.density, 0, 1)
        atm.Offset = math.clamp(FOG.offset, 0, 1)
        atm.Haze = math.clamp(FOG.haze, 0, 10)
        atm.Glare = math.clamp(FOG.glare or 0, 0, 10)
        atm.Color = FOG.color
        atm.Decay = FOG.color
    end
end

function applyGlass(f, t)
    f.BackgroundTransparency = math.min(t, 0.08)
    local g = Instance.new("UIGradient", f)
    g.Rotation = 120
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 250)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 228, 236)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 220)),
    })
    g.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0.05),
        NumberSequenceKeypoint.new(1, 0.12),
    })
end

fogGui = Instance.new("ScreenGui")
fogGui.Name = "Fog_Panel"; fogGui.ResetOnSpawn = false
fogGui.DisplayOrder = 2147483646; fogGui.Parent = pg; fogGui.Enabled = false

local fogFrame = Instance.new("Frame", fogGui)
do
    -- compact 16:9-ish
    local fw = fitW(isMobile and 380 or 480)
    local fh = fitH(isMobile and 240 or 280)
    fogFrame.Size = UDim2.new(0, fw, 0, fh)
    fogFrame.Position = UDim2.new(0.5, -fw/2, 0.5, -fh/2)
end
fogFrame.BackgroundColor3 = UI.bg
fogFrame.BorderSizePixel = 0
fogFrame.Active = true
fogFrame.ClipsDescendants = true
Instance.new("UICorner", fogFrame).CornerRadius = UDim.new(0, 14)
do
    local st = Instance.new("UIStroke", fogFrame)
    st.Color = UI.accent
    st.Thickness = 1.5
    st.Transparency = 0.25
end

local fogTop = Instance.new("Frame", fogFrame)
fogTop.Size = UDim2.new(1, 0, 0, 36)
fogTop.BackgroundColor3 = UI.row
fogTop.BackgroundTransparency = 0.15
fogTop.BorderSizePixel = 0
fogTop.Active = true
Instance.new("UICorner", fogTop).CornerRadius = UDim.new(0, 14)
makeDraggable(fogFrame, fogTop)

local fogTitle = Instance.new("TextLabel", fogTop)
fogTitle.Size = UDim2.new(1, -44, 1, 0)
fogTitle.Position = UDim2.new(0, 14, 0, 0)
fogTitle.BackgroundTransparency = 1
fogTitle.Text = "Fog · Atmosphere"
fogTitle.TextColor3 = UI.accent
fogTitle.Font = UI.titleFont
fogTitle.TextSize = 16
fogTitle.TextXAlignment = Enum.TextXAlignment.Left
fogTitle.TextStrokeTransparency = 0.7
fogTitle.TextStrokeColor3 = Color3.fromRGB(255, 180, 200)

local fogClose = Instance.new("TextButton", fogTop)
fogClose.Size = UDim2.fromOffset(28, 28)
fogClose.Position = UDim2.new(1, -32, 0, 4)
fogClose.BackgroundTransparency = 1
fogClose.Text = "×"
fogClose.TextColor3 = UI.accent
fogClose.Font = UI.titleFont
fogClose.TextSize = 20
fogClose.BorderSizePixel = 0
fogClose.Activated:Connect(function() fogGui.Enabled = false end)

local fogScroll = Instance.new("ScrollingFrame", fogFrame)
fogScroll.Size = UDim2.new(1, -16, 1, -44)
fogScroll.Position = UDim2.new(0, 8, 0, 40)
fogScroll.BackgroundTransparency = 1
fogScroll.BorderSizePixel = 0
fogScroll.ScrollBarThickness = 3
fogScroll.ScrollBarImageColor3 = UI.accent
fogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
fogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local fogLayout = Instance.new("UIListLayout", fogScroll)
fogLayout.Padding = UDim.new(0, 6)
fogLayout.SortOrder = Enum.SortOrder.LayoutOrder
do
    local pad = Instance.new("UIPadding", fogScroll)
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 8)
end

local function fogButton(text)
    local b = Instance.new("TextButton", fogScroll)
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = UI.row
    b.BackgroundTransparency = 0
    b.Text = text
    b.TextColor3 = UI.accent
    b.Font = UI.titleFont
    b.TextSize = 13
    b.BorderSizePixel = 0
    b.TextStrokeTransparency = 0.85
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local fogColorList = {
    { Name = "Red",     Color = Color3.fromRGB(255, 0, 0) },
    { Name = "Orange",  Color = Color3.fromRGB(255, 128, 0) },
    { Name = "Yellow",  Color = Color3.fromRGB(255, 255, 0) },
    { Name = "Green",   Color = Color3.fromRGB(0, 255, 0) },
    { Name = "Cyan",    Color = Color3.fromRGB(0, 255, 255) },
    { Name = "Blue",    Color = Color3.fromRGB(0, 0, 255) },
    { Name = "Purple",  Color = Color3.fromRGB(128, 0, 255) },
    { Name = "Magenta", Color = Color3.fromRGB(255, 0, 255) },
    { Name = "Pink",    Color = Color3.fromRGB(255, 183, 197) },
    { Name = "White",   Color = Color3.fromRGB(255, 255, 255) },
    { Name = "Black",   Color = Color3.fromRGB(20, 20, 25) },
    { Name = "Gray",    Color = Color3.fromRGB(140, 140, 150) },
}
local fogColorIndex = 1

local fogColorBtn = fogButton("[ Red ]")
fogColorBtn.Activated:Connect(function()
    fogColorIndex = fogColorIndex % #fogColorList + 1
    local item = fogColorList[fogColorIndex]
    FOG.color = item.Color
    fogColorBtn.Text = "[ " .. item.Name .. " ]"
    if FOG.enabled then applyFog() end
end)

fogToggleBtn = fogButton("Fog: Disabled")
fogToggleBtn.BackgroundColor3 = UI.off
fogToggleBtn.TextColor3 = Color3.new(1,1,1)
fogToggleBtn.Activated:Connect(function()
    FOG.enabled = not FOG.enabled
    fogToggleBtn.Text = FOG.enabled and "Fog: Enabled" or "Fog: Disabled"
    fogToggleBtn.BackgroundColor3 = FOG.enabled and UI.accent
        or Color3.fromRGB(240,150,170)
    applyFog()
end)

local function mkSlider(parent, label, mn, mx, dv, callback)
    local c = Instance.new("Frame", parent)
    c.Size = UDim2.new(1, 0, 0, 36)
    c.BackgroundColor3 = UI.row
    c.BorderSizePixel = 0
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel", c)
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = UI.accent
    lbl.Font = UI.titleFont
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label .. ": " .. dv

    local bar = Instance.new("Frame", c)
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 22)
    bar.BackgroundColor3 = Color3.fromRGB(255, 210, 225)
    bar.BorderSizePixel = 0
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local r = (dv - mn) / math.max(mx - mn, 1)
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new(r, 0, 1, 0)
    fill.BackgroundColor3 = UI.accent
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local kn = Instance.new("Frame", bar)
    kn.Size = UDim2.fromOffset(12, 12)
    kn.Position = UDim2.new(r, -6, 0.5, -6)
    kn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    kn.BorderSizePixel = 0
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)

    local hit = Instance.new("TextButton", bar)
    hit.Size = UDim2.new(1, 0, 2, 15); hit.Position = UDim2.new(0, 0, 0, -5)
    hit.BackgroundTransparency = 1; hit.Text = ""; hit.Active = true

    local dragging = false
    local function update(x)
        local w = math.max(bar.AbsoluteSize.X, 1)
        local pos = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
        local v = math.floor(mn + (mx - mn) * pos + 0.5)
        fill.Size = UDim2.new(pos, 0, 1, 0)
        kn.Position = UDim2.new(pos, -6, 0.5, -6)
        lbl.Text = label..": "..v
        callback(v)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; update(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
           or i.UserInputType == Enum.UserInputType.Touch) then
            update(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

mkSlider(fogScroll, "Fog Start", 0, 1000, FOG.fogStart, function(v)
    FOG.fogStart = v
    if FOG.enabled then applyFog() end
end)
mkSlider(fogScroll, "Fog End", 1, 1000, FOG.fogEnd, function(v)
    FOG.fogEnd = v
    if FOG.enabled then applyFog() end
end)
-- Atm sliders hidden (FOG.useAtm / density / offset / haze still in code)

-- Mute Sheriff Kill Sound
end -- close FOG block

local TargetSoundName = "Kill"
local TargetSoundId = "rbxassetid://296102734"
local muteSheriffConns = {}

local function MuteSound(sound)
    if not sound or not sound:IsA("Sound") then return end
    if not muteSheriffActive then return end
    if sound.Name == TargetSoundName or sound.SoundId == TargetSoundId then
        sound.Volume = 0
        pcall(function() sound:Stop() end)
    end
end

local function muteSheriffDisconnect()
    for _, c in ipairs(muteSheriffConns) do
        pcall(function() c:Disconnect() end)
    end
    for i = #muteSheriffConns, 1, -1 do muteSheriffConns[i] = nil end
end

local function muteSheriffEnable()
    muteSheriffDisconnect()
    for _, v in ipairs(game:GetDescendants()) do
        if v:IsA("Sound") then MuteSound(v) end
    end
    table.insert(muteSheriffConns, game.DescendantAdded:Connect(function(obj)
        if not muteSheriffActive then return end
        if obj:IsA("Sound") then
            MuteSound(obj)
            table.insert(muteSheriffConns, obj:GetPropertyChangedSignal("Volume"):Connect(function()
                MuteSound(obj)
            end))
            table.insert(muteSheriffConns, obj:GetPropertyChangedSignal("SoundId"):Connect(function()
                MuteSound(obj)
            end))
            table.insert(muteSheriffConns, obj:GetPropertyChangedSignal("Playing"):Connect(function()
                if obj.Playing then MuteSound(obj) end
            end))
        end
    end))
end

local function muteSheriffDisable()
    muteSheriffActive = false
    muteSheriffDisconnect()
end

-- Ui Helpers
-- UI already defined early @sabrine

local function softTween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.18,
        Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function xmasClickFX(anchor)
    if not anchor or not anchor:IsA("GuiObject") then return end
    if uiGlassOn then
        local base = math.clamp(anchor.BackgroundTransparency, 0.55, 0.8)
        softTween(anchor, { BackgroundTransparency = math.clamp(base - 0.05, 0.5, 0.75) }, 0.06)
        task.delay(0.1, function()
            if anchor and anchor.Parent and uiGlassOn then
                softTween(anchor, { BackgroundTransparency = base }, 0.16)
            end
        end)
        return
    end
    local prev = anchor.BackgroundTransparency
    softTween(anchor, { BackgroundTransparency = math.clamp(prev - 0.08, 0, 1) }, 0.06)
    task.delay(0.08, function()
        if anchor and anchor.Parent then
            softTween(anchor, { BackgroundTransparency = prev }, 0.16)
        end
    end)
end

-- debounce click
local function bindClick(btn, fn)
    local last = 0
    local function fire()
        local now = tick()
        if now - last < 0.25 then return end
        last = now
        pcall(fn)
    end
    btn.Activated:Connect(fire)
end

function UI.header(parent, order, text)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 22)
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = order
    wrap.Parent = parent
    local l = Instance.new("TextLabel", wrap)
    l.Size = UDim2.new(1, -8, 1, 0)
    l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1
    l.Font = UI.titleFont
    l.TextSize = 13
    l.TextColor3 = UI.dim
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Bottom
    l.Text = string.upper(text)
    local tickMark = Instance.new("Frame", wrap)
    tickMark.Size = UDim2.new(0, 2, 0, 10)
    tickMark.Position = UDim2.new(0, 0, 1, -12)
    tickMark.BackgroundColor3 = UI.accent
    tickMark.BackgroundTransparency = 0.25
    tickMark.BorderSizePixel = 0
    return wrap
end

function UI.rowBase(parent, order, text)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, isMobile and 32 or 34)
    b.LayoutOrder = order
    b.BackgroundColor3 = UI.row
    b.BackgroundTransparency = 0.12
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Text = ""
    b.Active = true
    b.Selectable = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, UI.corner)
    local stroke = Instance.new("UIStroke", b)
    stroke.Color = UI.line
    stroke.Transparency = 0.4
    stroke.Thickness = 1.15
    local lbl = Instance.new("TextLabel", b)
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Font = UI.font
    lbl.TextSize = 15
    lbl.TextColor3 = UI.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.Text = text
    lbl.TextTruncate = Enum.TextTruncate.None
    lbl.Active = false
    b.MouseEnter:Connect(function()
        if uiGlassOn then
            softTween(b, { BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.58 }, 0.12)
            local gs = b:FindFirstChild("CNP_GlassStroke")
            if gs then softTween(gs, { Transparency = 0.2 }, 0.12) end
        else
            softTween(b, { BackgroundColor3 = UI.hover, BackgroundTransparency = 0.04 }, 0.12)
            softTween(stroke, { Transparency = 0.35 }, 0.12)
        end
    end)
    b.MouseLeave:Connect(function()
        if uiGlassOn then
            softTween(b, { BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.68 }, 0.14)
            local gs = b:FindFirstChild("CNP_GlassStroke")
            if gs then softTween(gs, { Transparency = 0.35 }, 0.14) end
        else
            softTween(b, { BackgroundColor3 = UI.row, BackgroundTransparency = 0.12 }, 0.14)
            softTween(stroke, { Transparency = 0.55 }, 0.14)
        end
    end)
    b.Parent = parent
    return b, lbl
end

function UI.toggle(parent, order, text, initial, callback)
    local state = initial and true or false
    local onCol  = UI.accent
    local offCol = UI.off
    local onHover  = Color3.fromRGB(255, 130, 170)
    local offHover = Color3.fromRGB(240, 210, 220)

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, isMobile and 36 or 38)
    b.LayoutOrder = order
    b.BackgroundTransparency = 0
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Text = ""
    b.Active = true
    b.Selectable = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local tStroke = Instance.new("UIStroke", b)
    tStroke.Name = "ToggleStroke"
    tStroke.Thickness = 1.2
    tStroke.Transparency = 0.4

    local lbl = Instance.new("TextLabel", b)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.Font = UI.titleFont
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.TextTruncate = Enum.TextTruncate.None
    lbl.TextWrapped = false
    lbl.Active = false
    lbl.ZIndex = 2
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0.85

    local function statusWord()
        if state then
            return T("ON", "Bật", "Ativado")
        end
        return T("OFF", "Tắt", "Desativado")
    end

    local function paint()
        lbl.Text = text .. ": " .. statusWord()
        if uiGlassOn then
            b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            b.BackgroundTransparency = state and 0.52 or 0.68
            lbl.TextColor3 = state and Color3.fromRGB(255, 105, 150) or Color3.fromRGB(70, 40, 55)
            tStroke.Color = UI.accent
            tStroke.Transparency = state and 0.15 or 0.45
            local st = b:FindFirstChild("CNP_GlassStroke")
            if st then
                st.Color = Color3.fromRGB(255, 105, 150)
                st.Thickness = 1
                st.Transparency = state and 0.2 or 0.35
            end
        else
            b.BackgroundColor3 = state and onCol or offCol
            b.BackgroundTransparency = 0
            lbl.TextColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(90, 50, 70)
            tStroke.Color = state and Color3.fromRGB(255, 160, 190) or UI.line
            tStroke.Transparency = state and 0.2 or 0.5
        end
    end
    paint()

    b.MouseEnter:Connect(function()
        if uiGlassOn then
            b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            b.BackgroundTransparency = state and 0.5 or 0.6
        else
            b.BackgroundColor3 = state and onHover or offHover
        end
    end)
    b.MouseLeave:Connect(function()
        paint()
    end)

    local last = 0
    local function flashWhite()
        -- nháy trắng khi bật/tắt
        pcall(function()
            local prevCol = b.BackgroundColor3
            local prevTr = b.BackgroundTransparency
            b.BackgroundColor3 = Color3.new(1, 1, 1)
            b.BackgroundTransparency = 0.15
            task.delay(0.08, function()
                if not b or not b.Parent then return end
                paint()
            end)
        end)
    end
    local function toggle()
        local now = tick()
        if now - last < 0.25 then return end
        last = now
        pcall(xmasClickFX, b)
        state = not state
        flashWhite()
        paint()
        pcall(callback, state)
    end
    b.Activated:Connect(toggle)
    b.Parent = parent
    return b, function(force)
        if force == nil then return state end
        state = force and true or false
        paint()
        return state
    end
end

function UI.action(parent, order, text, callback)
    local b, lbl = UI.rowBase(parent, order, text)
    lbl.TextSize = 14
    local arrow = Instance.new("TextLabel", b)
    arrow.BackgroundTransparency = 1
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, -12, 0.5, 0)
    arrow.Size = UDim2.fromOffset(16, 18)
    arrow.Font = UI.font
    arrow.TextSize = 17
    arrow.TextYAlignment = Enum.TextYAlignment.Center
    arrow.TextColor3 = UI.dim
    arrow.Text = "›"
    arrow.Active = false
    arrow.ZIndex = 2

    local hit = Instance.new("TextButton", b)
    hit.Size = UDim2.fromScale(1, 1)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.ZIndex = 5
    hit.Active = true
    hit.AutoButtonColor = false
    hit.BorderSizePixel = 0

    local last = 0
    local function fire()
        local now = tick()
        if now - last < 0.25 then return end
        last = now
        pcall(xmasClickFX, b)
        softTween(arrow, { TextColor3 = UI.accent }, 0.08)
        task.delay(0.12, function()
            if arrow and arrow.Parent then
                softTween(arrow, { TextColor3 = UI.dim }, 0.2)
            end
        end)
        pcall(callback)
    end
    hit.Activated:Connect(fire)
    return b
end

function UI.switch(parent, order, label, leftText, rightText, initialRight, callback)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, isMobile and 34 or 36)
    wrap.BackgroundColor3 = UI.row
    wrap.BackgroundTransparency = 0.05
    wrap.BorderSizePixel = 0
    Instance.new("UICorner", wrap).CornerRadius = UDim.new(0, UI.corner)
    wrap.LayoutOrder = order; wrap.Parent = parent

    local title = Instance.new("TextLabel", wrap)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(0.38, 0, 1, 0)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.Font = UI.font; title.TextSize = 16; title.TextColor3 = UI.text
    title.TextXAlignment = Enum.TextXAlignment.Left; title.Text = label

    local seg = Instance.new("Frame", wrap)
    seg.Size = UDim2.new(0.55, -16, 0, 28)
    seg.AnchorPoint = Vector2.new(1, 0.5)
    seg.Position = UDim2.new(1, -10, 0.5, 0)
    seg.BackgroundColor3 = UI.off; seg.BorderSizePixel = 0
    Instance.new("UICorner", seg).CornerRadius = UDim.new(1, 0)

    local function mk(txt, isRight)
        local b = Instance.new("TextButton", seg)
        b.Size = UDim2.new(0.5, -2, 1, -4)
        b.Position = isRight and UDim2.new(0.5, 1, 0, 2) or UDim2.new(0, 2, 0, 2)
        b.BackgroundColor3 = UI.row; b.BackgroundTransparency = 1
        b.Text = txt; b.Font = UI.font; b.TextSize = 14
        b.TextColor3 = UI.dim; b.BorderSizePixel = 0; b.AutoButtonColor = false
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        return b
    end
    local leftBtn = mk(leftText, false)
    local rightBtn = mk(rightText, true)
    local isRight = initialRight and true or false
    local function paint()
        if isRight then
            leftBtn.BackgroundTransparency = 1; leftBtn.TextColor3 = UI.dim
            rightBtn.BackgroundTransparency = 0
            rightBtn.BackgroundColor3 = UI.accent
            rightBtn.TextColor3 = Color3.new(1,1,1)
        else
            rightBtn.BackgroundTransparency = 1; rightBtn.TextColor3 = UI.dim
            leftBtn.BackgroundTransparency = 0
            leftBtn.BackgroundColor3 = UI.accent
            leftBtn.TextColor3 = Color3.new(1,1,1)
        end
    end
    paint()
    bindClick(leftBtn, function()
        if isRight then isRight = false; paint(); callback(false) end
    end)
    bindClick(rightBtn, function()
        if not isRight then isRight = true; paint(); callback(true) end
    end)
    return wrap
end

function UI.separator(parent, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -16, 0, 1)
    f.BackgroundColor3 = UI.line
    f.BackgroundTransparency = 0.55
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.Parent = parent
    return f
end

function UI.slider(parent, order, label, minV, maxV, curV, callback, tall, hideMinNumber)
    local h = tall and (isMobile and 72 or 78) or (isMobile and 54 or 58)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, h)
    wrap.BackgroundColor3 = UI.row
    wrap.BackgroundTransparency = 0.05
    wrap.BorderSizePixel = 0; wrap.LayoutOrder = order
    Instance.new("UICorner", wrap).CornerRadius = UDim.new(0, UI.corner)
    local st = Instance.new("UIStroke", wrap)
    st.Color = UI.line; st.Transparency = 0.55; st.Thickness = 1
    wrap.Parent = parent

    local function formatLabel(v)
        if hideMinNumber and v <= minV then
            return label
        end
        return label .. ": " .. tostring(v)
    end

    local lbl = Instance.new("TextLabel", wrap)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -28, 0, tall and 22 or 18)
    lbl.Position = UDim2.new(0, 14, 0, tall and 6 or 4)
    lbl.Font = UI.font; lbl.TextSize = tall and 18 or 16; lbl.TextColor3 = UI.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = formatLabel(curV)

    local barH = tall and 10 or 6
    local barY = tall and 40 or 30
    local knS = tall and 18 or 14
    -- full width track (pink theme), knob stays inside ends
    local bar = Instance.new("Frame", wrap)
    bar.Size = UDim2.new(1, -20, 0, barH)
    bar.Position = UDim2.new(0, 10, 0, barY)
    bar.BackgroundColor3 = Color3.fromRGB(255, 210, 225)
    bar.BorderSizePixel = 0
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    local r = math.clamp((curV - minV) / math.max(maxV - minV, 1), 0, 1)
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new(r, 0, 1, 0)
    fill.BackgroundColor3 = UI.accent
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local kn = Instance.new("Frame", bar)
    kn.Size = UDim2.fromOffset(knS, knS)
    kn.AnchorPoint = Vector2.new(0.5, 0.5)
    kn.Position = UDim2.new(r, 0, 0.5, 0)
    kn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    kn.BorderSizePixel = 0
    kn.ZIndex = 2
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)

    local hit = Instance.new("TextButton", bar)
    hit.Size = UDim2.new(1, 0, 0, 28)
    hit.Position = UDim2.new(0, 0, 0.5, -14)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Active = true
    hit.ZIndex = 3
    local dragging = false
    local function update(x)
        local w = math.max(bar.AbsoluteSize.X, 1)
        local pos = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
        local v = math.floor(minV + (maxV - minV) * pos + 0.5)
        fill.Size = UDim2.new(pos, 0, 1, 0)
        kn.Position = UDim2.new(pos, 0, 0.5, 0)
        lbl.Text = formatLabel(v)
        callback(v)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; update(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
           or i.UserInputType == Enum.UserInputType.Touch) then
            update(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return wrap
end
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "CNP_Panel"; mainGui.ResetOnSpawn = false
mainGui.DisplayOrder = 2147483647
pcall(function() mainGui.OnTopOfCoreBlur = true end)
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mainGui.IgnoreGuiInset = true
pcall(function() mainGui.Parent = game:GetService("CoreGui") end)
if not mainGui.Parent then mainGui.Parent = pg end
mainGui.Enabled = true
pcall(function() bindPanelFonts(mainGui) end)
local mainFrame = Instance.new("Frame", mainGui)
do
    -- 1 size cho cả mobile + PC
    local mw, mh = 720, 440
    mainFrame.Size = UDim2.new(0, mw, 0, mh)
    local vp = getViewport()
    local px = math.floor((vp.X - mw) * 0.5)
    local py = math.max(4, math.floor((vp.Y - mh) * 0.5))
    mainFrame.Position = UDim2.fromOffset(px, py)
end
mainFrame.BackgroundTransparency = 1
mainFrame.BorderSizePixel = 0
mainFrame.Active = true

local panelClip = Instance.new("CanvasGroup", mainFrame)
panelClip.Name = "PanelClip"
panelClip.Size = UDim2.fromScale(1, 1)
panelClip.BackgroundColor3 = UI.bg
panelClip.BorderSizePixel = 0
panelClip.GroupTransparency = 0
Instance.new("UICorner", panelClip).CornerRadius = UDim.new(0, 14)
do
    local st = Instance.new("UIStroke", panelClip)
    st.Color = UI.line
    st.Transparency = 0.25
    st.Thickness = 1.5
end

UI.full = mainFrame.Size
local function panelParent()
    return panelClip
end

local dragBar = Instance.new("Frame", panelClip)
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 40)
dragBar.BackgroundColor3 = UI.bg
dragBar.BackgroundTransparency = 0
dragBar.BorderSizePixel = 0
dragBar.Active = true
dragBar.ZIndex = 60

local topBar = Instance.new("TextLabel", dragBar)
topBar.Size = UDim2.new(1, -70, 1, 0)
topBar.BackgroundTransparency = 1
topBar.Text = "ꕤ sabrine painel ꕤ"
topBar.TextColor3 = Color3.fromRGB(255, 105, 150)
topBar.Font = UI.titleFont
topBar.TextSize = 17
topBar.TextXAlignment = Enum.TextXAlignment.Left
topBar.Active = false
topBar.ZIndex = 61
Instance.new("UIPadding", topBar).PaddingLeft = UDim.new(0, 18)

local minBtn = Instance.new("TextButton", panelClip)
minBtn.Size = UDim2.fromOffset(30, 30)
minBtn.Position = UDim2.new(1, -62, 0, 4)
minBtn.BackgroundTransparency = 1
minBtn.TextColor3 = UI.dim
minBtn.Font = UI.font
minBtn.TextSize = 22
minBtn.Text = "-"
minBtn.BorderSizePixel = 0
minBtn.ZIndex = 62
minBtn.Active = true

local closeBtnMain = Instance.new("TextButton", panelClip)
closeBtnMain.Size = UDim2.fromOffset(30, 30)
closeBtnMain.Position = UDim2.new(1, -30, 0, 4)
closeBtnMain.BackgroundTransparency = 1
closeBtnMain.TextColor3 = UI.dim
closeBtnMain.Font = UI.font
closeBtnMain.TextSize = 20
closeBtnMain.Text = "×"
closeBtnMain.BorderSizePixel = 0
closeBtnMain.ZIndex = 62
closeBtnMain.Active = true

local titleLine = Instance.new("Frame", panelClip)
titleLine.Size = UDim2.new(1, 0, 0, 1)
titleLine.Position = UDim2.new(0, 0, 0, 40)
titleLine.BackgroundColor3 = UI.line
titleLine.BackgroundTransparency = 0.35
titleLine.BorderSizePixel = 0
titleLine.ZIndex = 60
local tabBar = Instance.new("Frame", panelClip)
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -16, 0, 28)
tabBar.Position = UDim2.new(0, 8, 0, 44)
tabBar.BackgroundTransparency = 1
tabBar.ZIndex = 60

local tabMainBtn = Instance.new("TextButton", tabBar)
tabMainBtn.Size = UDim2.new(0.5, -4, 1, 0)
tabMainBtn.Position = UDim2.new(0, 0, 0, 0)
tabMainBtn.BackgroundTransparency = 1
tabMainBtn.Text = "Main"
tabMainBtn.Font = UI.titleFont
tabMainBtn.TextSize = 14
tabMainBtn.TextColor3 = Color3.fromRGB(255, 105, 150)
tabMainBtn.ZIndex = 61

local tabUiBtn = Instance.new("TextButton", tabBar)
tabUiBtn.Size = UDim2.new(0.5, -4, 1, 0)
tabUiBtn.Position = UDim2.new(0.5, 4, 0, 0)
tabUiBtn.BackgroundTransparency = 1
tabUiBtn.Text = "UI"
tabUiBtn.Font = UI.font
tabUiBtn.TextSize = 14
tabUiBtn.TextColor3 = UI.dim
tabUiBtn.ZIndex = 61

local tabUnderline = Instance.new("Frame", tabBar)
tabUnderline.Size = UDim2.new(0.5, -8, 0, 2)
tabUnderline.Position = UDim2.new(0, 4, 1, -2)
tabUnderline.BackgroundColor3 = Color3.fromRGB(255, 105, 150)
tabUnderline.BorderSizePixel = 0
tabUnderline.ZIndex = 61

makeDraggable(mainFrame, dragBar, 6)
local panelBg = Instance.new("ImageLabel", panelClip)
panelBg.Name = "PanelBg"
panelBg.Size = UDim2.fromScale(1, 1)
panelBg.Position = UDim2.fromScale(0, 0)
panelBg.BackgroundTransparency = 1
panelBg.ImageTransparency = 1
panelBg.Image = ""
panelBg.ScaleType = Enum.ScaleType.Crop
panelBg.ResampleMode = Enum.ResamplerMode.Default
panelBg.ZIndex = 0
panelBg.Active = false
panelBg.ClipsDescendants = true

local panelScale = Instance.new("UIScale", mainFrame)
panelScale.Scale = 1

local scroll, uiScroll
local function applyGlassButtons(on)
    uiGlassOn = on and true or false
    local pink = Color3.fromRGB(255, 105, 150)
    local dark = Color3.fromRGB(90, 50, 70)
    local white = Color3.new(1, 1, 1)

    local function style(b)
        local isBtn = b:IsA("TextButton")
        if not (isBtn or b:IsA("Frame")) then return end
        if b.BackgroundTransparency >= 1 or (b.Size.Y.Offset > 0 and b.Size.Y.Offset < 20) then return end
        if b.Name == "DragBar" or b.Name == "PetalLayer" or b.Name == "panelClip" then return end

        if b:GetAttribute("BaseTrans") == nil then
            b:SetAttribute("BaseTrans", b.BackgroundTransparency)
            b:SetAttribute("BaseColor", b.BackgroundColor3)
        end
        for _, n in ipairs({"CNP_GlassStroke", "CNP_GlassGrad", "CNP_GlassHighlight"}) do
            local old = b:FindFirstChild(n)
            if old then old:Destroy() end
        end

        local label, state = nil, nil
        for _, d in ipairs(b:GetChildren()) do
            if d:IsA("TextLabel") then
                local t = string.lower(d.Text or "")
                for _, w in ipairs({": on", ": bật", ": ativado"}) do
                    if t:find(w, 1, true) then label, state = d, true end
                end
                for _, w in ipairs({": off", ": tắt", ": desativado"}) do
                    if t:find(w, 1, true) then label, state = d, false end
                end
            end
        end
        if state == nil and isBtn then
            local t = string.lower(b.Text or "")
            for _, w in ipairs({": on", ": bật", ": ativado"}) do
                if t:find(w, 1, true) then state = true end
            end
            for _, w in ipairs({": off", ": tắt", ": desativado"}) do
                if t:find(w, 1, true) then state = false end
            end
        end

        local corner = b:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", b)

        if on then
            corner.CornerRadius = (b.Size.Y.Offset > 0 and b.Size.Y.Offset <= 40) and UDim.new(1, 0) or UDim.new(0, 16)
            b.BackgroundColor3 = white
            b.BackgroundTransparency = state and 0.58 or 0.68
            if isBtn then b.AutoButtonColor = false end

            local st = Instance.new("UIStroke")
            st.Name = "CNP_GlassStroke"
            st.Color = pink
            st.Thickness = 1
            st.Transparency = state and 0.2 or 0.4
            st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            st.Parent = b

            local g = Instance.new("UIGradient")
            g.Name = "CNP_GlassGrad"
            g.Rotation = 90
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 230, 240)),
            })
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(0.5, 0.45),
                NumberSequenceKeypoint.new(1, 0.6),
            })
            g.Parent = b

            if label then label.TextColor3 = state and pink or dark end
            if isBtn and b.Text ~= "" then b.TextColor3 = state and pink or dark end
        else
            corner.CornerRadius = UDim.new(0, UI.corner)
            b.BackgroundColor3 = b:GetAttribute("BaseColor") or UI.row
            b.BackgroundTransparency = b:GetAttribute("BaseTrans") or 0
            if label then
                if state == true then
                    b.BackgroundColor3 = UI.accent
                    b.BackgroundTransparency = 0
                    label.TextColor3 = white
                elseif state == false then
                    b.BackgroundColor3 = UI.off
                    b.BackgroundTransparency = 0
                    label.TextColor3 = dark
                else
                    label.TextColor3 = dark
                end
            elseif isBtn then
                local t = string.lower(b.Text or "")
                local looksOn = t:find(": on", 1, true) or t:find(": bật", 1, true) or t:find(": ativado", 1, true)
                local looksOff = t:find(": off", 1, true) or t:find(": tắt", 1, true) or t:find(": desativado", 1, true)
                if looksOn then
                    b.BackgroundColor3 = UI.accent
                    b.BackgroundTransparency = 0
                    b.TextColor3 = white
                elseif looksOff then
                    b.BackgroundColor3 = UI.off
                    b.BackgroundTransparency = 0
                    b.TextColor3 = dark
                else
                    b.TextColor3 = UI.text
                end
            end
        end

        for _, d in ipairs(b:GetChildren()) do
            if d:IsA("Frame") and d:FindFirstChildOfClass("TextButton") then
                d.BackgroundTransparency = on and 0.6 or 0
            end
        end
    end

    for _, container in ipairs({scroll, uiScroll}) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                style(child)
            end
            for _, child in ipairs(container:GetDescendants()) do
                if child:IsA("TextButton") then
                    style(child)
                end
            end
        end
    end
end
-- fall effects removed
local function setFallEffects(_ids)
    -- no-op
end

local contentTop = 76
scroll = Instance.new("ScrollingFrame", panelClip)
scroll.Name = "MainScroll"
scroll.Size = UDim2.new(1, -18, 1, -contentTop - 8)
scroll.Position = UDim2.new(0, 9, 0, contentTop)
scroll.BackgroundTransparency = 1; scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 0
scroll.ScrollBarImageTransparency = 1
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.ScrollingEnabled = true
scroll.Active = true
scroll.Selectable = false
scroll.ElasticBehavior = Enum.ElasticBehavior.Never
scroll.ClipsDescendants = true
scroll.ZIndex = 4
scroll.Visible = true
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)

uiScroll = Instance.new("ScrollingFrame", panelClip)
uiScroll.Name = "UIScroll"
uiScroll.Size = UDim2.new(1, -18, 1, -contentTop - 8)
uiScroll.Position = UDim2.new(0, 9, 0, contentTop)
uiScroll.BackgroundTransparency = 1
uiScroll.BorderSizePixel = 0
uiScroll.ScrollBarThickness = 0
uiScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
uiScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
uiScroll.ScrollingDirection = Enum.ScrollingDirection.Y
uiScroll.ScrollingEnabled = true
uiScroll.ElasticBehavior = Enum.ElasticBehavior.Never
uiScroll.ClipsDescendants = true
uiScroll.Visible = false
uiScroll.ZIndex = 4
do
    local lay = Instance.new("UIListLayout", uiScroll)
    lay.Padding = UDim.new(0, 8)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        uiScroll.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 20)
    end)
end
do
    local pad = Instance.new("UIPadding", uiScroll)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 16)
end

-- panel size removed

local function CNP_BuildIconSize()
-- Mini icon size: Small / Medium / Large
local iconSizeRow = Instance.new("Frame", uiScroll)
iconSizeRow.Size = UDim2.new(1, -16, 0, 48)
iconSizeRow.BackgroundColor3 = Color3.fromRGB(255, 240, 245)
iconSizeRow.BackgroundTransparency = 0
iconSizeRow.BorderSizePixel = 0
iconSizeRow.LayoutOrder = 1
Instance.new("UICorner", iconSizeRow).CornerRadius = UDim.new(0, UI.corner)
do
    local ist = Instance.new("UIStroke", iconSizeRow)
    ist.Color = UI.line
    ist.Thickness = 1.2
    ist.Transparency = 0.35
end

local iconSizeLbl = Instance.new("TextLabel", iconSizeRow)
iconSizeLbl.Size = UDim2.new(1, -12, 0, 16)
iconSizeLbl.Position = UDim2.fromOffset(12, 2)
iconSizeLbl.BackgroundTransparency = 1
iconSizeLbl.Font = UI.titleFont
iconSizeLbl.TextSize = 12
iconSizeLbl.TextColor3 = UI.accent
iconSizeLbl.TextXAlignment = Enum.TextXAlignment.Left
iconSizeLbl.Text = T("icon size", "size icon", "tamanho ícone")

local iconBtnRow = Instance.new("Frame", iconSizeRow)
iconBtnRow.Size = UDim2.new(1, -16, 0, 22)
iconBtnRow.Position = UDim2.new(0, 8, 0, 18)
iconBtnRow.BackgroundTransparency = 1
local iconBtnLay = Instance.new("UIListLayout", iconBtnRow)
iconBtnLay.FillDirection = Enum.FillDirection.Horizontal
iconBtnLay.Padding = UDim.new(0, 6)
iconBtnLay.HorizontalAlignment = Enum.HorizontalAlignment.Center

local ICON_SIZES = {
    small = 40,
    medium = 56,
    large = 76,
}
local currentIconSizeKey = "medium"

local function applyMiniIconSize(key)
    currentIconSizeKey = key
    local px = ICON_SIZES[key] or 56
    -- miniIcon may be created later; store target and apply if exists
    _G.CNP_MiniIconSize = px
    pcall(function()
        local g = pg:FindFirstChild("CNP_MiniIcon")
            or (game:GetService("CoreGui"):FindFirstChild("CNP_MiniIcon"))
        if g then
            local btn = g:FindFirstChildOfClass("ImageButton")
            if btn then
                btn.Size = UDim2.fromOffset(px, px)
            end
        end
    end)
    -- also direct ref if already in scope later
    if rawget(_G, "CNP_ApplyMiniIconSize") then
        pcall(_G.CNP_ApplyMiniIconSize, px)
    end
end

local iconSizeBtns = {}
for _, key in ipairs({"small", "medium", "large"}) do
    local label = key == "small" and T("S", "S", "P")
        or key == "medium" and T("M", "M", "M")
        or T("L", "L", "G")
    local full = key == "small" and T("Small", "Nhỏ", "Pequeno")
        or key == "medium" and T("Medium", "Vừa", "Médio")
        or T("Large", "Lớn", "Grande")
    local b = Instance.new("TextButton", iconBtnRow)
    b.Size = UDim2.new(0, 0, 1, 0)
    b.AutomaticSize = Enum.AutomaticSize.X
    b.BackgroundColor3 = (key == "medium") and UI.accent or Color3.fromRGB(255, 228, 236)
    b.Text = full
    b.TextColor3 = (key == "medium") and Color3.new(1, 1, 1) or UI.accent
    b.Font = UI.titleFont
    b.TextSize = 11
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    do
        local bst = Instance.new("UIStroke", b)
        bst.Name = "IconSizeStroke"
        bst.Color = (key == "medium") and Color3.fromRGB(255, 160, 190) or UI.line
        bst.Thickness = 1
        bst.Transparency = (key == "medium") and 0.2 or 0.4
    end
    local pad = Instance.new("UIPadding", b)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    iconSizeBtns[key] = b
    b.Activated:Connect(function()
        for k, btn in pairs(iconSizeBtns) do
            local on = (k == key)
            btn.BackgroundColor3 = on and UI.accent or Color3.fromRGB(255, 228, 236)
            btn.TextColor3 = on and Color3.new(1, 1, 1) or UI.accent
            local bst = btn:FindFirstChild("IconSizeStroke")
            if bst then
                bst.Color = on and Color3.fromRGB(255, 160, 190) or UI.line
                bst.Transparency = on and 0.2 or 0.4
            end
        end
        applyMiniIconSize(key)
    end)
end

end
CNP_BuildIconSize()

local function CNP_BuildBgCells()
-- Background: one cell per option (Default + artists)
local BG_LIST = {
    { id = nil,                 name = "Default" },
    { id = 82378348105599,      name = "Bruno Mars" },
    { id = 89418053501480,      name = "Taylor Swift" },
    { id = 112378753926107,     name = "Billie Eilish" },
    { id = 90417503248872,      name = "Ariana Grande" },
    { id = 118442818024999,     name = "Sabrina Carpenter" },
    { id = 137906043084782,     name = "Olivia Rodrigo" },
    { id = 78112680562137,      name = "Katy Perry" },
    { id = 104339341051573,     name = "Melanie Martinez" },
    { id = 82392618559505,      name = "Britney Spears" },
    { id = 120387396126187,     name = "Paris Hilton" },
    { id = 72910907433199,      name = "Justin Bieber" },
}
local selectedBg = nil
local bgCells = {}

local function setBgCellSelected(selectedId)
    for _, cell in ipairs(bgCells) do
        local on = (cell.id == selectedId) or (selectedId == nil and cell.id == nil)
        cell.btn.BackgroundColor3 = on and UI.accent or Color3.fromRGB(255, 240, 245)
        cell.btn.TextColor3 = on and Color3.new(1, 1, 1) or UI.accent
        if cell.stroke then
            cell.stroke.Color = on and Color3.fromRGB(255, 160, 190) or UI.line
            cell.stroke.Transparency = on and 0.15 or 0.4
            cell.stroke.Thickness = on and 1.6 or 1.1
        end
    end
end

local function applyBackground(entry)
    if not entry or entry.id == nil then
        selectedBg = nil
        panelBg.Image = ""
        panelBg.ImageTransparency = 1
        panelClip.BackgroundTransparency = 0
        dragBar.BackgroundTransparency = 0
        setFallEffects({})
        applyGlassButtons(false)
        setBgCellSelected(nil)
        return
    end
    selectedBg = entry.id
    panelBg.Image = "rbxassetid://" .. tostring(entry.id)
    panelBg.ImageTransparency = 0.12
    panelBg.ImageColor3 = Color3.new(1, 1, 1)
    panelClip.BackgroundTransparency = 0.55
    dragBar.BackgroundTransparency = 0.7
    setFallEffects({})
    applyGlassButtons(true)
    task.delay(0.15, function()
        if uiGlassOn then applyGlassButtons(true) end
    end)
    setBgCellSelected(entry.id)
end

local bgListFrame = Instance.new("Frame", uiScroll)
bgListFrame.Size = UDim2.new(1, -12, 0, 0)
bgListFrame.AutomaticSize = Enum.AutomaticSize.Y
bgListFrame.BackgroundTransparency = 1
bgListFrame.LayoutOrder = 2
local bgListLay = Instance.new("UIListLayout", bgListFrame)
bgListLay.Padding = UDim.new(0, 6)
bgListLay.SortOrder = Enum.SortOrder.LayoutOrder

for i, entry in ipairs(BG_LIST) do
    local b = Instance.new("TextButton", bgListFrame)
    b.Size = UDim2.new(1, 0, 0, 34)
    b.LayoutOrder = i
    b.BackgroundColor3 = Color3.fromRGB(255, 240, 245)
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Font = UI.titleFont
    b.TextSize = 13
    b.TextColor3 = UI.accent
    b.Text = "♡ " .. entry.name .. " ♡"
    b.TextTruncate = Enum.TextTruncate.None
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", b)
    st.Color = UI.line
    st.Thickness = 1.1
    st.Transparency = 0.4
    table.insert(bgCells, { id = entry.id, btn = b, stroke = st })
    b.Activated:Connect(function()
        applyBackground(entry)
    end)
end
-- default selected look
setBgCellSelected(nil)

end
CNP_BuildBgCells()

local function showTab(which)
    local main = which == "main"
    scroll.Visible = main
    uiScroll.Visible = not main
    tabMainBtn.TextColor3 = main and Color3.fromRGB(255, 105, 150) or UI.dim
    tabUiBtn.TextColor3 = (not main) and Color3.fromRGB(255, 105, 150) or UI.dim
    tabMainBtn.Font = main and UI.titleFont or UI.font
    tabUiBtn.Font = (not main) and UI.titleFont or UI.font
    tabUnderline.Position = main and UDim2.new(0, 4, 1, -2) or UDim2.new(0.5, 4, 1, -2)
end
tabMainBtn.Activated:Connect(function() showTab("main") end)
tabUiBtn.Activated:Connect(function() showTab("ui") end)
do
    local lay = Instance.new("UIListLayout", scroll)
    lay.Padding = UDim.new(0, 4)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    local function refreshCanvas()
        local h = lay.AbsoluteContentSize.Y + 12
        scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(h, 1))
        -- clamp scroll position so it cannot go past end
        local maxY = math.max(0, scroll.CanvasSize.Y.Offset - scroll.AbsoluteSize.Y)
        if scroll.CanvasPosition.Y > maxY then
            scroll.CanvasPosition = Vector2.new(0, maxY)
        end
    end
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshCanvas)
    scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshCanvas)
    task.defer(refreshCanvas)
end
do
    local pad = Instance.new("UIPadding", scroll)
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 16)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 2)
end

local isMini = false
local setSpeedToggleState -- filled after toggle create
local function applySpeedEnabled(v, fromFloat)
    if speedEnabled == v then
        if _G.CNP_SpeedFloatPaint then _G.CNP_SpeedFloatPaint() end
        return
    end
    speedEnabled = v
    if not v then
        renderFlickTarget = 0
        speedResetUnlock()
        local hum = speedHumanoid or (player.Character and player.Character:FindFirstChildOfClass("Humanoid"))
        if hum and not hum.PlatformStand and not coilSpeedBoost then
            hum.WalkSpeed = BASE_SPEED
        end
    end
    if setSpeedToggleState and not fromFloat then
        -- already set by toggle
    elseif setSpeedToggleState and fromFloat then
        setSpeedToggleState(v)
    end
    if _G.CNP_SpeedFloatPaint then _G.CNP_SpeedFloatPaint() end
end

local _, setSpeedToggle = UI.toggle(scroll, 1, T("speed", "tốc độ", "velocidade"), false, function(v)
    applySpeedEnabled(v, false)
end)
setSpeedToggleState = setSpeedToggle

-- Nút dưới Speed: hiện / ẩn floating button
UI.toggle(scroll, 1.05, T("Floating Button", "Floating Button", "Floating Button"), false, function(show)
    if _G.CNP_SpeedFloatGui then
        _G.CNP_SpeedFloatGui.Enabled = show and true or false
    end
end)

-- Floating ♡ Speed ♡ ON/OFF (kéo được, theme panel) - ẩn mặc định
do
    local floatGui = Instance.new("ScreenGui")
    floatGui.Name = "CNP_SpeedFloat"
    floatGui.ResetOnSpawn = false
    floatGui.IgnoreGuiInset = true
    floatGui.DisplayOrder = 2147483645
    floatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    floatGui.Enabled = false -- chỉ hiện khi bật floating speed
    pcall(function() floatGui.Parent = game:GetService("CoreGui") end)
    if not floatGui.Parent then floatGui.Parent = pg end
    _G.CNP_SpeedFloatGui = floatGui

    local btn = Instance.new("TextButton", floatGui)
    btn.Name = "SpeedFloatBtn"
    btn.Size = UDim2.fromOffset(isMobile and 150 or 168, isMobile and 40 or 44)
    btn.Position = UDim2.new(0.5, isMobile and -75 or -84, 0.78, 0)
    btn.BackgroundColor3 = UI.off
    btn.BackgroundTransparency = 0
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = UI.titleFont
    btn.TextSize = 15
    btn.TextColor3 = UI.text
    btn.Text = "♡ Speed ♡  OFF"
    btn.ZIndex = 20
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", btn)
    st.Color = UI.line
    st.Thickness = 1.3
    st.Transparency = 0.3

    local function paintFloat()
        if speedEnabled then
            btn.BackgroundColor3 = UI.accent
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Text = "♡ Speed ♡  ON"
            st.Color = Color3.fromRGB(255, 160, 190)
            st.Transparency = 0.15
        else
            btn.BackgroundColor3 = UI.off
            btn.TextColor3 = UI.text
            btn.Text = "♡ Speed ♡  OFF"
            st.Color = UI.line
            st.Transparency = 0.3
        end
    end
    paintFloat()
    _G.CNP_SpeedFloatPaint = paintFloat

    local dragging, dragStart, startPos, moved = false, nil, nil, false
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = btn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - dragStart
            if math.abs(d.X) > 4 or math.abs(d.Y) > 4 then moved = true end
            btn.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    btn.Activated:Connect(function()
        if moved then return end
        local v = not speedEnabled
        speedEnabled = v
        if not v then
            renderFlickTarget = 0
            speedResetUnlock()
            local hum = speedHumanoid or (player.Character and player.Character:FindFirstChildOfClass("Humanoid"))
            if hum and not hum.PlatformStand and not coilSpeedBoost then
                hum.WalkSpeed = BASE_SPEED
            end
        end
        if setSpeedToggleState then setSpeedToggleState(v) end
        paintFloat()
    end)
end

do
    local function actualFromDisp(d)
        d = math.clamp(tonumber(d) or 0, 0, 100)
        return math.floor(120 + (d / 100) * (1000 - 120) + 0.5)
    end
    local function dispFromActual(a)
        a = math.clamp(tonumber(a) or 120, 120, 1000)
        return math.floor((a - 120) / (1000 - 120) * 100 + 0.5)
    end
    local initDisp = dispFromActual(SPEED_VALUE)
    UI.slider(scroll, 2, T("speed value", "giá trị tốc độ", "valor da velocidade"), 0, 100, initDisp, function(d)
        SPEED_VALUE = actualFromDisp(d)
    end, true, true)
end
UI.switch(scroll, 2.1,
    T("mode", "chế độ", "modo"),
    T("no flick", "không flick", "sem flick"),
    T("flick", "flick", "flick"),
    false,
    function(isFlick)
        speedMode = isFlick and "flick" or "noflick"
    end
)
UI.toggle(scroll, 14, T("no reload animation", "tắt anim nạp đạn", "sem animação de reload"), noReloadActive, function(v) noReloadActive = v end)

-- separator removed


local function CNP_Features()
-- HOTBAR (for mobile)
local Hotbar = { active = false, gui = nil, conns = {} }

local function destroyHotbar()
    for _, c in ipairs(Hotbar.conns) do
        pcall(function() c:Disconnect() end)
    end
    for i = #Hotbar.conns, 1, -1 do Hotbar.conns[i] = nil end
    if Hotbar.gui then
        pcall(function() Hotbar.gui:Destroy() end)
        Hotbar.gui = nil
    end
    local old = pg:FindFirstChild("QuickEquipBarGui")
    if old then pcall(function() old:Destroy() end) end
    Hotbar.active = false
end

local function initHotbar()
    if Hotbar.gui then return end
    destroyHotbar()
    Hotbar.active = true

    local MAX_ITEMS = 8
    local SLOT_SIZE = 50
    local SLOT_GAP = 6
    local PAD = 4

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "QuickEquipBarGui"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 50
    pcall(function() screenGui.Parent = game:GetService("CoreGui") end)
    if not screenGui.Parent then screenGui.Parent = pg end
    Hotbar.gui = screenGui

    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0.5, 1) -- grow from center-bottom, no jump when width changes
    bar.Size = UDim2.new(0, SLOT_SIZE + PAD * 2, 0, SLOT_SIZE + PAD * 2)
    bar.Position = UDim2.new(0.5, 0, 1, -86)
    bar.BackgroundColor3 = UI.bg
    bar.BackgroundTransparency = 0.6
    bar.BorderSizePixel = 0
    bar.Active = true
    bar.Parent = screenGui
    makeDraggable(bar, bar)

    local barPad = Instance.new("UIPadding")
    barPad.PaddingTop = UDim.new(0, PAD)
    barPad.PaddingBottom = UDim.new(0, PAD)
    barPad.PaddingLeft = UDim.new(0, PAD)
    barPad.PaddingRight = UDim.new(0, PAD)
    barPad.Parent = bar

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Horizontal
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.VerticalAlignment = Enum.VerticalAlignment.Center
    list.Padding = UDim.new(0, SLOT_GAP)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = bar

    -- only change SIZE; never reset Position (keeps drag place, no tè le)
    local function updateBarWidth(count)
        local shown = math.max(1, math.clamp(count, 0, MAX_ITEMS))
        local width = shown * SLOT_SIZE + (shown - 1) * SLOT_GAP + PAD * 2
        local height = SLOT_SIZE + PAD * 2
        if bar.Size.X.Offset ~= width or bar.Size.Y.Offset ~= height then
            bar.Size = UDim2.new(0, width, 0, height)
        end
    end

    local function getHumanoid()
        local char = player.Character
        return char and char:FindFirstChildOfClass("Humanoid")
    end

    local function getToolIcon(tool)
        if tool.TextureId and tool.TextureId ~= "" then
            return tool.TextureId
        end
        local handle = tool:FindFirstChild("Handle")
        if handle then
            local decal = handle:FindFirstChildWhichIsA("Decal", true)
            if decal and decal.Texture ~= "" then
                return decal.Texture
            end
            local mesh = handle:FindFirstChildWhichIsA("SpecialMesh", true)
            if mesh and mesh.TextureId ~= "" then
                return mesh.TextureId
            end
        end
        return "rbxasset://textures/ui/GuiImagePlaceholder.png"
    end

    local refreshToken = 0
    local lastToolSig = ""

    local function collectTools()
        local bag = player:FindFirstChildOfClass("Backpack") or bp
        local tools = {}
        local seen = {}
        -- backpack first = same order as default hotbar / backpack list
        if bag then
            for _, item in ipairs(bag:GetChildren()) do
                if item:IsA("Tool") and not seen[item] then
                    seen[item] = true
                    table.insert(tools, item)
                    if #tools >= MAX_ITEMS then return tools end
                end
            end
        end
        if player.Character then
            for _, item in ipairs(player.Character:GetChildren()) do
                if item:IsA("Tool") and not seen[item] then
                    seen[item] = true
                    table.insert(tools, item)
                    if #tools >= MAX_ITEMS then return tools end
                end
            end
        end
        return tools
    end

    local function refreshButtons()
        if not Hotbar.active or not bar.Parent then return end
        refreshToken = refreshToken + 1
        local myToken = refreshToken
        task.defer(function()
            if myToken ~= refreshToken then return end
            if not Hotbar.active or not bar.Parent then return end

        local tools = collectTools()

        -- skip rebuild if same tools + equip state (stops flicker / jump)
        local sigParts = {}
        for _, t in ipairs(tools) do
            sigParts[#sigParts + 1] = tostring(t) .. ":" .. tostring(t.Parent == player.Character)
        end
        local sig = table.concat(sigParts, "|")
        if sig == lastToolSig and #bar:GetChildren() > 2 then
            return
        end
        lastToolSig = sig

        for _, child in ipairs(bar:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        for idx, tool in ipairs(tools) do
            local isEquipped = (tool.Parent == player.Character)
            local btn = Instance.new("TextButton")
            btn.LayoutOrder = idx
            btn.Size = UDim2.new(0, SLOT_SIZE, 0, SLOT_SIZE)
            btn.Text = ""
            btn.AutoButtonColor = true
            btn.BackgroundColor3 = isEquipped
                and Color3.fromRGB(255, 210, 225)
                or Color3.fromRGB(255, 228, 236)
            btn.BackgroundTransparency = isEquipped and 0.62 or 0.78
            btn.BorderSizePixel = 0
            btn.Parent = bar

            if isEquipped then
                local stroke = Instance.new("UIStroke")
                stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                stroke.Color = Color3.fromRGB(0, 162, 255)
                stroke.Transparency = 0.05
                stroke.Thickness = 2
                stroke.Parent = btn
            end

            local slotNum = Instance.new("TextLabel")
            slotNum.Size = UDim2.new(0, 14, 0, 14)
            slotNum.Position = UDim2.new(0, 4, 0, 2)
            slotNum.BackgroundTransparency = 1
            slotNum.Text = tostring(idx)
            slotNum.TextColor3 = isEquipped
                and Color3.fromRGB(145, 215, 255)
                or Color3.fromRGB(200, 205, 215)
            slotNum.TextTransparency = isEquipped and 0.05 or 0.3
            slotNum.Font = Enum.Font.GothamBold
            slotNum.TextSize = 11
            slotNum.TextXAlignment = Enum.TextXAlignment.Left
            slotNum.Parent = btn

            local icon = Instance.new("ImageLabel")
            icon.Size = UDim2.new(0.76, 0, 0.76, 0)
            icon.Position = UDim2.new(0.12, 0, 0.14, 0)
            icon.BackgroundTransparency = 1
            icon.Image = getToolIcon(tool)
            icon.ScaleType = Enum.ScaleType.Fit
            icon.Parent = btn

            btn.MouseButton1Click:Connect(function()
                local hum = getHumanoid()
                if not hum then return end
                if tool.Parent == player.Character then
                    hum:UnequipTools()
                else
                    hum:EquipTool(tool)
                end
                task.defer(refreshButtons)
            end)
        end

        updateBarWidth(#tools)
        end) -- end deferred debounce
    end

    refreshButtons()

    local function bindBag(bag)
        if not bag then return end
        table.insert(Hotbar.conns, bag.ChildAdded:Connect(function()
            lastToolSig = ""
            task.defer(refreshButtons)
        end))
        table.insert(Hotbar.conns, bag.ChildRemoved:Connect(function()
            lastToolSig = ""
            task.defer(refreshButtons)
        end))
    end
    bindBag(player:FindFirstChildOfClass("Backpack") or bp)

    table.insert(Hotbar.conns, player.CharacterAdded:Connect(function(char)
        lastToolSig = ""
        table.insert(Hotbar.conns, char.ChildAdded:Connect(function()
            lastToolSig = ""
            task.defer(refreshButtons)
        end))
        table.insert(Hotbar.conns, char.ChildRemoved:Connect(function()
            lastToolSig = ""
            task.defer(refreshButtons)
        end))
        task.wait(0.2)
        bindBag(player:FindFirstChildOfClass("Backpack"))
        refreshButtons()
    end))
    if player.Character then
        table.insert(Hotbar.conns, player.Character.ChildAdded:Connect(function()
            lastToolSig = ""
            task.defer(refreshButtons)
        end))
        table.insert(Hotbar.conns, player.Character.ChildRemoved:Connect(function()
            lastToolSig = ""
            task.defer(refreshButtons)
        end))
    end

    -- poll: show tools as soon as they appear in backpack (no need to equip first)
    task.spawn(function()
        while Hotbar.active and Hotbar.gui and Hotbar.gui.Parent do
            refreshButtons()
            task.wait(0.35)
        end
    end)
end


UI.action(scroll, 56, T("emote hub", "hub emote", "hub de emotes"), function() loadEmoteHub() end)
UI.toggle(scroll, 15, T("emote tool", "emote tool", "emote tool"), false, function(v)
    setEmoteToolOn(v)
end)
-- cursor + skybox by @3l3vxs_
UI.action(scroll, 56.1, T("cursor changer · @3l3vxs_", "cursor changer · @3l3vxs_", "cursor changer · @3l3vxs_"), function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://luauforge-antiraw.netlify.app/raw/cursor-changer-vDwQBkMcuzzZ0inr0xFEppe"))()
    end)
    if not ok then warn("[panel] cursor changer:", err) end
end)
UI.action(scroll, 56.2, T("skybox changer · @3l3vxs_", "skybox changer · @3l3vxs_", "skybox changer · @3l3vxs_"), function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://luauforge-antiraw.netlify.app/raw/skybox-changer-KzGBF0jjBzMAUgAGWeaFs4Q"))()
    end)
    if not ok then warn("[panel] skybox changer:", err) end
end)
UI.action(scroll, 57.5, T("old sound shoot", "old sound shoot", "old sound shoot"), function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Nightshift485TheSuperhero/OldGunshotMm2HarvesterGingerScopeLuger/refs/heads/main/script.lua"))()
    end)
    if not ok then warn("[panel] old sound shoot:", err) end
end)
UI.action(scroll, 58, T("f3x tool", "công cụ f3x", "ferramenta f3x"), function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet(
            "https://scriptblox.com/raw/Universal-Script-F3X-Tool-44387"
        ))()
    end)
    if not ok then warn("[CNP] F3X load loi: " .. tostring(err)) end
end)
UI.action(scroll, 59, T("tool grip", "cầm tool", "grip da ferramenta"), function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet(
            "https://scriptblox.com/raw/Universal-Script-Tool-grip-script-235304"
        ))()
    end)
    if not ok then warn("[CNP] Tool grip load loi: " .. tostring(err)) end
end)
UI.toggle(scroll, 9, T("hotbar (mobile)", "hotbar (mobile)", "hotbar (mobile)"), false, function(v)
    if v then
        initHotbar()
    else
        destroyHotbar()
    end
end)
UI.separator(scroll, 10.5)
UI.toggle(scroll, 8, T("shiftlock 2023", "shiftlock 2023", "shiftlock 2023"), enableOldShiftLock, function(v)
    enableOldShiftLock = v
    if not v then
        _slWasLocked = false
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.CameraOffset == SHIFTLOCK_2023_OFFSET then
            pcall(function() hum.CameraOffset = Vector3.zero end)
        end
    end
end)
UI.toggle(scroll, 5, T("old mic + cam 2023", "old mic + cam 2023", "old mic + cam 2023"), false, function(v)
    micActive2023 = v
    if v then
        micActiveOld = false
        setMicStyle("2023", true)
    else
        setMicStyle("2023", false)
    end
end)
UI.toggle(scroll, 5.1, T("old mic", "old mic", "old mic"), false, function(v)
    micActiveOld = v
    if v then
        micActive2023 = false
        setMicStyle("old", true)
    else
        setMicStyle("old", false)
    end
end)
local oldAnimOn = false
UI.toggle(scroll, 6, T("old animation", "animation cũ", "animação antiga"), false, function(v)
    oldAnimOn = v
    pcall(function()
        Workspace.Retargeting = v
            and Enum.AnimatorRetargetingMode.Disabled
            or Enum.AnimatorRetargetingMode.Default
    end)
end)
UI.toggle(scroll, 11, T("sound equip gun", "âm thanh cầm súng", "som ao equipar arma"), autoEquipActive, function(v) autoEquipActive = v end)
-- Old Notification Kill (PC mode): changes the MM2 kill feed text (PC & mobile)
local oldKillActive = false
local oldKillHooked = false
do
    local replacements = {
        ["Melee Kill!"] = "Melee Kill! + 250",
        ["Throwing Kill!"] = "Throwing Kill! +100",
    }
    local textConns = setmetatable({}, { __mode = "k" }) -- label -> Text listener
    local watchConns = {}                                  -- container listeners

    local function isTextObj(o) return o:IsA("TextLabel") or o:IsA("TextButton") end

    local function handle(obj)
        if not isTextObj(obj) or textConns[obj] then return end
        local n = replacements[obj.Text]
        if n then obj.Text = n end
        textConns[obj] = obj:GetPropertyChangedSignal("Text"):Connect(function()
            if not oldKillActive then return end
            local r = replacements[obj.Text]
            if r then obj.Text = r end
        end)
    end

    local function containers()
        local list = { player:FindFirstChild("PlayerGui"), Workspace }
        pcall(function() table.insert(list, game:GetService("CoreGui")) end)
        if type(gethui) == "function" then
            pcall(function() table.insert(list, gethui()) end)
        end
        return list
    end

    -- Method 1: hook (PC / strong executors, no delay)
    local function installHook()
        if oldKillHooked then return end
        if type(hookmetamethod) ~= "function" then return end
        oldKillHooked = true
        pcall(function()
            local old
            old = hookmetamethod(game, "__newindex", (newcclosure or function(f) return f end)(
                function(self, key, value)
                    if oldKillActive and key == "Text" and typeof(value) == "string"
                       and typeof(self) == "Instance"
                       and (self:IsA("TextLabel") or self:IsA("TextButton")) then
                        value = replacements[value] or value
                    end
                    return old(self, key, value)
                end))
        end)
    end

    -- Method 2: event-driven watcher (mobile / weak executors).
    -- Replaces the old 0.1s GetDescendants loop, which lagged the game.
    local function startWatch()
        for _, c in ipairs(containers()) do
            table.insert(watchConns, c.DescendantAdded:Connect(function(o)
                if oldKillActive then handle(o) end
            end))
            task.spawn(function()
                local ok, list = pcall(function() return c:GetDescendants() end)
                if not ok then return end
                for i, o in ipairs(list) do
                    if not oldKillActive then return end
                    handle(o)
                    if i % 400 == 0 then task.wait() end
                end
            end)
        end
    end

    local function stopWatch()
        for _, c in ipairs(watchConns) do pcall(function() c:Disconnect() end) end
        for i = #watchConns, 1, -1 do watchConns[i] = nil end
        for o, c in pairs(textConns) do
            pcall(function() c:Disconnect() end)
            textConns[o] = nil
        end
    end

    local row = UI.toggle(scroll, 13, T("old kill notification", "thông báo kill cũ", "notificação de kill antiga"), false, function(v)
        oldKillActive = v
        if v then
            installHook()
            startWatch()
        else
            stopWatch()
        end
    end)
    local lbl = row:FindFirstChildOfClass("TextLabel")
    if lbl then
        lbl.TextScaled = true
        local c = Instance.new("UITextSizeConstraint", lbl)
        c.MaxTextSize = 16; c.MinTextSize = 8
    end
end

UI.toggle(scroll, 12, T("mute sheriff kill", "tắt tiếng kill sheriff", "silenciar kill sheriff"), false, function(v)
    muteSheriffActive = v
    if v then muteSheriffEnable() else muteSheriffDisable() end
end)




-- C4 MENU
do
    local function BuildC4()
        local Main = Instance.new("Part")
        Main.Name = "Handle"
        Main.Size = Vector3.new(1.8, 0.7, 1.2)
        Main.Color = Config.BombColor
        Main.Material = Enum.Material.Metal
        Main.CanCollide = true
        return Main
    end

    local function GiveTool()
        local Tool = Instance.new("Tool")
        Tool.Name = Config.ToolName
        Tool.RequiresHandle = true
        Tool.CanBeDropped = false
        Tool.Grip = CFrame.new(0, -0.2, 0.2) * CFrame.Angles(0, math.rad(180), 0)
        local C4Part = BuildC4()
        C4Part.Parent = Tool
        table.insert(ActiveTools, Tool)

        Tool.Activated:Connect(function()
            if not Config.CanUse then return end
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            Config.CanUse = false

            -- prune dead refs
            for i = #DroppedBombs, 1, -1 do
                local b = DroppedBombs[i]
                if not b or not b.Parent then table.remove(DroppedBombs, i) end
            end
            -- max 100 bombs on ground
            while #DroppedBombs >= MAX_DROPPED_BOMBS do
                local oldest = table.remove(DroppedBombs, 1)
                if oldest then pcall(function() oldest:Destroy() end) end
            end

            -- drop under feet + throw toward mouse (does NOT clear other bombs)
            local d_handle = BuildC4()
            d_handle.Name = "CNP_DroppedC4"
            d_handle.CFrame = hrp.CFrame * CFrame.new(0, -3.2, 0)
            d_handle.Parent = Workspace
            table.insert(DroppedBombs, d_handle)

            local dir = (mouse.Hit.p - hrp.Position)
            if dir.Magnitude > 0.1 then
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Velocity = dir.Unit * 25 + Vector3.new(0, 10, 0)
                bv.Parent = d_handle
                game:GetService("Debris"):AddItem(bv, 0.1)
            end

            -- hide hand bomb during cooldown
            local parts = {}
            for _, p in pairs(Tool:GetChildren()) do
                if p:IsA("BasePart") then
                    parts[p] = p.Transparency
                    p.Transparency = 1
                end
            end

            -- THIS bomb only: lives 3s independently (not synced with others)
            local dropped = d_handle
            task.delay(3, function()
                if dropped and dropped.Parent then
                    pcall(function() dropped:Destroy() end)
                end
                for i = #DroppedBombs, 1, -1 do
                    if DroppedBombs[i] == dropped then
                        table.remove(DroppedBombs, i)
                        break
                    end
                end
            end)

            -- cooldown = hand bomb return time
            local cd = tonumber(Config.Cooldown) or 2
            if cd < 0 then cd = 0 end
            task.wait(cd)

            for p, trans in pairs(parts) do
                if p and p.Parent then p.Transparency = trans end
            end
            Config.CanUse = true
        end)
        Tool.Parent = player:WaitForChild("Backpack")
    end

    local function clearAllBombs()
        for _, tool in ipairs(ActiveTools) do
            if tool and tool.Parent then pcall(function() tool:Destroy() end) end
        end
        for i = #ActiveTools, 1, -1 do ActiveTools[i] = nil end
        local function clean(c)
            if not c then return end
            for _, o in ipairs(c:GetChildren()) do
                if o:IsA("Tool") and o.Name == Config.ToolName then
                    pcall(function() o:Destroy() end)
                end
            end
        end
        clean(player:FindFirstChild("Backpack"))
        clean(player.Character)
        for i = #DroppedBombs, 1, -1 do
            local b = DroppedBombs[i]
            if b then pcall(function() b:Destroy() end) end
            DroppedBombs[i] = nil
        end
        DroppedBombs = {}
        Config.CanUse = true
    end

    local function refreshAllBombs()
        for _, tool in ipairs(ActiveTools) do
            if tool and tool.Parent then
                local h = tool:FindFirstChild("Handle")
                if h and h:IsA("BasePart") then
                    h.Color = Config.BombColor
                end
            end
        end
        for _, b in ipairs(DroppedBombs) do
            if b and b.Parent and b:IsA("BasePart") then
                b.Color = Config.BombColor
            end
        end
    end

    local c4Gui = Instance.new("ScreenGui")
    c4Gui.Name = "C4_Modern_Menu"; c4Gui.ResetOnSpawn = false
    c4Gui.DisplayOrder = 2147483646; c4Gui.Parent = pg; c4Gui.Enabled = false

    local c4Frame = Instance.new("Frame", c4Gui)
    do
        -- compact 16:9
        local cw = fitW(isMobile and 380 or 480)
        local ch = fitH(isMobile and 250 or 300)
        c4Frame.Size = UDim2.new(0, cw, 0, ch)
        c4Frame.Position = UDim2.new(0.5, -cw / 2, 0.5, -ch / 2)
    end
    c4Frame.BackgroundColor3 = UI.bg
    c4Frame.BorderSizePixel = 0
    c4Frame.ClipsDescendants = true
    c4Frame.Active = true
    Instance.new("UICorner", c4Frame).CornerRadius = UDim.new(0, 14)
    do
        local st = Instance.new("UIStroke", c4Frame)
        st.Color = UI.accent
        st.Thickness = 1.5
        st.Transparency = 0.25
    end

    local c4Top = Instance.new("Frame", c4Frame)
    c4Top.Size = UDim2.new(1, 0, 0, 34)
    c4Top.BackgroundColor3 = UI.row
    c4Top.BackgroundTransparency = 0.15
    c4Top.BorderSizePixel = 0
    c4Top.Active = true
    Instance.new("UICorner", c4Top).CornerRadius = UDim.new(0, 14)

    local c4Title = Instance.new("TextLabel", c4Top)
    c4Title.Size = UDim2.new(1, -40, 1, 0)
    c4Title.BackgroundTransparency = 1
    c4Title.Text = "C4 · Bomb"
    c4Title.TextColor3 = UI.accent
    c4Title.Font = UI.titleFont
    c4Title.TextSize = 15
    c4Title.TextXAlignment = Enum.TextXAlignment.Left
    c4Title.TextStrokeTransparency = 0.7
    Instance.new("UIPadding", c4Title).PaddingLeft = UDim.new(0, 14)

    local c4Close = Instance.new("TextButton", c4Top)
    c4Close.Size = UDim2.fromOffset(28, 28)
    c4Close.Position = UDim2.new(1, -32, 0, 3)
    c4Close.BackgroundTransparency = 1
    c4Close.Text = "×"
    c4Close.TextColor3 = UI.accent
    c4Close.Font = UI.titleFont
    c4Close.TextSize = 18
    c4Close.BorderSizePixel = 0
    c4Close.Activated:Connect(function() c4Gui.Enabled = false end)

    local c4Scroll = Instance.new("ScrollingFrame", c4Frame)
    c4Scroll.Size = UDim2.new(1, -14, 1, -40)
    c4Scroll.Position = UDim2.new(0, 7, 0, 36)
    c4Scroll.BackgroundTransparency = 1
    c4Scroll.BorderSizePixel = 0
    c4Scroll.ScrollBarThickness = 3
    c4Scroll.ScrollBarImageColor3 = UI.accent
    c4Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    c4Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    do
        local lay = Instance.new("UIListLayout", c4Scroll)
        lay.Padding = UDim.new(0, 5)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        local pad = Instance.new("UIPadding", c4Scroll)
        pad.PaddingBottom = UDim.new(0, 6)
    end

    local function createC4Input(order, labelText, defaultText)
        local f = Instance.new("Frame", c4Scroll)
        f.Size = UDim2.new(1, 0, 0, 44); f.BackgroundTransparency = 1
        f.LayoutOrder = order
        local lbl = Instance.new("TextLabel", f)
        lbl.Size = UDim2.new(1, 0, 0, 14); lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = UI.accent
        lbl.Font = UI.titleFont
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        local box = Instance.new("TextBox", f)
        box.Size = UDim2.new(1, 0, 0, 26)
        box.Position = UDim2.new(0, 0, 0, 16)
        box.Text = defaultText
        box.BackgroundColor3 = UI.row
        box.TextColor3 = UI.text
        box.Font = UI.titleFont
        box.TextSize = 13
        box.BorderSizePixel = 0; box.ClearTextOnFocus = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UIPadding", box).PaddingLeft = UDim.new(0, 8)
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
        return box
    end

    local function createC4Button(order, text, bg, fg)
        local b = Instance.new("TextButton", c4Scroll)
        b.Size = UDim2.new(1, 0, 0, 30)
        b.LayoutOrder = order
        b.BackgroundColor3 = bg
        b.Text = text
        b.TextColor3 = fg
        b.Font = UI.titleFont
        b.TextSize = 13
        b.BorderSizePixel = 0
        b.AutoButtonColor = true
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        return b
    end

    local inputCD = createC4Input(1, "cooldown (sec)", tostring(Config.Cooldown))
    local inputAmount = createC4Input(2, "bomb amount", tostring(Config.BombAmount))
    local inputName = createC4Input(3, "tool name", Config.ToolName)

    local colorBtnC4 = createC4Button(4, "bomb color", UI.row, UI.text)
    colorBtnC4.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UIPadding", colorBtnC4).PaddingLeft = UDim.new(0, 10)
    local swatch = Instance.new("Frame", colorBtnC4)
    swatch.Size = UDim2.fromOffset(14, 14)
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    swatch.Position = UDim2.new(1, -10, 0.5, 0)
    swatch.BackgroundColor3 = Config.BombColor; swatch.BorderSizePixel = 0
    Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)

    local c4ColorFrame = Instance.new("Frame", c4Scroll)
    c4ColorFrame.Size = UDim2.new(1, 0, 0, 180); c4ColorFrame.LayoutOrder = 5
    c4ColorFrame.BackgroundColor3 = UI.row; c4ColorFrame.BorderSizePixel = 0
    c4ColorFrame.Visible = false
    Instance.new("UICorner", c4ColorFrame).CornerRadius = UDim.new(0, 3)
    do
        local g = Instance.new("UIGridLayout", c4ColorFrame)
        g.CellSize = UDim2.fromOffset(30, 30)
        g.CellPadding = UDim2.fromOffset(6, 6)
        g.HorizontalAlignment = Enum.HorizontalAlignment.Center
        g.VerticalAlignment = Enum.VerticalAlignment.Center
    end

    local saveBtnC4 = createC4Button(7, "save & create bomb",
        UI.accent, Color3.new(1, 1, 1))
    local clearBtnC4 = createC4Button(8, "clear bombs",
        UI.row, Color3.fromRGB(235, 120, 120))
    clearBtnC4.Activated:Connect(function()
        clearAllBombs()
        clearBtnC4.Text = "cleared"
        task.delay(1, function() clearBtnC4.Text = "clear bombs" end)
    end)

    local c4Colors = {
        Color3.fromRGB(235, 30, 30), Color3.fromRGB(250, 100, 20),
        Color3.fromRGB(255, 170, 0), Color3.fromRGB(255, 230, 0),
        Color3.fromRGB(170, 220, 20), Color3.fromRGB(70, 200, 70),
        Color3.fromRGB(0, 180, 160), Color3.fromRGB(0, 150, 255),
        Color3.fromRGB(70, 80, 220), Color3.fromRGB(130, 60, 200),
        Color3.fromRGB(220, 50, 180), Color3.fromRGB(240, 50, 100),
        Color3.fromRGB(255, 105, 180), Color3.fromRGB(255, 182, 193),
        Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 200, 210),
        Color3.fromRGB(120, 120, 130), Color3.fromRGB(0, 0, 0),
        Color3.fromRGB(139, 90, 43), Color3.fromRGB(255, 140, 0),
        Color3.fromRGB(0, 255, 127), Color3.fromRGB(0, 255, 255),
        Color3.fromRGB(255, 0, 255), Color3.fromRGB(148, 0, 211),
        Color3.fromRGB(255, 215, 0), Color3.fromRGB(192, 192, 192),
        Color3.fromRGB(50, 205, 50), Color3.fromRGB(30, 144, 255),
        Color3.fromRGB(255, 20, 147), Color3.fromRGB(75, 0, 130),
    }
    for _, c in ipairs(c4Colors) do
        local b = Instance.new("TextButton", c4ColorFrame)
        b.BackgroundColor3 = c; b.Text = ""; b.BorderSizePixel = 0
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        b.Activated:Connect(function()
            Config.BombColor = c
            swatch.BackgroundColor3 = c
            c4ColorFrame.Visible = false
            refreshAllBombs()
        end)
    end
    colorBtnC4.Activated:Connect(function()
        c4ColorFrame.Visible = not c4ColorFrame.Visible
    end)

    saveBtnC4.Activated:Connect(function()
        Config.Cooldown = tonumber(inputCD.Text) or 2
        Config.BombAmount = tonumber(inputAmount.Text) or 1
        local nm = inputName.Text
        if not nm or nm == "" then nm = "Gold C4 Bomb" end
        Config.ToolName = nm
        c4Gui.Enabled = false
        clearAllBombs()
        task.wait(0.1)
        for _ = 1, Config.BombAmount do GiveTool() end
    end)

    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        clearAllBombs()
    end)

    makeDraggable(c4Frame, c4Top)

    UI.action(scroll, 55, T("c4 menu", "menu c4", "menu c4"), function()
        c4Gui.Enabled = not c4Gui.Enabled
    end)
end

-- FLY
do
local flying, flySpeed = false, 80
local flyBV, flyBG, flyAtt, flyConn = nil, nil, nil, nil
local flyUp, flyDown = false, false

local flyGui = Instance.new("ScreenGui")
flyGui.Name = "CNP_Fly"; flyGui.ResetOnSpawn = false
flyGui.DisplayOrder = 2147483646; flyGui.Enabled = false; flyGui.Parent = pg

local flyFrame = Instance.new("Frame", flyGui)
do
    local fw = isMobile and 300 or 360
    local fh = 280
    flyFrame.Size = UDim2.fromOffset(fw, fh)
    flyFrame.Position = UDim2.new(0.5, -fw / 2, 0.12, 0)
end
UI.stylePanel(flyFrame)
flyFrame.Active = true

local flyTitleBar = UI.styleTitleBar(flyFrame, "Fly", function()
    flyGui.Enabled = false
end)
makeDraggable(flyFrame, flyTitleBar)
local flyTitle = flyTitleBar:FindFirstChildOfClass("TextLabel")
local flyCloseBtn = flyTitleBar:FindFirstChildOfClass("TextButton")

local flyBody = Instance.new("Frame", flyFrame)
flyBody.Size = UDim2.new(1, -16, 1, -42)
flyBody.Position = UDim2.new(0, 8, 0, 38)
flyBody.BackgroundTransparency = 1
do
    local lay = Instance.new("UIListLayout", flyBody)
    lay.Padding = UDim.new(0, 6); lay.SortOrder = Enum.SortOrder.LayoutOrder
end

local flyToggle = Instance.new("TextButton", flyBody)
flyToggle.Size = UDim2.new(1, 0, 0, 36); flyToggle.LayoutOrder = 1
flyToggle.BackgroundColor3 = UI.row
flyToggle.AutoButtonColor = false; flyToggle.BorderSizePixel = 0
flyToggle.Text = "FLY"; flyToggle.TextColor3 = UI.accent
flyToggle.Font = UI.titleFont; flyToggle.TextSize = 14
Instance.new("UICorner", flyToggle).CornerRadius = UDim.new(0, UI.corner)
local flyToggleStroke = Instance.new("UIStroke", flyToggle)
flyToggleStroke.Color = UI.line
flyToggleStroke.Transparency = 0.4; flyToggleStroke.Thickness = 1

UI.slider(flyBody, 2, "speed", 10, 300, flySpeed, function(v)
    flySpeed = math.max(10, v)
end)

local flyRow = Instance.new("Frame", flyBody)
flyRow.Size = UDim2.new(1, 0, 0, 34)
flyRow.LayoutOrder = 3; flyRow.BackgroundTransparency = 1

local function flyHoldBtn(text, xs, xo)
    local b = Instance.new("TextButton", flyRow)
    b.Size = UDim2.new(0.5, -3, 1, 0)
    b.Position = UDim2.new(xs, xo, 0, 0)
    b.BackgroundColor3 = UI.row; b.AutoButtonColor = false
    b.BorderSizePixel = 0; b.Text = text; b.TextColor3 = UI.text
    b.Font = UI.font; b.TextSize = 13
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, UI.corner)
    local st = Instance.new("UIStroke", b)
    st.Color = UI.line; st.Transparency = 0.5; st.Thickness = 1
    return b
end
local flyUpBtn = flyHoldBtn("UP", 0, 0)
local flyDownBtn = flyHoldBtn("DOWN", 0.5, 3)

local function holdBtn(btn, setter)
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            setter(true); btn.BackgroundColor3 = UI.hover
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            setter(false); btn.BackgroundColor3 = UI.row
        end
    end)
end
holdBtn(flyUpBtn, function(v) flyUp = v end)
holdBtn(flyDownBtn, function(v) flyDown = v end)

local flyControls = nil
local function getMoveVector()
    local x = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0)
        - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
    local z = (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
        - (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
    if x ~= 0 or z ~= 0 then return Vector3.new(x, 0, z) end

    if not flyControls then
        pcall(function()
            local ps = player:FindFirstChild("PlayerScripts")
            if not ps then return end
            local pm = ps:FindFirstChild("PlayerModule")
            if not pm then return end
            local cm = pm:FindFirstChild("ControlModule")
            if cm then flyControls = require(cm) end
        end)
    end
    if flyControls then
        local ok, v = pcall(function() return flyControls:GetMoveVector() end)
        if ok and v and v.Magnitude > 0 then return v end
    end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    local cam = Workspace.CurrentCamera
    if hum and cam and hum.MoveDirection.Magnitude > 0.05 then
        local l = cam.CFrame:VectorToObjectSpace(hum.MoveDirection)
        return Vector3.new(l.X, 0, l.Z)
    end
    return Vector3.new(0, 0, 0)
end

local function paintFlyBtn()
    flyToggle.Text = flying and "STOP" or "FLY"
    softTween(flyToggle, { BackgroundColor3 = flying and UI.accent or UI.row }, 0.18)
    flyToggle.TextColor3 = flying and Color3.new(1, 1, 1) or UI.text
end

local function stopFly()
    flying = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    if flyAtt then pcall(function() flyAtt:Destroy() end); flyAtt = nil end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
        if not speedEnabled then hum.WalkSpeed = BASE_SPEED end
    end
    paintFlyBtn()
end

local function startFly()
    if flying then return end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    flying = true
    hum.PlatformStand = true
    flyAtt = Instance.new("Attachment")
    flyAtt.Name = "CNP_FlyAtt"
    flyAtt.Parent = root
    flyBV = Instance.new("LinearVelocity")
    flyBV.Name = "CNP_FlyLV"
    flyBV.Attachment0 = flyAtt
    flyBV.MaxForce = 1e5
    flyBV.VectorVelocity = Vector3.zero
    flyBV.RelativeTo = Enum.ActuatorRelativeTo.World
    flyBV.Parent = root
    flyBG = Instance.new("AlignOrientation")
    flyBG.Name = "CNP_FlyAO"
    flyBG.Attachment0 = flyAtt
    flyBG.Mode = Enum.OrientationAlignmentMode.OneAttachment
    flyBG.Responsiveness = 200
    flyBG.MaxTorque = 1e5
    flyBG.Parent = root
    paintFlyBtn()
    local curVel = Vector3.zero
    flyConn = RunService.RenderStepped:Connect(function(dt)
        if not flying or not flyBV or not flyBV.Parent then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local move = getMoveVector()
        local vertical = 0
        if flyUp or UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical = vertical + 1 end
        if flyDown or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertical = vertical - 1 end
        local dir = cam.CFrame:VectorToWorldSpace(Vector3.new(move.X, 0, move.Z))
            + Vector3.new(0, vertical, 0)
        local want = dir.Magnitude > 0.05 and dir.Unit * flySpeed or Vector3.zero
        curVel = curVel:Lerp(want, 1 - math.exp(-14 * dt))
        flyBV.VectorVelocity = curVel
        if flyBG then
            flyBG.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
        end
    end)
end

flyToggle.Activated:Connect(function()
    if flying then stopFly() else startFly() end
end)
flyCloseBtn.Activated:Connect(function()
    stopFly(); flyGui.Enabled = false
end)
player.CharacterAdded:Connect(function() stopFly() end)

UI.action(scroll, 52, T("fly gui", "bay", "voar"), function()
    flyGui.Enabled = not flyGui.Enabled
    if not flyGui.Enabled then stopFly() end
end)

-- List User
end -- close FLY block

do
local listGui = Instance.new("ScreenGui")
listGui.Name = "ListUserPanel"; listGui.ResetOnSpawn = false
listGui.DisplayOrder = 2147483646; listGui.Parent = pg; listGui.Enabled = false

local NAMES = {
    "riquywz",
    "fifikamah",
    "iszaquiho",
    "totartoor",
    "caio021213",
    "jusahxz",
    "erickpontes8087k",
    "yysnowzxz",
    "0Axyyhp",
    "d9rings",
    "lunapipoka",
    "vyperion_gamer",
    "xXLok_DBXx",
    "ydedexzk",
    "0ysbell",
    "dgsxtz",
    "MarcosYT224",
    "miko_yara22",
    "9dedoslula13",
    "v1ctorxxzc",
    "nick23ht",
    "Miguelb2328p",
    "ilxNyxz",
    "florwerxz",
    "peixinkokkj",
    "XDBerna7",
    "vencedor87",
    "28kxPuppy",
    "28kxlucaz",
    "29kxHar",
    "pdenadai",
    "43dramalho",
    "jeremarcospr011",
    "biel975oi",
    "nnsochescrivere21",
    "lokis23162",
    "yoyok_felipe",
    "Guhtxk",
    "dezxql",
    "samantw540",
    "dezxql91",
    "l3nnon_blox",
    "0_crzxwy",
    "souruin_nomurder",
    "doraa2911",
    "soukaina9999999999",
    "28kxfrwd",
    "Doumabr",
    "mm2_davz",
    "jerehzxs",
    "leyaldiecoole12",
    "kwwhhei",
    "flxyerz",
    "gb2013q8",
    "solit9de",
    "BALA_LOVE0KKJ",
    "angelxlwr",
    "07kaarxz",
    "GUNFWSADR",
    "IHI0LA",
    "28kzpink",
    "dedoslula13",
    "0_viwx7",
    "denislamichis",
    "coconamal12",
    "Kwh0Xz",
    "ZooTeamBlox864",
    "Fujiko100606",
    "Yduhkxz",
    "keppkill",
    "vzllwq",
    "enzo467373",
    "porqueme990",
    "antoniogleidsonblox",
    "lyzxswz",
    "j65ttt",
    "tequinhof",
    "cassi_wle",
    "roqueiro123k",
    "joushuoxz",
    "keishy_cooper13",
    "lczzql",
    "samxqvz",
    "yyarthurr",
    "xuru2020",
    "Flavzi",
    "xkzcoby",
    "0yxRohz",
    "niina_X2",
    "eriimxe",
    "guisimone123",
    "Viniv_gamer8707",
    "arthur_lindo123456",
    "iMathhxz",
    "igor123adriel",
    "M1nd_Mask",
    "NCJM342",
    "fylf8tfor",
    "dnaxo_1018",
    "ratybeibi",
    "bielzindacocada",
    "tortatoor",
    "espiderman12781",
    "julinha_ganev",
    "EDUARDARYTY",
    "y0llwz",
    "thurfxz",
    "MajjaOFC3z",
    "exci6ted",
    "tauahfhhgghggghfjh",
    "Gustavoespadachin08",
    "ITZ_pedrin73",
    "kowerxx",
    "12kgutinxz",
    "Hey_vitor0",
    "jordangamerofc22",
    "sickwnre",
    "https_s4ahh",
    "Txrjoabe_23",
    "Priv_Leo7",
    "simplyxnicolas12",
    "mael_roblox161",
    "TobYT_roblox",
    "massareco",
    "0_maxwy",
    "misonize",
    "dznwql",
    "Lunar_gui",
    "xszrafaa",
    "mathhzxs",
    "yypaulo_x",
    "vitorrzxs",
    "Brattxsz",
    "Shevvtt",
    "lekilove1972",
    "xkzben",
    "sta4rzww",
    "Illayy2",
    "gigi2512p2",
    "17kvixz",
    "luhhwzl",
    "rafaelgamer201387",
    "luisangel9142",
    "yluxhz",
    "Benxzk10",
    "Guuhszkn",
    "MiirandaCry",
    "4f0ns0_mm2",
    "lvxusrz",
    "vamp_sthe1",
    "Willmary13623",
    "Eu_nandox",
    "zythurzfx",
    "B1nnx",
    "Ticimaezinha",
}
local TOTAL = #NAMES
local TOTAL_OK = TOTAL

local function copyToClipboard(text)
    local fn = (type(setclipboard) == "function" and setclipboard)
        or (type(toclipboard) == "function" and toclipboard)
        or (type(writeclipboard) == "function" and writeclipboard)
    if not fn then return false end
    return (pcall(fn, text))
end

local mainList = Instance.new("Frame")
mainList.Size = UDim2.fromOffset(fitW(360), fitH(480))
mainList.Position = UDim2.new(0.5, 0, 0.5, 0)
mainList.AnchorPoint = Vector2.new(0.5, 0.5)
mainList.Parent = listGui
mainList.Active = true
UI.stylePanel(mainList)

local titleBar = UI.styleTitleBar(mainList, "List User · " .. TOTAL, function()
    listGui.Enabled = false
end)
makeDraggable(mainList, titleBar)
local title = titleBar:FindFirstChildOfClass("TextLabel")

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -20, 0, 28)
searchBox.Position = UDim2.new(0, 10, 0, 40)
searchBox.BackgroundColor3 = UI.row
searchBox.PlaceholderText = "Search name..."
searchBox.PlaceholderColor3 = UI.dim
searchBox.Text = ""
searchBox.TextColor3 = UI.text
searchBox.Font = UI.font
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.Parent = mainList
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
do
    local st = Instance.new("UIStroke", searchBox)
    st.Color = UI.line
    st.Thickness = 1
    st.Transparency = 0.4
end

local SCROLL_TOP = 75
local scrollList = Instance.new("ScrollingFrame")
scrollList.Size = UDim2.new(1, -10, 1, -(SCROLL_TOP + 8))
scrollList.Position = UDim2.new(0, 5, 0, SCROLL_TOP)
scrollList.BackgroundTransparency = 1; scrollList.BorderSizePixel = 0
scrollList.ScrollBarThickness = 3
scrollList.ScrollBarImageColor3 = UI.accent
scrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollList.ScrollingDirection = Enum.ScrollingDirection.Y
scrollList.Parent = mainList

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 4); layout.Parent = scrollList
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 2); pad.PaddingLeft = UDim.new(0, 2)
pad.PaddingRight = UDim.new(0, 2); pad.Parent = scrollList

local rows = {}
local function createRow(name, order)
    local row = Instance.new("Frame")
    row.Name = name; row.Size = UDim2.new(1, -4, 0, 38)
    row.BackgroundColor3 = UI.row
    row.BorderSizePixel = 0; row.LayoutOrder = order; row.Parent = scrollList
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = UI.line; stroke.Thickness = 1; stroke.Transparency = 0.35

    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.fromOffset(28, 28)
    avatar.Position = UDim2.new(0, 5, 0.5, 0)
    avatar.AnchorPoint = Vector2.new(0, 0.5)
    avatar.BackgroundColor3 = Color3.fromRGB(255, 210, 225)
    avatar.BorderSizePixel = 0; avatar.Image = ""
    avatar.ScaleType = Enum.ScaleType.Crop; avatar.Parent = row
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -100, 1, 0); label.Position = UDim2.new(0, 38, 0, 0)
    label.Font = UI.titleFont; label.Text = name
    label.TextColor3 = UI.text; label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd; label.Parent = row

    local hint = Instance.new("TextLabel")
    hint.BackgroundTransparency = 1
    hint.Size = UDim2.fromOffset(50, 38); hint.Position = UDim2.new(1, -55, 0, 0)
    hint.Font = UI.titleFont; hint.Text = "COPY"
    hint.TextColor3 = UI.accent; hint.TextSize = 11
    hint.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromScale(1, 1); btn.BackgroundTransparency = 1
    btn.Text = ""; btn.Parent = row
    btn.MouseEnter:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.12),
            { BackgroundColor3 = UI.hover }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.12),
            { BackgroundColor3 = UI.row }):Play()
    end)
    btn.Activated:Connect(function()
        local ok = copyToClipboard(name)
        if ok then
            hint.Text = "COPIED"; hint.TextColor3 = Color3.fromRGB(130, 220, 160)
        else
            hint.Text = "FAIL!"; hint.TextColor3 = Color3.fromRGB(220, 50, 50)
        end
        task.delay(1.2, function()
            hint.Text = "COPY"; hint.TextColor3 = Color3.fromRGB(255, 100, 150)
        end)
    end)
    table.insert(rows, { name = name, avatar = avatar, frame = row })
end

for i, n in ipairs(NAMES) do createRow(n, i) end
scrollList.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 15)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scrollList.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 15)
end)

task.spawn(function()
    for i = #rows, 1, -1 do
        local data = rows[i]
        local ok, userId = pcall(function()
            return Players:GetUserIdFromNameAsync(data.name)
        end)
        if not ok or not userId or userId <= 0 then
            data.frame:Destroy()
            table.remove(rows, i)
            TOTAL_OK = TOTAL_OK - 1
            title.Text = ("LIST USER CNP/SLENDER • %d/%d"):format(TOTAL_OK, TOTAL)
        else
            local ok2, img = pcall(function()
                return Players:GetUserThumbnailAsync(userId,
                    Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok2 and img then data.avatar.Image = img end
        end
        task.wait(0.1)
    end
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = searchBox.Text:lower()
    for _, data in ipairs(rows) do
        if q == "" then
            data.frame.Visible = true
        else
            data.frame.Visible = data.name:lower():find(q, 1, true) ~= nil
        end
    end
end)

-- Teleport to player (list panel - click name to TP)
do
    local tpGui = Instance.new("ScreenGui")
    tpGui.Name = "CNP_TeleportPanel"
    tpGui.ResetOnSpawn = false
    tpGui.IgnoreGuiInset = true
    tpGui.DisplayOrder = 2147483645
    tpGui.Enabled = false
    pcall(function() tpGui.Parent = game:GetService("CoreGui") end)
    if not tpGui.Parent then tpGui.Parent = pg end

    local tpFrame = Instance.new("Frame", tpGui)
    do
        local w = fitW(isMobile and 320 or 380)
        local h = fitH(isMobile and 380 or 440)
        tpFrame.Size = UDim2.fromOffset(w, h)
        tpFrame.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
    end
    UI.stylePanel(tpFrame)
    tpFrame.Active = true

    local tpTop = UI.styleTitleBar(tpFrame, T("Teleport · players", "Teleport · players", "Teleport · players"), function()
        tpGui.Enabled = false
    end)
    makeDraggable(tpFrame, tpTop)

    local refreshBtn = Instance.new("TextButton", tpTop)
    refreshBtn.Size = UDim2.fromOffset(56, 24)
    refreshBtn.Position = UDim2.new(1, -96, 0.5, -12)
    refreshBtn.BackgroundColor3 = UI.accent
    refreshBtn.Text = "↻"
    refreshBtn.TextColor3 = Color3.new(1, 1, 1)
    refreshBtn.Font = UI.titleFont
    refreshBtn.TextSize = 14
    refreshBtn.BorderSizePixel = 0
    Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 6)

    local search = Instance.new("TextBox", tpFrame)
    search.Size = UDim2.new(1, -20, 0, 28)
    search.Position = UDim2.new(0, 10, 0, 40)
    search.BackgroundColor3 = UI.row
    search.TextColor3 = UI.text
    search.PlaceholderText = T("search...", "tìm...", "buscar...")
    search.PlaceholderColor3 = UI.dim
    search.Text = ""
    search.Font = UI.font
    search.TextSize = 13
    search.ClearTextOnFocus = false
    search.BorderSizePixel = 0
    Instance.new("UICorner", search).CornerRadius = UDim.new(0, 8)

    local list = Instance.new("ScrollingFrame", tpFrame)
    list.Size = UDim2.new(1, -16, 1, -78)
    list.Position = UDim2.new(0, 8, 0, 74)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = UI.accent
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.ElasticBehavior = Enum.ElasticBehavior.Never
    local lay = Instance.new("UIListLayout", list)
    lay.Padding = UDim.new(0, 5)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        list.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 8)
    end)

    local function teleportToUser(pl)
        if not pl then return false end
        local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local tRoot = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot or not tRoot then return false end
        pcall(function()
            myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
        end)
        return true
    end

    local function rebuildList()
        for _, ch in ipairs(list:GetChildren()) do
            if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
        end
        local q = string.lower(search.Text or "")
        local order = 0
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= player then
            local name = pl.Name
            local disp = pl.DisplayName or name
            local key = string.lower(name .. " " .. disp)
            if q == "" or string.find(key, q, 1, true) then
            order = order + 1
            local row = Instance.new("TextButton", list)
            row.Size = UDim2.new(1, -4, 0, 36)
            row.BackgroundColor3 = UI.row
            row.BorderSizePixel = 0
            row.AutoButtonColor = false
            row.Text = ""
            row.LayoutOrder = order
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

            local lbl = Instance.new("TextLabel", row)
            lbl.Size = UDim2.new(1, -70, 1, 0)
            lbl.Position = UDim2.fromOffset(10, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = UI.titleFont
            lbl.TextSize = 13
            lbl.TextColor3 = UI.text
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextTruncate = Enum.TextTruncate.AtEnd
            if disp ~= name then
                lbl.Text = disp .. "  (@" .. name .. ")"
            else
                lbl.Text = "@" .. name
            end

            local tag = Instance.new("TextLabel", row)
            tag.Size = UDim2.fromOffset(52, 22)
            tag.Position = UDim2.new(1, -58, 0.5, -11)
            tag.BackgroundColor3 = UI.accent
            tag.Text = "TP"
            tag.TextColor3 = Color3.new(1, 1, 1)
            tag.Font = UI.titleFont
            tag.TextSize = 12
            tag.BorderSizePixel = 0
            Instance.new("UICorner", tag).CornerRadius = UDim.new(0, 6)

            row.MouseEnter:Connect(function()
                row.BackgroundColor3 = UI.hover
            end)
            row.MouseLeave:Connect(function()
                row.BackgroundColor3 = UI.row
            end)
            row.Activated:Connect(function()
                if teleportToUser(pl) then
                    tag.Text = "OK"
                    task.delay(0.7, function()
                        if tag and tag.Parent then tag.Text = "TP" end
                    end)
                else
                    tag.Text = "FAIL"
                    task.delay(0.7, function()
                        if tag and tag.Parent then tag.Text = "TP" end
                    end)
                end
            end)
            end -- search filter
            end -- not self
        end
        if order == 0 then
            local empty = Instance.new("TextLabel", list)
            empty.Size = UDim2.new(1, 0, 0, 30)
            empty.BackgroundTransparency = 1
            empty.Text = T("no players", "không có player", "sem players")
            empty.TextColor3 = UI.dim
            empty.Font = UI.font
            empty.TextSize = 13
        end
    end

    -- Luau may not have `continue` in all executors - rewrite loop without continue
    -- (patch below if needed)

    refreshBtn.Activated:Connect(rebuildList)
    search:GetPropertyChangedSignal("Text"):Connect(rebuildList)
    Players.PlayerAdded:Connect(function()
        if tpGui.Enabled then rebuildList() end
    end)
    Players.PlayerRemoving:Connect(function()
        if tpGui.Enabled then task.defer(rebuildList) end
    end)

    UI.action(scroll, 59, T("teleport user", "teleport user", "teleport user"), function()
        tpGui.Enabled = not tpGui.Enabled
        if tpGui.Enabled then rebuildList() end
    end)
end

UI.action(scroll, 60, T("list user CNP/Slender", "list user CNP/Slender", "list user CNP/Slender"), function()
    if listGui then listGui.Enabled = not listGui.Enabled end
end)
UI.action(scroll, 61, T("fog panel", "bảng sương", "painel de névoa"), function()
    if fogGui then fogGui.Enabled = not fogGui.Enabled end
end)
UI.action(scroll, 62, T("old chat", "old chat", "old chat"), function()
    oldBubbleChatActive = not oldBubbleChatActive
    if oldBubbleChatActive then
        pcall(function() TextChatService.BubbleChatConfiguration.Enabled = false end)
        pcall(function() game:GetService("Chat").BubbleChatEnabled = true end)
        initOldChat()
    else
        destroyOldChat()
        pcall(function() TextChatService.BubbleChatConfiguration.Enabled = true end)
        pcall(function() game:GetService("Chat").BubbleChatEnabled = true end)
        pcall(function()
            local g = pg:FindFirstChild("Chat")
            if g then g:Destroy() end
        end)
    end
end)

-- Reticle Notice (MM2 body reticle + knife/shoot tips)
do
    local LocalizationService = game:GetService("LocalizationService")
    local RN = {
        active = false,
        mode = nil, -- table | phone
        conns = {},
        guis = {},
        gunTrack = {},
        knifeTrack = {},
        throwing = false,
        throwUntil = 0,
        loop = nil,
    }

    local RED_ID = "rbxassetid://115774421225973"
    local WHITE_ID = "rbxassetid://99464872808246"
    local BLUE_ID = "rbxassetid://137414799083140"
    local HITBOX = Vector3.new(4, 6, 4)

    local TEXT = {
        knife = {
            en = "Press equip and stand near someone to stab",
            vi = "Bấm trang bị và đứng gần ai đó để đâm",
            pt = "Equipe e fique perto de alguém para esfaquear",
        },
        shoot1 = {
            en = "In 3rd person, tap a person to shoot",
            vi = "Ở góc nhìn thứ 3, chạm vào người để bắn",
            pt = "Em 3ª pessoa, toque em uma pessoa para atirar",
        },
        shoot2 = {
            en = "In 1st person, aim and let go, then press shoot.",
            vi = "Ở góc nhìn thứ 1, ngắm và thả ra, rồi bấm bắn.",
            pt = "Em 1ª pessoa, mire e solte, depois pressione atirar.",
        },
        title = { en = "SELECT MODE", vi = "CHỌN MODE", pt = "SELECIONAR MODO" },
        table = { en = "Table", vi = "Bàn", pt = "Mesa" },
        phone = { en = "Phone", vi = "Điện thoại", pt = "Celular" },
    }

    local function rt(key)
        local e = TEXT[key]
        if not e then return key end
        local lang = (LANG == "VI" and "vi") or (LANG == "BR" and "pt") or "en"
        return e[lang] or e.en
    end

    local function disconnectAll()
        for _, c in ipairs(RN.conns) do pcall(function() c:Disconnect() end) end
        for i = #RN.conns, 1, -1 do RN.conns[i] = nil end
        for _, g in ipairs(RN.guis) do pcall(function() g:Destroy() end) end
        for i = #RN.guis, 1, -1 do RN.guis[i] = nil end
        if RN.loop then pcall(function() RN.loop:Disconnect() end) RN.loop = nil end
        for _, d in pairs(RN.gunTrack) do
            if d.billboard then pcall(function() d.billboard:Destroy() end) end
        end
        for _, d in pairs(RN.knifeTrack) do
            if d.billboard then pcall(function() d.billboard:Destroy() end) end
        end
        RN.gunTrack, RN.knifeTrack = {}, {}
        RN.active, RN.mode = false, nil
        for _, name in ipairs({"ModeSelectorPanel", "MM2_MMV_KnifeNotice", "MM2_MMV_ShootNotice"}) do
            local g = pg:FindFirstChild(name)
            if g then pcall(function() g:Destroy() end) end
        end
    end

    local function rootOf(char)
        if not char then return nil end
        return char:FindFirstChild("HumanoidRootPart")
            or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
    end

    local function toolNamed(container, names)
        if not container then return false end
        for _, it in ipairs(container:GetChildren()) do
            if it:IsA("Tool") and names[it.Name] then return true end
        end
        return false
    end

    local function hasAny(names)
        local char = player.Character
        local bag = player:FindFirstChild("Backpack")
        return toolNamed(char, names) or toolNamed(bag, names)
    end

    local function hasGun()
        return hasAny({ Gun = true, Sheriff = true, Hero = true })
            or hasAny({ gun = true }) -- fallback
    end

    local function hasKnife()
        return hasAny({ Knife = true })
    end

    local function findToolKw(container, kw)
        if not container then return nil end
        for _, it in ipairs(container:GetChildren()) do
            if it:IsA("Tool") and string.find(string.lower(it.Name), kw, 1, true) then
                return it
            end
        end
        return nil
    end

    local function localHasGun()
        local char, bag = player.Character, player:FindFirstChild("Backpack")
        return findToolKw(char, "gun") or findToolKw(bag, "gun")
            or findToolKw(char, "sheriff") or findToolKw(bag, "sheriff")
            or findToolKw(char, "hero") or findToolKw(bag, "hero")
    end

    local function localHasKnife()
        local char, bag = player.Character, player:FindFirstChild("Backpack")
        return findToolKw(char, "knife") or findToolKw(bag, "knife")
    end

    local function createNotice(cfg)
        local gui = Instance.new("ScreenGui")
        gui.Name = cfg.guiName
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.Parent = pg
        local label = Instance.new("TextLabel")
        label.Name = cfg.labelName
        label.Size = cfg.size
        label.Position = cfg.position
        label.AnchorPoint = cfg.anchor
        label.BackgroundTransparency = 1
        label.Text = cfg.text
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 18
        label.Font = Enum.Font.SourceSansBold
        label.TextStrokeTransparency = 0.4
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.TextWrapped = true
        if cfg.lineHeight then label.LineHeight = cfg.lineHeight end
        label.Visible = false
        label.Parent = gui
        table.insert(RN.guis, gui)

        local names = cfg.toolNames
        local function visibleNow()
            local char = player.Character
            local bag = player:FindFirstChild("Backpack")
            return toolNamed(char, names) or toolNamed(bag, names)
        end
        local function refresh()
            label.Visible = visibleNow()
        end
        local function watch(container)
            if not container then return end
            table.insert(RN.conns, container.ChildAdded:Connect(refresh))
            table.insert(RN.conns, container.ChildRemoved:Connect(refresh))
        end
        watch(player.Character)
        watch(player:FindFirstChild("Backpack"))
        table.insert(RN.conns, player.CharacterAdded:Connect(function(char)
            task.wait(0.2)
            watch(char)
            watch(player:FindFirstChild("Backpack"))
            refresh()
        end))
        refresh()
        return label
    end

    local knifeLabel, shootLabel

    local function runTableMode()
        disconnectAll()
        RN.active, RN.mode = true, "table"
        knifeLabel = createNotice({
            guiName = "MM2_MMV_KnifeNotice", labelName = "KnifeNoticeLabel",
            text = rt("knife"),
            size = UDim2.new(0, 450, 0, 30),
            position = UDim2.new(0.5, 0, 1, -120),
            anchor = Vector2.new(0.5, 1),
            toolNames = { Knife = true },
        })
        shootLabel = createNotice({
            guiName = "MM2_MMV_ShootNotice", labelName = "ShootNoticeLabel",
            text = rt("shoot1") .. "\n" .. rt("shoot2"),
            size = UDim2.new(0, 450, 0, 70),
            position = UDim2.new(0.5, 0, 1, -80),
            anchor = Vector2.new(0.5, 1),
            lineHeight = 1.6,
            toolNames = { Gun = true, Sheriff = true, Hero = true },
        })
        RN_startReticle()
    end

    local function runPhoneMode()
        disconnectAll()
        RN.active, RN.mode = true, "phone"
        knifeLabel = createNotice({
            guiName = "MM2_MMV_KnifeNotice", labelName = "KnifeNoticeLabel",
            text = rt("knife"),
            size = UDim2.new(0, 450, 0, 30),
            position = UDim2.new(0.5, 0, 0, 2),
            anchor = Vector2.new(0.5, 0),
            toolNames = { Knife = true },
        })
        shootLabel = createNotice({
            guiName = "MM2_MMV_ShootNotice", labelName = "ShootNoticeLabel",
            text = rt("shoot1"),
            size = UDim2.new(0, 350, 0, 30),
            position = UDim2.new(0.5, 0, 0, 40),
            anchor = Vector2.new(0.5, 0),
            toolNames = { Gun = true, Sheriff = true, Hero = true },
        })
        RN_startReticle()
    end

    function RN_startReticle()
        local function clearGui(root, name)
            for _, ch in ipairs(root:GetChildren()) do
                if ch.Name == name then ch:Destroy() end
            end
        end
        local function attach(plr, char, isKnife)
            if not char or plr == player then return end
            local root = rootOf(char)
            if not root then return end
            local guiName = isKnife and "KnifeReticleGui" or "BodyReticleGui"
            clearGui(root, guiName)
            local bb = Instance.new("BillboardGui")
            bb.Name = guiName
            bb.Adornee = root
            bb.Size = UDim2.new(10, 0, 10, 0)
            bb.AlwaysOnTop = true
            bb.MaxDistance = math.huge
            bb.Enabled = false
            bb.Parent = root
            local img = Instance.new("ImageLabel")
            img.AnchorPoint = Vector2.new(0.5, 0.5)
            img.Position = UDim2.fromScale(0.5, 0.5)
            img.Size = UDim2.fromScale(1, 1)
            img.BackgroundTransparency = 1
            img.Image = isKnife and BLUE_ID or RED_ID
            img.ScaleType = Enum.ScaleType.Fit
            img.Parent = bb
            local data = { character = char, root = root, img = img, billboard = bb }
            if isKnife then RN.knifeTrack[plr] = data else RN.gunTrack[plr] = data end
        end
        local function setup(plr)
            if plr == player then return end
            table.insert(RN.conns, plr.CharacterRemoving:Connect(function()
                RN.gunTrack[plr] = nil
                RN.knifeTrack[plr] = nil
            end))
            if plr.Character then
                task.spawn(attach, plr, plr.Character, false)
                task.spawn(attach, plr, plr.Character, true)
            end
            table.insert(RN.conns, plr.CharacterAdded:Connect(function(char)
                task.wait(0.3)
                attach(plr, char, false)
                attach(plr, char, true)
            end))
        end
        for _, plr in ipairs(Players:GetPlayers()) do setup(plr) end
        table.insert(RN.conns, Players.PlayerAdded:Connect(setup))
        table.insert(RN.conns, Players.PlayerRemoving:Connect(function(plr)
            RN.gunTrack[plr] = nil
            RN.knifeTrack[plr] = nil
        end))

        -- knife throw hook
        task.spawn(function()
            while RN.active do
                task.wait(1)
                local events = player:FindFirstChild("Events")
                local knifeThrown = events and events:FindFirstChild("KnifeThrown")
                if knifeThrown and not knifeThrown:GetAttribute("CNP_RN_Hook") then
                    knifeThrown:SetAttribute("CNP_RN_Hook", true)
                    if getconnections then
                        pcall(function()
                            for _, conn in pairs(getconnections(knifeThrown.OnClientEvent)) do
                                local old = conn.Function
                                if old then
                                    conn:Disconnect()
                                    knifeThrown.OnClientEvent:Connect(function(...)
                                        RN.throwing = true
                                        RN.throwUntil = tick() + 1.5
                                        old(...)
                                    end)
                                end
                            end
                        end)
                    end
                end
            end
        end)

        local function bodyParts(char)
            local parts = {}
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then
                    local p, isTool = d.Parent, false
                    while p and p ~= char do
                        if p:IsA("Tool") then isTool = true break end
                        p = p.Parent
                    end
                    if not isTool then table.insert(parts, d) end
                end
            end
            return parts
        end

        local function hitboxTouch(targetChar)
            local myRoot = rootOf(player.Character)
            if not myRoot then return false end
            local parts = bodyParts(targetChar)
            if #parts == 0 then return false end
            local params = OverlapParams.new()
            params.FilterType = Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances = parts
            params.MaxParts = 1
            return #Workspace:GetPartBoundsInBox(myRoot.CFrame, HITBOX, params) > 0
        end

        local function visibility(targetRoot, targetChar)
            local cam = Workspace.CurrentCamera
            if not cam then return false, false end
            local camPos = cam.CFrame.Position
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.IgnoreWater = true
            local ex = { cam }
            if player.Character then table.insert(ex, player.Character) end
            if targetChar then table.insert(ex, targetChar) end
            rp.FilterDescendantsInstances = ex

            local anyVis, blockedTool = false, false
            local camCF = cam.CFrame
            local pts = {
                targetRoot.Position,
                targetRoot.Position + camCF.UpVector * 0.6,
                targetRoot.Position - camCF.UpVector * 0.5,
                targetRoot.Position - camCF.RightVector * 0.4,
                targetRoot.Position + camCF.RightVector * 0.4,
            }
            for _, pt in ipairs(pts) do
                local delta = pt - camPos
                if delta.Magnitude > 0.1 then
                    local dir = delta.Unit * (delta.Magnitude - 0.15)
                    local r1 = Workspace:Raycast(camPos, dir, rp)
                    if (not r1) or (r1.Instance.Transparency >= 0.98) then
                        anyVis = true
                    end
                end
            end
            return anyVis, blockedTool
        end

        if RN.loop then RN.loop:Disconnect() end
        RN.loop = RunService.RenderStepped:Connect(function()
            if not RN.active then return end
            if RN.throwing and tick() > RN.throwUntil then RN.throwing = false end
            local gunOn = localHasGun()
            local knifeOn = localHasKnife()

            for plr, data in pairs(RN.gunTrack) do
                if plr.Parent and data.root and data.root.Parent and data.billboard and data.billboard.Parent then
                    if not gunOn then
                        data.billboard.Enabled = false
                    else
                        local vis = select(1, visibility(data.root, data.character))
                        if not vis then
                            data.billboard.Enabled = false
                        else
                            data.billboard.Enabled = true
                            data.img.Image = hitboxTouch(data.character) and WHITE_ID or RED_ID
                        end
                    end
                end
            end
            for plr, data in pairs(RN.knifeTrack) do
                if plr.Parent and data.root and data.root.Parent and data.billboard and data.billboard.Parent then
                    if not knifeOn or not RN.throwing then
                        data.billboard.Enabled = false
                    else
                        local vis = select(1, visibility(data.root, data.character))
                        if not vis then
                            data.billboard.Enabled = false
                        else
                            data.billboard.Enabled = true
                            data.img.Image = hitboxTouch(data.character) and WHITE_ID or BLUE_ID
                        end
                    end
                end
            end
        end)
    end

    local function openModePanel()
        for _, name in ipairs({"ModeSelectorPanel"}) do
            local g = pg:FindFirstChild(name)
            if g then g:Destroy() end
        end
        local panelGui = Instance.new("ScreenGui")
        panelGui.Name = "ModeSelectorPanel"
        panelGui.ResetOnSpawn = false
        panelGui.DisplayOrder = 1000
        panelGui.IgnoreGuiInset = true
        panelGui.Parent = pg
        table.insert(RN.guis, panelGui)

        local overlay = Instance.new("Frame", panelGui)
        overlay.Size = UDim2.fromScale(1, 1)
        overlay.BackgroundColor3 = Color3.new(0, 0, 0)
        overlay.BackgroundTransparency = 0.35
        overlay.BorderSizePixel = 0
        overlay.Active = true

        local box = Instance.new("Frame", overlay)
        box.Size = UDim2.fromOffset(420, 200)
        box.Position = UDim2.fromScale(0.5, 0.5)
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.BackgroundColor3 = UI.bg
        box.BorderSizePixel = 0
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 16)
        local st = Instance.new("UIStroke", box)
        st.Color = UI.accent
        st.Thickness = 1.5

        local title = Instance.new("TextLabel", box)
        title.Size = UDim2.new(1, 0, 0, 44)
        title.Position = UDim2.fromOffset(0, 14)
        title.BackgroundTransparency = 1
        title.Text = rt("title")
        title.TextColor3 = UI.accent
        title.TextSize = 22
        title.Font = UI.titleFont

        local function mk(txt, xScale, color, fn)
            local btn = Instance.new("TextButton", box)
            btn.Size = UDim2.fromOffset(160, 70)
            btn.Position = UDim2.new(xScale, 0, 0, 90)
            btn.BackgroundColor3 = color
            btn.Text = txt
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.TextSize = 18
            btn.Font = UI.titleFont
            btn.BorderSizePixel = 0
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
            btn.Activated:Connect(fn)
            return btn
        end
        mk(rt("table"), 0.1, Color3.fromRGB(255, 120, 160), function()
            pcall(function() panelGui:Destroy() end)
            runTableMode()
        end)
        mk(rt("phone"), 0.52, Color3.fromRGB(255, 105, 150), function()
            pcall(function() panelGui:Destroy() end)
            runPhoneMode()
        end)
    end

    UI.action(scroll, 63, T("reticle notice", "reticle notice", "reticle notice"), function()
        if RN.active then
            disconnectAll()
        else
            openModePanel()
        end
    end)
end

-- ESP @sabrine | name + role color + invisible + dropped gun
-- Knife=red Gun=blue NoWeapon=green | AlwaysOnTop
do
local espActive = false
local ESP_NAME = "CNP_ToolESP"
local ESP_TAG = "CNP_NameESP"
local ESP_DROP = "CNP_DropGunESP"
local ESP_COLORS = {
    Knife = Color3.fromRGB(255, 70, 90),
    Gun   = Color3.fromRGB(70, 140, 255),
    None  = Color3.fromRGB(80, 220, 120), -- green = no gun/knife
}
local espLoopToken = 0

local function espHasTool(plr, toolName)
    local bp = plr:FindFirstChildOfClass("Backpack")
    if bp and bp:FindFirstChild(toolName) then return true end
    local ch = plr.Character
    if ch and ch:FindFirstChild(toolName) then return true end
    return false
end

local function espClear(plr)
    local ch = plr.Character
    if ch then
        local h = ch:FindFirstChild(ESP_NAME)
        if h then h:Destroy() end
        local t = ch:FindFirstChild(ESP_TAG)
        if t then t:Destroy() end
    end
end

local function espNameTag(plr, ch, col)
    local head = ch:FindFirstChild("Head")
    if not head then return end
    local tag = ch:FindFirstChild(ESP_TAG)
    if not tag then
        tag = Instance.new("BillboardGui")
        tag.Name = ESP_TAG
        tag.Size = UDim2.fromOffset(120, 18)
        tag.StudsOffset = Vector3.new(0, 2.2, 0)
        tag.AlwaysOnTop = true
        tag.MaxDistance = 200
        tag.Parent = ch
        local lab = Instance.new("TextLabel")
        lab.Name = "Name"
        lab.Size = UDim2.fromScale(1, 1)
        lab.BackgroundTransparency = 1
        lab.Font = Enum.Font.GothamBold
        lab.TextSize = 14
        lab.TextStrokeTransparency = 0.4
        lab.Parent = tag
    end
    tag.Adornee = head
    local lab = tag:FindFirstChild("Name")
    if lab then
        lab.Text = plr.DisplayName ~= plr.Name and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
        lab.TextColor3 = col
    end
end

local function espUpdate(plr)
    if plr == player then return end
    local ch = plr.Character
    if not ch then
        espClear(plr)
        return
    end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    -- still ESP when invisible / low transparency parts; only skip if dead
    if hum and hum.Health <= 0 then
        espClear(plr)
        return
    end
    local col = ESP_COLORS.None
    if espHasTool(plr, "Knife") then
        col = ESP_COLORS.Knife
    elseif espHasTool(plr, "Gun") then
        col = ESP_COLORS.Gun
    end
    local hl = ch:FindFirstChild(ESP_NAME)
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = ESP_NAME
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- through walls + invisible
        hl.FillTransparency = 0.85
        hl.Parent = ch
    end
    hl.Adornee = ch
    hl.OutlineColor = col
    hl.OutlineTransparency = 0
    hl.FillColor = col
    espNameTag(plr, ch, col)
end

local function espClearDrops()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == ESP_DROP then
            pcall(function() obj:Destroy() end)
        end
    end
end

local function espUpdateDrops()
    -- dropped Gun tools in workspace (not in character/backpack)
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Tool") and (obj.Name == "Gun" or obj.Name:lower() == "gun") then
            local hl = obj:FindFirstChild(ESP_DROP)
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = ESP_DROP
                hl.Adornee = obj
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillColor = ESP_COLORS.Gun
                hl.OutlineColor = ESP_COLORS.Gun
                hl.FillTransparency = 0.7
                hl.OutlineTransparency = 0
                hl.Parent = obj
            end
        end
    end
end

local function espStop()
    espActive = false
    espLoopToken = espLoopToken + 1
    for _, plr in ipairs(Players:GetPlayers()) do espClear(plr) end
    espClearDrops()
end

local function espStart()
    if espActive then return end
    espActive = true
    espLoopToken = espLoopToken + 1
    local my = espLoopToken
    task.spawn(function()
        while espActive and my == espLoopToken do
            for _, plr in ipairs(Players:GetPlayers()) do
                pcall(espUpdate, plr)
            end
            pcall(espUpdateDrops)
            task.wait(0.65)
        end
    end)
end

UI.toggle(scroll, 3, T("esp", "esp", "esp"), false, function(v)
    if v then espStart() else espStop() end
end)

end -- close ESP block

end -- close LIST USER block (fix)
local miniGui = Instance.new("ScreenGui")
miniGui.Name = "CNP_MiniIcon"
miniGui.ResetOnSpawn = false
miniGui.IgnoreGuiInset = true
miniGui.DisplayOrder = 2147483646
miniGui.Enabled = false
pcall(function() miniGui.Parent = game:GetService("CoreGui") end)
if not miniGui.Parent then miniGui.Parent = pg end

-- icon S xanh lá @sabrine
-- minimize icon (image, no S letter)
local miniIcon = Instance.new("ImageButton", miniGui)
do
    local px = (rawget(_G, "CNP_MiniIconSize") or 56)
    miniIcon.Size = UDim2.fromOffset(px, px)
end
miniIcon.Position = UDim2.new(0.03, 0, 0.45, 0)
_G.CNP_ApplyMiniIconSize = function(px)
    if miniIcon and miniIcon.Parent then
        miniIcon.Size = UDim2.fromOffset(px, px)
    end
end
miniIcon.Rotation = 0
miniIcon.BackgroundColor3 = Color3.fromRGB(198, 48, 52)
miniIcon.BackgroundTransparency = 0
miniIcon.Image = "rbxassetid://96984669727344"
miniIcon.ScaleType = Enum.ScaleType.Fit
miniIcon.BorderSizePixel = 0
miniIcon.AutoButtonColor = false
Instance.new("UICorner", miniIcon).CornerRadius = UDim.new(0, 8)
makeDraggable(miniIcon, miniIcon, 22)

local miniLastClick = 0
local panelFullSize = mainFrame.Size
local panelFullPos = mainFrame.Position
local miniAnimating = false

local function iconCenterOffset(half)
    -- AbsolutePosition is top-left on screen; IgnoreGuiInset matches both GUIs
    task.wait() -- layout after enabling miniGui
    local abs = miniIcon.AbsolutePosition
    local sz = miniIcon.AbsoluteSize
    local cx = abs.X + sz.X * 0.5
    local cy = abs.Y + sz.Y * 0.5
    half = half or 20
    return cx - half, cy - half
end

minBtn.Activated:Connect(function()
    if miniAnimating then return end
    miniAnimating = true
    panelFullSize = mainFrame.Size
    panelFullPos = mainFrame.Position
    miniGui.Enabled = true
    local half = 20
    local targetX, targetY = iconCenterOffset(half)
    -- zoom thẳng vào tâm icon (Quad, không Back = không vọt lên trên)
    local tw = TweenService:Create(mainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.fromOffset(half * 2, half * 2),
        Position = UDim2.fromOffset(targetX, targetY),
    })
    pcall(function()
        TweenService:Create(panelClip, TweenInfo.new(0.24), { GroupTransparency = 0.4 }):Play()
    end)
    tw:Play()
    tw.Completed:Wait()
    mainGui.Enabled = false
    mainFrame.Size = panelFullSize
    mainFrame.Position = panelFullPos
    pcall(function() panelClip.GroupTransparency = 0 end)
    miniAnimating = false
end)

miniIcon.Activated:Connect(function()
    if Drag.moved then return end
    if tick() - miniLastClick < 0.35 then return end
    if miniAnimating then return end
    miniLastClick = tick()
    miniAnimating = true
    local half = 20
    local sx, sy = iconCenterOffset(half)
    mainFrame.Size = UDim2.fromOffset(half * 2, half * 2)
    mainFrame.Position = UDim2.fromOffset(sx, sy)
    pcall(function() panelClip.GroupTransparency = 0.45 end)
    mainGui.Enabled = true
    miniGui.Enabled = false
    local tw = TweenService:Create(mainFrame, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = panelFullSize,
        Position = panelFullPos,
    })
    pcall(function()
        TweenService:Create(panelClip, TweenInfo.new(0.28), { GroupTransparency = 0 }):Play()
    end)
    tw:Play()
    tw.Completed:Wait()
    miniAnimating = false
end)
local confirmGui = Instance.new("ScreenGui")
confirmGui.Name = "CNP_ConfirmClose"
confirmGui.ResetOnSpawn = false
confirmGui.IgnoreGuiInset = true
confirmGui.DisplayOrder = 2147483647 -- highest
confirmGui.Enabled = false
pcall(function() confirmGui.Parent = game:GetService("CoreGui") end)
if not confirmGui.Parent then confirmGui.Parent = pg end

local dimBg = Instance.new("Frame", confirmGui)
dimBg.Size = UDim2.fromScale(1, 1)
dimBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
dimBg.BackgroundTransparency = 0.45
dimBg.BorderSizePixel = 0
dimBg.ZIndex = 10

local card = Instance.new("Frame", confirmGui)
card.Size = UDim2.fromOffset(isMobile and 260 or 280, 150)
card.Position = UDim2.new(0.5, -card.Size.X.Offset/2, 0.5, -75)
card.BackgroundColor3 = UI.bg
card.BorderSizePixel = 0
card.ZIndex = 11
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
local cst = Instance.new("UIStroke", card)
cst.Color = UI.accent
cst.Thickness = 1.5

local confirmTitle = Instance.new("TextLabel", card)
confirmTitle.Size = UDim2.new(1, -20, 0, 28)
confirmTitle.Position = UDim2.new(0, 10, 0, 16)
confirmTitle.BackgroundTransparency = 1
confirmTitle.Text = T("Close panel?", "Tắt panel?", "Fechar painel?")
confirmTitle.TextColor3 = UI.text
confirmTitle.Font = UI.titleFont
confirmTitle.TextSize = 14
confirmTitle.ZIndex = 12

local confirmSub = Instance.new("TextLabel", card)
confirmSub.Size = UDim2.new(1, -20, 0, 24)
confirmSub.Position = UDim2.new(0, 10, 0, 48)
confirmSub.BackgroundTransparency = 1
confirmSub.Text = "sabrine Painel"
confirmSub.TextColor3 = UI.dim
confirmSub.Font = UI.font
confirmSub.TextSize = 12
confirmSub.ZIndex = 12

local yesBtn = Instance.new("TextButton", card)
yesBtn.Size = UDim2.new(0.42, 0, 0, 34)
yesBtn.Position = UDim2.new(0.06, 0, 1, -48)
yesBtn.BackgroundColor3 = UI.accent
yesBtn.Text = T("Yes", "Có", "Sim")
yesBtn.TextColor3 = Color3.new(1, 1, 1)
yesBtn.Font = UI.font
yesBtn.TextSize = 12
yesBtn.BorderSizePixel = 0
yesBtn.ZIndex = 12
Instance.new("UICorner", yesBtn).CornerRadius = UDim.new(0, 6)

local noBtn = Instance.new("TextButton", card)
noBtn.Size = UDim2.new(0.42, 0, 0, 34)
noBtn.Position = UDim2.new(0.52, 0, 1, -48)
noBtn.BackgroundColor3 = UI.row
noBtn.Text = T("No", "Không", "Não")
noBtn.TextColor3 = UI.text
noBtn.Font = UI.font
noBtn.TextSize = 12
noBtn.BorderSizePixel = 0
noBtn.ZIndex = 12
Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 6)

closeBtnMain.Activated:Connect(function()
    confirmGui.DisplayOrder = 2147483647
    confirmGui.Enabled = true
end)
noBtn.Activated:Connect(function()
    confirmGui.Enabled = false
end)
yesBtn.Activated:Connect(function()
    confirmGui.Enabled = false
    mainGui.Enabled = false
    miniGui.Enabled = false
end)

-- ADVANCED: KEY GATE + GEAR + BEAM
local TOOLS_KEY = "" -- key system removed
local toolsUnlocked = true

end
CNP_Features()

local function CNP_GearSection()
local function getHum()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getBackpack()
    local bag = player:FindFirstChildOfClass("Backpack")
    if bag then return bag end
    local ok, b = pcall(function() return player:WaitForChild("Backpack", 3) end)
    if ok then return b end
    return nil
end


local function carpetReleaseMove(hum)
    if not hum then return end
    pcall(function()
        hum.PlatformStand = false
        hum.Sit = false
        hum.AutoRotate = true
        if hum.WalkSpeed < 1 and not speedEnabled then
            hum.WalkSpeed = BASE_SPEED
        end
    end)
    -- do not force MouseBehavior.Default if user is shiftlocked
    pcall(function()
        if not enableOldShiftLock
            and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
            -- leave as-is
        end
    end)
end

local function createRainbowCarpet()
    local BaseUrl = "http://www.roblox.com/asset/?id="
    local CarpetPieces = {
        { MeshId = 223079795 }, { MeshId = 223079835 },
        { MeshId = 223079888 }, { MeshId = 223079981 },
    }
    local CarpetSize = Vector3.new(3, 0.5, 6.5)
    local CarpetOffset = Vector3.new(0, -1.6, 0.5)
    local CameraSpeed = { X = 70, Z = 105 }
    local Rate = 1 / 10
    local RainbowColors = {
        Color3.new(1, 0, 0), Color3.new(1, 0.5, 0), Color3.new(1, 1, 0), Color3.new(0, 1, 0),
        Color3.new(0, 1, 1), Color3.new(0, 0, 1), Color3.new(0.5, 0, 1),
    }
    local Grips = {
        Normal = CFrame.new(-1.5, 0, 0, 0, 0, -1, -1, 8.90154915e-005, 0, 8.90154915e-005, 1, 0),
        Flying = CFrame.new(-1.5, 0.5, -0.75, -1, 0, -8.99756625e-009, -8.99756625e-009, 8.10000031e-008, 1, 7.28802977e-016, 0.99999994, -8.10000103e-008),
    }
    local old = bp:FindFirstChild("Rainbow Carpet") or (player.Character and player.Character:FindFirstChild("Rainbow Carpet"))
    if old then old:Destroy() end

    local Tool = Instance.new("Tool")
    Tool.Name = "Rainbow Carpet"
    Tool.RequiresHandle = true
    Tool.CanBeDropped = false
    Tool.Grip = Grips.Normal
    Tool.TextureId = "rbxassetid://223080070"

    local Handle = Instance.new("Part")
    Handle.Name = "Handle"; Handle.Size = CarpetSize
    Handle.Transparency = 1; Handle.CanCollide = false; Handle.Massless = true
    Handle.Parent = Tool

    local Roll = Instance.new("Part")
    Roll.Name = "Roll"; Roll.Size = CarpetSize
    Roll.CanCollide = false; Roll.Massless = true
    local RollMesh = Instance.new("SpecialMesh")
    RollMesh.MeshType = Enum.MeshType.FileMesh
    RollMesh.MeshId = BaseUrl .. "223079737"
    RollMesh.Scale = Vector3.new(1.125, 1.125, 1.125)
    RollMesh.TextureId = BaseUrl .. "223080038"
    RollMesh.Parent = Roll
    local RollWeld = Instance.new("Weld")
    RollWeld.Part0 = Handle; RollWeld.Part1 = Roll; RollWeld.Parent = Roll
    Roll.Parent = Tool

    local SitR6 = Instance.new("Animation"); SitR6.AnimationId = "http://www.roblox.com/asset/?id=225279725"; SitR6.Parent = Tool
    local SitR15 = Instance.new("Animation"); SitR15.AnimationId = "rbxassetid://855828754"; SitR15.Parent = Tool

    local Flying, ToolEquipped, Cooldown = false, false, false
    local Character, Humanoid, Root
    local FlightSpin, FlightPower, FlightHold, AnimTrack, FlightConn
    local TrailFolder = Workspace:FindFirstChild("CarpetRainbow") or Instance.new("Folder")
    TrailFolder.Name = "CarpetRainbow"; TrailFolder.Parent = Workspace

    local function CheckIfAlive()
        return Character and Character.Parent and Humanoid and Humanoid.Parent and Humanoid.Health > 0
            and Root and Root.Parent
    end
    local function CleanUpCarpet()
        for _, v in ipairs(Tool:GetChildren()) do
            if v:IsA("BasePart") and v ~= Handle and v.Name ~= "Roll" then v:Destroy() end
        end
    end
    local function BuildCarpet()
        local n = #CarpetPieces
        for i, v in ipairs(CarpetPieces) do
            local part = Instance.new("Part")
            part.Size = Vector3.new(CarpetSize.X, CarpetSize.Y, CarpetSize.Z / n)
            part.CanCollide = false; part.Massless = true
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. v.MeshId
            mesh.TextureId = BaseUrl .. "223080038"
            mesh.Scale = Vector3.new(1.125, 1.125, 1.125)
            mesh.Parent = part
            local weld = Instance.new("Weld")
            weld.Part0 = Root
            weld.C0 = CFrame.new(CarpetOffset)
            weld.Part1 = part
            local xOff = ((i == 1 or i == n) and -0.005) or 0
            local zOff = (-((CarpetSize.Z / 2) - (part.Size.Z / 2))) + (part.Size.Z * (i - 1))
                + ((i == 2 and 0.245) or (i == 3 and 0.04) or (i == n and 0.28) or 0)
            weld.C1 = CFrame.new(0, xOff, zOff)
            weld.Parent = part
            part.Parent = Tool
        end
    end
    local function PlaySit()
        if not Humanoid then return end
        local anim = (Humanoid.RigType == Enum.HumanoidRigType.R15) and SitR15 or SitR6
        pcall(function()
            local animator = Humanoid:FindFirstChildOfClass("Animator") or Humanoid
            if AnimTrack then AnimTrack:Stop() end
            AnimTrack = animator:LoadAnimation(anim)
            AnimTrack:Play()
        end)
    end
    local function StopSit()
        if AnimTrack then pcall(function() AnimTrack:Stop() end); AnimTrack = nil end
    end
    local function CreateRainbow(lastPlace, currentPlace)
        local distance = (lastPlace - currentPlace).Magnitude
        if distance < 0.1 then return end
        local length = distance + 3.5
        local mid = CFrame.new(lastPlace + (currentPlace - lastPlace).Unit * (distance / 2), currentPlace)
        local model = Instance.new("Model")
        for i, color in ipairs(RainbowColors) do
            local p = Instance.new("Part")
            p.Anchored = true; p.CanCollide = false; p.Material = Enum.Material.SmoothPlastic
            p.Reflectance = 0.25; p.Transparency = 0.1
            p.Size = Vector3.new(0.5, 0.5, length)
            p.CFrame = mid * CFrame.new((i - 4) * 0.5, 0, 0)
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. "9856898"; mesh.TextureId = BaseUrl .. "1361097"
            mesh.Scale = p.Size * 2
            mesh.VertexColor = Vector3.new(color.R, color.G, color.B)
            mesh.Parent = p
            local light = Instance.new("PointLight")
            light.Brightness = 8; light.Range = 5; light.Color = color; light.Parent = p
            p.Parent = model
        end
        model.Parent = TrailFolder
        Debris:AddItem(model, 1)
    end
    local ControlsModule
    pcall(function()
        ControlsModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)):GetControls()
    end)
    local function GetMoveVector()
        if ControlsModule then
            local ok, v = pcall(function() return ControlsModule:GetMoveVector() end)
            if ok and typeof(v) == "Vector3" then return v end
        end
        local md = Humanoid and Humanoid.MoveDirection or Vector3.zero
        local cf = Workspace.CurrentCamera.CFrame
        return Vector3.new(md:Dot(cf.RightVector), 0, -md:Dot(cf.LookVector))
    end
    local function StopFlying()
        Flying = false
        if FlightConn then FlightConn:Disconnect(); FlightConn = nil end
        for _, v in ipairs({ FlightSpin, FlightPower, FlightHold }) do
            if v and v.Parent then pcall(function() v:Destroy() end) end
        end
        FlightSpin, FlightPower, FlightHold = nil, nil, nil
        -- nuke any leftover movers that can freeze movement
        if Root then
            for _, ch in ipairs(Root:GetChildren()) do
                local n = ch.Name
                if n == "FlightSpin" or n == "FlightPower" or n == "FlightHold"
                    or ch:IsA("BodyVelocity") or ch:IsA("BodyPosition") or ch:IsA("BodyGyro") then
                    if n:find("Flight") or n == "FlightSpin" or n == "FlightPower" or n == "FlightHold" then
                        pcall(function() ch:Destroy() end)
                    end
                end
            end
        end
        if CheckIfAlive() then
            pcall(function()
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end)
            Humanoid.PlatformStand = false
            Humanoid.AutoRotate = true
            Humanoid.Sit = false
            if not speedEnabled then
                Humanoid.WalkSpeed = BASE_SPEED
            elseif Humanoid.WalkSpeed < 1 then
                Humanoid.WalkSpeed = BASE_SPEED
            end
            pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            task.defer(function()
                if Humanoid and Humanoid.Parent then
                    Humanoid.PlatformStand = false
                    if Humanoid.WalkSpeed < 1 then Humanoid.WalkSpeed = BASE_SPEED end
                end
            end)
        end
        StopSit(); Tool.Grip = Grips.Normal; CleanUpCarpet(); Roll.Transparency = 0
    end
    local function StartFlying()
        Flying = true; Roll.Transparency = 1; CleanUpCarpet(); BuildCarpet(); PlaySit()
        Tool.Grip = Grips.Flying
        FlightSpin = Instance.new("BodyGyro")
        FlightSpin.P = 1e6; FlightSpin.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        FlightSpin.CFrame = Root.CFrame; FlightSpin.Parent = Root
        FlightPower = Instance.new("BodyVelocity")
        FlightPower.Velocity = Vector3.zero; FlightPower.P = 10000
        FlightPower.MaxForce = Vector3.zero; FlightPower.Parent = Root
        FlightHold = Instance.new("BodyPosition")
        FlightHold.P = 1e5; FlightHold.MaxForce = Vector3.zero
        FlightHold.Position = Root.Position; FlightHold.Parent = Root
        Humanoid.WalkSpeed = 0; Humanoid.PlatformStand = false; Humanoid.AutoRotate = false
        Root.AssemblyLinearVelocity = Vector3.zero
        FlightConn = RunService.Heartbeat:Connect(function()
            if not (Flying and ToolEquipped and CheckIfAlive()) then StopFlying(); return end
            Humanoid.Jump = false
            local look = Workspace.CurrentCamera.CFrame.LookVector
            local right = Workspace.CurrentCamera.CFrame.RightVector
            local mv = GetMoveVector()
            local push = (look * (-mv.Z) * CameraSpeed.Z) + (right * mv.X * CameraSpeed.X)
            FlightSpin.CFrame = CFrame.new(Vector3.zero, look)
            if push.Magnitude < 1 then
                FlightHold.MaxForce = Vector3.new(FlightHold.P, FlightHold.P, FlightHold.P)
                FlightPower.MaxForce = Vector3.zero
                FlightHold.Position = Root.Position
            else
                FlightHold.MaxForce = Vector3.zero
                FlightPower.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            end
            FlightPower.Velocity = push
        end)
        task.spawn(function()
            local lastPlace
            while Flying and ToolEquipped and CheckIfAlive() do
                local current = (Root.CFrame * CFrame.new(CarpetOffset)).Position
                local vel = Root.AssemblyLinearVelocity
                local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
                if lastPlace and speed > 10 then
                    CreateRainbow(lastPlace, current); lastPlace = current
                elseif not lastPlace then
                    lastPlace = current
                end
                task.wait(Rate)
            end
        end)
    end
    Tool.Equipped:Connect(function()
        Character = Tool.Parent
        Humanoid = Character:FindFirstChildOfClass("Humanoid")
        Root = Character:FindFirstChild("HumanoidRootPart")
        ToolEquipped = true; Tool.Grip = Grips.Normal
    end)
    Tool.Unequipped:Connect(function()
        ToolEquipped = false
        if Flying then StopFlying() end
        Roll.Transparency = 0
    end)
    Tool.Activated:Connect(function()
        if Cooldown or not CheckIfAlive() then return end
        Cooldown = true
        if Flying then StopFlying() else StartFlying() end
        task.delay(2, function() Cooldown = false end)
    end)
    return Tool
end

local function createBloodCarpet()
    local BaseUrl = "http://www.roblox.com/asset/?id="
    local CarpetIconId = "rbxassetid://72140049013374"
    local CarpetTextureId = "rbxassetid://137578723613004"

    local CarpetPieces = {
        { MeshId = 223079795 }, { MeshId = 223079835 },
        { MeshId = 223079888 }, { MeshId = 223079981 },
    }
    local CarpetSize = Vector3.new(3, 0.5, 6.5)
    local CarpetOffset = Vector3.new(0, -1.6, 0.5)
    local CameraSpeed = { X = 70, Z = 105 }
    local Rate = 1 / 10
    local StripeWidth = 0.32

    local BloodColors = {
        Color3.fromRGB(45, 0, 0),
        Color3.fromRGB(80, 0, 4),
        Color3.fromRGB(120, 0, 8),
        Color3.fromRGB(165, 5, 12),
        Color3.fromRGB(215, 15, 18),
        Color3.fromRGB(255, 35, 35),
        Color3.fromRGB(215, 15, 18),
        Color3.fromRGB(165, 5, 12),
        Color3.fromRGB(120, 0, 8),
        Color3.fromRGB(80, 0, 4),
        Color3.fromRGB(45, 0, 0),
    }

    local CarpetTint = Vector3.new(1, 1, 1)

    local Grips = {
        Normal = CFrame.new(-1.5, 0, 0, 0, 0, -1, -1, 8.90154915e-005, 0, 8.90154915e-005, 1, 0),
        Flying = CFrame.new(-1.5, 0.5, -0.75, -1, 0, -8.99756625e-009, -8.99756625e-009, 8.10000031e-008, 1, 7.28802977e-016, 0.99999994, -8.10000103e-008),
    }

    local bag = getBackpack and getBackpack() or bp
    local char0 = player.Character
    local old = (bag and bag:FindFirstChild("Blood Carpet"))
        or (char0 and char0:FindFirstChild("Blood Carpet"))
    if old then old:Destroy() end

    local Tool = Instance.new("Tool")
    Tool.Name = "Blood Carpet"
    Tool.RequiresHandle = true
    Tool.CanBeDropped = false
    Tool.Grip = Grips.Normal
    Tool.TextureId = CarpetIconId

    local Handle = Instance.new("Part")
    Handle.Name = "Handle"
    Handle.Size = CarpetSize
    Handle.Transparency = 1
    Handle.CanCollide = false
    Handle.Massless = true
    Handle.Parent = Tool

    local Roll = Instance.new("Part")
    Roll.Name = "Roll"
    Roll.Size = CarpetSize
    Roll.CanCollide = false
    Roll.Massless = true

    local RollMesh = Instance.new("SpecialMesh")
    RollMesh.MeshType = Enum.MeshType.FileMesh
    RollMesh.MeshId = BaseUrl .. "223079737"
    RollMesh.Scale = Vector3.new(1.125, 1.125, 1.125)
    RollMesh.TextureId = CarpetTextureId
    RollMesh.VertexColor = CarpetTint
    RollMesh.Parent = Roll

    local RollWeld = Instance.new("Weld")
    RollWeld.Part0 = Handle
    RollWeld.Part1 = Roll
    RollWeld.Parent = Roll
    Roll.Parent = Tool

    local SitR6 = Instance.new("Animation")
    SitR6.AnimationId = "http://www.roblox.com/asset/?id=225279725"
    SitR6.Parent = Tool

    local SitR15 = Instance.new("Animation")
    SitR15.AnimationId = "rbxassetid://855828754"
    SitR15.Parent = Tool

    local Flying, ToolEquipped, Cooldown = false, false, false
    local Character, Humanoid, Root
    local FlightSpin, FlightPower, FlightHold, AnimTrack, FlightConn

    local TrailFolder = Workspace:FindFirstChild("CarpetBlood") or Instance.new("Folder")
    TrailFolder.Name = "CarpetBlood"
    TrailFolder.Parent = Workspace

    local function CheckIfAlive()
        return Character and Character.Parent
            and Humanoid and Humanoid.Parent and Humanoid.Health > 0
            and Root and Root.Parent
    end

    local function CleanUpCarpet()
        for _, v in ipairs(Tool:GetChildren()) do
            if v:IsA("BasePart") and v ~= Handle and v.Name ~= "Roll" then
                v:Destroy()
            end
        end
    end

    local function BuildCarpet()
        local n = #CarpetPieces
        for i, v in ipairs(CarpetPieces) do
            local part = Instance.new("Part")
            part.Size = Vector3.new(CarpetSize.X, CarpetSize.Y, CarpetSize.Z / n)
            part.CanCollide = false
            part.Massless = true

            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. v.MeshId
            mesh.TextureId = CarpetTextureId
            mesh.Scale = Vector3.new(1.125, 1.125, 1.125)
            mesh.VertexColor = CarpetTint
            mesh.Parent = part

            local weld = Instance.new("Weld")
            weld.Part0 = Root
            weld.C0 = CFrame.new(CarpetOffset)
            weld.Part1 = part

            local xOff = ((i == 1 or i == n) and -0.005) or 0
            local zOff = (-((CarpetSize.Z / 2) - (part.Size.Z / 2))) + (part.Size.Z * (i - 1))
                + ((i == 2 and 0.245) or (i == 3 and 0.04) or (i == n and 0.28) or 0)
            weld.C1 = CFrame.new(0, xOff, zOff)
            weld.Parent = part
            part.Parent = Tool
        end
    end

    local function PlaySit()
        if not Humanoid then return end
        local anim = (Humanoid.RigType == Enum.HumanoidRigType.R15) and SitR15 or SitR6
        pcall(function()
            local animator = Humanoid:FindFirstChildOfClass("Animator") or Humanoid
            if AnimTrack then AnimTrack:Stop() end
            AnimTrack = animator:LoadAnimation(anim)
            AnimTrack:Play()
        end)
    end

    local function StopSit()
        if AnimTrack then
            pcall(function() AnimTrack:Stop() end)
            AnimTrack = nil
        end
    end

    local function CreateBloodTrail(lastPlace, currentPlace)
        local distance = (lastPlace - currentPlace).Magnitude
        if distance < 0.1 then return end

        local length = distance + 3.5
        local mid = CFrame.new(lastPlace + (currentPlace - lastPlace).Unit * (distance / 2), currentPlace)
        local model = Instance.new("Model")
        local centerIndex = (#BloodColors + 1) / 2

        for i, color in ipairs(BloodColors) do
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanCollide = false
            p.Material = Enum.Material.SmoothPlastic
            p.Reflectance = 0.25
            p.Transparency = 0.1
            p.Size = Vector3.new(StripeWidth, 0.5, length)
            p.CFrame = mid * CFrame.new((i - centerIndex) * StripeWidth, 0, 0)

            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. "9856898"
            mesh.TextureId = BaseUrl .. "1361097"
            mesh.Scale = Vector3.new(StripeWidth * 2, 1, length * 2)
            mesh.VertexColor = Vector3.new(color.R, color.G, color.B)
            mesh.Parent = p

            local light = Instance.new("PointLight")
            light.Brightness = 4
            light.Range = 5
            light.Color = Color3.fromRGB(180, 0, 10)
            light.Parent = p

            p.Parent = model
        end

        model.Parent = TrailFolder
        Debris:AddItem(model, 1)
    end

    local ControlsModule
    pcall(function()
        ControlsModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)):GetControls()
    end)

    local function GetMoveVector()
        if ControlsModule then
            local ok, v = pcall(function() return ControlsModule:GetMoveVector() end)
            if ok and typeof(v) == "Vector3" then return v end
        end
        local md = Humanoid and Humanoid.MoveDirection or Vector3.zero
        local cf = Workspace.CurrentCamera.CFrame
        return Vector3.new(md:Dot(cf.RightVector), 0, -md:Dot(cf.LookVector))
    end

    local function StopFlying()
        Flying = false
        if FlightConn then
            FlightConn:Disconnect()
            FlightConn = nil
        end
        for _, v in ipairs({ FlightSpin, FlightPower, FlightHold }) do
            if v and v.Parent then
                pcall(function() v:Destroy() end)
            end
        end
        FlightSpin, FlightPower, FlightHold = nil, nil, nil

        if Root then
            for _, ch in ipairs(Root:GetChildren()) do
                local n = ch.Name
                if (n == "FlightSpin" or n == "FlightPower" or n == "FlightHold") then
                    pcall(function() ch:Destroy() end)
                end
            end
        end

        if CheckIfAlive() then
            pcall(function()
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end)
            Humanoid.PlatformStand = false
            Humanoid.AutoRotate = true
            Humanoid.Sit = false
            if not speedEnabled then
                Humanoid.WalkSpeed = BASE_SPEED
            elseif Humanoid.WalkSpeed < 1 then
                Humanoid.WalkSpeed = BASE_SPEED
            end
            pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            task.defer(function()
                if Humanoid and Humanoid.Parent then
                    Humanoid.PlatformStand = false
                    if Humanoid.WalkSpeed < 1 then Humanoid.WalkSpeed = BASE_SPEED end
                end
            end)
        end

        StopSit()
        Tool.Grip = Grips.Normal
        CleanUpCarpet()
        Roll.Transparency = 0
    end

    local function StartFlying()
        Flying = true
        Roll.Transparency = 1
        CleanUpCarpet()
        BuildCarpet()
        PlaySit()
        Tool.Grip = Grips.Flying

        FlightSpin = Instance.new("BodyGyro")
        FlightSpin.Name = "FlightSpin"
        FlightSpin.P = 1e6
        FlightSpin.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        FlightSpin.CFrame = Root.CFrame
        FlightSpin.Parent = Root

        FlightPower = Instance.new("BodyVelocity")
        FlightPower.Name = "FlightPower"
        FlightPower.Velocity = Vector3.zero
        FlightPower.P = 10000
        FlightPower.MaxForce = Vector3.zero
        FlightPower.Parent = Root

        FlightHold = Instance.new("BodyPosition")
        FlightHold.Name = "FlightHold"
        FlightHold.P = 1e5
        FlightHold.MaxForce = Vector3.zero
        FlightHold.Position = Root.Position
        FlightHold.Parent = Root

        Humanoid.WalkSpeed = 0
        Humanoid.PlatformStand = false -- keep shiftlock mouse free
        Humanoid.AutoRotate = false
        Root.AssemblyLinearVelocity = Vector3.zero

        FlightConn = RunService.Heartbeat:Connect(function()
            if not (Flying and ToolEquipped and CheckIfAlive()) then
                StopFlying()
                return
            end
            Humanoid.Jump = false
            local look = Workspace.CurrentCamera.CFrame.LookVector
            local right = Workspace.CurrentCamera.CFrame.RightVector
            local mv = GetMoveVector()
            local push = (look * (-mv.Z) * CameraSpeed.Z) + (right * mv.X * CameraSpeed.X)
            FlightSpin.CFrame = CFrame.new(Vector3.zero, look)
            if push.Magnitude < 1 then
                FlightHold.MaxForce = Vector3.new(FlightHold.P, FlightHold.P, FlightHold.P)
                FlightPower.MaxForce = Vector3.zero
                FlightHold.Position = Root.Position
            else
                FlightHold.MaxForce = Vector3.zero
                FlightPower.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            end
            FlightPower.Velocity = push
        end)

        task.spawn(function()
            local lastPlace
            while Flying and ToolEquipped and CheckIfAlive() do
                local current = (Root.CFrame * CFrame.new(CarpetOffset)).Position
                local vel = Root.AssemblyLinearVelocity
                local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
                if lastPlace and speed > 10 then
                    CreateBloodTrail(lastPlace, current)
                    lastPlace = current
                elseif not lastPlace then
                    lastPlace = current
                end
                task.wait(Rate)
            end
        end)
    end

    Tool.Equipped:Connect(function()
        Character = Tool.Parent
        Humanoid = Character:FindFirstChildOfClass("Humanoid")
        Root = Character:FindFirstChild("HumanoidRootPart")
        ToolEquipped = true
        Tool.Grip = Grips.Normal
    end)

    Tool.Unequipped:Connect(function()
        ToolEquipped = false
        if Flying then StopFlying() end
        Roll.Transparency = 0
    end)

    Tool.Activated:Connect(function()
        if Cooldown or not CheckIfAlive() then return end
        Cooldown = true
        if Flying then StopFlying() else StartFlying() end
        task.delay(2, function() Cooldown = false end)
    end)

    return Tool
end

local function createCinnaCarpet()
    local BaseUrl = "http://www.roblox.com/asset/?id="
    local CarpetIconId = "rbxassetid://104670537921161"
    local CarpetTextureId = "rbxassetid://96331741023084"

    local CarpetPieces = {
        { MeshId = 223079795 }, { MeshId = 223079835 },
        { MeshId = 223079888 }, { MeshId = 223079981 },
    }
    local CarpetSize = Vector3.new(3, 0.5, 6.5)
    local CarpetOffset = Vector3.new(0, -1.6, 0.5)
    local CameraSpeed = { X = 70, Z = 105 }
    local Rate = 1 / 10
    local StripeWidth = 0.32

    local CinnamorollColors = {
        Color3.fromRGB(135, 175, 225),
        Color3.fromRGB(155, 195, 238),
        Color3.fromRGB(180, 218, 248),
        Color3.fromRGB(205, 234, 255),
        Color3.fromRGB(232, 246, 255),
        Color3.fromRGB(255, 252, 250),
        Color3.fromRGB(232, 246, 255),
        Color3.fromRGB(205, 234, 255),
        Color3.fromRGB(180, 218, 248),
        Color3.fromRGB(155, 195, 238),
        Color3.fromRGB(135, 175, 225),
    }

    local CarpetTint = Vector3.new(1, 1, 1)
    local Grips = {
        Normal = CFrame.new(-1.5, 0, 0, 0, 0, -1, -1, 8.90154915e-005, 0, 8.90154915e-005, 1, 0),
        Flying = CFrame.new(-1.5, 0.5, -0.75, -1, 0, -8.99756625e-009, -8.99756625e-009, 8.10000031e-008, 1, 7.28802977e-016, 0.99999994, -8.10000103e-008),
    }

    local bag = getBackpack and getBackpack() or bp
    local char0 = player.Character
    local old = (bag and bag:FindFirstChild("Cinnamoroll Carpet"))
        or (char0 and char0:FindFirstChild("Cinnamoroll Carpet"))
    if old then old:Destroy() end

    local Tool = Instance.new("Tool")
    Tool.Name = "Cinnamoroll Carpet"
    Tool.RequiresHandle = true
    Tool.CanBeDropped = false
    Tool.Grip = Grips.Normal
    Tool.TextureId = CarpetIconId

    local Handle = Instance.new("Part")
    Handle.Name = "Handle"
    Handle.Size = CarpetSize
    Handle.Transparency = 1
    Handle.CanCollide = false
    Handle.Massless = true
    Handle.Parent = Tool

    local Roll = Instance.new("Part")
    Roll.Name = "Roll"
    Roll.Size = CarpetSize
    Roll.CanCollide = false
    Roll.Massless = true

    local RollMesh = Instance.new("SpecialMesh")
    RollMesh.MeshType = Enum.MeshType.FileMesh
    RollMesh.MeshId = BaseUrl .. "223079737"
    RollMesh.Scale = Vector3.new(1.125, 1.125, 1.125)
    RollMesh.TextureId = CarpetTextureId
    RollMesh.VertexColor = CarpetTint
    RollMesh.Parent = Roll

    local RollWeld = Instance.new("Weld")
    RollWeld.Part0 = Handle
    RollWeld.Part1 = Roll
    RollWeld.Parent = Roll
    Roll.Parent = Tool

    local SitR6 = Instance.new("Animation")
    SitR6.AnimationId = "http://www.roblox.com/asset/?id=225279725"
    SitR6.Parent = Tool
    local SitR15 = Instance.new("Animation")
    SitR15.AnimationId = "rbxassetid://855828754"
    SitR15.Parent = Tool

    local Flying, ToolEquipped, Cooldown = false, false, false
    local Character, Humanoid, Root
    local FlightSpin, FlightPower, FlightHold, AnimTrack, FlightConn

    local TrailFolder = Workspace:FindFirstChild("CarpetCinna") or Instance.new("Folder")
    TrailFolder.Name = "CarpetCinna"
    TrailFolder.Parent = Workspace

    local function CheckIfAlive()
        return Character and Character.Parent
            and Humanoid and Humanoid.Parent and Humanoid.Health > 0
            and Root and Root.Parent
    end

    local function CleanUpCarpet()
        for _, v in ipairs(Tool:GetChildren()) do
            if v:IsA("BasePart") and v ~= Handle and v.Name ~= "Roll" then
                v:Destroy()
            end
        end
    end

    local function BuildCarpet()
        local n = #CarpetPieces
        for i, v in ipairs(CarpetPieces) do
            local part = Instance.new("Part")
            part.Size = Vector3.new(CarpetSize.X, CarpetSize.Y, CarpetSize.Z / n)
            part.CanCollide = false
            part.Massless = true
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. v.MeshId
            mesh.TextureId = CarpetTextureId
            mesh.Scale = Vector3.new(1.125, 1.125, 1.125)
            mesh.VertexColor = CarpetTint
            mesh.Parent = part
            local weld = Instance.new("Weld")
            weld.Part0 = Root
            weld.C0 = CFrame.new(CarpetOffset)
            weld.Part1 = part
            local xOff = ((i == 1 or i == n) and -0.005) or 0
            local zOff = (-((CarpetSize.Z / 2) - (part.Size.Z / 2))) + (part.Size.Z * (i - 1))
                + ((i == 2 and 0.245) or (i == 3 and 0.04) or (i == n and 0.28) or 0)
            weld.C1 = CFrame.new(0, xOff, zOff)
            weld.Parent = part
            part.Parent = Tool
        end
    end

    local function PlaySit()
        if not Humanoid then return end
        local anim = (Humanoid.RigType == Enum.HumanoidRigType.R15) and SitR15 or SitR6
        pcall(function()
            local animator = Humanoid:FindFirstChildOfClass("Animator") or Humanoid
            if AnimTrack then AnimTrack:Stop() end
            AnimTrack = animator:LoadAnimation(anim)
            AnimTrack:Play()
        end)
    end

    local function StopSit()
        if AnimTrack then pcall(function() AnimTrack:Stop() end); AnimTrack = nil end
    end

    local function CreateCinnamorollTrail(lastPlace, currentPlace)
        local distance = (lastPlace - currentPlace).Magnitude
        if distance < 0.1 then return end
        local length = distance + 3.5
        local mid = CFrame.new(lastPlace + (currentPlace - lastPlace).Unit * (distance / 2), currentPlace)
        local model = Instance.new("Model")
        local centerIndex = (#CinnamorollColors + 1) / 2
        for i, color in ipairs(CinnamorollColors) do
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanCollide = false
            p.Material = Enum.Material.SmoothPlastic
            p.Reflectance = 0.2
            p.Transparency = 0.1
            p.Size = Vector3.new(StripeWidth, 0.5, length)
            p.CFrame = mid * CFrame.new((i - centerIndex) * StripeWidth, 0, 0)
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. "9856898"
            mesh.TextureId = BaseUrl .. "1361097"
            mesh.Scale = Vector3.new(StripeWidth * 2, 1, length * 2)
            mesh.VertexColor = Vector3.new(color.R, color.G, color.B)
            mesh.Parent = p
            local light = Instance.new("PointLight")
            light.Brightness = 4
            light.Range = 5
            light.Color = Color3.fromRGB(185, 222, 255)
            light.Parent = p
            p.Parent = model
        end
        model.Parent = TrailFolder
        Debris:AddItem(model, 1)
    end

    local ControlsModule
    pcall(function()
        ControlsModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)):GetControls()
    end)

    local function GetMoveVector()
        if ControlsModule then
            local ok, v = pcall(function() return ControlsModule:GetMoveVector() end)
            if ok and typeof(v) == "Vector3" then return v end
        end
        local md = Humanoid and Humanoid.MoveDirection or Vector3.zero
        local cf = Workspace.CurrentCamera.CFrame
        return Vector3.new(md:Dot(cf.RightVector), 0, -md:Dot(cf.LookVector))
    end

    local function StopFlying()
        Flying = false
        if FlightConn then FlightConn:Disconnect(); FlightConn = nil end
        for _, v in ipairs({ FlightSpin, FlightPower, FlightHold }) do
            if v and v.Parent then pcall(function() v:Destroy() end) end
        end
        FlightSpin, FlightPower, FlightHold = nil, nil, nil
        if Root then
            for _, ch in ipairs(Root:GetChildren()) do
                if ch.Name == "FlightSpin" or ch.Name == "FlightPower" or ch.Name == "FlightHold" then
                    pcall(function() ch:Destroy() end)
                end
            end
        end
        if CheckIfAlive() then
            pcall(function()
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end)
            Humanoid.PlatformStand = false
            Humanoid.AutoRotate = true
            Humanoid.Sit = false
            if not speedEnabled or Humanoid.WalkSpeed < 1 then
                Humanoid.WalkSpeed = BASE_SPEED
            end
            pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
        StopSit()
        Tool.Grip = Grips.Normal
        CleanUpCarpet()
        Roll.Transparency = 0
    end

    local function StartFlying()
        Flying = true
        Roll.Transparency = 1
        CleanUpCarpet()
        BuildCarpet()
        PlaySit()
        Tool.Grip = Grips.Flying
        FlightSpin = Instance.new("BodyGyro")
        FlightSpin.Name = "FlightSpin"
        FlightSpin.P = 1e6
        FlightSpin.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        FlightSpin.CFrame = Root.CFrame
        FlightSpin.Parent = Root
        FlightPower = Instance.new("BodyVelocity")
        FlightPower.Name = "FlightPower"
        FlightPower.Velocity = Vector3.zero
        FlightPower.P = 10000
        FlightPower.MaxForce = Vector3.zero
        FlightPower.Parent = Root
        FlightHold = Instance.new("BodyPosition")
        FlightHold.Name = "FlightHold"
        FlightHold.P = 1e5
        FlightHold.MaxForce = Vector3.zero
        FlightHold.Position = Root.Position
        FlightHold.Parent = Root
        Humanoid.WalkSpeed = 0
        Humanoid.PlatformStand = false -- keep shiftlock mouse free
        Humanoid.AutoRotate = false
        Root.AssemblyLinearVelocity = Vector3.zero
        FlightConn = RunService.Heartbeat:Connect(function()
            if not (Flying and ToolEquipped and CheckIfAlive()) then StopFlying(); return end
            Humanoid.Jump = false
            local look = Workspace.CurrentCamera.CFrame.LookVector
            local right = Workspace.CurrentCamera.CFrame.RightVector
            local mv = GetMoveVector()
            local push = (look * (-mv.Z) * CameraSpeed.Z) + (right * mv.X * CameraSpeed.X)
            FlightSpin.CFrame = CFrame.new(Vector3.zero, look)
            if push.Magnitude < 1 then
                FlightHold.MaxForce = Vector3.new(FlightHold.P, FlightHold.P, FlightHold.P)
                FlightPower.MaxForce = Vector3.zero
                FlightHold.Position = Root.Position
            else
                FlightHold.MaxForce = Vector3.zero
                FlightPower.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            end
            FlightPower.Velocity = push
        end)
        task.spawn(function()
            local lastPlace
            while Flying and ToolEquipped and CheckIfAlive() do
                local current = (Root.CFrame * CFrame.new(CarpetOffset)).Position
                local vel = Root.AssemblyLinearVelocity
                local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
                if lastPlace and speed > 10 then
                    CreateCinnamorollTrail(lastPlace, current)
                    lastPlace = current
                elseif not lastPlace then
                    lastPlace = current
                end
                task.wait(Rate)
            end
        end)
    end

    Tool.Equipped:Connect(function()
        Character = Tool.Parent
        Humanoid = Character:FindFirstChildOfClass("Humanoid")
        Root = Character:FindFirstChild("HumanoidRootPart")
        ToolEquipped = true
        Tool.Grip = Grips.Normal
    end)
    Tool.Unequipped:Connect(function()
        ToolEquipped = false
        if Flying then StopFlying() end
        Roll.Transparency = 0
    end)
    Tool.Activated:Connect(function()
        if Cooldown or not CheckIfAlive() then return end
        Cooldown = true
        if Flying then StopFlying() else StartFlying() end
        task.delay(2, function() Cooldown = false end)
    end)

    return Tool
end

local function createGoldCarpet()
    local BaseUrl = "http://www.roblox.com/asset/?id="
    local CarpetPieces = {
        { MeshId = 223079795 }, { MeshId = 223079835 },
        { MeshId = 223079888 }, { MeshId = 223079981 },
    }
    local CarpetSize = Vector3.new(3, 0.5, 6.5)
    local CameraSpeed = { X = 70, Z = 105 }
    local Rate = 1 / 10
    local RainbowColors = {
        Color3.new(1, 0, 0), Color3.new(1, 0.5, 0), Color3.new(1, 1, 0), Color3.new(0, 1, 0),
        Color3.new(0, 1, 1), Color3.new(0, 0, 1), Color3.new(0.5, 0, 1),
    }
    local Grips = {
        Normal = CFrame.new(-1.5, 0, 0, 0, 0, -1, -1, 8.90154915e-005, 0, 8.90154915e-005, 1, 0),
        Flying = CFrame.new(-1.5, 0.5, -0.75, -1, 0, -8.99756625e-009, -8.99756625e-009, 8.10000031e-008, 1, 7.28802977e-016, 0.99999994, -8.10000103e-008),
    }
    local old = bp:FindFirstChild("Flying Carpet") or (player.Character and player.Character:FindFirstChild("Flying Carpet"))
    if old then old:Destroy() end

    local Tool = Instance.new("Tool")
    Tool.Name = "Flying Carpet"
    Tool.RequiresHandle = true
    Tool.CanBeDropped = false
    Tool.Grip = Grips.Normal
    Tool.TextureId = "rbxassetid://1014109561"

    local Handle = Instance.new("Part")
    Handle.Name = "Handle"; Handle.Size = CarpetSize
    Handle.Transparency = 1; Handle.CanCollide = false; Handle.Massless = true
    Handle.Parent = Tool

    local Roll = Instance.new("Part")
    Roll.Name = "Roll"; Roll.Size = CarpetSize
    Roll.CanCollide = false; Roll.Massless = true
    local RollMesh = Instance.new("SpecialMesh")
    RollMesh.MeshType = Enum.MeshType.FileMesh
    RollMesh.MeshId = BaseUrl .. "223079737"
    RollMesh.Scale = Vector3.new(1.125, 1.125, 1.125)
    RollMesh.TextureId = BaseUrl .. "1014108463"
    RollMesh.Parent = Roll
    local RollWeld = Instance.new("Weld")
    RollWeld.Part0 = Handle; RollWeld.Part1 = Roll; RollWeld.Parent = Roll
    Roll.Parent = Tool

    local SitR6 = Instance.new("Animation"); SitR6.AnimationId = "http://www.roblox.com/asset/?id=225279725"; SitR6.Parent = Tool
    local SitR15 = Instance.new("Animation"); SitR15.AnimationId = "rbxassetid://855828754"; SitR15.Parent = Tool

    local Flying, ToolEquipped, Cooldown = false, false, false
    local Character, Humanoid, Root
    local FlightSpin, FlightPower, FlightHold, AnimTrack, FlightConn
    local TrailFolder = Workspace:FindFirstChild("CarpetRainbow") or Instance.new("Folder")
    TrailFolder.Name = "CarpetRainbow"; TrailFolder.Parent = Workspace

    local function CheckIfAlive()
        return Character and Character.Parent and Humanoid and Humanoid.Parent and Humanoid.Health > 0
            and Root and Root.Parent
    end
    local function CleanUpCarpet()
        for _, v in ipairs(Tool:GetChildren()) do
            if v:IsA("BasePart") and v ~= Handle and v.Name ~= "Roll" then v:Destroy() end
        end
    end
    local function BuildCarpet()
        local n = #CarpetPieces
        for i, v in ipairs(CarpetPieces) do
            local part = Instance.new("Part")
            part.Size = Vector3.new(CarpetSize.X, CarpetSize.Y, CarpetSize.Z / n)
            part.CanCollide = false; part.Massless = true
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. v.MeshId
            mesh.TextureId = BaseUrl .. "1014108463"
            mesh.Scale = Vector3.new(1.125, 1.125, 1.125)
            mesh.Parent = part
            local weld = Instance.new("Weld")
            weld.Part0 = Handle; weld.Part1 = part
            local xOff = ((i == 1 or i == n) and -0.005) or 0
            local zOff = (-((Handle.Size.Z / 2) - (part.Size.Z / 2))) + (part.Size.Z * (i - 1))
                + ((i == 2 and 0.245) or (i == 3 and 0.04) or (i == n and 0.28) or 0)
            weld.C1 = CFrame.new(0, xOff, zOff)
            weld.Parent = part
            part.Parent = Tool
        end
    end
    local function PlaySit()
        if not Humanoid then return end
        local anim = (Humanoid.RigType == Enum.HumanoidRigType.R15) and SitR15 or SitR6
        pcall(function()
            local animator = Humanoid:FindFirstChildOfClass("Animator") or Humanoid
            if AnimTrack then AnimTrack:Stop() end
            AnimTrack = animator:LoadAnimation(anim)
            AnimTrack:Play()
        end)
    end
    local function StopSit()
        if AnimTrack then pcall(function() AnimTrack:Stop() end); AnimTrack = nil end
    end
    local function CreateRainbow(lastPlace, currentPlace)
        local distance = (lastPlace - currentPlace).Magnitude
        if distance < 0.1 then return end
        local length = distance + 3.5
        local mid = CFrame.new(lastPlace + (currentPlace - lastPlace).Unit * (distance / 2), currentPlace)
        local model = Instance.new("Model")
        for i, color in ipairs(RainbowColors) do
            local p = Instance.new("Part")
            p.Anchored = true; p.CanCollide = false; p.Material = Enum.Material.SmoothPlastic
            p.BrickColor = BrickColor.new("Gold")
            p.Reflectance = 0.25; p.Transparency = 0.1
            p.Size = Vector3.new(0.5, 0.5, length)
            p.CFrame = mid * CFrame.new((i - 4) * 0.5, 0, 0)
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = BaseUrl .. "9856898"; mesh.TextureId = BaseUrl .. "1361097"
            mesh.Scale = p.Size * 2
            mesh.VertexColor = Vector3.new(239/255, 184/255, 56/255)
            mesh.Parent = p
            local light = Instance.new("PointLight")
            light.Brightness = 8; light.Range = 5; light.Color = color; light.Parent = p
            p.Parent = model
        end
        model.Parent = TrailFolder
        Debris:AddItem(model, 1)
    end
    local ControlsModule
    pcall(function()
        ControlsModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)):GetControls()
    end)
    local function GetMoveVector()
        if ControlsModule then
            local ok, v = pcall(function() return ControlsModule:GetMoveVector() end)
            if ok and typeof(v) == "Vector3" then return v end
        end
        local md = Humanoid and Humanoid.MoveDirection or Vector3.zero
        local cf = Workspace.CurrentCamera.CFrame
        return Vector3.new(md:Dot(cf.RightVector), 0, -md:Dot(cf.LookVector))
    end
    local function StopFlying()
        Flying = false
        if FlightConn then FlightConn:Disconnect(); FlightConn = nil end
        for _, v in ipairs({ FlightSpin, FlightPower, FlightHold }) do
            if v and v.Parent then pcall(function() v:Destroy() end) end
        end
        FlightSpin, FlightPower, FlightHold = nil, nil, nil
        -- nuke any leftover movers that can freeze movement
        if Root then
            for _, ch in ipairs(Root:GetChildren()) do
                local n = ch.Name
                if n == "FlightSpin" or n == "FlightPower" or n == "FlightHold"
                    or ch:IsA("BodyVelocity") or ch:IsA("BodyPosition") or ch:IsA("BodyGyro") then
                    if n:find("Flight") or n == "FlightSpin" or n == "FlightPower" or n == "FlightHold" then
                        pcall(function() ch:Destroy() end)
                    end
                end
            end
        end
        if CheckIfAlive() then
            pcall(function()
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end)
            Humanoid.PlatformStand = false
            Humanoid.AutoRotate = true
            Humanoid.Sit = false
            if not speedEnabled then
                Humanoid.WalkSpeed = BASE_SPEED
            elseif Humanoid.WalkSpeed < 1 then
                Humanoid.WalkSpeed = BASE_SPEED
            end
            pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            task.defer(function()
                if Humanoid and Humanoid.Parent then
                    Humanoid.PlatformStand = false
                    if Humanoid.WalkSpeed < 1 then Humanoid.WalkSpeed = BASE_SPEED end
                end
            end)
        end
        StopSit(); Tool.Grip = Grips.Normal; CleanUpCarpet(); Roll.Transparency = 0
    end
    local function StartFlying()
        Flying = true; Roll.Transparency = 1; CleanUpCarpet(); BuildCarpet(); PlaySit()
        Tool.Grip = Grips.Flying
        FlightSpin = Instance.new("BodyGyro")
        FlightSpin.P = 1e6; FlightSpin.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        FlightSpin.CFrame = Root.CFrame; FlightSpin.Parent = Root
        FlightPower = Instance.new("BodyVelocity")
        FlightPower.Velocity = Vector3.zero; FlightPower.P = 10000
        FlightPower.MaxForce = Vector3.zero; FlightPower.Parent = Root
        FlightHold = Instance.new("BodyPosition")
        FlightHold.P = 1e5; FlightHold.MaxForce = Vector3.zero
        FlightHold.Position = Root.Position; FlightHold.Parent = Root
        Humanoid.WalkSpeed = 0; Humanoid.PlatformStand = false; Humanoid.AutoRotate = false
        Root.AssemblyLinearVelocity = Vector3.zero
        FlightConn = RunService.Heartbeat:Connect(function()
            if not (Flying and ToolEquipped and CheckIfAlive()) then StopFlying(); return end
            Humanoid.Jump = false
            local look = Workspace.CurrentCamera.CFrame.LookVector
            local right = Workspace.CurrentCamera.CFrame.RightVector
            local mv = GetMoveVector()
            local push = (look * (-mv.Z) * CameraSpeed.Z) + (right * mv.X * CameraSpeed.X)
            FlightSpin.CFrame = CFrame.new(Vector3.zero, look)
            if push.Magnitude < 1 then
                FlightHold.MaxForce = Vector3.new(FlightHold.P, FlightHold.P, FlightHold.P)
                FlightPower.MaxForce = Vector3.zero
                FlightHold.Position = Root.Position
            else
                FlightHold.MaxForce = Vector3.zero
                FlightPower.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            end
            FlightPower.Velocity = push
        end)
        task.spawn(function()
            local lastPlace
            while Flying and ToolEquipped and CheckIfAlive() do
                local current = Handle.Position
                local vel = Root.AssemblyLinearVelocity
                local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
                if lastPlace and speed > 10 then
                    CreateRainbow(lastPlace, current); lastPlace = current
                elseif not lastPlace then
                    lastPlace = current
                end
                task.wait(Rate)
            end
        end)
    end
    Tool.Equipped:Connect(function()
        Character = Tool.Parent
        Humanoid = Character:FindFirstChildOfClass("Humanoid")
        Root = Character:FindFirstChild("HumanoidRootPart")
        ToolEquipped = true; Tool.Grip = Grips.Normal
    end)
    Tool.Unequipped:Connect(function()
        ToolEquipped = false
        if Flying then StopFlying() end
        Roll.Transparency = 0
    end)
    Tool.Activated:Connect(function()
        if Cooldown or not CheckIfAlive() then return end
        Cooldown = true
        if Flying then StopFlying() else StartFlying() end
        task.delay(2, function() Cooldown = false end)
    end)
    return Tool
end

local function createHairDryer()
    local TOOL_NAME = "HairDryer"
    local MESH_ID = "rbxassetid://11712365"
    local TEXTURE_ID = "rbxassetid://11712384"
    local ICON_ID = "rbxassetid://11716958"
    local SOUND_ID = "rbxassetid://9114743032"
    local POP_SOUND_ID = "rbxassetid://9125402946"
    local PUSH_BACK, PUSH_UP = 90, 110
    local PUSH_SPEED_MULT, PUSH_SMOOTH_IN = 0.45, 8
    local Colors = { "White", "Light stone grey", "Light blue", "Pastel Blue" }
    local Gravity = 196.2

    local bag = getBackpack and getBackpack() or bp
    local char0 = player.Character
    local old = (bag and bag:FindFirstChild(TOOL_NAME))
        or (char0 and char0:FindFirstChild(TOOL_NAME))
    if old then old:Destroy() end

    local Tool = Instance.new("Tool")
    Tool.Name = TOOL_NAME
    Tool.RequiresHandle = true
    Tool.CanBeDropped = false
    Tool.TextureId = ICON_ID
    Tool.Grip = CFrame.new(0.5, 0, -0.8) * CFrame.Angles(0, math.rad(90), math.rad(90))

    -- MeshPart like original (fallback to Part+SpecialMesh)
    local Handle
    local okMesh = pcall(function()
        Handle = Instance.new("MeshPart")
        Handle.Name = "Handle"
        Handle.Size = Vector3.new(1, 1, 1)
        Handle.Transparency = 0
        Handle.CanCollide = false
        Handle.MeshId = MESH_ID
        Handle.TextureID = TEXTURE_ID
        Handle.Parent = Tool
    end)
    if not okMesh or not Handle then
        Handle = Instance.new("Part")
        Handle.Name = "Handle"
        Handle.Size = Vector3.new(1, 1, 1)
        Handle.CanCollide = false
        Handle.Massless = true
        local m = Instance.new("SpecialMesh")
        m.MeshType = Enum.MeshType.FileMesh
        m.MeshId = MESH_ID
        m.TextureId = TEXTURE_ID
        m.Parent = Handle
        Handle.Parent = Tool
    end

    local DryerSound = Instance.new("Sound")
    DryerSound.Name = "DryerSound"
    DryerSound.SoundId = SOUND_ID
    DryerSound.Looped = true
    DryerSound.Volume = 1
    DryerSound.Parent = Handle

    local BasePart = Instance.new("Part")
    BasePart.Shape = Enum.PartType.Block
    BasePart.Material = Enum.Material.Plastic
    BasePart.Size = Vector3.new(0.2, 0.2, 0.2)
    BasePart.CanCollide = true
    BasePart.Anchored = false
    local AirBubble = BasePart:Clone()
    AirBubble.Name = "Effect"
    AirBubble.Shape = Enum.PartType.Ball
    AirBubble.Size = Vector3.new(1.4, 1.4, 1.4)
    AirBubble.CanCollide = false
    AirBubble.Massless = true
    AirBubble.CanQuery = false
    AirBubble.CanTouch = true

    local MouseDown, ToolEquipped = false, false
    local Character = player.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    local pushBV, currentVel, targetVel = nil, Vector3.new(), Vector3.new()

    local function CheckIfAlive()
        return Character and Character.Parent and Humanoid and Humanoid.Parent and Humanoid.Health > 0
    end

    -- old-style BodyVelocity push, but lower force + hard cleanup so move is not locked
    local function EnsurePushBV(root)
        if pushBV and pushBV.Parent == root then return pushBV end
        if pushBV then pcall(function() pushBV:Destroy() end) end
        pushBV = Instance.new("BodyVelocity")
        pushBV.Name = "DryerPush"
        pushBV.MaxForce = Vector3.new(4e4, 4e4, 4e4) -- not 1e7 (was locking move)
        pushBV.Velocity = Vector3.new()
        pushBV.Parent = root
        return pushBV
    end

    local function ApplyPush(Direction)
        if not CheckIfAlive() then return end
        local root = Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local backDir = Vector3.new(-Direction.X, 0, -Direction.Z)
        if backDir.Magnitude < 0.01 then
            backDir = Vector3.new()
        else
            backDir = backDir.Unit
        end
        targetVel = Vector3.new(
            backDir.X * PUSH_BACK * PUSH_SPEED_MULT,
            PUSH_UP * PUSH_SPEED_MULT,
            backDir.Z * PUSH_BACK * PUSH_SPEED_MULT
        )
        EnsurePushBV(root)
    end

    local function StopPush()
        targetVel = Vector3.new()
        currentVel = Vector3.new()
        if pushBV then pcall(function() pushBV:Destroy() end) pushBV = nil end
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, c in ipairs(root:GetChildren()) do
                if c.Name == "DryerPush" then pcall(function() c:Destroy() end) end
            end
        end
        if Humanoid then
            pcall(function()
                Humanoid.PlatformStand = false
                Humanoid.AutoRotate = true
                if Humanoid.WalkSpeed < 1 then Humanoid.WalkSpeed = BASE_SPEED end
            end)
        end
    end

    RunService.Heartbeat:Connect(function(dt)
        if not MouseDown then
            if pushBV then StopPush() end
            return
        end
        if not CheckIfAlive() then StopPush() return end
        local root = Character:FindFirstChild("HumanoidRootPart")
        if not root or not pushBV or pushBV.Parent ~= root then return end
        currentVel = currentVel:Lerp(targetVel, math.clamp(dt * PUSH_SMOOTH_IN, 0, 1))
        pushBV.Velocity = currentVel
    end)

    local function setupBubblePop(bubble)
        local popped = false
        local conn
        conn = bubble.Touched:Connect(function(hit)
            if popped then return end
            if not hit:IsA("BasePart") then return end
            if hit.Name == "Effect" then return end
            if Character and hit:IsDescendantOf(Character) then return end
            popped = true
            if conn then conn:Disconnect() end
            pcall(function()
                local pop = Instance.new("Sound")
                pop.SoundId = POP_SOUND_ID
                pop.Volume = 0.5
                pop.Parent = bubble
                pop:Play()
            end)
            task.spawn(function()
                for _ = 1, 5 do
                    if bubble and bubble.Parent then
                        bubble.Size = bubble.Size * 0.7
                        bubble.Transparency = math.min(1, bubble.Transparency + 0.2)
                    end
                    task.wait(0.02)
                end
                if bubble and bubble.Parent then bubble:Destroy() end
            end)
        end)
    end

    local function Fire(Direction)
        if not CheckIfAlive() then return end
        local SpawnPos = Handle.Position + (Direction * 7.5)
        local Force = 80
        local Air = AirBubble:Clone()
        Air.Transparency = math.random() * 0.5
        Air.CFrame = CFrame.new(SpawnPos, SpawnPos + Direction)
        pcall(function() Air.AssemblyLinearVelocity = Direction * Force end)
        Air.BrickColor = BrickColor.new(Colors[math.random(1, #Colors)])
        local Mass = Air:GetMass() * Gravity
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(Mass, Mass, Mass)
        bv.Velocity = Direction * Force
        bv.Parent = Air
        local Creator = Instance.new("ObjectValue")
        Creator.Name = "Creator"
        Creator.Value = player
        Creator.Parent = Air
        setupBubblePop(Air)
        Debris:AddItem(Air, 2.4)
        Air.Parent = Workspace
        -- after a short flight, scatter sideways so bubbles fan out
        task.delay(0.28 + math.random() * 0.12, function()
            if not Air or not Air.Parent then return end
            local side = Vector3.new(math.random() - 0.5, math.random() * 0.4, math.random() - 0.5)
            if side.Magnitude > 0.01 then side = side.Unit end
            local spread = 35 + math.random() * 45
            local newV = Direction * (Force * 0.55) + side * spread
            if bv and bv.Parent then bv.Velocity = newV end
            pcall(function() Air.AssemblyLinearVelocity = newV end)
        end)
    end

    local function GetTargetPosition()
        local camera = Workspace.CurrentCamera
        if not camera then return nil end
        if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
            return camera.CFrame.Position + (camera.CFrame.LookVector * 100)
        end
        local mouse = player:GetMouse()
        if mouse and mouse.Hit then return mouse.Hit.Position end
        local ray = camera:ScreenPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
        local params = RaycastParams.new()
        if Character then params.FilterDescendantsInstances = { Character, Tool } end
        params.FilterType = Enum.RaycastFilterType.Exclude
        local result = Workspace:Raycast(ray.Origin, ray.Direction * 500, params)
        return result and result.Position or (ray.Origin + ray.Direction * 50)
    end

    local function StartFiring()
        if MouseDown or not ToolEquipped then return end
        MouseDown = true
        task.spawn(function()
            pcall(function() DryerSound:Play() end)
            local Rate = 1 / 60
            while MouseDown and ToolEquipped and CheckIfAlive() do
                local TargetPos = GetTargetPosition()
                if TargetPos then
                    task.spawn(function()
                        for _ = 1, 1 do
                            if ToolEquipped and MouseDown then
                                local Direction = (TargetPos - Handle.Position)
                                if Direction.Magnitude > 0.05 then
                                    Direction = Direction.Unit
                                    local Offset = Vector3.new(
                                        (math.random() - 0.5) * 0.3,
                                        (math.random() - 0.5) * 0.3,
                                        (math.random() - 0.5) * 0.3
                                    )
                                    Fire((Direction + Offset).Unit)
                                end
                                task.wait(0.1)
                            end
                        end
                    end)
                    local pushDir = (TargetPos - Handle.Position)
                    if pushDir.Magnitude > 0.05 then
                        ApplyPush(pushDir.Unit)
                    end
                end
                task.wait(Rate)
            end
            pcall(function() DryerSound:Stop() end)
        end)
    end

    local function StopFiring()
        MouseDown = false
        StopPush()
    end

    Tool.Equipped:Connect(function()
        Character = Tool.Parent
        Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        if not CheckIfAlive() then return end
        ToolEquipped = true
    end)

    Tool.Unequipped:Connect(function()
        MouseDown = false
        ToolEquipped = false
        pcall(function() DryerSound:Stop() end)
        StopPush()
    end)

    -- PC + mobile hold (only while this tool equipped)
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp or not ToolEquipped then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            StartFiring()
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not ToolEquipped then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            StopFiring()
        end
    end)
    pcall(function()
        ContextActionService:BindAction("CNP_HairDryer_" .. tostring(Tool), function(_, state)
            if not ToolEquipped then return Enum.ContextActionResult.Pass end
            if state == Enum.UserInputState.Begin then StartFiring()
            elseif state == Enum.UserInputState.End then StopFiring() end
            return Enum.ContextActionResult.Sink
        end, false, Enum.KeyCode.ButtonR2)
    end)

    return Tool
end

local function createWaterBow()
    local t = Instance.new("Tool")
    t.Name = "WaterBow"
    t.RequiresHandle = true
    t.CanBeDropped = false
    t.TextureId = "rbxassetid://235108271"
    local h = Instance.new("Part")
    h.Name = "Handle"
    h.Size = Vector3.new(1, 1, 1)
    h.CanCollide = false
    h.Massless = true
    local wm = Instance.new("SpecialMesh")
    wm.MeshType = Enum.MeshType.FileMesh
    wm.MeshId = "rbxassetid://235107551"
    wm.TextureId = "rbxassetid://235107780"
    wm.Scale = Vector3.new(1, 1, 1)
    wm.Parent = h
    h.Parent = t
    t.Grip = CFrame.new(0, -0.2, 0.5) * CFrame.Angles(0, math.rad(20), 0)
    return t
end

local WATER_RADIUS, WATER_HEIGHT = 12, 9
local JUMP_COOLDOWN, CLICK_COOLDOWN = 0.5, 1
local lastJumpTime, launching, lastWaterClick = 0, false, 0
local currentWater, touchStartPos = nil, nil

local function SpawnWaterBlock()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if currentWater and currentWater.cleanup then currentWater.cleanup() end
    local center = Vector3.new(root.Position.X, root.Position.Y - 2, root.Position.Z)
    Workspace.Terrain:FillBall(center, WATER_RADIUS, Enum.Material.Water)
    currentWater = {
        center = center,
        radius = WATER_RADIUS,
        topY = center.Y + WATER_HEIGHT / 2,
        bottomY = center.Y - WATER_HEIGHT / 2,
    }
    currentWater.cleanup = function()
        pcall(function() Workspace.Terrain:FillBall(center, WATER_RADIUS, Enum.Material.Air) end)
        currentWater = nil
    end
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    local char = player.Character
    if not char or not char:FindFirstChild("WaterBow") then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        touchStartPos = input.Position
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        if tick() - lastWaterClick > CLICK_COOLDOWN then
            lastWaterClick = tick()
            SpawnWaterBlock()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gp)
    if gp then return end
    local char = player.Character
    if not char or not char:FindFirstChild("WaterBow") then return end
    if input.UserInputType == Enum.UserInputType.Touch and touchStartPos then
        local d = (Vector2.new(input.Position.X, input.Position.Y) - Vector2.new(touchStartPos.X, touchStartPos.Y)).Magnitude
        if d < 15 and tick() - lastWaterClick > CLICK_COOLDOWN then
            lastWaterClick = tick()
            SpawnWaterBlock()
        end
        touchStartPos = nil
    end
end)

local function launchOut()
    if launching or tick() - lastJumpTime < JUMP_COOLDOWN or not currentWater then return end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    local p, w = root.Position, currentWater
    local dx, dz = p.X - w.center.X, p.Z - w.center.Z
    local dist = math.sqrt(dx * dx + dz * dz)
    if not (dist <= w.radius and p.Y < w.topY and p.Y > w.bottomY - 20) then return end
    local depthY = math.clamp(p.Y, w.bottomY, w.topY)
    local depthRatio = math.clamp((w.topY - depthY) / math.max(w.topY - w.bottomY, 0.01), 0, 1)
    -- higher launch: base 130 surface, deeper up to ~210
    local power = 130 + (90 * depthRatio)
    power = math.clamp(power, 130, 210)
    launching = true
    lastJumpTime = tick()
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(0, math.huge, 0) -- only vertical - less fling
    bv.Velocity = Vector3.new(0, power, 0)
    bv.Parent = root
    task.delay(0.15, function() if bv then bv:Destroy() end end)
    task.delay(JUMP_COOLDOWN, function() launching = false end)
end

pcall(function()
    ContextActionService:BindActionAtPriority("WaterLaunch", function(_, state)
        if state == Enum.UserInputState.Begin then launchOut() end
        return Enum.ContextActionResult.Pass
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
end)

task.spawn(function()
    for _ = 1, 20 do
        local tg = pg:FindFirstChild("TouchGui")
        local jb = tg and tg:FindFirstChild("JumpButton", true)
        if jb and not jb:GetAttribute("CNP_WaterHook") then
            jb:SetAttribute("CNP_WaterHook", true)
            jb.MouseButton1Down:Connect(launchOut)
        end
        task.wait(0.5)
    end
end)

local COIL_DEFAULT_SPEED = BASE_SPEED
local DUAL_GRAVITY_LOCKED_OFFSET = CFrame.new(-0.3, -1.45, 0.28) -- Y up a bit, Z forward a bit
local coilLoopConn = nil
local coilGravityMult = 1
-- coilActiveSpeed / coilSpeedBoost are outer-scope (STATE)
coilActiveSpeed = COIL_DEFAULT_SPEED
coilSpeedBoost = false
local coilForce = nil
local coilAttachment = nil
local coilWeld = nil

local COIL_CONFIGS = {
    {
        Name = "SpeedCoil",
        TextureId = "rbxassetid://99170415",
        MeshId = "rbxassetid://16606212",
        SkinTextureId = "rbxassetid://99170547",
        SoundId = "rbxassetid://99173388",
        Color = Color3.fromRGB(255, 60, 60),
        WalkSpeed = 34,
        GravityMultiplier = 1,
        Scale = 0.6,
    },
    {
        Name = "GravityCoil",
        TextureId = "rbxassetid://16619617",
        MeshId = "rbxassetid://16606212",
        SkinTextureId = "rbxassetid://16606141",
        SoundId = "rbxassetid://16619553",
        Color = Color3.fromRGB(80, 170, 255),
        WalkSpeed = COIL_DEFAULT_SPEED,
        GravityMultiplier = 0.25,
        Scale = 0.6,
    },
    {
        Name = "DualGravityCoil",
        TextureId = "rbxassetid://150063217",
        MeshId = "rbxassetid://150063131",
        SkinTextureId = "rbxassetid://150063177",
        SoundId = "rbxassetid://16619553",
        Color = Color3.fromRGB(120, 210, 255),
        WalkSpeed = COIL_DEFAULT_SPEED,
        GravityMultiplier = 0.15,
        Scale = 1.35,
        AtFootPositionLockPose = true,
    },
}

local function clearCoilWeld()
    if coilWeld then
        pcall(function() coilWeld:Destroy() end)
        coilWeld = nil
    end
end

local function clearCoilGravityForce()
    if coilForce then
        pcall(function() coilForce:Destroy() end)
        coilForce = nil
    end
    if coilAttachment then
        pcall(function() coilAttachment:Destroy() end)
        coilAttachment = nil
    end
end

local function placeCoilAtFootLockedPose(char, hum, root, handle)
    clearCoilWeld()
    if not char or not hum or not root or not handle then return end
    local rightHand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    if rightHand then
        local grip = rightHand:FindFirstChild("RightGrip")
        if grip then pcall(function() grip:Destroy() end) end
    end
    handle.Anchored = false
    handle.CanCollide = false
    handle.Massless = true
    handle.CFrame = root.CFrame * DUAL_GRAVITY_LOCKED_OFFSET
    local weld = Instance.new("Weld")
    weld.Name = "DualGravityLockedFootWeld"
    weld.Part0 = root
    weld.Part1 = handle
    weld.C0 = DUAL_GRAVITY_LOCKED_OFFSET
    weld.C1 = CFrame.new()
    weld.Parent = handle
    coilWeld = weld
end

local function ensureCoilGravityForce(root)
    if not root then return end
    if not coilAttachment or not coilAttachment.Parent then
        coilAttachment = Instance.new("Attachment")
        coilAttachment.Name = "CoilGravityAttachment"
        coilAttachment.Parent = root
    end
    if not coilForce or not coilForce.Parent then
        coilForce = Instance.new("VectorForce")
        coilForce.Name = "CoilGravityForce"
        coilForce.Attachment0 = coilAttachment
        coilForce.RelativeTo = Enum.ActuatorRelativeTo.World
        coilForce.ApplyAtCenterOfMass = true
        coilForce.Parent = root
    end
    coilForce.Attachment0 = coilAttachment
end

local function stopCoilEffect()
    if coilLoopConn then
        coilLoopConn:Disconnect()
        coilLoopConn = nil
    end
    coilGravityMult = 1
    coilActiveSpeed = COIL_DEFAULT_SPEED
    coilSpeedBoost = false
    clearCoilGravityForce()
    clearCoilWeld()
    local c = player.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum and not speedEnabled and hum.WalkSpeed ~= BASE_SPEED then
        pcall(function() hum.WalkSpeed = BASE_SPEED end)
    end
end

local function startCoilEffect(cfg, tool)
    stopCoilEffect()
    coilActiveSpeed = cfg.WalkSpeed or COIL_DEFAULT_SPEED
    coilGravityMult = cfg.GravityMultiplier or 1
    -- SpeedCoil must work even when CNP speed is off (speed system was clamping to 16)
    coilSpeedBoost = (coilActiveSpeed > COIL_DEFAULT_SPEED + 0.5)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local handle = tool and tool:FindFirstChild("Handle")
    if hum and coilSpeedBoost then
        pcall(function() hum.WalkSpeed = coilActiveSpeed end)
    end
    if cfg.AtFootPositionLockPose and char and hum and root and handle then
        task.defer(function()
            if tool.Parent == char then
                placeCoilAtFootLockedPose(char, hum, root, handle)
            end
        end)
    end
    coilLoopConn = RunService.Heartbeat:Connect(function()
        local c = player.Character
        local curHum = c and c:FindFirstChildOfClass("Humanoid")
        local curRoot = c and c:FindFirstChild("HumanoidRootPart")
        if not curHum or curHum.Health <= 0 or not curRoot then
            clearCoilGravityForce()
            return
        end
        -- always keep SpeedCoil walk speed (CNP air-speed only overrides while in air + speedOk)
        if coilSpeedBoost and coilActiveSpeed and coilActiveSpeed > BASE_SPEED + 0.5 then
            local st = curHum:GetState()
            local inAir = st == Enum.HumanoidStateType.Jumping
                or st == Enum.HumanoidStateType.Freefall
                or st == Enum.HumanoidStateType.FallingDown
            -- on ground, or CNP speed off: force coil speed
            if (not speedEnabled) or (not inAir) then
                if math.abs(curHum.WalkSpeed - coilActiveSpeed) > 0.25 then
                    curHum.WalkSpeed = coilActiveSpeed
                end
            end
        end
        if cfg.AtFootPositionLockPose and handle and (not coilWeld or not coilWeld.Parent) and tool.Parent == c then
            placeCoilAtFootLockedPose(c, curHum, curRoot, handle)
        end
        if coilGravityMult < 1 then
            ensureCoilGravityForce(curRoot)
            local mass = curRoot.AssemblyMass
            local liftY = mass * Workspace.Gravity * (1 - coilGravityMult)
            coilForce.Force = Vector3.new(0, liftY, 0)
        else
            clearCoilGravityForce()
        end
    end)
end

local function createCoilTool(cfg)
    local bag = getBackpack and getBackpack() or bp
    local char0 = player.Character
    local old = (bag and bag:FindFirstChild(cfg.Name))
        or (char0 and char0:FindFirstChild(cfg.Name))
    if old then old:Destroy() end

    local scale = cfg.Scale or 1
    local tool = Instance.new("Tool")
    tool.Name = cfg.Name
    tool.TextureId = cfg.TextureId
    tool.RequiresHandle = true
    tool.CanBeDropped = false

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(1.5 * scale, 1.5 * scale, 1.5 * scale)
    handle.Color = cfg.Color
    handle.Material = Enum.Material.SmoothPlastic
    handle.CanCollide = false
    handle.Massless = true
    handle.Parent = tool

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = cfg.MeshId
    mesh.TextureId = cfg.SkinTextureId
    mesh.Scale = Vector3.new(scale, scale, scale)
    mesh.Parent = handle

    local sound = Instance.new("Sound")
    sound.Name = "EquipSound"
    sound.SoundId = cfg.SoundId
    sound.Volume = 1
    sound.Parent = handle

    tool.Equipped:Connect(function()
        pcall(function() sound:Play() end)
        startCoilEffect(cfg, tool)
    end)
    tool.Unequipped:Connect(function()
        stopCoilEffect()
    end)
    tool.Destroying:Connect(function()
        stopCoilEffect()
    end)

    return tool
end

local function createSpeedCoil()
    return createCoilTool(COIL_CONFIGS[1])
end

-- Watch tools so Gears Mmv Speed Coil also sets coilSpeedBoost (external panel)
do
    local function onTool(tool)
        if not tool or not tool:IsA("Tool") then return end
        if tool:GetAttribute("CNP_SpeedCoilHook") then return end
        local n = string.lower(tool.Name or "")
        local ct = nil
        pcall(function() ct = tool:GetAttribute("CoilType") end)
        local isSpeed = (ct == "Speed") or n == "speedcoil" or n == "speed coil"
            or (n == "zoewar coil" and ct == "Speed")
        if not isSpeed then return end
        tool:SetAttribute("CNP_SpeedCoilHook", true)
        tool.Equipped:Connect(function()
            coilActiveSpeed = 32
            if n == "speedcoil" or n == "speed coil" then coilActiveSpeed = 34 end
            coilSpeedBoost = true
            local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum.WalkSpeed = coilActiveSpeed end) end
        end)
        tool.Unequipped:Connect(function()
            -- only clear if no other speed coil still out
            local char = player.Character
            local still = false
            if char then
                for _, t in ipairs(char:GetChildren()) do
                    if t:IsA("Tool") and t ~= tool then
                        local nn = string.lower(t.Name or "")
                        local ctt = nil
                        pcall(function() ctt = t:GetAttribute("CoilType") end)
                        if ctt == "Speed" or nn == "speedcoil" or nn == "speed coil" then
                            still = true
                            break
                        end
                    end
                end
            end
            if not still then
                coilSpeedBoost = false
                coilActiveSpeed = COIL_DEFAULT_SPEED
                if not speedEnabled then
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum then pcall(function() hum.WalkSpeed = BASE_SPEED end) end
                end
            end
        end)
    end
    local function scanBag(bag)
        if not bag then return end
        for _, t in ipairs(bag:GetChildren()) do
            if t:IsA("Tool") then onTool(t) end
        end
        bag.ChildAdded:Connect(function(ch)
            if ch:IsA("Tool") then onTool(ch) end
        end)
    end
    task.spawn(function()
        local bag = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 10)
        scanBag(bag)
        player.CharacterAdded:Connect(function(char)
            task.wait(0.3)
            scanBag(player:FindFirstChildOfClass("Backpack"))
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") then onTool(t) end
            end
            char.ChildAdded:Connect(function(ch)
                if ch:IsA("Tool") then onTool(ch) end
            end)
        end)
        if player.Character then
            for _, t in ipairs(player.Character:GetChildren()) do
                if t:IsA("Tool") then onTool(t) end
            end
            player.Character.ChildAdded:Connect(function(ch)
                if ch:IsA("Tool") then onTool(ch) end
            end)
        end
    end)
end

local function createGravityCoil()
    return createCoilTool(COIL_CONFIGS[2])
end
local function createDualGravityCoil()
    return createCoilTool(COIL_CONFIGS[3])
end

local function createBombSphere()
    local LIFT_SPEED = 55
    local bag = getBackpack and getBackpack() or bp
    local char0 = player.Character
    local old = (bag and bag:FindFirstChild("bomb"))
        or (char0 and char0:FindFirstChild("bomb"))
    if old then old:Destroy() end

    local tool = Instance.new("Tool")
    tool.Name = "bomb"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    tool.Grip = CFrame.new(0, -0.2, 0.2)

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Shape = Enum.PartType.Ball
    handle.Size = Vector3.new(1.5, 1.5, 1.5)
    handle.Color = Color3.fromRGB(15, 15, 15)
    handle.Material = Enum.Material.SmoothPlastic
    handle.CanCollide = false
    handle.Massless = true
    handle.Parent = tool

    local liftConnection = nil
    local bodyVelocity = nil

    local function stopLift()
        if liftConnection then
            liftConnection:Disconnect()
            liftConnection = nil
        end
        if bodyVelocity then
            pcall(function() bodyVelocity:Destroy() end)
            bodyVelocity = nil
        end
        -- clear leftover on HRP
        local c = player.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bv = hrp:FindFirstChild("SphereLiftVelocity")
            if bv then pcall(function() bv:Destroy() end) end
        end
    end

    tool.Equipped:Connect(function()
        stopLift()
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid or humanoid.Health <= 0 then return end

        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Name = "SphereLiftVelocity"
        bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
        bodyVelocity.Velocity = Vector3.new(0, LIFT_SPEED, 0)
        bodyVelocity.Parent = hrp

        liftConnection = RunService.Heartbeat:Connect(function()
            if not tool.Parent or tool.Parent ~= char then
                stopLift()
                return
            end
            if humanoid.Health <= 0 then
                stopLift()
                return
            end
            if bodyVelocity and bodyVelocity.Parent then
                bodyVelocity.Velocity = Vector3.new(0, LIFT_SPEED, 0)
            end
        end)
    end)

    tool.Unequipped:Connect(stopLift)
    tool.Destroying:Connect(stopLift)

    return tool
end

local function handleGetTool(name, createFn)
    -- always refresh backpack (respawn replaces the old one)
    local bag = getBackpack()
    if not bag then
        warn("[gear] no backpack")
        return
    end
    bp = bag -- keep global ref fresh

    local t = bag:FindFirstChild(name)
    if not t then
        local c = player.Character
        if c then t = c:FindFirstChild(name) end
    end
    if t then
        if t.Parent ~= bag then
            local ok, err = pcall(function() t.Parent = bag end)
            if not ok then warn("[gear] move failed: ", err) end
        end
        print("[gear] already have " .. name)
        return
    end

    local ok, result = pcall(createFn)
    if not ok then
        warn("[gear] create failed (" .. name .. "): ", result)
        return
    end
    t = result
    if not t then
        warn("[gear] create returned nil: " .. name)
        return
    end
    local ok2, err2 = pcall(function() t.Parent = bag end)
    if not ok2 then
        warn("[gear] parent failed: ", err2)
        return
    end
    print("[gear] got " .. name)
end

local addedGearOff = {} -- gears from Gears Mmv file: name -> { off = fn, tools = {tool=true} }

local function destroyAllCoils()
    for k, e in pairs(addedGearOff) do
        addedGearOff[k] = nil
        if e.off then pcall(e.off) end
        for t in pairs(e.tools) do
            if t and t.Parent then pcall(function() t:Destroy() end) end
        end
    end
    local c = player.Character
    local hm = c and c:FindFirstChildOfClass("Humanoid")
    if hm then pcall(function() hm:UnequipTools() end) end
    do
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if root then
            for _, ch in ipairs(root:GetChildren()) do
                if ch.Name == "DryerPush" then ch:Destroy() end
            end
        end
    end
    pcall(function() stopCoilEffect() end)
    for _, n in ipairs({ "Rainbow Carpet", "Blood Carpet", "Cinnamoroll Carpet", "Flying Carpet", "HairDryer", "WaterBow", "bomb", "SpeedCoil", "GravityCoil", "DualGravityCoil" }) do
        local a = c and c:FindFirstChild(n)
        if a then a:Destroy() end
        local btool = bp:FindFirstChild(n)
        if btool then btool:Destroy() end
    end
    if hm and not speedEnabled then
        pcall(function() hm.WalkSpeed = BASE_SPEED end)
    end
    if currentWater and currentWater.cleanup then currentWater.cleanup() end
end
local keyGui = Instance.new("ScreenGui")
keyGui.Name = "CNP_KeyGate"
keyGui.ResetOnSpawn = false
keyGui.DisplayOrder = 2147483646
keyGui.IgnoreGuiInset = true
keyGui.Enabled = false -- key system removed
pcall(function() keyGui.Parent = game:GetService("CoreGui") end)
if not keyGui.Parent then keyGui.Parent = pg end

local dim = Instance.new("Frame", keyGui)
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
dim.BackgroundTransparency = 0.45
dim.BorderSizePixel = 0
dim.Active = true

local card = Instance.new("Frame", keyGui)
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(isMobile and 300 or 340, 210)
card.BackgroundColor3 = UI.bg
card.BorderSizePixel = 0
card.Active = true
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)
do
    local st = Instance.new("UIStroke", card)
    st.Color = Color3.fromRGB(255, 160, 195)
    st.Thickness = 1.5
    st.Transparency = 0.2
end

local keyTitle = Instance.new("TextLabel", card)
keyTitle.BackgroundTransparency = 1
keyTitle.Position = UDim2.fromOffset(0, 16)
keyTitle.Size = UDim2.new(1, 0, 0, 26)
keyTitle.Font = UI.titleFont
keyTitle.TextSize = 20
keyTitle.TextColor3 = UI.accent
keyTitle.Text = "ꕤ sabrine painel ꕤ"
keyTitle.ZIndex = 2

local keySub = Instance.new("TextLabel", card)
keySub.BackgroundTransparency = 1
keySub.Position = UDim2.fromOffset(18, 44)
keySub.Size = UDim2.new(1, -36, 0, 18)
keySub.Font = UI.font
keySub.TextSize = 12
keySub.TextColor3 = Color3.fromRGB(170, 130, 150)
keySub.TextXAlignment = Enum.TextXAlignment.Left
keySub.Text = "enter key to use CNP panel"
keySub.ZIndex = 2

local boxHold = Instance.new("Frame", card)
boxHold.Position = UDim2.fromOffset(18, 78)
boxHold.Size = UDim2.new(1, -36, 0, 40)
boxHold.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
boxHold.BackgroundTransparency = 0.15
boxHold.BorderSizePixel = 0
boxHold.ZIndex = 2
Instance.new("UICorner", boxHold).CornerRadius = UDim.new(0, 10)

local keyBox = Instance.new("TextBox", boxHold)
keyBox.BackgroundTransparency = 1
keyBox.Size = UDim2.new(1, -16, 1, 0)
keyBox.Position = UDim2.fromOffset(8, 0)
keyBox.Font = UI.font
keyBox.TextSize = 13
keyBox.TextColor3 = Color3.fromRGB(90, 50, 70)
keyBox.PlaceholderColor3 = Color3.fromRGB(190, 160, 175)
keyBox.PlaceholderText = "Enter you key ( Buy with Robux or MM2 Godlys )"
keyBox.Text = ""
keyBox.ClearTextOnFocus = false
keyBox.TextXAlignment = Enum.TextXAlignment.Left
keyBox.ZIndex = 3

local unlockBtn = Instance.new("TextButton", card)
unlockBtn.Position = UDim2.fromOffset(18, 136)
unlockBtn.Size = UDim2.new(1, -36, 0, 40)
unlockBtn.BackgroundColor3 = UI.accent
unlockBtn.BorderSizePixel = 0
unlockBtn.Font = UI.titleFont
unlockBtn.TextSize = 16
unlockBtn.TextColor3 = Color3.new(1, 1, 1)
unlockBtn.Text = "unlock"
unlockBtn.AutoButtonColor = false
unlockBtn.ZIndex = 2
Instance.new("UICorner", unlockBtn).CornerRadius = UDim.new(0, 10)

local closeKey = Instance.new("TextButton", card)
closeKey.Position = UDim2.new(1, -32, 0, 8)
closeKey.Size = UDim2.fromOffset(24, 24)
closeKey.BackgroundTransparency = 1
closeKey.Font = UI.font
closeKey.TextSize = 18
closeKey.TextColor3 = Color3.fromRGB(200, 150, 170)
closeKey.Text = "x"
closeKey.ZIndex = 3

local function closeKeyPanel()
    -- key system removed
end

local function openKeyPanel()
    -- key system removed
end

-- không đóng khi bấm ra ngoài / nút x - chỉ đóng khi nhập đúng hoặc sai key
closeKey.Visible = false
dim.Active = true
local gearGui = Instance.new("ScreenGui")
gearGui.Name = "CNP_GearPanel"
gearGui.ResetOnSpawn = false
gearGui.DisplayOrder = 2147483645
gearGui.Enabled = false
gearGui.IgnoreGuiInset = true
gearGui.DisplayOrder = 2147483645
pcall(function() gearGui.Parent = game:GetService("CoreGui") end)
if not gearGui.Parent then gearGui.Parent = pg end

local gearFrame = Instance.new("Frame", gearGui)
do
    local gw = fitW(isMobile and 270 or 300)
    local gh = fitH(isMobile and 380 or 420)
    gearFrame.Size = UDim2.fromOffset(gw, gh)
    gearFrame.Position = UDim2.new(0.5, -gw / 2, 0.5, -gh / 2)
end
gearFrame.BackgroundColor3 = UI.bg
gearFrame.BorderSizePixel = 0
gearFrame.Active = true
gearFrame.ClipsDescendants = true
pcall(function() gearFrame.Modal = false end)
pcall(function() UI.stylePanel(gearFrame) end)
Instance.new("UICorner", gearFrame).CornerRadius = UDim.new(0, 14)
do
    local st = Instance.new("UIStroke", gearFrame)
    st.Color = Color3.fromRGB(255, 255, 255)
    st.Thickness = 2
    st.Transparency = 0.05
    local sg = Instance.new("UIGradient", st)
    sg.Rotation = 45
    sg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 50, 60)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 170, 95)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 50, 60)),
    })
end

local gearTop = Instance.new("TextLabel", gearFrame)
gearTop.Size = UDim2.new(1, -40, 0, 36)
gearTop.BackgroundTransparency = 1
gearTop.Active = true
gearTop.Text = "Gear"
gearTop.TextColor3 = Color3.fromRGB(255, 110, 120)
gearTop.Font = UI.titleFont
gearTop.TextSize = 20
gearTop.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UIPadding", gearTop).PaddingLeft = UDim.new(0, 14)
makeDraggable(gearFrame, gearTop)

local gearClose = Instance.new("TextButton", gearFrame)
gearClose.Size = UDim2.fromOffset(26, 26)
gearClose.Position = UDim2.new(1, -30, 0, 5)
gearClose.BackgroundTransparency = 1
gearClose.Text = "x"
gearClose.TextColor3 = UI.dim
gearClose.Font = UI.font
gearClose.TextSize = 18
gearClose.BorderSizePixel = 0
local function closeGearPanel()
    gearGui.Enabled = false
    -- never force MouseBehavior here (keeps PC camera free / shiftlock intact)
end
gearClose.Activated:Connect(closeGearPanel)

do
    local ln = Instance.new("Frame", gearFrame)
    ln.Size = UDim2.new(1, -24, 0, 1)
    ln.Position = UDim2.new(0, 12, 0, 36)
    ln.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ln.BackgroundTransparency = 0.15
    ln.BorderSizePixel = 0
    local lg = Instance.new("UIGradient", ln)
    lg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 50, 60)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 170, 95)),
    })
end

local gearScroll = Instance.new("ScrollingFrame", gearFrame)
gearScroll.Size = UDim2.new(1, -14, 1, -46)
gearScroll.Position = UDim2.new(0, 7, 0, 41)
gearScroll.BackgroundTransparency = 1
gearScroll.BorderSizePixel = 0
gearScroll.ScrollBarThickness = 3
gearScroll.ScrollBarImageColor3 = UI.line
gearScroll.CanvasSize = UDim2.new()
gearScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
gearScroll.ScrollingDirection = Enum.ScrollingDirection.Y
do
    local lay = Instance.new("UIListLayout", gearScroll)
    lay.Padding = UDim.new(0, 5)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
end

-- original gears
UI.action(gearScroll, 1, "rainbow carpet", function()
    handleGetTool("Rainbow Carpet", createRainbowCarpet)
end)
UI.action(gearScroll, 2, "blood carpet", function()
    handleGetTool("Blood Carpet", createBloodCarpet)
end)
UI.action(gearScroll, 3, "cinnamoroll carpet", function()
    handleGetTool("Cinnamoroll Carpet", createCinnaCarpet)
end)
UI.action(gearScroll, 4, "hair dryer", function()
    handleGetTool("HairDryer", createHairDryer)
end)

-- gears from Gears Mmv file
local function installAddedGears(gearScroll, startOrder)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local player = Players.LocalPlayer
    local states = { ["GRAVITY COIL"] = true, ["SPEED COIL"] = true }
    local COIL_MESH_ID = "rbxassetid://16606212"

    local function findCoil(coilType)
        local bag = player:FindFirstChild("Backpack")
        if bag then
            for _, item in ipairs(bag:GetChildren()) do
                if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then return item end
            end
        end
        if player.Character then
            for _, item in ipairs(player.Character:GetChildren()) do
                if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then return item end
            end
        end
        return nil
    end

    local function destroyCoilsOfType(coilType)
        local bag = player:FindFirstChild("Backpack")
        if bag then
            for _, item in ipairs(bag:GetChildren()) do
                if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then item:Destroy() end
            end
        end
        if player.Character then
            for _, item in ipairs(player.Character:GetChildren()) do
                if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then item:Destroy() end
            end
        end
    end

    local function listTools()
        local set = {}
        local bag = player:FindFirstChildOfClass("Backpack")
        if bag then
            for _, t in ipairs(bag:GetChildren()) do
                if t:IsA("Tool") then set[t] = true end
            end
        end
        local ch = player.Character
        if ch then
            for _, t in ipairs(ch:GetChildren()) do
                if t:IsA("Tool") then set[t] = true end
            end
        end
        return set
    end

    local order = startOrder
    -- onFn tra ve function (de tat) hoac false neu loi
    local function CreateButton(name, onFn)
        order = order + 1
        UI.action(gearScroll, order, string.lower(name), function()
            -- bam lai = gỡ bản cũ rồi lấy lại (không bị trùng / kẹt)
            local prev = addedGearOff[name]
            if prev then
                addedGearOff[name] = nil
                if prev.off then pcall(prev.off) end
                for t in pairs(prev.tools) do
                    if t and t.Parent then pcall(function() t:Destroy() end) end
                end
            end
            local snap = listTools()
            local ok, res = pcall(onFn)
            if not ok then
                warn("[gear] " .. name .. " loi: " .. tostring(res))
                return
            end
            if res == false then return end
            local mine = { off = (type(res) == "function") and res or nil, tools = {} }
            addedGearOff[name] = mine
            local function collect()
                for t in pairs(listTools()) do
                    if not snap[t] then
                        mine.tools[t] = true
                        -- speed / flick system must ignore this gear
                        SPEEDCFG.gear[string.lower(t.Name)] = true
                    end
                end
            end
            collect()
            task.delay(2, function()
                if addedGearOff[name] == mine then collect() end
            end)
        end)
    end

    CreateButton("Gravity Coil", function()
        local GRAVITY_REDUCTION = 0.62
        local GRAVITY_MESH_TEXTURE = "rbxassetid://16606141"
        local GRAVITY_COIL_ICON = "rbxassetid://16619617"
        local GRAVITY_COIL_SOUND = "rbxassetid://16619553"

        local gravityCoilCharacterConnection
        local gravityCoilTool
        local gravityCoilHeartbeat
        local gravityCoilForce
        local gravityCoilHumanoid
        local gravityCoilOldJumpPower
        local gravityCoilOldJumpHeight
        local gravityCoilUseJumpPower

        local function removeGravityCoilEffect()
            if gravityCoilHeartbeat then
                pcall(function() gravityCoilHeartbeat:Disconnect() end)
                gravityCoilHeartbeat = nil
            end
            if gravityCoilForce then
                pcall(function() gravityCoilForce:Destroy() end)
                gravityCoilForce = nil
            end
            if gravityCoilHumanoid and gravityCoilHumanoid.Parent then
                pcall(function()
                    if gravityCoilUseJumpPower then
                        gravityCoilHumanoid.JumpPower = gravityCoilOldJumpPower
                    else
                        gravityCoilHumanoid.JumpHeight = gravityCoilOldJumpHeight
                    end
                end)
            end
            gravityCoilHumanoid = nil
            gravityCoilOldJumpPower = nil
            gravityCoilOldJumpHeight = nil
            gravityCoilUseJumpPower = nil
        end

        local function createGravityCoil()
            local tool = Instance.new("Tool")
            tool.Name = "Zoewar Coil"
            tool.ToolTip = "Jump higher!"
            tool.CanBeDropped = false
            tool.RequiresHandle = true
            tool.TextureId = GRAVITY_COIL_ICON
            tool:SetAttribute("CoilType", "Gravity")

            local handle = Instance.new("Part")
            handle.Name = "Handle"
            handle.Size = Vector3.new(1, 1.2, 2)
            handle.CanCollide = false
            handle.Massless = true
            handle.Parent = tool

            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = COIL_MESH_ID
            mesh.TextureId = GRAVITY_MESH_TEXTURE
            mesh.Scale = Vector3.new(0.7, 0.7, 0.7)
            mesh.Parent = handle

            local sound = Instance.new("Sound")
            sound.Name = "CoilSound"
            sound.SoundId = GRAVITY_COIL_SOUND
            sound.Volume = 1
            sound.Parent = handle

            tool.Equipped:Connect(function()
                if not states["GRAVITY COIL"] then return end
                removeGravityCoilEffect()

                local character = player.Character
                if not character then return end
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local root = character:FindFirstChild("HumanoidRootPart")
                if not humanoid or not root then return end

                sound:Play()

                gravityCoilHumanoid = humanoid
                gravityCoilOldJumpPower = humanoid.JumpPower
                gravityCoilOldJumpHeight = humanoid.JumpHeight
                gravityCoilUseJumpPower = humanoid.UseJumpPower

                gravityCoilForce = Instance.new("BodyForce")
                gravityCoilForce.Name = "GravityCoilEffect"
                gravityCoilForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * GRAVITY_REDUCTION, 0)
                gravityCoilForce.Parent = root

                if gravityCoilUseJumpPower then
                    humanoid.JumpPower = 60
                else
                    humanoid.JumpHeight = 12
                end

                gravityCoilHeartbeat = RunService.Heartbeat:Connect(function()
                    if not states["GRAVITY COIL"]
                        or tool.Parent ~= character
                        or not character.Parent
                        or not humanoid.Parent
                        or not root.Parent then
                        removeGravityCoilEffect()
                        return
                    end

                    if gravityCoilForce and gravityCoilForce.Parent then
                        gravityCoilForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * GRAVITY_REDUCTION, 0)
                    end
                end)
            end)

            tool.Unequipped:Connect(removeGravityCoilEffect)
            return tool
        end

        local function ensureGravityCoil()
            local found = findCoil("Gravity")
            if found then
                gravityCoilTool = found
                return
            end
            local backpack = player:FindFirstChild("Backpack") or player:WaitForChild("Backpack", 10)
            if backpack and states["GRAVITY COIL"] then
                gravityCoilTool = createGravityCoil()
                gravityCoilTool.Parent = backpack
            end
        end

        local function gravityCoilOff()
            if gravityCoilCharacterConnection then
                pcall(function() gravityCoilCharacterConnection:Disconnect() end)
                gravityCoilCharacterConnection = nil
            end
            removeGravityCoilEffect()
            destroyCoilsOfType("Gravity")
            gravityCoilTool = nil
            print("❌ GRAVITY COIL OFF")
        end

        local function gravityCoilOn()
            gravityCoilOff()
            ensureGravityCoil()
            gravityCoilCharacterConnection = player.CharacterAdded:Connect(function()
                task.wait(0.6)
                if states["GRAVITY COIL"] then
                    ensureGravityCoil()
                end
            end)
            print("✅ GRAVITY COIL ON")
        end
    
        -- Chama a função para ativar
        gravityCoilOn()
        return gravityCoilOff
    end)

    -- SPEED COIL (Seu script exato)
    CreateButton("Speed Coil", function()
        local SPEED_COIL_SPEED = 32
        local SPEED_MESH_TEXTURE = "rbxassetid://99170547"
        local SPEED_COIL_ICON = "rbxassetid://99170415"
        local SPEED_COIL_SOUND = "rbxassetid://99173388"

        local speedCoilCharacterConnection
        local speedCoilTool
        local speedCoilOriginalWalkSpeed
        local speedCoilEffectHumanoid

        local function removeSpeedCoilEffect()
            if speedCoilEffectHumanoid and speedCoilEffectHumanoid.Parent and speedCoilOriginalWalkSpeed ~= nil then
                pcall(function()
                    speedCoilEffectHumanoid.WalkSpeed = speedCoilOriginalWalkSpeed
                end)
            end
            speedCoilEffectHumanoid = nil
            speedCoilOriginalWalkSpeed = nil
        end

        local function createSpeedCoil()
            local tool = Instance.new("Tool")
            tool.Name = "Zoewar Coil"
            tool.ToolTip = "Speed Up!"
            tool.CanBeDropped = false
            tool.RequiresHandle = true
            tool.TextureId = SPEED_COIL_ICON
            tool:SetAttribute("CoilType", "Speed")

            local handle = Instance.new("Part")
            handle.Name = "Handle"
            handle.Size = Vector3.new(1, 1.2, 2)
            handle.CanCollide = false
            handle.Massless = true
            handle.Parent = tool

            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = COIL_MESH_ID
            mesh.TextureId = SPEED_MESH_TEXTURE
            mesh.Scale = Vector3.new(0.7, 0.7, 0.7)
            mesh.Parent = handle

            local sound = Instance.new("Sound")
            sound.Name = "CoilSound"
            sound.SoundId = SPEED_COIL_SOUND
            sound.Volume = 1
            sound.Parent = handle

            tool.Equipped:Connect(function()
                if not states["SPEED COIL"] then return end
                removeSpeedCoilEffect()
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if not humanoid then return end
                speedCoilEffectHumanoid = humanoid
                speedCoilOriginalWalkSpeed = humanoid.WalkSpeed
                humanoid.WalkSpeed = SPEED_COIL_SPEED
                sound:Play()
            end)

            tool.Unequipped:Connect(removeSpeedCoilEffect)
            return tool
        end

        local function ensureSpeedCoil()
            local found = findCoil("Speed")
            if found then
                speedCoilTool = found
                return
            end
            local backpack = player:FindFirstChild("Backpack") or player:WaitForChild("Backpack", 10)
            if backpack and states["SPEED COIL"] then
                speedCoilTool = createSpeedCoil()
                speedCoilTool.Parent = backpack
            end
        end

        local function speedCoilOff()
            if speedCoilCharacterConnection then
                pcall(function() speedCoilCharacterConnection:Disconnect() end)
                speedCoilCharacterConnection = nil
            end
            removeSpeedCoilEffect()
            destroyCoilsOfType("Speed")
            speedCoilTool = nil
            print("❌ SPEED COIL OFF")
        end

        local function speedCoilOn()
            speedCoilOff()
            ensureSpeedCoil()
            speedCoilCharacterConnection = player.CharacterAdded:Connect(function()
                task.wait(0.6)
                if states["SPEED COIL"] then
                    ensureSpeedCoil()
                end
            end)
            print("✅ SPEED COIL ON")
        end
    
        -- Chama a função para ativar
        speedCoilOn()
        return speedCoilOff
    end)

    -- Golden Magic Carpet (Seu script exato)
    CreateButton("Golden Carpet", function()
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local UserInputService = game:GetService("UserInputService")
        local Debris = game:GetService("Debris")

        local player = Players.LocalPlayer
        local camera = workspace.CurrentCamera
        local backpack = player:WaitForChild("Backpack")

        local gearId = 402305186
        local animId = "rbxassetid://855828754"

        local success, objects = pcall(function()
            return game:GetObjects("rbxassetid://" .. gearId)
        end)

        if success and objects and #objects > 0 then
            local tool = objects[1]

            for _, v in ipairs(tool:GetDescendants()) do
                if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("ModuleScript") then
                    v:Destroy()
                end
            end

            tool.TextureId = "rbxassetid://1014109561"

            local function setupHandle(t)
                local handle = t:FindFirstChild("Handle")
                if handle then
                    handle.Transparency = 0
                    local mesh = handle:FindFirstChildOfClass("SpecialMesh")
                    if not mesh then
                        mesh = Instance.new("SpecialMesh")
                        mesh.Parent = handle
                    end
                    mesh.MeshType = Enum.MeshType.FileMesh
                    mesh.MeshId = "rbxassetid://223079737"
                    mesh.TextureId = "rbxassetid://1014108463"
                    mesh.Scale = Vector3.new(1.4, 1.4, 1.4)
                    mesh.VertexColor = Vector3.new(1, 1, 1)
                end
            end

            setupHandle(tool)

            tool.Parent = backpack

            local GRIP_DOC = CFrame.new(-1.47, 0.35, -1.65, 0, 0, -1, -1, 0, 0, 0, 1, 0)
            local GRIP_NGANG = CFrame.new(-1.5, 0.8, -1.65, -1, 0, 0, 0, 0, 1, 0, 1, 0)
            tool.Grip = GRIP_DOC

            local equipped = false
            local isFlying = false
            local FLY_SPEED = 70

            local bodyVel, bodyGyro
            local lastTrailPos = nil
            local currentAnimTrack = nil

            local GoldenColors = {
                Color3.fromRGB(255, 240, 100),
                Color3.fromRGB(255, 223, 0),
                Color3.fromRGB(255, 215, 0),
                Color3.fromRGB(238, 201, 0),
                Color3.fromRGB(255, 230, 50)
            }

            local function createRainbow(fromPos, toPos)
                local dist = (toPos - fromPos).Magnitude
                if dist < 1 then return end

                local mid = fromPos:Lerp(toPos, 0.5)
                local lookCF = CFrame.lookAt(mid, toPos)

                local model = Instance.new("Model")
                model.Name = "GoldenTrail"

                local partWidth = 0.65
                local height = 0.5

                for i, color in ipairs(GoldenColors) do
                    local p = Instance.new("Part")
                    p.Size = Vector3.new(partWidth, height, dist + 2)
                    p.Anchored = true
                    p.CanCollide = false
                    p.Material = Enum.Material.Neon
                    p.Color = color
                    p.Transparency = 0.02
                    p.CastShadow = false

                    local offsetX = (i - 3) * partWidth
                    p.CFrame = lookCF * CFrame.new(offsetX, -2.2, 0)

                    local light = Instance.new("PointLight")
                    light.Color = color
                    light.Brightness = 15.0
                    light.Range = 18
                    light.Parent = p

                    p.Parent = model
                end

                model.Parent = workspace
                Debris:AddItem(model, 1.5)
            end

            local function cleanupMovers()
                if bodyVel then bodyVel:Destroy() bodyVel = nil end
                if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
            end

            local function stopAnimation()
                if currentAnimTrack then
                    currentAnimTrack:Stop()
                    currentAnimTrack:Destroy()
                    currentAnimTrack = nil
                end
            end

            local function stopFlying()
                isFlying = false
                tool.Grip = GRIP_DOC
                lastTrailPos = nil
                cleanupMovers()
                stopAnimation()

                setupHandle(tool)

                local char = player.Character
                if char then
                    local humanoid = char:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid.PlatformStand = false
                        humanoid.AutoRotate = true
                    end
                end
            end

            local function startAnimation(humanoid)
                stopAnimation()
                local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 2)
                if animator then
                    local animObj = Instance.new("Animation")
                    animObj.AnimationId = animId
                    currentAnimTrack = animator:LoadAnimation(animObj)
                    currentAnimTrack.Priority = Enum.AnimationPriority.Action
                    currentAnimTrack:Play()
                end
            end

            local function startFlying()
                local char = player.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local humanoid = char:FindFirstChild("Humanoid")
                if not hrp or not humanoid then return end

                isFlying = true
                tool.Grip = GRIP_NGANG
                lastTrailPos = hrp.Position

                setupHandle(tool)

                humanoid.PlatformStand = true
                humanoid.AutoRotate = false

                cleanupMovers()
                startAnimation(humanoid)

                bodyVel = Instance.new("BodyVelocity")
                bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bodyVel.Velocity = Vector3.zero
                bodyVel.Parent = hrp

                bodyGyro = Instance.new("BodyGyro")
                bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                bodyGyro.P = 12000
                bodyGyro.CFrame = hrp.CFrame
                bodyGyro.Parent = hrp

                hrp.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
            end

            tool.Activated:Connect(function()
                if not equipped then return end
                if isFlying then
                    stopFlying()
                else
                    startFlying()
                end
            end)

            tool.Equipped:Connect(function()
                equipped = true
                tool.Grip = GRIP_DOC
                setupHandle(tool)
            end)

            tool.Unequipped:Connect(function()
                equipped = false
                stopFlying()
            end)

            local function onCharacterAdded(char)
                stopFlying()
                local humanoid = char:WaitForChild("Humanoid", 5)
                if humanoid then
                    humanoid.Died:Connect(stopFlying)
                end
            end

            if player.Character then
                onCharacterAdded(player.Character)
            end
            local carpetCharConn = player.CharacterAdded:Connect(onCharacterAdded)

            local trailCooldown = 0
            local carpetRenderConn = RunService.RenderStepped:Connect(function(dt)
                if not (equipped and isFlying and player.Character) then return end

                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = player.Character:FindFirstChild("Humanoid")
                if not hrp or not bodyVel or not bodyGyro then return end

                local camCF = camera.CFrame
                bodyGyro.CFrame = camCF

                local moveDir = Vector3.zero

                if humanoid.MoveDirection.Magnitude > 0.05 then
                    local localMove = camCF:VectorToObjectSpace(humanoid.MoveDirection)
                    moveDir = Vector3.new(localMove.X, 0, localMove.Z)
                end

                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    moveDir = moveDir + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    moveDir = moveDir + Vector3.new(0, -1, 0)
                end

                if humanoid.MoveDirection.Magnitude <= 0.05 then
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Vector3.new(0, 0, -1) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir + Vector3.new(0, 0, 1) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir + Vector3.new(-1, 0, 0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Vector3.new(1, 0, 0) end
                end

                if moveDir.Magnitude > 0 then
                    moveDir = moveDir.Unit
                    local flyVector = camCF.RightVector * moveDir.X
                        + Vector3.new(0, 1, 0) * moveDir.Y
                        + camCF.LookVector * -moveDir.Z
                    bodyVel.Velocity = flyVector * FLY_SPEED
                else
                    bodyVel.Velocity = Vector3.zero
                end

                trailCooldown = trailCooldown - dt
                if trailCooldown <= 0 then
                    trailCooldown = 0.05

                    local currentPos = hrp.Position
                    if lastTrailPos then
                        local dist = (currentPos - lastTrailPos).Magnitude
                        if dist > 1.5 then
                            createRainbow(lastTrailPos, currentPos)
                            lastTrailPos = currentPos
                        end
                    else
                        lastTrailPos = currentPos
                    end
                end
            end)

            print("✅ Tapete Perfeito: Brilho Estourado e Tamanho Fixo!")
            return function()
                pcall(stopFlying)
                pcall(function() carpetRenderConn:Disconnect() end)
                pcall(function() carpetCharConn:Disconnect() end)
                pcall(function() tool:Destroy() end)
            end
        else
            warn("Erro ao carregar o Tapete!")
            return false
        end
    end)
    CreateButton("Dual Gravity Coil", function()
        loadstring(game:HttpGet("https://pastefy.app/SQkmjy25/raw"))()
    end)
    CreateButton("Nonmagic Carpet", function()
        loadstring(game:HttpGet("https://pastefy.app/U1zk3Dqt/raw"))()
    end)
    CreateButton("Dark Pegasus", function()
        loadstring(game:HttpGet("https://pastefy.app/MVITXPKt/raw"))()
    end)
    CreateButton("JetPack", function()
        loadstring(game:HttpGet("https://pastefy.app/3I4B1Imu/raw"))()
    end)
    CreateButton("Crossbow of the Sea", function()
        local toolId = 236438668
        local Players = game:GetService("Players")
        local Debris = game:GetService("Debris")
        local UserInputService = game:GetService("UserInputService")
        local RunService = game:GetService("RunService")

        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local humanoid = character:WaitForChild("Humanoid")
        local mouse = player:GetMouse()

        local SHOT_SOUND_ID = "rbxassetid://99204505"
        local HIT_SOUND_ID  = "rbxassetid://58274204"

        local function createWaterExplosion(point)
            local scale = 8 + (4 * math.random(1, 3))
            local terrain = workspace.Terrain

            terrain:FillBall(point, scale, Enum.Material.Water)

            task.delay(7, function()
                terrain:FillBall(point, scale, Enum.Material.Air)
            end)
        end

        local function createArrow()
            local arrow = Instance.new("Part")
            arrow.Name = "SeaArrow"
            arrow.Size = Vector3.new(0.2, 0.2, 2.5)
            arrow.Transparency = 0.25
            arrow.Reflectance = 0.5
            arrow.CanCollide = false
            arrow.Anchored = false
            arrow.Material = Enum.Material.SmoothPlastic
            arrow.BrickColor = BrickColor.new("Cyan")

            local mesh = Instance.new("SpecialMesh")
            mesh.MeshId = "rbxassetid://235107348"
            mesh.TextureId = "rbxassetid://235107780"
            mesh.Scale = Vector3.new(1, 1, 1)
            mesh.Parent = arrow

            local hitSound = Instance.new("Sound")
            hitSound.Name = "Hit"
            hitSound.SoundId = HIT_SOUND_ID
            hitSound.Volume = 1
            hitSound.Parent = arrow

            return arrow
        end

        local success, objects = pcall(function()
            return game:GetObjects("rbxassetid://" .. toolId)
        end)

        if not (success and objects and objects[1] and objects[1]:IsA("Tool")) then
            warn("Không tải được Crossbow of the Sea. Executor không hỗ trợ GetObjects.")
            return false
        end

        local tool = objects[1]
        tool.Name = "Crossbow of the Sea"
        tool.Parent = player.Backpack
        humanoid:EquipTool(tool)

        for _, child in ipairs(tool:GetDescendants()) do
            if child:IsA("Script") or child:IsA("LocalScript") then
                child:Destroy()
            end
        end

        local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
        if handle then
            local shotSound = Instance.new("Sound")
            shotSound.Name = "Shot"
            shotSound.SoundId = SHOT_SOUND_ID
            shotSound.Volume = 0.5
            shotSound.Parent = handle
        end

        local AttackAble = true
        local AttackReloadTime = 1.2
        local ProjectileSpeed = 120

        local activatedConn = tool.Activated:Connect(function()
            if not AttackAble then return end
            AttackAble = false

            if handle and handle:FindFirstChild("Shot") then
                handle.Shot.Pitch = math.random(90, 110) / 100
                handle.Shot:Play()
            end

            local targetPoint = mouse.Hit.Position
            local launchPoint = handle and handle.Position or character.PrimaryPart.Position

            local arrow = createArrow()
            arrow.CFrame = CFrame.new(launchPoint, targetPoint)
            arrow.Velocity = arrow.CFrame.LookVector * ProjectileSpeed
            arrow.Parent = workspace

            local connection
            connection = arrow.Touched:Connect(function(part)
                if part:IsDescendantOf(character) then return end

                createWaterExplosion(arrow.Position)

                if arrow:FindFirstChild("Hit") then
                    arrow.Hit:Play()
                end

                arrow.Anchored = true
                arrow.CanCollide = false
                arrow.Transparency = 1

                if connection then
                    connection:Disconnect()
                end
            end)

            Debris:AddItem(arrow, 8)

            task.delay(AttackReloadTime, function()
                AttackAble = true
            end)
        end)

        local JUMP_POWER = 78
        local BOOST_FRAMES = 8

        local function isInWater()
            local state = humanoid:GetState()
            return state == Enum.HumanoidStateType.Swimming or state == Enum.HumanoidStateType.GettingUp
        end

        local jumpConn = UserInputService.JumpRequest:Connect(function()
            if not isInWater() then return end

            local root = character:FindFirstChild("HumanoidRootPart")
            if not root then return end

            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)

            root.AssemblyLinearVelocity = Vector3.new(
                root.AssemblyLinearVelocity.X,
                JUMP_POWER,
                root.AssemblyLinearVelocity.Z
            )

            task.spawn(function()
                for i = 1, BOOST_FRAMES do
                    if not root or not root.Parent then break end
                    if root.AssemblyLinearVelocity.Y < JUMP_POWER * 0.7 then
                        root.AssemblyLinearVelocity = Vector3.new(
                            root.AssemblyLinearVelocity.X,
                            math.max(root.AssemblyLinearVelocity.Y, JUMP_POWER * 0.85),
                            root.AssemblyLinearVelocity.Z
                        )
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
        end)

        print("Crossbow of the Sea + Jump mượt đã sẵn sàng!")
        return function()
            pcall(function() activatedConn:Disconnect() end)
            pcall(function() jumpConn:Disconnect() end)
            pcall(function() tool:Destroy() end)
        end
    end)
    CreateButton("Fake Bomb", function()
        local Player = game.Players.LocalPlayer
        local Mouse = Player:GetMouse()
        local PlayerGui = Player:WaitForChild("PlayerGui")
        local UserInputService = game:GetService("UserInputService")

        local Config = {
            Cooldown = 2,
            CanUse = true,
            JumpPower = 65
        }
        local CurrentDroppedBomb = nil
        local alive, currentTool, charConn = true, nil, nil

        local function GetFuseBomb()
            local success, objects = pcall(function()
                return game:GetObjects("rbxassetid://11563251")
            end)
            if success and objects and objects[1] and objects[1]:IsA("Tool") then
                return objects[1]
            end
            return nil
        end

        local sg = Instance.new("ScreenGui", PlayerGui)
        sg.Name = "C4_Final_Menu"
        sg.ResetOnSpawn = false

        local toggle = Instance.new("TextButton", sg)
        toggle.Size = UDim2.new(0, 60, 0, 40)
        toggle.Position = UDim2.new(0, 10, 0.5, 0)
        toggle.Text = "MENU"
        toggle.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
        toggle.Draggable = true

        local frame = Instance.new("Frame", sg)
        frame.Size = UDim2.new(0, 180, 0, 100)
        frame.Position = UDim2.new(0.5, -90, 0.4, 0)
        frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        frame.Visible = false

        local input = Instance.new("TextBox", frame)
        input.Size = UDim2.new(0.8, 0, 0, 30)
        input.Position = UDim2.new(0.1, 0, 0.2, 0)
        input.Text = tostring(Config.Cooldown)
        input.PlaceholderText = "Segundos..."

        local btn = Instance.new("TextButton", frame)
        btn.Size = UDim2.new(0.8, 0, 0, 30)
        btn.Position = UDim2.new(0.1, 0, 0.6, 0)
        btn.Text = "SALVAR"
        btn.BackgroundColor3 = Color3.fromRGB(255, 215, 0)

        toggle.MouseButton1Click:Connect(function()
            frame.Visible = not frame.Visible
        end)

        btn.MouseButton1Click:Connect(function()
            local num = tonumber(input.Text)
            if num and num >= 0 then
                Config.Cooldown = num
            else
                Config.Cooldown = 2
            end
            frame.Visible = false
        end)

        local function GiveTool()
            local Tool = GetFuseBomb()
            if not Tool then
                warn("❌ Falha ao carregar a Fuse Bomb (11563251).")
                return
            end

            Tool.Name = "Fake Bomb"
            currentTool = Tool
            Tool.RequiresHandle = true
            Tool.CanBeDropped = false

            Tool.Grip = CFrame.new(0, -0.15, 0.1) 

            for _, child in ipairs(Tool:GetDescendants()) do
                if child:IsA("Script") or child:IsA("LocalScript") then
                    child:Destroy()
                end
            end

            local handle = Tool:FindFirstChild("Handle")
            if handle then
                handle.Size = handle.Size * 0.6 
                for _, mesh in ipairs(handle:GetDescendants()) do
                    if mesh:IsA("SpecialMesh") or mesh:IsA("Mesh") then
                        mesh.Scale = mesh.Scale * 0.6
                    end
                end
            end

            Tool.Activated:Connect(function()
                if not Config.CanUse then return end
            
                local char = Player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
            
                Config.CanUse = false

                hrp.AssemblyLinearVelocity = Vector3.new(
                    hrp.AssemblyLinearVelocity.X, 
                    Config.JumpPower, 
                    hrp.AssemblyLinearVelocity.Z
                )

                if CurrentDroppedBomb then
                    CurrentDroppedBomb:Destroy()
                end

                local d_handle = Tool:FindFirstChild("Handle")
                if not d_handle then
                    Config.CanUse = true
                    return
                end

                local bombClone = d_handle:Clone()
                bombClone.Name = "DroppedFuseBomb"
            
                bombClone.Size = bombClone.Size * 0.6 
                for _, mesh in ipairs(bombClone:GetDescendants()) do
                    if mesh:IsA("SpecialMesh") or mesh:IsA("Mesh") then
                        mesh.Scale = mesh.Scale * 0.6
                    end
                end

                bombClone.CFrame = hrp.CFrame * CFrame.new(0, -3.2, 0)
                bombClone.Parent = workspace
                CurrentDroppedBomb = bombClone

                game.Debris:AddItem(bombClone, 5)

                local bv = Instance.new("BodyVelocity", bombClone)
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Velocity = ((Mouse.Hit.Position - hrp.Position).Unit * 25) + Vector3.new(0, 10, 0)
                game.Debris:AddItem(bv, 0.1)

                local parts = {}
                if Config.Cooldown > 0 then
                    for _, p in pairs(Tool:GetChildren()) do
                        if p:IsA("BasePart") then
                            parts[p] = p.Transparency
                            p.Transparency = 1
                        end
                    end
                end

                task.wait(Config.Cooldown)

                if Config.Cooldown > 0 then
                    for p, trans in pairs(parts) do
                        if p then
                            p.Transparency = trans
                        end
                    end
                end

                Config.CanUse = true
            end)

            Tool.Parent = Player.Backpack
        end

        charConn = Player.CharacterAdded:Connect(function()
            task.wait(1)
            if alive then GiveTool() end
        end)

        GiveTool()
        return function()
            alive = false
            Config.CanUse = true
            pcall(function() charConn:Disconnect() end)
            pcall(function() if currentTool then currentTool:Destroy() end end)
            pcall(function() if CurrentDroppedBomb then CurrentDroppedBomb:Destroy() end end)
            pcall(function() sg:Destroy() end)
        end
    end)

end
installAddedGears(gearScroll, 10)

UI.action(gearScroll, 100, "clear all tools", function()
    destroyAllCoils()
    print("gear tools cleared")
end)
local beamGui = Instance.new("ScreenGui")
beamGui.Name = "CNP_BeamPanel"
beamGui.ResetOnSpawn = false
beamGui.DisplayOrder = 2147483644
beamGui.Enabled = false
pcall(function() beamGui.Parent = game:GetService("CoreGui") end)
if not beamGui.Parent then beamGui.Parent = pg end

do
    local ORIGINAL_KEY = "GAME ORIGINAL"
    local BeamThickness = nil -- use gun beam size
    local GlowIntensity = 0
    local IsGlowEnabled = false -- glow button removed
    local NeonEnabled = false
    local CurrentBeamMode = ORIGINAL_KEY
    local Running = true
    local CurrentBeam = nil
    local BaseBrightness = 1
    local OriginalState = nil
    local NeedRestoreOriginal = false
    local NEON_BRIGHTNESS = 2
    local HALO_SCALE = 2.4
    local HALO_TRANSPARENCY = 0.55
    local Halo, HaloSource = nil, nil
    local Connections = {}
    local function Track(c) table.insert(Connections, c); return c end

    local HasBrightness = pcall(function()
        local b = Instance.new("Beam")
        local _ = b.Brightness
        b:Destroy()
    end)
    local function SetBrightness(beam, v)
        if HasBrightness then pcall(function() beam.Brightness = v end) end
    end

    local C = Color3.fromRGB
    local Categories = { "ORIGINAL", "PASTEL" }
    local BeamList = {}
    local function P(cat, name, ...) table.insert(BeamList, { cat, name, { ... } }) end
    -- ORIGINAL (solid + more hues)
    P("ORIGINAL", ORIGINAL_KEY)
    P("ORIGINAL", "Red", C(255,0,0))
    P("ORIGINAL", "Crimson", C(220,20,60))
    P("ORIGINAL", "Scarlet", C(255,36,0))
    P("ORIGINAL", "Orange", C(255,120,0))
    P("ORIGINAL", "Amber", C(255,180,0))
    P("ORIGINAL", "Yellow", C(255,230,0))
    P("ORIGINAL", "Gold", C(255,200,40))
    P("ORIGINAL", "Lime", C(130,255,0))
    P("ORIGINAL", "Green", C(0,255,0))
    P("ORIGINAL", "Forest", C(0,160,40))
    P("ORIGINAL", "Teal", C(0,220,170))
    P("ORIGINAL", "Cyan", C(0,255,255))
    P("ORIGINAL", "Sky Blue", C(80,180,255))
    P("ORIGINAL", "Azure", C(0,140,255))
    P("ORIGINAL", "Blue", C(0,60,255))
    P("ORIGINAL", "Navy", C(0,30,140))
    P("ORIGINAL", "Indigo", C(75,0,200))
    P("ORIGINAL", "Violet", C(130,0,255))
    P("ORIGINAL", "Purple", C(190,0,255))
    P("ORIGINAL", "Magenta", C(255,0,255))
    P("ORIGINAL", "Fuchsia", C(255,0,180))
    P("ORIGINAL", "Pink", C(255,183,197))
    P("ORIGINAL", "Hot Pink", C(255,0,110))
    P("ORIGINAL", "Rose", C(255,80,140))
    P("ORIGINAL", "Coral", C(255,110,90))
    P("ORIGINAL", "Brown", C(140,80,40))
    P("ORIGINAL", "Tan", C(210,170,120))
    P("ORIGINAL", "White", C(255,255,255))
    P("ORIGINAL", "Silver", C(200,200,210))
    P("ORIGINAL", "Gray", C(140,140,150))
    P("ORIGINAL", "Black", C(20,20,25))
    -- PASTEL (soft solids + soft blends)
    P("PASTEL", "Pastel Pink", C(255,190,210))
    P("PASTEL", "Pastel Rose", C(255,170,190))
    P("PASTEL", "Pastel Peach", C(255,200,170))
    P("PASTEL", "Pastel Apricot", C(255,210,160))
    P("PASTEL", "Pastel Yellow", C(255,240,170))
    P("PASTEL", "Pastel Cream", C(255,248,220))
    P("PASTEL", "Pastel Mint", C(180,255,210))
    P("PASTEL", "Pastel Sage", C(190,220,190))
    P("PASTEL", "Pastel Green", C(170,240,180))
    P("PASTEL", "Pastel Aqua", C(170,240,230))
    P("PASTEL", "Pastel Cyan", C(170,230,255))
    P("PASTEL", "Pastel Sky", C(180,210,255))
    P("PASTEL", "Pastel Blue", C(170,190,255))
    P("PASTEL", "Pastel Periwinkle", C(190,190,255))
    P("PASTEL", "Pastel Lilac", C(210,190,255))
    P("PASTEL", "Pastel Lavender", C(220,200,255))
    P("PASTEL", "Pastel Purple", C(210,170,230))
    P("PASTEL", "Pastel Mauve", C(230,180,210))
    P("PASTEL", "Pastel Blush", C(255,210,220))
    P("PASTEL", "Pastel Cotton", C(255,230,240))
    P("PASTEL", "Baby Blue", C(160,210,255))
    P("PASTEL", "Baby Pink", C(255,180,200))
    P("PASTEL", "Soft Coral", C(255,170,160))
    P("PASTEL", "Butter", C(255,245,180))
    P("PASTEL", "Honeydew", C(220,255,210))
    P("PASTEL", "Ice", C(220,240,255))
    P("PASTEL", "Pastel Mix A", C(255,190,210), C(255,220,180), C(200,240,210))
    P("PASTEL", "Pastel Mix B", C(180,210,255), C(210,190,255), C(255,200,230))
    P("PASTEL", "Pastel Mix C", C(255,230,200), C(200,255,230), C(200,220,255))
    P("PASTEL", "Pastel Rainbow", C(255,180,190), C(255,220,170), C(200,255,190), C(170,230,255), C(210,190,255))
    P("PASTEL", "Pastel Candy", C(255,170,200), C(255,210,150), C(170,240,220), C(200,180,255))
    P("PASTEL", "Pastel Dream", C(255,200,220), C(220,200,255), C(180,230,255), C(200,255,230))
    local BeamPresets = {}
    for _, e in ipairs(BeamList) do
        if #e[3] > 0 then BeamPresets[e[2]] = e[3] end
    end

    local function CreateHardSequence(colors)
        local keypoints = {}
        local step = 1 / #colors
        for i, color in ipairs(colors) do
            table.insert(keypoints, ColorSequenceKeypoint.new((i - 1) * step, color))
            if i < #colors then
                table.insert(keypoints, ColorSequenceKeypoint.new(i * step - 0.01, color))
            else
                table.insert(keypoints, ColorSequenceKeypoint.new(1, color))
            end
        end
        return ColorSequence.new(keypoints)
    end
    local function CreateSmoothSequence(colors)
        local n = #colors
        if n == 1 then return ColorSequence.new(colors[1]) end
        local kp = {}
        for i, c in ipairs(colors) do kp[i] = ColorSequenceKeypoint.new((i - 1) / (n - 1), c) end
        return ColorSequence.new(kp)
    end
    local SequenceCache = {}
    for name, colors in pairs(BeamPresets) do
        SequenceCache[name] = CreateHardSequence(colors)
    end
    local LastRollOffset, RollSequence = -1, nil
    local function GetRollSequence()
        local base = BeamPresets["Pastel Rainbow"] or BeamPresets["Pastel Mix A"]
        if not base or #base == 0 then
            return ColorSequence.new(Color3.fromRGB(255, 180, 200))
        end
        local offset = math.floor(tick() * 8) % #base
        if offset ~= LastRollOffset then
            LastRollOffset = offset
            local rolled = {}
            for i = 1, #base do rolled[i] = base[((i + offset - 1) % #base) + 1] end
            RollSequence = CreateHardSequence(rolled)
        end
        return RollSequence
    end

    local function DestroyHalo()
        if Halo then Halo:Destroy(); Halo = nil; HaloSource = nil end
    end
    local function UpdateHalo(beam)
        if not Halo or HaloSource ~= beam or not Halo.Parent then
            DestroyHalo()
            local ok, h = pcall(function() return beam:Clone() end)
            if not ok or not h then return end
            h.Name = "NeonHalo"; h.Parent = beam.Parent
            Halo = h; HaloSource = beam
        end
        Halo.Enabled = beam.Enabled
        Halo.Attachment0 = beam.Attachment0
        Halo.Attachment1 = beam.Attachment1
        Halo.Color = beam.Color
        Halo.Texture = ""
        Halo.Width0 = (beam.Width0 or 0.2) * HALO_SCALE
        Halo.Width1 = (beam.Width1 or 0.2) * HALO_SCALE
        Halo.Transparency = NumberSequence.new(HALO_TRANSPARENCY)
        Halo.LightEmission = 1
        Halo.LightInfluence = 0
        SetBrightness(Halo, NEON_BRIGHTNESS)
    end

    local OriginalByBeam = setmetatable({}, { __mode = "k" })

    local function isHaloBeam(b)
        return b == Halo or (b and b.Name == "NeonHalo")
    end

    local function FindAllBeams()
        local list = {}
        local seen = {}
        local function add(obj)
            if obj and obj:IsA("Beam") and not isHaloBeam(obj) and not seen[obj] then
                seen[obj] = true
                list[#list + 1] = obj
            end
        end
        local function addFrom(root)
            if not root then return end
            local ok, descs = pcall(function() return root:GetDescendants() end)
            if ok and descs then
                for _, obj in ipairs(descs) do add(obj) end
            end
            for _, obj in ipairs(root:GetChildren()) do add(obj) end
        end
        -- character / tools
        addFrom(player.Character)
        -- MM2 shot beam often Workspace.Part.Beam
        for _, ch in ipairs(Workspace:GetChildren()) do
            if ch.Name == "Part" then addFrom(ch) end
        end
        return list
    end

    local StyledWidth = setmetatable({}, { __mode = "k" }) -- width applied once

    local function rememberOriginal(beam)
        if OriginalByBeam[beam] then return end
        local st = {
            Color = beam.Color,
            Texture = beam.Texture,
            Width0 = beam.Width0,
            Width1 = beam.Width1,
            LightEmission = beam.LightEmission,
            LightInfluence = beam.LightInfluence,
            Brightness = 1,
        }
        if HasBrightness then
            pcall(function() st.Brightness = beam.Brightness end)
        end
        OriginalByBeam[beam] = st
    end

    -- shot beams live under Workspace (e.g. Workspace.Part.Beam) - color only, never force glow/width
    local function isCharacterBeam(beam)
        local char = player.Character
        return char and beam:IsDescendantOf(char)
    end

    local function applyOneBeam(beam)
        if not beam or not beam.Parent then return end
        if beam.Enabled == false then return end

        rememberOriginal(beam)
        local onChar = player.Character and beam:IsDescendantOf(player.Character)

        -- COLOR every frame (game may overwrite)
        if CurrentBeamMode == ORIGINAL_KEY then
            if NeedRestoreOriginal then
                local ob = OriginalByBeam[beam]
                if ob then
                    pcall(function()
                        beam.Color = ob.Color
                        beam.Texture = ob.Texture
                    end)
                end
            end
        else
            pcall(function()
                beam.Texture = ""
                if CurrentBeamMode == "Rainbow Roll" then
                    beam.Color = GetRollSequence()
                else
                    local seq = SequenceCache[CurrentBeamMode]
                    if seq then
                        beam.Color = seq
                    end
                end
            end)
        end

        -- width from gun beam (do not force size) | EN/VI/BR: keep native beam size
        if not onChar then return end
        -- no glow button - keep native emission; color only
        beam.LightEmission = beam.LightEmission
        local ob = OriginalByBeam[beam]
        SetBrightness(beam, (ob and ob.Brightness) or BaseBrightness)
    end

    local MainFrame = Instance.new("Frame")
    do
        -- compact 16:9
        local bw = fitW(isMobile and 380 or 500)
        local bh = fitH(isMobile and 250 or 300)
        MainFrame.Size = UDim2.fromOffset(bw, bh)
        MainFrame.Position = UDim2.new(0.5, -bw / 2, 0.5, -bh / 2)
    end
    MainFrame.BackgroundColor3 = UI.bg
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = beamGui
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)
    do
        local st = Instance.new("UIStroke", MainFrame)
        st.Color = UI.accent
        st.Thickness = 1.5
        st.Transparency = 0.25
    end

    local TitleBar = Instance.new("Frame", MainFrame)
    TitleBar.Size = UDim2.new(1, 0, 0, 34)
    TitleBar.BackgroundColor3 = UI.row
    TitleBar.BackgroundTransparency = 0.15
    TitleBar.BorderSizePixel = 0
    TitleBar.Active = true
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)

    local TitleText = Instance.new("TextLabel", TitleBar)
    TitleText.Size = UDim2.new(1, -44, 1, 0)
    TitleText.BackgroundTransparency = 1
    TitleText.Text = "Bullet Color"
    TitleText.TextColor3 = UI.accent
    TitleText.Font = UI.titleFont
    TitleText.TextSize = 15
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.TextStrokeTransparency = 0.7
    Instance.new("UIPadding", TitleText).PaddingLeft = UDim.new(0, 14)

    local CloseBtn = Instance.new("TextButton", TitleBar)
    CloseBtn.Size = UDim2.fromOffset(28, 28)
    CloseBtn.Position = UDim2.new(1, -32, 0, 3)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = UI.accent
    CloseBtn.Font = UI.titleFont
    CloseBtn.TextSize = 18
    CloseBtn.BorderSizePixel = 0

    makeDraggable(MainFrame, TitleBar)

    do
        local ln = Instance.new("Frame", MainFrame)
        ln.Size = UDim2.new(1, -24, 0, 1)
        ln.Position = UDim2.new(0, 12, 0, 36)
        ln.BackgroundColor3 = UI.line
        ln.BackgroundTransparency = 0.45
        ln.BorderSizePixel = 0
    end

    local Content = Instance.new("Frame", MainFrame)
    Content.Size = UDim2.new(1, -14, 1, -40)
    Content.Position = UDim2.new(0, 7, 0, 36)
    Content.BackgroundTransparency = 1

    local ChipBar = Instance.new("ScrollingFrame", Content)
    ChipBar.Size = UDim2.new(1, 0, 0, 22)
    ChipBar.BackgroundTransparency = 1
    ChipBar.BorderSizePixel = 0
    ChipBar.ScrollBarThickness = 0
    ChipBar.ScrollingDirection = Enum.ScrollingDirection.X
    ChipBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    ChipBar.CanvasSize = UDim2.new()
    local ChipLayout = Instance.new("UIListLayout", ChipBar)
    ChipLayout.FillDirection = Enum.FillDirection.Horizontal
    ChipLayout.Padding = UDim.new(0, 4)
    ChipLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local CatScrolls, CatChips = {}, {}
    local function SelectCategory(cat)
        for c, sc in pairs(CatScrolls) do sc.Visible = (c == cat) end
        for c, chip in pairs(CatChips) do
            chip.BackgroundColor3 = (c == cat) and UI.accent or UI.row
            chip.TextColor3 = (c == cat) and Color3.new(1, 1, 1) or UI.accent
        end
    end

    for idx, cat in ipairs(Categories) do
        local sc = Instance.new("ScrollingFrame", Content)
        sc.Size = UDim2.new(1, 0, 1, -28)
        sc.Position = UDim2.new(0, 0, 0, 26)
        sc.BackgroundTransparency = 1
        sc.BorderSizePixel = 0
        sc.ScrollBarThickness = 3
        sc.ScrollBarImageColor3 = UI.line
        sc.CanvasSize = UDim2.new()
        sc.Visible = false
        CatScrolls[cat] = sc
        local grid = Instance.new("UIGridLayout", sc)
        grid.CellSize = UDim2.new(0.48, 0, 0, 26)
        grid.CellPadding = UDim2.fromOffset(5, 5)
        grid.SortOrder = Enum.SortOrder.LayoutOrder
        Track(grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            sc.CanvasSize = UDim2.new(0, 0, 0, grid.AbsoluteContentSize.Y + 6)
        end))

        local chip = Instance.new("TextButton", ChipBar)
        chip.LayoutOrder = idx
        chip.Size = UDim2.new(0, 0, 1, 0)
        chip.AutomaticSize = Enum.AutomaticSize.X
        chip.BackgroundColor3 = UI.row
        chip.Text = cat
        chip.TextColor3 = UI.accent
        chip.Font = UI.font
        chip.TextSize = 12
        Instance.new("UICorner", chip).CornerRadius = UDim.new(0, 8)
        local pad = Instance.new("UIPadding", chip)
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        CatChips[cat] = chip
        Track(chip.MouseButton1Click:Connect(function() SelectCategory(cat) end))
    end

    local orderInCat = {}
    for _, entry in ipairs(BeamList) do
        local cat, name, colors = entry[1], entry[2], entry[3]
        orderInCat[cat] = (orderInCat[cat] or 0) + 1
        local btn = Instance.new("TextButton")
        btn.LayoutOrder = orderInCat[cat]
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextStrokeTransparency = 0.4
        btn.Font = UI.font
        btn.TextSize = 12
        btn.AutoButtonColor = true
        btn.Text = name
        btn.Parent = CatScrolls[cat]
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        if #colors > 0 then
            btn.BackgroundColor3 = Color3.new(1, 1, 1)
            local g = Instance.new("UIGradient", btn)
            g.Color = CreateSmoothSequence(colors)
        else
            btn.BackgroundColor3 = Color3.fromRGB(180, 45, 50)
            btn.Text = "★ " .. name
        end
        Track(btn.MouseButton1Click:Connect(function()
            CurrentBeamMode = name
            if name == ORIGINAL_KEY then NeedRestoreOriginal = true end
        end))
    end
    SelectCategory("ORIGINAL")

    local function StyleToggle(btn, text, on, onColor)
        btn.Text = text .. (on and ": ON" or ": OFF")
        btn.BackgroundColor3 = on and onColor or Color3.fromRGB(40, 58, 48)
    end

    NeonEnabled = false -- neon/glow removed - beam size follows gun
    -- Glow button removed | EN/VI/BR: no glow toggle

    Track(CloseBtn.MouseButton1Click:Connect(function()
        beamGui.Enabled = false
    end))

    local beamScanAcc = 0
    local CachedBeams = {}

    Track(RunService.Heartbeat:Connect(function(dt)
        if not Running or not beamGui.Parent then return end
        beamScanAcc = beamScanAcc + (dt or 0.016)
        -- rescan often so new Workspace.Part.Beam / tool beams get color immediately
        if beamScanAcc >= 0.08 or #CachedBeams == 0 then
            beamScanAcc = 0
            CachedBeams = FindAllBeams()
            CurrentBeam = CachedBeams[1]
            if CurrentBeam and HasBrightness then
                pcall(function() BaseBrightness = CurrentBeam.Brightness end)
            end
        end
        if #CachedBeams == 0 then return end

        local restoredThisFrame = false
        for _, beam in ipairs(CachedBeams) do
            if beam and beam.Parent then
                applyOneBeam(beam)
                if CurrentBeamMode == ORIGINAL_KEY then
                    restoredThisFrame = true
                end
            end
        end
        if restoredThisFrame and NeedRestoreOriginal then
            NeedRestoreOriginal = false
        end
        if NeonEnabled and CurrentBeam then
            UpdateHalo(CurrentBeam)
        end
    end))
end
UI.separator(scroll, 10.02)

local gearBtn = UI.action(scroll, 50, T("Gear", "Gear", "Gear"), function()
    -- Gear panel = external Gears Mmv (loadstring)
    local function findGearsGui()
        local names = { "GearsMmvPanel", "Gears Mmv Panel" }
        local parents = {}
        pcall(function() table.insert(parents, game:GetService("CoreGui")) end)
        pcall(function() table.insert(parents, player:FindFirstChild("PlayerGui") or pg) end)
        for _, parent in ipairs(parents) do
            if parent then
                for _, n in ipairs(names) do
                    local g = parent:FindFirstChild(n)
                    if g then return g end
                end
                for _, ch in ipairs(parent:GetChildren()) do
                    if ch:IsA("ScreenGui") then
                        local ln = string.lower(ch.Name)
                        if string.find(ln, "gears", 1, true) or string.find(ln, "mmv", 1, true) then
                            return ch
                        end
                    end
                end
            end
        end
        return nil
    end
    local existing = findGearsGui()
    if existing then
        pcall(function() existing:Destroy() end)
        print("[CNP] Gears panel closed")
        return
    end
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/antonioffxslegend-collab/Gears/main/script.lua"))()
    end)
    if ok then
        print("[CNP] Gears Mmv Panel loaded")
    else
        warn("[CNP] Failed to load Gears panel: ", err)
    end
end)

local beamBtn = UI.action(scroll, 51, T("bullet color", "bullet color", "bullet color"), function()
    beamGui.Enabled = not beamGui.Enabled
end)

end
CNP_GearSection()

-- Character Hook
local function onCharacterAdded(char)
    Climb.launched = false
    speedSetupCharacter(char)
    setupGunSystem(char)
    task.defer(function()
        local bag = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
        if bag then bp = bag end
    end)
end

if player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)
-- apply Starborn only on our panel GUIs (not whole game)
pcall(function()
    local roots = {}
    for _, g in ipairs(pg:GetChildren()) do
        if g:IsA("ScreenGui") then
            local n = g.Name or ""
            if n:sub(1, 4) == "CNP_" or n == "Fog_Panel" or n == "C4_Modern_Menu"
                or n == "ListUserPanel" then
                table.insert(roots, g)
            end
        end
    end
    pcall(function()
        for _, g in ipairs(game:GetService("CoreGui"):GetChildren()) do
            if g:IsA("ScreenGui") then
                local n = g.Name or ""
                if n:sub(1, 4) == "CNP_" or n == "Fog_Panel" or n == "C4_Modern_Menu"
                    or n == "ListUserPanel" then
                    table.insert(roots, g)
                end
            end
        end
    end)
    for _, r in ipairs(roots) do bindPanelFonts(r) end
end)
print("Panel Sabrine ready")
