-- [[ SAB SENTINEL AI - BY CACAO DEV ]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()

-- 1. INTRO BLANCA (Estilo Joaquín)
local introGui = Instance.new("ScreenGui", player.PlayerGui)
local introText = Instance.new("TextLabel", introGui)
introText.Size = UDim2.new(1, 0, 1, 0)
introText.BackgroundTransparency = 1
introText.Text = "SAB AI SENTINEL BY CACAO DEV"
introText.TextColor3 = Color3.new(1, 1, 1)
introText.Font = Enum.Font.Code
introText.TextSize = 30
introText.TextTransparency = 1
TweenService:Create(introText, TweenInfo.new(1), {TextTransparency = 0}):Play()
task.wait(2)
TweenService:Create(introText, TweenInfo.new(1), {TextTransparency = 1}):Play()
task.wait(0.5)
introGui:Destroy()

-- 2. GUI MATRIX SLIM
local sg = Instance.new("ScreenGui", player.PlayerGui)
local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 280, 0, 180)
main.Position = UDim2.new(0.5, -140, 0.5, -90)
main.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 4)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(0, 255, 70)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 25)
title.Text = " SAB SENTINEL v3"
title.TextColor3 = Color3.fromRGB(0, 255, 70)
title.Font = Enum.Font.Code
title.BackgroundTransparency = 1
title.TextXAlignment = "Left"

-- 3. LOGICA DE IA REAL (API Proxy)
local isAiActive = false
local lastTalked = {} -- Para no spamear al mismo wey

local function getAiResponse(message, userName)
    -- Usamos un endpoint de IA pública gratuita para scripts
    local url = "https://api.brainshop.ai/get?bid=153855&key=8jshS739v8V7V&uid="..userName.."&msg="..HttpService:UrlEncode(message)
    local success, response = pcall(function()
        return HttpService:GetAsync(url)
    end)
    
    if success then
        local data = HttpService:JSONDecode(response)
        return data.cnt
    else
        return "Joaquín no me configuró bien el internet, pendejo."
    end
end

local function chat(msg)
    local chatEvents = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    if chatEvents then
        chatEvents.SayMessageRequest:FireServer(msg, "All")
    else
        game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(msg)
    end
end

-- 4. DETECTOR DE CERCANÍA (El "Wey que se acerca")
task.spawn(function()
    while task.wait(1) do
        if isAiActive and char:FindFirstChild("HumanoidRootPart") then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (char.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    
                    -- Si está a menos de 10 studs y no hemos hablado con él hace 30 segundos
                    if dist < 12 and (not lastTalked[p.Name] or tick() - lastTalked[p.Name] > 30) then
                        lastTalked[p.Name] = tick()
                        
                        -- El bot lo saluda e interactúa
                        local aiMsg = getAiResponse("Hola, quién eres?", p.Name)
                        chat("@" .. p.Name .. " " .. aiMsg)
                    end
                end
            end
        end
    end
end)

-- BOTON RUN IA
local runBtn = Instance.new("TextButton", main)
runBtn.Size = UDim2.new(0.9, 0, 0, 40)
runBtn.Position = UDim2.new(0.05, 0, 0.3, 0)
runBtn.Text = "RUN SENTINEL IA"
runBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
runBtn.TextColor3 = Color3.fromRGB(0, 255, 70)
runBtn.Font = Enum.Font.Code
Instance.new("UICorner", runBtn)

runBtn.MouseButton1Click:Connect(function()
    isAiActive = not isAiActive
    runBtn.Text = isAiActive and "SENTINEL ACTIVE ✅" or "RUN SENTINEL IA"
    -- Notificación en la esquina como querías
    local n = Instance.new("TextLabel", sg)
    n.Size = UDim2.new(0, 150, 0, 30)
    n.Position = UDim2.new(1, -160, 0, 10)
    n.Text = isAiActive and "SENTINEL ON" or "SENTINEL OFF"
    n.BackgroundColor3 = Color3.new(0,0,0)
    n.TextColor3 = Color3.fromRGB(0, 255, 70)
    task.delay(2, function() n:Destroy() end)
end)

-- SISTEMA DE MOVIMIENTO (DRAG)
local dragging, dragStart, startPos
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true dragStart = input.Position startPos = main.Position
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
