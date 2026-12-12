-- Xeleng Hub UI (Jood Piece)
-- สคริปต์หลักโหลดไฟล์นี้ด้วย loadstring แล้วเรียก: ui = loadstring(src)()(api)
-- คืนค่า {OnToggle, Destroy}

return function(api)

local Config, State, Log, LogChanged, Session = api.Config, api.State, api.Log, api.LogChanged, api.Session
local Connect, SaveSettings, Perf, Data, Items = api.Connect, api.SaveSettings, api.Perf, api.Data, api.Items
local Weapons, WeaponTool, UsableWeapon = api.Weapons, api.WeaponTool, api.UsableWeapon
local Short, InventoryCounts, Loop, Goals, GoalNames, Selected = api.Short, api.InventoryCounts, api.Loop, api.Goals, api.GoalNames, api.Selected
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

-- Status UI โทนพิกเซล: หน้าสถานะ + ปุ่มล่างเปิดหน้า ตั้งค่า / ฟาร์ม

local C = {
    Bg = Color3.fromRGB(22, 19, 33),
    Card = Color3.fromRGB(33, 29, 48),
    Card2 = Color3.fromRGB(48, 42, 68),
    Line = Color3.fromRGB(88, 74, 122),
    Text = Color3.fromRGB(238, 234, 248),
    Dim = Color3.fromRGB(150, 140, 176),
    Accent = Color3.fromRGB(255, 196, 70),
    Green = Color3.fromRGB(92, 224, 130),
    Red = Color3.fromRGB(214, 76, 76),
    Cyan = Color3.fromRGB(90, 205, 235),
    Purple = Color3.fromRGB(190, 116, 236),
    Blue = Color3.fromRGB(76, 110, 190),
}
local Pixel = Font.new("rbxasset://fonts/families/PressStart2P.json")
local GameIcons = {Level = "rbxassetid://15403009775"}
local Bold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local Medium = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function Stroke(o, color, t) return New("UIStroke", {Color = color or C.Line, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter}, o) end
local function Box(parent, x, y, w, h, color, border)
    local f = New("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or C.Card, BorderSizePixel = 0}, parent)
    if border ~= false then Stroke(f, border) end
    return f
end
local function Text(parent, x, y, w, h, size, color, font)
    return New("TextLabel", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, FontFace = font or Medium, TextSize = size, TextColor3 = color or C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ""}, parent)
end
local function Button(parent, x, y, w, h, text, size)
    local b = New("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.Card2, BorderSizePixel = 0, AutoButtonColor = true, FontFace = Bold, TextSize = size or 12, TextColor3 = C.Text, Text = text}, parent)
    Stroke(b)
    return b
end
local function Input(parent, x, y, w, h, placeholder)
    local b = New("TextBox", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.Card2, BorderSizePixel = 0, FontFace = Bold, TextSize = 12, TextColor3 = C.Text, PlaceholderText = placeholder or "", PlaceholderColor3 = C.Dim, ClearTextOnFocus = false, Text = ""}, parent)
    Stroke(b)
    return b
end

-- ไอคอน: รูปจากเกม / รูปอาวุธ / โมเดล 3D ของไอเทมใน ReplicatedStorage.Items
local function SetIcon(holder, key)
    if holder:GetAttribute("Key") == key then return end
    holder:SetAttribute("Key", key)
    holder:ClearAllChildren()
    if not key then return end
    if GameIcons[key] then
        New("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = GameIcons[key], ScaleType = Enum.ScaleType.Fit}, holder)
        return
    end
    for _, w in ipairs(Weapons) do
        if w.Name == key then
            local tool = WeaponTool(w)
            if tool and tool.TextureId ~= "" then
                New("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = tool.TextureId, ScaleType = Enum.ScaleType.Fit}, holder)
                return
            end
        end
    end
    local item = Items:FindFirstChild(key) or (key == "Dragon" and Items:FindFirstChild("Dragon Fruit"))
    if item and item:IsA("Tool") and item.TextureId ~= "" then
        New("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = item.TextureId, ScaleType = Enum.ScaleType.Fit}, holder)
        return
    end
    if item then
        local vp = New("ViewportFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(210, 210, 210), LightColor = Color3.new(1, 1, 1)}, holder)
        local cam = New("Camera", {}, vp)
        vp.CurrentCamera = cam
        local ok = pcall(function()
            local clone = item:Clone()
            for _, s in ipairs(clone:GetDescendants()) do if s:IsA("BaseScript") or s:IsA("ScreenGui") then s:Destroy() end end
            clone.Parent = vp
            local cf, size = clone:GetBoundingBox()
            local dist = math.max(size.X, size.Y, size.Z) * 1.3 + 0.5
            cam.CFrame = CFrame.new(cf.Position + Vector3.new(dist * 0.4, dist * 0.3, dist), cf.Position)
        end)
        if ok then return end
        vp:Destroy()
    end
    local l = Text(holder, 0, 0, 0, 0, 14, C.Accent, Bold)
    l.Size = UDim2.fromScale(1, 1)
    l.TextXAlignment = Enum.TextXAlignment.Center
    l.Text = string.sub(key, 1, 1)
end

-----------------------------------------------------------------------------------------------------
-- โครงหน้าต่าง

local Gui = New("ScreenGui", {Name = "XelengJoodPiece", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true}, (gethui and gethui()) or CoreGui)

local W_, H_ = 300, 320
local Root = New("Frame", {Size = UDim2.fromOffset(W_, H_), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 34), BackgroundTransparency = 1, Active = true}, Gui)
local MainScale = New("UIScale", {Scale = 1}, Root)
local Main = Box(Root, 0, 0, W_, H_, C.Bg, false)
Main.Active = true
Stroke(Main, C.Purple, 2)

-- ข้อความพิกเซล (อังกฤษ/ตัวเลข)
local function Px(parent, x, y, w, h, size, color, align)
    local l = Text(parent, x, y, w, h, size, color, Pixel)
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.None
    return l
end
local Right, Center = Enum.TextXAlignment.Right, Enum.TextXAlignment.Center

local Title = New("Frame", {Size = UDim2.fromOffset(W_, 46), BackgroundTransparency = 1, Active = true}, Main)
local Banner = Box(Title, 66, 12, 168, 26, C.Red, C.Accent)
Px(Banner, 0, 0, 168, 26, 11, C.Text, Center).Text = "XELENG HUB"
local Dot = Box(Title, 12, 20, 9, 9, C.Green, false)
for i, color in ipairs({C.Red, C.Accent, C.Cyan, C.Green, C.Purple, C.Accent, C.Red}) do
    Box(Title, 120 + (i - 1) * 10, 41, 5, 5, color, false)
end

-- เป็ดเกาะหัวหน้าต่าง
local Duck = New("Frame", {Position = UDim2.fromOffset(W_ / 2 - 30, -45), Size = UDim2.fromOffset(60, 55), BackgroundTransparency = 1, ZIndex = 5}, Main)
do
    local map = {
        "....YYYY....",
        "...YYYYYY...",
        "...YKYYKY...",
        "...YYOOYY...",
        "....OOOO....",
        "..YYYYYYYY..",
        ".YWYYYYYYWY.",
        ".WWYYYYYYWW.",
        "..YYYYYYYY..",
        "...YYYYYY...",
        "..OOO..OOO..",
    }
    local color = {Y = Color3.fromRGB(255, 214, 51), K = Color3.fromRGB(22, 19, 33), O = Color3.fromRGB(255, 134, 28), W = Color3.fromRGB(232, 172, 24)}
    for y, row in ipairs(map) do
        for x = 1, #row do
            local c = color[string.sub(row, x, x)]
            if c then New("Frame", {Position = UDim2.fromOffset((x - 1) * 5, (y - 1) * 5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 5}, Duck) end
        end
    end
end
local CloseBtn = Button(Title, W_ - 30, 14, 20, 20, "-", 14)

local Pages, CurrentTab, NavButtons = {}, "Status", {}
local function ShowTab(name)
    CurrentTab = name
    for key, page in pairs(Pages) do page.Visible = key == name end
    for key, b in pairs(NavButtons) do b.BackgroundColor3 = key == name and C.Blue or C.Card2 end
end
for _, name in ipairs({"Status", "Farm", "Setting"}) do
    Pages[name] = New("Frame", {Position = UDim2.fromOffset(10, 53), Size = UDim2.fromOffset(280, 228), BackgroundTransparency = 1}, Main)
end

-----------------------------------------------------------------------------------------------------
-- หน้าสถานะ

local S = Pages.Status

Text(S, 0, 0, 170, 16, 12, C.Text, Bold).Text = LocalPlayer.Name
local LevelL = Px(S, 170, 0, 110, 16, 9, C.Green, Right)
local BarBg = Box(S, 0, 19, 280, 12, C.Card)
local Bar = Box(BarBg, 0, 0, 0, 12, Color3.fromRGB(46, 130, 78), false)
local ExpL = Px(BarBg, 0, 0, 280, 12, 7, C.Text, Center)
ExpL.ZIndex = 2
ExpL.TextStrokeTransparency = 0.3

-- อาวุธ + ของที่มี
local Badge = Box(S, 0, 37, 44, 52, C.Card, C.Accent)
local BadgeIcon = New("Frame", {Position = UDim2.fromOffset(7, 3), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1}, Badge)
local BadgeL = Px(Badge, 0, 37, 44, 10, 7, C.Accent, Center)

local ChipItems = {
    {"Race Reroll", "RACE", C.Green}, {"Trait Reroll", "TRAIT", C.Cyan}, {"Clan Reroll", "CLAN", C.Accent},
    {"Card Booster", "CARD", C.Purple}, {"Dragon Fruit", "FRUIT", C.Red},
}
local Chips = {}
for i, d in ipairs(ChipItems) do
    local cell = Box(S, 48 + (i - 1) * 46.8, 37, 44, 52)
    local icon = New("Frame", {Position = UDim2.fromOffset(12, 3), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1}, cell)
    SetIcon(icon, d[1])
    Chips[i] = Px(cell, 0, 26, 44, 10, 8, C.Text, Center)
    Px(cell, 0, 39, 44, 10, 7, d[3], Center).Text = d[2]
end

local NowBox = Box(S, 0, 95, 280, 94, C.Card, C.Purple)
Px(NowBox, 8, 6, 130, 10, 8, C.Cyan).Text = "NOW DOING"
local ModeChip = Px(NowBox, 92, 6, 110, 10, 7, C.Accent)
local SinceL = Px(NowBox, 142, 6, 130, 10, 7, C.Dim, Right)
local NowL = Text(NowBox, 8, 18, 264, 28, 11, C.Green, Bold)
NowL.TextWrapped, NowL.TextTruncate = true, Enum.TextTruncate.None
NowL.TextYAlignment = Enum.TextYAlignment.Center
Box(NowBox, 8, 48, 264, 1, C.Line, false)
local LogRows = {}
for i = 1, 3 do
    local y = 52 + (i - 1) * 13
    LogRows[i] = {Time = Text(NowBox, 8, y, 30, 13, 9, C.Dim), Text = Text(NowBox, 42, y, 230, 13, 10, C.Dim)}
end
local function RefreshLog()
    for i, row in ipairs(LogRows) do
        local e = Log[i]
        row.Time.Text = e and e.Time or ""
        row.Text.Text = e and e.Text or ""
        row.Text.TextColor3 = i == 1 and C.Text or C.Dim
    end
end
Connect(LogChanged.Event, RefreshLog)
RefreshLog()

local Stats = Box(S, 0, 195, 280, 32)
local TimeL = Px(Stats, 8, 5, 150, 10, 8, C.Text)
local CandyL = Px(Stats, 120, 5, 152, 10, 8, C.Accent, Right)
local KillL = Px(Stats, 8, 19, 150, 8, 7, C.Dim)
local RateL = Px(Stats, 120, 19, 152, 8, 7, C.Dim, Right)

-----------------------------------------------------------------------------------------------------
-- แท็บฟาร์ม

local F = Pages.Farm
local ModeBtns = {Loop = Button(F, 0, 0, 138, 26, "LOOP"), Order = Button(F, 142, 0, 138, 26, "ONE BY ONE")}
ModeBtns.Loop.Name, ModeBtns.Order.Name = "ModeLoop", "ModeOrder"

local Labels = {Dragon = "Dragon Fruit", Alucard = "Alucard", Vampire = "Vampire Race", Reroll = "4 Rerolls", Ticket = "HW Ticket",
    Gilgamesh = "Gilgamesh", Von = "Von Joestar", Godzilla = "Godzilla", Gyutaro = "Brother Head", Level = "Level"}
local GoalBtns = {}
for i, name in ipairs(GoalNames) do
    local b = Button(F, ((i - 1) % 2) * 142, 32 + math.floor((i - 1) / 2) * 30, 138, 26, "")
    b.Name = "Goal"..name
    local label = Text(b, 8, 0, 92, 26, 11, C.Text, Bold)
    label.Text = Labels[name]..(Goals[name].Note and " *" or "")
    local count = Text(b, 96, 0, 34, 26, 10, C.Dim, Bold)
    count.TextXAlignment = Enum.TextXAlignment.Right
    GoalBtns[name] = {Button = b, Label = label, Count = count}
end

Text(F, 2, 184, 190, 24, 11, C.Dim).Text = "Minutes per task (loop)"
local MinBox = Input(F, 202, 184, 78, 24)
MinBox.Name = "Minutes"
Text(F, 2, 212, 278, 14, 9, C.Dim).Text = "* no source found yet"

local function PaintFarm()
    for key, b in pairs(ModeBtns) do
        local on = Config["Farm Mode"] == key
        b.BackgroundColor3 = on and C.Green or C.Card
        b.TextColor3 = on and C.Bg or C.Dim
    end
    local counts = InventoryCounts()
    for name, g in pairs(GoalBtns) do
        local on = Selected(name)
        g.Button.BackgroundColor3 = on and C.Card2 or C.Card
        g.Label.TextColor3 = on and C.Text or C.Dim
        local bar = g.Button:FindFirstChild("Mark") or New("Frame", {Name = "Mark", Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(3, 16), BorderSizePixel = 0}, g.Button)
        bar.BackgroundColor3 = C.Green
        bar.Visible = on
        local items, done = Goals[name].Items, 0
        for _, item in ipairs(items) do
            if (counts[item] or 0) >= (tonumber(Config["Target"][item]) or 0) then done += 1 end
        end
        g.Count.Text = #items > 0 and (done.."/"..#items) or ""
        g.Count.TextColor3 = (#items > 0 and done == #items) and C.Green or C.Dim
    end
    MinBox.Text = tostring(Config["Loop Minutes"])
end

local function Changed()
    Loop.Until = 0
    SaveSettings()
    PaintFarm()
end
for key, b in pairs(ModeBtns) do
    Connect(b.MouseButton1Click, function() Config["Farm Mode"] = key Changed() end)
end
for name, g in pairs(GoalBtns) do
    Connect(g.Button.MouseButton1Click, function()
        local at = table.find(Config["Farm"], name)
        if at then table.remove(Config["Farm"], at) else table.insert(Config["Farm"], name) end
        Changed()
    end)
end
Connect(MinBox.FocusLost, function()
    local n = tonumber(MinBox.Text:match("%d+"))
    if n then Config["Loop Minutes"] = math.clamp(n, 1, 240) end
    Changed()
end)
PaintFarm()

-----------------------------------------------------------------------------------------------------
-- แท็บตั้งค่า

local T = Pages.Setting
for i, d in ipairs({{"Remove Camera Shake", "No camera shake"}, {"Remove VFX", "No VFX"}, {"Remove SFX", "No SFX"}, {"Boost FPS", "Boost FPS"}}) do
    local key = d[1]
    local row = Box(T, 0, (i - 1) * 32, 280, 28)
    Text(row, 10, 0, 180, 28, 12, C.Text, Bold).Text = d[2]
    local b = Button(row, 224, 4, 48, 20, "", 10)
    b.Name = key
    local function Paint()
        b.Text = Config[key] and "ON" or "OFF"
        b.BackgroundColor3 = Config[key] and C.Green or C.Card2
        b.TextColor3 = Config[key] and C.Bg or C.Dim
    end
    Paint()
    Connect(b.MouseButton1Click, function()
        Config[key] = not Config[key]
        SaveSettings()
        Paint()
        Perf.Apply()
    end)
end
local capRow = Box(T, 0, 128, 280, 28)
Text(capRow, 10, 0, 180, 28, 12, C.Text, Bold).Text = "FPS cap"
local CapBox = Input(capRow, 202, 4, 70, 20, "unlimited")
CapBox.Name = "FpsCap"
local function ShowCap() CapBox.Text = Config["FPS Cap"] > 0 and tostring(Config["FPS Cap"]) or "" end
ShowCap()
Connect(CapBox.FocusLost, function()
    local n = tonumber(CapBox.Text:match("%d+")) or 0
    Config["FPS Cap"] = n > 0 and math.clamp(n, 10, 1000) or 0
    SaveSettings()
    ShowCap()
    Perf.Apply()
end)
Text(T, 2, 164, 278, 14, 10, C.Dim).Text = "Hide/show: "..tostring(Config["Toggle Key"]).."  or logo"
local UnloadBtn = Button(T, 0, 196, 280, 28, "UNLOAD SCRIPT")
UnloadBtn.BackgroundColor3, UnloadBtn.TextColor3 = Color3.fromRGB(55, 28, 32), C.Red

-----------------------------------------------------------------------------------------------------
-- แถบล่าง: ตั้งค่า / ฟาร์ม / หยุด

local NavY = H_ - 34
for i, d in ipairs({{"Setting", "SETTINGS"}, {"Farm", "FARM"}}) do
    local b = Button(Main, 10 + (i - 1) * 90, NavY, 86, 26, d[2], 12)
    b.Name = "Tab"..d[1]
    NavButtons[d[1]] = b
    Connect(b.MouseButton1Click, function() ShowTab(CurrentTab == d[1] and "Status" or d[1]) end)
end
local ToggleBtn = Button(Main, 190, NavY, 100, 26, "", 12)
ToggleBtn.Name = "Auto"
ShowTab("Status")

local function RefreshToggle()
    local on = Config["Auto Progress"]
    ToggleBtn.Text = on and "STOP" or "START"
    ToggleBtn.BackgroundColor3 = on and C.Red or C.Green
    ToggleBtn.TextColor3 = on and C.Text or C.Bg
    Dot.BackgroundColor3 = on and C.Green or C.Red
end
RefreshToggle()

-- ปุ่มเปิด/ปิด UI: โลโก้ค่ายแบบ pixel (ช่องละ 2px, Y = ดาว)
local LogoMap = {
    ".DD.....................",
    ".DLDDD.DD...............",
    ".DDLWWDDDD..............",
    "..DLLWWWMMDD............",
    "..DLLLWWLMLLDDD.........",
    "..DLLLDWLMLLLLLLD.......",
    "..DLLLLDWLLWLLLLWWLL....",
    "..DLLLWWDDLYLDLLLWWWDD..",
    "..DLMDDWLMLYLDDLWLWLLD..",
    "..DLLDDLLLYYYYDLLDDLLLD.",
    "..DDLDDDLLWYWLDWLLDMMDDD",
    "..DMLMDWWLMLWWWLWLDDDD..",
    "..DMLLLLMDDMLWWWWLDL....",
    "..DMLLMDDDDMLDLLLLMD....",
    "..DDLLMD..DMLDDLLLLM....",
    ".MDLWWLD...DDDDDMLLD....",
    ".DLMDWLM......LDDMLLM...",
    "DDDDMDDM.........DDWM...",
    "M.....M...........MDL...",
    "....................DM..",
}
local LogoColor = {D = Color3.fromRGB(18, 52, 130), M = Color3.fromRGB(45, 130, 235), L = Color3.fromRGB(105, 195, 255), W = Color3.fromRGB(232, 248, 255), Y = Color3.fromRGB(255, 214, 51)}
local LogoBtn = Button(Gui, 0, 0, 56, 48, "")
LogoBtn.Position = UDim2.new(0, 14, 0.5, -24)
LogoBtn.BackgroundColor3 = C.Bg
local LogoLine = LogoBtn:FindFirstChildOfClass("UIStroke")
LogoLine.Color, LogoLine.Thickness = C.Accent, 2
for y, row in ipairs(LogoMap) do
    for x = 1, #row do
        local color = LogoColor[string.sub(row, x, x)]
        if color then
            New("Frame", {Position = UDim2.fromOffset(4 + (x - 1) * 2, 4 + (y - 1) * 2), Size = UDim2.fromOffset(2, 2), BackgroundColor3 = color, BorderSizePixel = 0}, LogoBtn)
        end
    end
end
local function SetVisible(v)
    Root.Visible = v
    LogoLine.Color = v and C.Accent or C.Line
end
Connect(LogoBtn.MouseButton1Click, function() SetVisible(not Root.Visible) end)

local function FitScale()
    local cam = workspace.CurrentCamera
    local h = cam and cam.ViewportSize.Y or 700
    MainScale.Scale = math.clamp((h - 170) / H_, 0.7, 1.6)
end
FitScale()
if workspace.CurrentCamera then Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), FitScale) end

Connect(ToggleBtn.MouseButton1Click, function() api.SetAuto(not Config["Auto Progress"]) end)
Connect(CloseBtn.MouseButton1Click, function() SetVisible(false) end)
Connect(UnloadBtn.MouseButton1Click, function() Session.Stop() end)
Connect(UserInputService.InputBegan, function(input, gp)
    if not gp and input.KeyCode == (Enum.KeyCode[Config["Toggle Key"]] or Enum.KeyCode.RightControl) then SetVisible(not Root.Visible) end
end)

do
    local dragging, dragStart, startPos
    Connect(Title.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, Root.Position
        end
    end)
    Connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    Connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

task.spawn(function()
    local tick = 0
    local sinceKey, since = nil, os.clock()
    local lastCandy, gained = Data.CandyCorn.Value, 0
    while Session.Alive do
        tick += 1
        local ok, err = pcall(function()
            local lvl = Data.Level.Value
            LevelL.Text = "LV "..Short(lvl)
            local maxXp = math.max(Data.MaxXP.Value, 1)
            Bar.Size = UDim2.new(math.clamp(Data.Exp.Value / maxXp, 0, 1), 0, 1, 0)
            ExpL.Text = Short(Data.Exp.Value).." / "..Short(maxXp).." XP"
            ModeChip.Text = Config["Auto Progress"] and (Loop.Name and string.upper(Loop.Name) or "RUNNING") or "PAUSED"

            local candy = Data.CandyCorn.Value
            gained += math.max(candy - lastCandy, 0)
            lastCandy = candy
            local key = tostring(State.Icon)..tostring(State.Island)
            if key ~= sinceKey then sinceKey, since = key, os.clock() end

            if CurrentTab == "Farm" then
                if tick % 4 == 0 and not MinBox:IsFocused() then PaintFarm() end
                return
            elseif CurrentTab ~= "Status" then
                return
            end

            local counts = InventoryCounts()
            local function Ratio(item)
                local goal = tonumber(Config["Target"][item]) or 0
                return goal > 0 and math.min((counts[item] or 0) / goal, 1) or 1
            end
            for i, d in ipairs(ChipItems) do
                Chips[i].Text = Short(counts[d[1]] or 0)
                Chips[i].TextColor3 = Ratio(d[1]) >= 1 and C.Green or C.Text
            end

            local w = UsableWeapon()
            SetIcon(BadgeIcon, w.Name)
            BadgeL.Text = string.upper(string.sub(w.Name, 1, 6))

            NowL.Text = State.Action
            SinceL.Text = "for "..math.floor(os.clock() - since).."s"
            local t = math.floor(os.clock() - State.Start)
            TimeL.Text = string.format("TIME %02d:%02d:%02d", t // 3600, (t % 3600) // 60, t % 60)
            CandyL.Text = "+"..Short(gained).." CANDY"
            KillL.Text = "KILL "..State.Kills.."  DIE "..State.Deaths
            RateL.Text = Short(gained / math.max(t, 1) * 3600).." candy/hr"
        end)
        if not ok then warn("JoodPiece UI: "..tostring(err)) task.wait(5) end
        task.wait(0.5)
    end
end)

return {
    OnToggle = RefreshToggle,
    Destroy = function() Gui:Destroy() end,
}

end
