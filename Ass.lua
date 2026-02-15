-- [1] تنظيف وحماية
if game.CoreGui:FindFirstChild("N6O_True_Black_Isolation") then 
    game.CoreGui.N6O_True_Black_Isolation:Destroy() 
end

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "N6O_True_Black_Isolation"

-- [2] زر N6O الدائري (مفتاح العزل)
local MainBtn = Instance.new("TextButton", ScreenGui)
MainBtn.Size = UDim2.new(0, 90, 0, 90)
MainBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
MainBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MainBtn.Text = "N6O"
MainBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
MainBtn.Font = Enum.Font.GothamBold
MainBtn.TextSize = 24
Instance.new("UICorner", MainBtn).CornerRadius = UDim.new(1, 0)
local Stroke = Instance.new("UIStroke", MainBtn)
Stroke.Color = Color3.fromRGB(255, 0, 0)
Stroke.Thickness = 3

-- [3] محرك البحث "المستحيل" (يصيد السيرفرات الميتة فعلياً)
local function FindTrueGhostServer()
    MainBtn.Text = "قفل.."
    local HS = game:GetService("HttpService")
    local TS = game:GetService("TeleportService")
    local PID = game.PlaceId
    
    local cursor = ""
    local FoundServer = false
    
    -- بنسوي حلقة تكرار عميقة جداً (لحد ما نلقى السيرفر الميت)
    while not FoundServer do
        local url = "https://games.roblox.com/v1/games/"..PID.."/servers/Public?sortOrder=Asc&limit=100&cursor="..cursor
        local s, r = pcall(function() return game:HttpGet(url) end)
        
        if s then
            local data = HS:JSONDecode(r)
            if data and data.data then
                -- الحين نمشي بالعكس من أبعد سيرفر في الصفحة
                for i = #data.data, 1, -1 do
                    local server = data.data[i]
                    -- الشرط القاتل: شخص واحد فقط!
                    if server.playing == 1 and server.id ~= game.JobId then
                        MainBtn.Text = "عزل!"
                        FoundServer = true
                        TS:TeleportToPlaceInstance(PID, server.id, game.Players.LocalPlayer)
                        return
                    end
                end
                
                if data.nextPageCursor then
                    cursor = data.nextPageCursor
                else
                    break
                end
            else
                break
            end
        end
        task.wait(0.1) -- سرعة البحث
    end
    -- لو ما لقى شيء ميت (مستحيل)، يرجعك لنفس الماب
    TS:Teleport(PID)
end

-- [4] رادار الطرد الفوري (0.1 ثانية)
-- هذا الجزء يضمن إن "محد يدخل بعده أبداً"؛ لو دخل أحد، السكربت يطردك لسيرفر ثاني فوراً
task.spawn(function()
    while task.wait(0.1) do
        local CurrentPlayers = game.Players:GetPlayers()
        if #CurrentPlayers > 2 then
            FindTrueGhostServer()
            break
        end
    end
end)

-- [5] تفعيل الـ Anti-AFK (عشان ما تطلع وتفقد السيرفر الميت)
task.spawn(function()
    local VU = game:GetService("VirtualUser")
    game.Players.LocalPlayer.Idled:Connect(function()
        VU:CaptureController()
        VU:ClickButton2(Vector2.new())
    end)
end)

MainBtn.MouseButton1Click:Connect(FindTrueGhostServer)

-- نظام سحب الزر للجوال
local dragging, dragStart, startPos
MainBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = MainBtn.Position
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
MainBtn.InputEnded:Connect(function() dragging = false end)
