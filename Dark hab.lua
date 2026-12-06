--[[
============================================================
CYBERCORE UI // ФУНДАМЕНТ (ШАГ 1: ГЛАВНОЕ ОКНО)
Куда вставлять: LocalScript внутри StarterPlayerScripts
или StarterGui.
============================================================
]]
​-- ============================================================
-- 1. API (СЕРВИСЫ ROBLOX)
-- Подключаем базовые модули, которые понадобятся для работы UI
-- ============================================================
local Players = game:GetService("Players")                     -- Доступ к игроку и его экрану (PlayerGui)
local UserInputService = game:GetService("UserInputService")   -- Отслеживание мыши и касаний (для ПК и телефонов)
local TweenService = game:GetService("TweenService")           -- Плавные анимации (пригодится для кнопок и эффектов)
local RunService = game:GetService("RunService")               -- Циклы обновления (если позже добавим глитч-эффекты)
​-- ============================================================
-- 2. ЛОКАЛЬНЫЕ ПЕРЕМЕННЫЕ И НАСТРОЙКИ
-- Все цвета и размеры вынесены сюда, чтобы их было легко менять
-- ============================================================
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
​-- Палитра в стиле мрачного Cybercore / CRT (по референсу)
local THEME = {
Background    = Color3.fromRGB(11, 13, 20),     -- Глубокий темно-синий / почти черный
TopBar        = Color3.fromRGB(17, 21, 33),     -- Чуть более светлая шапка окна
Border        = Color3.fromRGB(76, 110, 245),   -- Холодное синее свечение рамки
Accent        = Color3.fromRGB(151, 117, 250),  -- Приглушенный фиолетовый акцент (как помехи на ТВ)
TextMain      = Color3.fromRGB(220, 228, 255),  -- Холодный белый текст
TextDim       = Color3.fromRGB(115, 130, 165),  -- Тусклый технический текст
FontMain      = Enum.Font.Code,                 -- Моноширинный шрифт (вайб терминала/CRT)
}
​-- Настройки главного окна
local WINDOW_CONFIG = {
GuiName       = "CybercoreUI",
TitleText     = "[SYS_ONLINE] // CYBERCORE_OS v0.1",
SizeScale     = UDim2.fromScale(0.55, 0.65),    -- Размер в процентах от экрана (адаптивность)
AspectRatio   = 1.55,                           -- Пропорции окна (ширина / высота)
MinSize       = Vector2.new(300, 200),          -- Минимум (чтобы на телефоне не стало слишком мелким)
MaxSize       = Vector2.new(750, 480),          -- Максимум (чтобы на большом ПК не было гигантским)
}
​-- Удаляем старую копию UI, если перезапускаем скрипт
if PlayerGui:FindFirstChild(WINDOW_CONFIG.GuiName) then
PlayerGui[WINDOW_CONFIG.GuiName]:Destroy()
end
​-- ============================================================
-- 3. СОЗДАНИЕ ГЛАВНОГО ОКНА (ФУНДАМЕНТ)
-- ============================================================
​-- Главный контейнер экрана
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = WINDOW_CONFIG.GuiName
ScreenGui.ResetOnSpawn = false                      -- UI не пропадет после смерти персонажа
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui
​-- Основа главного окна
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)       -- Центр привязки ровно посередине окна
MainFrame.Position = UDim2.fromScale(0.5, 0.5)      -- Ставим ровно в центр экрана
MainFrame.Size = WINDOW_CONFIG.SizeScale
MainFrame.BackgroundColor3 = THEME.Background
MainFrame.BackgroundTransparency = 0.08             -- Легкая полупрозрачность
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true                   -- Всё, что выходит за рамки окна, обрезается
MainFrame.Parent = ScreenGui
​-- АДАПТИВНОСТЬ ПОД ТЕЛЕФОНЫ И ПК:
-- 1. Сохраняем правильные пропорции на любом экране
local AspectRatio = Instance.new("UIAspectRatioConstraint")
AspectRatio.AspectRatio = WINDOW_CONFIG.AspectRatio
AspectRatio.AspectType = Enum.AspectType.FitWithinMaxSize
AspectRatio.DominantAxis = Enum.DominantAxis.Width
AspectRatio.Parent = MainFrame
​-- 2. Ограничиваем минимальный и максимальный размер в пикселях
local SizeConstraint = Instance.new("UISizeConstraint")
SizeConstraint.MinSize = WINDOW_CONFIG.MinSize
SizeConstraint.MaxSize = WINDOW_CONFIG.MaxSize
SizeConstraint.Parent = MainFrame
​-- СТИЛЬ CYBERCORE:
-- Легкое скругление (почти острые технические углы)
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 3)
MainCorner.Parent = MainFrame
​-- Тонкая неоново-холодная рамка
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = THEME.Border
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.35
MainStroke.Parent = MainFrame
​-- Мрачный градиент фона (имитация глубины экрана)
local BgGradient = Instance.new("UIGradient")
BgGradient.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 22, 36)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 9, 15))
})
BgGradient.Rotation = 135
BgGradient.Parent = MainFrame
​-- ============================================================
-- 4. ВЕРХНЯЯ ПАНЕЛЬ (ШАПКА ОКНА)
-- За неё можно будет перетаскивать окно
-- ============================================================
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 34)                -- Ширина 100%, высота 34 пикселя
TopBar.BackgroundColor3 = THEME.TopBar
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
​-- Тонкая линия-разделитель под шапкой
local TopBarLine = Instance.new("Frame")
TopBarLine.Name = "Divider"
TopBarLine.Size = UDim2.new(1, 0, 0, 1)
TopBarLine.Position = UDim2.new(0, 0, 1, -1)
TopBarLine.BackgroundColor3 = THEME.Border
TopBarLine.BackgroundTransparency = 0.5
TopBarLine.BorderSizePixel = 0
TopBarLine.Parent = TopBar
​-- Заголовок окна
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -20, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = WINDOW_CONFIG.TitleText
TitleLabel.TextColor3 = THEME.TextMain
TitleLabel.Font = THEME.FontMain
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar
​-- Контейнер для будущего контента (кнопки, вкладки и т.д.)
local ContentContainer = Instance.new("Frame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -16, 1, -46)   -- Отступы по краям и место под шапку
ContentContainer.Position = UDim2.new(0, 8, 0, 40)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainFrame
​-- ============================================================
-- 5. ПЕРЕТАСКИВАНИЕ ОКНА (РАБОТАЕТ НА ПК И ТЕЛЕФОНАХ)
-- ============================================================
local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil
​local function updateDrag(input)
local delta = input.Position - dragStart
MainFrame.Position = UDim2.new(
startPos.X.Scale,
startPos.X.Offset + delta.X,
startPos.Y.Scale,
startPos.Y.Offset + delta.Y
)
end
​TopBar.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
dragStart = input.Position
startPos = MainFrame.Position
​input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
end
end)
end
end)
​TopBar.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
dragInput = input
end
end)
​UserInputService.InputChanged:Connect(function(input)
if input == dragInput and dragging then
updateDrag(input)
end
end)
​print("[CYBERCORE UI] Фундамент успешно загружен!")
