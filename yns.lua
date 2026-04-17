local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- ==================== WINDOW ====================
local Window = Rayfield:CreateWindow({
   Name = "yns Hub",
   LoadingTitle = "yns",
   LoadingSubtitle = "full version",
   Theme = "Amberglow",
   ToggleUIKeybind = "K",
   ConfigurationSaving = {
      Enabled = true,
      FileName = "yns Hub"
   }
})

local Tab = Window:CreateTab("Main", 4483362458)

-- ==================== TELEPORT MENU ====================
local selectedPlayer = nil
local loopTP = false
local loopConnection = nil

local function getAllPlayerNames()
   local names = {}
   for _, p in pairs(Players:GetPlayers()) do
      if p ~= player then
         table.insert(names, p.Name)
      end
   end
   table.sort(names)
   return names
end

Tab:CreateSection("🚀 Teleport Menu")

local dropdown = Tab:CreateDropdown({
   Name = "Select Player",
   Options = getAllPlayerNames(),
   CurrentOption = {""},
   MultipleOptions = false,
   Callback = function(current)
      if current and current[1] then
         selectedPlayer = Players:FindFirstChild(current[1])
      else
         selectedPlayer = nil
      end
   end,
})

Tab:CreateButton({
   Name = "🔄 Refresh List",
   Callback = function()
      dropdown:Refresh(getAllPlayerNames())
   end,
})

Tab:CreateButton({
   Name = "🚀 Teleport to Selected",
   Callback = function()
      if not selectedPlayer then
         Rayfield:Notify("Erreur", "Aucun joueur sélectionné", 3)
         return
      end
      if not selectedPlayer.Character or not selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
         Rayfield:Notify("Erreur", selectedPlayer.Name .. " n'est pas chargé", 3)
         return
      end

      local myHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
      if myHRP then
         myHRP.CFrame = selectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
         Rayfield:Notify("Téléporté", "→ " .. selectedPlayer.Name, 2)
      end
   end,
})

Tab:CreateButton({
   Name = "🎲 Teleport Random",
   Callback = function()
      local names = getAllPlayerNames()
      if #names == 0 then return end
      local randomName = names[math.random(#names)]
      local target = Players:FindFirstChild(randomName)
      if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
         local myHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
         if myHRP then
            myHRP.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
            Rayfield:Notify("TP Random", "→ " .. target.Name, 2)
         end
      end
   end,
})

Tab:CreateToggle({
   Name = "🔁 Loop Teleport",
   CurrentValue = false,
   Callback = function(Value)
      loopTP = Value
      if loopTP then
         if loopConnection then loopConnection:Disconnect() end
         loopConnection = RunService.Heartbeat:Connect(function()
            if not loopTP or not selectedPlayer then return end
            if selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
               local myHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
               if myHRP then
                  myHRP.CFrame = selectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
               end
            end
         end)
      else
         if loopConnection then
            loopConnection:Disconnect()
            loopConnection = nil
         end
      end
   end,
})

-- ==================== WALKSPEED ====================
Tab:CreateSlider({
   Name = "WalkSpeed",
   Range = {0, 200},
   Increment = 5,
   CurrentValue = 16,
   Callback = function(Value)
      local char = player.Character
      if char and char:FindFirstChild("Humanoid") then
         char.Humanoid.WalkSpeed = Value
      end
   end,
})

-- ==================== JUMP ====================
Tab:CreateSlider({
   Name = "Jump Power",
   Range = {0, 150},
   Increment = 5,
   CurrentValue = 50,
   Callback = function(Value)
      local char = player.Character
      if char and char:FindFirstChild("Humanoid") then
         local hum = char.Humanoid
         if hum.UseJumpPower then
            hum.JumpPower = Value
         else
            hum.JumpHeight = Value / 2
         end
      end
   end,
})

-- ==================== INFINITE JUMP ====================
local infJump = false
Tab:CreateToggle({
   Name = "Infinite Jump",
   CurrentValue = false,
   Callback = function(Value)
      infJump = Value
   end,
})

UIS.JumpRequest:Connect(function()
   if infJump and player.Character and player.Character:FindFirstChild("Humanoid") then
      player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
   end
end)

-- ==================== NOCLIP ====================
local noclip = false
Tab:CreateToggle({
   Name = "Noclip",
   CurrentValue = false,
   Callback = function(Value)
      noclip = Value
   end,
})

RunService.Stepped:Connect(function()
   if noclip and player.Character then
      for _, v in pairs(player.Character:GetDescendants()) do
         if v:IsA("BasePart") then
            v.CanCollide = false
         end
      end
   end
end)

-- ==================== FLY ====================
local flying = false
local flySpeed = 50

Tab:CreateToggle({
   Name = "Fly (ZQSD)",
   CurrentValue = false,
   Callback = function(Value)
      flying = Value
      if not player.Character then return end
      local hrp = player.Character:WaitForChild("HumanoidRootPart")

      if flying then
         local bv = Instance.new("BodyVelocity")
         bv.Name = "FlyBV"
         bv.MaxForce = Vector3.new(1e5,1e5,1e5)
         bv.Parent = hrp

         local bg = Instance.new("BodyGyro")
         bg.Name = "FlyBG"
         bg.MaxTorque = Vector3.new(1e5,1e5,1e5)
         bg.Parent = hrp

         RunService:BindToRenderStep("Fly", Enum.RenderPriority.Character.Value, function()
            if not flying then return end
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero

            if UIS:IsKeyDown(Enum.KeyCode.Z) then dir += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.Q) then dir -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end

            if dir.Magnitude > 0 then
               bv.Velocity = dir.Unit * flySpeed
            else
               bv.Velocity = Vector3.zero
            end
            bg.CFrame = cam.CFrame
         end)
      else
         RunService:UnbindFromRenderStep("Fly")
         if hrp then
            for _, v in pairs(hrp:GetChildren()) do
               if v.Name == "FlyBV" or v.Name == "FlyBG" then v:Destroy() end
            end
         end
      end
   end,
})

Tab:CreateSlider({
   Name = "Fly Speed",
   Range = {10, 200},
   Increment = 5,
   CurrentValue = 50,
   Callback = function(Value)
      flySpeed = Value
   end,
})

-- ==================== GODMODE ====================
local godmodeEnabled = false

local function applyGodmode(char)
   if not char then return end
   local hum = char:WaitForChild("Humanoid", 3)
   if not hum then return end
   hum.MaxHealth = math.huge
   hum.Health = math.huge

   hum:GetPropertyChangedSignal("Health"):Connect(function()
      if godmodeEnabled and hum.Health < hum.MaxHealth then
         hum.Health = hum.MaxHealth
      end
   end)
end

Tab:CreateToggle({
   Name = "Godmode",
   CurrentValue = false,
   Callback = function(Value)
      godmodeEnabled = Value
      if Value and player.Character then
         applyGodmode(player.Character)
      end
      player.CharacterAdded:Connect(function(char)
         task.wait(0.3)
         if godmodeEnabled then applyGodmode(char) end
      end)
   end,
})

-- ==================== AIMLOCK (Mouse Control) ====================
local aimlockEnabled = false

local function getClosestToCrosshair()
   local camera = workspace.CurrentCamera
   local screenCenter = camera.ViewportSize / 2
   local closest, shortest = nil, math.huge

   for _, p in pairs(Players:GetPlayers()) do
      if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
         local screenPos, onScreen = camera:WorldToViewportPoint(p.Character.Head.Position)
         if onScreen then
            local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
            if dist < shortest then
               shortest = dist
               closest = p
            end
         end
      end
   end
   return closest
end

Tab:CreateToggle({
   Name = "Aimlock (Bouge ta souris)",
   CurrentValue = false,
   Callback = function(Value)
      aimlockEnabled = Value
   end,
})

RunService.RenderStepped:Connect(function()
   if not aimlockEnabled then return end
   local target = getClosestToCrosshair()
   if not target or not target.Character or not target.Character:FindFirstChild("Head") then return end

   local camera = workspace.CurrentCamera
   local direction = (target.Character.Head.Position - camera.CFrame.Position).Unit
   camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
end)

-- ==================== ESP SIMPLE ====================
local espEnabled = false
local espObjects = {}

local function createESP(target)
   if target == player or not target.Character then return end
   local highlight = Instance.new("Highlight")
   highlight.FillTransparency = 0.5
   highlight.OutlineTransparency = 0
   highlight.Parent = target.Character
   espObjects[target] = highlight
end

local function removeESP(target)
   if espObjects[target] then
      espObjects[target]:Destroy()
      espObjects[target] = nil
   end
end

Tab:CreateToggle({
   Name = "ESP / Wallhack",
   CurrentValue = false,
   Callback = function(Value)
      espEnabled = Value
      if espEnabled then
         for _, p in pairs(Players:GetPlayers()) do createESP(p) end
      else
         for _, p in pairs(Players:GetPlayers()) do removeESP(p) end
      end
   end,
})

Players.PlayerAdded:Connect(function(p)
   p.CharacterAdded:Connect(function() if espEnabled then task.wait(1) createESP(p) end end)
end)
Players.PlayerRemoving:Connect(removeESP)

-- ==================== ESP PRO ====================
local espProEnabled = false
local espData = {}

local function createESPPro(target)
   if target == player then return end
   local function setup(char)
      local head = char:WaitForChild("Head", 5)
      local humanoid = char:WaitForChild("Humanoid", 5)
      if not head or not humanoid then return end

      local highlight = Instance.new("Highlight")
      highlight.FillTransparency = 0.5
      highlight.OutlineTransparency = 0
      highlight.Parent = char

      local billboard = Instance.new("BillboardGui")
      billboard.Size = UDim2.new(0, 200, 0, 80)
      billboard.AlwaysOnTop = true
      billboard.StudsOffset = Vector3.new(0, 3, 0)
      billboard.Parent = head

      local text = Instance.new("TextLabel")
      text.Size = UDim2.new(1, 0, 1, 0)
      text.BackgroundTransparency = 1
      text.TextScaled = true
      text.TextStrokeTransparency = 0
      text.Font = Enum.Font.SourceSansBold
      text.TextColor3 = Color3.fromRGB(255, 255, 255)
      text.Parent = billboard

      espData[target] = {highlight = highlight, text = text, humanoid = humanoid, head = head}
   end

   if target.Character then setup(target.Character) end
   target.CharacterAdded:Connect(setup)
end

local function removeESPPro(target)
   if espData[target] then
      if espData[target].highlight then espData[target].highlight:Destroy() end
      if espData[target].text and espData[target].text.Parent then
         espData[target].text.Parent:Destroy()
      end
      espData[target] = nil
   end
end

Tab:CreateToggle({
   Name = "ESP PRO",
   CurrentValue = false,
   Callback = function(Value)
      espProEnabled = Value
      if espProEnabled then
         for _, p in pairs(Players:GetPlayers()) do createESPPro(p) end
      else
         for _, p in pairs(Players:GetPlayers()) do removeESPPro(p) end
      end
   end,
})

RunService.RenderStepped:Connect(function()
   if not espProEnabled then return end
   for target, data in pairs(espData) do
      if target.Character and data.humanoid and data.head then
         local myChar = player.Character
         if myChar and myChar:FindFirstChild("HumanoidRootPart") then
            local distance = (myChar.HumanoidRootPart.Position - data.head.Position).Magnitude
            local hp = math.floor(data.humanoid.Health)
            data.text.Text = target.Name .. "\n❤️ " .. hp .. "\n📏 " .. math.floor(distance) .. " studs"
         end
      end
   end
end)

Players.PlayerAdded:Connect(function(p) if espProEnabled then createESPPro(p) end end)
Players.PlayerRemoving:Connect(removeESPPro)
