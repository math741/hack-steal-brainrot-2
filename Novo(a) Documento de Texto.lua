-- ====================================================================================================================
-- ⚡ SCANNER E OTIMIZADOR EXTREMO ⚡
-- VERSÃO ULTIMA: CÓDIGO MODULAR, MULTITHREADING AVANÇADO E DESEMPENHO MÁXIMO
-- ====================================================================================================================

-- MÓDULOS ESSENCIAIS E SERVIÇOS
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local UserSettings = UserSettings()
local GameSettings = UserSettings:GetService("GameSettings")
local RenderSettings = settings().Rendering
local LocalPlayer = Players.LocalPlayer

-- VARIÁVEIS DE CONTROLE
local objectsRemoved = 0
local effectsDisabled = 0
local scanReport = {}
local tabButtons = {}

-- MÓDULO DE CRIAÇÃO DE GUI
local GUI = {}
function GUI.create(className, parent, props)
    local instance = Instance.new(className, parent)
    for k, v in pairs(props) do instance[k] = v end
    return instance
end

function GUI.createTabButton(name, tabContent)
    local button = GUI.create("TextButton", tabFrame, {
        Size = UDim2.new(0, 100, 1, 0),
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Text = name,
        TextColor3 = Color3.new(0.7, 0.7, 0.7),
        Font = Enum.Font.SourceSansBold,
        TextSize = 16,
        BorderSizePixel = 0
    })
    tabButtons[name] = button
    button.MouseButton1Click:Connect(function()
        for _, btn in pairs(tabButtons) do
            btn.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
            btn.TextColor3 = Color3.new(0.7, 0.7, 0.7)
        end
        button.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
        button.TextColor3 = Color3.new(1, 1, 1)
        for _, child in ipairs(tabContent:GetChildren()) do
            child.Visible = (child.Name == name)
        end
    end)
end

function GUI.createTab(name, parent)
    return GUI.create("Frame", parent, {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false
    })
end

function GUI.createOutputSection(parent, title)
    local frame = GUI.create("Frame", parent, {
        Size = UDim2.new(1, -10, 1, -10),
        Position = UDim2.new(0, 5, 0, 5),
        BackgroundTransparency = 1
    })

    GUI.create("TextLabel", frame, {
        Size = UDim2.new(1, -60, 0, 20),
        Text = title,
        TextColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.SourceSansBold,
        TextSize = 14
    })

    local copyButton = GUI.create("TextButton", frame, {
        Size = UDim2.new(0, 50, 0, 20),
        Position = UDim2.new(1, -50, 0, 0),
        BackgroundColor3 = Color3.new(0.2, 0.6, 0.2),
        Text = "Copiar",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.SourceSansBold,
        TextSize = 12
    })

    local textBox = GUI.create("TextBox", frame, {
        Size = UDim2.new(1, 0, 1, -25),
        Position = UDim2.new(0, 0, 0, 25),
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Text = "Aguardando execução...",
        TextWrapped = true,
        MultiLine = true,
        Font = Enum.Font.SourceSans,
        TextSize = 12,
        TextColor3 = Color3.new(1, 1, 1)
    })

    copyButton.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(textBox.Text); copyButton.Text = "Copiado!"; task.wait(1.5); copyButton.Text = "Copiar" end)
    end)
    return textBox
end

-- CRIAÇÃO DA GUI PRINCIPAL
local screenGui = GUI.create("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"), { Name = "ExtremeScriptGUI" })
local mainFrame = GUI.create("Frame", screenGui, {
    Size = UDim2.new(0, 550, 0, 500),
    Position = UDim2.new(0.5, -275, 0.5, -250),
    BackgroundColor3 = Color3.new(0.15, 0.15, 0.15),
    Draggable = true,
    BorderSizePixel = 0
})
GUI.create("UICorner", mainFrame, { CornerRadius = UDim.new(0, 8) })
local titleLabel = GUI.create("TextLabel", mainFrame, {
    Size = UDim2.new(1, 0, 0, 35),
    BackgroundColor3 = Color3.new(0, 0.4, 0.8),
    Text = "⚡ SCANNER & OTIMIZADOR EXTREMO ⚡",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.SourceSansBold,
    TextSize = 18
})
local closeButton = GUI.create("TextButton", titleLabel, {
    Size = UDim2.new(0, 35, 0, 35),
    Position = UDim2.new(1, -35, 0, 0),
    BackgroundColor3 = Color3.new(0.8, 0.2, 0.2),
    Text = "X",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.SourceSansBold,
    TextSize = 20,
    BorderSizePixel = 0
})
local tabFrame = GUI.create("Frame", mainFrame, {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 0, 35),
    BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
})
GUI.create("UIListLayout", tabFrame, { FillDirection = Enum.FillDirection.Horizontal })
local tabContent = GUI.create("Frame", mainFrame, {
    Size = UDim2.new(1, 0, 1, -65),
    Position = UDim2.new(0, 0, 0, 65),
    BackgroundTransparency = 1
})

-- CRIAÇÃO DAS ABAS
local scannerTab = GUI.createTab("Scanner", tabContent)
local optimizerTab = GUI.createTab("Otimizador", tabContent)
GUI.createTabButton("Scanner", tabContent)
GUI.createTabButton("Otimizador", tabContent)

-- CONTEÚDO DAS ABAS
local scannerStatus = GUI.create("TextLabel", scannerTab, {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.new(0, 5, 0, 5),
    Text = "Clique em 'Executar' para iniciar a varredura.",
    TextColor3 = Color3.new(0.8, 0.8, 0.8),
    BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left
})
local scannerProgressFrame = GUI.create("Frame", scannerTab, {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.new(0, 5, 0, 30),
    BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
})
local scannerProgressBar = GUI.create("Frame", scannerProgressFrame, {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.new(0, 0.4, 0.8)
})
local scannerProgressText = GUI.create("TextLabel", scannerProgressFrame, {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = Color3.new(1, 1, 1)
})
local scannerButton = GUI.create("TextButton", scannerTab, {
    Size = UDim2.new(1, -10, 0, 30),
    Position = UDim2.new(0, 5, 0, 55),
    BackgroundColor3 = Color3.new(0, 0.4, 0.8),
    Text = "Executar Scanner Detalhado",
    TextColor3 = Color3.new(1, 1, 1)
})
local scannerOutput = GUI.createOutputSection(scannerTab, "Relatório do Scanner")
scannerOutput.Position, scannerOutput.Size = UDim2.new(0, 5, 0, 90), UDim2.new(1, -10, 1, -100)

local optimizerStatus = GUI.create("TextLabel", optimizerTab, {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.new(0, 5, 0, 5),
    Text = "Clique em 'Aplicar' para começar a otimização.",
    TextColor3 = Color3.new(0.8, 0.8, 0.8),
    BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left
})
local optimizerProgressFrame = GUI.create("Frame", optimizerTab, {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.new(0, 5, 0, 30),
    BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
})
local optimizerProgressBar = GUI.create("Frame", optimizerProgressFrame, {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.new(0.2, 0.6, 0.2)
})
local optimizerProgressText = GUI.create("TextLabel", optimizerProgressFrame, {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = Color3.new(1, 1, 1)
})
local optimizeButton = GUI.create("TextButton", optimizerTab, {
    Size = UDim2.new(1, -10, 0, 30),
    Position = UDim2.new(0, 5, 0, 55),
    BackgroundColor3 = Color3.new(0.8, 0.6, 0.2),
    Text = "Aplicar Otimização Extrema",
    TextColor3 = Color3.new(1, 1, 1)
})
local optimizerOutput = GUI.createOutputSection(optimizerTab, "Relatório da Otimização")
optimizerOutput.Position, optimizerOutput.Size = UDim2.new(0, 5, 0, 90), UDim2.new(1, -10, 1, -100)

-- MÓDULO SCANNER E OTIMIZAÇÃO
local Logic = {}
function Logic.scanAndOptimize()
    local allDescendants = game:GetDescendants()
    local totalDescendants = #allDescendants
    local scanned = 0

    local remotes = {}
    local scripts = {}
    local largeParts = {}
    local joints = {}
    local removedObjects = 0

    local objectsToRemove = {
        Decal = true, Texture = true, SurfaceGui = true, BillboardGui = true,
        ParticleEmitter = true, Fire = true, Smoke = true, Sparkles = true,
        PointLight = true, SpotLight = true
    }

    for i, obj in ipairs(allDescendants) do
        -- Lógica de Scanner
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            table.insert(remotes, ("🔗 %s [%s] em: %s"):format(obj.Name, obj.ClassName, obj:GetFullName()))
        elseif obj:IsA("Script") or obj:IsA("LocalScript") then
            table.insert(scripts, ("📜 %s [%s] em: %s"):format(obj.Name, obj.ClassName, obj:GetFullName()))
        elseif obj:IsA("BasePart") and (obj.Size.X * obj.Size.Y * obj.Size.Z > 1000) then
            table.insert(largeParts, ("📦 %s em: %s (Volume: %d)"):format(obj.Name, obj:GetFullName(), math.floor(obj.Size.X * obj.Size.Y * obj.Size.Z)))
        elseif obj:IsA("JointInstance") then
            table.insert(joints, ("⛓️ %s [%s] em: %s"):format(obj.Name, obj.ClassName, obj:GetFullName()))
        end
        scanned = i

        -- Lógica de Otimização (remoção de objetos)
        if objectsToRemove[obj.ClassName] then
            pcall(function() obj:Destroy() end)
            removedObjects += 1
        end

        if i % 200 == 0 then
            local percentage = math.floor(i / totalDescendants * 100)
            Logic.updateStatus("processando...", percentage)
            task.wait()
        end
    end
    
    return {
        remotes = remotes,
        scripts = scripts,
        largeParts = largeParts,
        joints = joints,
        removedObjects = removedObjects
    }
end

function Logic.updateStatus(message, percentage)
    scannerStatus.Text = message
    scannerProgressBar:TweenSize(UDim2.new(percentage/100, 0, 1, 0), "Out", "Linear", 0.1)
    scannerProgressText.Text = tostring(percentage) .. "%"
    optimizerStatus.Text = message
    optimizerProgressBar:TweenSize(UDim2.new(percentage/100, 0, 1, 0), "Out", "Linear", 0.1)
    optimizerProgressText.Text = tostring(percentage) .. "%"
end

function Logic.calculateFPS()
    local startTime = tick()
    RunService.Heartbeat:Wait()
    return math.floor(1 / (tick() - startTime))
end

function Logic.applyGraphicsOptimizations()
    pcall(function() GameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1 end)
    pcall(function() RenderSettings.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function() Lighting.GlobalShadows = false end)
    pcall(function() Lighting.FogEnd = 100 end)
    local effectsToRemove = {"Atmosphere", "Sky", "Clouds", "BloomEffect", "BlurEffect"}
    local removedCount = 0
    for _, effect in ipairs(Lighting:GetChildren()) do
        if table.find(effectsToRemove, effect.ClassName) then
            pcall(function() effect:Destroy() end)
            removedCount += 1
        end
    end
    effectsDisabled = removedCount
end

-- CONEXÕES DOS BOTÕES E LÓGICA DE EXECUÇÃO
closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

scannerButton.MouseButton1Click:Connect(function()
    task.spawn(function()
        scannerOutput.Text = "Iniciando varredura...\n\n"
        Logic.updateStatus("Varrendo objetos, aguarde...", 0)
        local scanResults = Logic.scanAndOptimize()

        local function formatReport(title, items)
            return ("--- %s (%d encontrados) ---\n%s\n"):format(title, #items, #items > 0 and table.concat(items, "\n") or "Nenhum item encontrado.")
        end

        scannerOutput.Text = formatReport("Remotes", scanResults.remotes) .. "\n"
        scannerOutput.Text ..= formatReport("Scripts", scanResults.scripts) .. "\n"
        scannerOutput.Text ..= formatReport("Partes de Alto Volume", scanResults.largeParts) .. "\n"
        scannerOutput.Text ..= formatReport("Conexões Físicas (Joints/Welds)", scanResults.joints) .. "\n"

        Logic.updateStatus("Escaneamento Concluído!", 100)
        scannerStatus.Text = "✅ Varredura concluída!"
    end)
end)

optimizeButton.MouseButton1Click:Connect(function()
    task.spawn(function()
        optimizerStatus.Text = "Preparando para otimizar..."
        local oldFPS = Logic.calculateFPS()

        Logic.updateStatus("Otimizando configurações de vídeo...", 0)
        Logic.applyGraphicsOptimizations()

        Logic.updateStatus("Removendo objetos desnecessários...", 50)
        local scanResults = Logic.scanAndOptimize()
        objectsRemoved = scanResults.removedObjects
        
        local newFPS = Logic.calculateFPS()
        
        local reportText = "✅ Otimização aplicada com sucesso!\n\n"
        reportText ..= ("➡️ FPS Inicial: %d\n"):format(oldFPS)
        reportText ..= ("➡️ FPS Final: %d\n"):format(newFPS)
        reportText ..= ("➡️ Ganho de FPS: +%d\n\n"):format(newFPS - oldFPS)
        reportText ..= ("➡️ Objetos removidos: %d\n"):format(objectsRemoved)
        reportText ..= ("➡️ Efeitos desabilitados: %d"):format(effectsDisabled)
        optimizerOutput.Text = reportText
        
        Logic.updateStatus("Otimização concluída!", 100)
        optimizerStatus.Text = "✅ Otimização concluída!"
    end)
end)

-- Ação inicial
tabButtons["Scanner"].MouseButton1Click:Fire()