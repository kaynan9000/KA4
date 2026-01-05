-- [[ KA HUB | PREMIUM EDITION - AUTO CLICKER COM MIRA FLUTUANTE ]]
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Aimbot = false,
    FOV = 150,
    ESP = false,
    Clicking = false,
    ClickDelay = 0.01,
    CrosshairVisible = true, -- Nova opção para a mira
    CrosshairSize = 24,      -- Tamanho da mira
    CrosshairColor = Color3.fromRGB(255, 50, 50) -- Cor da mira
}

local ClickCount = 0
local LastUpdate = tick()
local ClickingThread

-- [[ MIRA FLUTUANTE ]]
local CrosshairV = Drawing.new("Quad")
CrosshairV.Color = Config.CrosshairColor
CrosshairV.Filled = true
CrosshairV.Visible = Config.CrosshairVisible
CrosshairV.Transparency = 0
CrosshairV.ZIndex = 999

local CrosshairH = Drawing.new("Quad")
CrosshairH.Color = Config.CrosshairColor
CrosshairH.Filled = true
CrosshairH.Visible = Config.CrosshairVisible
CrosshairH.Transparency = 0
CrosshairH.ZIndex = 999

local CrosshairCenter = Drawing.new("Circle")
CrosshairCenter.Color = Config.CrosshairColor
CrosshairCenter.Filled = true
CrosshairCenter.Visible = Config.CrosshairVisible
CrosshairCenter.Transparency = 0
CrosshairCenter.ZIndex = 999
CrosshairCenter.Radius = 2


-- [[ JANELA PRINCIPAL RAYFIELD ]]
local Window = Rayfield:CreateWindow({
   Name = "KA Hub | Premium Edition",
   LoadingTitle = "Carregando...",
   LoadingSubtitle = "AutoClicker + Combat",
   ConfigurationSaving = { Enabled = false }
})

local CombatTab = Window:CreateTab("Combate", 4483362458)

-- AUTO CLICKER TAB (COM MIRA)
local ClickTab = Window:CreateTab("Auto Clicker", 4483362458)

local CPSLabel = ClickTab:CreateLabel("CPS: 0")

ClickTab:CreateToggle({
   Name = "Ativar Auto Clicker",
   CurrentValue = false,
   Callback = function(Value)
      Config.Clicking = Value
      if ClickingThread then ClickingThread:cancel() end -- Cancela thread anterior se houver
      
      if Value then
          ClickingThread = task.spawn(function()
              while Config.Clicking do
                  local crosshairPos = UserInputService:GetMouseLocation()
                  
                  -- Garante que o clique seja no centro da mira (ou mouse se a mira estiver invisível)
                  local clickX = crosshairPos.X 
                  local clickY = crosshairPos.Y 
                  
                  VIM:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
                  VIM:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
                  
                  ClickCount = ClickCount + 1
                  
                  if Config.ClickDelay > 0 then
                      task.wait(Config.ClickDelay)
                  else
                      RunService.Heartbeat:Wait()
                  end
              end
          end)
      end
   end,
})

ClickTab:CreateSlider({
   Name = "Delay entre Cliques (seg)",
   Range = {0, 0.5},
   Increment = 0.01,
   Suffix = "s",
   CurrentValue = 0.01,
   Callback = function(Value)
      Config.ClickDelay = Value
   end,
})

ClickTab:CreateToggle({
    Name = "Mostrar Mira Flutuante",
    CurrentValue = true,
    Callback = function(Value)
        Config.CrosshairVisible = Value
        CrosshairV.Visible = Value
        CrosshairH.Visible = Value
        CrosshairCenter.Visible = Value
    end,
})

ClickTab:CreateSlider({
    Name = "Tamanho da Mira",
    Range = {10, 100},
    Increment = 2,
    Suffix = "px",
    CurrentValue = 24,
    Callback = function(Value)
        Config.CrosshairSize = Value
    end,
})

ClickTab:CreateColorPicker({
    Name = "Cor da Mira",
    CurrentValue = Config.CrosshairColor,
    Callback = function(Value)
        Config.CrosshairColor = Value
        CrosshairV.Color = Value
        CrosshairH.Color = Value
        CrosshairCenter.Color = Value
    end,
})

-- LOGICA DE COMBATE (AIMBOT)
CombatTab:CreateToggle({
   Name = "Ativar Aimbot",
   CurrentValue = false,
   Callback = function(Value) Config.Aimbot = Value end,
})

-- LOOP DE ATUALIZAÇÃO (RODA SEMPRE)
RunService.RenderStepped:Connect(function()
    -- Atualiza posição da mira
    local mousePos = UserInputService:GetMouseLocation()
    local size = Config.CrosshairSize
    local halfSize = size / 2
    local thickness = 2 -- Espessura das linhas da mira

    -- Linha Vertical
    CrosshairV.PointA = Vector2.new(mousePos.X - thickness / 2, mousePos.Y - halfSize)
    CrosshairV.PointB = Vector2.new(mousePos.X + thickness / 2, mousePos.Y - halfSize)
    CrosshairV.PointC = Vector2.new(mousePos.X + thickness / 2, mousePos.Y + halfSize)
    CrosshairV.PointD = Vector2.new(mousePos.X - thickness / 2, mousePos.Y + halfSize)

    -- Linha Horizontal
    CrosshairH.PointA = Vector2.new(mousePos.X - halfSize, mousePos.Y - thickness / 2)
    CrosshairH.PointB = Vector2.new(mousePos.X + halfSize, mousePos.Y - thickness / 2)
    CrosshairH.PointC = Vector2.new(mousePos.X + halfSize, mousePos.Y + thickness / 2)
    CrosshairH.PointD = Vector2.new(mousePos.X - halfSize, mousePos.Y + thickness / 2)
    
    -- Ponto central
    CrosshairCenter.Position = mousePos

    -- Cálculo de CPS (Atualiza a cada segundo)
    if tick() - LastUpdate >= 1 then
        CPSLabel:Set("CPS Atual: " .. ClickCount)
        ClickCount = 0
        LastUpdate = tick()
    end

    -- Aimbot Logic (não alterado)
    if Config.Aimbot then
        local target = nil
        local dist = Config.FOV
        -- Mouse location já é a mira, se Aimbot estiver on, ele vai mirar no target
        -- então o clicker vai clicar onde o aimbot está olhando.
        local currentMousePos = UserInputService:GetMouseLocation()

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local magnitude = (Vector2.new(pos.X, pos.Y) - currentMousePos).Magnitude
                    if magnitude < dist then
                        dist = magnitude
                        target = p
                    end
                end
            end
        end

        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)

Rayfield:Notify({Title = "KA HUB", Content = "Mira Flutuante Ativada!", Duration = 3})
