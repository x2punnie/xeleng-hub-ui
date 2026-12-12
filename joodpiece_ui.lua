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
    Bg = Color3.fromRGB(11, 20, 46),
    Card = Color3.fromRGB(19, 34, 72),
    Card2 = Color3.fromRGB(31, 52, 102),
    Line = Color3.fromRGB(62, 100, 170),
    Text = Color3.fromRGB(240, 246, 255),
    Dim = Color3.fromRGB(158, 182, 224),
    Accent = Color3.fromRGB(255, 204, 72),
    Green = Color3.fromRGB(96, 228, 150),
    Red = Color3.fromRGB(224, 74, 86),
    Cyan = Color3.fromRGB(104, 208, 255),
    Purple = Color3.fromRGB(196, 140, 255),
    Blue = Color3.fromRGB(64, 130, 224),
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

local W_, H_ = 420, 442
local Root = New("Frame", {Size = UDim2.fromOffset(W_, H_), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24), BackgroundTransparency = 1, Active = true}, Gui)
local MainScale = New("UIScale", {Scale = 1}, Root)
local Main = Box(Root, 0, 0, W_, H_, C.Bg, false)
Main.Active = true
Stroke(Main, C.Cyan, 3)
-- มุมกรอบแบบพิกเซล
for _, at in ipairs({{-5, -5}, {W_ - 7, -5}, {-5, H_ - 7}, {W_ - 7, H_ - 7}}) do
    Box(Main, at[1], at[2], 12, 12, C.Accent, false)
    Box(Main, at[1] + 3, at[2] + 3, 6, 6, C.Bg, false)
end

-- ข้อความพิกเซล (อังกฤษ/ตัวเลข)
local function Px(parent, x, y, w, h, size, color, align)
    local l = Text(parent, x, y, w, h, size, color, Pixel)
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.None
    return l
end
local Right, Center = Enum.TextXAlignment.Right, Enum.TextXAlignment.Center

local Title = New("Frame", {Size = UDim2.fromOffset(W_, 62), BackgroundTransparency = 1, Active = true}, Main)
Box(Title, 98, 22, 224, 34, Color3.fromRGB(18, 60, 130), false) -- เงาป้าย
local Banner = Box(Title, 98, 17, 224, 34, C.Blue, C.Cyan)
Px(Banner, 0, 0, 224, 34, 15, C.Text, Center).Text = "XELENG HUB"
local CloseBtn = Button(Title, W_ - 36, 10, 26, 24, "-", 18)
local Dot = Box(Title, 14, 17, 10, 10, C.Green, false)
local StateL = Text(Title, 30, 11, 64, 22, 12, C.Dim, Bold)

-- เป็ดเกาะหัวหน้าต่าง
local Duck = New("Frame", {Position = UDim2.fromOffset(W_ / 2 - 36, -54), Size = UDim2.fromOffset(72, 66), BackgroundTransparency = 1, ZIndex = 5}, Main)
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
    local color = {Y = Color3.fromRGB(255, 214, 51), K = Color3.fromRGB(11, 13, 24), O = Color3.fromRGB(255, 134, 28), W = Color3.fromRGB(232, 172, 24)}
    for y, row in ipairs(map) do
        for x = 1, #row do
            local c = color[string.sub(row, x, x)]
            if c then New("Frame", {Position = UDim2.fromOffset((x - 1) * 6, (y - 1) * 6), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 5}, Duck) end
        end
    end
end

local Pages, CurrentTab, NavButtons = {}, "Status", {}
local function ShowTab(name)
    CurrentTab = name
    for key, page in pairs(Pages) do page.Visible = key == name end
    for key, b in pairs(NavButtons) do b.BackgroundColor3 = key == name and C.Blue or C.Card2 end
end
Pages.Status = New("Frame", {Position = UDim2.fromOffset(10, 62), Size = UDim2.fromOffset(400, 322), BackgroundTransparency = 1}, Main)
for _, name in ipairs({"Farm", "Setting"}) do
    Pages[name] = New("Frame", {Position = UDim2.fromOffset(11, 62), Size = UDim2.fromOffset(280, 228), BackgroundTransparency = 1}, Main)
    New("UIScale", {Scale = 1.42}, Pages[name])
end

-----------------------------------------------------------------------------------------------------
-- หน้าสถานะ

local S = Pages.Status

local SubL = Text(S, 0, 0, 400, 18, 14, C.Dim, Bold)
SubL.TextXAlignment = Center

local function Stat(i, label, color)
    local cell = Box(S, (i - 1) * 101.5, 24, 95, 56)
    Box(cell, 0, 0, 95, 3, color, false)
    Px(cell, 8, 10, 86, 13, 11, C.Dim).Text = label
    return Text(cell, 8, 27, 82, 24, 19, color, Bold)
end
local LevelL = Stat(1, "LEVEL", C.Text)
local FruitL = Stat(2, "FRUIT", C.Purple)
local CandyL = Stat(3, "CANDY", C.Accent)
local PumpL = Stat(4, "PUMPKIN", C.Red)

local RateL = Text(S, 0, 86, 400, 18, 14, C.Text, Bold)
RateL.TextXAlignment = Center

-- ความคืบหน้า Reroll 4 อย่าง (ตัวละเป้าใน Target)
Px(S, 0, 111, 200, 14, 11, C.Accent).Text = "REROLL SET"
local SetL = Px(S, 200, 111, 200, 14, 11, C.Text, Right)
local Blocks = {}
local BarBg = Box(S, 0, 129, 400, 16, C.Card)
for i = 1, 33 do Blocks[i] = Box(BarBg, 3 + (i - 1) * 12, 3, 10, 10, C.Card2, false) end

local NowBox = Box(S, 0, 154, 400, 86, Color3.fromRGB(16, 64, 96), C.Cyan)
local NowIcon = New("Frame", {Position = UDim2.fromOffset(12, 22), Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 1}, NowBox)
local KindL = Px(NowBox, 66, 10, 260, 13, 11, C.Cyan)
local SinceL = Px(NowBox, 290, 10, 100, 13, 11, C.Dim, Right)
local NowL = Text(NowBox, 66, 27, 324, 52, 17, C.Text, Bold)
NowL.TextWrapped, NowL.TextTruncate = true, Enum.TextTruncate.AtEnd

local LogRows = {}
for i = 1, 2 do
    local y = 245 + (i - 1) * 19
    LogRows[i] = {Time = Text(S, 2, y, 42, 19, 13, C.Dim), Text = Text(S, 48, y, 350, 19, 14, C.Dim)}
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

local ChipItems = {{"Race Reroll", "Race"}, {"Trait Reroll", "Trait"}, {"Clan Reroll", "Clan"}, {"Card Booster", "Card"}}
local Chips = {}
for i, d in ipairs(ChipItems) do
    local cell = Box(S, (i - 1) * 101.5, 288, 95, 30)
    local icon = New("Frame", {Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1}, cell)
    SetIcon(icon, d[1])
    Chips[i] = Text(cell, 27, 0, 66, 30, 13, C.Text, Bold)
end

-----------------------------------------------------------------------------------------------------
-- แท็บฟาร์ม

local F = Pages.Farm
local ModeBtns = {Loop = Button(F, 0, 0, 138, 26, "วนลูป"), Order = Button(F, 142, 0, 138, 26, "ทำจนครบทีละอัน")}
ModeBtns.Loop.Name, ModeBtns.Order.Name = "ModeLoop", "ModeOrder"

local Labels = {Dragon = "ผลมังกร", Alucard = "อลูคาร์ด", Vampire = "เผ่าแวมไพร์", Reroll = "Reroll 4 อย่าง", Ticket = "ตั๋วฟักทอง",
    Gilgamesh = "กิลกาเมช", Von = "Von Joestar", Godzilla = "Godzilla", Gyutaro = "Brother Head", Level = "เลเวล"}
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

Text(F, 2, 184, 190, 24, 11, C.Dim).Text = "นาทีต่องาน (ตอนวนลูป)"
local MinBox = Input(F, 202, 184, 78, 24)
MinBox.Name = "Minutes"
Text(F, 2, 212, 278, 14, 9, C.Dim).Text = "* ยังหาที่ฟาร์มไม่ได้ จะซื้อ/เก็บเองเมื่อมีทาง"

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
for i, d in ipairs({{"Remove Camera Shake", "ปิดกล้องสั่น"}, {"Remove VFX", "ปิดเอฟเฟกต์"}, {"Remove SFX", "ปิดเสียง"}, {"Boost FPS", "Boost FPS"}}) do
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
local CapBox = Input(capRow, 202, 4, 70, 20, "ไม่จำกัด")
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
Text(T, 2, 164, 278, 14, 10, C.Dim).Text = "ปุ่มซ่อน/แสดง UI: "..tostring(Config["Toggle Key"]).." หรือกดโลโก้"
local UnloadBtn = Button(T, 0, 196, 280, 28, "ปิดสคริปต์ (UNLOAD)")
UnloadBtn.BackgroundColor3, UnloadBtn.TextColor3 = Color3.fromRGB(55, 28, 32), C.Red

-----------------------------------------------------------------------------------------------------
-- แถบล่าง: ตั้งค่า / ฟาร์ม / หยุด

local NavY = H_ - 48
for i, d in ipairs({{"Setting", "ตั้งค่า"}, {"Farm", "เป้าฟาร์ม"}}) do
    local b = Button(Main, 10 + (i - 1) * 123, NavY, 117, 38, d[2], 17)
    b.Name = "Tab"..d[1]
    NavButtons[d[1]] = b
    Connect(b.MouseButton1Click, function() ShowTab(CurrentTab == d[1] and "Status" or d[1]) end)
end
local ToggleBtn = Button(Main, 256, NavY, 154, 38, "", 17)
ToggleBtn.Name = "Auto"
ShowTab("Status")

local function RefreshToggle()
    local on = Config["Auto Progress"]
    ToggleBtn.Text = on and "หยุดฟาร์ม" or "เริ่มฟาร์ม"
    ToggleBtn.BackgroundColor3 = on and C.Red or C.Green
    ToggleBtn.TextColor3 = on and C.Text or C.Bg
    Dot.BackgroundColor3 = on and C.Green or C.Red
    StateL.Text = on and "online" or "paused"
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
    MainScale.Scale = math.clamp((h - 150) / H_, 0.6, 1.25)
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
            local t = math.floor(os.clock() - State.Start)
            SubL.Text = string.format("Jood Piece  ·  %s  ·  %02d:%02d:%02d", LocalPlayer.Name, t // 3600, (t % 3600) // 60, t % 60)
            LevelL.Text = Short(Data.Level.Value)
            FruitL.Text = Short(counts["Dragon Fruit"] or 0)
            CandyL.Text = Short(candy)
            PumpL.Text = Short(Data.Pumpkin.Value)
            RateL.Text = Short(gained / math.max(t, 1) * 3600).." candy/ชม.  ·  "..State.Kills.." kills  ·  ตาย "..State.Deaths

            local have, goal = 0, 0
            for i, d in ipairs(ChipItems) do
                local n, g = counts[d[1]] or 0, tonumber(Config["Target"][d[1]]) or 0
                have += math.min(n, g)
                goal += g
                Chips[i].Text = d[2].." "..Short(n)
                Chips[i].TextColor3 = n >= g and C.Green or C.Text
            end
            local ratio = goal > 0 and have / goal or 1
            SetL.Text = Short(have).." / "..Short(goal)
            for i, block in ipairs(Blocks) do
                block.BackgroundColor3 = i <= math.floor(ratio * #Blocks) and C.Accent or C.Card2
            end

            -- งานที่ไม่มีรูปไอเทม (เช่นฟาร์มเกาะ) โชว์อาวุธที่ใช้อยู่แทน
            SetIcon(NowIcon, State.Icon and Items:FindFirstChild(State.Icon) and State.Icon or UsableWeapon().Name)
            KindL.Text = "NOW"..(Loop.Name and ("  "..string.upper(Loop.Name)) or "")
            SinceL.Text = math.floor(os.clock() - since).."s"
            NowL.Text = State.Action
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
