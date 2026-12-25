--[[
    ❄ Frost Hub — Bubble Gum Simulator Infinity
    Snow-themed script hub. Toggle UI: RightShift
]]

if getgenv().FrostHub and getgenv().FrostHub.Destroy then
    pcall(getgenv().FrostHub.Destroy)
end

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local Hub = { Connections = {}, Flags = {}, Alive = true }
getgenv().FrostHub = Hub

---------------------------------------------------------------------
-- Theme
---------------------------------------------------------------------
local T = {
    Bg       = Color3.fromRGB(14, 22, 38),
    Panel    = Color3.fromRGB(22, 34, 56),
    Card     = Color3.fromRGB(30, 46, 74),
    Stroke   = Color3.fromRGB(120, 170, 230),
    Accent   = Color3.fromRGB(150, 210, 255),
    AccentOn = Color3.fromRGB(110, 200, 255),
    Red      = Color3.fromRGB(220, 70, 80),
    Text     = Color3.fromRGB(235, 245, 255),
    SubText  = Color3.fromRGB(160, 185, 215),
    Font     = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,
}

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = o end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
local function stroke(c, t, tr) return new("UIStroke", { Color = c or T.Stroke, Thickness = t or 1, Transparency = tr or 0.6 }) end
local function tween(o, t, p) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), p):Play() end
local function bind(sig, fn) local c = sig:Connect(fn); table.insert(Hub.Connections, c); return c end

---------------------------------------------------------------------
-- Window
---------------------------------------------------------------------
local guiParent = (gethui and gethui()) or CoreGui
local Screen = new("ScreenGui", {
    Name = "FrostHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true, Parent = guiParent,
})

-- Adaptive size: fits any screen, resizable via the corner grip
local Camera = workspace.CurrentCamera
local MIN_W, MIN_H = 340, 240
local function viewport()
    if Screen.AbsoluteSize.X > 0 then return Screen.AbsoluteSize end
    return Camera and Camera.ViewportSize or Vector2.new(1280, 720)
end
local function clampSize(w, h)
    local v = viewport()
    return Vector2.new(math.clamp(w, MIN_W, math.max(MIN_W, v.X - 16)), math.clamp(h, MIN_H, math.max(MIN_H, v.Y - 16)))
end
local winSize = clampSize(math.min(580, viewport().X * 0.9), math.min(420, viewport().Y * 0.8))

local Main = new("Frame", {
    Size = UDim2.fromOffset(winSize.X, winSize.Y), Position = UDim2.new(0.5, -winSize.X / 2, 0.5, -winSize.Y / 2),
    BackgroundColor3 = T.Bg, ClipsDescendants = true, Parent = Screen,
}, { corner(12), stroke(T.Stroke, 1.5, 0.35),
    new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(26, 40, 68), Color3.fromRGB(10, 16, 30)) }) })

-- Snowfall layer (behind content)
local SnowLayer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = Main })

-- Top bar
local Top = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.2, ZIndex = 3, Parent = Main }, { corner(12) })
new("TextLabel", {
    Text = "❄  Frost Hub", Font = T.FontBold, TextSize = 17, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(0, 200, 1, 0), ZIndex = 4, Parent = Top,
})
Hub.Version = "v1.5.2"
new("TextLabel", { -- script version, right side of the top bar
    Text = Hub.Version, Font = T.Font, TextSize = 12, TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Right,
    BackgroundTransparency = 1, Position = UDim2.new(1, -150, 0, 0), Size = UDim2.new(0, 76, 1, 0), ZIndex = 4, Parent = Top,
})
local Subtitle = new("TextLabel", {
    Text = "Bubble Gum Simulator Infinity", Font = T.Font, TextSize = 12, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Position = UDim2.fromOffset(130, 1), Size = UDim2.new(0, 220, 1, 0), ZIndex = 4, Parent = Top,
})
local CloseBtn = new("TextButton", {
    Text = "✕", Font = T.FontBold, TextSize = 14, TextColor3 = T.Text, AutoButtonColor = false,
    BackgroundColor3 = T.Red, BackgroundTransparency = 0.4, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -34, 0.5, -13), ZIndex = 4, Parent = Top,
}, { corner(6) })
local MinBtn = new("TextButton", {
    Text = "—", Font = T.FontBold, TextSize = 14, TextColor3 = T.Text, AutoButtonColor = false,
    BackgroundColor3 = T.Card, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -66, 0.5, -13), ZIndex = 4, Parent = Top,
}, { corner(6) })

-- Dragging
do
    local dragging, startPos, startInput
    bind(Top.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startInput, startPos = true, i.Position, Main.Position
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

-- Sidebar + pages
local Side = new("Frame", {
    Size = UDim2.new(0, 130, 1, -52), Position = UDim2.fromOffset(8, 46),
    BackgroundColor3 = T.Panel, BackgroundTransparency = 0.25, ZIndex = 3, Parent = Main,
}, { corner(10), stroke(T.Stroke, 1, 0.75), new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
    new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })

local Pages = new("Frame", {
    Size = UDim2.new(1, -154, 1, -52), Position = UDim2.fromOffset(146, 46),
    BackgroundTransparency = 1, ZIndex = 3, Parent = Main,
})

local tabs, currentTab = {}, nil

-- Re-layout for the current width: narrow windows collapse the sidebar to icons
local function applyLayout()
    local w = winSize.X
    local compact = w < 480
    local sideW = compact and 46 or 130
    Side.Size = UDim2.new(0, sideW, 1, -52)
    Pages.Position = UDim2.fromOffset(sideW + 16, 46)
    Pages.Size = UDim2.new(1, -(sideW + 24), 1, -52)
    Subtitle.Visible = w >= 460
    Side:FindFirstChildOfClass("UIPadding").PaddingLeft = UDim.new(0, compact and 5 or 8)
    Side:FindFirstChildOfClass("UIPadding").PaddingRight = UDim.new(0, compact and 5 or 8)
    for _, t in pairs(tabs) do
        t.Button.Text = compact and t.Icon or (t.Icon .. "  " .. t.Name)
        t.Button.TextXAlignment = compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        t.Button:FindFirstChildOfClass("UIPadding").PaddingLeft = UDim.new(0, compact and 0 or 10)
    end
end

local function selectTab(name)
    for n, t in pairs(tabs) do
        local on = n == name
        t.Page.Visible = on
        tween(t.Button, 0.15, { BackgroundColor3 = on and T.AccentOn or T.Card, BackgroundTransparency = on and 0.55 or 0.3 })
        t.Button.TextColor3 = on and T.Text or T.SubText
    end
    currentTab = name
end

local function addTab(name, icon, order)
    local btn = new("TextButton", {
        Text = icon .. "  " .. name, Font = T.FontBold, TextSize = 13, TextColor3 = T.SubText, AutoButtonColor = false,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = T.Card, BackgroundTransparency = 0.3,
        Size = UDim2.new(1, 0, 0, 32), LayoutOrder = order, ZIndex = 4, Parent = Side,
    }, { corner(7), new("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false, ZIndex = 4, Parent = Pages,
    }, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 2) }) })
    tabs[name] = { Button = btn, Page = page, Icon = icon, Name = name }
    bind(btn.MouseButton1Click, function() selectTab(name) end)
    applyLayout()
    return page
end

---------------------------------------------------------------------
-- Components
---------------------------------------------------------------------
local function card(page, h, order)
    return new("Frame", {
        Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.Card, BackgroundTransparency = 0.25,
        LayoutOrder = order or 0, ZIndex = 5, Parent = page,
    }, { corner(8), stroke(T.Stroke, 1, 0.8) })
end

-- Collapsible sub-category: clickable title (▾/▸) + content list. Returns the content frame.
local function group(page, text, order)
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = order or 0, ZIndex = 5, Parent = page,
    }, { new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local head = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
        LayoutOrder = 0, ZIndex = 5, Parent = wrap,
    })
    local arrow = new("TextLabel", {
        Text = "▾", Font = T.FontBold, TextSize = 14, TextColor3 = T.Accent, BackgroundTransparency = 1,
        Size = UDim2.new(0, 16, 1, 0), ZIndex = 6, Parent = head,
    })
    new("TextLabel", {
        Text = text, Font = T.FontBold, TextSize = 14, TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -20, 1, 0), ZIndex = 6, Parent = head,
    })
    new("Frame", { -- underline
        BackgroundColor3 = T.Accent, BackgroundTransparency = 0.75, BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), ZIndex = 6, Parent = head,
    })
    local content = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = 1, ZIndex = 5, Parent = wrap,
    }, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local open = true
    bind(head.MouseButton1Click, function()
        open = not open
        content.Visible = open
        arrow.Text = open and "▾" or "▸"
    end)
    return content
end

local function section(page, text, order)
    return new("TextLabel", {
        Text = text, Font = T.FontBold, TextSize = 14, TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = order or 0, ZIndex = 5, Parent = page,
    })
end

local function label(parent, text, desc)
    new("TextLabel", {
        Text = text, Font = T.FontBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, desc and 6 or 0), Size = UDim2.new(1, -80, 0, desc and 18 or parent.Size.Y.Offset),
        ZIndex = 6, Parent = parent,
    })
    if desc then
        new("TextLabel", {
            Text = desc, Font = T.Font, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -80, 0, 14), ZIndex = 6, Parent = parent,
        })
    end
end

-- Every control registers a setter so configs can apply values: kind = "switch" | "check" | "value"
Hub.Setters, Hub.SetterKind = {}, {}
function Hub.Register(flag, kind, fn) Hub.Setters[flag] = fn; Hub.SetterKind[flag] = kind end

local function makeSwitch(parent, flag, default, callback)
    local sw = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = T.Panel, Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -54, 0.5, -11), ZIndex = 7, Parent = parent,
    }, { corner(11), stroke(T.Stroke, 1, 0.5) })
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = T.SubText, ZIndex = 8, Parent = sw,
    }, { corner(8) })
    local function set(v)
        Hub.Flags[flag] = v
        tween(sw, 0.15, { BackgroundColor3 = v and T.AccentOn or T.Panel })
        tween(knob, 0.15, { Position = v and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3), BackgroundColor3 = v and Color3.new(1, 1, 1) or T.SubText })
        if callback then task.spawn(callback, v) end
    end
    bind(sw.MouseButton1Click, function() set(not Hub.Flags[flag]) end)
    Hub.Register(flag, "switch", set)
    Hub.Flags[flag] = default or false
    if default then set(true) end
    return set, sw
end

local function toggle(page, text, desc, flag, default, order, callback)
    local c = card(page, desc and 46 or 36, order)
    label(c, text, desc)
    return (makeSwitch(c, flag, default, callback))
end

-- Collapsible group: clickable header (arrow, title, summary, optional switch) + hidden content list
local function dropdown(page, title, order, switchFlag)
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = order, ZIndex = 5, Parent = page,
    }, { new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local head = new("TextButton", {
        Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.Card,
        BackgroundTransparency = 0.15, LayoutOrder = 0, ZIndex = 5, Parent = wrap,
    }, { corner(8), stroke(T.Accent, 1, 0.55) })
    local arrow = new("TextLabel", {
        Text = "▸", Font = T.FontBold, TextSize = 14, TextColor3 = T.Accent, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 14, 1, 0), ZIndex = 6, Parent = head,
    })
    new("TextLabel", {
        Text = title, Font = T.FontBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 5),
        Size = UDim2.new(1, -100, 0, 18), ZIndex = 6, Parent = head,
    })
    local summary = new("TextLabel", {
        Text = "", Font = T.Font, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 23),
        Size = UDim2.new(1, -100, 0, 14), ZIndex = 6, Parent = head,
    })
    local content = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        Visible = false, LayoutOrder = 1, ZIndex = 5, Parent = wrap,
    }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 12) }) })
    local open = false
    bind(head.MouseButton1Click, function()
        open = not open
        content.Visible = open
        arrow.Text = open and "▾" or "▸"
    end)
    if switchFlag then makeSwitch(head, switchFlag, false) end
    return content, summary, head
end

local function button(page, text, desc, order, callback)
    local c = card(page, desc and 46 or 36, order)
    label(c, text, desc)
    local b = new("TextButton", {
        Text = "Run", Font = T.FontBold, TextSize = 12, TextColor3 = T.Bg, AutoButtonColor = false,
        BackgroundColor3 = T.Accent, Size = UDim2.fromOffset(52, 24), Position = UDim2.new(1, -64, 0.5, -12), ZIndex = 6, Parent = c,
    }, { corner(6) })
    bind(b.MouseButton1Click, function()
        tween(b, 0.08, { BackgroundColor3 = Color3.new(1, 1, 1) })
        task.delay(0.12, function() tween(b, 0.15, { BackgroundColor3 = T.Accent }) end)
        task.spawn(callback)
    end)
end

local function slider(page, text, flag, min, max, default, step, order, suffix)
    local c = card(page, 50, order)
    new("TextLabel", {
        Text = text, Font = T.FontBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -90, 0, 18), ZIndex = 6, Parent = c,
    })
    local val = new("TextLabel", {
        Font = T.Font, TextSize = 12, TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1, Position = UDim2.new(1, -82, 0, 6), Size = UDim2.fromOffset(70, 18), ZIndex = 6, Parent = c,
    })
    local bar = new("Frame", {
        Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 32), BackgroundColor3 = T.Panel, ZIndex = 6, Parent = c,
    }, { corner(3) })
    local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Accent, ZIndex = 7, Parent = bar }, { corner(3) })
    local function set(v)
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        Hub.Flags[flag] = v
        fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
        val.Text = (step < 1 and string.format("%.1f", v) or tostring(v)) .. (suffix or "")
    end
    Hub.Register(flag, "value", function(v) if tonumber(v) then set(tonumber(v)) end end)
    local sliding = false
    local function fromX(x) set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)) end
    bind(bar.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sliding = true; fromX(i.Position.X) end
    end)
    bind(UserInputService.InputChanged, function(i)
        if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
    end)
    bind(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sliding = false end
    end)
    set(default)
end

local function statusLine(page, order)
    local c = card(page, 30, order)
    return new("TextLabel", {
        Text = "Status: idle", Font = T.Font, TextSize = 12, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), ZIndex = 6, Parent = c,
    })
end

local function notify(text)
    local n = new("TextLabel", {
        Text = "❄  " .. text, Font = T.Font, TextSize = 13, TextColor3 = T.Text, BackgroundColor3 = T.Panel,
        Size = UDim2.fromOffset(260, 34), Position = UDim2.new(1, 10, 1, -50), ZIndex = 50, Parent = Screen,
    }, { corner(8), stroke(T.Stroke, 1, 0.4) })
    tween(n, 0.25, { Position = UDim2.new(1, -270, 1, -50) })
    task.delay(3, function()
        tween(n, 0.25, { Position = UDim2.new(1, 10, 1, -50) })
        task.wait(0.3); n:Destroy()
    end)
end

---------------------------------------------------------------------
-- Snowfall
---------------------------------------------------------------------
do
    local flakes = {}
    for i = 1, 45 do
        local s = math.random(2, 5)
        local f = new("Frame", {
            Size = UDim2.fromOffset(s, s), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = math.random(20, 70) / 100, BorderSizePixel = 0, ZIndex = 2, Parent = SnowLayer,
        }, { corner(s) })
        flakes[i] = { f = f, x = math.random(), y = math.random(), v = math.random(8, 22) / 1000, sway = math.random() * 6.28 }
    end
    bind(RunService.RenderStepped, function(dt)
        if not Main.Visible then return end
        local t = os.clock()
        for _, k in ipairs(flakes) do
            k.y = k.y + k.v * dt * 6
            if k.y > 1.05 then k.y = -0.05; k.x = math.random() end
            k.f.Position = UDim2.fromScale(k.x + math.sin(t + k.sway) * 0.01, k.y)
        end
    end)
end

---------------------------------------------------------------------
-- Game helpers
---------------------------------------------------------------------
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Framework"):WaitForChild("Network")
    :WaitForChild("Remote"):WaitForChild("RemoteEvent")
local RemoteFn = Remote.Parent:WaitForChild("RemoteFunction") -- request/response calls (e.g. RerollEnchants)

local function serverNow() return workspace:GetServerTimeNow() end

local function getChar()
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.Health > 0 then return hrp, hum end
end

local function giftFolder()
    local ev = workspace:FindFirstChild("Christmas26")
    return ev and ev:FindFirstChild("GiveGifts")
end

-- Cooldowns reported by the server: readyAt[houseName] = server timestamp
local readyAt = {}
local lastResult = {} -- houseName -> os.clock() of the latest GiveGiftsResult
bind(Remote.OnClientEvent, function(name, house, ready)
    if name == "GiveGiftsResult" and type(house) == "string" then
        readyAt[house] = tonumber(ready) or (serverNow() + 15)
        lastResult[house] = os.clock()
    end
end)

local function isReady(house)
    local r = readyAt[house.Name]
    if r and serverNow() < r then return false end
    local bb = house.Root:FindFirstChild("BillboardGui")
    local desc = bb and bb:FindFirstChild("Description")
    if desc and desc.Text:find("^Ready in") then return false end
    return true
end

local function getGiftHouses()
    local out, folder = {}, giftFolder()
    if not folder then return out end
    for _, h in ipairs(folder:GetChildren()) do
        local act = h:FindFirstChild("Activation")
        local root = act and act:FindFirstChild("Root")
        if root then table.insert(out, { Name = h.Name, Root = root }) end
    end
    table.sort(out, function(a, b) return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0) end)
    return out
end

local function countReady()
    local n, houses = 0, getGiftHouses()
    for _, h in ipairs(houses) do if isReady(h) then n = n + 1 end end
    return n, #houses
end

-- Upright CFrame standing exactly in the centre of the ring (ignores the pad's own tilt)
local function standCFrame(root, hrp, hum)
    local p = root.Position + Vector3.new(0, hum.HipHeight + hrp.Size.Y / 2 + 0.05, 0)
    local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
    if look.Magnitude < 0.1 then look = Vector3.new(0, 0, -1) end
    return CFrame.lookAt(p, p + look.Unit)
end

-- Pin the character in place every frame while `pinCF` is set
local pinCF
bind(RunService.Heartbeat, function()
    if not pinCF then return end
    local hrp, hum = getChar()
    if not hrp then return end
    hrp.CFrame = pinCF
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Freefall then
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end)

-- Run generation: bumping it cancels any running loop instantly
Hub.Gen = 0
local function active(gen) return Hub.Alive and Hub.Flags.AutoGifts and Hub.Gen == gen end

-- Wait `t` seconds but bail out immediately when cancelled
local function waitActive(t, gen)
    local t0 = os.clock()
    while os.clock() - t0 < t do
        if not active(gen) then return false end
        task.wait()
    end
    return active(gen)
end

-- Teleport onto a house pad and give gifts; true when the server confirmed it
local function collectHouse(h, gen)
    local hrp, hum = getChar()
    if not (hrp and h.Root:IsDescendantOf(workspace)) then return false end
    local sent = os.clock()
    pinCF = standCFrame(h.Root, hrp, hum)
    hrp.CFrame = pinCF
    if not waitActive(Hub.Flags.HopDelay or 0.3, gen) then pinCF = nil return false end
    -- server only accepts once it has replicated our new position: retry quickly
    for attempt = 1, 12 do
        Remote:FireServer("GiveGifts", h.Name)
        local t0 = os.clock()
        while os.clock() - t0 < 0.35 do
            if not active(gen) then pinCF = nil return false end
            if (lastResult[h.Name] or 0) >= sent then pinCF = nil return true end
            task.wait()
        end
    end
    pinCF = nil
    return false
end

---------------------------------------------------------------------
-- Big winter chest (Peppermint Chest): must stand next to it to claim, 30 min cooldown
---------------------------------------------------------------------
local CHEST_NAME = "Peppermint Chest"
local chestRetryAt = 0
local function getChest()
    local r = workspace:FindFirstChild("Rendered")
    local f = r and r:FindFirstChild("Chests")
    return f and f:FindFirstChild(CHEST_NAME)
end
local function chestLeft()
    local ok, d = pcall(function() return require(ReplicatedStorage.Client.Framework.Services.LocalData):Get() end)
    local cd = ok and d and d.Cooldowns and d.Cooldowns[CHEST_NAME]
    return cd and (cd - serverNow()) or 0
end
local function chestDue()
    return not (Hub.EnchantBusy or Hub.EventBusy or Hub.BPBusy or Hub.IceBusy or Hub.FishBusy) and Hub.Flags.AutoChest and getChest() ~= nil and chestLeft() <= 0 and os.clock() >= chestRetryAt
end

-- keepGoing(): returns false to abort. Returns true when the server put the chest on cooldown.
local function openChest(keepGoing)
    local chest = getChest()
    local hrp, hum = getChar()
    if not (chest and hrp) then return false end
    local front = chest.Position + chest.CFrame.LookVector * 8
    local p = Vector3.new(front.X, chest.Position.Y + hum.HipHeight + hrp.Size.Y / 2 + 0.05, front.Z)
    pinCF = CFrame.lookAt(p, Vector3.new(chest.Position.X, p.Y, chest.Position.Z))
    hrp.CFrame = pinCF
    local t0 = os.clock()
    while os.clock() - t0 < math.max(0.3, Hub.Flags.HopDelay or 0.3) do
        if not keepGoing() then pinCF = nil return false end
        task.wait()
    end
    for _ = 1, 12 do
        Remote:FireServer("ClaimChest", CHEST_NAME, true)
        local t1 = os.clock()
        while os.clock() - t1 < 0.4 do
            if chestLeft() > 0 then
                pinCF = nil
                notify("Opened " .. CHEST_NAME)
                return true
            end
            if not keepGoing() then pinCF = nil return false end
            task.wait()
        end
    end
    pinCF = nil
    chestRetryAt = os.clock() + 30 -- refused (locked?) — don't spam teleports
    return false
end

local startCF
local function stopAuto(status)
    Hub.Gen = Hub.Gen + 1
    pinCF = nil
    if startCF and Hub.Flags.ReturnBack then
        local hrp = getChar(); if hrp then hrp.CFrame = startCF end
    end
    startCF = nil
    if status then status.Text = "Status: stopped" end
end

local function autoLoop(status, gen)
    local hrp = getChar()
    startCF = hrp and hrp.CFrame
    local total = 0
    while active(gen) do
        while (Hub.EnchantBusy or Hub.EventBusy or Hub.BPBusy or Hub.FishBusy) and active(gen) do
            status.Text = Hub.BPBusy and "Status: paused — battle pass quests" or "Status: paused — enchanting pets"
            task.wait(0.5)
        end
        if not active(gen) then break end
        local did = false
        local houses = getGiftHouses()
        if #houses == 0 then
            status.Text = "Status: go to the Christmas world first"
            if not waitActive(1, gen) then break end
        end
        for _, h in ipairs(houses) do
            if not active(gen) then break end
            if chestDue() then
                status.Text = "Status: opening " .. CHEST_NAME
                openChest(function() return active(gen) end)
            end
            if isReady(h) then
                status.Text = ("Status: house %s — collected %d"):format(h.Name, total)
                if collectHouse(h, gen) then total = total + 1 end
                did = true
            end
        end
        if not active(gen) then break end
        if not did and #houses > 0 then
            -- nothing ready: wait for the nearest cooldown
            local nextAt = math.huge
            for _, h in ipairs(houses) do nextAt = math.min(nextAt, readyAt[h.Name] or 0) end
            local left = math.max(0, nextAt - serverNow())
            status.Text = ("Status: waiting %.0fs for cooldown — collected %d"):format(left, total)
            if not waitActive(math.min(left, 0.5) + 0.05, gen) then break end
        end
    end
end

---------------------------------------------------------------------
-- Tabs
---------------------------------------------------------------------
local Xmas = addTab("Christmas", "🎄", 1)
local EggsTab = addTab("Eggs", "🥚", 2)
local EnchantTab = addTab("Enchant", "✨", 3)
local Settings = addTab("Settings", "⚙", 9)

local HousesGroup = group(Xmas, "🎁  Gift Houses", 1)
local ChestGroup = group(Xmas, "🧰  Chests", 9)
local UpgradesGroup = group(Xmas, "⬆  Christmas Upgrades", 3)
local ShopsGroup = group(Xmas, "🛒  Event Shops", 4)
Hub.IceGroup = group(Xmas, "❄  Ice Palace", 0)

local Status = {} -- no status line in Gift Houses (kept as a sink)

toggle(HousesGroup, "Auto Collect Gifts", "Visits every ready house, waits for cooldowns", "AutoGifts", false, 3, function(on)
    if not on then
        stopAuto(Status)
        return
    end
    Hub.Gen = Hub.Gen + 1
    local gen = Hub.Gen
    notify("Auto gifts enabled")
    autoLoop(Status, gen)
end)

slider(HousesGroup, "Hop delay", "HopDelay", 0.1, 10, 0.3, 0.1, 4, "s")
toggle(HousesGroup, "Return To Start Position", "Teleport back when auto collect stops", "ReturnBack", false, 5)

-- Chest
local ChestStatus = {} -- no timer line (kept as a sink)
toggle(ChestGroup, "Auto Open Peppermint Chest", "Tp to chest whenever it is ready", "AutoChest", false, 2)

local chestBusy = false
task.spawn(function()
    while Hub.Alive do
        local chest = getChest()
        local left = chestLeft()
        if not chest then
            ChestStatus.Text = "Peppermint Chest: not found — go to the Christmas world"
        elseif left > 0 then
            ChestStatus.Text = ("Peppermint Chest: ready in %d:%02d"):format(math.floor(left / 60), math.floor(left % 60))
        else
            ChestStatus.Text = "Peppermint Chest: READY"
        end
        -- standalone opener (when auto collect runs, it opens the chest between houses)
        if chestDue() and not Hub.Flags.AutoGifts and not chestBusy then
            chestBusy = true
            local hrp = getChar()
            local back = hrp and hrp.CFrame
            ChestStatus.Text = "Peppermint Chest: opening..."
            openChest(function() return Hub.Alive and Hub.Flags.AutoChest and not Hub.Flags.AutoGifts end)
            local r = getChar()
            if r and back and not Hub.Flags.AutoGifts then r.CFrame = back end
            chestBusy = false
        end
        task.wait(1)
    end
end)

-- Live counter of ready houses
task.spawn(function()
    while Hub.Alive do
        if not Hub.Flags.AutoGifts then
            local r, t = countReady()
            Status.Text = t > 0 and ("Status: idle — %d/%d houses ready"):format(r, t) or "Status: idle — go to the Christmas world"
        end
        task.wait(1)
    end
end)

---------------------------------------------------------------------
-- Saved selections
---------------------------------------------------------------------
local HttpService = game:GetService("HttpService")
-- Settings live in configs (FrostHub/configs/<name>.json). On start everything is off,
-- unless a config is marked for autoload (FrostHub/autoload.txt).
Hub.CfgDir, Hub.AutoloadFile = "FrostHub/configs", "FrostHub/autoload.txt"
function Hub.CfgPath(name) return Hub.CfgDir .. "/" .. name .. ".json" end
function Hub.EnsureDirs()
    pcall(function()
        if not isfolder("FrostHub") then makefolder("FrostHub") end
        if not isfolder(Hub.CfgDir) then makefolder(Hub.CfgDir) end
    end)
end
local saved = {}
pcall(function()
    -- one-time: the old auto-saved selections become a config instead of being applied silently
    local old = "FrostHub/bgsi.json"
    if isfile(old) and not isfile(Hub.CfgPath("old-autosave")) then
        Hub.EnsureDirs()
        writefile(Hub.CfgPath("old-autosave"), readfile(old))
    end
    if isfile(Hub.AutoloadFile) then
        local name = readfile(Hub.AutoloadFile)
        if name ~= "" and isfile(Hub.CfgPath(name)) then
            saved = HttpService:JSONDecode(readfile(Hub.CfgPath(name))) or {}
            Hub.LoadedConfig = name
        end
    end
end)
-- kept for the controls that used to auto-save; configs are written by the Configs section
local function save() Hub.Dirty = true end

-- Compact checkbox row: [✓] title ............ info
local function checkRow(page, title, flag, order)
    local c = card(page, 32, order)
    local box = new("Frame", {
        BackgroundColor3 = T.Panel, Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(0, 10, 0.5, -9), ZIndex = 6, Parent = c,
    }, { corner(5), stroke(T.Stroke, 1, 0.4) })
    local tick = new("TextLabel", {
        Text = "✓", Font = T.FontBold, TextSize = 13, TextColor3 = T.Bg, BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 7, Parent = box,
    })
    new("TextLabel", {
        Text = title, Font = T.Font, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 0),
        Size = UDim2.new(0.55, -36, 1, 0), ZIndex = 6, Parent = c,
    })
    local info = new("TextLabel", {
        Text = "", Font = T.Font, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1, Position = UDim2.new(0.55, 0, 0, 0), Size = UDim2.new(0.45, -10, 1, 0), ZIndex = 6, Parent = c,
    })
    local function set(v, silent)
        Hub.Flags[flag] = v
        tick.Visible = v
        box.BackgroundColor3 = v and T.Accent or T.Panel
        if not silent then save() end
    end
    bind(c.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then set(not Hub.Flags[flag]) end
    end)
    set(saved[flag] == true, true)
    Hub.Register(flag, "check", function(v) set(v == true, true) end)
    return info, set
end

local function smallButtons(page, order, list)
    local row = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 5, Parent = page },
        { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }) })
    for _, b in ipairs(list) do
        local btn = new("TextButton", {
            Text = b[1], Font = T.FontBold, TextSize = 11, TextColor3 = T.Text, AutoButtonColor = true,
            BackgroundColor3 = T.Card, Size = UDim2.fromOffset(90, 22), ZIndex = 6, Parent = row,
        }, { corner(6), stroke(T.Stroke, 1, 0.6) })
        bind(btn.MouseButton1Click, b[2])
    end
end

---------------------------------------------------------------------
-- Player data / formatting
---------------------------------------------------------------------
local LocalData
pcall(function() LocalData = require(ReplicatedStorage.Client.Framework.Services.LocalData) end)
local function getData()
    local ok, d = pcall(function() return LocalData:Get() end)
    return ok and d or nil
end

local function fmt(n)
    n = tonumber(n) or 0
    local units = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
    for _, u in ipairs(units) do
        if n >= u[1] then return (("%.2f"):format(n / u[1]):gsub("%.?0+$", "")) .. u[2] end
    end
    return tostring(math.floor(n))
end

local CURRENCY_ICON = { Gifts = "🎁", Candycanes = "🍬", ShadowShard = "🔷", IceCrystal = "🧊" }

---------------------------------------------------------------------
-- Christmas Upgrades
---------------------------------------------------------------------
local UpgradesData = {}
pcall(function() UpgradesData = require(ReplicatedStorage.Shared.Data.Christmas26Upgrades) end)
local upgradeIds = {}
for id in pairs(UpgradesData) do table.insert(upgradeIds, id) end
table.sort(upgradeIds, function(a, b)
    return (UpgradesData[a].LayoutOrder or 0) < (UpgradesData[b].LayoutOrder or 0)
end)

local function upgradeInfo(id, d)
    local cfg = UpgradesData[id]
    local lvl = d and d.Christmas26Upgrades and d.Christmas26Upgrades[id] or 0
    local nextUp = cfg.Upgrades[lvl + 1]
    return lvl, #cfg.Upgrades, nextUp and nextUp.Cost
end

-- Dropdown: header = title + auto-buy switch, list = upgrades to buy (cheapest first)
local upgradeList, upgradeSummary = dropdown(UpgradesGroup, "🍀  Luck Upgrades", 1, "AutoUpgrades")
local upgradeRows = {}
do
    local sets = {}
    smallButtons(upgradeList, 0, {
        { "Select all", function() for _, s in ipairs(sets) do s(true, true) end save() end },
        { "Clear",      function() for _, s in ipairs(sets) do s(false, true) end save() end },
    })
    for i, id in ipairs(upgradeIds) do
        local info, set = checkRow(upgradeList, UpgradesData[id].Name or id, "Upg:" .. id, i)
        upgradeRows[id] = info
        table.insert(sets, set)
    end
end

local function upgradeTick()
    local d = getData()
    if not d then return end
    -- cheapest selected upgrade first
    local list = {}
    for _, id in ipairs(upgradeIds) do
        local lvl, max, cost = upgradeInfo(id, d)
        if Hub.Flags["Upg:" .. id] and cost then table.insert(list, { id = id, cost = cost }) end
    end
    table.sort(list, function(a, b) return a.cost < b.cost end)
    for _, u in ipairs(list) do
        if not (Hub.Alive and Hub.Flags.AutoUpgrades) then return end
        d = getData()
        if d and (d.Gifts or 0) >= u.cost then
            Remote:FireServer("BuyChristmas26Upgrade", u.id)
            notify(("Bought %s upgrade (%s 🎁)"):format(UpgradesData[u.id].Name or u.id, fmt(u.cost)))
            task.wait(0.6)
        end
    end
end

---------------------------------------------------------------------
-- Christmas Shops
---------------------------------------------------------------------
local ShopsData = {}
pcall(function() ShopsData = require(ReplicatedStorage.Shared.Data.Shops) end)
local SHOPS = {
    { id = "xmasgift-shop", icon = "🎁" },
    { id = "xmas26-shop",   icon = "🍬" },
    { id = "icepalace-shop", icon = "🔷" }, -- Icy Rebirth Shop (merchant in the palace)
}

local function itemName(p)
    local s = p.Name
    if p.Type == "Potion" and p.Level then s = s .. " " .. p.Level end
    if p.Type == "Pet" then s = "[Pet] " .. s end
    if (p.Amount or 1) > 1 then s = s .. " x" .. p.Amount end
    return s
end

local function boughtCount(d, shopId, i)
    local sd = d and d.Shops and d.Shops[shopId]
    local b = sd and sd.Bought
    if not b then return 0 end
    return tonumber(b[i] or b[tostring(i)]) or 0
end


local shopRows = {}    -- every item row: { shop, index, item, info, flag }
local shopSummary = {} -- shopId -> header summary label
local order = 22
for _, shop in ipairs(SHOPS) do
    local cfg = ShopsData[shop.id]
    if cfg and cfg.PermanentItems then
        -- header = shop name (click to expand) + its own auto-buy switch
        local title = shop.icon .. "  " .. (cfg.DisplayName or shop.id)
        local list, summary = dropdown(shop.group or ShopsGroup, title, order, "AutoShop:" .. shop.id); order = order + 1
        shopSummary[shop.id] = summary
        local sets = {}
        smallButtons(list, 0, {
            { "Select all", function() for _, s in ipairs(sets) do s(true, true) end save() end },
            { "Clear",      function() for _, s in ipairs(sets) do s(false, true) end save() end },
        })
        for i, item in ipairs(cfg.PermanentItems) do
            local flag = ("Buy:%s:%d"):format(shop.id, i)
            local info, set = checkRow(list, itemName(item.Product), flag, i)
            table.insert(sets, set)
            table.insert(shopRows, { shop = shop.id, index = i, item = item, info = info, flag = flag })
        end
    end
end

local function shopOn(id) return Hub.Alive and Hub.Flags["AutoShop:" .. id] end

local function shopTick()
    for _, r in ipairs(shopRows) do
        if not Hub.Alive then return end
        if shopOn(r.shop) and Hub.Flags[r.flag] then
            local cur, price = r.item.Cost.Currency, r.item.Cost.Amount
            local got = 0
            -- buy until out of stock / money; "true" = whole remaining stock at once (server rejects if unaffordable)
            for _ = 1, 100 do
                if not (shopOn(r.shop) and Hub.Flags[r.flag]) then break end
                local d = getData()
                local left = (r.item.Stock or math.huge) - boughtCount(d, r.shop, r.index)
                local money = d and d[cur] or 0
                if left <= 0 or money < price then break end
                local all = money >= price * left
                local before = boughtCount(d, r.shop, r.index)
                Remote:FireServer("BuyShopItem", r.shop, r.index, all)
                local t0 = os.clock()
                repeat task.wait(0.1) until boughtCount(getData(), r.shop, r.index) ~= before or os.clock() - t0 > 2
                local now = boughtCount(getData(), r.shop, r.index)
                if now == before then break end -- server refused, try again next tick
                got = got + (now - before)
            end
            if got > 0 then
                notify(("Bought %s ×%d"):format(itemName(r.item.Product), got))
            end
        end
    end
end

-- One worker for both auto-buyers + live labels
task.spawn(function()
    while Hub.Alive do
        local d = getData()
        if d then
            local sel, total = {}, {}
            for _, r in ipairs(shopRows) do
                local left = (r.item.Stock or 0) - boughtCount(d, r.shop, r.index)
                local cost = r.item.Cost
                r.info.Text = ("%s %s  ·  %d/%d left"):format(CURRENCY_ICON[cost.Currency] or "", fmt(cost.Amount), math.max(left, 0), r.item.Stock or 0)
                r.info.TextColor3 = left <= 0 and T.Red or ((d[cost.Currency] or 0) >= cost.Amount and T.Accent or T.SubText)
                total[r.shop] = (total[r.shop] or 0) + 1
                if Hub.Flags[r.flag] then sel[r.shop] = (sel[r.shop] or 0) + 1 end
            end
            for id, lbl in pairs(shopSummary) do
                lbl.Text = ("%d/%d items selected  ·  auto buy %s"):format(sel[id] or 0, total[id] or 0, Hub.Flags["AutoShop:" .. id] and "ON" or "off")
                lbl.TextColor3 = Hub.Flags["AutoShop:" .. id] and T.Accent or T.SubText
            end
            local upSel = 0
            for _, id in ipairs(upgradeIds) do if Hub.Flags["Upg:" .. id] then upSel = upSel + 1 end end
            upgradeSummary.Text = ("%d/%d selected  ·  auto buy %s"):format(upSel, #upgradeIds, Hub.Flags.AutoUpgrades and "ON" or "off")
            upgradeSummary.TextColor3 = Hub.Flags.AutoUpgrades and T.Accent or T.SubText
            for _, id in ipairs(upgradeIds) do
                local lvl, max, cost = upgradeInfo(id, d)
                local info = upgradeRows[id]
                info.Text = cost and ("Lv %d/%d  ·  next 🎁 %s"):format(lvl, max, fmt(cost)) or ("Lv %d/%d  ·  MAX"):format(lvl, max)
                info.TextColor3 = not cost and T.Red or ((d.Gifts or 0) >= cost and T.Accent or T.SubText)
            end
        end
        if Hub.Flags.AutoUpgrades then pcall(upgradeTick) end
        pcall(shopTick)
        task.wait(1)
    end
end)

---------------------------------------------------------------------
-- Eggs
---------------------------------------------------------------------
local EggsData, StatsUtil = {}, nil
pcall(function() EggsData = require(ReplicatedStorage.Shared.Data.Eggs) end)
pcall(function()
    for _, m in ipairs(ReplicatedStorage.Shared:GetDescendants()) do
        if m.Name == "StatsUtil" and m:IsA("ModuleScript") then StatsUtil = require(m) break end
    end
end)

-- The hatchable egg of that name in the current world. The real eggs live in Rendered.Chunker;
-- Rendered.Generic also holds decorative copies (e.g. ~20 "Common Egg" around the spawn), so
-- Chunker wins and, among several, the nearest one is used.
local function eggModel(name)
    local r = workspace:FindFirstChild("Rendered")
    if not (r and name) then return nil end
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    -- there are several folders called "Chunker" (FindFirstChild only sees the first, often empty)
    for _, folder in ipairs({ "Chunker", "Generic" }) do
        local best, bestD
        for _, f in ipairs(r:GetChildren()) do
            if f.Name == folder then
                for _, m in ipairs(f:GetChildren()) do
                    if m.Name == name and m:IsA("Model") then
                        local ok, p = pcall(function() return m:GetPivot().Position end)
                        local dist = (ok and hrp) and (p - hrp.Position).Magnitude or 0
                        if not bestD or dist < bestD then best, bestD = m, dist end
                    end
                end
            end
        end
        if best then return best end
    end
    local aa = Hub.AAModels and Hub.AAModels[name] -- admin eggs may spawn outside Rendered
    if aa and aa.Parent then return aa end
    return nil
end

-- Naughty Egg and Nice Egg share one podium and swap every 2 hours: one entry stands for both
Hub.ROTATING = "Naughty / Nice Egg"
Hub.RotatingEggs = { ["Naughty Egg"] = true, ["Nice Egg"] = true }
function Hub.ResolveEgg(name)
    if name ~= Hub.ROTATING and not Hub.RotatingEggs[name] then return name end
    local naughty, nice = eggModel("Naughty Egg"), eggModel("Nice Egg")
    if naughty and not nice then return "Naughty Egg" end
    if nice and not naughty then return "Nice Egg" end
    -- not in sight: by the clock (only a guess, the podium decides on arrival)
    return math.floor(workspace:GetServerTimeNow() / 7200) % 2 == 1 and "Naughty Egg" or "Nice Egg"
end
-- the egg picked in "Egg to hatch" as a real egg name
function Hub.SelectedEgg() return Hub.ResolveEgg(Hub.Flags["Egg:Selected"]) end

-- The Atlas (Mastery -> Buffs): opens Enchants / Shrines from anywhere, so no trips are needed
do
    local atlasLevel = 24
    pcall(function()
        local M = require(ReplicatedStorage.Shared.Data.Mastery)
        for i, lv in ipairs(M.Upgrades.Buffs.Levels) do
            for _, u in ipairs(lv.Upgrades or {}) do if u.Type == "Atlas" then atlasLevel = i end end
        end
    end)
    function Hub.HasAtlas()
        local ok, d = pcall(function() return require(ReplicatedStorage.Client.Framework.Services.LocalData):Get() end)
        local lv = ok and d and d.MasteryLevels and d.MasteryLevels.Buffs or 0
        return lv >= atlasLevel
    end
    -- pause Auto Hatch, wait for the last hatch to land, run fn, resume
    function Hub.WithHatchPaused(flag, fn)
        Hub[flag] = true
        if Hub.WaitHatchIdle then Hub.WaitHatchIdle() end
        local ok, a, b = pcall(fn)
        Hub[flag] = false
        if not ok then return false, tostring(a) end
        return a, b
    end
end

-- AA (admin abuse) eggs: they spawn now and then; remember any model of one as it appears
Hub.AAModels = {}
do
    local names = {}
    for n, e in pairs(EggsData or {}) do
        -- admin-abuse eggs + timed luck eggs such as "4x Luck Northern Egg"
        if type(e) == "table" and (e.IsAdminEgg or tostring(n):match("^%d+x Luck ")) then names[n] = true end
    end
    Hub.AANames = names
    local function seen(o)
        if names[o.Name] and o:IsA("Model") then Hub.AAModels[o.Name] = o end
    end
    task.spawn(function()
        for _, o in ipairs(workspace:GetDescendants()) do seen(o) end
    end)
    bind(workspace.DescendantAdded, seen)
end
-- egg summoned by players in the Christmas Wonderland (Super Xmas Egg); visible from any world
function Hub.SummonedEgg()
    local s = workspace:FindFirstChild("SummonedEgg")
    if not s then return nil end
    local till = s:GetAttribute("DespawnAt")
    if type(till) == "number" and till <= workspace:GetServerTimeNow() then return nil end
    for _, o in ipairs(s:GetDescendants()) do
        if o.Name == "Title" and o:IsA("TextLabel") then
            local n = o.Text:gsub("!+%s*$", "")
            if EggsData[n] then
                Hub.AANames[n] = true
                return n
            end
        end
    end
end
-- name of an AA egg that is spawned right now and can be paid for (or nil); admin eggs first
function Hub.SpawnedAAEgg()
    local up = {}
    for n in pairs(Hub.AANames) do
        local m = Hub.AAModels[n]
        if m and m.Parent and m:IsDescendantOf(workspace) then up[n] = true end
    end
    -- also catch ones that only show up in the Rendered egg folders
    local r = workspace:FindFirstChild("Rendered")
    if r then
        for _, f in ipairs(r:GetChildren()) do
            if f.Name == "Chunker" or f.Name == "Generic" then
                for _, m in ipairs(f:GetChildren()) do
                    if Hub.AANames[m.Name] then up[m.Name] = true end
                end
            end
        end
    end
    local summoned = Hub.SummonedEgg()
    if summoned then up[summoned] = true end
    local d, best, bestRank = getData(), nil, nil
    for n in pairs(up) do
        local e = EggsData[n]
        local c = e.Cost or {}
        local cur = c.Type == "Currency" and c.Currency
        if not (cur and d) or (d[cur] or 0) >= (c.Amount or 0) then
            local rank = e.IsAdminEgg and 1 or n ~= summoned and 2 or 3
            if not bestRank or rank < bestRank then best, bestRank = n, rank end
        end
    end
    return best
end

local function maxHatch(d)
    local ok, n = pcall(function() return StatsUtil:GetMaxEggHatches(d) end)
    return ok and tonumber(n) or 1
end
local function hatchDuration(d)
    local ok, n = pcall(function() return StatsUtil:GetHatchDuration(d, true) end)
    return ok and tonumber(n) or 1.5
end

-- Searchable dropdown: header shows the current choice, opens a search box + filtered list
local function searchDropdown(page, title, order, getItems, flag, onPick)
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = order, ZIndex = 5, Parent = page,
    }, { new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local head = new("TextButton", {
        Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.Card,
        BackgroundTransparency = 0.15, LayoutOrder = 0, ZIndex = 5, Parent = wrap,
    }, { corner(8), stroke(T.Accent, 1, 0.55) })
    local arrow = new("TextLabel", {
        Text = "▸", Font = T.FontBold, TextSize = 14, TextColor3 = T.Accent, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 14, 1, 0), ZIndex = 6, Parent = head,
    })
    new("TextLabel", {
        Text = title, Font = T.Font, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 5), Size = UDim2.new(1, -40, 0, 14), ZIndex = 6, Parent = head,
    })
    local value = new("TextLabel", {
        Text = "—", Font = T.FontBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 20),
        Size = UDim2.new(1, -40, 0, 18), ZIndex = 6, Parent = head,
    })
    local body = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        Visible = false, LayoutOrder = 1, ZIndex = 5, Parent = wrap,
    }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 12) }) })
    local search = new("TextBox", {
        Text = "", PlaceholderText = "🔍  Search...", Font = T.Font, TextSize = 12, TextColor3 = T.Text,
        PlaceholderColor3 = T.SubText, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = T.Panel, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 0, ZIndex = 6, Parent = body,
    }, { corner(6), stroke(T.Stroke, 1, 0.5), new("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
    local list = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 180), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1, ZIndex = 6, Parent = body,
    }, { new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingRight = UDim.new(0, 5) }) })

    local open = false
    -- items may carry a separate `value` (e.g. a team index); the header shows the item's name
    local function labelFor(v)
        for _, it in ipairs(getItems()) do
            if (it.value == nil and it.name or it.value) == v then return it.name end
        end
        return v ~= nil and tostring(v) or "—"
    end
    local function setValue(v, silent)
        Hub.Flags[flag] = v
        value.Text = labelFor(v)
        if not silent then save() end
        if onPick and v ~= nil then task.spawn(onPick, v) end
    end
    local function rebuild()
        for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local q = search.Text:lower()
        for i, it in ipairs(getItems()) do
            if q == "" or it.name:lower():find(q, 1, true) then
                local itValue = it.value == nil and it.name or it.value
                local sel = Hub.Flags[flag] == itValue
                local b = new("TextButton", {
                    Text = "", AutoButtonColor = true, BackgroundColor3 = sel and T.AccentOn or T.Card,
                    BackgroundTransparency = sel and 0.45 or 0.3, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i, ZIndex = 7, Parent = list,
                }, { corner(6) })
                new("TextLabel", {
                    Text = it.name, Font = T.Font, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0),
                    Size = UDim2.new(0.6, -8, 1, 0), ZIndex = 8, Parent = b,
                })
                new("TextLabel", {
                    Text = it.info or "", Font = T.Font, TextSize = 11, TextColor3 = it.here and T.Accent or T.SubText,
                    TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Position = UDim2.new(0.6, 0, 0, 0),
                    Size = UDim2.new(0.4, -8, 1, 0), ZIndex = 8, Parent = b,
                })
                bind(b.MouseButton1Click, function()
                    setValue(itValue)
                    open = false; body.Visible = false; arrow.Text = "▸"
                end)
            end
        end
    end
    bind(search:GetPropertyChangedSignal("Text"), function() if open then rebuild() end end)
    bind(head.MouseButton1Click, function()
        open = not open
        body.Visible = open
        arrow.Text = open and "▾" or "▸"
        if open then rebuild() end
    end)
    if saved[flag] ~= nil and saved[flag] ~= false then setValue(saved[flag], true) end
    Hub.Register(flag, "value", function(v) setValue(v, true) end)
    -- refresh the header text (names can change, e.g. a renamed team)
    local function refresh() value.Text = labelFor(Hub.Flags[flag]) end
    return setValue, refresh
end

-- Egg list: eggs of the current world first (📍), then everything else alphabetically
local function eggItems()
    local here, other = {}, {}
    for name, e in pairs(EggsData) do
        if type(e) == "table" and e.Cost and not e.IsAdminEgg and name ~= "Nice Egg" then
            local c = e.Cost
            local info = (c.Type == "Currency" and c.Currency) and (fmt(c.Amount) .. " " .. (CURRENCY_ICON[c.Currency] or c.Currency)) or ""
            local m = eggModel(name)
            if Hub.RotatingEggs[name] then
                m = m or eggModel("Nice Egg")
                name = Hub.ROTATING
            end
            local it = { name = name, info = (m and "📍 " or "") .. info, here = m ~= nil }
            table.insert(m and here or other, it)
        end
    end
    table.sort(here, function(a, b) return a.name < b.name end)
    table.sort(other, function(a, b) return a.name < b.name end)
    for _, it in ipairs(other) do table.insert(here, it) end
    return here
end

-- Spot in front of the egg, on the ground, upright
local function eggStandCFrame(m)
    local hrp, hum = getChar()
    if not hrp then return end
    local pivot = m:GetPivot()
    local dir = (hrp.Position - pivot.Position) * Vector3.new(1, 0, 1)
    if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 1) end
    local spot = pivot.Position + dir.Unit * 7
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LP.Character, m }
    params.FilterType = Enum.RaycastFilterType.Exclude
    local hit = workspace:Raycast(spot + Vector3.new(0, 15, 0), Vector3.new(0, -60, 0), params)
    local ground = hit and hit.Position.Y or (pivot.Position.Y - 4)
    local p = Vector3.new(spot.X, ground + hum.HipHeight + hrp.Size.Y / 2 + 0.05, spot.Z)
    return CFrame.lookAt(p, Vector3.new(pivot.Position.X, p.Y, pivot.Position.Z))
end

local function tpToEgg(name)
    local m = name and eggModel(name)
    if not m then notify((name or "Egg") .. " is not in this world"); return false end
    local cf = eggStandCFrame(m)
    local hrp = getChar()
    if not (cf and hrp) then return false end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = cf
    return true
end

local function nearEgg(name, range)
    local m = eggModel(name)
    local hrp = getChar()
    if not (m and hrp) then return false end
    local d = (hrp.Position - m:GetPivot().Position) * Vector3.new(1, 0, 1)
    return d.Magnitude <= (range or 12)
end

-- Hatch animation toggle: swap the client effect's Play with a no-op
local HatchEffect
pcall(function() HatchEffect = require(ReplicatedStorage.Client.Effects.HatchEgg) end)
local origPlay = HatchEffect and HatchEffect.Play
local function setNoAnim(on)
    if not (HatchEffect and origPlay) then return end
    HatchEffect.Play = on and function() end or origPlay
end
Hub.RestoreHatch = function() setNoAnim(false) end

-- Hatch results from the server (used only to pace the loop)
local lastHatch = 0
bind(Remote.OnClientEvent, function(name)
    if name == "HatchEgg" then lastHatch = os.clock() end
end)

-- Exact counter straight from player data
local function openedCount(name)
    local d = getData()
    local opened = d and d.EggsOpened
    if not (opened and name) then return 0 end
    if name == Hub.ROTATING then return (opened["Naughty Egg"] or 0) + (opened["Nice Egg"] or 0) end
    return opened[name] or 0
end

-- Number with thousands separators: 1234567 -> 1,234,567
local function commas(n)
    local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (out:gsub("^,", ""))
end

-- Rate = real growth of EggsOpened[egg], sampled 4x per second while Auto Hatch runs
local rate = { egg = nil, base = 0, startT = 0, samples = {} } -- samples: { {t, count} }
local function rateReset(name)
    rate.egg, rate.base, rate.startT, rate.samples = name, openedCount(name), os.clock(), {}
end
local function rateSample()
    if not rate.egg then return end
    local now, c = os.clock(), openedCount(rate.egg)
    local s = rate.samples
    -- keep only moments when the counter actually changed (hatches arrive in batches)
    if c ~= (s[#s] and s[#s].c or rate.base) then table.insert(s, { t = now, c = c }) end
    while #s > 0 and now - s[1].t > 610 do table.remove(s, 1) end
end
-- opened per second over the last `window` seconds, measured between real counter changes
-- (skips the warm-up before the first hatch and the "steps" of batch hatching)
local function rateOver(window)
    local s = rate.samples
    if #s < 3 then return nil end
    local now, last = os.clock(), s[#s]
    local first = s[#s]
    for i = #s, 1, -1 do
        if now - s[i].t > window then break end
        first = s[i]
    end
    local span = last.t - first.t
    if span < 4 then return nil end
    local perSec = (last.c - first.c) / span
    -- if hatching stalled, let the rate decay instead of freezing at the old value
    local gap = now - last.t
    local typical = span / math.max(1, #s - 1)
    if gap > typical * 3 + 1 then perSec = (last.c - first.c) / (now - first.t) end
    return perSec
end

---------------------------------------------------------------------
-- Pet teams: equip a dedicated team only while hatching
---------------------------------------------------------------------
local function teamName(d, i)
    local t = d and d.Teams and d.Teams[i]
    return (t and t.Name) or ("Team " .. tostring(i))
end
local function teamItems()
    local d, out = getData(), {}
    if not (d and d.Teams) then return out end
    for i, t in ipairs(d.Teams) do
        local pets = type(t.Pets) == "table" and #t.Pets or 0
        table.insert(out, {
            name = ("%d · %s"):format(i, teamName(d, i)), value = i,
            info = (d.TeamEquipped == i and "✓ equipped · " or "") .. pets .. " pets", here = d.TeamEquipped == i,
        })
    end
    return out
end

local prevTeam -- team that was equipped before hatching started
local function equipTeam(i)
    local d = getData()
    if not (d and i and d.Teams and d.Teams[i]) or d.TeamEquipped == i then return true end
    -- the server ignores team swaps while a hatch is still being processed: retry until it sticks
    local t0, lastFire = os.clock(), 0
    repeat
        if os.clock() - lastFire >= 0.5 then
            Remote:FireServer("EquipTeam", i)
            lastFire = os.clock()
        end
        task.wait(0.1)
        d = getData()
    until (d and d.TeamEquipped == i) or os.clock() - t0 > 6
    return d and d.TeamEquipped == i
end
-- One manager for every "use this team while doing X" option.
-- Priority: hatch team (while Auto Hatch) > farm team (while Auto Collect Gifts) > original team.
local function wantedTeam()
    if Hub.BestTeamNow then return Hub.BestTeamNow, "Best pets" end -- battle pass currency quests
    if Hub.FishTeamNow then return Hub.FishTeamNow, "Fishing" end
    if Hub.IceTeamNow then return Hub.IceTeamNow, "Ice farm" end -- Ice Crystal farm
    if Hub.Flags.AutoHatch and Hub.Flags.UseHatchTeam and type(Hub.Flags["Egg:Team"]) == "number" then
        return Hub.Flags["Egg:Team"], "Hatch"
    end
    if Hub.Flags.AutoGifts and Hub.Flags.UseFarmTeam and type(Hub.Flags["Farm:Team"]) == "number" then
        return Hub.Flags["Farm:Team"], "Farm"
    end
end
local teamSyncing = false
local function syncTeam()
    if teamSyncing then return end
    teamSyncing = true
    local ok = pcall(function()
        local want, why = wantedTeam()
        local d = getData()
        if not d then return end
        if want then
            if d.TeamEquipped ~= want then
                if prevTeam == nil then prevTeam = d.TeamEquipped end
                if equipTeam(want) then notify(why .. " team equipped: " .. teamName(d, want)) end
            end
        elseif prevTeam then
            local back = prevTeam
            prevTeam = nil
            if d.TeamEquipped ~= back and equipTeam(back) then notify("Team restored: " .. teamName(d, back)) end
        end
    end)
    teamSyncing = false
    return ok
end
-- keeps the right team on even if something else swaps it
task.spawn(function()
    while Hub.Alive do
        syncTeam()
        task.wait(1)
    end
end)
local function useHatchTeam() syncTeam() end
local function restoreTeam() task.spawn(syncTeam) end

---------------------------------------------------------------------
-- Eggs UI
---------------------------------------------------------------------
local EggGroup = group(EggsTab, "🥚  Egg Hatching", 1)
local TeamGroup = group(EggsTab, "👥  Hatch Team", 2)

searchDropdown(EggGroup, "Egg to hatch  (📍 = in this world)", 1, eggItems, "Egg:Selected")
local EggStatus = statusLine(EggGroup, 2)
local RateLabel = statusLine(EggGroup, 3)
RateLabel.Text = "Rate: —"

Hub.EggGen = 0
local eggProblem -- shown instead of the counter while something blocks hatching
toggle(EggGroup, "Auto Hatch", nil, "AutoHatch", false, 4, function(on)
    Hub.EggGen = Hub.EggGen + 1
    if not on then
        eggProblem = nil
        task.spawn(syncTeam)
        return
    end
    local gen = Hub.EggGen
    local function alive() return Hub.Alive and Hub.Flags.AutoHatch and Hub.EggGen == gen end
    rateReset(Hub.Flags["Egg:Selected"])
    while alive() do
        local name = Hub.SelectedEgg()
        -- Open AA Egg: an admin egg that is spawned right now beats the selected egg
        local aa = Hub.Flags.OpenAAEgg and Hub.SpawnedAAEgg()
        if aa then name = aa end
        Hub.HatchingNow = name
        local egg = name and EggsData[name]
        local d = getData()
        -- a battle pass trip with no job and no return running is stale: it must not block Auto Hatch
        if Hub.BPBusy and not Hub.BPJobRunning and not Hub.BPReturning and os.clock() - (Hub.BPJobEndedAt or 0) > 10 then
            Hub.BPBusy = false
            local G = getgenv and getgenv() or _G
            G.FrostHubTrip = nil
        end
        if not egg then
            eggProblem = "Eggs: pick an egg first"
        elseif not eggModel(name) or (Hub.EggAway and Hub.EggAway(name)) then
            eggProblem = "Eggs: " .. name .. " is not in this world"
            -- fly to the egg's world / island / the event (not while another feature moves the character)
            local busy = Hub.EnchantBusy or Hub.EventBusy or Hub.BPBusy or Hub.IceBusy or Hub.AtlasBusy or Hub.QuestBusy or Hub.PotionBusy or Hub.SellBusy or (Hub.FishBusy and Hub.FishHatch ~= name) or Hub.BubbleBusy or Hub.Flags.AutoGifts or chestBusy
            if not busy and Hub.TravelToEgg and os.clock() >= (Hub.EggTravelAt or 0) then
                Hub.EggTravelAt = os.clock() + 20
                eggProblem = "Eggs: travelling to " .. name
                Hub.TravelToEgg(name)
            end
        elseif not d then
            eggProblem = "Eggs: waiting for data"
        else
            local n = maxHatch(d)
            local c = egg.Cost or {}
            local cur = c.Type == "Currency" and c.Currency
            if cur and (d[cur] or 0) < c.Amount then
                eggProblem = ("Eggs: not enough %s (%s needed)"):format(cur, fmt(c.Amount))
            elseif Hub.EnchantBusy or Hub.EventBusy or Hub.BPBusy or Hub.IceBusy or Hub.AtlasBusy or Hub.QuestBusy or Hub.PotionBusy or Hub.SellBusy or (Hub.FishBusy and Hub.FishHatch ~= name) or Hub.BubbleBusy then
                eggProblem = Hub.BPBusy and "Eggs: paused — battle pass quests"
                    or Hub.BubbleBusy and "Eggs: paused — blowing bubbles for a battle pass quest"
                    or Hub.AtlasBusy and "Eggs: paused — using a shrine (Atlas)"
                    or Hub.QuestBusy and "Eggs: paused — using a rebirth machine"
                    or Hub.EventBusy and "Eggs: paused — Giftsplosion Quest"
                    or Hub.SellBusy and "Eggs: paused — selling fish"
                    or Hub.FishBusy and "Eggs: paused — fishing"
                    or Hub.PotionBusy and "Eggs: paused — using a potion"
                    or Hub.IceBusy and "Eggs: paused — Ice Palace farm / chest"
                    or "Eggs: paused — enchanting pets"
            elseif not nearEgg(name) then
                if Hub.Flags.AutoGifts or chestBusy then
                    eggProblem = "Eggs: paused — character busy (gifts/chest)"
                else
                    tpToEgg(name)
                    task.wait(0.4)
                end
            else
                eggProblem = nil
                useHatchTeam() -- keeps the hatch team on even if something swapped it
                if not alive() then break end
                if cur then n = math.max(1, math.min(n, math.floor((d[cur] or 0) / c.Amount))) end
                local sent = os.clock()
                Remote:FireServer("HatchEgg", name, n)
                -- wait for the result (or a short timeout), then respect the hatch duration
                while alive() and lastHatch < sent and os.clock() - sent < 3 do task.wait() end
                local wait = Hub.Flags.NoHatchAnim and 0.15 or hatchDuration(d)
                local t0 = os.clock()
                while alive() and os.clock() - t0 < wait do task.wait() end
            end
        end
        if alive() then task.wait(0.1) end
    end
end)
button(EggGroup, "Teleport To Egg", "Stand right next to the selected egg", 5, function()
    tpToEgg(Hub.SelectedEgg())
end)
toggle(EggGroup, "Disable Hatch Animation", "Skips the egg opening cutscene", "NoHatchAnim", false, 6, setNoAnim)
toggle(EggGroup, "Open AA Egg", "While an AA, x Luck or Super Xmas egg is spawned", "OpenAAEgg", false, 7)

-- Team group
local _, refreshTeam = searchDropdown(TeamGroup, "Team used while hatching", 1, teamItems, "Egg:Team")
toggle(TeamGroup, "Use Hatch Team", "Equips this team during Auto Hatch, puts the old one back after", "UseHatchTeam", false, 2, function(on)
    task.spawn(syncTeam)
end)
local TeamStatus = statusLine(TeamGroup, 3)
Hub.RestoreTeam = function()
    local back = prevTeam
    prevTeam = nil
    if back then equipTeam(back) end
end

-- Fast sampler (4x/s) so the rate follows the real counter closely
task.spawn(function()
    while Hub.Alive do
        if Hub.Flags.AutoHatch then
            if rate.egg ~= Hub.Flags["Egg:Selected"] then rateReset(Hub.Flags["Egg:Selected"]) end
            rateSample()
        end
        task.wait(0.25)
    end
end)

task.spawn(function()
    while Hub.Alive do
        local d = getData()
        local name = Hub.SelectedEgg()
        if Hub.Flags.AutoHatch and Hub.HatchingNow and Hub.AANames[Hub.HatchingNow] then name = Hub.HatchingNow end
        -- status: only the exact number of this egg opened (or what blocks hatching)
        if Hub.Flags.AutoHatch and eggProblem then
            EggStatus.Text = eggProblem
        elseif name and EggsData[name] then
            EggStatus.Text = ("Eggs: %s — %s opened%s"):format(name, commas(openedCount(name)),
                eggModel(name) and "" or "  (not in this world)")
        else
            EggStatus.Text = "Eggs: pick an egg"
        end

        -- rate: exact delta of the counter; "/min" = real last 60 s, "/hour" = last 10 min scaled
        local run = rate.egg and (openedCount(rate.egg) - rate.base) or 0
        local elapsed = rate.egg and (os.clock() - rate.startT) or 0
        if Hub.Flags.AutoHatch then
            local perMin, perHour = rateOver(60), rateOver(600)
            if perMin then
                RateLabel.Text = ("Rate:  ⏱ %s%s / min   ·   %s / hour   ·   +%s this run"):format(
                    elapsed < 60 and "~" or "", commas(perMin * 60), commas((perHour or perMin) * 3600), commas(run))
            else
                RateLabel.Text = ("Rate: measuring...   ·   +%s this run"):format(commas(run))
            end
        else
            RateLabel.Text = run > 0 and ("Rate: stopped   ·   +%s last run"):format(commas(run)) or "Rate: —"
        end

        if d then
            refreshTeam()
            TeamStatus.Text = ("Equipped now: %s%s"):format(teamName(d, d.TeamEquipped or 1),
                prevTeam and ("   (will restore %s)"):format(teamName(d, prevTeam)) or "")
        end
        task.wait(0.5)
    end
end)

---------------------------------------------------------------------
-- Christmas: farm team (equipped while Auto Collect Gifts runs)
---------------------------------------------------------------------
searchDropdown(HousesGroup, "Team used while farming gifts / candycanes", 6, teamItems, "Farm:Team")
toggle(HousesGroup, "Use Farm Team", "Equips this team during Auto Collect, puts the old one back after", "UseFarmTeam", false, 7, function()
    task.spawn(syncTeam)
end)

---------------------------------------------------------------------
-- Enchant: travel to The Void island and reroll pets whose wanted enchant ran out
---------------------------------------------------------------------
local EnchantsData, EnchantUtil = {}, nil
pcall(function() EnchantsData = require(ReplicatedStorage.Shared.Data.Enchants) end)
pcall(function() EnchantUtil = require(ReplicatedStorage.Shared.Utils.EnchantUtil) end)

local OVERWORLD_SPAWN = "Workspace.Worlds.The Overworld.FastTravel.Spawn" -- world switch (what the map uses)
local VOID_SPAWN = "Workspace.Worlds.The Overworld.Islands.The Void.Island.Portal.Spawn"
local EVENT_SPAWN = "Workspace.Christmas26.Spawn"

local function pathPart(path)
    local cur = game
    for seg in path:gsub("^Workspace", "workspace"):gmatch("[^%.]+") do
        if seg == "workspace" then cur = workspace else cur = cur and cur:FindFirstChild(seg) end
        if not cur then return nil end
    end
    return cur
end
-- Fire a server teleport and wait until the character is actually there.
-- `target` = function returning the part to be near (island portals don't exist on the client)
local function travel(path, target, radius, timeout)
    target = target or function() return pathPart(path) end
    local hrp0 = getChar()
    local from = hrp0 and hrp0.Position
    local t0, fired = os.clock(), os.clock()
    Remote:FireServer("Teleport", path)
    while os.clock() - t0 < (timeout or 15) do
        task.wait(0.25)
        if os.clock() - fired > 3 then Remote:FireServer("Teleport", path); fired = os.clock() end
        local part, hrp = target(), getChar()
        if part and hrp and (hrp.Position - part.Position).Magnitude < (radius or 60)
            and (not from or (hrp.Position - from).Magnitude > 5) then
            task.wait(0.6) -- let the area stream in
            return true
        end
    end
    return false
end

local function enchanterRoot()
    local w = workspace:FindFirstChild("Worlds")
    local i = w and w:FindFirstChild("The Overworld")
    i = i and i:FindFirstChild("Islands")
    i = i and i:FindFirstChild("The Void")
    i = i and i:FindFirstChild("Island")
    return i and i:FindFirstChild("EnchanterRoot")
end

local function enchantName(id)
    local e = EnchantsData[id]
    return (e and e.DisplayName) or id
end
local function wantedSet()
    local set, any = {}, false
    for id in pairs(EnchantsData) do
        if Hub.Flags["Ench:" .. id] then set[id] = true; any = true end
    end
    return set, any
end
local function enchantLimit(id, petName)
    local ok, v = pcall(function() return EnchantUtil:GetMetadata(id, petName) end)
    return ok and tonumber(v) or nil
end

local PetsData = {}
pcall(function() PetsData = require(ReplicatedStorage.Shared.Data.Pets) end)

-- Everything that decides which enchants a pet can have:
--   rarity/tier (secret-only & special enchants), Super (only super-* enchants), Shiny (2 slots)
local function petProfile(d, p)
    local info = PetsData[p.Name] or {}
    local slots = 1
    pcall(function() slots = EnchantUtil:GetMaxEnchantSlots(p) end)
    local possible, okP = {}, false
    pcall(function()
        for _, id in pairs(EnchantUtil:GetPossibleEnchants(d, p.Name, p.Super == true)) do possible[id] = true end
        okP = true
    end)
    local tags = { (info.Rarity or "?") .. ((info.Rarity == "Legendary" and (info.Tier or 1) >= 3) and " T3" or "") }
    if p.Super then table.insert(tags, "Super") end
    if p.Shiny then table.insert(tags, "Shiny") end
    if info.Void then table.insert(tags, "Void") elseif info.Infinity then table.insert(tags, "Infinity")
    elseif info.Celestial then table.insert(tags, "Celestial") end
    table.insert(tags, slots .. (slots == 1 and " slot" or " slots"))
    return {
        slots = slots, possible = possible, knowsPossible = okP,
        secret = info.Rarity == "Secret", label = table.concat(tags, " · "),
    }
end

-- wanted ∩ possible for this pet (enchant types differ per pet type)
local function targetsFor(prof, wanted)
    local t, n = {}, 0
    for id in pairs(wanted) do
        if not prof.knowsPossible or prof.possible[id] then t[id] = true; n = n + 1 end
    end
    return t, n
end

-- Slot-by-slot check: which slots hold a wanted enchant that is not used up
local function slotState(p, enchants, targets)
    local threshold = (Hub.Flags.EnchRefresh or 100) / 100
    local good, parts = {}, {}
    for slot, e in pairs(enchants or {}) do
        local isTarget = targets[e.Id]
        local limit = isTarget and enchantLimit(e.Id, p.Name)
        local used = (limit and e.Extra) and (e.Extra / limit) or 0
        local fine = isTarget and used < threshold
        if fine then good[slot] = true end
        table.insert(parts, ("%s%s%s"):format(fine and "" or (isTarget and "⌛" or "·"), enchantName(e.Id),
            limit and (" " .. fmt(math.max(0, limit - (e.Extra or 0))) .. " eggs left") or ""))
    end
    local count = 0
    for _ in pairs(good) do count = count + 1 end
    return good, count, table.concat(parts, " | ")
end

local function teamPets(d, teamIndex)
    local out = {}
    local t = d and d.Teams and d.Teams[teamIndex]
    if not t then return out end
    local byId = {}
    for _, p in ipairs(d.Pets or {}) do byId[p.Id] = p end
    for _, id in ipairs(t.Pets or {}) do
        if byId[id] then table.insert(out, byId[id]) end
    end
    return out
end

-- Returns pets that need work ({pet, prof, targets, goal}) and display lines
local function petsNeedingEnchant()
    local d = getData()
    local wanted, any = wantedSet()
    local team = Hub.Flags["Ench:Team"]
    if not (d and any and type(team) == "number") then return {}, {} end
    local need, lines = {}, {}
    for _, p in ipairs(teamPets(d, team)) do
        local prof = petProfile(d, p)
        local targets, nTargets = targetsFor(prof, wanted)
        local goal = math.min(prof.slots, nTargets) -- fill as many slots as there are possible wanted enchants
        local _, goodCount, text = slotState(p, p.Enchants, targets)
        local head = ("%s [%s]"):format(p.Name, prof.label)
        if goal == 0 then
            table.insert(lines, "🚫 " .. head .. " — none of the wanted enchants can roll on this type")
        elseif goodCount >= goal then
            table.insert(lines, "✅ " .. head .. " — " .. text)
        else
            table.insert(lines, ("❌ %s — %s  (%d/%d slots ok)"):format(head, text ~= "" and text or "no enchants", goodCount, goal))
            table.insert(need, { pet = p, prof = prof, targets = targets, goal = goal })
        end
    end
    return need, lines
end

local CURRENCIES = {
    { name = "Gems", value = "Gems", info = "price depends on rarity" },
    { name = "Shadow Crystals", value = "Shadow Crystals", info = "1 per reroll · secret pets only" },
    { name = "Reroll Orbs", value = "Orbs", info = "1 per slot per reroll" },
}

-- UI
local EnchGroup = group(EnchantTab, "✨  Auto Enchant", 1)
local EnchStatus = {} -- no status line (kept as a sink)

local enchList = dropdown(EnchGroup, "🎯  Wanted enchants", 2)
do
    local ids = {}
    -- super-pet enchants are left out
    for id, e in pairs(EnchantsData) do if type(e) == "table" and not e.IsSuperOnly then table.insert(ids, id) end end
    table.sort(ids, function(a, b) return (EnchantsData[a].LayoutOrder or 0) < (EnchantsData[b].LayoutOrder or 0) end)
    for i, id in ipairs(ids) do
        local e = EnchantsData[id]
        checkRow(enchList, (e.Emoji or "") .. " " .. (e.DisplayName or id), "Ench:" .. id, i)
    end
end
searchDropdown(EnchGroup, "Team whose pets are kept enchanted", 3, teamItems, "Ench:Team")
searchDropdown(EnchGroup, "Pay with  (Shadow Crystals → Gems for non-secret pets)", 4, function() return CURRENCIES end, "Ench:Currency")
slider(EnchGroup, "Re-enchant when used", "EnchRefresh", 50, 100, 100, 5, 5, "%")

local PetList = new("TextLabel", {
    Text = "", Font = T.Font, TextSize = 11, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, BackgroundColor3 = T.Card, BackgroundTransparency = 0.4,
    AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 9, ZIndex = 6, Parent = EnchGroup,
}, { corner(8), new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
    PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }) })

Hub.EnchGen = 0
local enchRolls = 0
local function enchAlive(gen) return Hub.Alive and Hub.Flags.AutoEnchant and Hub.EnchGen == gen end

-- Reroll one pet until `goal` slots hold wanted enchants.
-- With 2 slots and one already good, that slot is locked so only the other one rerolls.
local function rerollPet(job, gen)
    local pet, targets, goal = job.pet, job.targets, job.goal
    local currency = Hub.Flags["Ench:Currency"] or "Gems"
    if currency == "Shadow Crystals" and not job.prof.secret then currency = "Gems" end
    local id, enchants = pet.Id, pet.Enchants
    local maxRolls = Hub.Flags.EnchMaxRolls or 500
    local rolls, errors = 0, 0
    EnchStatus.Text = ("Enchant: %s — starting (%s)"):format(pet.Name, currency)
    while enchAlive(gen) and rolls < maxRolls do
        local good, count = slotState(pet, enchants, targets)
        if count >= goal then
            notify(("%s done after %d rerolls"):format(pet.Name, rolls))
            EnchStatus.Text = ("Enchant: %s done after %d rerolls"):format(pet.Name, rolls)
            return true
        end
        -- a wanted enchant already rolled on a 2-slot pet: lock that slot so it is never rerolled
        local lock
        if job.prof.slots > 1 and count >= 1 then lock = next(good) end
        local okCall, newId, newEnchants = pcall(function()
            return RemoteFn:InvokeServer("RerollEnchants", id, currency, lock)
        end)
        if not okCall then
            errors = errors + 1
            EnchStatus.Text = "Enchant: error — " .. tostring(newId):sub(1, 80)
            if errors >= 5 then return false, "refused" end
            task.wait(0.5)
        elseif newId == "toofast" then
            task.wait(0.1)
        elseif not (newId and newEnchants) then
            EnchStatus.Text = "Enchant: server refused (not enough " .. currency .. "?)"
            return false, "refused"
        else
            errors = 0
            id, enchants = newId, newEnchants
            rolls = rolls + 1
            enchRolls = enchRolls + 1
            local _, nowCount, text = slotState(pet, enchants, targets)
            EnchStatus.Text = ("Enchant: %s — reroll #%d%s → %s"):format(pet.Name, rolls,
                lock and (" (slot " .. lock .. " locked)") or "", text)
            if nowCount > count and nowCount < goal then
                notify(("%s: wanted enchant rolled — locking it"):format(pet.Name))
            end
            task.wait(0.27) -- server cooldown is 0.25 s
        end
    end
    return false, "limit"
end

local function goToEnchanter(keepGoing)
    keepGoing = keepGoing or function() return Hub.Alive end
    local root = enchanterRoot()
    local hrp0 = getChar()
    local already = root and hrp0 and (hrp0.Position - root.Position).Magnitude < 300
    if not already then
        if not (travel(OVERWORLD_SPAWN) and keepGoing() and travel(VOID_SPAWN, enchanterRoot, 300, 20)) then return false end
    end
    root = enchanterRoot()
    local hrp, hum = getChar()
    if not (root and hrp) then return false end
    local p = root.Position + root.CFrame.LookVector * 6
    local y = root.Position.Y + hum.HipHeight + hrp.Size.Y / 2 + 1
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(root.Position.X, y, root.Position.Z))
    task.wait(0.8)
    return true
end

-- Go back exactly where the trip started (only when Auto Hatch needs the character there)
local function returnToStart(startCF)
    local hrp = getChar()
    if not (startCF and hrp) then return end
    local ev = workspace:FindFirstChild("Christmas26")
    local evSpawn = ev and ev:FindFirstChild("Spawn")
    local wasAtEvent = evSpawn and (startCF.Position - evSpawn.Position).Magnitude < 2500
    local root = enchanterRoot()
    local wasAtVoid = root and (startCF.Position - root.Position).Magnitude < 500
    if wasAtEvent then
        travel(EVENT_SPAWN)
    elseif not wasAtVoid then
        travel(OVERWORLD_SPAWN)
    end
    hrp = getChar()
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = startCF
    end
end

local function enchantTrip(gen)
    local need = petsNeedingEnchant()
    if #need == 0 then return end
    if Hub.HasAtlas() then
        -- The Atlas opens the enchanter from anywhere: no trip, Auto Hatch just pauses meanwhile
        EnchStatus.Text = ("Enchant: %d pet(s) need enchants — using the Atlas"):format(#need)
        Hub.WithHatchPaused("EnchantBusy", function()
            for _, job in ipairs(need) do
                if not enchAlive(gen) then break end
                local _, why = rerollPet(job, gen)
                if why == "refused" then break end
            end
        end)
        return
    end
    Hub.EnchantBusy = true
    pinCF = nil
    local hrp = getChar()
    local startCF = hrp and hrp.CFrame
    EnchStatus.Text = ("Enchant: %d pet(s) need enchants — travelling to The Void"):format(#need)
    if goToEnchanter(function() return enchAlive(gen) end) and enchAlive(gen) then
        for _, job in ipairs(need) do
            if not enchAlive(gen) then break end
            local _, why = rerollPet(job, gen)
            if why == "refused" then break end
        end
    else
        EnchStatus.Text = "Enchant: could not reach The Void island"
    end
    if Hub.Alive and Hub.Flags.AutoHatch then
        EnchStatus.Text = "Enchant: going back to the egg"
        returnToStart(startCF)
    end
    Hub.EnchantBusy = false
end

toggle(EnchGroup, "Auto Enchant", "Checks the team every 10 s and goes to enchant when needed", "AutoEnchant", false, 8, function(on)
    Hub.EnchGen = Hub.EnchGen + 1
    if not on then
        Hub.EnchantBusy = false
        EnchStatus.Text = "Enchant: stopped"
        return
    end
    local gen = Hub.EnchGen
    while enchAlive(gen) do
        local _, any = wantedSet()
        if not any then
            EnchStatus.Text = "Enchant: tick the enchants you want"
        elseif type(Hub.Flags["Ench:Team"]) ~= "number" then
            EnchStatus.Text = "Enchant: pick a team"
        else
            local need = petsNeedingEnchant()
            if #need > 0 and Hub.BPBusy then
                EnchStatus.Text = "Enchant: waiting — battle pass quests running"
            elseif #need > 0 then
                enchantTrip(gen)
            else
                EnchStatus.Text = ("Enchant: all pets OK — %d rerolls this session"):format(enchRolls)
            end
        end
        local t0 = os.clock()
        while enchAlive(gen) and os.clock() - t0 < 10 do task.wait(0.25) end
    end
end)
Hub.EnchantDryRun = function() return petsNeedingEnchant() end -- for testing
Hub.EnchantReturnTest = returnToStart                         -- for testing
Hub.EnchantGoTest = goToEnchanter                             -- for testing

task.spawn(function()
    while Hub.Alive do
        local need, lines = petsNeedingEnchant()
        PetList.Text = #lines > 0 and table.concat(lines, "\n") or "Pick wanted enchants and a team to see the pets here."
        if not Hub.Flags.AutoEnchant and #lines > 0 then
            EnchStatus.Text = ("Enchant: %d/%d pets need enchanting"):format(#need, #lines)
        end
        task.wait(2)
    end
end)

---------------------------------------------------------------------
-- Webhook: Discord notifications (account name always hidden as ||spoiler||)
---------------------------------------------------------------------
do -- scoped: keeps the top-level local count under Luau's 200 limit
local WebhookTab = addTab("Webhook", "🔔", 4)

-- Single-line text input that saves on focus lost
local function textInput(page, title, flag, order, placeholder)
    local c = card(page, 56, order)
    new("TextLabel", {
        Text = title, Font = T.FontBold, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 16), ZIndex = 6, Parent = c,
    })
    local box = new("TextBox", {
        Text = type(saved[flag]) == "string" and saved[flag] or "", PlaceholderText = placeholder or "",
        Font = T.Font, TextSize = 12, TextColor3 = T.Text, PlaceholderColor3 = T.SubText, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = T.Panel,
        Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -24, 0, 24), ZIndex = 6, Parent = c,
    }, { corner(6), stroke(T.Stroke, 1, 0.5), new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })
    Hub.Flags[flag] = box.Text
    Hub.Register(flag, "value", function(v)
        box.Text = type(v) == "string" and v or ""
        Hub.Flags[flag] = box.Text
    end)
    bind(box.FocusLost, function()
        box.Text = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
        Hub.Flags[flag] = box.Text
        save()
    end)
    return box
end

-- Toggle whose value survives reloads (stored in the save file)
local function savedToggle(page, text, desc, flag, default, order)
    local initial = saved[flag]
    if initial == nil then initial = default end
    return toggle(page, text, desc, flag, initial == true, order, function() save() end)
end

local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
local HookStatus

local function hookUrl()
    local url = Hub.Flags["Hook:Url"]
    if type(url) ~= "string" then return nil end
    if url:match("^https://discord%.com/api/webhooks/") or url:match("^https://discordapp%.com/api/webhooks/")
        or url:match("^https://ptb%.discord%.com/api/webhooks/") or url:match("^https://canary%.discord%.com/api/webhooks/") then
        return url
    end
    return nil
end
local function pingId()
    local id = Hub.Flags["Hook:UserId"]
    if type(id) == "string" and id:match("^%d+$") and #id >= 15 then return id end
    return nil
end

local COLORS = { info = 0x96D2FF, good = 0x5BE37D, rare = 0xFF4FD8, warn = 0xFFB347 }

-- Queue so several events never hit Discord's rate limit at once
local hookQueue = {}
-- extra (optional): { rawTitle = true, accountLine = false, thumbnail = url, footerIcon = url }
local function sendHook(title, lines, color, fields, extra)
    extra = extra or {}
    local url = hookUrl()
    if not url then
        if HookStatus then HookStatus.Text = "Webhook: paste a valid Discord webhook URL" end
        return false
    end
    local ping = Hub.Flags["Hook:Ping"] and pingId()
    local desc = extra.accountLine == false and "" or ("**Account:** ||" .. LP.Name .. "||")
    if lines and #lines > 0 then desc = (desc ~= "" and (desc .. "\n") or "") .. table.concat(lines, "\n") end
    table.insert(hookQueue, {
        url = url,
        body = {
            content = ping and ("<@" .. ping .. ">") or nil,
            username = "Frost Hub",
            allowed_mentions = { parse = {}, users = ping and { ping } or {} },
            embeds = { {
                title = extra.rawTitle and title or ("❄ " .. title),
                description = desc,
                color = color or COLORS.info,
                fields = fields,
                thumbnail = extra.thumbnail and { url = extra.thumbnail } or nil,
                footer = { text = "Frost Hub " .. (Hub.Version or "") .. " • Bubble Gum Simulator Infinity", icon_url = extra.footerIcon },
                timestamp = DateTime.now():ToIsoDate(),
            } },
        },
    })
    return true
end
Hub.SendHook = sendHook

task.spawn(function()
    while Hub.Alive do
        local job = table.remove(hookQueue, 1)
        if job then
            if not httpRequest then
                if HookStatus then HookStatus.Text = "Webhook: this executor has no request() function" end
            else
                local ok, res = pcall(httpRequest, {
                    Url = job.url, Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode(job.body),
                })
                local code = ok and res and (res.StatusCode or res.Status) or nil
                if HookStatus then
                    if ok and code and code >= 200 and code < 300 then
                        HookStatus.Text = ("Webhook: sent \"%s\" at %s"):format(job.body.embeds[1].title, os.date("%H:%M:%S"))
                    elseif ok and code == 429 then
                        HookStatus.Text = "Webhook: rate limited, retrying..."
                        table.insert(hookQueue, 1, job)
                        task.wait(3)
                    else
                        HookStatus.Text = "Webhook: failed (" .. tostring(code or res) .. ")"
                    end
                end
            end
            task.wait(1.1)
        else
            task.wait(0.3)
        end
    end
end)

-- UI
local HookGroup = group(WebhookTab, "🔔  Discord Webhook", 1)
HookStatus = statusLine(HookGroup, 1)
HookStatus.Text = "Webhook: not configured"
textInput(HookGroup, "Webhook URL", "Hook:Url", 2, "https://discord.com/api/webhooks/...")
textInput(HookGroup, "Discord user ID to ping", "Hook:UserId", 3, "e.g. 123456789012345678")
savedToggle(HookGroup, "Ping User", "Mentions the user ID above in every message", "Hook:Ping", false, 4)
button(HookGroup, "Send Test Message", "Checks the URL, ping and hidden nickname", 5, function()
    if Hub.Flags["Hook:Ping"] and not pingId() then
        HookStatus.Text = "Webhook: user ID must be 15+ digits (Developer Mode → Copy User ID)"
        return
    end
    if sendHook("Test message", { "Webhook is working ✅" }, COLORS.good) then
        HookStatus.Text = "Webhook: sending test..."
    end
end)

local EventsGroup = group(WebhookTab, "📨  Send hatches", 2)
savedToggle(EventsGroup, "Secret Hatches", "Regular secret pets", "Hook:Secret", false, 1)
savedToggle(EventsGroup, "Celestial Hatches", "Celestial secret pets", "Hook:Celestial", false, 2)
savedToggle(EventsGroup, "Void Hatches", "Void secret pets", "Hook:Void", false, 3)
savedToggle(EventsGroup, "Infinity Hatches", "Infinity secret pets", "Hook:Infinity", false, 4)

textInput(EventsGroup, "Min rarity — only pets rarer than 1 in …", "Hook:MinOdds", 5, "e.g. 10M  (empty = no limit)")
savedToggle(EventsGroup, "Show Value (bgsi.gg)", "Looks the price up on bgsi.gg (skipped if the site is slow)", "Hook:Value", false, 6)

-- Every secret pet belongs to exactly one of these kinds
local KINDS = {
    Void = { flag = "Hook:Void", emoji = "🌌" },
    Infinity = { flag = "Hook:Infinity", emoji = "♾" },
    Celestial = { flag = "Hook:Celestial", emoji = "🌠" },
    Secret = { flag = "Hook:Secret", emoji = "🔮" },
}
local function petKind(name)
    local info = name and PetsData[name]
    if not info or info.Rarity ~= "Secret" then return nil end
    if info.Void then return "Void" end
    if info.Infinity then return "Infinity" end
    if info.Celestial then return "Celestial" end
    return "Secret"
end

local PetUtil
pcall(function() PetUtil = require(ReplicatedStorage.Shared.Utils.Stats.PetUtil) end)

-- "10M" / "2.5b" / "1000000" -> number
local SUFFIX = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15 }
local function parseOdds(text)
    if type(text) ~= "string" then return 0 end
    local clean = text:lower():gsub("[%s,]", "")
    local num, suf = clean:match("^([%d%.]+)(%a?)$")
    num = tonumber(num)
    if not num then return 0 end
    return num * (SUFFIX[suf] or 1)
end
local function oddsText(n)
    n = math.floor(n + 0.5)
    local units = { "", "K", "M", "B", "T", "Q" }
    local i = 1
    while n >= 1000 and i < #units do n = n / 1000; i = i + 1 end
    return (("%.2f"):format(n):gsub("%.?0+$", "")) .. units[i]
end

-- Variant colours (as in the original script): shiny mythic / shiny / mythic / normal
local function variantColor(pet)
    if pet.Shiny and pet.Mythic then return 0xFF2155 end
    if pet.Shiny then return 0xE6FC53 end
    if pet.Mythic then return 0xCC46E0 end
    return 0xFFFFFF
end
local function imageUrl(asset)
    local id = type(asset) == "string" and asset:match("%d+")
    return id and ("https://biggamesapi.io/image/" .. id) or nil
end

-- Which egg a pet comes from (first egg whose pool lists it), cached
local eggOfPet = {}
local function eggFor(petName)
    if eggOfPet[petName] ~= nil then return eggOfPet[petName] or nil end
    for eggName, e in pairs(EggsData) do
        if type(e) == "table" and type(e.Pool) == "table" then
            for _, it in pairs(e.Pool) do
                if type(it) == "table" and type(it.Item) == "table" and it.Item.Name == petName then
                    eggOfPet[petName] = { name = eggName, image = e.Image }
                    return eggOfPet[petName]
                end
            end
        end
    end
    eggOfPet[petName] = false
    return nil
end

-- bgsi.gg value lookup with a hard timeout (the site is sometimes very slow)
local function lookupValue(pet, timeout)
    local idx = (pet.Shiny and pet.Mythic) and 3 or (pet.Shiny and 4) or (pet.Mythic and 1) or 2
    local slug = pet.Name:lower():gsub("^%s+", ""):gsub("%s+$", ""):gsub(" ", "-")
    local result, done = nil, false
    task.spawn(function()
        local ok, body = pcall(function() return game:HttpGet("https://www.bgsi.gg/api/items/" .. slug) end)
        if ok and type(body) == "string" and #body > 0 then
            local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
            local v = ok2 and type(data) == "table" and data.pet and data.pet.allVariants and data.pet.allVariants[idx]
            result = v and v.value
        end
        done = true
    end)
    local t0 = os.clock()
    while not done and os.clock() - t0 < (timeout or 6) do task.wait(0.1) end
    return result
end

local function existsCount(fullName)
    local ok, n = pcall(function() return RemoteFn:InvokeServer("GetExisting", fullName) end)
    return ok and n or nil
end

local function hatchHook(entry, eggHint, source)
    local pet = type(entry) == "table" and (type(entry.Pet) == "table" and entry.Pet or entry) or { Name = entry }
    if type(pet.Name) ~= "string" then return end
    local kind = petKind(pet.Name)
    local k = kind and KINDS[kind]
    if not (k and Hub.Flags[k.flag]) then return end

    local fullName = pet.Name
    pcall(function() fullName = PetUtil:GetName(pet) end)
    local chance
    pcall(function() chance = PetUtil:GetChance(pet) end)
    local odds = (chance and chance > 0) and (100 / chance) or nil
    local minOdds = parseOdds(Hub.Flags["Hook:MinOdds"])
    -- the odds filter is for hatches; secrets from the battle pass / machines / trades always go out
    if not source and minOdds > 0 and (not odds or odds < minOdds) then return end

    local d = getData()
    local egg = eggFor(pet.Name)
    local eggName = egg and egg.name or eggHint
    local lines = {
        ("%s **Type:** %s"):format(k.emoji, kind),
        source and ("📦 **Source:** %s"):format(source) or ("🐣 **Source:** Hatched" .. (eggHint and (" from " .. eggHint) or "")),
        ("🥚 **Total Hatches:** `%s`"):format(d and d.Stats and commas(d.Stats.Hatches or 0) or "?"),
    }
    if eggName and not source then
        table.insert(lines, ("🐣 **%s Hatches:** `%s`"):format(eggName, commas(d and d.EggsOpened and d.EggsOpened[eggName] or 0)))
    end
    local exists = existsCount(fullName)
    table.insert(lines, ("📊 **Exists:** `%s`"):format(exists and commas(exists) or "?"))
    if Hub.Flags["Hook:Value"] then
        local value = lookupValue(pet, 6)
        table.insert(lines, ("💰 **Value:** `%s`"):format(value and (tonumber(value) and commas(value) or tostring(value)) or "?"))
    end

    local images = PetsData[pet.Name] and PetsData[pet.Name].Images or {}
    local imgKey = (pet.Mythic or pet.Shiny) and ((pet.Mythic and "Mythic" or "") .. (pet.Shiny and "Shiny" or "")) or "Normal"
    sendHook(("||%s|| — %s%s"):format(LP.Name, fullName, odds and (" (1/" .. oddsText(odds) .. ")") or ""), lines,
        variantColor(pet), nil, {
            rawTitle = true, accountLine = false,
            thumbnail = imageUrl(images[imgKey] or images.Normal),
            footerIcon = egg and imageUrl(egg.image) or nil,
        })
end
Hub.TestHatchHook = hatchHook -- for testing

-- Every new secret in the inventory is reported, whatever it came from (eggs, battle pass,
-- rebirth machines, codes, trades). Hatches are matched to the HatchEgg event for the egg name.
local recentHatch = {} -- { name, egg, t }
bind(Remote.OnClientEvent, function(name, payload)
    if name ~= "HatchEgg" or type(payload) ~= "table" or type(payload.Pets) ~= "table" then return end
    for _, entry in ipairs(payload.Pets) do
        local pet = type(entry) == "table" and (type(entry.Pet) == "table" and entry.Pet or entry) or { Name = entry }
        if type(pet.Name) == "string" and petKind(pet.Name) then
            table.insert(recentHatch, { name = pet.Name, egg = payload.Name, t = os.clock() })
        end
    end
end)
local function takeHatch(petName)
    for i = #recentHatch, 1, -1 do
        local h = recentHatch[i]
        if os.clock() - h.t > 20 then table.remove(recentHatch, i)
        elseif h.name == petName then table.remove(recentHatch, i); return h end
    end
end
-- pets that arrived in a trade: their Id shows up in TradeHistory (items keep their Ids)
local function cameByTrade(d, id)
    local th = d and d.TradeHistory
    if type(th) ~= "table" then return false end
    local now = serverNow()
    for _, t in pairs(th) do
        if type(t) == "table" then
            for _, side in ipairs({ t.Party0, t.Party1 }) do
                for _, it in ipairs(type(side) == "table" and type(side.Items) == "table" and side.Items or {}) do
                    if type(it) == "table" and it.Id == id then return true end
                end
            end
            -- a trade that just finished: be safe even if the Id isn't listed yet
            if tonumber(t.Timestamp) and now - t.Timestamp < 30 then return true end
        end
    end
    return false
end
local function sourceGuess()
    if Hub.LastMachineUse and os.clock() - Hub.LastMachineUse.t < 20 then return Hub.LastMachineUse.name end
    return "Obtained (battle pass / reward)"
end
task.spawn(function()
    local known, lastCd = nil, {}
    while Hub.Alive do
        local d = getData()
        if d and type(d.Pets) == "table" then
            -- a machine's cooldown moving means it was just used (by the hub or by hand)
            for key, mname in pairs({ NextRebirthMachineUse = "Rebirth Machine", NextAdminRebirthMachineUse = "Admin Rebirth Machine" }) do
                local v = d[key]
                if known and v ~= nil and lastCd[key] ~= nil and v ~= lastCd[key] then Hub.LastMachineUse = { name = mname, t = os.clock() } end
                lastCd[key] = v
            end
            if not known then
                known = {}
                for _, p in pairs(d.Pets) do if p.Id then known[p.Id] = true end end
            else
                for _, p in pairs(d.Pets) do
                    if p.Id and not known[p.Id] then
                        known[p.Id] = true
                        if petKind(p.Name) then
                            local h = takeHatch(p.Name)
                            if h then
                                task.spawn(hatchHook, p, h.egg) -- the value lookup must not block other pets
                            else
                                local src = sourceGuess()
                                task.spawn(function()
                                    task.wait(3) -- the trade history lands a moment after the pets
                                    if cameByTrade(getData(), p.Id) then return end -- traded in: not a new secret
                                    hatchHook(p, nil, src)
                                end)
                            end
                        end
                    end
                end
            end
        end
        task.wait(1)
    end
end)

task.spawn(function()
    task.wait(2)
    if HookStatus.Text == "Webhook: not configured" and hookUrl() then
        HookStatus.Text = "Webhook: ready" .. (Hub.Flags["Hook:Ping"] and pingId() and " · ping on" or "")
    end
end)
end

;(function() -- Battle Pass (own function: the top level is near the 200-locals limit)
---------------------------------------------------------------------
-- Battle Pass (Season): auto-claim tiers + auto-complete hourly / daily challenges.
-- Challenge kinds: hatch a given egg (any world), hatch N pets of a rarity / any egg,
-- blow bubbles, collect Coins / Gems / Tickets (the Map chests, opened remotely).
-- Challenges are rewarded by the server automatically once the progress is full.
---------------------------------------------------------------------
local BPTab = addTab("Battle Pass", "🎟", 5)

local SeasonUtil, QuestUtil, Tutorial
pcall(function() SeasonUtil = require(ReplicatedStorage.Shared.Utils.Stats.SeasonUtil) end)
pcall(function() QuestUtil = require(ReplicatedStorage.Shared.Utils.Stats.QuestUtil) end)
pcall(function() Tutorial = require(ReplicatedStorage.Client.Tutorial) end)
local PickupRemote
pcall(function() PickupRemote = ReplicatedStorage.Remotes.Pickups.CollectPickup end)

local function savedToggle(page, text, desc, flag, default, order, cb)
    local initial = saved[flag]
    if initial == nil then initial = default end
    return toggle(page, text, desc, flag, initial == true, order, function(on) save(); if cb then cb(on) end end)
end
local function clock(sec)
    sec = math.max(0, math.floor(sec))
    return ("%d:%02d:%02d"):format(sec // 3600, (sec % 3600) // 60, sec % 60)
end

-- Where things are ------------------------------------------------------
local WORLD_SPAWN = {
    ["The Overworld"] = "Workspace.Worlds.The Overworld.FastTravel.Spawn",
    ["Minigame Paradise"] = "Workspace.Worlds.Minigame Paradise.FastTravel.Spawn",
    ["Seven Seas"] = "Workspace.Worlds.Seven Seas.Areas.Fisher's Island.IslandTeleport.Spawn",
}
-- Seven Seas eggs carry no island in their data: the area they stand in
local SEA_AREA = {
    ["Icy Egg"] = "Blizzard Hills", ["Vine Egg"] = "Poison Jungle", ["Lava Egg"] = "Infernite Volcano",
    ["Atlantis Egg"] = "Lost Atlantis", ["Classic Egg"] = "Classic Island",
}
local function seaArea(area) return ("Workspace.Worlds.Seven Seas.Areas.%s.IslandTeleport.Spawn"):format(area) end
local function islandPath(world, island) return ("Workspace.Worlds.%s.Islands.%s.Island.Portal.Spawn"):format(world, island) end

-- 1st try: the Overworld hatching zone next to spawn (it has the eggs of every world),
-- then the egg's own world / island
local function eggPaths(name)
    local e = EggsData[name]
    if not (e and e.World) then return {} end
    local list = { WORLD_SPAWN["The Overworld"] }
    if e.World == "Seven Seas" then
        table.insert(list, seaArea(SEA_AREA[name] or "Fisher's Island"))
        for _, a in pairs(SEA_AREA) do if a ~= SEA_AREA[name] then table.insert(list, seaArea(a)) end end
    elseif e.Island then
        table.insert(list, islandPath(e.World, e.Island))
    elseif e.World ~= "The Overworld" then
        table.insert(list, WORLD_SPAWN[e.World])
    end
    return list
end

-- Fire a teleport (again every 3 s: the server drops it while a hatch is in flight) until check() passes
local function go(path, check, timeout, keepGoing)
    local hrp0 = getChar()
    local from = hrp0 and hrp0.Position
    local t0, fired = os.clock(), 0
    while os.clock() - t0 < (timeout or 20) do
        if keepGoing and not keepGoing() then return false end
        if os.clock() - fired > 3 then Remote:FireServer("Teleport", path); fired = os.clock() end
        task.wait(0.25)
        local hrp = getChar()
        local moved = hrp and from and (hrp.Position - from).Magnitude > 30
        if check() and (moved or not from) then task.wait(0.8); return true end
    end
    return check()
end

-- Battle pass data ------------------------------------------------------
local KINDS = { { key = "hourly", name = "Hourly" }, { key = "daily", name = "Daily" } }
local function challenges(d)
    local out = {}
    if not (d and QuestUtil) then return out end
    for _, k in ipairs(KINDS) do
        for i = 1, 3 do
            local id = ("%s-challenge-%d"):format(k.key, i)
            local q = QuestUtil:FindById(d, id)
            local t = q and q.Tasks and q.Tasks[1]
            if t then
                local need = 1
                pcall(function() need = QuestUtil:GetRequirement(t) end)
                local text = t.Type
                pcall(function() text = QuestUtil:FormatTask(t) end)
                local have = q.Progress and q.Progress[1] or 0
                table.insert(out, {
                    id = id, label = ("%s %d"):format(k.name, i), task = t, need = need, have = have,
                    done = q.Claimed == true or have >= need, text = text, sig = id .. "|" .. text,
                })
            end
        end
    end
    return out
end
local function findChallenge(id)
    for _, c in ipairs(challenges(getData())) do if c.id == id then return c end end
end
-- still the same challenge (hourly/daily rerolls keep the id) and not finished yet
local function jobOpen(job)
    if job.testUntil then return os.clock() < job.testUntil, { have = 0 } end -- Hub.BPTest
    local c = findChallenge(job.id)
    return c and c.sig == job.sig and not c.done, c
end

local function tierRequirement(d)
    local s = d and d.Season
    if not (s and SeasonUtil) then return nil end
    local ok, req = pcall(function()
        local cs = SeasonUtil:GetCurrentSeason()
        if s.IsInfinite then return SeasonUtil:GetInfiniteSegment(d, cs, s.Level, true).Requirement end
        return SeasonUtil:GetRequirement(cs, s.Level + 1)
    end)
    return ok and tonumber(req) or nil
end

-- UI ----------------------------------------------------------------------
local PassGroup = group(BPTab, "🎟  Season Pass", 1)
local PassStatus = statusLine(PassGroup, 1)
savedToggle(PassGroup, "Auto Claim Tiers", "Claims every tier as soon as you have the points", "BP:AutoClaim", false, 2)

local QuestGroup = group(BPTab, "📜  Challenges", 2)
local TimerLine = statusLine(QuestGroup, 1)
local QuestLines = {}
for i = 1, 6 do QuestLines[i] = statusLine(QuestGroup, 1 + i) end
local FarmStatus = statusLine(QuestGroup, 8)
FarmStatus.Text = "Farm: off"

local FarmGroup = group(BPTab, "⚙  Quest Farm", 3)
-- Auto Quests: header switch (wired up further down) + which quest types to do
local QuestTypes = {
    { flag = "BP:DoEggs", name = "Egg quests", short = "Eggs" },
    { flag = "BP:DoCoins", name = "Coins quests", short = "Coins" },
    { flag = "BP:DoGems", name = "Gems quests", short = "Gems" },
    { flag = "BP:DoTickets", name = "Tickets quests", short = "Tickets" },
    { flag = "BP:DoBubbles", name = "Bubbles quests", short = "Bubbles" },
}
-- older configs had one "Currency quests" switch / a Tickets-only best-pets switch
if saved["BP:DoCurrency"] and saved["BP:DoCoins"] == nil then
    saved["BP:DoCoins"], saved["BP:DoGems"], saved["BP:DoTickets"] = true, true, true
end
if saved["BP:TicketBest"] and saved["BP:BestPets"] == nil then saved["BP:BestPets"] = true end
local QuestList, QuestSummary, QuestHead = dropdown(FarmGroup, "Auto Quests", 1)
for i, q in ipairs(QuestTypes) do checkRow(QuestList, q.name, q.flag, i) end
task.spawn(function()
    while Hub.Alive do
        local on = {}
        for _, q in ipairs(QuestTypes) do if Hub.Flags[q.flag] then table.insert(on, q.short) end end
        QuestSummary.Text = #on > 0 and table.concat(on, " · ") or "no quest types picked — open to choose"
        task.wait(0.5)
    end
end)
savedToggle(FarmGroup, "Return to start when done", "Always go back (with Auto Hatch / Gifts on it goes back anyway)", "BP:ReturnBack", false, 2)
savedToggle(FarmGroup, "Use Mystery Box for gems", "While the Void Chest is on cooldown", "BP:BoxGems", false, 4)
savedToggle(FarmGroup, "Equip best pets for currency quests", "Equip Best (Coins / Gems / Tickets) on a team your config doesn't use, then puts your team back", "BP:BestPets", false, 3)

-- Jobs ----------------------------------------------------------------------
-- Map chests pay out from anywhere; currency -> chest names (Infinity / Giant: Coins, Void: Gems, Ticket: Tickets)
local CURRENCY_CHESTS = {}
pcall(function()
    for name, c in pairs(require(ReplicatedStorage.Shared.Data.Chests)) do
        local r = c.Reward and c.Reward[1]
        if r and r.Type == "Currency" then
            CURRENCY_CHESTS[r.Currency] = CURRENCY_CHESTS[r.Currency] or {}
            table.insert(CURRENCY_CHESTS[r.Currency], { name = name, amount = r.Amount or 0 })
        end
    end
    for _, l in pairs(CURRENCY_CHESTS) do table.sort(l, function(a, b) return a.amount > b.amount end) end -- best paying first
end)
local chestRefused = {} -- chest name -> os.clock() until which we don't try it again
local function chestCd(d, name) return ((d and d.Cooldowns and d.Cooldowns[name]) or 0) - serverNow() end
-- ready chest for a currency, or nil + seconds until the next one
local function readyChest(d, currency)
    local soon
    for _, c in ipairs(CURRENCY_CHESTS[currency] or {}) do
        local left = math.max(chestCd(d, c.name), (chestRefused[c.name] or 0) - os.clock())
        if left <= 0 then return c.name end
        soon = math.min(soon or left, left)
    end
    return nil, soon
end

-- What should be done for a challenge: { kind = "egg"/"chests"/"boxes"/"bubbles"/"wait"/"skip", ... }
local function plan(c)
    local t = c.task
    if t.Type == "Bubbles" then return { kind = "bubbles" } end
    if t.Type == "Hatch" then
        if t.Egg then return { kind = "egg", egg = t.Egg } end
        if t.Name or t.Shiny or t.Mythic then return { kind = "skip", why = "needs a specific pet" } end
        if Hub.Flags.AutoHatch then return { kind = "wait", why = "progressing via Auto Hatch" } end
        local egg = Hub.SelectedEgg() or "Common Egg"
        return { kind = "egg", egg = egg, anyEgg = true }
    end
    if t.Type == "Collect" and type(t.Item) == "table" and t.Item.Type == "Currency" then
        local cur = t.Item.Currency
        -- only currency picked up from the ground counts (selling bubbles does not)
        if not CURRENCY_CHESTS[cur] or not (cur == "Coins" or cur == "Gems" or cur == "Tickets") then
            return { kind = "skip", why = cur .. " can't be farmed automatically" }
        end
        local d = getData()
        local chest, soon = readyChest(d, cur)
        if chest then return { kind = "chests", currency = cur } end
        if cur == "Gems" and Hub.Flags["BP:BoxGems"] and not Hub.BoxGemsNoCount
            and d and d.Powerups and (d.Powerups["Mystery Box"] or 0) > 0 then
            return { kind = "boxes", currency = cur }
        end
        soon = math.ceil(soon or 0)
        return { kind = "wait", why = ("chest in %d:%02d"):format(soon // 60, soon % 60) }
    end
    return { kind = "skip", why = "unsupported (" .. tostring(t.Type) .. ")" }
end
local function wanted(p)
    if p.kind == "egg" then return Hub.Flags["BP:DoEggs"] end
    if p.kind == "chests" or p.kind == "boxes" then return Hub.Flags["BP:Do" .. p.currency] end
    if p.kind == "bubbles" then return Hub.Flags["BP:DoBubbles"] end
    return false
end

Hub.BPGen = 0
local function bpAlive(gen)
    local ok = Hub.Alive and Hub.Flags["BP:AutoQuests"] and Hub.BPGen == gen
    return ok
end
local skipUntil, skipWhy = {}, {} -- sig -> os.clock() / reason
local doing -- text for the status line

local function waitHatchIdle()
    local t0 = os.clock()
    while os.clock() - lastHatch < 1.2 and os.clock() - t0 < 5 do task.wait(0.1) end
end

-- Hatch until the challenge is complete
local function eggJob(job, gen)
    local name = job.egg
    local egg = EggsData[name]
    if not egg then return false, "unknown egg " .. tostring(name) end
    local c = egg.Cost or {}
    local cur = c.Type == "Currency" and c.Currency
    local d = getData()
    if cur and d and (d[cur] or 0) < (c.Amount or 0) then return false, ("not enough %s for %s"):format(cur, name) end
    -- rarity quests ("hatch N legendary"): Auto Hatch does them as soon as it is on
    local handOff = function() return job.anyEgg and Hub.Flags.AutoHatch end
    if handOff() then return true end
    if (not eggModel(name) or Hub.EggAway(name)) and Hub.TravelToEgg then
        doing = "travelling to " .. name
        waitHatchIdle()
        Hub.TravelToEgg(name)
        if not bpAlive(gen) then return false end
    end
    if not eggModel(name) then
        local reached = false
        for _, path in ipairs(eggPaths(name)) do
            doing = "travelling to " .. name
            waitHatchIdle()
            go(path, function() return eggModel(name) ~= nil end, 20, function() return bpAlive(gen) end)
            if not bpAlive(gen) then return false end
            if eggModel(name) then reached = true break end
        end
        if not reached then return false, "couldn't reach " .. name end
    end
    local open = jobOpen(job)
    while bpAlive(gen) and open do
        if handOff() then return true end
        if Hub.EnchantBusy or Hub.EventBusy then
            doing = Hub.EventBusy and "paused — Giftsplosion Quest" or "paused — enchanting"
            task.wait(0.5)
        elseif not eggModel(name) or Hub.EggAway(name) then
            -- pulled away from the egg (e.g. another feature moved us): go back to it
            doing = "travelling to " .. name
            Hub.BPBusy = true
            if not (Hub.TravelToEgg and Hub.TravelToEgg(name)) then
                local t0 = os.clock()
                while bpAlive(gen) and os.clock() - t0 < 10 do task.wait(0.5) end
                if not eggModel(name) then return false, "couldn't reach " .. name end
            end
        elseif not nearEgg(name) then
            tpToEgg(name)
            task.wait(0.4)
        else
            d = getData()
            local n = maxHatch(d)
            if cur then
                local afford = math.floor((d[cur] or 0) / c.Amount)
                if afford < 1 then return false, ("ran out of %s"):format(cur) end
                n = math.max(1, math.min(n, afford))
            end
            local _, ch = jobOpen(job)
            doing = ("hatching %s — %s / %s"):format(name, commas(ch and ch.have or 0), commas(job.need))
            local sent = os.clock()
            Remote:FireServer("HatchEgg", name, n)
            while bpAlive(gen) and lastHatch < sent and os.clock() - sent < 3 do task.wait() end
            local wait = Hub.Flags.NoHatchAnim and 0.15 or hatchDuration(d)
            local t0 = os.clock()
            while bpAlive(gen) and os.clock() - t0 < wait do task.wait() end
        end
        open = jobOpen(job)
    end
    return true
end

-- Loaded ground pickups (used by the Ice Palace crystal farm)
local function pickupModels()
    local out = {}
    local ok, active = pcall(function() return Tutorial and Tutorial._activePickups end)
    if ok and type(active) == "table" then
        for id, m in pairs(active) do if typeof(m) == "Instance" then out[id] = m end end
    end
    local r = workspace:FindFirstChild("Rendered")
    local f = r and r:FindFirstChild("Pickups")
    if f then for _, m in ipairs(f:GetChildren()) do out[m.Name] = m end end
    return out
end
local function chestJob(job, gen)
    if job.onTick then job.onTick() end
    -- a chest pays by team: without the best team it would burn the cooldown for almost nothing
    if Hub.Flags["BP:BestPets"] and not job.bestOn then return false, "couldn't equip the best " .. job.currency .. " team" end
    while bpAlive(gen) do
        local open, ch = jobOpen(job)
        if not open then return true end
        local name = readyChest(getData(), job.currency)
        if not name then return true end -- all on cooldown: hatching goes on until the next one is ready
        doing = ("opening %s — %s / %s %s"):format(name, fmt(ch.have), fmt(job.need), job.currency)
        local claimed = false
        for _ = 1, 3 do
            Remote:FireServer("ClaimChest", name, true) -- same call as the Map's collect button
            local t0 = os.clock()
            while bpAlive(gen) and os.clock() - t0 < 2 and not claimed do
                task.wait(0.1)
                claimed = chestCd(getData(), name) > 0
            end
            if claimed or not bpAlive(gen) then break end
        end
        if claimed then
            local t0 = os.clock() -- let the quest progress arrive before deciding on the next chest
            while jobOpen(job) and os.clock() - t0 < 2 do task.wait(0.1) end
        else
            chestRefused[name] = os.clock() + 300 -- locked or refused: try the others, this one in 5 min
        end
    end
    return false
end

-- Currency quests: Equip Best for that currency on a team no feature uses (Equip Best overwrites that team)
Hub.Flags["BP:BestTeam"] = tonumber(saved["BP:BestTeam"])
Hub.Register("BP:BestTeam", "value", function(v) Hub.Flags["BP:BestTeam"] = tonumber(v) end)
local function spareTeam(d)
    local used = { [Hub.Flags["Egg:Team"] or 0] = true, [Hub.Flags["Farm:Team"] or 0] = true, [Hub.Flags["Ench:Team"] or 0] = true }
    used[prevTeam or d.TeamEquipped] = true -- the player's own team
    local last = Hub.Flags["BP:BestTeam"] -- the team picked last time (kept in the config)
    if type(last) == "number" and d.Teams[last] and not used[last] then return last end
    local anyFree
    for i = #d.Teams, 1, -1 do
        if not used[i] then
            local pets = type(d.Teams[i].Pets) == "table" and #d.Teams[i].Pets or 0
            if pets == 0 then return i end -- an empty team first: nothing gets overwritten
            anyFree = anyFree or i
        end
    end
    return anyFree
end
Hub.SpareTeam = spareTeam
-- teams that must never be overwritten by Equip Best: the feature teams and the player's own one
function Hub.TeamInUse(d, i)
    return i == Hub.Flags["Egg:Team"] or i == Hub.Flags["Farm:Team"] or i == Hub.Flags["Ench:Team"]
        or i == Hub.Flags["Ice:Team"] or i == (prevTeam or d.TeamEquipped)
end
local function withBestTeam(job, gen)
    -- checked all through the job, so switching the option on/off mid-quest takes effect right away
    local team, tried
    job.onTick = function()
        if Hub.Flags["BP:BestPets"] and not team and not tried then
            tried = true -- one attempt per job
            local d = getData()
            local t = d and d.Teams and spareTeam(d)
            if not t then return end
            team = t
            Hub.Flags["BP:BestTeam"] = t
            Hub.BestTeamNow = t
            doing = ("equipping best %s pets on team %d"):format(job.currency, t)
            local t0 = os.clock()
            repeat -- the 1 s team keeper may be mid-sync: retry until the team is on
                syncTeam()
                task.wait(0.2)
                d = getData()
            until (d and d.TeamEquipped == t) or os.clock() - t0 > 10 or not bpAlive(gen)
            if d and d.TeamEquipped == t then
                Remote:FireServer("EquipBestPets", job.currency)
                task.wait(1.2)
                job.bestOn = true
            end
        elseif not Hub.Flags["BP:BestPets"] and team then
            team, tried = nil, false
            Hub.BestTeamNow = nil
            task.spawn(syncTeam)
        end
    end
    job.onTick()
    local ok, a, b = pcall(chestJob, job, gen)
    if team then
        Hub.BestTeamNow = nil
        task.spawn(syncTeam)
    end
    if not ok then return false, tostring(a) end
    return a, b
end

-- Trip bookkeeping: remember where we were, pause the other automations, come back after
local trip -- { cf, event = bool, world = name }
local EVENT_SPAWN_PATH = "Workspace.Christmas26.Spawn"
-- Ice Palace / Christmas Wonderland (event areas): the server only lets you in from the portal, so stand on it first
local PALACE_PATH = "Workspace.IcePalace.Return.Spawn"
Hub.Areas = {
    palace = { folder = "IcePalace", portal = "IcePalacePortal", path = PALACE_PATH },
    wonderland = { folder = "ChristmasWonderland", portal = "ChristmasWonderlandPortal", path = "Workspace.ChristmasWonderland.Return.Spawn" },
}
function Hub.InArea(id)
    local hrp = getChar()
    local f = workspace:FindFirstChild(Hub.Areas[id].folder)
    local sp = f and f:FindFirstChild("Return") and f.Return:FindFirstChild("Spawn")
    return hrp and sp and (hrp.Position - sp.Position).Magnitude < 800 or false
end
function Hub.InPalace() return Hub.InArea("palace") end
function Hub.GoArea(id, check)
    local inside = function() return Hub.InArea(id) end
    check = check or inside
    if inside() then return check() end
    local ev = workspace:FindFirstChild("Christmas26")
    local portal = ev and ev:FindFirstChild(Hub.Areas[id].portal)
    local root = portal and portal:FindFirstChild("Root")
    if not root then return false end
    local t0 = os.clock()
    while os.clock() - t0 < 25 do
        local hrp = getChar()
        if hrp and (hrp.Position - root.Position).Magnitude > 1500 then
            go(EVENT_SPAWN_PATH, function()
                local h = getChar()
                return h and (h.Position - root.Position).Magnitude < 1500
            end, 12)
        end
        hrp = getChar()
        if hrp and (hrp.Position - root.Position).Magnitude < 1500 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = root.CFrame + Vector3.new(0, 3, 0)
            task.wait(0.3)
            Remote:FireServer("Teleport", Hub.Areas[id].path)
        end
        local t1 = os.clock()
        while os.clock() - t1 < 3 and not inside() do task.wait(0.25) end
        if inside() then
            local t2 = os.clock()
            while os.clock() - t2 < 5 and not check() do task.wait(0.25) end
            return check()
        end
    end
    return false
end
function Hub.GoPalace(check) return Hub.GoArea("palace", check) end
local function currentPlace()
    local hrp = getChar()
    if not hrp then return nil end
    if Hub.InPalace() then return { cf = hrp.CFrame, palace = true } end
    if Hub.InArea("wonderland") then return { cf = hrp.CFrame, wonderland = true } end
    local ev = workspace:FindFirstChild("Christmas26")
    local evSpawn = ev and ev:FindFirstChild("Spawn")
    if evSpawn and (hrp.Position - evSpawn.Position).Magnitude < 2500 then return { cf = hrp.CFrame, event = true } end
    local world = "The Overworld"
    pcall(function()
        for _, m in ipairs(ReplicatedStorage.Shared:GetDescendants()) do
            if m.Name == "WorldUtil" and m:IsA("ModuleScript") then world = require(m):GetPlayerWorld(LP) break end
        end
    end)
    return { cf = hrp.CFrame, world = world }
end
-- the trip start survives a hub restart mid-trip (otherwise the new hub would treat the
-- farm spot as "home" and never come back)
local G = getgenv and getgenv() or _G
local function startTrip()
    if trip then return end
    local kept = G.FrostHubTrip
    if type(kept) == "table" and kept.cf and os.clock() - (kept.at or 0) < 3600 then
        trip = kept
    else
        trip = currentPlace() or {}
        trip.at = os.clock()
        G.FrostHubTrip = trip
    end
    Hub.BPBusy = true
    pinCF = nil
    waitHatchIdle()
end
local function endTrip()
    if not trip then return end
    local back = trip
    trip = nil
    G.FrostHubTrip = nil
    Hub.BPReturning = true -- still busy while flying back
    -- Auto Hatch / Auto Gifts only work at the start spot, so always go back for them
    local should = Hub.Flags["BP:ReturnBack"] or Hub.Flags.AutoHatch or Hub.Flags.AutoGifts
    if should then
        doing = "going back"
        Hub.ReturnTo(back)
    end
    -- Auto Hatch: make sure the hatch egg is actually reachable from where we ended up
    local egg = Hub.Flags.AutoHatch and Hub.SelectedEgg()
    if egg then
        doing = "going back to " .. egg
        if not eggModel(egg) or Hub.EggAway(egg) then Hub.TravelToEgg(egg) end
        egg = Hub.SelectedEgg()
        if eggModel(egg) then task.wait(0.3); tpToEgg(egg) end
    end
    Hub.BPBusy = false
    Hub.BPReturning = false
end

-- Teleport back to a place remembered by currentPlace() (palace / event / world spawn, then the exact spot)
function Hub.ReturnTo(back)
    local hrp = getChar()
    if back and back.cf and hrp and (hrp.Position - back.cf.Position).Magnitude > 20 then
        local near = function()
            local h = getChar()
            return h and (h.Position - back.cf.Position).Magnitude < 1500
        end
        -- try the remembered place first, then the event; never jump to coordinates of another world
        if back.palace then
            Hub.GoPalace(near)
        elseif back.wonderland then
            Hub.GoArea("wonderland", near)
        else
            local paths = { back.event and EVENT_SPAWN_PATH or WORLD_SPAWN[back.world or "The Overworld"] }
            if not back.event then table.insert(paths, EVENT_SPAWN_PATH) end
            for _, path in ipairs(paths) do
                if near() then break end
                if path then go(path, near, 15) end
            end
        end
        hrp = getChar()
        if hrp and near() then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = back.cf
        end
    end
end
Hub.CurrentPlace = currentPlace

-- Go wherever the egg stands: event eggs (no world in their data) at the event,
-- others at their island / world (the Overworld hatching zone is tried too)
-- egg -> "palace": hatched in the Ice Palace (Northern Egg also stands at the event, but goes there; Glacial Egg)
-- "wonderland": Naughty / Nice Egg and the summoned Super Xmas Egg
Hub.EggPlace = Hub.EggPlace or {
    ["Northern Egg"] = "palace", ["Glacial Egg"] = "palace",
    ["Naughty Egg"] = "wonderland", ["Nice Egg"] = "wonderland", ["Super Xmas Egg"] = "wonderland",
}
-- the egg is in this world, but not where it should be hatched
function Hub.EggAway(egg)
    local place = Hub.EggPlace[egg]
    return place ~= nil and not Hub.InArea(place)
end
function Hub.TravelToEgg(egg)
    local e = EggsData[egg]
    local found = function()
        if Hub.RotatingEggs[egg] then return eggModel("Naughty Egg") ~= nil or eggModel("Nice Egg") ~= nil end
        return eggModel(egg) ~= nil
    end
    local paths = {}
    if Hub.EggPlace[egg] == "wonderland" then
        -- nowhere else to look for it
        if not Hub.GoArea("wonderland", found) or not eggModel(egg) then return false end
        task.wait(0.3)
        tpToEgg(egg)
        return true
    end
    if Hub.EggPlace[egg] == "palace" then table.insert(paths, PALACE_PATH) end
    if not (e and e.World) then table.insert(paths, EVENT_SPAWN_PATH) end
    local own = eggPaths(egg)
    -- the egg's own island / world first, then the other islands, the hatching zone (own[1]) last
    for i = 2, #own do table.insert(paths, own[i]) end
    if own[1] then table.insert(paths, own[1]) end
    if e and e.World then table.insert(paths, EVENT_SPAWN_PATH) end
    if not (e and e.World) and Hub.EggPlace[egg] ~= "palace" then table.insert(paths, PALACE_PATH) end
    for _, path in ipairs(paths) do
        if found() and not Hub.EggAway(egg) then break end
        if path == PALACE_PATH then
            if Hub.GoPalace(found) then Hub.EggPlace[egg] = "palace" end
        else
            go(path, found, 12)
        end
    end
    if eggModel(egg) then
        task.wait(0.3)
        tpToEgg(egg)
        return true
    end
    return false
end

-- Gems quests with Mystery Boxes: spawn boxes where we stand and hit them (no travel).
-- If the quest doesn't move, box gems don't count: rely on the Void Chest for the session.
local function boxJob(job, gen)
    local PI
    pcall(function() PI = require(ReplicatedStorage.Client.Effects.PhysicalItem) end)
    if not PI then Hub.BoxGemsNoCount = true return true end
    local lastHave, movedAt = nil, os.clock()
    while bpAlive(gen) do
        local open, ch = jobOpen(job)
        if not open then return true end
        if ch.have ~= lastHave then lastHave, movedAt = ch.have, os.clock() end
        if os.clock() - movedAt > 25 then
            Hub.BoxGemsNoCount = true
            notify("Mystery Box gems don't count for this quest — using the Void Chest only")
            return true
        end
        local d = getData()
        local boxes = d and d.Powerups and d.Powerups["Mystery Box"] or 0
        local active = PI:GetActiveObjects("Gift")
        if active == 0 then
            if boxes < 1 then return true end
            Remote:FireServer("UseGift", "Mystery Box", math.min(boxes, 50))
            local t0 = os.clock()
            while PI:GetActiveObjects("Gift") == 0 and os.clock() - t0 < 3 do task.wait(0.05) end
        end
        for _, v in PI:GetActiveGifts() do pcall(function() v:Hit() end) end
        doing = ("opening Mystery Boxes — %s / %s Gems (%s boxes left)"):format(fmt(ch.have), fmt(job.need), fmt(boxes))
        task.wait(0.15)
    end
    return true
end

local RUN = { egg = eggJob, chests = withBestTeam, boxes = boxJob }

makeSwitch(QuestHead, "BP:AutoQuests", false, function(on)
    Hub.BPGen = Hub.BPGen + 1
    if not on then
        doing = nil
        task.spawn(endTrip)
        return
    end
    local gen = Hub.BPGen
    skipUntil, skipWhy = {}, {}
    while bpAlive(gen) do
        local job
        for _, c in ipairs(challenges(getData())) do
            if not c.done then
                local p = plan(c)
                if RUN[p.kind] and wanted(p) and os.clock() >= (skipUntil[c.sig] or 0) then
                    p.id, p.sig, p.need, p.label = c.id, c.sig, c.need, c.label
                    job = p
                    break
                end
            end
        end
        if job and not Hub.EnchantBusy and not Hub.EventBusy then
            Hub.BPJobRunning = true -- before startTrip: it waits for the last hatch, Auto Hatch must not see a stale BPBusy
            startTrip()
            local fine, ok, why = pcall(RUN[job.kind], job, gen)
            Hub.BPJobRunning, Hub.BPJobEndedAt = false, os.clock()
            if not fine then ok, why = false, "error: " .. tostring(ok) end
            if bpAlive(gen) and not ok then
                skipUntil[job.sig] = os.clock() + 300
                skipWhy[job.sig] = why or "failed"
                notify(("BP %s: %s — retry in 5 min"):format(job.label, why or "failed"))
            end
        else
            if trip then endTrip() end
            if not trip and Hub.BPBusy then Hub.BPBusy = false end -- nothing running: never keep Auto Hatch blocked
            doing = Hub.EnchantBusy and "waiting — enchanting" or nil
            local t0 = os.clock()
            while bpAlive(gen) and os.clock() - t0 < 5 do task.wait(0.25) end
        end
    end
end)

-- Bubbles never need travel: blow in the background while a bubble challenge is open
task.spawn(function()
    while Hub.Alive do
        local busy = false
        if Hub.Flags["BP:AutoQuests"] and Hub.Flags["BP:DoBubbles"] then
            for _, c in ipairs(challenges(getData())) do
                if not c.done and c.task.Type == "Bubbles" then busy = true break end
            end
        end
        if busy then
            -- blowing while eggs hatch conflicts: pause Auto Hatch and let the last hatch finish first
            if not Hub.BubbleBusy then Hub.BubbleBusy = true; waitHatchIdle() end
            Remote:FireServer("BlowBubble")
            task.wait(0.1)
        else
            Hub.BubbleBusy = false
            task.wait(1)
        end
    end
end)

-- Tier claiming + status
task.spawn(function()
    local lastClaim, claimLevel, seenLevel = 0, nil, nil
    while Hub.Alive do
        local d = getData()
        local s = d and d.Season
        if s then
            local req = tierRequirement(d)
            PassStatus.Text = ("Tier %d%s — %s points%s"):format(s.Level, s.IsInfinite and " (∞)" or "",
                commas(s.Points or 0), req and req > 0 and (" · next tier at " .. commas(req)) or " · next tier is free")
            -- claim right away after a level-up (chains of free tiers), otherwise retry at most every 15 s
            if Hub.Flags["BP:AutoClaim"] and (not req or (s.Points or 0) >= req)
                and (claimLevel ~= s.Level or os.clock() - lastClaim > 15) then
                claimLevel, lastClaim = s.Level, os.clock()
                Remote:FireServer("ClaimSeason")
            end
            if seenLevel and s.Level > seenLevel then notify("Battle Pass: tier " .. seenLevel .. " claimed") end
            seenLevel = s.Level

            local now = serverNow()
            local ch = s.Challenges or {}
            TimerLine.Text = ("New hourly in %s · new daily in %s"):format(
                clock(3600 - (now - (ch.Hourly or 0) * 3600)), clock(86400 - (now - (ch.Daily or 0) * 86400)))
            local list = challenges(d)
            for i = 1, 6 do
                local c = list[i]
                local line = QuestLines[i]
                if not c then
                    line.Text = "—"
                else
                    local pct = math.clamp(math.floor(c.have / math.max(1, c.need) * 100), 0, 100)
                    local note = ""
                    if not c.done then
                        local p = plan(c)
                        if skipWhy[c.sig] and os.clock() < (skipUntil[c.sig] or 0) then note = "  ⚠ " .. skipWhy[c.sig]
                        elseif p.kind == "skip" or p.kind == "wait" then note = "  · " .. p.why
                        elseif not wanted(p) then note = "  · off" end
                    end
                    line.Text = ("%s %s: %s — %s%s"):format(c.done and "✅" or "⏳", c.label, c.text, c.done and "done" or (pct .. "%"), note)
                end
            end
            if Hub.Flags["BP:AutoQuests"] then
                local open = 0
                for _, c in ipairs(list) do if not c.done then open = open + 1 end end
                FarmStatus.Text = "Farm: " .. (doing or (open == 0 and "all challenges done — waiting for new ones" or "nothing doable right now"))
            else
                FarmStatus.Text = "Farm: off"
            end
        else
            PassStatus.Text = "Season: waiting for data"
        end
        task.wait(1)
    end
end)
Hub.BPChallenges = function() return challenges(getData()) end -- for testing
-- for testing: run one job for `seconds` as if it were a challenge, then come back
Hub.BPTest = function(job, seconds)
    Hub.BPGen = Hub.BPGen + 1
    local gen = Hub.BPGen
    Hub.Flags["BP:AutoQuests"] = true
    job.testUntil, job.need, job.label = os.clock() + (seconds or 10), 1, "test"
    startTrip()
    local ok, why = RUN[job.kind](job, gen)
    local log = doing
    endTrip()
    Hub.Flags["BP:AutoQuests"] = false
    doing = nil
    return ok, why, log
end
Hub.BPPlan = plan
Hub.PickupModels, Hub.PickupRemote, Hub.WaitHatchIdle = pickupModels, PickupRemote, waitHatchIdle
end)()

;(function() -- Ice Palace (Christmas tab): Ice Crystal farm, Ice Rebirth, rebirth upgrades, Icy Chest
local IceGroup = Hub.IceGroup
local IceStatus, FarmLine = {}, {} -- no status lines in this section (kept as sinks)

local RebUp, RebUtil = {}, nil
pcall(function() RebUp = require(ReplicatedStorage.Shared.Data.IceRebirthUpgrades) end)
pcall(function()
    for _, m in ipairs(ReplicatedStorage.Shared:GetDescendants()) do
        if m.Name == "IceRebirthUtil" and m:IsA("ModuleScript") then RebUtil = require(m) break end
    end
end)
local function rebirthCost(d)
    local ok, c = pcall(function() return RebUtil:GetRebirthCost((d.IceRebirths or 0) + 1) end)
    return ok and tonumber(c) or nil
end

-- Icy Chest: in the palace, claimable every 30 min while standing next to it
local ICY = "Icy Chest"
local icyRetryAt = 0
local function icyChest()
    local r = workspace:FindFirstChild("Rendered")
    local f = r and r:FindFirstChild("Chests")
    return f and f:FindFirstChild(ICY)
end
local function icyLeft(d)
    local cd = d and d.Cooldowns and d.Cooldowns[ICY]
    return cd and (cd - serverNow()) or 0
end
local function icyDue(d)
    return Hub.Flags.IceChest and icyLeft(d) <= 0 and os.clock() >= icyRetryAt
end
local function openIcy()
    local chest = icyChest()
    local hrp, hum = getChar()
    if not (chest and hrp) then icyRetryAt = os.clock() + 30 return false end
    local cpos = chest:IsA("Model") and chest:GetPivot().Position or chest.Position
    local look = chest:IsA("Model") and chest:GetPivot().LookVector or chest.CFrame.LookVector
    local front = cpos + look * 8
    local p = Vector3.new(front.X, cpos.Y + hum.HipHeight + hrp.Size.Y / 2 + 0.05, front.Z)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = CFrame.lookAt(p, Vector3.new(cpos.X, p.Y, cpos.Z))
    task.wait(0.4)
    for _ = 1, 12 do
        Remote:FireServer("ClaimChest", ICY, true)
        local t1 = os.clock()
        while os.clock() - t1 < 0.4 do
            if icyLeft(getData()) > 0 then notify("Opened " .. ICY) return true end
            task.wait()
        end
    end
    icyRetryAt = os.clock() + 60 -- refused: try again later
    return false
end

-- UI ------------------------------------------------------------------------
Hub.IceGen = 0
toggle(IceGroup, "Auto Farm Ice Crystals", "Collect crystal pickups", "IceFarm", false, 1, function(on)
    Hub.IceGen = Hub.IceGen + 1
    local gen = Hub.IceGen
    local function alive() return Hub.Alive and Hub.Flags.IceFarm and Hub.IceGen == gen end
    if not on then
        Hub.IceBusy, Hub.IceTeamNow = false, nil
        FarmLine.Text = "Farm: off"
        task.spawn(syncTeam)
        return
    end
    local got = 0
    local startHave = (getData() or {}).IceCrystal or 0
    while alive() do
        if Hub.BPBusy or Hub.EnchantBusy or Hub.EventBusy or Hub.FishBusy then
            Hub.IceBusy, Hub.IceTeamNow = false, nil
            FarmLine.Text = Hub.BPBusy and "Farm: paused — battle pass quests" or "Farm: paused — enchanting pets"
            task.wait(1)
        else
            Hub.IceBusy = true
            local t = Hub.Flags["Ice:Team"]
            Hub.IceTeamNow = type(t) == "number" and t or nil
            if not Hub.InPalace() then
                FarmLine.Text = "Farm: going to the Ice Palace"
                Hub.WaitHatchIdle()
                Hub.GoPalace()
            else
                local d = getData()
                if icyDue(d) then FarmLine.Text = "Farm: opening the Icy Chest"; openIcy() end
                local hrp = getChar()
                local ip = workspace:FindFirstChild("IcePalace")
                local center = ip and ip:FindFirstChild("Return") and ip.Return:FindFirstChild("Spawn")
                if hrp and center then
                    for id, m in pairs(Hub.PickupModels()) do
                        if not alive() or Hub.BPBusy or Hub.EnchantBusy or Hub.EventBusy or Hub.FishBusy then break end
                        local okP, pos = pcall(function() return m:GetPivot().Position end)
                        if okP and (pos - center.Position).Magnitude < 450 then
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
                            if Hub.PickupRemote then Hub.PickupRemote:FireServer(id) end
                            task.wait(0.06)
                        end
                    end
                end
                d = getData()
                got = math.max(got, ((d and d.IceCrystal) or startHave) - startHave)
                FarmLine.Text = ("Farm: collecting Ice Crystals — +%s this run"):format(fmt(got))
                task.wait(0.3)
            end
        end
    end
end)
searchDropdown(IceGroup, "Team for farming Ice Crystals", 2, teamItems, "Ice:Team")
toggle(IceGroup, "Auto Ice Rebirth", "Rebirths whenever you have enough Ice Crystals", "IceAutoRebirth", false, 3)

-- rebirth upgrades (paid with Shadow Shards), cheapest selected first
local upIds = {}
for id in pairs(RebUp) do table.insert(upIds, id) end
table.sort(upIds, function(a, b) return (RebUp[a].LayoutOrder or 0) < (RebUp[b].LayoutOrder or 0) end)
local function upInfo(id, d)
    local cfg = RebUp[id]
    local have = d and d.IceRebirthUpgrades and d.IceRebirthUpgrades[id]
    if cfg.Type == "Single" then
        return have and 1 or 0, 1, (not have) and cfg.Cost or nil
    end
    local lvl = tonumber(have) or 0
    local nextUp = cfg.Upgrades and cfg.Upgrades[lvl + 1]
    return lvl, cfg.Upgrades and #cfg.Upgrades or 0, nextUp and nextUp.Cost
end
local upList, upSummary = dropdown(UpgradesGroup, "🔷  Ice Rebirth Upgrades", 2, "IceAutoUpgrades")
local upRows = {}
do
    local sets = {}
    smallButtons(upList, 0, {
        { "Select all", function() for _, s in ipairs(sets) do s(true, true) end end },
        { "Clear",      function() for _, s in ipairs(sets) do s(false, true) end end },
    })
    for i, id in ipairs(upIds) do
        local info, set = checkRow(upList, RebUp[id].Name or id, "IceUp:" .. id, i)
        upRows[id] = info
        table.insert(sets, set)
    end
end
toggle(ChestGroup, "Auto Open Icy Chest", "Tp to chest whenever it is ready", "IceChest", false, 3)
local ChestLine = {} -- no timer line (kept as a sink)

local lastRebirth, lastBuy = 0, 0
task.spawn(function()
    while Hub.Alive do
        local d = getData()
        if d then
            local cost = rebirthCost(d)
            IceStatus.Text = ("🧊 %s Ice Crystals  ·  🔷 %s Shards  ·  %d rebirths  ·  next at %s"):format(
                fmt(d.IceCrystal or 0), fmt(d.ShadowShard or 0), d.IceRebirths or 0, cost and fmt(cost) or "?")
            -- auto rebirth
            if Hub.Flags.IceAutoRebirth and cost and (d.IceCrystal or 0) >= cost and os.clock() - lastRebirth > 2 then
                lastRebirth = os.clock()
                Remote:FireServer("IceRebirth")
                notify("Ice Rebirth")
            end
            -- upgrades
            local sel = 0
            local list = {}
            for _, id in ipairs(upIds) do
                local lvl, max, c = upInfo(id, d)
                upRows[id].Text = c and ("Lv %d/%d  ·  next 🔷 %s"):format(lvl, max, fmt(c)) or ("Lv %d/%d  ·  MAX"):format(lvl, max)
                upRows[id].TextColor3 = not c and T.Red or ((d.ShadowShard or 0) >= c and T.Accent or T.SubText)
                if Hub.Flags["IceUp:" .. id] then
                    sel = sel + 1
                    if c then table.insert(list, { id = id, cost = c }) end
                end
            end
            upSummary.Text = ("%d/%d selected  ·  auto buy %s"):format(sel, #upIds, Hub.Flags.IceAutoUpgrades and "ON" or "off")
            upSummary.TextColor3 = Hub.Flags.IceAutoUpgrades and T.Accent or T.SubText
            if Hub.Flags.IceAutoUpgrades and os.clock() - lastBuy > 1 then
                table.sort(list, function(a, b) return a.cost < b.cost end)
                local u = list[1]
                if u and (d.ShadowShard or 0) >= u.cost then
                    lastBuy = os.clock()
                    Remote:FireServer("BuyIceRebirthUpgrade", u.id)
                    notify(("Bought %s (🔷 %s)"):format(RebUp[u.id].Name or u.id, fmt(u.cost)))
                end
            end
            -- chest status + standalone opener (the farm opens it itself while running)
            local left = icyLeft(d)
            ChestLine.Text = left > 0 and ("Icy Chest: ready in %d:%02d"):format(math.floor(left / 60), math.floor(left % 60)) or "Icy Chest: READY"
            local busy = Hub.Flags.IceFarm or Hub.IceBusy or Hub.FishBusy or Hub.BPBusy or Hub.EnchantBusy or Hub.EventBusy or Hub.Flags.AutoGifts or chestBusy
            if icyDue(d) and not busy then
                Hub.IceBusy = true
                ChestLine.Text = "Icy Chest: opening..."
                local back = Hub.CurrentPlace()
                Hub.WaitHatchIdle()
                if Hub.GoPalace(function() return icyChest() ~= nil end) then openIcy() else icyRetryAt = os.clock() + 60 end
                if back and not back.palace then Hub.ReturnTo(back) end
                Hub.IceBusy = false
            end
        end
        task.wait(1)
    end
end)
end)()


do -- Shrines (scoped to keep the top-level local count low)
---------------------------------------------------------------------
-- Auto Shrine: Bubble Shrine (The Overworld → Zen) and Dreamer Shrine (Seven Seas → Dream Island).
-- The server accepts donations from anywhere, so no teleport is needed and other automation keeps running.
---------------------------------------------------------------------
local ShrinesTab = addTab("Shrines", "⛩", 6)

local ShrineValues, ItemUtil = {}, nil
pcall(function() ShrineValues = require(ReplicatedStorage.Shared.Data.ShrineValues) end)
pcall(function() ItemUtil = require(ReplicatedStorage.Shared.Utils.Stats.ItemUtil) end)

local DONATION_INTERVAL = 3600 -- both shrines: one donation per hour
local function savedToggle(page, text, desc, flag, default, order)
    local initial = saved[flag]
    if initial == nil then initial = default end
    return toggle(page, text, desc, flag, initial == true, order, function() save() end)
end
local function owned(d, item)
    local ok, n = pcall(function() return ItemUtil:GetOwnedAmount(d, item) end)
    return ok and tonumber(n) or 0
end
local function itemLabel(v)
    return v.Name .. ((v.Type == "Potion" and v.Level) and (" " .. v.Level) or "")
end
local function clock(sec)
    sec = math.max(0, math.floor(sec))
    return ("%d:%02d:%02d"):format(sec // 3600, (sec % 3600) // 60, sec % 60)
end
-- same formula as the game: 15 min … 24 h, linear in the amount (cap = 500 items / 15 shards)
local function blessingSeconds(amount, cap)
    return math.floor((15 + (1440 - 15) * math.clamp(amount, 0, cap) / cap) * 60)
end

-- Bubble Shrine UI
local BubbleGroup = group(ShrinesTab, "🫧  Bubble Shrine  (Overworld · Zen)", 1)
local BubbleStatus = statusLine(BubbleGroup, 1)
savedToggle(BubbleGroup, "Auto Bubble Shrine", "Donates again as soon as the blessing ends", "Shrine:AutoBubble", false, 2)
searchDropdown(BubbleGroup, "Item to donate", 3, function()
    local d, list = getData(), {}
    for i, v in ipairs(ShrineValues) do
        local n = d and owned(d, v) or 0
        if n > 0 then
            table.insert(list, { name = itemLabel(v), value = i, info = ("own %s · %s XP"):format(commas(n), fmt(v.XP)), here = n >= 500 })
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end, "Shrine:Item")
do
    local initial = tonumber(saved["Shrine:BubbleAmount"]) or 500
    slider(BubbleGroup, "Amount per donation (500 = 24 h)", "Shrine:BubbleAmount", 1, 500, initial, 1, 4, "")
end

-- Dreamer Shrine UI
local DreamGroup = group(ShrinesTab, "💭  Dreamer Shrine  (Seven Seas · Dream Island)", 2)
local DreamStatus = statusLine(DreamGroup, 1)
savedToggle(DreamGroup, "Auto Dreamer Shrine", "Donates Dream Shards as soon as the blessing ends", "Shrine:AutoDream", false, 2)
do
    local initial = tonumber(saved["Shrine:DreamAmount"]) or 15
    slider(DreamGroup, "Dream Shards per donation (15 = 24 h)", "Shrine:DreamAmount", 1, 15, initial, 1, 3, "")
end

local function shrineState(data)
    local now = serverNow()
    local endsIn = (data and data.ShrineBlessingEndTime or 0) - now
    local cooldown = DONATION_INTERVAL - (now - (data and data.LastDonationTime or 0))
    return endsIn, cooldown
end

local function donate(kind)
    local d = getData()
    if not d then return false, "no data" end
    if kind == "bubble" then
        local item = ShrineValues[tonumber(Hub.Flags["Shrine:Item"]) or 0]
        if not item then return false, "pick an item" end
        local want = math.floor(tonumber(Hub.Flags["Shrine:BubbleAmount"]) or 500)
        local amount = math.min(want, owned(d, item))
        if amount < 1 then return false, "no " .. itemLabel(item) .. " left" end
        local payload = table.clone(item)
        payload.XP = nil
        payload.Amount = amount
        local ok, res = pcall(function() return RemoteFn:InvokeServer("DonateToShrine", payload) end)
        if ok and res then
            notify(("Bubble Shrine: donated %s × %s"):format(commas(amount), itemLabel(item)))
            return true
        end
        return false, "server refused"
    else
        local want = math.floor(tonumber(Hub.Flags["Shrine:DreamAmount"]) or 15)
        local have = d.Powerups and d.Powerups["Dream Shard"] or 0
        local amount = math.min(want, have)
        if amount < 1 then return false, "no Dream Shards left" end
        local ok, res = pcall(function() return RemoteFn:InvokeServer("DonateToDreamerShrine", amount) end)
        if ok and res then
            notify(("Dreamer Shrine: donated %d Dream Shards"):format(amount))
            return true
        end
        return false, "server refused"
    end
end

-- One loop for both shrines: status every second, donate when the blessing has ended
task.spawn(function()
    local lastTry = { bubble = 0, dream = 0 }
    while Hub.Alive do
        local d = getData()
        if d then
            for _, s in ipairs({
                { kind = "bubble", data = d.BubbleShrine, flag = "Shrine:AutoBubble", label = BubbleStatus, name = "Bubble",
                  preview = blessingSeconds(tonumber(Hub.Flags["Shrine:BubbleAmount"]) or 500, 500) },
                { kind = "dream", data = d.DreamerShrine, flag = "Shrine:AutoDream", label = DreamStatus, name = "Dreamer",
                  preview = blessingSeconds(tonumber(Hub.Flags["Shrine:DreamAmount"]) or 15, 15) },
            }) do
                local endsIn, cooldown = shrineState(s.data)
                local text
                if endsIn > 0 then
                    text = ("%s: blessing active — ends in %s"):format(s.name, clock(endsIn))
                elseif cooldown > 0 then
                    text = ("%s: blessing over — can donate in %s"):format(s.name, clock(cooldown))
                else
                    text = ("%s: ready to donate (gives %s)"):format(s.name, clock(s.preview))
                end
                if Hub.Flags[s.flag] and endsIn <= 0 and cooldown <= 0 and os.clock() - lastTry[s.kind] > 15 then
                    lastTry[s.kind] = os.clock()
                    local ok, why = Hub.WithHatchPaused("AtlasBusy", function() return donate(s.kind) end)
                    if not ok then
                        if why == "server refused" and not Hub.HasAtlas() then why = "needs the Atlas (Mastery → Buffs lvl 24)" end
                        text = ("%s: can't donate — %s"):format(s.name, why)
                    end
                end
                s.label.Text = text
            end
            -- remember slider values between runs
            if saved["Shrine:BubbleAmount"] ~= Hub.Flags["Shrine:BubbleAmount"] or saved["Shrine:DreamAmount"] ~= Hub.Flags["Shrine:DreamAmount"] then
                saved["Shrine:BubbleAmount"], saved["Shrine:DreamAmount"] = Hub.Flags["Shrine:BubbleAmount"], Hub.Flags["Shrine:DreamAmount"]
                save()
            end
        end
        task.wait(1)
    end
end)
Hub.ShrineDonate = donate -- for testing
end

;(function() -- Christmas: Giftsplosion Quest (Christmas Robot) — own scope, top level is at the locals limit
---------------------------------------------------------------------
-- Quest "roblox-event-26-1": 20 event presents (Overworld spawn / event / Ice Palace),
-- 20 cabin gifts (the gift houses), 3 giant golden gifts high above Overworld islands,
-- then back to the Christmas Robot near the Overworld spawn.
-- The server only accepts a find when we stand next to it, so every step teleports.
---------------------------------------------------------------------
local EvUtil, EvData
pcall(function() EvUtil = require(ReplicatedStorage.Shared.Utils.RobloxEvent26Util) end)
pcall(function() EvData = require(ReplicatedStorage.Shared.Data.Quests.RobloxAdminPets) end)

local OVERWORLD = "Workspace.Worlds.The Overworld.FastTravel.Spawn"
local EVENT = "Workspace.Christmas26.Spawn"
local ISLAND = "Workspace.Worlds.The Overworld.Islands.%s.Island.Portal.Spawn"

local G = group(Xmas, "🤖  Giftsplosion Quest", 2)
local c = card(G, 46, 1)
label(c, "Auto Giftsplosion Quest", "—")
local Desc
for _, l in ipairs(c:GetChildren()) do if l:IsA("TextLabel") and l.Text == "—" then Desc = l end end

local function state(d)
    local ok, s = pcall(function() return EvUtil:GetState(d) end)
    return ok and s or nil
end
local function remaining(d)
    local ok, r = pcall(function() return EvUtil:GetRemaining(d) end)
    return ok and r or nil
end
local function alive() return Hub.Alive and Hub.Flags.GiftQuest end

local function near(pos, r)
    local hrp = getChar()
    return hrp ~= nil and (hrp.Position - pos).Magnitude < (r or 1500)
end
-- teleport (re-fired every 3 s, the server drops it mid-hatch) until check() passes
local function tpPath(path, check, timeout)
    local t0, fired = os.clock(), 0
    while alive() and os.clock() - t0 < (timeout or 15) do
        if check() then return true end
        if os.clock() - fired > 3 then Remote:FireServer("Teleport", path); fired = os.clock() end
        task.wait(0.25)
    end
    return check()
end
-- get within streaming range of a world position (never CFrame across worlds)
local function reach(pos)
    if near(pos) then return true end
    local check = function() return near(pos) end
    if pos.Z > 6000 then return Hub.GoPalace and Hub.GoPalace(check) end
    if pos.Z > 3000 then return tpPath(EVENT, check) end
    return tpPath(OVERWORLD, check)
end
-- hold the character at cf until done() or timeout
local function holdAt(cf, done, timeout, every)
    pinCF = cf
    local hrp = getChar()
    if hrp then hrp.CFrame = cf end
    local t0, last = os.clock(), 0
    while alive() and os.clock() - t0 < (timeout or 5) do
        if done() then pinCF = nil return true end
        if every and os.clock() - last > 0.5 then last = os.clock(); every() end
        task.wait(0.1)
    end
    pinCF = nil
    return done()
end

local function robot()
    local ev = workspace:FindFirstChild("RobloxEvent26")
    local m = ev and ev:FindFirstChild("RobloxPetAdmins")
    return m and (m:FindFirstChild("Activation") or m)
end
local function atRobot()
    local r = robot()
    if not r then return false end
    local p = r:GetPivot().Position
    if not reach(p) then return false end
    local hrp, hum = getChar()
    if not hrp then return false end
    local cf = CFrame.new(p + Vector3.new(0, hum.HipHeight + hrp.Size.Y / 2, 6), p)
    pinCF = cf; hrp.CFrame = cf; task.wait(0.8); pinCF = nil
    return true
end

local status = "—"
local function setStatus(s) status = s end

local function doPresents()
    local folder = workspace.RobloxEvent26:FindFirstChild("Presents")
    local list = {}
    for _, p in ipairs(folder and folder:GetChildren() or {}) do
        if p:IsA("PVInstance") then table.insert(list, { name = p.Name, pos = p:GetPivot().Position }) end
    end
    -- Overworld first, then the event, the palace last (fewest trips)
    local function zone(v) return v.Z > 6000 and 3 or v.Z > 3000 and 2 or 1 end
    table.sort(list, function(a, b)
        if zone(a.pos) ~= zone(b.pos) then return zone(a.pos) < zone(b.pos) end
        return a.name < b.name
    end)
    for _, p in ipairs(list) do
        if not alive() then return end
        local d = getData()
        local r = d and remaining(d)
        if not r or r.Presents <= 0 then return end
        local found = function()
            local dd = getData()
            return dd and dd.RobloxEvent26 and dd.RobloxEvent26.PresentsFound and dd.RobloxEvent26.PresentsFound[p.name] ~= nil
        end
        if not found() then
            setStatus(("present %s (%d left)"):format(p.name, r.Presents))
            if reach(p.pos) then
                holdAt(CFrame.new(p.pos + Vector3.new(0, 2, 0)), found, 5, function() Remote:FireServer("CollectEventPresent", p.name) end)
            end
        end
    end
end

local function doCabins()
    local t0 = os.clock()
    while alive() and os.clock() - t0 < 600 do
        local d = getData()
        local r = d and remaining(d)
        if not r or r.Gifts <= 0 then return end
        local houses = getGiftHouses()
        if #houses == 0 then
            setStatus("going to the gift cabins")
            tpPath(EVENT, function() return #getGiftHouses() > 0 end)
            houses = getGiftHouses()
        end
        local gave = false
        for _, h in ipairs(houses) do
            if not alive() then return end
            local rr = remaining(getData() or {})
            if not rr or rr.Gifts <= 0 then return end
            if isReady(h) and reach(h.Root.Position) then
                setStatus(("cabin %s (%d left)"):format(h.Name, rr.Gifts))
                local hrp, hum = getChar()
                if hrp then
                    local sent = os.clock()
                    holdAt(standCFrame(h.Root, hrp, hum), function() return (lastResult[h.Name] or 0) >= sent end, 4,
                        function() Remote:FireServer("GiveGifts", h.Name) end)
                    gave = true
                end
            end
        end
        if not gave then
            setStatus(("waiting for a cabin (%d left)"):format(r.Gifts))
            task.wait(3)
        end
    end
end

local function doGolden()
    for _, g in ipairs(EvData and EvData.GoldenGifts or {}) do
        if not alive() then return end
        local found = function()
            local dd = getData()
            return dd and dd.RobloxEvent26 and dd.RobloxEvent26.GoldenGiftsFound and dd.RobloxEvent26.GoldenGiftsFound[g.Id] ~= nil
        end
        local r = remaining(getData() or {})
        if not r or r.GoldenGifts <= 0 then return end
        if not found() then
            setStatus("golden gift on " .. g.Area)
            local part
            tpPath(ISLAND:format(g.Area), function()
                part = workspace.RobloxEvent26:FindFirstChild(g.Id)
                local hrp = getChar()
                return part ~= nil and hrp ~= nil and hrp.Position.Y > 100
            end, 15)
            part = workspace.RobloxEvent26:FindFirstChild(g.Id)
            if part then
                holdAt(CFrame.new(part:GetPivot().Position + Vector3.new(0, 4, 0)), found, 6,
                    function() Remote:FireServer("CollectGoldenGift", g.Id) end)
            end
        end
    end
end

local function run()
    local d = getData()
    local st = d and state(d)
    if st == "Completed" then return true end
    if st == "NotStarted" then
        setStatus("taking the quest from the Christmas Robot")
        if atRobot() then
            Remote:FireServer("StartRobloxEventQuest")
            local t0 = os.clock()
            while alive() and os.clock() - t0 < 5 and state(getData() or {}) == "NotStarted" do task.wait(0.25) end
        end
    end
    if state(getData() or {}) == "Hunting" then
        doPresents()
        doCabins()
        doGolden()
    end
    if state(getData() or {}) == "ReadyToTurnIn" then
        setStatus("returning to the Christmas Robot")
        if atRobot() then
            Remote:FireServer("CompleteRobloxEventQuest")
            local t0 = os.clock()
            while os.clock() - t0 < 8 and state(getData() or {}) ~= "Completed" do task.wait(0.25) end
            pcall(function() LP:SetAttribute("InCutscene", nil) end)
        end
    end
    return state(getData() or {}) == "Completed"
end

local setQuest
setQuest = makeSwitch(c, "GiftQuest", saved.GiftQuest == true, function(on)
    save()
    if not on then return end
    local d = getData()
    if d and state(d) == "Completed" then
        notify("Giftsplosion Quest is already completed")
        task.defer(function() setQuest(false) end)
        return
    end
    -- pause everything that moves the character (they all check EventBusy), then wait for them to let go
    Hub.EventBusy = true
    while alive() and (Hub.BPBusy or Hub.IceBusy or Hub.FishBusy or Hub.EnchantBusy or Hub.AtlasBusy or Hub.QuestBusy) do
        setStatus("waiting for other features to finish")
        task.wait(1)
    end
    if not alive() then Hub.EventBusy = false return end
    if Hub.WaitHatchIdle then Hub.WaitHatchIdle() end
    local back = Hub.CurrentPlace and Hub.CurrentPlace()
    local ok, done = pcall(run)
    pinCF = nil
    if not ok then notify("Giftsplosion Quest: " .. tostring(done)) end
    if back and Hub.ReturnTo then pcall(Hub.ReturnTo, back) end
    Hub.EventBusy = false
    if ok and done then
        notify("Giftsplosion Quest completed!")
        setStatus("completed")
        setQuest(false)
    elseif alive() then
        notify("Giftsplosion Quest: not finished — " .. status)
        setQuest(false)
    end
end)

-- progress line
task.spawn(function()
    while Hub.Alive do
        local d = getData()
        if Desc and d then
            local st = state(d)
            local r = remaining(d)
            if st == "Completed" then
                Desc.Text = "Completed ✅"
            elseif st == "NotStarted" then
                Desc.Text = Hub.Flags.GiftQuest and status or "Takes the quest, finds everything and turns it in"
            elseif r then
                local P, C, Gd = EvData and EvData.PresentCount or 20, EvData and EvData.GiftCount or 20, EvData and EvData.GoldenGiftCount or 3
                local prog = ("Presents %d/%d · Cabins %d/%d · Golden %d/%d"):format(P - r.Presents, P, C - r.Gifts, C, Gd - r.GoldenGifts, Gd)
                Desc.Text = Hub.Flags.GiftQuest and (prog .. " · " .. status) or prog
            end
        end
        task.wait(0.5)
    end
end)
Hub.GiftQuestRun = run -- for testing
end)()

;(function() -- Eggs → Potions: drink picked potions one at a time while hatching / while an AA egg is open
---------------------------------------------------------------------
-- A potion is used (one, "UsePotion" name level) only when no potion of that type is active,
-- so nothing piles up in the queue. Two lists: normal hatching and AA / x Luck eggs.
---------------------------------------------------------------------
local PotionsData = {}
pcall(function() PotionsData = require(ReplicatedStorage.Shared.Data.Potions) end)
local PotGroup = group(EggsTab, "🧪  Potions", 3)

local function key(name, level) return name .. "#" .. tostring(level) end
local function parse(k) local n, l = k:match("^(.*)#(%d+)$") return n, tonumber(l) end
-- always listed, even with none owned
local ALWAYS = { "Super Secret Elixir#1", "Super Legendary Elixir#1", "Super Infinity Elixir#1", "Super XL Elixir#1" }
-- shown first, in this order; then the Super elixirs, other one-level elixirs, then by level (high first)
local PINNED = { "Aurora Elixir#4", "Aurora Infinity Elixir#1", "Santa Elixir#4", "Mythic#7", "Speed#7", "Lucky#7" }
local function rank(k)
    for i, p in ipairs(PINNED) do if p == k then return i end end
    for i, p in ipairs(ALWAYS) do if p == k then return 100 + i end end
    return nil
end
local function owned(d)
    local out = {}
    for _, p in ipairs(d and d.Potions or {}) do
        if type(p) == "table" and p.Name and (p.Amount or 0) > 0 then out[key(p.Name, p.Level or 1)] = p.Amount end
    end
    return out
end
local function label(k)
    local n, l = parse(k)
    local info = PotionsData[n]
    return (info and info.OneLevel) and n or (n .. " " .. tostring(l))
end
local function pickedSet(flag)
    local s = {}
    for k in tostring(Hub.Flags[flag] or ""):gmatch("[^|]+") do s[k] = true end
    return s
end
local function setPicked(flag, s)
    local l = {}
    for k in pairs(s) do table.insert(l, k) end
    table.sort(l)
    Hub.Flags[flag] = table.concat(l, "|")
    save()
end

-- one multi-pick list: header switch + checkbox rows of owned potions
local function potionList(title, order, switchFlag, listFlag)
    local list, summary, head = dropdown(PotGroup, title, order, switchFlag)
    Hub.Flags[listFlag] = type(saved[listFlag]) == "string" and saved[listFlag] or ""
    local rows = {}
    local function rebuild()
        for _, r in ipairs(rows) do r:Destroy() end
        table.clear(rows)
        local have, set = owned(getData()), pickedSet(listFlag)
        local keys = {}
        for k in pairs(have) do table.insert(keys, k) end
        local seen = {}
        for _, k in ipairs(keys) do seen[k] = true end
        for k in pairs(set) do if not seen[k] then table.insert(keys, k); seen[k] = true end end
        for _, k in ipairs(ALWAYS) do if not seen[k] then table.insert(keys, k); seen[k] = true end end
        table.sort(keys, function(a, b)
            local ra, rb = rank(a), rank(b)
            if ra or rb then
                if ra and rb then return ra < rb end
                return ra ~= nil
            end
            local na, la = parse(a); local nb, lb = parse(b)
            local one_a = PotionsData[na] and PotionsData[na].OneLevel and 1 or 0
            local one_b = PotionsData[nb] and PotionsData[nb].OneLevel and 1 or 0
            if one_a ~= one_b then return one_a > one_b end -- one-level elixirs before levelled potions
            if (la or 0) ~= (lb or 0) then return (la or 0) > (lb or 0) end -- higher level first
            local oa = PotionsData[na] and PotionsData[na].LayoutOrder or 99
            local ob = PotionsData[nb] and PotionsData[nb].LayoutOrder or 99
            if oa ~= ob then return oa < ob end
            return na < nb
        end)
        for i, k in ipairs(keys) do
            local c = card(list, 32, i)
            local box = new("Frame", {
                BackgroundColor3 = set[k] and T.Accent or T.Panel, Size = UDim2.fromOffset(18, 18),
                Position = UDim2.new(0, 10, 0.5, -9), ZIndex = 6, Parent = c,
            }, { corner(5), stroke(T.Stroke, 1, 0.4) })
            local tick = new("TextLabel", {
                Text = "✓", Font = T.FontBold, TextSize = 13, TextColor3 = T.Bg, BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1), Visible = set[k] == true, ZIndex = 7, Parent = box,
            })
            new("TextLabel", {
                Text = label(k), Font = T.Font, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 0),
                Size = UDim2.new(0.7, -36, 1, 0), ZIndex = 6, Parent = c,
            })
            new("TextLabel", {
                Text = "x" .. fmt(have[k] or 0), Font = T.Font, TextSize = 11, TextColor3 = T.SubText,
                TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Position = UDim2.new(0.7, 0, 0, 0),
                Size = UDim2.new(0.3, -10, 1, 0), ZIndex = 6, Parent = c,
            })
            bind(c.InputBegan, function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    local s = pickedSet(listFlag)
                    s[k] = not s[k] or nil
                    setPicked(listFlag, s)
                    tick.Visible = s[k] == true
                    box.BackgroundColor3 = s[k] and T.Accent or T.Panel
                end
            end)
            table.insert(rows, c)
        end
    end
    Hub.Register(listFlag, "value", function(v)
        Hub.Flags[listFlag] = type(v) == "string" and v or ""
        rebuild()
    end)
    bind(head.MouseButton1Click, function() if list.Visible then rebuild() end end)
    task.spawn(function()
        while Hub.Alive do
            local names = {}
            for k in pairs(pickedSet(listFlag)) do table.insert(names, label(k)) end
            table.sort(names)
            summary.Text = #names > 0 and table.concat(names, " · ") or "nothing picked — open to choose"
            task.wait(1)
        end
    end)
    rebuild()
end
potionList("While hatching", 1, "Pot:Hatch", "Pot:HatchList")
potionList("While an AA / x Luck egg is open", 2, "Pot:AA", "Pot:AAList")

-- is a potion of this type running right now?
local function isActive(d, name)
    local a = d and d.ActivePotions and d.ActivePotions[name]
    a = a and a.Active
    if not a then return false end
    local e = a.Expiry
    if type(e) == "table" and e.Type == "Timer" then return (tonumber(e.Duration) or 0) > serverNow() end
    return true -- other expiry kinds (e.g. per hatch) still count as running
end

local triedAt = {} -- potion name -> os.clock() of the last use (wait for the data to update)
task.spawn(function()
    while Hub.Alive do
        local d = getData()
        local hatching = Hub.Flags.AutoHatch and os.clock() - lastHatch < 6
        if d and hatching then
            local aa = Hub.HatchingNow and Hub.AANames and Hub.AANames[Hub.HatchingNow]
            local want = {}
            if Hub.Flags["Pot:Hatch"] then for k in pairs(pickedSet("Pot:HatchList")) do want[k] = true end end
            if aa and Hub.Flags["Pot:AA"] then for k in pairs(pickedSet("Pot:AAList")) do want[k] = true end end
            -- one potion per type: the highest picked level that is still owned
            local have, best = owned(d), {}
            for k in pairs(want) do
                local n, l = parse(k)
                -- Coal only helps the Naughty Egg, Giftbag only the Nice Egg: keep them for their own egg
                local wrongEgg = (n == "Coal" and Hub.HatchingNow ~= "Naughty Egg") or (n == "Giftbag" and Hub.HatchingNow ~= "Nice Egg")
                if n and not wrongEgg and (have[k] or 0) > 0 and (not best[n] or l > best[n]) then best[n] = l end
            end
            local due = {}
            for n, l in pairs(best) do
                if not isActive(d, n) and os.clock() - (triedAt[n] or 0) > 5 then table.insert(due, { n = n, l = l }) end
            end
            if #due > 0 then
                -- the server ignores potions while an egg is hatching: pause Auto Hatch for a moment
                Hub.WithHatchPaused("PotionBusy", function()
                    task.wait(0.3)
                    for _, p in ipairs(due) do
                        triedAt[p.n] = os.clock()
                        Remote:FireServer("UsePotion", p.n, p.l)
                        local t0 = os.clock()
                        while os.clock() - t0 < 2 and not isActive(getData(), p.n) do task.wait(0.1) end
                    end
                end)
            end
        end
        task.wait(1)
    end
end)
end)()

;(function() -- Fishing (own function scope: the top level is at the locals limit)
---------------------------------------------------------------------
-- Auto Fish: stand at the water of the picked Seven Seas island and run the game's own chain
-- BeginCastCharge -> FinishCastCharge(area, point) -> ReelReady -> Reel -> ReelFinished.
-- Pauses Auto Hatch and the other farms (Hub.FishBusy); battle pass, quests and enchanting go first.
-- When the hatch egg stands right at the water (Classic Egg on Classic Island) both run together (Hub.FishHatch).
---------------------------------------------------------------------
local FishTab = addTab("Fishing", "🎣", 8)
local FishGroup = group(FishTab, "🎣  Auto Fishing", 1)

local Areas, FishData, FUtil, AUtil, ExpUtil, Const, Weather = {}, {}, nil, nil, nil, nil, nil
pcall(function() Areas = require(ReplicatedStorage.Shared.Data.FishingAreas) end)
pcall(function() FishData = require(ReplicatedStorage.Shared.Data.Fish) end)
pcall(function() FUtil = require(ReplicatedStorage.Shared.Utils.FishingUtil) end)
pcall(function() AUtil = require(ReplicatedStorage.Shared.Utils.FishingAreasUtil) end)
pcall(function() ExpUtil = require(ReplicatedStorage.Shared.Utils.ExperienceUtil) end)
pcall(function() Const = require(ReplicatedStorage.Shared.Constants) end)
pcall(function() Weather = require(ReplicatedStorage.Client.Gui.Frames.Fishing.FishingWorldWeather) end)

local function fishLevel()
    local d = getData()
    local ok, lv = pcall(function() return ExpUtil:GetLevel(d.FishingExperience, FUtil.XP_CONFIG) end)
    return ok and tonumber(lv) or 1
end
local function locked(id) return Areas[id] ~= nil and (Areas[id].RequiredLevel or 0) > fishLevel() end
local function areaItems()
    local out = {}
    for id, a in pairs(Areas) do
        table.insert(out, { name = a.DisplayName, value = id, order = a.DisplayOrder or 99,
            info = locked(id) and ("🔒 level " .. a.RequiredLevel) or "", here = not locked(id) })
    end
    table.sort(out, function(a, b) return a.order < b.order end)
    return out
end

local events = {} -- event name -> { at = os.clock(), args }
bind(Remote.OnClientEvent, function(name, ...)
    if name == "ReelReady" or name == "ReelFinished" or name == "ForceCancelCast" then events[name] = { at = os.clock(), args = { ... } } end
end)

local function islandSpawn(id)
    local w = workspace:FindFirstChild("Worlds")
    w = w and w:FindFirstChild("Seven Seas")
    local isl = w and w:FindFirstChild("Areas") and w.Areas:FindFirstChild(Areas[id].DisplayName)
    local tp = isl and isl:FindFirstChild("IslandTeleport")
    return tp and tp:FindFirstChild("Spawn")
end

-- Places near the island's spawn with this island's fishing water 8-20 studs in front, open water first.
-- The game can refuse some of them, so a few are kept and Auto Fish moves on when casts fail.
local spots, spotAt = {}, {} -- area id -> { spot, ... } / index in use
local function findSpots(id, egg)
    local key = egg and (id .. "@" .. egg.Name) or id
    local s = spots[key]
    if s and s[1] and s[1].root:IsDescendantOf(workspace) then return s end
    local spawn, hrp, hum = islandSpawn(id), getChar()
    if not (spawn and hrp and AUtil) then return nil end
    local roots = {}
    for _, a in pairs(AUtil:GetActiveAreas()) do
        if a.Id == id and a.Instance:FindFirstChild("Root") then table.insert(roots, a.Instance.Root) end
    end
    if #roots == 0 then return nil end
    local water = RaycastParams.new()
    water.FilterType = Enum.RaycastFilterType.Include
    water.FilterDescendantsInstances = roots
    local ground = RaycastParams.new()
    ground.FilterType = Enum.RaycastFilterType.Exclude
    local skip = table.clone(roots)
    for _, p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then table.insert(skip, p.Character) end end
    ground.FilterDescendantsInstances = skip
    ground.RespectCanCollide = true
    local up = hum.HipHeight + hrp.Size.Y / 2 + 0.05
    local o = egg and egg:GetPivot().Position or spawn.Position
    local rmax, step, gap = egg and 10 or 240, egg and 2 or 6, egg and 4 or 18 -- hatching needs us within 12 studs
    local open, covered = {}, {}
    local function add(list, spot)
        for _, x in ipairs(list) do if (x.cf.Position - spot.cf.Position).Magnitude < gap then return end end
        if #list < 6 then table.insert(list, spot) end
    end
    for r = egg and 4 or 0, rmax, step do
        for a = 0, 23 do
            local dir = CFrame.Angles(0, math.rad(a * 15), 0).LookVector
            local g = workspace:Raycast(o + dir * r + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), ground)
            if g and g.Normal.Y > 0.85 then
                local stand = g.Position + Vector3.new(0, up, 0)
                local w = workspace:Raycast(stand + dir * 14, Vector3.new(0, -50, 0), water)
                -- dry ground: above the water, and nothing of the zone overhead
                if w and g.Position.Y > w.Position.Y + 0.5 then
                    local bed = workspace:Raycast(stand + dir * 14, Vector3.new(0, -50, 0), ground)
                    local found = { cf = CFrame.lookAt(stand, stand + dir), point = w.Position, root = w.Instance }
                    add((not bed or bed.Position.Y <= w.Position.Y + 0.1) and open or covered, found)
                end
            end
        end
        if r % 60 == 0 then task.wait() end
    end
    for _, x in ipairs(covered) do table.insert(open, x) end
    spots[key] = #open > 0 and open or nil
    return spots[key]
end
-- spot to use now; 3rd result = egg that can be hatched from it
local function currentSpot(id)
    local n = spotAt[id] or 1
    local name = Hub.Flags.AutoHatch and Hub.SelectedEgg()
    local egg = name and not Hub.EggAway(name) and eggModel(name)
    local spawn = islandSpawn(id)
    if egg and spawn and (egg:GetPivot().Position - spawn.Position).Magnitude < 400 then
        local l = findSpots(id, egg)
        if l and n <= #l then return l[n], #l * 2, name end
        n = n - (l and #l or 0) -- none of those take casts: fish elsewhere on the island
    end
    local l = findSpots(id)
    return l and l[(n - 1) % #l + 1], l and #l * 2 or 0
end
local function areaUUID(root)
    for uuid, a in pairs(AUtil:GetActiveAreas()) do if a.Instance:FindFirstChild("Root") == root then return uuid end end
end

-- how long a player holding / clicking perfectly needs for this fish (same formula as the reel minigame)
local function reelTime(name)
    local t = 2.7 -- intro + 3-2-1 countdown
    local ok, extra = pcall(function()
        local d, ctx = getData(), { Weather = "Clear" }
        pcall(function() ctx.Weather = Weather:GetCurrentWeather() or "Clear" end)
        local _, tod = FUtil:GetCurrentTimeOfDay()
        ctx.TimeOfDay = tod
        local rarity = FishData[name].Rarity
        local diff = math.max(Const.BaseFishRarityDifficulty[rarity], 1)
        local clicks = math.ceil(diff * diff * 0.3 / math.max(FUtil:GetFishingPower(d, ctx), 0.01)) + Const.FishRarityWallCount[rarity]
        return 1 / math.max(FUtil:GetReelSpeed(d, ctx), 0.05) + clicks * (FUtil.WALL_CLICK_COOLDOWN or 0.1)
    end)
    return t + math.clamp(ok and extra or 6, 1, 25)
end

local gen = 0
local back -- where we were before fishing
toggle(FishGroup, "Auto Fish", "Catches fish at the picked location", "AutoFish", false, 1, function(on)
    gen = gen + 1
    local me = gen
    local withEggs = false
    local function alive() return Hub.Alive and Hub.Flags.AutoFish and gen == me end
    local function others()
        return Hub.BPBusy or Hub.EnchantBusy or Hub.EventBusy or Hub.AtlasBusy or Hub.QuestBusy or Hub.PotionBusy
            or (withEggs and Hub.Flags.AutoHatch and Hub.Flags.OpenAAEgg and Hub.SpawnedAAEgg() ~= nil) -- AA eggs first
    end
    local function release()
        pinCF = nil
        Hub.FishBusy, Hub.FishHatch = false, nil
        task.spawn(syncTeam)
    end
    if not on then
        if Hub.FishBusy then Remote:FireServer("UnequipRod") end
        pinCF = nil
        local b = back
        back = nil
        if b and Hub.Alive then pcall(Hub.ReturnTo, b) end
        if gen == me then release() end
        return
    end
    local function stop(why)
        notify("Fishing: " .. why)
        Hub.Setters.AutoFish(false)
    end
    -- wait for an event newer than `since`; stops early when switched off or something else needs us
    local function waitFor(name, since, timeout)
        local t0 = os.clock()
        while alive() and os.clock() - t0 < timeout do
            if events[name] and events[name].at >= since then return events[name].args end
            if events.ForceCancelCast and events.ForceCancelCast.at >= since then return nil end
            task.wait()
        end
    end
    local misses = 0
    while alive() do
        local id = Hub.Flags["Fish:Area"]
        local d = getData()
        if not (id and Areas[id]) then return stop("pick a location first") end
        if locked(id) then return stop(("%s needs fishing level %d"):format(Areas[id].DisplayName, Areas[id].RequiredLevel)) end
        if others() then
            if Hub.FishBusy then release() end
            task.wait(1)
        elseif d then
            if not Hub.FishBusy then
                Hub.FishBusy = true
                if Hub.WaitHatchIdle then Hub.WaitHatchIdle() end
                back = back or (Hub.CurrentPlace and Hub.CurrentPlace())
            end
            if Hub.FishSellTick then Hub.FishSellTick() end -- between casts
            if FUtil:IsInventoryFull(d) then return stop("the fish bag is full") end
            -- get there
            local spawn = islandSpawn(id)
            local function near(r)
                local hrp = getChar()
                return hrp and spawn and (hrp.Position - spawn.Position).Magnitude < r
            end
            local t0, fired = os.clock(), 0
            while alive() and not near(600) and os.clock() - t0 < 20 do
                pinCF = nil
                if os.clock() - fired > 3 then
                    fired = os.clock()
                    Remote:FireServer("Teleport", ("Workspace.Worlds.Seven Seas.Areas.%s.IslandTeleport.Spawn"):format(Areas[id].DisplayName))
                end
                task.wait(0.25)
                spawn = spawn or islandSpawn(id)
            end
            local spot, count, egg = nil, 0, nil
            if near(600) then spot, count, egg = currentSpot(id) end
            withEggs = egg ~= nil or (withEggs and spot == nil)
            if not alive() then break end
            if not spot then
                misses = misses + 1
                if misses >= 3 then return stop("couldn't reach the water at " .. Areas[id].DisplayName) end
                task.wait(2)
            else
                local hrp = getChar()
                if hrp and (hrp.Position - spot.cf.Position).Magnitude > 3 then
                    pinCF = spot.cf
                    hrp.CFrame = spot.cf
                    task.wait(0.8) -- let the server see the new position
                end
                pinCF = spot.cf
                Hub.FishHatch = egg
                if not LP:GetAttribute("RodEquipped") then
                    Remote:FireServer("EquipRod")
                    local e0 = os.clock()
                    while alive() and not LP:GetAttribute("RodEquipped") and os.clock() - e0 < 3 do task.wait(0.1) end
                end
                local uuid = areaUUID(spot.root)
                local since = os.clock()
                Remote:FireServer("BeginCastCharge")
                task.wait(0.25) -- the precision bar peaks here
                Remote:FireServer("FinishCastCharge", uuid, spot.point)
                local ready = waitFor("ReelReady", since, 12)
                if ready then
                    local fish = type(ready[2]) == "table" and ready[2][1]
                    local r0, need = os.clock(), reelTime(fish and fish.Name)
                    while alive() and os.clock() - r0 < need do task.wait() end
                    since = os.clock()
                    Remote:FireServer("Reel", true)
                    local res = waitFor("ReelFinished", since, 5)
                    Hub.FishLast = { fish = fish and fish.Name, time = need, ok = res and res[1] and res[1].Success }
                    misses = Hub.FishLast.ok and 0 or misses + 1
                    task.wait(1.2)
                else
                    misses = misses + 1
                    Hub.FishMiss = { spot = spotAt[id], cancelled = events.ForceCancelCast ~= nil and events.ForceCancelCast.at >= since, dist = (getChar() and (getChar().Position - spot.cf.Position).Magnitude) }
                    task.wait(1.5)
                end
                if alive() and misses > 0 and misses % 2 == 0 then spotAt[id] = (spotAt[id] or 1) + 1 end -- try the next place
                if alive() and misses >= math.max(6, count) + (egg and 12 or 0) then
                    return stop("the game isn't accepting casts here")
                end
            end
        else
            task.wait(1)
        end
    end
end)
searchDropdown(FishGroup, "Fishing location", 2, areaItems, "Fish:Area")

-- Selling: put the team on, sell everything unlocked, put the old team back
local SELL_EVERY = 300
local nextSell = 0
local function unlockedFish(d)
    local n = 0
    for _, f in pairs(d and d.FishInventory or {}) do if not f.Locked then n = n + (f.Amount or 1) end end
    return n
end
local function sellFish()
    local d = getData()
    local best = Hub.Flags.FishBest
    local team = type(Hub.Flags["Fish:Team"]) == "number" and Hub.Flags["Fish:Team"] or nil
    if best and (not team or Hub.TeamInUse(d, team)) then
        if team then notify("Fishing: that team is used elsewhere — best pets go on a spare team") end
        team = Hub.SpareTeam(d)
    end
    if team then
        Hub.FishTeamNow = team
        local t0 = os.clock()
        repeat syncTeam(); task.wait(0.2); d = getData() until (d and d.TeamEquipped == team) or os.clock() - t0 > 8
        if not (d and d.TeamEquipped == team) then return false end
        if best then
            Remote:FireServer("EquipBestPets", "Pearls")
            task.wait(1.2)
        else
            task.wait(0.4)
        end
    end
    d = getData()
    local count, pearls = unlockedFish(d), d.Pearls or 0
    Remote:FireServer("SellAllFish")
    local t0 = os.clock()
    while unlockedFish(getData()) > 0 and os.clock() - t0 < 4 do task.wait(0.1) end
    if unlockedFish(getData()) > 0 then return false end
    task.wait(0.2)
    Hub.FishSold = { count = count, pearls = (getData().Pearls or 0) - pearls, team = team }
    notify(("Sold %d fish: +%s Pearls"):format(count, fmt(Hub.FishSold.pearls)))
    return true
end
function Hub.FishSellTick()
    if not Hub.Flags.FishSell or os.clock() < nextSell or Hub.SellBusy or Hub.BestTeamNow then return end
    if unlockedFish(getData()) == 0 then return end
    nextSell = os.clock() + SELL_EVERY
    local ok = Hub.WithHatchPaused("SellBusy", sellFish)
    if Hub.FishTeamNow then
        Hub.FishTeamNow = nil
        syncTeam()
    end
    if not ok then nextSell = os.clock() + 60 end
end
task.spawn(function() -- also sells what was caught by hand (Auto Fish sells between its own casts)
    while Hub.Alive do
        if not Hub.FishBusy and not (Hub.BPBusy or Hub.EnchantBusy or Hub.EventBusy) then Hub.FishSellTick() end
        task.wait(2)
    end
end)
toggle(FishGroup, "Auto Sell", "Sells all unlocked fish every 5 min", "FishSell", false, 3, function(on) if on then nextSell = 0 end end)
searchDropdown(FishGroup, "Team for selling fish", 4, teamItems, "Fish:Team")
toggle(FishGroup, "Auto Equip Best Team", "Puts the best Pearls pets on it before selling", "FishBest", false, 5)
Hub.FishSpots = findSpots -- for testing
end)()

;(function() -- Quests: Rebirth Machine / Admin Rebirth Machine (own scope: top level is at the locals limit)
---------------------------------------------------------------------
-- Both machines turn secret pets of ONE variant into a new secret:
--   Rebirth Machine       = 5 non-AA secrets   (Overworld → Outer Space)
--   Admin Rebirth Machine = 4 Admin Abuse secrets (Overworld → Floating Island)
-- With the Atlas they work from anywhere; otherwise the hub flies to the machine and back.
---------------------------------------------------------------------
local QuestsTab = addTab("Quests", "📜", 7)

local RBU, AdminU, PetsData
pcall(function() RBU = require(ReplicatedStorage.Shared.Utils.RebirthMachineUtil) end)
pcall(function() AdminU = require(ReplicatedStorage.Shared.Utils.AdminRebirthMachineUtil) end)
pcall(function() PetsData = require(ReplicatedStorage.Shared.Data.Pets) end)

local VARIANTS = { "Normal", "Shiny", "Mythic", "Shiny Mythic" }
local function variantOf(p)
    return (p.Shiny and p.Mythic) and "Shiny Mythic" or p.Mythic and "Mythic" or p.Shiny and "Shiny" or "Normal"
end

local MACHINES = {
    {
        key = "RBM", name = "Rebirth Machine", title = "🔁  Rebirth Machine", order = 1,
        remote = "UseRebirthMachine", arg = "RebirthMachine", cooldown = "NextRebirthMachineUse",
        need = 5, island = "Outer Space", model = "RebirthMachine", util = RBU, goals = { "Milestone", "Quests" },
        eligible = function(p, pd)
            if RBU then return RBU:IsPetEligible("RebirthMachine", p) end
            return pd.Rarity == "Secret" and not (pd.Infinity or pd.Void or pd.AdminAbuse)
        end,
    },
    {
        key = "ARBM", name = "Admin Rebirth Machine", title = "👑  Admin Rebirth Machine", order = 2,
        remote = "UseAdminRebirthMachine", cooldown = "NextAdminRebirthMachineUse",
        need = (AdminU and AdminU.NUM_SECRETS_REQUIRED) or 4, island = "Floating Island", model = "AdminRebirthMachine", util = AdminU, goals = { "Quests" },
        eligible = function(_, pd)
            return pd.Rarity == "Secret" and pd.AdminAbuse == true and not (pd.Infinity or pd.Celestial or pd.Void)
        end,
    },
}

local function savedToggle(page, text, desc, flag, order)
    return toggle(page, text, desc, flag, saved[flag] == true, order, function() save() end)
end

-- pets a machine may take: eligible secrets that are not locked, not XL and in no team
-- returns { [variant] = { [name] = { pet, pet, ... } } }
local function usablePets(d, m)
    local out = {}
    for _, v in ipairs(VARIANTS) do out[v] = {} end
    if not (d and d.Pets and PetsData) then return out end
    local inTeam = {}
    for _, t in ipairs(d.Teams or {}) do
        for _, id in ipairs(t.Pets or {}) do inTeam[id] = true end
    end
    local restricted = d.PolicyInfo and d.PolicyInfo.ArePaidRandomItemsRestricted
    local policy = m.util and m.util.PolicySecretsEnforced and m.util.PolicyRequiredSecrets or {}
    for _, p in pairs(d.Pets) do
        local pd = p.Name and PetsData[p.Name]
        if pd and not p.Locked and p.XL ~= true and not inTeam[p.Id] and m.eligible(p, pd)
            and not (restricted and table.find(policy, p.Name)) then
            local byName = out[variantOf(p)]
            byName[p.Name] = byName[p.Name] or {}
            table.insert(byName[p.Name], p)
        end
    end
    return out
end

-- picked secret types are kept as one "A|B|C" string (configs only store plain values)
local function pickedSet(m)
    local set = {}
    for n in tostring(Hub.Flags[m.key .. ":Pets"] or ""):gmatch("[^|]+") do set[n] = true end
    return set
end
local function setPicked(m, set)
    local list = {}
    for n in pairs(set) do table.insert(list, n) end
    table.sort(list)
    Hub.Flags[m.key .. ":Pets"] = table.concat(list, "|")
    save()
end

-- choose the pets for one use: picked types of the chosen variant, the biggest stacks first,
-- and inside a type the pets without enchants / with the least XP
local function choosePets(d, m)
    local variant = Hub.Flags[m.key .. ":Variant"] or "Normal"
    local byName = usablePets(d, m)[variant] or {}
    local set = pickedSet(m)
    local names = {}
    for n, list in pairs(byName) do if set[n] then table.insert(names, { n = n, list = list }) end end
    table.sort(names, function(a, b) return #a.list > #b.list end)
    local pool = {}
    for _, e in ipairs(names) do
        table.sort(e.list, function(a, b)
            local ea, eb = type(a.Enchants) == "table" and #a.Enchants or 0, type(b.Enchants) == "table" and #b.Enchants or 0
            if ea ~= eb then return ea < eb end
            return (a.XP or 0) < (b.XP or 0)
        end)
        for _, p in ipairs(e.list) do table.insert(pool, p) end
    end
    local ids = {}
    for i = 1, math.min(m.need, #pool) do ids[i] = pool[i].Id end
    return ids, #pool
end

local function resultName(r)
    if type(r) == "table" then
        return r.Name or (r.Pet and r.Pet.Name) or (r.Item and r.Item.Name) or "a new secret"
    end
    return tostring(r)
end

local function invoke(m, ids)
    local ok, r = pcall(function()
        if m.arg then return RemoteFn:InvokeServer(m.remote, m.arg, ids) end
        return RemoteFn:InvokeServer(m.remote, ids)
    end)
    return ok and r or nil
end

-- no Atlas: fly to the machine's island, stand next to it, use it, come back
local function machineModel(m)
    local w = workspace:FindFirstChild("Worlds")
    local isl = w and w:FindFirstChild("The Overworld")
    isl = isl and isl:FindFirstChild("Islands")
    isl = isl and isl:FindFirstChild(m.island)
    isl = isl and isl:FindFirstChild("Island")
    return isl and isl:FindFirstChild(m.model)
end
local function useWithTrip(m, ids)
    local back = Hub.CurrentPlace and Hub.CurrentPlace()
    Remote:FireServer("Teleport", ("Workspace.Worlds.The Overworld.Islands.%s.Island.Portal.Spawn"):format(m.island))
    local t0 = os.clock()
    while os.clock() - t0 < 10 and not machineModel(m) do task.wait(0.25) end
    local model = machineModel(m)
    local hrp = getChar()
    local r
    if model and hrp then
        local cf = model:GetPivot()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = cf + cf.LookVector * 8 + Vector3.new(0, 4, 0)
        task.wait(0.6)
        r = invoke(m, ids)
    end
    if back and Hub.ReturnTo then Hub.ReturnTo(back) end
    return r
end

-- "until done" goals ----------------------------------------------------
-- Prizes -> Fuses: counts every machine use since the prizes reset, last prize at 150 uses
local PrizesUtil, FUSE_PRIZE_GOAL = nil, 150
pcall(function() PrizesUtil = require(ReplicatedStorage.Shared.Utils.PrizesUtil) end)
pcall(function()
    local best = 0
    for _, p in ipairs(require(ReplicatedStorage.Shared.Data.Prizes).data) do
        if p.Type == "Fuses" then best = math.max(best, p.Requirement or 0) end
    end
    if best > 0 then FUSE_PRIZE_GOAL = best end
end)
local function fusePrizeProgress(d)
    local ok, n = pcall(function() return PrizesUtil:GetProgress(d, "Fuses") end)
    if ok and tonumber(n) then return tonumber(n) end
    local base = d and d.NewPrizesMeta and d.NewPrizesMeta.BaseValues
    return (d and d.RebirthMachineFuses or 0) - (base and base.RebirthMachineFuses or 0)
end
-- Milestones -> Fusing: the open "milestone-fusing-N" quest (the next tier shows up once one is done)
local function fuseMilestone(d)
    for _, q in ipairs(d and d.Quests or {}) do
        if type(q.Id) == "string" and q.Id:match("^milestone%-fusing%-") then
            local t = q.Tasks and q.Tasks[1]
            local need = t and tonumber(t.Amount) or 0
            local have = q.Progress and tonumber(q.Progress[1]) or 0
            return have < need, have, need
        end
    end
    return false
end
local GOALS = {
    Milestone = function(d)
        local open, have, need = fuseMilestone(d)
        return open, open and ("milestone %d/%d"):format(have, need) or nil
    end,
    Quests = function(d)
        local have = fusePrizeProgress(d)
        return have < FUSE_PRIZE_GOAL, ("prizes %d/%d"):format(math.min(have, FUSE_PRIZE_GOAL), FUSE_PRIZE_GOAL)
    end,
}

local function useMachine(m, ids)
    return Hub.WithHatchPaused("QuestBusy", function()
        local r = invoke(m, ids)
        if r == nil and not Hub.HasAtlas() then r = useWithTrip(m, ids) end
        return r
    end)
end

-- UI ------------------------------------------------------------------
for _, m in ipairs(MACHINES) do
    local G = group(QuestsTab, m.title, m.order)
    savedToggle(G, "Auto " .. m.name, ("Uses %d picked secrets whenever the machine is ready"):format(m.need), m.key .. ":Auto", 1)
    m.untilSet = {}
    for i, g in ipairs(m.goals) do
        local title = g == "Milestone" and "Until fuses milestone done" or "Until fuses quests done"
        local desc = g == "Milestone" and "Fuses until the Fusing milestone is complete, then turns off"
            or ("Fuses until Prizes → Fuses reaches %d, then turns off"):format(FUSE_PRIZE_GOAL)
        local flag = m.key .. ":Until" .. g
        m.untilSet[g] = toggle(G, title, desc, flag, saved[flag] == true, 3 + i, function(on)
            save()
            if on and not GOALS[g](getData()) then
                task.defer(function()
                    notify((g == "Milestone" and "Fusing milestone" or "Prizes → Fuses") .. " is already done")
                    if m.untilSet[g] then m.untilSet[g](false) end
                end)
            end
        end)
    end

    local PetList, PetSummary, PetHead = dropdown(G, "Secret pets to use", 3)
    local rows = {}
    local function rebuildPets()
        for _, r in ipairs(rows) do r:Destroy() end
        table.clear(rows)
        local variant = Hub.Flags[m.key .. ":Variant"] or "Normal"
        local byName = usablePets(getData(), m)[variant] or {}
        local set = pickedSet(m)
        local names = {}
        for n in pairs(byName) do table.insert(names, n) end
        for n in pairs(set) do if not byName[n] then table.insert(names, n) end end -- keep picked ones visible to untick
        table.sort(names, function(a, b)
            local ca, cb = byName[a] and #byName[a] or 0, byName[b] and #byName[b] or 0
            if ca ~= cb then return ca > cb end
            return a < b
        end)
        if #names == 0 then
            local c = card(PetList, 32, 1)
            new("TextLabel", {
                Text = "No " .. variant .. " secrets this machine can take", Font = T.Font, TextSize = 12, TextColor3 = T.SubText,
                TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -24, 1, 0), ZIndex = 6, Parent = c,
            })
            table.insert(rows, c)
        end
        for i, n in ipairs(names) do
            local c = card(PetList, 32, i + 1)
            local box = new("Frame", {
                BackgroundColor3 = set[n] and T.Accent or T.Panel, Size = UDim2.fromOffset(18, 18),
                Position = UDim2.new(0, 10, 0.5, -9), ZIndex = 6, Parent = c,
            }, { corner(5), stroke(T.Stroke, 1, 0.4) })
            local tick = new("TextLabel", {
                Text = "✓", Font = T.FontBold, TextSize = 13, TextColor3 = T.Bg, BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1), Visible = set[n] == true, ZIndex = 7, Parent = box,
            })
            new("TextLabel", {
                Text = n, Font = T.Font, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 0),
                Size = UDim2.new(0.7, -36, 1, 0), ZIndex = 6, Parent = c,
            })
            new("TextLabel", {
                Text = "x" .. (byName[n] and #byName[n] or 0), Font = T.Font, TextSize = 11, TextColor3 = T.SubText,
                TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Position = UDim2.new(0.7, 0, 0, 0),
                Size = UDim2.new(0.3, -10, 1, 0), ZIndex = 6, Parent = c,
            })
            bind(c.InputBegan, function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    local s = pickedSet(m)
                    s[n] = not s[n] or nil
                    setPicked(m, s)
                    tick.Visible = s[n] == true
                    box.BackgroundColor3 = s[n] and T.Accent or T.Panel
                end
            end)
            table.insert(rows, c)
        end
    end

    bind(PetHead.MouseButton1Click, function() if PetList.Visible then rebuildPets() end end)
    local setVariant = searchDropdown(G, "Variant", 2, function()
        local all = usablePets(getData(), m)
        local items = {}
        for _, v in ipairs(VARIANTS) do
            local n = 0
            for _, list in pairs(all[v]) do n = n + #list end
            table.insert(items, { name = v, info = n > 0 and (n .. " usable") or "" })
        end
        return items
    end, m.key .. ":Variant", function() rebuildPets() end)
    if Hub.Flags[m.key .. ":Variant"] == nil then setVariant("Normal", true) end

    -- picked types: a plain value flag so configs save / load it
    Hub.Flags[m.key .. ":Pets"] = type(saved[m.key .. ":Pets"]) == "string" and saved[m.key .. ":Pets"] or ""
    Hub.Register(m.key .. ":Pets", "value", function(v)
        Hub.Flags[m.key .. ":Pets"] = type(v) == "string" and v or ""
        rebuildPets()
    end)
    rebuildPets()

    -- header summary + refresh the counts now and then (the inventory changes while hatching)
    task.spawn(function()
        local n = 0
        while Hub.Alive do
            local set, picked = pickedSet(m), {}
            for n in pairs(set) do table.insert(picked, n) end
            table.sort(picked)
            local d = getData()
            local ids, have = choosePets(d, m)
            local variant = Hub.Flags[m.key .. ":Variant"] or "Normal"
            if #picked == 0 then
                PetSummary.Text = "nothing picked — open to choose"
            else
                local extra = {}
                for _, g in ipairs(m.goals) do
                    if Hub.Flags[m.key .. ":Until" .. g] then
                        local _, txt = GOALS[g](d)
                        if txt then table.insert(extra, txt) end
                    end
                end
                PetSummary.Text = ("%s · %s · %d/%d ready%s"):format(variant, table.concat(picked, ", "), math.min(have, m.need), m.need,
                    #extra > 0 and (" · " .. table.concat(extra, " · ")) or "")
            end
            n += 1
            if n % 15 == 0 and PetList.Visible == false then rebuildPets() end
            task.wait(1)
        end
    end)
end

-- Loop ----------------------------------------------------------------
task.spawn(function()
    while Hub.Alive do
        for _, m in ipairs(MACHINES) do
            -- "until" switches: run while their goal is open, switch themselves off once it is done
            local want = Hub.Flags[m.key .. ":Auto"]
            local dd = getData()
            for _, g in ipairs(m.goals) do
                if Hub.Flags[m.key .. ":Until" .. g] and dd then
                    if GOALS[g](dd) then
                        want = true
                    else
                        notify(m.name .. ": " .. (g == "Milestone" and "Fusing milestone" or "Prizes → Fuses") .. " done")
                        m.untilSet[g](false)
                    end
                end
            end
            if want and os.clock() >= (m.retryAt or 0) then
                local d = getData()
                local busy = Hub.BPBusy or Hub.IceBusy or Hub.EnchantBusy or Hub.EventBusy or Hub.AtlasBusy or Hub.QuestBusy
                if d and not busy and serverNow() >= (tonumber(d[m.cooldown]) or 0) then
                    local ids = choosePets(d, m)
                    if #ids >= m.need then
                        Hub.LastMachineUse = { name = m.name, t = os.clock() }
                        local r = useMachine(m, ids)
                        if r ~= nil and r ~= false then
                            notify(m.name .. " → " .. resultName(r))
                            m.retryAt = os.clock() + 5
                        else
                            m.retryAt = os.clock() + 60 -- refused (no Atlas and couldn't reach it, policy, ...)
                        end
                    else
                        m.retryAt = os.clock() + 10
                    end
                end
            end
        end
        task.wait(1)
    end
end)
Hub.QuestMachines = { list = MACHINES, choose = choosePets, usable = usablePets, goals = GOALS } -- for testing
end)()

section(Settings, "Interface", 1)
toggle(Settings, "Snowfall", "Falling snow inside the hub", "Snow", false, 2, function(v) SnowLayer.Visible = v end)
SnowLayer.Visible = false
do
    -- Anti AFK: Roblox fires Idled after ~20 min without input; a fake click resets the timer
    local VirtualUser = game:GetService("VirtualUser")
    local afkClicks = 0
    local afkInfo = toggle(Settings, "Anti AFK", "Prevents the 20-minute idle kick", "AntiAfk", false, 3)
    bind(LP.Idled, function()
        if not Hub.Flags.AntiAfk then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
        afkClicks = afkClicks + 1
    end)
    Hub.AfkClicks = function() return afkClicks end
end
button(Settings, "Unload Hub", "Stop everything and remove the UI", 4, function() Hub.Destroy() end)
do
    local c = card(Settings, 36, 5)
    label(c, "Toggle UI key: RightShift")
end

---------------------------------------------------------------------
-- Window controls
---------------------------------------------------------------------
local minimized = false

-- Resize grip (bottom-right corner)
local Grip = new("TextButton", {
    Text = "◢", Font = T.FontBold, TextSize = 14, TextColor3 = T.Accent, TextTransparency = 0.3,
    BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromOffset(20, 20),
    Position = UDim2.new(1, -20, 1, -20), ZIndex = 20, Parent = Main,
})
-- Shift the window so it is fully visible
local function relPos() return Main.AbsolutePosition - Screen.AbsolutePosition end -- ScreenGui space
local function fitOnScreen()
    local v, p = viewport(), relPos()
    local w, h = winSize.X, minimized and 40 or winSize.Y
    local nx, ny = math.clamp(p.X, 0, math.max(0, v.X - w)), math.clamp(p.Y, 0, math.max(0, v.Y - h))
    if nx ~= p.X or ny ~= p.Y then Main.Position = UDim2.fromOffset(nx, ny) end
end

local function setWinSize(w, h, fromGrip)
    if fromGrip then
        -- grip: grow only up to the screen edge, never push the window around
        local v, p = viewport(), relPos()
        w, h = math.min(w, v.X - p.X - 4), math.min(h, v.Y - p.Y - 4)
    end
    winSize = clampSize(w, h)
    if not minimized then Main.Size = UDim2.fromOffset(winSize.X, winSize.Y) end
    applyLayout()
    if not fromGrip then fitOnScreen() end
end
do
    local resizing, startMouse, startSize
    bind(Grip.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            resizing, startMouse, startSize = true, i.Position, winSize
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if resizing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startMouse
            setWinSize(startSize.X + d.X, startSize.Y + d.Y, true)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then resizing = false end
    end)
end

-- Keep the window on screen when the game window / device is resized
local function keepOnScreen() setWinSize(winSize.X, winSize.Y) end
if Camera then bind(Camera:GetPropertyChangedSignal("ViewportSize"), keepOnScreen) end
Hub.SetSize = setWinSize

bind(MinBtn.MouseButton1Click, function()
    minimized = not minimized
    Grip.Visible = not minimized
    tween(Main, 0.2, { Size = minimized and UDim2.fromOffset(winSize.X, 40) or UDim2.fromOffset(winSize.X, winSize.Y) })
end)
bind(CloseBtn.MouseButton1Click, function() Hub.Destroy() end)
bind(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)

function Hub.Destroy()
    Hub.Alive = false
    if Hub.RestoreHatch then pcall(Hub.RestoreHatch) end
    if Hub.RestoreTeam then task.spawn(pcall, Hub.RestoreTeam) end
    for k in pairs(Hub.Flags) do Hub.Flags[k] = false end
    for _, c in ipairs(Hub.Connections) do pcall(function() c:Disconnect() end) end
    pcall(function() Screen:Destroy() end)
    getgenv().FrostHub = nil
end

---------------------------------------------------------------------
-- Configs: save / load / delete / autoload named setups
---------------------------------------------------------------------
;(function() -- own function scope: the top level is at the 200-locals limit
local CfgGroup = group(Settings, "💾  Configs", 10)
local CfgStatus = statusLine(CfgGroup, 1)

local function isCfgFlag(k) return type(k) == "string" and k:sub(1, 4) == "Cfg:" end
local function configNames()
    local out = {}
    pcall(function()
        for _, f in ipairs(listfiles(Hub.CfgDir)) do
            local name = tostring(f):gsub("\\", "/"):match("([^/]+)%.json$")
            if name then table.insert(out, name) end
        end
    end)
    table.sort(out)
    return out
end
local function autoloadName()
    local ok, n = pcall(function() return isfile(Hub.AutoloadFile) and readfile(Hub.AutoloadFile) or "" end)
    return ok and n or ""
end

-- every control's current value
local function snapshot()
    local out = {}
    for k, v in pairs(Hub.Flags) do
        local t = type(v)
        if type(k) == "string" and not isCfgFlag(k) and (t == "boolean" or t == "number" or t == "string") then out[k] = v end
    end
    return out
end

-- values first, then switches off, then switches on (so loops start with the right selections)
local function apply(cfg)
    for flag, kind in pairs(Hub.SetterKind) do
        if not isCfgFlag(flag) then
            if kind == "value" and cfg[flag] ~= nil then pcall(Hub.Setters[flag], cfg[flag])
            elseif kind == "check" then pcall(Hub.Setters[flag], cfg[flag] == true) end
        end
    end
    for flag, kind in pairs(Hub.SetterKind) do
        if kind == "switch" and not isCfgFlag(flag) and Hub.Flags[flag] and cfg[flag] ~= true then
            pcall(Hub.Setters[flag], false)
        end
    end
    task.wait(0.3)
    -- Auto Hatch / Auto Gifts first: the battle pass farm decides what to do based on them
    for _, flag in ipairs({ "AutoHatch", "AutoGifts" }) do
        if Hub.Setters[flag] and not Hub.Flags[flag] and cfg[flag] == true then pcall(Hub.Setters[flag], true) end
    end
    task.wait(0.2)
    for flag, kind in pairs(Hub.SetterKind) do
        if kind == "switch" and not isCfgFlag(flag) and not Hub.Flags[flag] and cfg[flag] == true then
            pcall(Hub.Setters[flag], true)
        end
    end
end

local lastWritten
local function write(name)
    Hub.EnsureDirs()
    local json = HttpService:JSONEncode(snapshot())
    local ok = pcall(function() writefile(Hub.CfgPath(name), json) end)
    if ok then lastWritten = json end
    return ok
end
local function read(name)
    local ok, cfg = pcall(function() return HttpService:JSONDecode(readfile(Hub.CfgPath(name))) end)
    return ok and type(cfg) == "table" and cfg or nil
end

-- name box
local nameCard = card(CfgGroup, 56, 2)
new("TextLabel", {
    Text = "Config name", Font = T.FontBold, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 16), ZIndex = 6, Parent = nameCard,
})
local NameBox = new("TextBox", {
    Text = Hub.LoadedConfig or "", PlaceholderText = "e.g. hatch-farm", Font = T.Font, TextSize = 12, TextColor3 = T.Text,
    PlaceholderColor3 = T.SubText, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = T.Panel, Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -24, 0, 24), ZIndex = 6, Parent = nameCard,
}, { corner(6), stroke(T.Stroke, 1, 0.5), new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })
local function typedName()
    return (NameBox.Text:gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

searchDropdown(CfgGroup, "Saved configs", 3, function()
    local items, auto = {}, autoloadName()
    for _, n in ipairs(configNames()) do
        local tags = {}
        if n == Hub.LoadedConfig then table.insert(tags, "loaded") end
        if n == auto then table.insert(tags, "autoload") end
        table.insert(items, { name = n, info = table.concat(tags, " · "), here = n == Hub.LoadedConfig })
    end
    return items
end, "Cfg:Selected", function(v) NameBox.Text = v end)

smallButtons(CfgGroup, 4, {
    { "Save", function()
        local name = typedName()
        if name == "" then notify("Type a config name first") return end
        if write(name) then
            Hub.LoadedConfig = name
            notify("Config saved: " .. name)
        else
            notify("Couldn't save the config")
        end
    end },
    { "Load", function()
        local name = typedName()
        local cfg = name ~= "" and read(name)
        if not cfg then notify("No config named \"" .. name .. "\"") return end
        Hub.LoadedConfig = name
        lastWritten = HttpService:JSONEncode(cfg)
        task.spawn(apply, cfg)
        notify("Config loaded: " .. name)
    end },
    { "Delete", function()
        local name = typedName()
        if name == "" or not pcall(function() delfile(Hub.CfgPath(name)) end) then notify("No config named \"" .. name .. "\"") return end
        if autoloadName() == name then pcall(function() delfile(Hub.AutoloadFile) end) end
        if Hub.LoadedConfig == name then Hub.LoadedConfig = nil end
        notify("Config deleted: " .. name)
    end },
    { "Autoload", function()
        local name = typedName()
        if autoloadName() == name or name == "" then
            pcall(function() delfile(Hub.AutoloadFile) end)
            notify("Autoload off — the hub starts with everything off")
        elseif read(name) then
            Hub.EnsureDirs()
            pcall(function() writefile(Hub.AutoloadFile, name) end)
            notify("Autoload: " .. name)
        else
            notify("Save the config first")
        end
    end },
})
toggle(CfgGroup, "Auto-save loaded config", "Writes every change into the loaded config", "Cfg:AutoSave", false, 5)

task.spawn(function()
    while Hub.Alive do
        local auto = autoloadName()
        CfgStatus.Text = ("Config: %s · autoload: %s"):format(Hub.LoadedConfig or "none", auto ~= "" and auto or "off")
        if Hub.Flags["Cfg:AutoSave"] and Hub.LoadedConfig then
            local json = HttpService:JSONEncode(snapshot())
            if json ~= lastWritten then write(Hub.LoadedConfig) end
        end
        task.wait(2)
    end
end)

-- autoload: apply the whole config once the UI exists (also turns on its switches)
if Hub.LoadedConfig then
    lastWritten = HttpService:JSONEncode(saved)
    task.spawn(apply, saved)
end
Hub.ConfigApply, Hub.ConfigSnapshot = apply, snapshot -- for testing
end)()


selectTab("Christmas")
notify("Frost Hub loaded — RightShift to hide")
