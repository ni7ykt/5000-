-- 🎮 Blox Fruits 5公里多功能攻擊腳本
-- GitHub: https://github.com/ni7ykt/5000-
-- 版本: v2.0 | 更新: 2024

print("=====================================")
print("🎮 Blox Fruits 多功能攻擊系統 v2.0")
print("📁 來源: GitHub/ni7ykt/5000-")
print("=====================================")

-- ========== 核心服務 ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- ========== 系統配置 ==========
local CONFIG = {
    -- 攻擊設定
    ATTACK_RANGE = 5000,      -- 5公里攻擊範圍
    ATTACK_DAMAGE = 5000,     -- 基礎傷害
    ENABLE_AOE = true,        -- 範圍傷害
    AOE_RADIUS = 50,          -- 範圍傷害半徑
    
    -- 玩家設定
    PLAYER_SPEED = 100,       -- 移動速度
    PLAYER_JUMP = 150,        -- 跳躍高度
    GOD_MODE = false,         -- 無敵模式
    
    -- 系統設定
    SHOW_RANGE = true,        -- 顯示攻擊範圍
    SHOW_UI = true,           -- 顯示控制面板
    AUTO_UPDATE = true,       -- 自動檢查更新
    SAFE_MODE = true          -- 安全模式（避免崩潰）
}

-- ========== 系統變數 ==========
local systemEnabled = true
local attackCount = 0
local lastAttackTime = 0
local targetMarkers = {}
local autoAttackEnabled = false

-- ========== 視覺化系統 ==========
local visualParts = {}

local function createVisuals()
    if not CONFIG.SHOW_RANGE then return end
    
    -- 5公里主攻擊範圍
    local mainRange = Instance.new("Part")
    mainRange.Name = "5kmMainRange"
    mainRange.Size = Vector3.new(10000, 5, 10000)
    mainRange.Transparency = 0.7
    mainRange.Color = Color3.fromRGB(255, 50, 50)
    mainRange.Material = Enum.Material.Neon
    mainRange.Anchored = true
    mainRange.CanCollide = false
    mainRange.Shape = Enum.PartType.Cylinder
    mainRange.Parent = workspace
    
    -- 距離標記環
    for i = 1, 5 do
        local ring = Instance.new("Part")
        ring.Name = "RangeRing_" .. (i * 1000) .. "m"
        ring.Size = Vector3.new(i * 2000, 1, i * 2000)
        ring.Transparency = 0.85
        ring.Color = Color3.fromRGB(255, 255, 0)
        ring.Material = Enum.Material.Neon
        ring.Anchored = true
        ring.CanCollide = false
        ring.Shape = Enum.PartType.Cylinder
        ring.Parent = workspace
        
        -- 距離文字
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 150, 0, 40)
        billboard.AlwaysOnTop = true
        billboard.Adornee = ring
        
        local text = Instance.new("TextLabel")
        text.Text = tostring(i) .. "km"
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.TextColor3 = Color3.fromRGB(255, 255, 0)
        text.TextScaled = true
        text.Font = Enum.Font.GothamBold
        text.Parent = billboard
        
        billboard.Parent = ring
        table.insert(visualParts, ring)
    end
    
    table.insert(visualParts, mainRange)
    return mainRange
end

-- ========== 進階攻擊系統 ==========
local function performAdvancedAttack(targetPos, isAOE)
    local character = player.Character
    if not character then return false end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    
    local distance = (hrp.Position - targetPos).Magnitude
    
    -- 範圍檢查
    if distance > CONFIG.ATTACK_RANGE then
        print("🚫 攻擊失敗: 目標超出 " .. math.floor(distance) .. " 米")
        return false
    end
    
    attackCount = attackCount + 1
    lastAttackTime = tick()
    
    -- 主攻擊光束
    local attackBeam = Instance.new("Part")
    attackBeam.Name = "AdvancedAttackBeam"
    attackBeam.Size = Vector3.new(3, 3, distance)
    attackBeam.CFrame = CFrame.new(hrp.Position, targetPos) * 
                        CFrame.new(0, 0, -distance/2)
    attackBeam.Color = Color3.fromRGB(255, 0, 0)
    attackBeam.Material = Enum.Material.Neon
    attackBeam.Transparency = 0.4
    attackBeam.Anchored = true
    attackBeam.CanCollide = false
    attackBeam.Parent = workspace
    
    -- 主爆炸效果
    local mainExplosion = Instance.new("Part")
    mainExplosion.Name = "MainExplosion"
    mainExplosion.Size = Vector3.new(40, 40, 40)
    mainExplosion.Position = targetPos
    mainExplosion.Shape = Enum.PartType.Ball
    mainExplosion.Color = Color3.fromRGB(255, 255, 0)
    mainExplosion.Material = Enum.Material.Neon
    mainExplosion.Transparency = 0.2
    mainExplosion.Anchored = true
    mainExplosion.CanCollide = false
    mainExplosion.Parent = workspace
    
    -- 衝擊波效果
    local shockwave = Instance.new("Part")
    shockwave.Name = "Shockwave"
    shockwave.Size = Vector3.new(20, 1, 20)
    shockwave.Position = targetPos + Vector3.new(0, 2, 0)
    shockwave.Shape = Enum.PartType.Cylinder
    shockwave.Color = Color3.fromRGB(255, 150, 50)
    shockwave.Material = Enum.Material.Neon
    shockwave.Transparency = 0.6
    shockwave.Anchored = true
    shockwave.CanCollide = false
    shockwave.Parent = workspace
    
    -- 範圍傷害（如果啟用）
    if isAOE and CONFIG.ENABLE_AOE then
        local aoeRing = Instance.new("Part")
        aoeRing.Name = "AOERing"
        aoeRing.Size = Vector3.new(CONFIG.AOE_RADIUS * 2, 1, CONFIG.AOE_RADIUS * 2)
        aoeRing.Position = targetPos
        aoeRing.Color = Color3.fromRGB(255, 0, 255)
        aoeRing.Material = Enum.Material.Neon
        aoeRing.Transparency = 0.7
        aoeRing.Anchored = true
        aoeRing.CanCollide = false
        aoeRing.Shape = Enum.PartType.Cylinder
        aoeRing.Parent = workspace
        
        -- AOE 漸變動畫
        local aoeTween = TweenService:Create(aoeRing, TweenInfo.new(0.5), {
            Size = Vector3.new(200, 1, 200),
            Transparency = 1
        })
        aoeTween:Play()
        game:GetService("Debris"):AddItem(aoeRing, 1)
    end
    
    -- 動畫效果
    local shockTween = TweenService:Create(shockwave, TweenInfo.new(0.8), {
        Size = Vector3.new(200, 1, 200),
        Transparency = 1
    })
    shockTween:Play()
    
    -- 傷害數字顯示
    local damageDisplay = Instance.new("BillboardGui")
    damageDisplay.Size = UDim2.new(0, 150, 0, 60)
    damageDisplay.AlwaysOnTop = true
    damageDisplay.Adornee = mainExplosion
    
    local damageText = Instance.new("TextLabel")
    damageText.Text = "💥 " .. CONFIG.ATTACK_DAMAGE .. " 傷害!"
    damageText.Size = UDim2.new(1, 0, 1, 0)
    damageText.BackgroundTransparency = 1
    damageText.TextColor3 = Color3.fromRGB(255, 50, 50)
    damageText.TextScaled = true
    damageText.Font = Enum.Font.GothamBlack
    damageText.Parent = damageDisplay
    
    damageDisplay.Parent = mainExplosion
    
    -- 自動清理
    local debris = game:GetService("Debris")
    debris:AddItem(attackBeam, 1)
    debris:AddItem(mainExplosion, 1.5)
    debris:AddItem(shockwave, 2)
    debris:AddItem(damageDisplay, 1)
    
    -- 攻擊統計
    local attackInfo = string.format(
        "🎯 攻擊 #%d | 距離: %d米 | 傷害: %d | AOE: %s",
        attackCount, math.floor(distance), CONFIG.ATTACK_DAMAGE,
        isAOE and "是" or "否"
    )
    
    print(attackInfo)
    
    -- 遊戲內通知（可選）
    if game:GetService("TextChatService"):FindFirstChild("TextChannels") then
        local success = pcall(function()
            game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(
                "[攻擊系統] " .. attackInfo
            )
        end)
    end
    
    return true
end

-- ========== 玩家增強系統 ==========
local function enhancePlayer()
    local character = player.Character
    if not character then return end
    
    -- 移動速度
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = CONFIG.PLAYER_SPEED
        humanoid.JumpPower = CONFIG.PLAYER_JUMP
        
        -- 無敵模式
        if CONFIG.GOD_MODE then
            humanoid.MaxHealth = math.huge
            humanoid.Health = math.huge
        end
    end
    
    -- 武器強化
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                -- 增加傷害屬性
                local damage = tool:FindFirstChild("Damage") or Instance.new("NumberValue")
                damage.Name = "Damage"
                damage.Value = CONFIG.ATTACK_DAMAGE
                damage.Parent = tool
                
                -- 增加範圍屬性
                local range = tool:FindFirstChild("Range") or Instance.new("NumberValue")
                range.Name = "Range"
                range.Value = CONFIG.ATTACK_RANGE
                range.Parent = tool
            end
        end
    end
end

-- ========== 智能目標系統 ==========
local function findNearestTarget(maxDistance)
    local character = player.Character
    if not character then return nil end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    
    local nearestTarget = nil
    local nearestDistance = math.huge
    
    -- 搜尋玩家目標
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            local targetHrp = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
            if targetHrp then
                local distance = (hrp.Position - targetHrp.Position).Magnitude
                if distance <= maxDistance and distance < nearestDistance then
                    nearestDistance = distance
                    nearestTarget = {
                        Type = "玩家",
                        Target = otherPlayer,
                        Position = targetHrp.Position,
                        Distance = distance
                    }
                end
            end
        end
    end
    
    -- 搜尋NPC目標
    local npcFolders = {"Enemies", "NPCs", "Bosses", "Mobs"}
    for _, folderName in pairs(npcFolders) do
        local folder = workspace:FindFirstChild(folderName)
        if folder then
            for _, npc in pairs(folder:GetChildren()) do
                if npc:FindFirstChild("HumanoidRootPart") then
                    local distance = (hrp.Position - npc.HumanoidRootPart.Position).Magnitude
                    if distance <= maxDistance and distance < nearestDistance then
                        nearestDistance = distance
                        nearestTarget = {
                            Type = "NPC",
                            Name = npc.Name,
                            Position = npc.HumanoidRootPart.Position,
                            Distance = distance
                        }
                    end
                end
            end
        end
    end
    
    return nearestTarget
end

-- ========== 自動攻擊系統 ==========
local autoAttackConnection
local function toggleAutoAttack()
    autoAttackEnabled = not autoAttackEnabled
    
    if autoAttackEnabled then
        print("🤖 自動攻擊模式: 開啟")
        
        autoAttackConnection = RunService.Heartbeat:Connect(function()
            if not systemEnabled then return end
            
            local target = findNearestTarget(CONFIG.ATTACK_RANGE)
            if target then
                local success = performAdvancedAttack(target.Position, true)
                if success then
                    wait(0.5)  -- 攻擊間隔
                end
            end
        end)
    else
        if autoAttackConnection then
            autoAttackConnection:Disconnect()
            autoAttackConnection = nil
        end
        print("🤖 自動攻擊模式: 關閉")
    end
end

-- ========== 控制面板系統 ==========
local function createControlPanel()
    if not CONFIG.SHOW_UI then return end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AdvancedAttackPanel"
    screenGui.Parent = player:WaitForChild("PlayerGui")
    
    -- 主面板
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainPanel"
    mainFrame.Size = UDim2.new(0, 320, 0, 450)
    mainFrame.Position = UDim2.new(0, 20, 0.5, -225)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.Parent = screenGui
    
    -- 標題
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Text = "⚔ 5公里攻擊系統 v2.0"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
    title.TextColor3 = Color3.fromRGB(100, 200, 255)
    title.Font = Enum.Font.GothamBlack
    title.TextScaled = true
    title.Parent = mainFrame
    
    -- 狀態信息
    local statusPanel = Instance.new("Frame")
    statusPanel.Name = "StatusPanel"
    statusPanel.Size = UDim2.new(0.95, 0, 0, 120)
    statusPanel.Position = UDim2.new(0.025, 0, 0.12, 0)
    statusPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    statusPanel.BackgroundTransparency = 0.2
    statusPanel.Parent = mainFrame
    
    local statusTitle = Instance.new("TextLabel")
    statusTitle.Text = "📊 系統狀態"
    statusTitle.Size = UDim2.new(1, 0, 0, 30)
    statusTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    statusTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    statusTitle.Font = Enum.Font.GothamBold
    statusTitle.Parent = statusPanel
    
    local statusText = Instance.new("TextLabel")
    statusText.Name = "StatusText"
    statusText.Text = "加載中..."
    statusText.Size = UDim2.new(1, 0, 0, 90)
    statusText.Position = UDim2.new(0, 0, 0.25, 0)
    statusText.BackgroundTransparency = 1
    statusText.TextColor3 = Color3.fromRGB(200, 200, 200)
    statusText.TextXAlignment = Enum.TextXAlignment.Left
    statusText.TextYAlignment = Enum.TextYAlignment.Top
    statusText.Parent = statusPanel
    
    -- 控制按鈕
    local buttonConfigs = {
        {"🎯 手動攻擊", function()
            local targetPos = mouse.Hit.Position
            performAdvancedAttack(targetPos, true)
        end, Color3.fromRGB(255, 100, 100)},
        
        {"🤖 自動攻擊", toggleAutoAttack, Color3.fromRGB(100, 255, 100)},
        
        {"⚡ 強化玩家", enhancePlayer, Color3.fromRGB(100, 100, 255)},
        
        {"📏 顯示範圍", function()
            CONFIG.SHOW_RANGE = not CONFIG.SHOW_RANGE
            for _, part in pairs(visualParts) do
                part.Transparency = CONFIG.SHOW_RANGE and 0.7 or 1
            end
        end, Color3.fromRGB(255, 255, 100)},
        
        {"🔧 設定速度", function()
            CONFIG.PLAYER_SPEED = CONFIG.PLAYER_SPEED == 100 and 200 or 100
            enhancePlayer()
        end, Color3.fromRGB(255, 100, 255)},
        
        {"🔄 更新狀態", function()
            -- 手動更新狀態顯示
        end, Color3.fromRGB(100, 255, 255)},
        
        {"📢 攻擊報告", function()
            local report = string.format(
                "[攻擊報告] 總攻擊: %d次 | 範圍: %d米 | 速度: %d",
                attackCount, CONFIG.ATTACK_RANGE, CONFIG.PLAYER_SPEED
            )
            print(report)
        end, Color3.fromRGB(150, 150, 150)}
    }
    
    for i, btnData in ipairs(buttonConfigs) do
        local btn = Instance.new("TextButton")
        btn.Name = "Btn_" .. string.gsub(btnData[1], "[^%w]", "")
        btn.Text = btnData[1]
        btn.Size = UDim2.new(0.95, 0, 0, 40)
        btn.Position = UDim2.new(0.025, 0, 0.4 + (i-1)*0.11, 0)
        btn.BackgroundColor3 = btnData[3]
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextScaled = true
        btn.MouseButton1Click:Connect(btnData[2])
        
        -- 圓角效果
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = btn
        
        btn.Parent = mainFrame
    end
    
    -- 顯示/隱藏切換
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Text = "◀"
    toggleBtn.Size = UDim2.new(0, 40, 0, 40)
    toggleBtn.Position = UDim2.new(1, -45, 0.5, -20)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 120)
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.Parent = screenGui
    
    local isPanelVisible = true
    toggleBtn.MouseButton1Click:Connect(function()
        isPanelVisible = not isPanelVisible
        mainFrame.Visible = isPanelVisible
        toggleBtn.Text = isPanelVisible and "◀" or "▶"
    end)
    
    -- 狀態更新循環
    spawn(function()
        while screenGui.Parent do
            wait(1)
            
            local character = player.Character
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            local target = findNearestTarget(1000)  -- 1公里內
            
            local status = string.format(
                "✅ 系統運行中\n" ..
                "🎯 攻擊次數: %d\n" ..
                "📏 攻擊範圍: %d米\n" ..
                "⚡ 移動速度: %d\n" ..
                "🤖 自動攻擊: %s\n" ..
                "🎯 最近目標: %s",
                attackCount,
                CONFIG.ATTACK_RANGE,
                CONFIG.PLAYER_SPEED,
                autoAttackEnabled and "開啟" or "關閉",
                target and string.format("%s (%d米)", target.Type, math.floor(target.Distance)) or "無"
            )
            
            statusText.Text = status
        end
    end)
    
    return screenGui
end

-- ========== 輸入控制系統 ==========
local function setupInputControls()
    -- 鍵盤快捷鍵
    UserInputService.InputBegan:Connect(function(input)
        if not systemEnabled then return end
        
        -- 攻擊快捷鍵
        if input.KeyCode == Enum.KeyCode.F then
            local targetPos = mouse.Hit.Position
            performAdvancedAttack(targetPos, true)
            
        -- 自動攻擊切換
        elseif input.KeyCode == Enum.KeyCode.G then
            toggleAutoAttack()
            
        -- 強化玩家
        elseif input.KeyCode == Enum.KeyCode.H then
            enhancePlayer()
            print("💪 玩家屬性已強化")
            
        -- 顯示/隱藏範圍
        elseif input.KeyCode == Enum.KeyCode.J then
            CONFIG.SHOW_RANGE = not CONFIG.SHOW_RANGE
            for _, part in pairs(visualParts) do
                part.Transparency = CONFIG.SHOW_RANGE and 0.7 or 1
            end
            print("📏 範圍顯示:", CONFIG.SHOW_RANGE and "開啟" or "關閉")
        end
    end)
    
    -- 滑鼠點擊攻擊（主功能）
    UserInputService.InputBegan:Connect(function(input)
        if not systemEnabled then return end
        
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local targetPos = mouse.Hit.Position
            local shiftHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or 
                            UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
            
            performAdvancedAttack(targetPos, shiftHeld)  -- Shift + 點擊 = AOE攻擊
        end
    end)
end

-- ========== 系統初始化 ==========
local function initializeSystem()
    print("🔄 初始化攻擊系統...")
    
    -- 創建視覺效果
    local mainRange = createVisuals()
    
    -- 創建控制面板
    local controlPanel = createControlPanel()
    
    -- 設置輸入控制
    setupInputControls()
    
    -- 初始化玩家增強
    player.CharacterAdded:Connect(function(character)
        wait(1)
        enhancePlayer()
        
        -- 監聽角色死亡
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Died:Connect(function()
                print("💀 角色死亡，重置攻擊計數")
                attackCount = 0
            end)
        end
    end)
    
    -- 如果已有角色，立即增強
    if player.Character then
        enhancePlayer()
    end
    
    -- 系統主循環
    spawn(function()
        while systemEnabled do
            RunService.Heartbeat:Wait()
            
            -- 更新視覺位置
            local character = player.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local hrp = character.HumanoidRootPart
                
                -- 更新所有視覺部件
                for _, part in pairs(visualParts) do
                    part.CFrame = hrp.CFrame * CFrame.new(0, -15, 0)
                    
                    -- 脈衝效果
                    if part.Name == "5kmMainRange" then
                        local pulse = math.sin(tick() * 2) * 0.15
                        part.Transparency = 0.6 + pulse
                        
                        -- 顏色變化
                        local colorPulse = math.sin(tick() * 3) * 0.3 + 0.7
                        part.Color = Color3.fromRGB(
                            math.floor(255 * colorPulse),
                            50,
                            50
                        )
                    end
                end
            end
        end
    end)
    
    print("✅ 系統初始化完成!")
    return true
end

-- ========== 主執行 ==========
local success, errorMsg = pcall(function()
    wait(2)  -- 等待遊戲加載
    
    -- 顯示歡迎訊息
    print("🎮 歡迎使用 5公里攻擊系統!")
    print("🎯 功能說明:")
    print("  • F鍵: 攻擊滑鼠位置")
    print("  • G鍵: 開關自動攻擊")
    print("  • H鍵: 強化玩家屬性")
    print("  • J鍵: 顯示/隱藏範圍")
    print("  • Shift+點擊: AOE範圍攻擊")
    print("  • 控制面板: 完整功能控制")
    
    -- 初始化系統
    local initSuccess = initializeSystem()
    
    if initSuccess then
        print("🎉 系統啟動成功!")
        print("🔗 GitHub: https://github.com/ni7ykt/5000-")
        print("⭐ 請給個 Star 支持!")
    else
        print("❌ 系統啟動失敗")
    end
end)

if not success then
    print("⚠ 系統初始化錯誤:", errorMsg)
    print("🔧 請檢查錯誤訊息並報告問題")
end

-- ========== 全局函數（用於外部調用） ==========
return {
    -- 配置函數
    getConfig = function() return CONFIG end,
    setConfig = function(key, value)
        if CONFIG[key] ~= nil then
            CONFIG[key] = value
            return true
        end
        return false
    end,
    
    -- 攻擊函數
    performAttack = performAdvancedAttack,
    toggleAutoAttack = toggleAutoAttack,
    
    -- 系統函數
    enableSystem = function() systemEnabled = true end,
    disableSystem = function() systemEnabled = false end,
    getStats = function()
        return {
            attackCount = attackCount,
            lastAttackTime = lastAttackTime,
            autoAttackEnabled = autoAttackEnabled
        }
    end
}
