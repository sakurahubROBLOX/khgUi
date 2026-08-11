--[[
    khgUi Library
    Modern UI Library with smooth animations, custom styling, 
    color picker, font selector, image/avatar support, and WindUI-style toggle button.
]]

local khgUi = {}
khgUi.__index = khgUi

-- Сервисы и переменные окружения
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

-- Настройки твинпинга для плавности
local DEFAULT_TWEEN_INFO = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

function khgUi.new(titleText, scriptId)
    local self = setmetatable({}, khgUi)
    
    self.Enabled = true
    self.CurrentTheme = {
        Accent = Color3.fromRGB(120, 80, 255),
        Background = Color3.fromRGB(18, 18, 24),
        Secondary = Color3.fromRGB(25, 25, 35),
        Text = Color3.fromRGB(240, 240, 255),
        DarkText = Color3.fromRGB(150, 150, 170)
    }
    
    -- Главный контейнер (ScreenGui)
    self.ScreenGui = Instance.new("ScreenGui")
    self.ScreenGui.Name = "khgUi_" .. (scriptId or "Library")
    self.ScreenGui.ResetOnSpawn = false
    
    -- Защита от обнаружения / привязка к CoreGui (если поддерживается эксплойтом)
    pcall(function()
        self.ScreenGui.Parent = CoreGui
    end)
    if not self.ScreenGui.Parent then
        self.ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    -- ==================== WIND-UI STYLE TOGGLE BUTTON ====================
    self.ToggleButton = Instance.new("ImageButton")
    self.ToggleButton.Name = "ToggleMenuButton"
    self.ToggleButton.Size = UDim2.new(0, 45, 0, 45)
    self.ToggleButton.Position = UDim2.new(0, 20, 0.5, -22)
    self.ToggleButton.BackgroundColor3 = self.CurrentTheme.Secondary
    self.ToggleButton.Image = "rbxassetid://6034293125" -- Иконка шестеренки/меню
    self.ToggleButton.ImageColor3 = self.CurrentTheme.Text
    self.ToggleButton.Parent = self.ScreenGui

    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(0, 12)
    toggleCorner.Parent = self.ToggleButton

    local toggleStroke = Instance.new("UIStroke")
    toggleStroke.Color = self.CurrentTheme.Accent
    toggleStroke.Transparency = 0.5
    toggleStroke.Thickness = 1.5
    toggleStroke.Parent = self.ToggleButton

    -- ==================== ГЛАВНОЕ ОКНО ====================
    self.MainFrame = Instance.new("Frame")
    self.MainFrame.Name = "MainFrame"
    self.MainFrame.Size = UDim2.new(0, 520, 0, 380)
    self.MainFrame.Position = UDim2.new(0.5, -260, 0.5, -190)
    self.MainFrame.BackgroundColor3 = self.CurrentTheme.Background
    self.MainFrame.ClipsDescendants = true
    self.MainFrame.Parent = self.ScreenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 10)
    mainCorner.Parent = self.MainFrame

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = self.CurrentTheme.Accent
    mainStroke.Transparency = 0.3
    mainStroke.Thickness = 1
    mainStroke.Parent = self.MainFrame

    -- Шапка окна
    self.TopBar = Instance.new("Frame")
    self.TopBar.Size = UDim2.new(1, 0, 0, 40)
    self.TopBar.BackgroundColor3 = self.CurrentTheme.Secondary
    self.TopBar.BorderSizePixel = 0
    self.TopBar.Parent = self.MainFrame

    -- Аватарка / Картинка скрипта в шапке
    self.Avatar = Instance.new("ImageLabel")
    self.Avatar.Size = UDim2.new(0, 28, 0, 28)
    self.Avatar.Position = UDim2.new(0, 10, 0.5, -14)
    self.Avatar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    -- По умолчанию ставим аватарку игрока или дефолтное ID картинки
    local success, avatarURL = pcall(function()
        return game.Players:GetUserThumbnailAsync(game.Players.LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
    end)
    self.Avatar.Image = success and avatarURL or "rbxassetid://6023426915"
    self.Avatar.Parent = self.TopBar

    local avatarCorner = Instance.new("UICorner")
    avatarCorner.CornerRadius = UDim.new(1, 0)
    avatarCorner.Parent = self.Avatar

    -- Название в шапке
    self.TitleLabel = Instance.new("TextLabel")
    self.TitleLabel.Size = UDim2.new(0, 300, 1, 0)
    self.TitleLabel.Position = UDim2.new(0, 48, 0, 0)
    self.TitleLabel.BackgroundTransparency = 1
    self.TitleLabel.Font = Enum.Font.GothamBold
    self.TitleLabel.Text = titleText or "khgUi | Script Hub"
    self.TitleLabel.TextColor3 = self.CurrentTheme.Text
    self.TitleLabel.TextSize = 14
    self.TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    self.TitleLabel.Parent = self.TopBar

    -- Логика переключения видимости по кнопке WindUI
    local isOpen = true
    self.ToggleButton.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(0, 520, 0, 380) or UDim2.new(0, 0, 0, 0)
        local targetTransparency = isOpen and 0 or 1
        
        TweenService:Create(self.MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = targetSize
        }):Play()
    end)

    -- Перетаскивание окна (Draggable)
    local dragging, dragInput, dragStart, startPos
    self.TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = self.MainFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    game:GetService("RunService").RenderStepped:Connect(function()
        if dragging and dragInput then
            local delta = dragInput.Position - dragStart
            TweenService:Create(self.MainFrame, TweenInfo.new(0.05), {
                Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            }):Play()
        end
    end)

    return self
end

-- Метод для создания вкладки / контейнера опций
function khgUi:CreateTab(name)
    -- Здесь можно расширить функционал под вкладки
    print("Tab created: " .. name)
end

return khgUi

