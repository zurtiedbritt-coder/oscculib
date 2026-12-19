local cloneref = cloneref or clonereference or function(i) return i end
local function S(n) return cloneref(game:GetService(n)) end
local Players, TweenService, UIS = S("Players"), S("TweenService"), S("UserInputService")
local RunService, HttpService, GuiService = S("RunService"), S("HttpService"), S("GuiService")
local CoreGui, Lighting, Stats = S("CoreGui"), S("Lighting"), S("Stats")
local LP = Players.LocalPlayer

local genv = (getgenv and getgenv()) or _G
for _, k in ipairs({ "oscc", "NovaUI" }) do
    local old = genv[k]
    if type(old) == "table" and old.Unload then pcall(function() old:Unload() end) end
end

local Lib = {
    Name = "os.cc", Build = "dev", Version = "1.0.0", Folder = "os.cc",
    Flags = {}, Elements = {}, Connections = {}, KeyHandlers = {}, KeybindEntries = {}, Rainbow = {},
    ThemeObjs = {}, Gradients = {}, Hooks = {},

    MenuGlow = 0.35, BgBlur = 0, Snow = false, Unloaded = false, _z = 100, Windows = {}, Panels = {},
}
genv.oscc = Lib

Lib.Settings = {
    MenuKey = Enum.KeyCode.RightShift,
    Font = "ProggyTiny",
    Theme = "Sakura",
    Animations = true,
    AnimSpeed = 1,
    UIScale = 1,
    TextOutline = true,
    ShowInactiveKeybinds = true,
    Snow = true,
    MenuGlow = 0.35,
    BgBlur = 0,
    HideAllKey = Enum.KeyCode.End,
    UnloadKey = nil,
    DisableOnUnload = true,
    ConfirmUnload = true,
    Mobile = "auto",
    MobileButton = true,
    AutoFit = true,
}
if type(genv.oscc_settings) == "table" then
    for k, v in pairs(genv.oscc_settings) do Lib.Settings[k] = v end
end
if Lib.Settings.Mobile == "auto" or Lib.Settings.Mobile == nil then
    Lib.IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
else
    Lib.IsMobile = Lib.Settings.Mobile == true
end
if Lib.IsMobile and not (type(genv.oscc_settings) == "table" and genv.oscc_settings.Font) then
    Lib.Settings.Font = "ProggyClean"
end
Lib.MenuGlow, Lib.BgBlur = Lib.Settings.MenuGlow, Lib.Settings.BgBlur
Lib.Scales = {}
Lib._userScale = Lib.Settings.UIScale

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function Preset(accent, shine, gtop, gbot, grab)
    return {
        Accent = accent, Shine = shine, Outline = rgb(0, 0, 0), TextOutline = rgb(0, 0, 0), Border = rgb(38, 38, 38),
        Background = rgb(14, 14, 14), BgTop = rgb(25, 25, 25), BgBot = rgb(12, 12, 12), ChildFill = rgb(19, 19, 19),
        ChildTop = rgb(24, 24, 24), ChildBot = rgb(16, 16, 16), Grab = grab or accent, Text = rgb(230, 230, 230),
        TextDim = rgb(122, 122, 122), GradTop = gtop, GradBot = gbot,
    }
end
Lib.Presets = {
    Sakura   = Preset(rgb(214, 120, 158), rgb(252, 214, 228), rgb(240, 152, 188), rgb(180, 88, 128), rgb(232, 140, 176)),
    Ocean    = Preset(rgb(84, 150, 232), rgb(208, 228, 255), rgb(114, 176, 246), rgb(52, 106, 196)),
    Mint     = Preset(rgb(92, 210, 160), rgb(212, 255, 236), rgb(124, 232, 182), rgb(48, 156, 116)),
    Lavender = Preset(rgb(160, 130, 230), rgb(234, 222, 255), rgb(188, 162, 246), rgb(118, 92, 198)),
    Blood    = Preset(rgb(204, 52, 64), rgb(255, 204, 204), rgb(232, 72, 84), rgb(146, 28, 40)),
    Gold     = Preset(rgb(222, 176, 82), rgb(255, 242, 204), rgb(242, 202, 104), rgb(176, 132, 48)),
    Mono     = Preset(rgb(200, 200, 200), rgb(255, 255, 255), rgb(228, 228, 228), rgb(148, 148, 148)),
    Cherry   = Preset(rgb(232, 70, 110), rgb(255, 210, 222), rgb(250, 96, 132), rgb(170, 40, 78)),
    Vapor    = Preset(rgb(120, 220, 232), rgb(255, 190, 240), rgb(240, 130, 220), rgb(90, 180, 230)),
    Toxic    = Preset(rgb(170, 230, 60), rgb(240, 255, 200), rgb(196, 246, 90), rgb(110, 170, 30)),
    Ice      = Preset(rgb(150, 210, 255), rgb(240, 250, 255), rgb(190, 230, 255), rgb(100, 160, 220)),
}
Lib.PresetOrder = { "Sakura", "Ocean", "Mint", "Lavender", "Blood", "Gold", "Mono", "Cherry", "Vapor", "Toxic", "Ice" }
Lib.ThemeKeys = {
    { "Accent", "Accent" }, { "Shine", "Shine" }, { "Outline", "Outline" }, { "Text Outline", "TextOutline" },
    { "Border", "Border" }, { "Background", "Background" }, { "Bg Top", "BgTop" }, { "Bg Bot", "BgBot" },
    { "Child Fill", "ChildFill" }, { "Child Top", "ChildTop" }, { "Child Bot", "ChildBot" }, { "Grab", "Grab" },
    { "Text", "Text" }, { "Text Dim", "TextDim" }, { "Grad Top", "GradTop" }, { "Grad Bot", "GradBot" },
}
Lib.ThemeName = Lib.Presets[Lib.Settings.Theme] and Lib.Settings.Theme or "Sakura"
Lib.Theme = table.clone(Lib.Presets[Lib.ThemeName])

Lib.FontObjs = {}
Lib.FontPresets = {
    { "ProggyTiny", 10, "https://github.com/bluescan/proggyfonts/raw/master/ProggyOriginal/ProggyTiny.ttf" },
    { "ProggyClean", 13, "https://github.com/bluescan/proggyfonts/raw/master/ProggyOriginal/ProggyClean.ttf" },
    { "PixelifySans", 12, "https://raw.githubusercontent.com/google/fonts/main/ofl/pixelifysans/PixelifySans%5Bwght%5D.ttf" },
    { "Arial", 11 },
    { "Gotham", 11 },
}
local function FetchFont(name, url)
    if name == "Arial" then return Font.fromEnum(Enum.Font.Arial) end
    if name == "Gotham" then return Font.fromEnum(Enum.Font.GothamMedium) end
    assert(getcustomasset and writefile and isfile and isfolder and makefolder, "no fs")
    if not isfolder(Lib.Folder) then makefolder(Lib.Folder) end
    if not isfolder(Lib.Folder .. "/fonts") then makefolder(Lib.Folder .. "/fonts") end
    local ttf = Lib.Folder .. "/fonts/" .. name .. ".ttf"
    if not isfile(ttf) then
        local okg, data = pcall(function() return game:HttpGet(url) end)
        if not okg then data = HttpGet(url) end
        assert(type(data) == "string" and #data > 5000, "download failed")
        writefile(ttf, data)
    end
    local json = Lib.Folder .. "/fonts/" .. name .. ".json"
    writefile(json, HttpService:JSONEncode({ name = name, faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } } }))
    local font = Font.new(getcustomasset(json), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    local p = Instance.new("GetTextBoundsParams")
    p.Text, p.Font, p.Size, p.Width = "abc", font, 12, 999
    pcall(function() S("TextService"):GetTextBoundsAsync(p) end)
    return font
end
local function PresetFont(name)
    for _, f in ipairs(Lib.FontPresets) do
        if f[1] == name then
            local ok, font = pcall(FetchFont, f[1], f[3])
            if ok and font then return font, f[2] end
        end
    end
end
Lib.FontName = Lib.Settings.Font
Lib.Font, Lib.TextSize = PresetFont(Lib.FontName)
if not Lib.Font then Lib.FontName, Lib.Font, Lib.TextSize = "Arial", Font.fromEnum(Enum.Font.Arial), 11 end
function Lib:SetFont(name)
    local font, size = PresetFont(name)
    if not font then return false end
    self.FontName, self.Font, self.TextSize = name, font, size
    for o, delta in pairs(self.FontObjs) do
        if o.Parent then
            pcall(function() o.FontFace = font o.TextSize = size + delta end)
        else
            self.FontObjs[o] = nil
        end
    end
    return true
end
function Lib:SetTextOutline(on)
    self.Settings.TextOutline = on
    for o in pairs(self.FontObjs) do pcall(function() o.TextStrokeTransparency = on and 0.35 or 1 end) end
end
function Lib:_ApplyScale()
    local x = self._userScale or 1
    if self.Settings.AutoFit and self._fit then x = math.min(x, self._fit) end
    x = math.max(x, 0.5)
    self.Settings.UIScale = x
    for _, sc in ipairs(self.Scales) do sc.Scale = x end
end
function Lib:SetUIScale(x)
    self._userScale = x
    self:_ApplyScale()
end
local SymbolFont = Font.fromEnum(Enum.Font.GothamBold)

local function SafeCall(fn, ...)
    local ok, e = pcall(fn, ...)
    if not ok then warn("[os.cc] " .. tostring(e)) end
end
function Lib:Connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(self.Connections, c)
    return c
end
local function Tween(o, t, props, style)
    if t == 0 then
        for k, v in pairs(props) do o[k] = v end
        return
    end
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function Anim(t)
    if not Lib.Settings.Animations then return 0 end
    return t / math.max(Lib.Settings.AnimSpeed or 1, 0.1)
end
Lib.Anim = Anim

local function New(class, props, children)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    if o:IsA("GuiButton") then o.AutoButtonColor = false end
    local isText = o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
    if isText then
        o.FontFace = Lib.Font
        o.TextSize = Lib.TextSize
        local hasBg = props and (props.BackgroundColor3 ~= nil or (props.Theme and props.Theme.BackgroundColor3 ~= nil))
        o.BackgroundTransparency = hasBg and 0 or 1
        o.TextStrokeTransparency = Lib.Settings.TextOutline and 0.35 or 1
        o.TextXAlignment = Enum.TextXAlignment.Left
        o.TextColor3 = Lib.Theme.Text
        Lib.ThemeObjs[o] = { TextStrokeColor3 = "TextOutline" }
        o.TextStrokeColor3 = Lib.Theme.TextOutline
    end
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        elseif k == "Theme" then
            local map = Lib.ThemeObjs[o] or {}
            for p, key in pairs(v) do
                map[p] = key
                o[p] = Lib.Theme[key]
            end
            Lib.ThemeObjs[o] = map
        else
            o[k] = v
        end
    end
    if isText and not (props and props.FontFace) then Lib.FontObjs[o] = o.TextSize - Lib.TextSize end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end
Lib.New = New

local function Seq(keys)
    local kp = {}
    for _, k in ipairs(keys) do kp[#kp + 1] = ColorSequenceKeypoint.new(k[1], Lib.Theme[k[2]]) end
    return ColorSequence.new(kp)
end
local function Grad(parent, keys, rot, transp)
    local g = Instance.new("UIGradient")
    g.Rotation = rot or 90
    g.Color = Seq(keys)
    if transp then g.Transparency = transp end
    g.Parent = parent
    Lib.Gradients[g] = keys
    return g
end
local function SetGrad(g, keys)
    Lib.Gradients[g] = keys
    g.Color = Seq(keys)
end
local GRAD = { { 0, "GradTop" }, { 1, "GradBot" } }
local OFF = { { 0, "Border" }, { 1, "ChildFill" } }

local function Pad(t, b, l, r)
    return New("UIPadding", {
        PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0),
        PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
    })
end
local function List(pad, dir, h, v)
    return New("UIListLayout", {
        Padding = UDim.new(0, pad or 0), FillDirection = dir or Enum.FillDirection.Vertical,
        HorizontalAlignment = h or Enum.HorizontalAlignment.Left, VerticalAlignment = v or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end
local function Text(parent, text, props)
    props = props or {}
    props.Parent = parent
    props.Text = text
    props.Size = props.Size or UDim2.new(1, 0, 0, Lib.TextSize)
    return New("TextLabel", props)
end

local function Box(parent, mode, props)
    props = props or {}
    local auto = mode == "Y" and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
    local inner = mode == "Y" and UDim2.new(1, 0, 0, 0) or UDim2.fromScale(1, 1)
    local outer = New(props.Button and "TextButton" or "Frame", {
        Parent = parent, Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero,
        Size = props.Size or UDim2.new(1, 0, 0, 0), AutomaticSize = auto, ZIndex = props.ZIndex or 1,
        LayoutOrder = props.LayoutOrder or 0, Name = props.Name or "Box", Theme = { BackgroundColor3 = "Outline" },
        Text = props.Button and "" or nil,
    }, { Pad(1, 1, 1, 1) })
    local border = New("Frame", { Parent = outer, Size = inner, AutomaticSize = auto, Theme = { BackgroundColor3 = "Border" } }, { Pad(1, 1, 1, 1) })
    local fill = New("Frame", { Parent = border, Size = inner, AutomaticSize = auto, BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = props.Clip or false })
    local g = Grad(fill, { { 0, props.Top or "BgTop" }, { 1, props.Bot or "BgBot" } }, 90)
    return outer, fill, g
end
Lib.Box = Box

local function Fit(outer, content, minW)
    local function upd()
        local s = content.AbsoluteSize
        outer.Size = UDim2.fromOffset(math.max(minW or 0, s.X + 4), s.Y + 4)
    end
    content:GetPropertyChangedSignal("AbsoluteSize"):Connect(upd)
    upd()
end

local function HoverBorder(outer, trigger)
    local border = outer:FindFirstChildOfClass("Frame")
    if not border then return end
    trigger = trigger or outer
    trigger.MouseEnter:Connect(function() Tween(border, Anim(0.12), { BackgroundColor3 = Lib.Theme.Accent }) end)
    trigger.MouseLeave:Connect(function() Tween(border, Anim(0.12), { BackgroundColor3 = Lib.Theme.Border }) end)
end

local function AccentLine(parent, opts)
    opts = opts or {}
    local l = New("Frame", {
        Parent = parent, Name = "AccentLine", Size = UDim2.new(1, 0, 0, 1), ZIndex = 3,
        Position = opts.Bottom and UDim2.new(0, 0, 1, -1) or UDim2.new(), BackgroundColor3 = Color3.new(1, 1, 1),
    })
    local tr
    if opts.Fade then
        tr = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 1) })
    elseif opts.Center then
        tr = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
    end
    Grad(l, { { 0, "Accent" }, { 0.5, "Shine" }, { 1, "Accent" } }, 0, tr)
    return l
end

Lib.Icons = {
    user = { "...###...", "..#####..", "..#####..", "...###...", ".........", ".#######.", "#########", "#########", "#########" },
    globe = { "..#####..", ".#..#..#.", "#..#.#..#", "#########", "#..#.#..#", "#########", "#..#.#..#", ".#..#..#.", "..#####.." },
    crosshair = { "....#....", "..#####..", ".#..#..#.", ".#.....#.", "###.#.###", ".#.....#.", ".#..#..#.", "..#####..", "....#...." },
    spark = { "....#....", "....#....", "...###...", "..#####..", "#########", "..#####..", "...###...", "....#....", "....#...." },
    gear = { "...#.#...", ".#.###.#.", "..#####..", "####.####", "###...###", "####.####", "..#####..", ".#.###.#.", "...#.#..." },
    eye = { ".........", "..#####..", ".#.....#.", "#..###..#", "#..###..#", ".#.....#.", "..#####..", ".........", "........." },
    home = { "....#....", "...###...", "..#####..", ".#######.", "#########", ".##...##.", ".##...##.", ".##...##.", ".#######." },
    sword = { "........#", ".......##", "......##.", ".....##..", "#...##...", ".#.##....", "..##.....", ".##.#....", "#....#..." },
    folder = { ".........", "###......", "#########", "#.......#", "#.......#", "#.......#", "#.......#", "#########", "........." },
    star = { "....#....", "...###...", "...###...", "#########", ".#######.", "..#####..", "..##.##..", ".##...##.", "#.......#" },
    heart = { ".........", ".##...##.", "####.####", "#########", "#########", ".#######.", "..#####..", "...###...", "....#...." },
    bolt = { ".....##..", "....##...", "...##....", "..#####..", "....##...", "...##....", "..##.....", ".##......", "#........" },
}
Lib._iconPixels = {}
function Lib:Icon(parent, name, props)
    local bmp = self.Icons[name]
    if not bmp then return nil end
    props = props or {}
    local px = props.Scale or 1
    local holder = New("Frame", {
        Parent = parent, Size = UDim2.fromOffset(9 * px, 9 * px), BackgroundTransparency = 1, LayoutOrder = props.LayoutOrder or 0,
        Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero,
    })
    local pixels = {}
    for y, row in ipairs(bmp) do
        local x = 1
        while x <= #row do
            if row:sub(x, x) == "#" then
                local start = x
                while x < #row and row:sub(x + 1, x + 1) == "#" do x += 1 end
                table.insert(pixels, New("Frame", {
                    Parent = holder, Position = UDim2.fromOffset((start - 1) * px, (y - 1) * px),
                    Size = UDim2.fromOffset((x - start + 1) * px, px), BackgroundColor3 = props.Color or self.Theme.TextDim,
                }))
            end
            x += 1
        end
    end
    self._iconPixels[holder] = pixels
    return holder
end
function Lib:SetIconColor(icon, color)
    for _, p in ipairs(self._iconPixels[icon] or {}) do p.BackgroundColor3 = color end
end

local function PointerPos(input)
    if input and input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(input.Position.X, input.Position.Y)
    end
    return UIS:GetMouseLocation() - GuiService:GetGuiInset()
end
local function ToScreen(v) return v + GuiService:GetGuiInset() end
local function Over(gui)
    if not gui or not gui.Parent then return false end
    local m, p, s = PointerPos(), gui.AbsolutePosition, gui.AbsoluteSize
    return m.X >= p.X and m.Y >= p.Y and m.X <= p.X + s.X and m.Y <= p.Y + s.Y
end
local function IsClick(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function IsMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function Follows(drag, i)
    if not drag then return false end
    if drag.UserInputType == Enum.UserInputType.Touch then return i == drag end
    return i.UserInputType == Enum.UserInputType.MouseMovement
end
local function Releases(drag, i)
    if not drag then return false end
    if drag.UserInputType == Enum.UserInputType.Touch then return i == drag end
    return i.UserInputType == Enum.UserInputType.MouseButton1
end

function Lib:_Front(holder)
    self._z += 1
    holder.ZIndex = self._z
end

local function Draggable(handle, target)
    local drag, start, startPos
    pcall(function() handle.Active = true target.Active = true end)
    handle.InputBegan:Connect(function(i)
        if IsClick(i) and not drag then
            drag, start, startPos = i, PointerPos(i), target.Position
            Lib:_Front(target)
            Lib:_ClosePopup()
        end
    end)
    Lib:Connect(UIS.InputEnded, function(i) if Releases(drag, i) then drag = nil end end)
    Lib:Connect(UIS.InputChanged, function(i)
        if Follows(drag, i) then
            local d = PointerPos(i) - start
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

local function DragInput(hit, ref, onUpdate, onStart, onEnd)
    local drag
    pcall(function() hit.Active = true end)
    local function upd(i)
        local p, ap, as = PointerPos(i), ref.AbsolutePosition, ref.AbsoluteSize
        onUpdate(math.clamp((p.X - ap.X) / math.max(as.X, 1), 0, 1), math.clamp((p.Y - ap.Y) / math.max(as.Y, 1), 0, 1))
    end
    hit.InputBegan:Connect(function(i)
        if IsClick(i) and not drag then
            drag = i
            if onStart then onStart() end
            upd(i)
        end
    end)
    Lib:Connect(UIS.InputEnded, function(i)
        if Releases(drag, i) then
            drag = nil
            if onEnd then onEnd() end
        end
    end)
    Lib:Connect(UIS.InputChanged, function(i) if Follows(drag, i) then upd(i) end end)
end

local KeyShort = {
    MouseButton1 = "m1", MouseButton2 = "m2", MouseButton3 = "m3", LeftShift = "lshift", RightShift = "rshift",
    LeftControl = "lctrl", RightControl = "rctrl", LeftAlt = "lalt", RightAlt = "ralt", Return = "enter",
    CapsLock = "caps", Backquote = "`", Insert = "ins", Delete = "del", PageUp = "pgup", PageDown = "pgdn",
}
local function KeyName(k) return k and (KeyShort[k.Name] or k.Name:lower()) or "-" end
local function SerializeKey(k) return k and ((k.EnumType == Enum.KeyCode and "KeyCode." or "UserInputType.") .. k.Name) or nil end
local function ParseKey(s)
    if typeof(s) == "EnumItem" then return s end
    if type(s) ~= "string" then return nil end
    local kind, name = s:match("^(%w+)%.(%w+)$")
    local ok, v = pcall(function()
        if kind == "UserInputType" then return Enum.UserInputType[name] end
        return Enum.KeyCode[name or s]
    end)
    return ok and v or nil
end
local function InputKey(i)
    if i.UserInputType == Enum.UserInputType.Keyboard then return i.KeyCode end
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then return t end
end
local function ListenForKey(done)
    Lib._listening = true
    local c
    c = UIS.InputBegan:Connect(function(i)
        local r
        if i.UserInputType == Enum.UserInputType.Keyboard then
            r = (i.KeyCode == Enum.KeyCode.Escape and "cancel") or (i.KeyCode == Enum.KeyCode.Backspace and "clear") or i.KeyCode
        else
            r = InputKey(i)
            if not r then return end
        end
        c:Disconnect()
        task.delay(0.1, function() Lib._listening = false end)
        done(r)
    end)
    table.insert(Lib.Connections, c)
end

function Lib:_Refresh()
    for o, map in pairs(self.ThemeObjs) do
        if o.Parent then
            for p, key in pairs(map) do pcall(function() o[p] = self.Theme[key] end) end
        else
            self.ThemeObjs[o] = nil
        end
    end
    for g, keys in pairs(self.Gradients) do
        if g.Parent then pcall(function() g.Color = Seq(keys) end) else self.Gradients[g] = nil end
    end
    for _, fn in ipairs(self.Hooks) do pcall(fn) end
end
function Lib:SetTheme(name)
    local p = type(name) == "table" and name or self.Presets[name]
    if not p then return end
    for k, v in pairs(p) do self.Theme[k] = v end
    if type(name) == "string" then self.ThemeName = name end
    self:_Refresh()
    if self._themePickers then
        for key, picker in pairs(self._themePickers) do picker:Set(self.Theme[key], nil, true) end
    end
end
function Lib:SetThemeColor(key, c)
    self.Theme[key] = c
    self:_Refresh()
end

local function GuiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    if pcall(function() local f = Instance.new("Folder") f.Parent = CoreGui f:Destroy() end) then return CoreGui end
    return LP:WaitForChild("PlayerGui")
end
local Gui = New("ScreenGui", {
    Name = HttpService:GenerateGUID(false):sub(1, 8), ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
pcall(function() if protect_gui then protect_gui(Gui) end end)
Gui.Parent = GuiParent()
Lib.Gui = Gui

Lib.SnowLayer = New("Frame", { Parent = Gui, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Visible = false })
Lib.PopupLayer = New("Frame", { Parent = Gui, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5000 })
local NotifyHolder = New("Frame", {
    Parent = Gui, Position = UDim2.fromOffset(8, 28), Size = UDim2.new(0, 300, 1, -36), BackgroundTransparency = 1, ZIndex = 4000,
}, { List(4) })

local TipOuter, TipFill = Box(Gui, "XY", { ZIndex = 6000, Top = "Background", Bot = "Background" })
TipOuter.Visible = false
local TipText = Text(TipFill, "", { Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY })
Pad(2, 2, 5, 5).Parent = TipText
Fit(TipOuter, TipText)
function Lib:_Tip(obj, text)
    if not text or Lib.IsMobile then return end
    obj.MouseEnter:Connect(function()
        TipText.Text = text
        TipOuter.Visible = true
        self._tipOwner = obj
    end)
    obj.MouseLeave:Connect(function() if self._tipOwner == obj then TipOuter.Visible = false end end)
end

local Blur = Instance.new("BlurEffect")
Blur.Size = 0
Blur.Name = HttpService:GenerateGUID(false):sub(1, 8)
pcall(function() Blur.Parent = Lighting end)
function Lib:_UpdateBlur()
    local any = false
    for _, w in ipairs(self.Windows) do if w.Visible then any = true end end
    Blur.Size = (any and not self.AllHidden) and self.BgBlur or 0
end

function Lib:SetAllVisible(v)
    self.AllHidden = not v
    self:_ClosePopup()
    Gui.Enabled = v
    self:_UpdateBlur()
end

function Lib:_OpenPopup(frame, owner, onClose, follow)
    self:_ClosePopup()
    self.Popup = { Frame = frame, Owner = owner, OnClose = onClose, Follow = follow }
    if follow then follow() end
    if Lib.Settings.Animations then
        local sc = Instance.new("UIScale")
        sc.Scale = 0.92
        sc.Parent = frame
        Tween(sc, Anim(0.14), { Scale = 1 }, Enum.EasingStyle.Quint)
    end
end
function Lib:_ClosePopup()
    local p = self.Popup
    if not p then return end
    self.Popup = nil
    if p.OnClose then SafeCall(p.OnClose) end
    p.Frame:Destroy()
end

function Lib:_Menu(owner, items, width)
    width = width or math.max(owner.AbsoluteSize.X, 90)
    local h = #items * 14 + 6
    local outer, fill = Box(self.PopupLayer, "fixed", { Size = UDim2.fromOffset(width, h), Top = "Background", Bot = "Background" })
    AccentLine(fill)
    local holder = New("Frame", { Parent = fill, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, { List(0), Pad(2, 2, 5, 5) })
    for i, it in ipairs(items) do
        local b = New("TextButton", {
            Parent = holder, Size = UDim2.new(1, 0, 0, 14), Text = it.Text, LayoutOrder = i,
            TextColor3 = it.Active and Lib.Theme.Accent or Lib.Theme.TextDim,
        })
        b.MouseEnter:Connect(function() if not it.Active then b.TextColor3 = Lib.Theme.Text end end)
        b.MouseLeave:Connect(function() b.TextColor3 = it.Active and Lib.Theme.Accent or Lib.Theme.TextDim end)
        b.MouseButton1Click:Connect(function()
            Lib:_ClosePopup()
            if it.Callback then SafeCall(it.Callback) end
        end)
    end
    self:_OpenPopup(outer, owner, nil, function()
        local p = ToScreen(owner.AbsolutePosition)
        local vp = Gui.AbsoluteSize
        local x = math.clamp(p.X + owner.AbsoluteSize.X - width, 0, vp.X - width)
        local y = p.Y + owner.AbsoluteSize.Y + 2
        if y + h > vp.Y then y = p.Y - h - 2 end
        outer.Position = UDim2.fromOffset(x, y)
    end)
    return outer
end

function Lib:_AddKey(h)
    table.insert(self.KeyHandlers, h)
    return h
end
Lib:Connect(UIS.InputBegan, function(i)
    if Lib.Popup and IsClick(i) and not Over(Lib.Popup.Frame) and not Over(Lib.Popup.Owner) then
        Lib:_ClosePopup()
    end
    if Lib._listening or UIS:GetFocusedTextBox() then return end
    local k = InputKey(i)
    if not k then return end
    for _, h in ipairs(Lib.KeyHandlers) do
        if not h.Dead and h.GetKey() == k then
            h.Held = true
            if h.Began then task.spawn(SafeCall, h.Began) end
        end
    end
end)
Lib:Connect(UIS.InputEnded, function(i)
    local k = InputKey(i)
    if not k then return end
    for _, h in ipairs(Lib.KeyHandlers) do
        if not h.Dead and h.Held and h.GetKey() == k then
            h.Held = false
            if h.Ended then task.spawn(SafeCall, h.Ended) end
        end
    end
end)

local fps, frames, acc, rainbowAcc = 0, 0, 0, 0
local flakes = {}
Lib:Connect(RunService.RenderStepped, function(dt)
    frames += 1
    acc += dt
    if acc >= 0.5 then
        fps = math.floor(frames / acc + 0.5)
        frames, acc = 0, 0
        if Lib._statsTick then SafeCall(Lib._statsTick) end
    end
    if TipOuter.Visible then
        local m = UIS:GetMouseLocation()
        TipOuter.Position = UDim2.fromOffset(m.X + 12, m.Y + 12)
    end
    if Lib.Popup and Lib.Popup.Follow then SafeCall(Lib.Popup.Follow) end
    if Lib.Settings.Animations then
        local rot = (os.clock() * 45 * (Lib.Settings.AnimSpeed or 1)) % 360
        for _, w in ipairs(Lib.Windows) do if w.RimGrad then w.RimGrad.Rotation = rot end end
    end
    rainbowAcc += dt
    if #Lib.Rainbow > 0 and rainbowAcc >= 1 / 30 then
        rainbowAcc = 0
        local hue = (os.clock() * 0.15) % 1
        for _, p in ipairs(Lib.Rainbow) do SafeCall(p._RainbowStep, p, hue) end
    end
    if Lib.Snow then
        local t = os.clock()
        for _, f in ipairs(flakes) do
            f.y += f.sp * dt
            f.x += math.sin(t * f.fr + f.ph) * 0.0006
            if f.y > 1.02 then f.y, f.x = -0.02, math.random() end
            f.obj.Position = UDim2.fromScale(f.x % 1, f.y)
        end
    end
end)
Lib:Connect(RunService.Heartbeat, function()
    if Lib._hudTick then SafeCall(Lib._hudTick) end
end)

function Lib:SetSnow(on)
    self.Snow = on
    if on and #flakes == 0 then
        for _ = 1, 110 do
            local s = math.random(1, 3)
            local o = New("Frame", {
                Parent = self.SnowLayer, Size = UDim2.fromOffset(s, s), BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = math.random(15, 65) / 100, ZIndex = 1,
            }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
            table.insert(flakes, { obj = o, x = math.random(), y = math.random(), sp = 0.04 + s * 0.025 + math.random() * 0.03, fr = math.random() * 1.5 + 0.5, ph = math.random() * 6.28 })
        end
    end
    self.SnowLayer.Visible = on
end

function Lib:Notify(opts, duration)
    if type(opts) == "string" then opts = { Title = opts, Duration = duration } end
    local dur = opts.Duration or 4
    local slot = New("Frame", { Parent = NotifyHolder, Size = UDim2.fromOffset(300, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 4000 })
    local outer, fill = Box(slot, "XY", { ZIndex = 4000, Position = UDim2.fromOffset(-320, 0) })
    New("UISizeConstraint", { Parent = outer, MinSize = Vector2.new(140, 0) })
    AccentLine(fill, { Fade = true })
    local body = New("Frame", { Parent = fill, Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1 }, { List(1), Pad(3, 3, 4, 6) })
    Fit(outer, body, 140)
    local prog = New("Frame", {
        Parent = fill, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3,
    })
    Grad(prog, GRAD, 0)
    Tween(prog, dur, { Size = UDim2.new(0, 0, 0, 1) }, Enum.EasingStyle.Linear)
    local row = New("Frame", { Parent = body, Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, LayoutOrder = 1 }, { List(0, Enum.FillDirection.Horizontal) })
    local title = Text(row, opts.Title or "", { Size = UDim2.new(0, 0, 0, Lib.TextSize), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Theme = { TextColor3 = "Text" } })
    New("Frame", { Parent = row, Size = UDim2.fromOffset(18, 1), BackgroundTransparency = 1, LayoutOrder = 2 })
    local timer = Text(row, "0.0s", { Size = UDim2.new(0, 0, 0, Lib.TextSize), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, Theme = { TextColor3 = "TextDim" } })
    if opts.Content then
        Text(body, opts.Content, { Size = UDim2.new(0, 0, 0, Lib.TextSize), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Theme = { TextColor3 = "TextDim" } })
    end

    task.defer(function()
        local w = math.max(outer.AbsoluteSize.X - 14, 0)
        row.AutomaticSize = Enum.AutomaticSize.Y
        row.Size = UDim2.fromOffset(w, 0)
        timer.LayoutOrder = 3
        local spacer = row:FindFirstChildOfClass("Frame")
        if spacer then spacer.Size = UDim2.fromOffset(math.max(w - title.TextBounds.X - timer.TextBounds.X, 6), 1) end
    end)
    Tween(outer, 0.25, { Position = UDim2.new() }, Enum.EasingStyle.Quint)
    local born = os.clock()
    task.spawn(function()
        while outer.Parent and os.clock() - born < dur do
            timer.Text = string.format("%.1fs", os.clock() - born)
            task.wait(0.1)
        end
        if not outer.Parent then return end
        Tween(outer, 0.25, { Position = UDim2.fromOffset(-320, 0) }, Enum.EasingStyle.Quint)
        task.wait(0.25)
        slot:Destroy()
    end)
end

local function FS() return writefile and readfile and isfile and isfolder and makefolder end
function Lib:_Folder()
    if not FS() then return false end
    if not isfolder(self.Folder) then makefolder(self.Folder) end
    if not isfolder(self.Folder .. "/configs") then makefolder(self.Folder .. "/configs") end
    return true
end
function Lib:_Serialize()
    local d = {}
    for flag, el in pairs(self.Elements) do
        if not el.IgnoreConfig then
            local t = el.Type
            if t == "Toggle" or t == "Slider" or t == "Input" or t == "Dropdown" then
                d[flag] = { T = t, V = el.Value }
            elseif t == "Keybind" then
                d[flag] = { T = t, V = SerializeKey(el.Value), M = el.Mode }
            elseif t == "ColorPicker" then
                d[flag] = { T = t, V = el.Value:ToHex(), A = el.Transparency, R = el.Rainbow }
            end
        end
    end
    return d
end
function Lib:_Deserialize(d)
    for flag, v in pairs(d) do
        local el = self.Elements[flag]
        if el and el.Type == v.T then
            SafeCall(function()
                if v.T == "Keybind" then
                    if v.M then el:SetMode(v.M) end
                    el:Set(ParseKey(v.V))
                elseif v.T == "ColorPicker" then
                    el:Set(Color3.fromHex(v.V), v.A)
                    el:SetRainbow(v.R == true)
                else
                    el:Set(v.V)
                end
            end)
        end
    end
end
function Lib:SaveConfig(name)
    if not name or name:gsub("%s", "") == "" then return false, "enter a name" end
    if not self:_Folder() then return false, "no file functions" end
    writefile(self.Folder .. "/configs/" .. name .. ".json", HttpService:JSONEncode(self:_Serialize()))
    return true, "saved " .. name
end
function Lib:LoadConfig(name)
    if not name or name == "" then return false, "pick a config" end
    if not self:_Folder() then return false, "no file functions" end
    local p = self.Folder .. "/configs/" .. name .. ".json"
    if not isfile(p) then return false, "not found" end
    local ok, d = pcall(function() return HttpService:JSONDecode(readfile(p)) end)
    if not ok then return false, "corrupted config" end
    self:_Deserialize(d)
    return true, "loaded " .. name
end
function Lib:DeleteConfig(name)
    if not name or name == "" then return false, "pick a config" end
    if not (self:_Folder() and delfile) then return false, "no file functions" end
    local p = self.Folder .. "/configs/" .. name .. ".json"
    if not isfile(p) then return false, "not found" end
    delfile(p)
    return true, "deleted " .. name
end
function Lib:GetConfigs()
    local out = {}
    if not (self:_Folder() and listfiles) then return out end
    for _, f in ipairs(listfiles(self.Folder .. "/configs")) do
        local n = tostring(f):match("([^/\\]+)%.json$")
        if n then table.insert(out, n) end
    end
    table.sort(out)
    return out
end
function Lib:SetAutoload(name)
    if not self:_Folder() then return false, "no file functions" end
    writefile(self.Folder .. "/autoload.txt", name or "")
    return true, (name and name ~= "") and ("autoload: " .. name) or "autoload cleared"
end
function Lib:GetAutoload()
    if not self:_Folder() then return nil end
    local p = self.Folder .. "/autoload.txt"
    if isfile(p) and readfile(p) ~= "" then return readfile(p) end
end
function Lib:LoadAutoload()
    local n = self:GetAutoload()
    if n then
        local ok = self:LoadConfig(n)
        if ok then self:Notify({ Title = "config", Content = "autoloaded " .. n }) end
    end
end

function Lib:OnUnload(fn)
    self._onUnload = self._onUnload or {}
    table.insert(self._onUnload, fn)
end

function Lib:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    self._listening = false
    self:_ClosePopup()
    if self.Settings.DisableOnUnload then
        for _, el in pairs(self.Elements) do
            if type(el) == "table" and el.Type == "Toggle" and el.Value and el.Set then
                pcall(function() el:Set(false) end)
            end
        end
    end
    for _, fn in ipairs(self._onUnload or {}) do SafeCall(fn) end
    for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
    table.clear(self.Connections)
    table.clear(self.KeyHandlers)
    table.clear(self.Rainbow)
    pcall(function() Blur:Destroy() end)
    pcall(function() if self._mbtnGui then self._mbtnGui:Destroy() end end)
    local wait = 0
    if self.Settings.Animations then
        for _, w in ipairs(self.Windows) do
            if w.Visible then pcall(function() w:SetVisible(false) end) wait = Anim(0.16) end
        end
    end
    local function destroy()
        pcall(function() Gui:Destroy() end)
        table.clear(self.ThemeObjs)
        table.clear(self.Gradients)
        table.clear(self.FontObjs)
    end
    if wait > 0 then task.delay(wait, destroy) else destroy() end
    if genv.oscc == self then genv.oscc = nil end
end
Lib.Close = Lib.Unload
Lib.Destroy = Lib.Unload

local Section = {}
Section.__index = Section
Lib.SectionClass = Section

local function Fire(el, ...)
    if el.Flag then Lib.Flags[el.Flag] = el.Value end
    if el.Callback then task.spawn(SafeCall, el.Callback, ...) end
    for _, fn in ipairs(el._l) do task.spawn(SafeCall, fn, ...) end
end
function Section:_Next()
    self._order += 1
    return self._order
end
local function Row(sec, h)
    return New("Frame", { Parent = sec.Content, Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = sec:_Next() })
end
local function Register(sec, el, opts)
    el.Name = el.Name or opts.Name
    el.Flag = opts.Flag
    el.IgnoreConfig = opts.IgnoreConfig
    if el.Flag then
        Lib.Elements[el.Flag] = el
        Lib.Flags[el.Flag] = el.Value
    end
    if sec and sec.Elements then table.insert(sec.Elements, el) end
    if el.Frame then Lib:_Tip(el.Frame, opts.Tooltip) end
    function el:OnChanged(fn) table.insert(self._l, fn) end
    function el:SetVisible(v) if self.Frame then self.Frame.Visible = v ~= false end end
    return el
end

local Modes = { "toggle", "hold", "always" }
local function CreateKeybind(parent, opts, toggle)
    local el = {
        Type = "Keybind", Value = ParseKey(opts.Default), Mode = (opts.Mode or (toggle and "toggle" or "press")):lower(),
        State = false, Callback = opts.Callback, _l = {}, Name = opts.Name or (toggle and toggle.Name) or "keybind",
    }
    local chip = New("TextButton", {
        Parent = parent, Size = UDim2.fromOffset(0, 11), AutomaticSize = Enum.AutomaticSize.X, Text = "",
        LayoutOrder = 10, Theme = { BackgroundColor3 = "Outline" },
    }, { Pad(1, 1, 1, 1) })
    local cf = New("Frame", { Parent = chip, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Theme = { BackgroundColor3 = "ChildFill" } }, { Pad(0, 0, 4, 4) })
    local label = Text(cf, KeyName(el.Value), {
        Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, TextSize = Lib.TextSize - 1,
        TextYAlignment = Enum.TextYAlignment.Center, Theme = { TextColor3 = "TextDim" },
    })
    el.Frame = chip
    local function SetState(s)
        if toggle then
            toggle:Set(s)
        elseif el.State ~= s then
            el.State = s
            if el.Callback then task.spawn(SafeCall, el.Callback, s) end
        end
        Lib:_RefreshKeybinds()
    end
    function el:Set(k, silent)
        self.Value = ParseKey(k)
        label.Text = KeyName(self.Value)
        if self.Flag then Lib.Flags[self.Flag] = self.Value end
        if not silent then
            if opts.ChangedCallback then task.spawn(SafeCall, opts.ChangedCallback, self.Value) end
            for _, fn in ipairs(self._l) do task.spawn(SafeCall, fn, self.Value) end
        end
        Lib:_RefreshKeybinds()
    end
    function el:Get() return self.Value end
    function el:GetState() return toggle and toggle.Value or self.State end
    function el:SetMode(m)
        m = tostring(m):lower()
        if m ~= "press" and not table.find(Modes, m) then return end
        self.Mode = m
        if m == "always" then SetState(true) elseif not toggle then SetState(false) end
        Lib:_RefreshKeybinds()
    end
    chip.MouseButton1Click:Connect(function()
        if Lib._listening then return end
        local listening = true
        label.TextColor3 = Lib.Theme.Accent
        task.spawn(function()
            local t = 0
            while listening and not Lib.Unloaded do
                t += 1
                label.Text = string.rep(".", t % 3 + 1)
                task.wait(0.22)
            end
        end)
        ListenForKey(function(r)
            listening = false
            label.TextColor3 = Lib.Theme.TextDim
            if r == "cancel" then el:Set(el.Value, true) elseif r == "clear" then el:Set(nil) else el:Set(r) end
        end)
    end)
    chip.MouseButton2Click:Connect(function()
        local items = {}
        for _, m in ipairs(el.Mode == "press" and { "press" } or Modes) do
            table.insert(items, { Text = m, Active = el.Mode == m, Callback = function() el:SetMode(m) end })
        end
        table.insert(items, { Text = "clear bind", Callback = function() el:Set(nil) end })
        Lib:_Menu(chip, items, 80)
    end)
    chip.MouseEnter:Connect(function() if not Lib._listening then label.TextColor3 = Lib.Theme.Text end end)
    chip.MouseLeave:Connect(function() if not Lib._listening then label.TextColor3 = Lib.Theme.TextDim end end)
    Lib:_Tip(chip, "click to bind · right-click for mode")
    el._handler = Lib:_AddKey({
        GetKey = function() return el.Value end,
        Began = function()
            if el.Mode == "press" then
                if el.Callback then task.spawn(SafeCall, el.Callback) end
            elseif el.Mode == "toggle" then
                SetState(not el:GetState())
            elseif el.Mode == "hold" then
                SetState(true)
            end
        end,
        Ended = function() if el.Mode == "hold" then SetState(false) end end,
    })
    if el.Mode ~= "press" then
        table.insert(Lib.KeybindEntries, {
            Name = el.Name, Key = function() return el.Value end, Mode = function() return el.Mode end,
            Active = function() return el:GetState() end,
        })
    end
    if el.Mode == "always" then task.defer(SetState, true) end
    return el
end

local function CreateColor(parent, opts)
    local def = opts.Default or Color3.new(1, 1, 1)
    if type(def) == "string" then def = Color3.fromHex(def) end
    local hasAlpha = opts.Transparency ~= nil
    local el = {
        Type = "ColorPicker", Value = def, Transparency = opts.Transparency or 0, Rainbow = false,
        Callback = opts.Callback, _l = {}, Name = opts.Name or "color",
    }
    local h, s, v = def:ToHSV()
    local sw = New("TextButton", { Parent = parent, Size = UDim2.fromOffset(18, 9), Text = "", LayoutOrder = 20, Theme = { BackgroundColor3 = "Outline" } })
    local swFill = New("Frame", { Parent = sw, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), BackgroundColor3 = def })
    New("UIGradient", { Parent = swFill, Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170)) })
    el.Frame = sw
    local ui

    local function Update(silent)
        local c = Color3.fromHSV(h, s, v)
        el.Value = c
        swFill.BackgroundColor3 = c
        swFill.BackgroundTransparency = el.Transparency * 0.8
        if ui then
            ui.SV.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            ui.SVC.Position = UDim2.fromScale(s, 1 - v)
            ui.HC.Position = UDim2.new(0, -1, h, 0)
            if ui.A then
                ui.A.BackgroundColor3 = c
                ui.AC.Position = UDim2.new(0, -1, el.Transparency, 0)
            end
            if not ui.Hex:IsFocused() then ui.Hex.Text = "#" .. c:ToHex():lower() end
            SetGrad(ui.RG, el.Rainbow and GRAD or OFF)
        end
        if not silent then Fire(el, c, el.Transparency) end
    end
    function el:Set(c, t, silent)
        if type(c) == "string" then c = Color3.fromHex(c) end
        if typeof(c) == "Color3" then h, s, v = c:ToHSV() end
        if t ~= nil then self.Transparency = math.clamp(t, 0, 1) end
        Update(silent)
    end
    function el:Get() return self.Value, self.Transparency end
    function el:SetRainbow(on)
        self.Rainbow = on
        local i = table.find(Lib.Rainbow, self)
        if on and not i then table.insert(Lib.Rainbow, self) elseif not on and i then table.remove(Lib.Rainbow, i) end
        Update(true)
    end
    function el:_RainbowStep(hue)
        h = hue
        if s < 0.1 then s = 0.8 end
        if v < 0.1 then v = 1 end
        Update()
    end

    local function Open()
        local W = hasAlpha and 184 or 170
        local outer, fill = Box(Lib.PopupLayer, "fixed", { Size = UDim2.fromOffset(W, 156), Top = "Background", Bot = "Background" })
        AccentLine(fill)
        local SV = New("TextButton", {
            Parent = fill, Position = UDim2.fromOffset(4, 5), Size = UDim2.fromOffset(130, 120), Text = "",
            BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        })
        New("Frame", { Parent = SV, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, { New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
        New("Frame", { Parent = SV, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0) }, { New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
        New("UIStroke", { Parent = SV, Thickness = 1, Theme = { Color = "Outline" } })
        local SVC = New("Frame", { Parent = SV, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 }, {
            New("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0) }),
        })
        local keys = {}
        for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1)) end
        local Hue = New("TextButton", { Parent = fill, Position = UDim2.fromOffset(140, 5), Size = UDim2.fromOffset(10, 120), Text = "", BackgroundColor3 = Color3.new(1, 1, 1) }, {
            New("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys) }), New("UIStroke", { Thickness = 1, Theme = { Color = "Outline" } }),
        })
        local HC = New("Frame", { Parent = Hue, Size = UDim2.new(1, 2, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 }, { New("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0) }) })
        local A, AC
        if hasAlpha then
            local back = New("Frame", { Parent = fill, Position = UDim2.fromOffset(156, 5), Size = UDim2.fromOffset(10, 120), BackgroundColor3 = Color3.fromRGB(90, 90, 90) }, {
                New("UIStroke", { Thickness = 1, Theme = { Color = "Outline" } }),
            })
            A = New("TextButton", { Parent = back, Size = UDim2.fromScale(1, 1), Text = "", BackgroundColor3 = el.Value }, { New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }) })
            AC = New("Frame", { Parent = back, Size = UDim2.new(1, 2, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 }, { New("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0) }) })
        end
        local hexOuter, hexFill = Box(fill, "fixed", { Position = UDim2.fromOffset(4, 131), Size = UDim2.fromOffset(84, 15), Top = "ChildTop", Bot = "ChildBot" })
        local Hex = New("TextBox", { Parent = hexFill, Position = UDim2.fromOffset(3, 0), Size = UDim2.new(1, -3, 1, 0), Text = "", ClearTextOnFocus = false, Theme = { TextColor3 = "Text" } })
        local rb = New("TextButton", { Parent = fill, Position = UDim2.fromOffset(94, 131), Size = UDim2.fromOffset(70, 15), Text = "" })
        local rbBox = New("Frame", { Parent = rb, Position = UDim2.fromOffset(0, 3), Size = UDim2.fromOffset(9, 9), Theme = { BackgroundColor3 = "Outline" } })
        local rbFill = New("Frame", { Parent = rbBox, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), BackgroundColor3 = Color3.new(1, 1, 1) })
        local RG = Grad(rbFill, el.Rainbow and GRAD or OFF, 90)
        Text(rb, "rainbow", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 1, 0), Theme = { TextColor3 = "TextDim" } })
        ui = { SV = SV, SVC = SVC, HC = HC, A = A, AC = AC, Hex = Hex, RG = RG }

        DragInput(SV, SV, function(x, y) s, v = x, 1 - y Update() end)
        DragInput(Hue, Hue, function(_, y) h = math.clamp(y, 0, 0.999) Update() end)
        if A then DragInput(A, A, function(_, y) el.Transparency = math.floor(y * 100 + 0.5) / 100 Update() end) end
        Hex.FocusLost:Connect(function()
            local ok, c = pcall(Color3.fromHex, (Hex.Text:gsub("#", "")))
            if ok and c then el:Set(c) else Update(true) end
        end)
        rb.MouseButton1Click:Connect(function() el:SetRainbow(not el.Rainbow) end)
        Update(true)
        Lib:_OpenPopup(outer, sw, function() ui = nil end, function()
            local p = ToScreen(sw.AbsolutePosition)
            local vp = Gui.AbsoluteSize
            local x = math.clamp(p.X + sw.AbsoluteSize.X - W, 0, vp.X - W)
            local y = p.Y + sw.AbsoluteSize.Y + 3
            if y + 156 > vp.Y then y = p.Y - 159 end
            outer.Position = UDim2.fromOffset(x, y)
        end)
    end
    sw.MouseButton1Click:Connect(function()
        if Lib.Popup and Lib.Popup.Owner == sw then Lib:_ClosePopup() else Open() end
    end)
    Update(true)
    if opts.Rainbow then el:SetRainbow(true) end
    return el
end

function Section:Toggle(opts)
    opts = opts or {}
    local el = { Type = "Toggle", Value = opts.Default == true, Callback = opts.Callback, _l = {}, Name = opts.Name or "toggle" }
    local row = Row(self, 13)
    el.Frame = row
    local hit = New("TextButton", { Parent = row, Size = UDim2.fromScale(1, 1), Text = "" })
    local cb = New("Frame", { Parent = row, Position = UDim2.fromOffset(1, 2), Size = UDim2.fromOffset(9, 9), Theme = { BackgroundColor3 = "Outline" } })
    local cbFill = New("Frame", { Parent = cb, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), BackgroundColor3 = Color3.new(1, 1, 1) })
    local g = Grad(cbFill, OFF, 90)
    local label = Text(row, el.Name, { Position = UDim2.fromOffset(15, 0), Size = UDim2.new(1, -15, 1, 0) })
    local addons = New("Frame", {
        Parent = row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -1, 0, 1), Size = UDim2.fromOffset(0, 11),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 2,
    }, { List(3, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
    local hovering = false
    local function Render()
        SetGrad(g, el.Value and GRAD or OFF)
        label.TextColor3 = (el.Value or hovering) and Lib.Theme.Text or Lib.Theme.TextDim
    end
    table.insert(Lib.Hooks, Render)
    hit.MouseEnter:Connect(function()
        hovering = true
        Render()
        Tween(cb, Anim(0.1), { BackgroundColor3 = Lib.Theme.Accent })
    end)
    hit.MouseLeave:Connect(function()
        hovering = false
        Render()
        Tween(cb, Anim(0.1), { BackgroundColor3 = Lib.Theme.Outline })
    end)
    function el:Set(v, silent)
        v = v == true
        local changed = v ~= self.Value
        self.Value = v
        Render()
        Lib:_RefreshKeybinds()
        if changed and not silent then Fire(self, v) end
    end
    function el:Get() return self.Value end
    function el:Toggle() self:Set(not self.Value) end
    function el:AddKeybind(o)
        o = o or {}
        local k = CreateKeybind(addons, o, el)
        if o.Flag then Register(nil, k, o) end
        el.Keybind = k
        return el
    end
    function el:AddColorPicker(o)
        o = o or {}
        o.Name = o.Name or el.Name
        local c = CreateColor(addons, o)
        Register(nil, c, o)
        el.Colors = el.Colors or {}
        table.insert(el.Colors, c)
        return el
    end
    hit.MouseButton1Click:Connect(function() el:Toggle() end)
    Render()
    Register(self, el, opts)
    if opts.Keybind then el:AddKeybind({ Default = opts.Keybind, Mode = opts.Mode, Flag = opts.Flag and (opts.Flag .. "_key") }) end
    if el.Value and el.Callback then task.spawn(SafeCall, el.Callback, true) end
    return el
end

function Section:Slider(opts)
    opts = opts or {}
    local min, max, inc = opts.Min or 0, opts.Max or 100, opts.Increment or opts.Rounding or 1
    local dec = 0
    do
        local str = tostring(inc)
        local p = str:find("%.")
        if p then dec = #str - p end
    end
    local suffix = opts.Suffix or ""
    local el = { Type = "Slider", Callback = opts.Callback, _l = {}, Name = opts.Name or "slider" }
    local row = Row(self, 24)
    el.Frame = row
    Text(row, el.Name, { Size = UDim2.new(1, -40, 0, 12), Theme = { TextColor3 = "Text" } })
    local valueLabel = Text(row, "", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(60, 12),
        TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 1, Theme = { TextColor3 = "TextDim" },
    })
    local bar = New("TextButton", { Parent = row, Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 9), Text = "", Theme = { BackgroundColor3 = "Outline" } })
    local track = New("Frame", { Parent = bar, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), BackgroundColor3 = Color3.new(1, 1, 1) })
    Grad(track, { { 0, "ChildFill" }, { 1, "Border" } }, 90)
    local fillF = New("Frame", { Parent = track, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
    Grad(fillF, GRAD, 90)
    local function fmt(x) return (dec == 0 and tostring(math.floor(x + 0.5)) or string.format("%." .. dec .. "f", x)) .. suffix end
    local function round(x)
        x = math.clamp(x, min, max)
        x = math.floor((x - min) / inc + 0.5) * inc + min
        return tonumber(string.format("%." .. dec .. "f", math.clamp(x, min, max)))
    end
    local active, hovering = false, false
    local function ShowValue() Tween(valueLabel, 0.12, { TextTransparency = (active or hovering) and 0 or 1 }) end
    function el:Set(x, silent)
        x = round(tonumber(x) or self.Value or min)
        local changed = x ~= self.Value
        self.Value = x
        Tween(fillF, Anim(0.07), { Size = UDim2.fromScale(max == min and 0 or (x - min) / (max - min), 1) })
        valueLabel.Text = fmt(x)
        if changed and not silent then Fire(self, x) end
    end
    function el:Get() return self.Value end
    DragInput(bar, bar, function(x) el:Set(min + (max - min) * x) end, function() active = true ShowValue() end, function() active = false ShowValue() end)
    bar.MouseEnter:Connect(function() hovering = true ShowValue() end)
    bar.MouseLeave:Connect(function() hovering = false ShowValue() end)
    el:Set(opts.Default or min, true)
    return Register(self, el, opts)
end

function Section:Dropdown(opts)
    opts = opts or {}
    local multi = opts.Multi or false
    local el = { Type = "Dropdown", Options = table.clone(opts.Options or opts.Values or {}), Multi = multi, Callback = opts.Callback, _l = {}, Name = opts.Name or "dropdown" }
    el.Value = multi and {} or nil
    local hasLabel = opts.Name ~= nil and opts.HideLabel ~= true
    local row = Row(self, hasLabel and 27 or 14)
    el.Frame = row
    if hasLabel then Text(row, el.Name, { Size = UDim2.new(1, 0, 0, 12), Theme = { TextColor3 = "Text" } }) end
    local boxOuter, boxFill = Box(row, "fixed", { Button = true, Position = UDim2.fromOffset(0, hasLabel and 13 or 0), Size = UDim2.new(1, 0, 0, 14), Top = "ChildTop", Bot = "ChildBot" })
    HoverBorder(boxOuter)
    local shown = Text(boxFill, "", { Position = UDim2.fromOffset(3, 0), Size = UDim2.new(1, -16, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "Text" } })
    local arrow = New("TextLabel", {
        Parent = boxFill, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 0), Size = UDim2.new(0, 8, 1, 0),
        Text = "▼", FontFace = SymbolFont, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = "Text" },
    })
    local function IsSel(o) if multi then return table.find(el.Value, o) ~= nil end return el.Value == o end
    local function Display()
        if multi then
            shown.Text = #el.Value == 0 and (opts.Placeholder or "none") or table.concat(el.Value, ", ")
        else
            shown.Text = el.Value ~= nil and tostring(el.Value) or (opts.Placeholder or "none")
        end
        shown.TextColor3 = ((multi and #el.Value > 0) or (not multi and el.Value ~= nil)) and Lib.Theme.Text or Lib.Theme.TextDim
    end
    table.insert(Lib.Hooks, Display)
    local items
    local function StyleItems()
        if not items then return end
        for _, it in ipairs(items) do
            it.L.TextColor3 = IsSel(it.O) and Lib.Theme.Accent or (it.H and Lib.Theme.Text or Lib.Theme.TextDim)
        end
    end
    local function SortMulti()
        table.sort(el.Value, function(a, b) return (table.find(el.Options, a) or 1e9) < (table.find(el.Options, b) or 1e9) end)
    end
    local function Commit(silent)
        if el.Flag then Lib.Flags[el.Flag] = el.Value end
        Display()
        StyleItems()
        if not silent then Fire(el, multi and table.clone(el.Value) or el.Value) end
    end
    local function Open()
        local w = boxOuter.AbsoluteSize.X
        local n = math.min(#el.Options, opts.MaxVisible or 8)
        local hgt = math.max(n, 1) * 14 + 6
        local outer, fill = Box(Lib.PopupLayer, "fixed", { Size = UDim2.fromOffset(w, hgt), Top = "Background", Bot = "Background" })
        local sf = New("ScrollingFrame", {
            Parent = fill, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 2,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Theme = { ScrollBarImageColor3 = "Grab" },
        }, { List(0), Pad(2, 2, 3, 3) })
        items = {}
        for i, o in ipairs(el.Options) do
            local b = New("TextButton", { Parent = sf, Size = UDim2.new(1, -4, 0, 14), Text = "", LayoutOrder = i })
            local it = { O = o, L = Text(b, tostring(o), { Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd }) }
            b.MouseEnter:Connect(function() it.H = true StyleItems() end)
            b.MouseLeave:Connect(function() it.H = false StyleItems() end)
            b.MouseButton1Click:Connect(function()
                if multi then
                    local idx = table.find(el.Value, o)
                    if idx then table.remove(el.Value, idx) else table.insert(el.Value, o) end
                    SortMulti()
                    Commit()
                else
                    if el.Value == o and opts.AllowNone then el.Value = nil else el.Value = o end
                    Commit()
                    Lib:_ClosePopup()
                end
            end)
            table.insert(items, it)
        end
        StyleItems()
        arrow.Rotation = 180
        Lib:_OpenPopup(outer, boxOuter, function() items = nil arrow.Rotation = 0 end, function()
            local p = ToScreen(boxOuter.AbsolutePosition)
            local y = p.Y + boxOuter.AbsoluteSize.Y - 1
            if y + hgt > Gui.AbsoluteSize.Y then y = p.Y - hgt + 1 end
            outer.Position = UDim2.fromOffset(p.X, y)
        end)
    end
    boxOuter.MouseButton1Click:Connect(function()
        if Lib.Popup and Lib.Popup.Owner == boxOuter then Lib:_ClosePopup() else Open() end
    end)
    function el:Set(v, silent)
        if multi then
            if type(v) ~= "table" then v = v ~= nil and { v } or {} end
            self.Value = {}
            for _, o in ipairs(v) do if table.find(self.Options, o) and not table.find(self.Value, o) then table.insert(self.Value, o) end end
            SortMulti()
        else
            self.Value = (v ~= nil and table.find(self.Options, v)) and v or nil
        end
        Commit(silent)
    end
    function el:Get() return multi and table.clone(self.Value) or self.Value end
    function el:Refresh(list, keep)
        self.Options = table.clone(list or {})
        if Lib.Popup and Lib.Popup.Owner == boxOuter then Lib:_ClosePopup() end
        if keep then self:Set(self.Value, true) else self.Value = multi and {} or nil Commit(true) end
    end
    if opts.Default ~= nil then el:Set(opts.Default, true) else Commit(true) end
    return Register(self, el, opts)
end

function Section:Button(opts)
    opts = opts or {}
    local el = { Type = "Button", Callback = opts.Callback, _l = {}, Name = opts.Name or "button" }
    local row = Row(self, 15)
    el.Frame = row
    local outer, fill, g = Box(row, "fixed", { Button = true, Size = UDim2.fromScale(1, 1), Top = "ChildTop", Bot = "ChildBot" })
    HoverBorder(outer)
    local label = Text(fill, el.Name, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    local confirming = false
    outer.MouseEnter:Connect(function() if not confirming then label.TextColor3 = Lib.Theme.Accent end end)
    outer.MouseLeave:Connect(function() if not confirming then label.TextColor3 = Lib.Theme.Text end end)
    outer.MouseButton1Click:Connect(function()
        if opts.Confirm and not confirming then
            confirming = true
            label.Text = "are you sure?"
            label.TextColor3 = Lib.Theme.Accent
            task.delay(2, function()
                if confirming then confirming = false label.Text = el.Name label.TextColor3 = Lib.Theme.Text end
            end)
            return
        end
        confirming = false
        label.Text = el.Name
        SetGrad(g, GRAD)
        task.delay(0.12, function() SetGrad(g, { { 0, "ChildTop" }, { 1, "ChildBot" } }) end)
        Fire(el)
    end)
    table.insert(Lib.Hooks, function() if not confirming then label.TextColor3 = Lib.Theme.Text end end)
    return Register(self, el, opts)
end

function Section:Input(opts)
    opts = opts or {}
    local el = { Type = "Input", Value = tostring(opts.Default or ""), Callback = opts.Callback, _l = {}, Name = opts.Name or "input" }
    local hasLabel = opts.Name ~= nil
    local row = Row(self, hasLabel and 27 or 14)
    el.Frame = row
    if hasLabel then Text(row, el.Name, { Size = UDim2.new(1, 0, 0, 12), Theme = { TextColor3 = "Text" } }) end
    local inOuter, fill = Box(row, "fixed", { Position = UDim2.fromOffset(0, hasLabel and 13 or 0), Size = UDim2.new(1, 0, 0, 14), Top = "ChildTop", Bot = "ChildBot", Clip = true })
    HoverBorder(inOuter)
    local box = New("TextBox", {
        Parent = fill, Position = UDim2.fromOffset(3, 0), Size = UDim2.new(1, -6, 1, 0), Text = el.Value,
        PlaceholderText = opts.Placeholder or "", ClearTextOnFocus = false, Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextDim" },
    })
    local function San(t)
        if opts.Numeric then t = t:gsub("[^%d%.%-]", "") end
        if opts.MaxLength then t = t:sub(1, opts.MaxLength) end
        return t
    end
    function el:Set(t, silent)
        t = San(tostring(t or ""))
        local changed = t ~= self.Value
        self.Value = t
        if box.Text ~= t then box.Text = t end
        if changed and not silent then Fire(self, t) end
    end
    function el:Get() return self.Value end
    box:GetPropertyChangedSignal("Text"):Connect(function()
        local s2 = San(box.Text)
        if s2 ~= box.Text then box.Text = s2 return end
        if opts.Finished == false then el:Set(s2) end
    end)
    box.FocusLost:Connect(function() el:Set(box.Text) end)
    return Register(self, el, opts)
end
Section.Textbox = Section.Input

local function LabelRow(sec, name)
    local row = Row(sec, 13)
    local label = Text(row, name, { Size = UDim2.new(1, -40, 1, 0), Theme = { TextColor3 = "Text" } })
    local addons = New("Frame", {
        Parent = row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -1, 0, 1), Size = UDim2.fromOffset(0, 11),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
    }, { List(3, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
    return row, addons, label
end
function Section:Keybind(opts)
    opts = opts or {}
    local row, addons = LabelRow(self, opts.Name or "keybind")
    local el = CreateKeybind(addons, opts)
    el.Frame = row
    return Register(self, el, opts)
end
function Section:ColorPicker(opts)
    opts = opts or {}
    local row, addons = LabelRow(self, opts.Name or "color")
    local el = CreateColor(addons, opts)
    el.Frame = row
    return Register(self, el, opts)
end
Section.Colorpicker = Section.ColorPicker
for _, nm in ipairs({ "Toggle", "Slider", "Dropdown", "Button", "Input", "Keybind", "ColorPicker", "Label" }) do
    Section["Add" .. nm] = function(self, ...) return Section[nm](self, ...) end
end
Section.AddTextbox = Section.AddInput

function Section:Label(text, opts)
    if type(text) == "table" then opts, text = text, text.Text end
    opts = opts or {}
    local el = { Type = "Label", _l = {}, Name = text }
    local row = New("Frame", { Parent = self.Content, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self:_Next() })
    local l = Text(row, text, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, RichText = true,
        TextXAlignment = opts.Center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        Theme = { TextColor3 = opts.Dim == false and "Text" or "TextDim" },
    })
    el.Frame = row
    function el:Set(t) self.Name = t l.Text = t end
    return Register(self, el, opts)
end
function Section:Divider()
    local row = Row(self, 7)
    New("Frame", { Parent = row, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 1), Theme = { BackgroundColor3 = "Border" } })
    return { Frame = row }
end

local function Panel(title, props)
    props = props or {}
    local outer, fill = Box(Gui, "Y", { Position = props.Position, AnchorPoint = props.AnchorPoint, Size = UDim2.fromOffset(props.Width or 150, 0), ZIndex = props.ZIndex or 30 })
    AccentLine(fill)
    local body = New("Frame", { Parent = fill, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, { List(0) })
    table.insert(Lib.Scales, New("UIScale", { Parent = outer, Scale = Lib.Settings.UIScale }))
    local header = New("TextButton", { Parent = body, Size = UDim2.new(1, 0, 0, 16), Text = "", LayoutOrder = 0 })
    local tl = Text(header, title, {
        Position = UDim2.fromOffset(props.CenterTitle and 0 or 6, 1), Size = UDim2.new(1, props.CenterTitle and 0 or -6, 1, -1),
        TextXAlignment = props.CenterTitle and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left, Theme = { TextColor3 = "Text" },
    })
    local content = New("Frame", { Parent = body, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, {
        List(props.Gap or 2), Pad(1, 6, 6, 6),
    })
    Draggable(header, outer)
    outer.Visible = props.Visible ~= false
    local sec = setmetatable({ Content = content, _order = 0, Elements = {} }, Section)
    return { Holder = outer, Fill = fill, Content = content, Header = header, Title = tl, Section = sec }
end
Lib.Panel = Panel

function Lib:_RefreshKeybinds()
    local p = self._kb
    if not p then return end
    for _, c in ipairs(p.Content:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    local n = 0
    for _, e in ipairs(self.KeybindEntries) do
        if e.Key() or e.Mode() == "always" then
            n += 1
            local on = e.Active()
            if not on and not self.Settings.ShowInactiveKeybinds then n -= 1 continue end
            local row = New("Frame", { Parent = p.Content, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, LayoutOrder = n })
            if on then
                local bar = New("Frame", { Parent = row, Position = UDim2.fromOffset(-6, 1), Size = UDim2.fromOffset(2, 10), BackgroundColor3 = Color3.new(1, 1, 1) })
                Grad(bar, GRAD, 90)
            end
            Text(row, e.Name:lower(), { Size = UDim2.new(1, -76, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = on and self.Theme.Text or self.Theme.TextDim })
            local mode = e.Mode()
            Text(row, mode == "always" and "(always)" or ("(" .. KeyName(e.Key()) .. ", " .. mode .. ")"), {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 74, 1, 0),
                TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = on and self.Theme.Accent or self.Theme.TextDim,
            })
        end
    end
    if n == 0 then
        local row = New("Frame", { Parent = p.Content, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1 })
        Text(row, "nothing active", { Size = UDim2.fromScale(1, 1), TextColor3 = self.Theme.TextDim })
    end
end
table.insert(Lib.Hooks, function() Lib:_RefreshKeybinds() end)

function Lib:SetWatermark(segments)
    self._wmSegments = segments
    if self._statsTick then self._statsTick() end
end
local function Fill(fmt)
    local ping = 0
    pcall(function() ping = math.floor(LP:GetNetworkPing() * 2000 + 0.5) end)
    return (fmt:gsub("{(%w+)}", function(k)
        if k == "fps" then return tostring(fps)
        elseif k == "ping" then return tostring(ping)
        elseif k == "time" then return os.date("%H:%M:%S")
        elseif k == "user" then return LP.Name
        elseif k == "name" then return Lib.Name
        elseif k == "build" then return Lib.Build end
        return "{" .. k .. "}"
    end))
end

function Lib:SetTarget(target)
    self.Target = target
    local hud = self._hud
    if not hud then return end
    hud.Avatar.Image = ""
    if typeof(target) == "Instance" and target:IsA("Player") then
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            if ok and self.Target == target then hud.Avatar.Image = img end
        end)
    end
end
local function TargetHumanoid(t)
    if typeof(t) ~= "Instance" then return nil end
    local model = t:IsA("Player") and t.Character or t
    return model and model:FindFirstChildOfClass("Humanoid"), model
end

function Lib:_BuildChrome(window)
    if self._chrome then return end
    self._chrome = true

    local barOuter, barFill = Box(Gui, "fixed", { Size = UDim2.new(1, 0, 0, 20), ZIndex = 3000, Top = "BgTop", Bot = "BgBot" })
    AccentLine(barFill, { Center = true })
    local items = New("Frame", { Parent = barFill, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
        List(0, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center), Pad(0, 0, 6, 0),
    })
    local clock = Text(barFill, "", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0), Size = UDim2.new(0, 200, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
    self.TopbarItems = {}
    local order = 0
    local brand = New("TextButton", { Parent = items, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = self.Name, LayoutOrder = 0, Theme = { TextColor3 = "Accent" } })
    brand.MouseButton1Click:Connect(function() if window then window:Toggle() end end)
    Lib:_Tip(brand, "toggle menu")
    function Lib:AddTopbarItem(name, default, callback)
        order += 1
        New("Frame", { Parent = items, Size = UDim2.fromOffset(13, 10), BackgroundTransparency = 1, LayoutOrder = order * 2 - 1 }, {
            New("Frame", { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(0, 1, 1, 0), Theme = { BackgroundColor3 = "Border" } }),
        })
        local b = New("TextButton", { Parent = items, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = name, LayoutOrder = order * 2 })
        local item = { Value = default == true, Button = b }
        local function Render()
            b.TextColor3 = item.Value and Lib.Theme.Accent or Lib.Theme.Text
            b.TextTransparency = item.Value and 0 or 0.25
        end
        function item:Set(v)
            self.Value = v
            Render()
            if callback then SafeCall(callback, v) end
        end
        b.MouseButton1Click:Connect(function() item:Set(not item.Value) end)
        b.MouseEnter:Connect(function() Tween(b, Anim(0.1), { TextTransparency = 0 }) end)
        b.MouseLeave:Connect(Render)
        table.insert(Lib.Hooks, Render)
        Render()
        self.TopbarItems[name] = item
        return item
    end
    Lib:Connect(RunService.Heartbeat, function() clock.Text = os.date("%I:%M %p %m/%d/%Y") end)

    local wmOuter, wmFill = Box(Gui, "XY", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 28), ZIndex = 40 })
    AccentLine(wmFill)
    local wmBody = New("Frame", { Parent = wmFill, Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1 }, {
        List(18, Enum.FillDirection.Horizontal), Pad(3, 3, 10, 10),
    })
    Fit(wmOuter, wmBody)
    local wmLabels = {}
    Draggable(wmOuter, wmOuter)

    local hud = Panel("Target", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 54), Width = 210, CenterTitle = true, ZIndex = 41 })
    local hudRow = New("Frame", { Parent = hud.Content, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 })
    local avOuter, avFill = Box(hudRow, "fixed", { Size = UDim2.fromOffset(34, 34), Top = "ChildTop", Bot = "ChildBot" })
    local avatar = New("ImageLabel", { Parent = avFill, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "" })
    local tname = Text(hudRow, "none", { Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -40, 0, 11), TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "Text" } })
    local tinfo = Text(hudRow, "-", { Position = UDim2.fromOffset(40, 11), Size = UDim2.new(1, -40, 0, 11), TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "TextDim" } })
    local hpOuter, hpFill = Box(hudRow, "fixed", { Position = UDim2.fromOffset(40, 22), Size = UDim2.new(1, -40, 0, 12), Top = "ChildFill", Bot = "Border" })
    local hpBar = New("Frame", { Parent = hpFill, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
    Grad(hpBar, GRAD, 90)
    local hpText = Text(hpFill, "- / -", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, TextStrokeTransparency = 0, Theme = { TextColor3 = "Text" } })
    self._hud = { Panel = hud, Avatar = avatar }
    local lastPct
    self._hudTick = function()
        if not hud.Holder.Visible then return end
        local hum, model = TargetHumanoid(Lib.Target)
        if hum then
            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            if pct ~= lastPct then
                lastPct = pct
                Tween(hpBar, 0.2, { Size = UDim2.fromScale(pct, 1) })
            end
            hpText.Text = string.format("%d / %d", math.floor(hum.Health + 0.5), math.floor(hum.MaxHealth + 0.5))
            local isPlr = typeof(Lib.Target) == "Instance" and Lib.Target:IsA("Player")
            tname.Text = isPlr and (Lib.Target.DisplayName .. " (@" .. Lib.Target.Name .. ")") or (model and model.Name) or "?"
            local studs = "-"
            local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local theirRoot = model and model:FindFirstChild("HumanoidRootPart")
            if myRoot and theirRoot then studs = tostring(math.floor((myRoot.Position - theirRoot.Position).Magnitude + 0.5)) end
            local tool = model and model:FindFirstChildOfClass("Tool")
            tinfo.Text = studs .. " studs" .. (tool and ("  |  [" .. tool.Name:lower() .. "]") or "")
        else
            if lastPct ~= 0 then lastPct = 0 Tween(hpBar, 0.2, { Size = UDim2.fromScale(0, 1) }) end
            hpText.Text = "- / -"
            tname.Text = "none"
            tinfo.Text = "-"
        end
    end

    local kb = Panel("Keybinds", { Position = UDim2.new(0, 8, 0.45, -40), Width = 172, ZIndex = 42 })
    self._kb = kb
    self:_RefreshKeybinds()

    local perf = Panel("Perf", { Position = UDim2.new(0, 8, 0.45, 60), Width = 150, ZIndex = 43, Visible = false })
    local perfRows = {}
    for i, n in ipairs({ "fps", "ping", "memory", "frame" }) do
        local r = New("Frame", { Parent = perf.Content, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, LayoutOrder = i })
        Text(r, n, { Size = UDim2.fromScale(0.5, 1), Theme = { TextColor3 = "TextDim" } })
        perfRows[n] = Text(r, "-", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.5, 1), TextXAlignment = Enum.TextXAlignment.Right, Theme = { TextColor3 = "Text" } })
    end

    self._statsTick = function()
        local segs = self._wmSegments or { "{name}", "fps: {fps}", "build: {build}" }
        for i, sfmt in ipairs(segs) do
            if not wmLabels[i] then
                wmLabels[i] = Text(wmBody, "", { Size = UDim2.new(0, 0, 0, Lib.TextSize), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Theme = { TextColor3 = "Text" } })
            end
            wmLabels[i].Text = Fill(sfmt)
        end
        for i = #segs + 1, #wmLabels do wmLabels[i]:Destroy() wmLabels[i] = nil end
        if perf.Holder.Visible then
            perfRows.fps.Text = tostring(fps)
            perfRows.ping.Text = Fill("{ping}") .. " ms"
            perfRows.memory.Text = string.format("%.0f mb", Stats:GetTotalMemoryUsageMb())
            perfRows.frame.Text = fps > 0 and string.format("%.1f ms", 1000 / fps) or "-"
        end
    end
    self._statsTick()

    local colors = Panel("Colors", { Position = UDim2.new(0.5, 290, 0.5, -230), Width = 196, CenterTitle = true, ZIndex = 44, Visible = false })
    local cs = colors.Section
    self._themePickers = {}
    for _, pair in ipairs(self.ThemeKeys) do
        local key = pair[2]
        self._themePickers[key] = cs:ColorPicker({
            Name = pair[1], Default = self.Theme[key], Flag = "__theme_" .. key,
            Callback = function(c) Lib:SetThemeColor(key, c) end,
        })
    end
    cs:Slider({ Name = "Menu Glow", Min = 0, Max = 1, Increment = 0.01, Default = self.MenuGlow, Flag = "__menu_glow",
        Callback = function(x) Lib.MenuGlow = x Lib:_Refresh() end })
    cs:Slider({ Name = "Bg Blur", Min = 0, Max = 24, Default = self.BgBlur, Flag = "__bg_blur",
        Callback = function(x) Lib.BgBlur = x Lib:_UpdateBlur() end })
    cs:Toggle({ Name = "Snow", Default = self.Settings.Snow, Flag = "__snow", Callback = function(x) Lib:SetSnow(x) end })
    local fontNames = {}
    for _, f in ipairs(self.FontPresets) do table.insert(fontNames, f[1]) end
    cs:Label("Font", { Dim = false })
    cs:Dropdown({ Options = fontNames, Default = self.FontName, Flag = "__font",
        Callback = function(n) if n and n ~= Lib.FontName then Lib:SetFont(n) end end })
    cs:Label("Preset", { Dim = false })
    local presetDD = cs:Dropdown({ Options = self.PresetOrder, Default = self.ThemeName, IgnoreConfig = true,
        Callback = function(p) if p then Lib:SetTheme(p) end end })
    cs:Button({ Name = "Apply Theme", Callback = function()
        local p = presetDD:Get()
        if p then
            Lib:SetTheme(p)
            Lib:Notify({ Title = "hello world", Content = "applied the " .. p .. " theme" })
        end
    end })
    cs:Divider()
    cs:Label("Settings", { Dim = false })
    cs:Slider({ Name = "UI Scale", Min = 0.6, Max = 1.6, Increment = 0.05, Default = self.Settings.UIScale, Flag = "__ui_scale",
        Callback = function(x) Lib:SetUIScale(x) end })
    cs:Toggle({ Name = "Animations", Default = self.Settings.Animations, Flag = "__anims", Callback = function(x) Lib.Settings.Animations = x end })
    cs:Slider({ Name = "Anim Speed", Min = 0.5, Max = 3, Increment = 0.1, Default = self.Settings.AnimSpeed, Flag = "__anim_speed",
        Callback = function(x) Lib.Settings.AnimSpeed = x end })
    cs:Toggle({ Name = "Text Outline", Default = self.Settings.TextOutline, Flag = "__outline", Callback = function(x) Lib:SetTextOutline(x) end })
    cs:Toggle({ Name = "Inactive Binds", Default = self.Settings.ShowInactiveKeybinds, Flag = "__inactive_binds",
        Callback = function(x) Lib.Settings.ShowInactiveKeybinds = x Lib:_RefreshKeybinds() end })
    cs:Keybind({ Name = "Menu Key", Default = self.Settings.MenuKey, Flag = "__menu_key", ChangedCallback = function(k)
        if k then
            Lib.Settings.MenuKey = k
            for _, w in ipairs(Lib.Windows) do w.ToggleKey = k end
        end
    end })
    cs:Keybind({ Name = "Hide All Key", Default = self.Settings.HideAllKey, Flag = "__hideall_key",
        Callback = function() Lib:SetAllVisible(Lib.AllHidden == true) end })
    cs:Keybind({ Name = "Panic Unload", Default = self.Settings.UnloadKey, Flag = "__panic_key",
        Callback = function() Lib:Unload() end })

    local cfg = Panel("Config", { Position = UDim2.new(0.5, -100, 0.5, -110), Width = 200, CenterTitle = true, ZIndex = 45, Visible = false })
    local cc = cfg.Section
    local nameBox = cc:Input({ Name = "Name", Placeholder = "config name", IgnoreConfig = true })
    local list = cc:Dropdown({ Name = "Configs", Options = self:GetConfigs(), IgnoreConfig = true })
    local auto
    local function Res(ok, msg) Lib:Notify({ Title = ok and "config" or "config error", Content = msg }) end
    local function Ref() list:Refresh(Lib:GetConfigs(), true) end
    local function UpdAuto() auto:Set("autoload: " .. (Lib:GetAutoload() or "none")) end
    cc:Button({ Name = "Save", Callback = function()
        local n = nameBox:Get() ~= "" and nameBox:Get() or list:Get()
        Res(Lib:SaveConfig(n))
        Ref()
    end })
    cc:Button({ Name = "Load", Callback = function() Res(Lib:LoadConfig(list:Get())) end })
    cc:Button({ Name = "Delete", Confirm = true, Callback = function() Res(Lib:DeleteConfig(list:Get())) Ref() end })
    cc:Button({ Name = "Refresh", Callback = Ref })
    cc:Button({ Name = "Set Autoload", Callback = function() Res(Lib:SetAutoload(list:Get())) UpdAuto() end })
    cc:Button({ Name = "Unload", Confirm = true, Callback = function() Lib:Unload() end })
    auto = cc:Label("autoload: none")
    UpdAuto()

    self:AddTopbarItem("Watermark", true, function(v) wmOuter.Visible = v end)
    self:AddTopbarItem("Themes", false, function(v) colors.Holder.Visible = v if v then Lib:_Front(colors.Holder) end end)
    self:AddTopbarItem("Keybinds", true, function(v) kb.Holder.Visible = v end)
    self:AddTopbarItem("Target HUD", true, function(v) hud.Holder.Visible = v end)
    self:AddTopbarItem("Config", false, function(v) cfg.Holder.Visible = v if v then Ref() Lib:_Front(cfg.Holder) end end)
    self:AddTopbarItem("Perf", false, function(v) perf.Holder.Visible = v end)
    self.Panels = { Watermark = wmOuter, Target = hud, Keybinds = kb, Perf = perf, Colors = colors, Config = cfg }
end

function Lib:CreateWindow(opts)
    opts = opts or {}
    if opts.Name then self.Name = opts.Name end
    if opts.Build then self.Build = opts.Build end
    local vp = Gui.AbsoluteSize
    local W = opts.Width or 548
    local H = math.min(opts.Height or 568, math.max(vp.Y - 40, 360))
    if Lib.IsMobile then
        W = math.min(W, math.max(vp.X - 24, 320))
        H = math.min(opts.Height or 568, math.max(vp.Y - 24, 240))
    end
    local Window = { Tabs = {}, Visible = true, ToggleKey = opts.ToggleKey or Lib.Settings.MenuKey }
    table.insert(self.Windows, Window)

    local Holder = New("Frame", {
        Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 10),
        Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, ZIndex = 50, Active = true,
    })
    local Glow = New("ImageLabel", {
        Parent = Holder, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 48, 1, 48),
        BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450), Theme = { ImageColor3 = "Accent" },
    })
    table.insert(self.Hooks, function() Glow.ImageTransparency = 1 - Lib.MenuGlow end)
    Glow.ImageTransparency = 1 - self.MenuGlow
    local Rim = New("Frame", { Parent = Holder, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
    Window.RimGrad = Grad(Rim, { { 0, "GradTop" }, { 0.5, "Shine" }, { 1, "GradBot" } }, 90)
    local _, Main = Box(Rim, "fixed", { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), Top = "BgTop", Bot = "BgBot" })
    Window.Holder = Holder

    local header = New("Frame", { Parent = Main, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1 })
    local iconsOuter, iconsFill = Box(header, "fixed", { Size = UDim2.new(0, 112, 1, 0), Top = "ChildTop", Bot = "ChildBot" })
    AccentLine(iconsFill)
    local icons = New("Frame", { Parent = iconsFill, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
        List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
    })
    local function Icon(glyph, tip, fn)
        local b = New("TextButton", { Parent = icons, Size = UDim2.fromOffset(12, 14), Text = glyph, FontFace = SymbolFont, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = "Text" } })
        b.MouseEnter:Connect(function() b.TextColor3 = Lib.Theme.Accent end)
        b.MouseLeave:Connect(function() b.TextColor3 = Lib.Theme.Text end)
        b.MouseButton1Click:Connect(fn)
        Lib:_Tip(b, tip)
        return b
    end
    local titleOuter, titleFill = Box(header, "fixed", { Position = UDim2.fromOffset(116, 0), Size = UDim2.new(1, -232, 1, 0), Top = "ChildTop", Bot = "ChildBot" })
    AccentLine(titleFill)
    local titleL = Text(titleFill, opts.Title or (self.Name .. " | hello"), { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    local subOuter, subFill = Box(header, "fixed", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 112, 1, 0), Top = "ChildTop", Bot = "ChildBot" })
    AccentLine(subFill)
    local subL = Text(subFill, opts.Subtitle or "wow man", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    Draggable(titleOuter, Holder)
    Draggable(subOuter, Holder)

    local tabOuter, tabFill = Box(Main, "fixed", { Position = UDim2.fromOffset(4, 28), Size = UDim2.new(1, -8, 0, 20), Top = "ChildTop", Bot = "ChildBot" })
    local tabRow = New("Frame", { Parent = tabFill, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, { List(0, Enum.FillDirection.Horizontal) })
    tabOuter.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseWheel and Window.Current then
            local idx = table.find(Window.Tabs, Window.Current) or 1
            local nxt = Window.Tabs[math.clamp(idx + (i.Position.Z > 0 and -1 or 1), 1, #Window.Tabs)]
            if nxt then nxt:Select() end
        end
    end)

    local _, contentFill = Box(Main, "fixed", { Position = UDim2.fromOffset(4, 52), Size = UDim2.new(1, -8, 1, -56), Top = "ChildTop", Bot = "BgBot", Clip = true })
    AccentLine(contentFill)

    local grip = New("TextButton", { Parent = Holder, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(10, 10), Text = "", ZIndex = 5 })
    do
        local resizing, start, startSize, startPos
        grip.InputBegan:Connect(function(i)
            if IsClick(i) and not resizing then resizing, start, startSize, startPos = i, PointerPos(i), Holder.AbsoluteSize, Holder.Position end
        end)
        Lib:Connect(UIS.InputEnded, function(i) if Releases(resizing, i) then resizing = nil end end)
        Lib:Connect(UIS.InputChanged, function(i)
            if Follows(resizing, i) then
                local d = PointerPos(i) - start
                local sc = Lib.Settings.UIScale
                local nw, nh = math.max(320, startSize.X / sc + d.X / sc), math.max(240, startSize.Y / sc + d.Y / sc)
                Holder.Size = UDim2.fromOffset(nw, nh)
                Holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (nw * sc - startSize.X) / 2, startPos.Y.Scale, startPos.Y.Offset + (nh * sc - startSize.Y) / 2)
            end
        end)
    end
    Holder.InputBegan:Connect(function(i) if IsClick(i) then Lib:_Front(Holder) end end)

    local indicator = New("Frame", { Parent = tabFill, Size = UDim2.new(0, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 4 })
    Grad(indicator, { { 0, "Accent" }, { 0.5, "Shine" }, { 1, "Accent" } }, 0,
        NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }))
    local tabGlow = New("Frame", { Parent = tabFill, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 0 })
    Grad(tabGlow, { { 0, "Accent" }, { 1, "Accent" } }, 90, NumberSequence.new(0.8, 1))
    local function MoveIndicator(anim)
        local n = math.max(#Window.Tabs, 1)
        local idx = Window.Current and table.find(Window.Tabs, Window.Current) or 1
        local t = anim and Anim(0.28) or 0
        Tween(indicator, t, { Position = UDim2.new((idx - 1) / n, 0, 0, 0), Size = UDim2.new(1 / n, 0, 0, 1) }, Enum.EasingStyle.Quint)
        Tween(tabGlow, t, { Position = UDim2.new((idx - 1) / n, 0, 0, 0), Size = UDim2.new(1 / n, 0, 1, 0) }, Enum.EasingStyle.Quint)
    end
    local function LayoutTabs()
        local n = #Window.Tabs
        for i, t in ipairs(Window.Tabs) do
            t.Button.Size = UDim2.new(1 / n, 0, 1, 0)
            t.Sep.Visible = i < n
        end
        MoveIndicator(false)
    end

    function Window:Tab(name, icon)
        local Tab = { Name = name, Window = Window, Sections = {} }
        table.insert(Window.Tabs, Tab)
        local b = New("TextButton", { Parent = tabRow, Size = UDim2.fromScale(1, 1), Text = "", LayoutOrder = #Window.Tabs })
        local inner = New("Frame", {
            Parent = b, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1),
            AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
        }, { List(5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
        local iconF = icon and Lib:Icon(inner, icon, { LayoutOrder = 1 })
        local label = Text(inner, name, { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
        Tab.Icon = iconF
        local sep = New("Frame", { Parent = b, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), Theme = { BackgroundColor3 = "Border" } })
        Tab.Button, Tab.Sep = b, sep
        LayoutTabs()

        local page = New("ScrollingFrame", {
            Parent = contentFill, Position = UDim2.fromOffset(0, 1), Size = UDim2.new(1, 0, 1, -1), BackgroundTransparency = 1,
            ScrollBarThickness = 2, CanvasSize = UDim2.new(), Visible = false, Theme = { ScrollBarImageColor3 = "Grab" },
            ScrollingDirection = Enum.ScrollingDirection.Y,
        })
        local cols = {}
        for c = 1, 2 do
            local col = New("Frame", {
                Parent = page, Position = c == 1 and UDim2.fromOffset(6, 6) or UDim2.new(0.5, 3, 0, 6),
                Size = UDim2.new(0.5, -9, 0, 0), BackgroundTransparency = 1,
            })
            local l = List(6)
            l.Parent = col
            cols[c] = { Frame = col, List = l }
        end
        local function Canvas()
            local mh = 0
            for _, c in ipairs(cols) do
                local hh = c.List.AbsoluteContentSize.Y
                c.Frame.Size = UDim2.new(0.5, -9, 0, hh)
                mh = math.max(mh, hh)
            end
            page.CanvasSize = UDim2.fromOffset(0, mh + 12)
        end
        for _, c in ipairs(cols) do c.List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Canvas) end
        Tab.Page = page

        local function Style()
            local on = Window.Current == Tab
            Tween(label, Anim(0.15), { TextColor3 = on and Lib.Theme.Text or Lib.Theme.TextDim })
            if iconF then Lib:SetIconColor(iconF, on and Lib.Theme.Accent or Lib.Theme.TextDim) end
        end
        table.insert(Lib.Hooks, Style)
        function Tab:Select()
            local prev = Window.Current
            if prev == Tab then return end
            Window.Current = Tab
            Lib:_ClosePopup()
            local dir = 1
            if prev then
                dir = (table.find(Window.Tabs, Tab) or 0) > (table.find(Window.Tabs, prev) or 0) and 1 or -1
                prev.Page.Visible = false
                prev._Style()
            end
            page.Visible = true
            if prev and Lib.Settings.Animations then
                page.Position = UDim2.fromOffset(20 * dir, 1)
                Tween(page, Anim(0.3), { Position = UDim2.fromOffset(0, 1) }, Enum.EasingStyle.Quint)
            end
            Style()
            MoveIndicator(prev ~= nil)
        end
        Tab._Style = Style
        b.MouseButton1Click:Connect(function() Tab:Select() end)
        b.MouseEnter:Connect(function() if Window.Current ~= Tab then label.TextColor3 = Lib.Theme.Text end end)
        b.MouseLeave:Connect(function() Style() end)
        Style()

        function Tab:Section(sname, side)
            if type(sname) == "table" then side, sname = sname.Side, sname.Name end
            local idx = (side == "Right" or side == 2) and 2 or ((side == "Left" or side == 1) and 1 or ((#Tab.Sections % 2) + 1))
            local outer, fill = Box(cols[idx].Frame, "Y", { Top = "ChildTop", Bot = "ChildBot", LayoutOrder = #Tab.Sections + 1 })
            AccentLine(fill)
            local body = New("Frame", { Parent = fill, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, { List(0) })
            local head = New("Frame", { Parent = body, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, LayoutOrder = 0 })
            Text(head, sname or "", { Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 12), Theme = { TextColor3 = "Text" } })
            local content = New("Frame", { Parent = body, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, {
                List(2), Pad(1, 6, 4, 4),
            })
            local sec = setmetatable({ Content = content, _order = 0, Elements = {}, Frame = outer, Name = sname }, Section)
            table.insert(Tab.Sections, sec)
            return sec
        end
        Tab.AddSection = Tab.Section
        if #Window.Tabs == 1 then Tab:Select() end
        return Tab
    end

    local winScale = New("UIScale", { Parent = Holder, Scale = Lib.Settings.UIScale })
    table.insert(Lib.Scales, winScale)
    Window.BaseSize = Vector2.new(W, H)
    function Window:SetVisible(v)
        self.Visible = v
        Lib:_ClosePopup()
        Lib:_UpdateBlur()
        local sc = Lib.Settings.UIScale
        if Lib.Settings.Animations then
            if v then
                Holder.Visible = true
                winScale.Scale = sc * 0.94
                Tween(winScale, Anim(0.25), { Scale = sc }, Enum.EasingStyle.Back)
            else
                Tween(winScale, Anim(0.14), { Scale = sc * 0.94 })
                task.delay(Anim(0.14), function() if not self.Visible then Holder.Visible = false end end)
            end
        else
            Holder.Visible = v
        end
    end
    function Window:Toggle() self:SetVisible(not self.Visible) end
    function Window:Close() Lib:Unload() end
    function Window:SelectTab(x)
        for i, t in ipairs(self.Tabs) do if t.Name == x or i == x then t:Select() end end
    end
    Window.AddTab = Window.Tab
    function Window:SetTitle(t, sub)
        titleL.Text = t
        if sub then subL.Text = sub end
    end

    Icon("⚙", "themes", function()
        local it = Lib.TopbarItems and Lib.TopbarItems["Themes"]
        if it then it:Set(not it.Value) end
    end)
    local cfgIcon = Icon("", "config", function()
        local it = Lib.TopbarItems and Lib.TopbarItems["Config"]
        if it then it:Set(not it.Value) end
    end)
    for i = 0, 2 do
        New("Frame", { Parent = cfgIcon, Position = UDim2.fromOffset(2, 4 + i * 3), Size = UDim2.fromOffset(8, 1), Theme = { BackgroundColor3 = "Text" } })
    end
    local closeIcon
    closeIcon = Icon("×", "close", function()
        local key = Lib.IsMobile and "os.cc button" or KeyName(Window.ToggleKey)
        Lib:_Menu(closeIcon, {
            { Text = "hide menu (" .. key .. ")", Callback = function() Window:SetVisible(false) end },
            { Text = "hide everything (" .. key .. ")", Callback = function() Lib:SetAllVisible(false) end },
            { Text = "close ui (unload)", Callback = function()
                if not Lib.Settings.ConfirmUnload then return Lib:Unload() end
                task.defer(function()
                    Lib:_Menu(closeIcon, {
                        { Text = "yes, close everything", Active = true, Callback = function() Lib:Unload() end },
                        { Text = "cancel" },
                    }, 140)
                end)
            end },
        }, 140)
    end)
    closeIcon.FontFace = Font.fromEnum(Enum.Font.Arial)
    closeIcon.TextSize = 15

    Lib:_AddKey({ GetKey = function() return Window.ToggleKey end, Began = function()
        if Lib.AllHidden then
            Lib:SetAllVisible(true)
            Window:SetVisible(true)
        else
            Window:Toggle()
        end
    end })
    self:_BuildChrome(Window)
    self:_MobileButton()
    self:_FitScreen()
    self:_UpdateBlur()
    return Window
end

task.delay(2.5, function()
    if not Lib.Unloaded and #Lib.Windows == 0 then
        warn("[os.cc] the library loaded but nothing made a window. run oscc example.lua (or your own script) instead of oscc.lua by itself.")
        pcall(function() Lib:Notify({ Title = "os.cc", Content = "library loaded, run the example script to open the menu", Duration = 8 }) end)
    end
end)

function Lib:ToggleMenu()
    if self.Unloaded then return end
    if self.AllHidden then
        self:SetAllVisible(true)
        for _, w in ipairs(self.Windows) do w:SetVisible(true) end
        return
    end
    local w = self.Windows[1]
    if w then w:Toggle() end
end

function Lib:_FitScreen()
    local vp = Gui.AbsoluteSize
    if vp.X < 50 or vp.Y < 50 then return end
    local fit = 1
    for _, w in ipairs(self.Windows) do
        if w.BaseSize then fit = math.min(fit, (vp.X - 16) / w.BaseSize.X, (vp.Y - 16) / w.BaseSize.Y) end
    end
    self._fit = fit
    self:_ApplyScale()
    if self.IsMobile then
        for _, w in ipairs(self.Windows) do
            if w.Holder then w.Holder.Position = UDim2.fromScale(0.5, 0.5) end
        end
    end
end
Lib:Connect(Gui:GetPropertyChangedSignal("AbsoluteSize"), function() Lib:_FitScreen() end)

function Lib:_MobileButton()
    if self._mbtn or not (self.Settings.MobileButton and self.IsMobile) then return end
    local bg = New("ScreenGui", {
        Name = HttpService:GenerateGUID(false):sub(1, 8), ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000,
    })
    pcall(function() if protect_gui then protect_gui(bg) end end)
    bg.Parent = Gui.Parent
    self._mbtnGui = bg
    local outer, fill = Box(bg, "fixed", { Size = UDim2.fromOffset(64, 32), Position = UDim2.new(0, 12, 0.5, -16), Top = "BgTop", Bot = "BgBot", Button = true })
    AccentLine(fill)
    Text(fill, self.Name, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = "Accent" } })
    outer.Active = true
    self._mbtn = outer
    local press, start, startAbs, moved
    outer.InputBegan:Connect(function(i)
        if IsClick(i) and not press then
            press, start, startAbs, moved = i, PointerPos(i), outer.AbsolutePosition, false
        end
    end)
    self:Connect(UIS.InputChanged, function(i)
        if not Follows(press, i) then return end
        local d = PointerPos(i) - start
        if d.Magnitude > 8 then moved = true end
        if moved then
            local vp, sz = bg.AbsoluteSize, outer.AbsoluteSize
            outer.Position = UDim2.fromOffset(math.clamp(startAbs.X + d.X, 0, vp.X - sz.X), math.clamp(startAbs.Y + d.Y, 0, vp.Y - sz.Y))
        end
    end)
    self:Connect(UIS.InputEnded, function(i)
        if Releases(press, i) then
            if not moved then self:ToggleMenu() end
            press = nil
        end
    end)
end

return Lib
