-- Xeleng Hub UI (Jood Piece)
-- สคริปต์หลักโหลดไฟล์นี้ด้วย loadstring แล้วเรียก: ui = loadstring(src)()(api)
-- คืนค่า {OnToggle, Destroy}

return function(api)

local Config, State, Log, LogChanged, Session = api.Config, api.State, api.Log, api.LogChanged, api.Session
local Connect, SaveSettings, Perf, Data, UsableWeapon = api.Connect, api.SaveSettings, api.Perf, api.Data, api.UsableWeapon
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
local Pixel = Font.new("rbxasset://fonts/families/PressStart2P.json") -- ทั้ง UI ใช้ฟอนต์นี้ฟอนต์เดียว
local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function Stroke(o, color, t) return New("UIStroke", {Color = color or C.Line, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter}, o) end
local function Fill(parent, x, y, w, h, color, z, transparency)
    return New("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BackgroundTransparency = transparency or 0, BorderSizePixel = 0, ZIndex = z or 1}, parent)
end
-- ขอบบนสว่าง ขอบล่างมืด ให้ดูนูน
local function Bevel(o)
    New("Frame", {Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.86, BorderSizePixel = 0}, o)
    New("Frame", {Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0}, o)
end
local function Box(parent, x, y, w, h, color, border)
    local f = New("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or C.Card, BorderSizePixel = 0}, parent)
    if border ~= false then Stroke(f, border) Bevel(f) end
    return f
end
local function Text(parent, x, y, w, h, size, color)
    return New("TextLabel", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, FontFace = Pixel, TextSize = size, TextColor3 = color or C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ""}, parent)
end
local function Button(parent, x, y, w, h, text, size)
    local b = New("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.Card2, BorderSizePixel = 0, AutoButtonColor = true, FontFace = Pixel, TextSize = size or 11, TextColor3 = C.Text, Text = text}, parent)
    Stroke(b)
    Bevel(b)
    return b
end
local function Input(parent, x, y, w, h, placeholder)
    local b = New("TextBox", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.Card2, BorderSizePixel = 0, FontFace = Pixel, TextSize = 10, TextColor3 = C.Text, PlaceholderText = placeholder or "", PlaceholderColor3 = C.Dim, ClearTextOnFocus = false, Text = ""}, parent)
    Stroke(b)
    return b
end

-- ภาพพิกเซล: แต่ละตัวอักษรคือ 1 ช่อง "." = โปร่ง
local Palette = {
    K = Color3.fromRGB(22, 19, 33), W = Color3.fromRGB(245, 242, 255), R = Color3.fromRGB(232, 66, 76), D = Color3.fromRGB(150, 32, 54),
    C = Color3.fromRGB(94, 214, 240), B = Color3.fromRGB(52, 118, 204), Y = Color3.fromRGB(255, 210, 60), O = Color3.fromRGB(240, 136, 36),
    T = Color3.fromRGB(236, 208, 156), N = Color3.fromRGB(150, 98, 56), P = Color3.fromRGB(188, 112, 236), M = Color3.fromRGB(238, 80, 156),
    G = Color3.fromRGB(78, 190, 84), L = Color3.fromRGB(150, 232, 112),
}
local function DrawMap(parent, map, x, y, px, colors, z)
    for row, line in ipairs(map) do
        -- รวมช่องสีเดียวกันที่ติดกันเป็น Frame เดียว
        local i = 1
        while i <= #line do
            local ch = string.sub(line, i, i)
            local j = i
            while string.sub(line, j + 1, j + 1) == ch do j += 1 end
            local color = (colors or Palette)[ch]
            if color then Fill(parent, x + (i - 1) * px, y + (row - 1) * px, (j - i + 1) * px, px, color, z) end
            i = j + 1
        end
    end
end
local Icons = {
    ["Race Reroll"] = {"....RR....", "...RWRR...", "..RWRRRD..", "..RRRRDD..", ".RRRRRDDD.", ".RWRRRDDD.", "..RRRDDD..", "..RRRDDD..", "...RDDD...", "....DD...."},
    ["Trait Reroll"] = {"..........", "..CCCCCC..", ".CWWCCCBB.", "CWCCCCCCBB", "BBBBBBBBBB", ".CCCCCBBB.", "..CCCCBB..", "...CCBB...", "....CB....", ".........."},
    ["Clan Reroll"] = {"..........", ".NNNNNNNN.", "NTTTTTTTTN", ".TKKKKKKT.", ".TTTTTTTT.", ".TKKKKKTT.", ".TTTTTTTT.", "NTTTTTRRTN", ".NNNNNRNN.", "......R..."},
    ["Card Booster"] = {".PPPPPPPP.", ".PWWWWWWP.", ".PWKKKKWP.", ".PKKYYKKP.", ".PKYYYYKP.", ".PKKYYKKP.", ".PKYKKYKP.", ".PWKKKKWP.", ".PWWWWWWP.", ".PPPPPPPP."},
    ["Dragon Fruit"] = {"...G..G...", "....GG....", "..MMGGMM..", ".MMMMMMMM.", "GMWMMMMMMG", ".MMMYMMYM.", "GMMMMMMMMG", ".MMYMMMMM.", "..MMMMMM..", "....MM...."},
    Dragon = {"Y........Y", "YY.CCCC.YY", ".YCBBBBCY.", "..CBBBBC..", ".CBYBBYBC.", ".CBKBBKBC.", "..CBBBBC..", "..CWKKWC..", "...CBBC...", "....CC...."},
    Sword = {"........WW", ".......WWW", "......WWW.", ".....WWW..", "Y...WWW...", ".Y.WWW....", "..YWW.....", "..NYY.....", ".NN..Y....", "NN........"},
}
local function SetIcon(holder, key, px)
    if holder:GetAttribute("Key") == key then return end
    holder:SetAttribute("Key", key)
    holder:ClearAllChildren()
    DrawMap(holder, Icons[key] or Icons.Sword, 0, 0, px)
end

-- โลโก้ค่าย (24x20)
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

-----------------------------------------------------------------------------------------------------
-- โครงหน้าต่าง

local Gui = New("ScreenGui", {Name = "XelengJoodPiece", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true}, (gethui and gethui()) or CoreGui)

local W_, H_ = 300, 320
local Root = New("Frame", {Size = UDim2.fromOffset(W_, H_), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 34), BackgroundTransparency = 1, Active = true}, Gui)
local MainScale = New("UIScale", {Scale = 1}, Root)

local function Layer(z) return New("Frame", {Size = UDim2.fromOffset(W_, H_), BackgroundTransparency = 1, ZIndex = z}, Root) end

-- แผ่นมุมตัดแบบพิกเซล ยื่นออกจากหน้าต่าง out พิกเซล
local function Plate(parent, out, color, dx, dy, transparency)
    local x, y, w, h, n = -out + (dx or 0), -out + (dy or 0), W_ + out * 2, H_ + out * 2, 4
    Fill(parent, x + n, y, w - n * 2, n, color, 1, transparency)
    Fill(parent, x, y + n, w, h - n * 2, color, 1, transparency)
    Fill(parent, x + n, y + h - n, w - n * 2, n, color, 1, transparency)
end
local Frame = Layer(0)
Plate(Frame, 12, Color3.new(0, 0, 0), 7, 9, 0.55) -- เงา
Plate(Frame, 12, Color3.fromRGB(12, 9, 22))
Plate(Frame, 10, Color3.fromRGB(126, 88, 182))
Fill(Frame, -6, -10, W_ + 12, 3, Color3.fromRGB(202, 166, 250))
Fill(Frame, -10, -6, 3, H_ + 12, Color3.fromRGB(176, 138, 232))
Fill(Frame, -6, H_ + 7, W_ + 12, 3, Color3.fromRGB(68, 44, 110))
Fill(Frame, W_ + 7, -6, 3, H_ + 12, Color3.fromRGB(82, 56, 128))
Fill(Frame, -3, -3, W_ + 6, H_ + 6, Color3.fromRGB(12, 9, 22))

local Main = Box(Root, 0, 0, W_, H_, C.Bg, false)
Main.Active, Main.ZIndex = true, 1
Fill(Main, 0, 0, W_, 48, Color3.fromRGB(34, 28, 56))
Fill(Main, 0, 48, W_, 2, Color3.fromRGB(12, 9, 22))

-- เถาวัลย์สองเส้นพันสลับกันรอบกรอบ
local Vine = Layer(3)
do
    local mid = 7 -- กึ่งกลางกรอบ (ระยะจากหน้าต่างออกไป)
    local sides = {
        {len = W_ + mid * 2, at = function(t, off) return -mid + t, -mid - off end},
        {len = H_ + mid * 2, at = function(t, off) return W_ + mid + off, -mid + t end},
        {len = W_ + mid * 2, at = function(t, off) return W_ + mid - t, H_ + mid + off end},
        {len = H_ + mid * 2, at = function(t, off) return -mid - off, H_ + mid - t end},
    }
    local leaf = {".LL..", "LLLG.", ".LGGG", "..GG."}
    local flower = {".M.", "MYM", ".M."}
    local run, leaves = 0, 0
    for _, side in ipairs(sides) do
        for t = 0, side.len - 1, 4 do
            local wave = math.sin((run + t) / 13)
            local x, y = side.at(t, math.floor(wave * 2.5 + 0.5) * 2)
            Fill(Vine, x - 2, y - 2, 5, 5, Palette.G, 2)
            local x2, y2 = side.at(t, math.floor(-wave * 2.5 + 0.5) * 2)
            Fill(Vine, x2 - 1, y2 - 1, 4, 4, Color3.fromRGB(42, 116, 62), 1)
        end
        for t = 18, side.len - 12, 38 do
            leaves += 1
            local x, y = side.at(t, leaves % 2 == 0 and 7 or -4)
            if leaves % 4 == 0 then DrawMap(Vine, flower, x - 4, y - 4, 3, nil, 3) else DrawMap(Vine, leaf, x - 5, y - 4, 2, nil, 3) end
        end
        run += side.len
    end
end

-- เถาวัลย์เลื้อยเป็นเกลียวเข้ามาใน UI แล้วหดกลับ (เป็น Frame เฉยๆ กดปุ่มทะลุได้)
local Creepers = {}
do
    local layer = Layer(4)
    local leaf = {".LL..", "LLLG.", ".LGGG", "..GG."}
    local dark = Color3.fromRGB(34, 104, 54)
    -- จุดออกบนกรอบ, ทิศเริ่ม (องศา), ทิศม้วน, เริ่มช้ากว่าตัวแรกกี่วินาที
    -- แค่ 2 เส้นจากมุมล่างกับขวา จะได้ไม่รกและไม่กินเฟรม
    local roots = {{-7, 270, -22, -1, 0}, {W_ + 7, 128, 168, -1, 0.5}}
    for _, root in ipairs(roots) do
        local x, y, base, dir = root[1], root[2], math.rad(root[3]), root[4]
        local steps, segs = 34, {}
        for i = 1, steps do
            local k = i / steps
            local angle = base + dir * (k * k * math.pi * 2.6 + math.sin(i / 4) * 0.25)
            local len = 5 - 2.6 * k
            x += math.cos(angle) * len
            y += math.sin(angle) * len
            local parts = {}
            local thick = k < 0.45 and 5 or (k < 0.75 and 4 or 3)
            local twist = math.sin(i * 0.75) * (thick - 1)
            local function Add(px, py, w, color, z)
                table.insert(parts, Fill(layer, math.floor(px - w / 2 + 0.5), math.floor(py - w / 2 + 0.5), w, w, color, z))
            end
            -- สองเกลียว: เกลียวเข้มพันรอบแกนเขียว
            Add(x, y, thick + 2, Color3.fromRGB(14, 34, 24), 1)
            Add(x, y, thick, Palette.G, 2)
            Add(x - math.sin(angle) * twist, y + math.cos(angle) * twist, 3, math.cos(i * 0.75) > 0 and Palette.L or dark, 3)
            if i % 7 == 4 and i < steps - 4 then
                local side = (i // 7) % 2 == 0 and 8 or -8
                local holder = New("Frame", {Position = UDim2.fromOffset(math.floor(x - math.sin(angle) * side - 5), math.floor(y + math.cos(angle) * side - 4)), Size = UDim2.fromOffset(10, 8), BackgroundTransparency = 1, ZIndex = 4}, layer)
                DrawMap(holder, leaf, 0, 0, 2)
                table.insert(parts, holder)
            end
            for _, part in ipairs(parts) do part.Visible = false end
            segs[i] = parts
        end
        table.insert(Creepers, {segs = segs, delay = root[5], shown = 0})
    end
end
-- รอบละ 16 วินาที: เลื้อยออก 2.6 / ค้าง 0.8 / หดกลับ 2 / พักยาว
local function Creep(time)
    for _, vine in ipairs(Creepers) do
        local t = time - vine.delay
        t = t < 0 and 16 or t % 16
        local k = 0
        if t < 2.6 then k = t / 2.6 elseif t < 3.4 then k = 1 elseif t < 5.4 then k = 1 - (t - 3.4) / 2 end
        local n = math.floor(k * #vine.segs + 0.5)
        while vine.shown < n do
            vine.shown += 1
            for _, part in ipairs(vine.segs[vine.shown]) do part.Visible = true end
        end
        while vine.shown > n do
            for _, part in ipairs(vine.segs[vine.shown]) do part.Visible = false end
            vine.shown -= 1
        end
    end
end

-- ข้อความพิกเซล
local function Px(parent, x, y, w, h, size, color, align)
    local l = Text(parent, x, y, w, h, size, color)
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.None
    return l
end
local Right, Center = Enum.TextXAlignment.Right, Enum.TextXAlignment.Center

local Title = New("Frame", {Size = UDim2.fromOffset(W_, 48), BackgroundTransparency = 1, Active = true}, Main)
DrawMap(Title, LogoMap, 8, 4, 2, LogoColor)
local Letters = {
    X = {"X...X", "X...X", ".X.X.", "..X..", ".X.X.", "X...X", "X...X"},
    E = {"XXXXX", "X....", "X....", "XXXX.", "X....", "X....", "XXXXX"},
    L = {"X....", "X....", "X....", "X....", "X....", "X....", "XXXXX"},
    N = {"X...X", "XX..X", "XX..X", "X.X.X", "X..XX", "X..XX", "X...X"},
    G = {".XXXX", "X....", "X....", "X.XXX", "X...X", "X...X", ".XXX."},
    H = {"X...X", "X...X", "X...X", "XXXXX", "X...X", "X...X", "X...X"},
    U = {"X...X", "X...X", "X...X", "X...X", "X...X", "X...X", ".XXX."},
    B = {"XXXX.", "X...X", "X...X", "XXXX.", "X...X", "X...X", "XXXX."},
}
-- เงา -> ขอบดำ -> ตัวอักษรไล่สีทีละแถว
local function Wordmark(parent, word, x, y, px, shades)
    local cells = {}
    for i = 1, #word do
        for row, line in ipairs(Letters[string.sub(word, i, i)]) do
            for col = 1, 5 do
                if string.sub(line, col, col) == "X" then
                    local top = row == 1 or string.sub(Letters[string.sub(word, i, i)][row - 1], col, col) ~= "X"
                    table.insert(cells, {x + ((i - 1) * 6 + col - 1) * px, y + (row - 1) * px, row, top})
                end
            end
        end
    end
    for _, c in ipairs(cells) do Fill(parent, c[1] + 2, c[2] + 3, px + 3, px + 2, Color3.fromRGB(6, 4, 14), 1) end
    for _, c in ipairs(cells) do Fill(parent, c[1] - 2, c[2] - 2, px + 5, px + 4, Color3.fromRGB(14, 28, 72), 2) end
    for _, c in ipairs(cells) do
        Fill(parent, c[1], c[2], px + 1, px, shades[c[3]], 3)
        if c[4] then Fill(parent, c[1], c[2], px + 1, 1, Color3.new(1, 1, 1), 4) end
    end
end
local rgb = Color3.fromRGB
Wordmark(Title, "XELENG", 63, 11, 4, {rgb(232, 248, 255), rgb(188, 232, 255), rgb(132, 208, 255), rgb(92, 180, 250), rgb(62, 148, 240), rgb(48, 118, 222), rgb(40, 92, 196)})
Wordmark(Title, "HUB", 211, 18, 3, {rgb(255, 250, 214), rgb(255, 236, 140), rgb(255, 214, 51), rgb(255, 190, 40), rgb(246, 160, 34), rgb(228, 130, 30), rgb(204, 104, 26)})
local Dot = Box(Title, W_ - 22, 38, 8, 8, C.Green, false)

-- เป็ดเกาะบนกรอบ
local Duck = Layer(5)
DrawMap(Duck, {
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
}, W_ / 2 - 30, -63, 5, {Y = Color3.fromRGB(255, 214, 51), K = Color3.fromRGB(22, 19, 33), O = Color3.fromRGB(255, 134, 28), W = Color3.fromRGB(232, 172, 24)})
local CloseBtn = Button(Title, W_ - 28, 14, 20, 20, "-", 12)

local Pages, CurrentTab, NavButtons = {}, "Status", {}
local function ShowTab(name)
    CurrentTab = name
    for key, page in pairs(Pages) do page.Visible = key == name end
    for key, b in pairs(NavButtons) do b.BackgroundColor3 = key == name and C.Blue or C.Card2 end
end
for _, name in ipairs({"Status", "Farm", "Setting"}) do
    Pages[name] = New("Frame", {Position = UDim2.fromOffset(10, 54), Size = UDim2.fromOffset(280, 228), BackgroundTransparency = 1}, Main)
end

-----------------------------------------------------------------------------------------------------
-- หน้าสถานะ

local S = Pages.Status

Px(S, 0, 0, 180, 16, 11, C.Text).Text = LocalPlayer.Name
local LevelL = Px(S, 170, 0, 110, 16, 11, C.Green, Right)
local BarBg = Box(S, 0, 19, 280, 12, C.Card)
local Bar = Box(BarBg, 0, 0, 0, 12, Color3.fromRGB(46, 130, 78), false)
local ExpL = Px(BarBg, 0, 0, 280, 12, 8, C.Text, Center)
ExpL.ZIndex = 2
ExpL.TextStrokeTransparency = 0.3

-- อาวุธ + ของที่มี
local Badge = Box(S, 0, 37, 44, 52, C.Card, C.Accent)
local BadgeIcon = New("Frame", {Position = UDim2.fromOffset(7, 3), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1}, Badge)
local BadgeL = Px(Badge, 0, 39, 44, 10, 8, C.Accent, Center)

local ChipItems = {
    {"Race Reroll", "RACE", C.Green}, {"Trait Reroll", "TRAIT", C.Cyan}, {"Clan Reroll", "CLAN", C.Accent},
    {"Card Booster", "CARD", C.Purple}, {"Dragon Fruit", "FRUIT", C.Red},
}
local Chips = {}
for i, d in ipairs(ChipItems) do
    local cell = Box(S, 48 + (i - 1) * 46.8, 37, 44, 52)
    local icon = New("Frame", {Position = UDim2.fromOffset(12, 3), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1}, cell)
    SetIcon(icon, d[1], 2)
    Chips[i] = Px(cell, 0, 26, 44, 10, 10, C.Text, Center)
    Px(cell, 0, 39, 44, 10, 8, d[3], Center).Text = d[2]
end

local NowBox = Box(S, 0, 95, 280, 94, C.Card, C.Purple)
Px(NowBox, 8, 6, 130, 10, 9, C.Cyan).Text = "NOW DOING"
local ModeChip = Px(NowBox, 100, 6, 110, 10, 9, C.Accent)
local SinceL = Px(NowBox, 142, 6, 130, 10, 9, C.Dim, Right)
local NowL = Text(NowBox, 8, 19, 264, 28, 10, C.Green)
NowL.TextWrapped, NowL.TextTruncate = true, Enum.TextTruncate.None
NowL.TextYAlignment = Enum.TextYAlignment.Center
Box(NowBox, 8, 48, 264, 1, C.Line, false)
local LogRows = {}
for i = 1, 3 do
    local y = 52 + (i - 1) * 13
    LogRows[i] = {Time = Px(NowBox, 8, y, 30, 13, 8, C.Dim), Text = Px(NowBox, 45, y, 228, 13, 8, C.Dim)}
end
-- ตัดข้อความเอง ตัว "…" ของระบบไม่ใช่พิกเซล
local function Short_(text, n) return #text > n and string.sub(text, 1, n - 2)..".." or text end
local function RefreshLog()
    for i, row in ipairs(LogRows) do
        local e = Log[i]
        row.Time.Text = e and e.Time or ""
        row.Text.Text = e and Short_(e.Text, 50) or ""
        row.Text.TextColor3 = i == 1 and C.Text or C.Dim
    end
end
Connect(LogChanged.Event, RefreshLog)
RefreshLog()

local Stats = Box(S, 0, 195, 280, 32)
local TimeL = Px(Stats, 8, 5, 150, 10, 9, C.Text)
local CandyL = Px(Stats, 120, 5, 152, 10, 9, C.Accent, Right)
local KillL = Px(Stats, 8, 18, 160, 10, 9, C.Cyan)
local RateL = Px(Stats, 120, 18, 152, 10, 8, C.Dim, Right)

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
    local label = Text(b, 8, 0, 94, 26, 9, C.Text)
    label.Text = Labels[name]..(Goals[name].Note and " *" or "")
    local count = Text(b, 98, 0, 32, 26, 9, C.Dim)
    count.TextXAlignment = Enum.TextXAlignment.Right
    GoalBtns[name] = {Button = b, Label = label, Count = count}
end

Text(F, 2, 184, 196, 24, 9, C.Dim).Text = "Minutes per task (loop)"
local MinBox = Input(F, 202, 184, 78, 24)
MinBox.Name = "Minutes"
Text(F, 2, 212, 278, 14, 8, C.Dim).Text = "* no source found yet"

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
for i, d in ipairs({{"Remove Camera Shake", "No camera shake"}, {"Remove VFX", "No VFX"}, {"Remove SFX", "No SFX"}, {"Boost FPS", "Boost FPS"}, {"White Screen", "White screen"}}) do
    local key = d[1]
    local row = Box(T, 0, (i - 1) * 30, 280, 26)
    Text(row, 10, 0, 200, 26, 10, C.Text).Text = d[2]
    local b = Button(row, 224, 3, 48, 20, "", 9)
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
local capRow = Box(T, 0, 150, 280, 26)
Text(capRow, 10, 0, 180, 26, 10, C.Text).Text = "FPS cap"
local CapBox = Input(capRow, 190, 3, 82, 20, "no limit")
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
Text(T, 2, 181, 278, 14, 8, C.Dim).Text = "Hide: "..tostring(Config["Toggle Key"]).." / logo"
local UnloadBtn = Button(T, 0, 199, 280, 27, "UNLOAD SCRIPT")
UnloadBtn.BackgroundColor3, UnloadBtn.TextColor3 = Color3.fromRGB(55, 28, 32), C.Red

-----------------------------------------------------------------------------------------------------
-- แถบล่าง: ตั้งค่า / ฟาร์ม / หยุด

local NavY = H_ - 34
for i, d in ipairs({{"Setting", "SETTINGS"}, {"Farm", "FARM"}}) do
    local b = Button(Main, 10 + (i - 1) * 90, NavY, 86, 26, d[2], 11)
    b.Name = "Tab"..d[1]
    NavButtons[d[1]] = b
    Connect(b.MouseButton1Click, function() ShowTab(CurrentTab == d[1] and "Status" or d[1]) end)
end
local ToggleBtn = Button(Main, 190, NavY, 100, 26, "", 11)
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

-- ปุ่มเปิด/ปิด UI: โลโก้ค่าย
local LogoBtn = Button(Gui, 0, 0, 56, 48, "")
LogoBtn.Position = UDim2.new(0, 14, 0.5, -24)
LogoBtn.BackgroundColor3 = C.Bg
local LogoLine = LogoBtn:FindFirstChildOfClass("UIStroke")
LogoLine.Color, LogoLine.Thickness = C.Accent, 2
DrawMap(LogoBtn, LogoMap, 4, 4, 2, LogoColor)
local function SetVisible(v)
    Root.Visible = v
    LogoLine.Color = v and C.Accent or C.Line
end
Connect(LogoBtn.MouseButton1Click, function() SetVisible(not Root.Visible) end)

local function FitScale()
    local cam = workspace.CurrentCamera
    local h = cam and cam.ViewportSize.Y or 700
    MainScale.Scale = math.clamp((h - 190) / H_, 0.7, 1.6)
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
            SetIcon(BadgeIcon, w.Name, 3)
            BadgeL.Text = string.upper(string.sub(w.Name, 1, 6))

            NowL.Text = State.Action
            SinceL.Text = "for "..math.floor(os.clock() - since).."s"
            local t = math.floor(os.clock() - State.Start)
            TimeL.Text = string.format("TIME %02d:%02d:%02d", t // 3600, (t % 3600) // 60, t % 60)
            CandyL.Text = "+"..Short(gained).." CANDY"
            KillL.Text = "DRAGON "..State.Dragons.."  ALL "..Config["Dragon Kills"]
            RateL.Text = "KILL "..State.Kills.."  DIE "..State.Deaths
        end)
        if not ok then warn("JoodPiece UI: "..tostring(err)) task.wait(5) end
        task.wait(0.5)
    end
end)

-- อนิเมชั่นเถาวัลย์ (ขยับเฉพาะตอน UI แสดงอยู่)
task.spawn(function()
    local started = os.clock()
    while Session.Alive and Gui.Parent do
        if Root.Visible then Creep(os.clock() - started) end
        task.wait(0.08)
    end
end)

return {
    OnToggle = RefreshToggle,
    Destroy = function() Gui:Destroy() end,
}

end
