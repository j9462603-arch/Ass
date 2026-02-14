-- [1] تنظيف وحماية
if game.CoreGui:FindFirstChild("N6O_Final_Isolation") then 
    game.CoreGui.N6O_Final_Isolation:Destroy() 
end

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "N6O_Final_Isolation"

-- [2] زر N6O الدائري الفخم
local MainBtn = Instance.new("TextButton", ScreenGui)
MainBtn.Size = UDim2.new(0, 90, 0, 90)
MainBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
MainBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainBtn.Text = "N6O"
MainBtn.TextColor3 = Color3.fromRGB(0, 255, 255)
MainBtn.Font = Enum.Font.GothamBold
MainBtn.TextSize = 22
Instance.new("UICorner", MainBtn).CornerRadius = UDim.new(1, 0)
local Stroke = Instance.new("UIStroke", MainBtn)
Stroke.Color = Color3.fromRGB(0, 255, 255)
Stroke.Thickness = 3

-- [3] محرك البحث عن السيرفرات "المنسية" (نهاية القائمة)
local function FindGhostServer()
    MainBtn.Text = "قفل.."
    local HS = game:GetService("HttpService")
    local TS = game:GetService("TeleportService")
    local PID = game.PlaceId
    
    local function getServers(cursor)
        -- ترتيب تصاعدي (Asc) لجلب السيرفرات الأقل في البداية
        local url = "https://games.roblox.com/v1/games/"..PID.."/servers/Public?sortOrder=Asc&limit=100"
        if cursor then url = url .. "&cursor=" .. cursor end
        local success, result = pcall(function() return game:HttpGet(url) end)
        if success then return HS:JSONDecode(result) end
    end

    local cursor = nil
    -- بنفحص آخر 30 صفحة (هذي هي السيرفرات الميتة اللي روبلوكس ما ترسل لها ناس)
    for i = 1, 30 do
        local data = getServers(cursor)
        if data and data.data then
            -- نبدأ من آخر سيرفر في القائمة (أكثر واحد منسي)
            for j = #data.data, 1, -1 do
                local s = data.data[j]
                -- الشرط: شخص واحد فقط وغير سيرفرنا
                if s.playing == 1 and s.id ~= game.JobId then
                    MainBtn.Text = "تم ✅"
                    TS:TeleportToPlaceInstance(PID, s.id, game.Players.LocalPlayer)
                    return
                end
            end
            cursor = data.nextPageCursor
        end
        if not cursor then break end
        task.wait(0.05)
    end
    -- إذا ما لقى، تحديث سريع للسيرفر
    TS:Teleport(PID, game.Players.LocalPlayer)
end

-- [4] رادار الحماية (لو دخل شخص ثالث يطيرك فوراً لسيرفر ميت ثاني)
task.spawn(function()
    while task.wait(1) do
        -- إذا صار العدد 3 (أنت + الشخص اللي كان فيه + المتطفل الجديد)
        if #game.Players:GetPlayers() > 2 then
            game.StarterGui:SetCore("SendNotification", {
                Title = "تم كشف متطفل! ⚠️",
                Text = "جاري الهروب لسيرفر منسي آخر...",
                Duration = 3
            })
            FindGhostServer()
            break
        end
    end
end)

MainBtn.MouseButton1Click:Connect(FindGhostServer)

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
