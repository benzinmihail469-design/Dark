--!strict
--[[
​SHITARO // CYBERCORE UI FRAMEWORK
Version: 1.0.0
Target: Roblox Studio / Luau (LocalScript -> StarterPlayerScripts)
Architecture: Pure Standard Roblox Luau API (Zero external dependencies)
​INSTALLATION:
1. Place this script as a LocalScript inside:
StarterPlayer -> StarterPlayerScripts -> CyberCoreUI
2. (Optional) For cross-session DataStore saving, place
CyberCore_ConfigServer into ServerScriptService and enable
"Enable Studio Access to API Services" in Game Settings -> Security.
​]]
​-- ============================================================================
-- 1. SERVICES & ENVIRONMENT
-- ============================================================================
​local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
​local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
warn("[CYBERCORE UI] LocalPlayer not found. This script must run as a LocalScript.")
return
end
​local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10) :: PlayerGui?
if not PlayerGui then
warn("[CYBERCORE UI] PlayerGui not found within timeout.")
return
end
​-- Prevent duplicate instances on re-run
local EXISTING_GUI_NAME = "CyberCoreUI_Main"
local existingGui = PlayerGui:FindFirstChild(EXISTING_GUI_NAME)
if existingGui then
existingGui:Destroy()
end
​-- ============================================================================
-- 2. CONFIGURATION, STRINGS & THEME PALETTES
-- ============================================================================
​export type ThemePalette = {
Name: string,
Description: string,
Background: Color3,
BackgroundSecondary: Color3,
Panel: Color3,
PanelElevated: Color3,
Border: Color3,
BorderActive: Color3,
Accent: Color3,
AccentBright: Color3,
TextPrimary: Color3,
TextSecondary: Color3,
TextMuted: Color3,
}
​local SEMANTIC_COLORS = {
Success = Color3.fromHex("#63D6A0"),
Warning = Color3.fromHex("#E8BD68"),
Error = Color3.fromHex("#E47777"),
}
​local CONFIG = {
AppName = "SHITARO // CYBERCORE",
ShortMonogram = "S",
Version = "v1.0.0",
StatusText = "UI READY",
RemoteName = "CyberCoreConfigRemote",
MaxNotifications = 4,
MaxActivityItems = 10,
BaseWindowSize = Vector2.new(900, 600),
SidebarWidth = 222,
TopBarHeight = 46,
StatusBarHeight = 30,
​-- Assign your own verified Roblox Audio Asset IDs (e.g. "rbxassetid://123456789")
-- Empty strings keep the interface silent without errors.
SoundIds = {
Click = "",
Hover = "",
Toggle = "",
Open = "",
Close = "",
},
​Fonts = {
Title = Enum.Font.GothamBold,
Body = Enum.Font.Gotham,
Medium = Enum.Font.GothamMedium,
Mono = Enum.Font.Code,
},
​Strings = {
DashboardTitle = "SYSTEM OVERVIEW",
DashboardDesc = "Real-time interface diagnostics, quick controls, and local session log.",
EmptyActivity = "No UI actions recorded yet. Interact with controls to log events.",
AboutDesc = "Modular dark-industrial CyberCore interface built strictly with standard Roblox Luau APIs for custom Roblox Studio projects.",
LegalNotice = "NOTICE: Designed exclusively as a native client UI for your own Roblox Studio project. No third-party libraries or non-standard APIs are used.",
},
​ThemeOrder = { "DEEP_CYBER", "ICE_BLUE", "BLOOD_RED", "VIOLET_CORE", "MONOCHROME" },
​Themes = {
DEEP_CYBER = {
Name = "DEEP CYBER",
Description = "Deep obsidian surfaces with cold cobalt-blue terminal glow.",
Background = Color3.fromHex("#05070D"),
BackgroundSecondary = Color3.fromHex("#080D18"),
Panel = Color3.fromHex("#0A1020"),
PanelElevated = Color3.fromHex("#0D1628"),
Border = Color3.fromHex("#172B4A"),
BorderActive = Color3.fromHex("#347BCE"),
Accent = Color3.fromHex("#287BFF"),
AccentBright = Color3.fromHex("#55A8FF"),
TextPrimary = Color3.fromHex("#DCEBFF"),
TextSecondary = Color3.fromHex("#8298B8"),
TextMuted = Color3.fromHex("#4E6384"),
},
ICE_BLUE = {
Name = "ICE BLUE",
Description = "Cryo-lab navy chassis with crisp cyan-ice telemetry accents.",
Background = Color3.fromHex("#050A0F"),
BackgroundSecondary = Color3.fromHex("#08121B"),
Panel = Color3.fromHex("#0B1824"),
PanelElevated = Color3.fromHex("#102233"),
Border = Color3.fromHex("#1B3B54"),
BorderActive = Color3.fromHex("#38BDF8"),
Accent = Color3.fromHex("#0EA5E9"),
AccentBright = Color3.fromHex("#7DD3FC"),
TextPrimary = Color3.fromHex("#E6F6FF"),
TextSecondary = Color3.fromHex("#89B0C9"),
TextMuted = Color3.fromHex("#52748A"),
},
BLOOD_RED = {
Name = "BLOOD RED",
Description = "Dark bio-lab graphite paired with restrained crimson highlights.",
Background = Color3.fromHex("#090608"),
BackgroundSecondary = Color3.fromHex("#110B0E"),
Panel = Color3.fromHex("#170F13"),
PanelElevated = Color3.fromHex("#20141A"),
Border = Color3.fromHex("#3D1E26"),
BorderActive = Color3.fromHex("#B83B4A"),
Accent = Color3.fromHex("#C93B4B"),
AccentBright = Color3.fromHex("#EB5E6E"),
TextPrimary = Color3.fromHex("#F5E1E4"),
TextSecondary = Color3.fromHex("#B08990"),
TextMuted = Color3.fromHex("#6E5056"),
},
VIOLET_CORE = {
Name = "VIOLET CORE",
Description = "Shadowed indigo terminal housing with ultraviolet core energy.",
Background = Color3.fromHex("#07060E"),
BackgroundSecondary = Color3.fromHex("#0D0A1A"),
Panel = Color3.fromHex("#130F24"),
PanelElevated = Color3.fromHex("#1A1430"),
Border = Color3.fromHex("#2F2454"),
BorderActive = Color3.fromHex("#7C5CFF"),
Accent = Color3.fromHex("#7C5CFF"),
AccentBright = Color3.fromHex("#A78BFA"),
TextPrimary = Color3.fromHex("#EAE6FF"),
TextSecondary = Color3.fromHex("#988EC2"),
TextMuted = Color3.fromHex("#5E5680"),
},
MONOCHROME = {
Name = "MONOCHROME",
Description = "Industrial matte black, brushed steel gray, and crisp white.",
Background = Color3.fromHex("#070708"),
BackgroundSecondary = Color3.fromHex("#0E0E10"),
Panel = Color3.fromHex("#141417"),
PanelElevated = Color3.fromHex("#1C1C21"),
Border = Color3.fromHex("#2C2C34"),
BorderActive = Color3.fromHex("#94A3B8"),
Accent = Color3.fromHex("#CBD5E1"),
AccentBright = Color3.fromHex("#F8FAFC"),
TextPrimary = Color3.fromHex("#F1F5F9"),
TextSecondary = Color3.fromHex("#94A3B8"),
TextMuted = Color3.fromHex("#5B6472"),
},
} :: { [string]: ThemePalette },
}
​-- Default persistent settings
local function GetDefaultSettings()
return {
-- Visuals
InterfaceGlow = true,
ScanlineOverlay = true,
BackgroundNoise = false,
PanelTransparency = 6,   -- 0..30 (%)
BorderIntensity = 75,    -- 0..100 (%)
AccentBrightness = 100,  -- 0..100 (%)
CompactMode = false,
​-- Animations
EnableAnimations = true,
ReducedMotion = false,
HoverAnimation = true,
PageTransition = true,
ButtonPressFeedback = true,
GlowPulse = false,
AnimationSpeed = 1.0,    -- 0.5..2.0
​-- Audio
EnableSounds = true,
SoundVolume = 50,        -- 0..100 (%)
SelectedSoundSlot = "Click",
​-- Interface
UIScale = 100,           -- 70..130 (%)
ShowSidebar = true,
ShowStatusBar = true,
ToggleKey = "RightShift",
WindowTitle = CONFIG.AppName,
​-- Theme & Config
Theme = "DEEP_CYBER",
ConfigProfile = "default",
}
end
​-- ============================================================================
-- 3. RUNTIME STATE & RESOURCE MANAGEMENT
-- ============================================================================
​local State = {
Settings = GetDefaultSettings(),
LocalSavedSnapshot = nil :: { [string]: any }?,
CurrentPage = "DASHBOARD",
IsOpen = true,
IsMinimized = false,
IsCompactViewport = false,
IsDestroyed = false,
ListeningForKeybind = false,
SessionStart = os.clock(),
LastConfigOpTime = 0,
ActivityLog = {} :: { { Time: string, Text: string } },
}
​local Connections: { RBXScriptConnection } = {}
local ActiveTweens: { [string]: Tween } = {}
local ThemeBindings: { { Instance: Instance, Property: string, Role: string, CustomFn: ((ThemePalette) -> ())? } } = {}
local SettingSyncControls: { [string]: { (any) -> () } } = {}
local SoundObjects: { [string]: Sound } = {}
local ActiveNotifications: { Frame } = {}
​-- Cached UI references
local UI = {
ScreenGui = nil :: ScreenGui?,
MainWindow = nil :: Frame?,
WindowScale = nil :: UIScale?,
MainStroke = nil :: UIStroke?,
GlowStroke = nil :: UIStroke?,
ScanlineLayer = nil :: Frame?,
NoiseLayer = nil :: Frame?,
TopBar = nil :: Frame?,
TitleLabel = nil :: TextLabel?,
ClockLabel = nil :: TextLabel?,
Sidebar = nil :: Frame?,
SidebarToggleBtn = nil :: TextButton?,
ContentArea = nil :: Frame?,
PageContainer = nil :: Frame?,
PageHeaderTitle = nil :: TextLabel?,
PageHeaderCode = nil :: TextLabel?,
StatusBar = nil :: Frame?,
StatusBarLeft = nil :: TextLabel?,
StatusBarTheme = nil :: TextLabel?,
RestorePill = nil :: TextButton?,
NotificationHolder = nil :: Frame?,
NavButtons = {} :: { [string]: { Button: TextButton, Indicator: Frame, Title: TextLabel, Desc: TextLabel, Icon: TextLabel, Stroke: UIStroke } },
Pages = {} :: { [string]: { Frame: ScrollingFrame, GridLayouts: { UIGridLayout }, PaddingList: { UIPadding }, Code: string, Title: string } },
-- Dashboard live value labels
DashStatusVal = nil :: TextLabel?,
DashThemeVal = nil :: TextLabel?,
DashModulesVal = nil :: TextLabel?,
DashSessionVal = nil :: TextLabel?,
ActivityListFrame = nil :: Frame?,
-- Theme cards
ThemeCards = {} :: { [string]: { Card: Frame, Badge: TextLabel, Stroke: UIStroke } },
-- Config status label
ConfigStatusLabel = nil :: TextLabel?,
-- Keybind button ref
KeybindButton = nil :: TextButton?,
}
​-- ============================================================================
-- 4. CORE UTILITIES (CONNECTIONS, TWEENS, COLORS, AUDIO, LOGGING)
-- ============================================================================
​local function Connect(signal: RBXScriptSignal, callback: (...any) -> ()): RBXScriptConnection
local conn = signal:Connect(callback)
table.insert(Connections, conn)
return conn
end
​local function GetTheme(): ThemePalette
local key = State.Settings.Theme
return CONFIG.Themes[key] or CONFIG.Themes.DEEP_CYBER
end
​local function AdjustColorBrightness(color: Color3, brightnessPercent: number): Color3
local h, s, v = color:ToHSV()
local factor = math.clamp(brightnessPercent / 100, 0.35, 1.25)
return Color3.fromHSV(h, s, math.clamp(v * factor, 0.15, 1))
end
​local function GetEffectiveAccent(): Color3
return AdjustColorBrightness(GetTheme().Accent, State.Settings.AccentBrightness)
end
​local function GetEffectiveAccentBright(): Color3
return AdjustColorBrightness(GetTheme().AccentBright, State.Settings.AccentBrightness)
end
​local function GetBorderTransparency(): number
local intensity = math.clamp(State.Settings.BorderIntensity, 0, 100)
-- 100% intensity -> 0.0 transparency; 0% intensity -> 0.88 transparency
return math.clamp(0.88 - (intensity / 100) * 0.88, 0, 0.88)
end
​local function GetPanelTransparency(): number
return math.clamp(State.Settings.PanelTransparency / 100, 0, 0.30)
end
​local function CancelTween(key: string)
local existing = ActiveTweens[key]
if existing then
pcall(function()
existing:Cancel()
end)
ActiveTweens[key] = nil
end
end
​local function SafeTween(
instance: Instance?,
duration: number,
props: { [string]: any },
key: string?,
easingStyle: Enum.EasingStyle?,
easingDirection: Enum.EasingDirection?
)
if State.IsDestroyed or not instance or not instance.Parent then
return
end
​local tweenKey = key or (tostring(instance) .. "_" .. tostring(next(props) or "prop"))
CancelTween(tweenKey)
​local speed = math.clamp(State.Settings.AnimationSpeed, 0.5, 2.0)
local effectiveDuration = duration / speed
​if not State.Settings.EnableAnimations or State.Settings.ReducedMotion or effectiveDuration <= 0.01 then
for prop, val in pairs(props) do
pcall(function()
(instance :: any)[prop] = val
end)
end
return
end
​local info = TweenInfo.new(
effectiveDuration,
easingStyle or Enum.EasingStyle.Quad,
easingDirection or Enum.EasingDirection.Out
)
​local ok, tween = pcall(function()
return TweenService:Create(instance, info, props)
end)
​if ok and tween then
ActiveTweens[tweenKey] = tween
tween.Completed:Connect(function()
if ActiveTweens[tweenKey] == tween then
ActiveTweens[tweenKey] = nil
end
end)
tween:Play()
else
for prop, val in pairs(props) do
pcall(function()
(instance :: any)[prop] = val
end)
end
end
end
​local function BindTheme(instance: Instance, property: string, role: string, customFn: ((ThemePalette) -> ())?)
table.insert(ThemeBindings, {
Instance = instance,
Property = property,
Role = role,
CustomFn = customFn,
})
end
​local function RegisterSettingControl(settingKey: string, updateFn: (any) -> ())
if not SettingSyncControls[settingKey] then
SettingSyncControls[settingKey] = {}
end
table.insert(SettingSyncControls[settingKey], updateFn)
end
​local function BroadcastSetting(settingKey: string, value: any)
State.Settings[settingKey] = value
local listeners = SettingSyncControls[settingKey]
if listeners then
for _, fn in ipairs(listeners) do
pcall(fn, value)
end
end
end
​local function InitSounds(parent: Instance)
local folder = Instance.new("Folder")
folder.Name = "CyberCoreSounds"
folder.Parent = parent
​for slot, assetId in pairs(CONFIG.SoundIds) do
local sound = Instance.new("Sound")
sound.Name = "UI_" .. slot
sound.SoundId = assetId
sound.Volume = math.clamp(State.Settings.SoundVolume / 100, 0, 1) * 0.5
sound.Parent = folder
SoundObjects[slot] = sound
end
end
​local function PlaySound(slot: string): boolean
if State.IsDestroyed or not State.Settings.EnableSounds then
return false
end
local sound = SoundObjects[slot]
if not sound or sound.SoundId == "" then
return false
end
sound.Volume = math.clamp(State.Settings.SoundVolume / 100, 0, 1) * 0.5
local ok = pcall(function()
sound:Play()
end)
return ok
end
​local function GetFormattedTime(): string
local ok, result = pcall(function()
return os.date("%H:%M:%S")
end)
if ok and type(result) == "string" then
return result
end
return "00:00:00"
end
​-- Forward declarations for functions used across components
local RefreshDashboardStats: () -> ()
local RefreshActivityUI: () -> ()
local ApplyVisualSettings: () -> ()
local ApplyResponsiveLayout: () -> ()
local ApplyTheme: (themeKey: string) -> ()
local SwitchPage: (pageId: string) -> ()
local CreateNotification: (options: { Title: string, Message: string, Type: string?, Duration: number? }) -> ()
local Cleanup: () -> ()
​local function LogActivity(text: string)
if State.IsDestroyed then
return
end
table.insert(State.ActivityLog, 1, {
Time = GetFormattedTime(),
Text = text,
})
while #State.ActivityLog > CONFIG.MaxActivityItems do
table.remove(State.ActivityLog)
end
if RefreshActivityUI then
RefreshActivityUI()
end
if RefreshDashboardStats then
RefreshDashboardStats()
end
end
​-- ============================================================================
-- 5. REUSABLE UI COMPONENTS (SECTION 12)
-- ============================================================================
​local function AddCorner(parent: Instance, radius: number): UICorner
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, radius)
corner.Parent = parent
return corner
end
​local function AddStroke(parent: Instance, color: Color3, thickness: number, transparency: number?): UIStroke
local stroke = Instance.new("UIStroke")
stroke.Color = color
stroke.Thickness = thickness
stroke.Transparency = transparency or 0
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = parent
return stroke
end
​local function AddCornerBrackets(parent: Frame)
-- Subtle CyberCore industrial corner ticks (4 tiny L-shaped accents)
local theme = GetTheme()
local size = 10
local thick = 2
local defs = {
{ Pos = UDim2.new(0, 0, 0, 0), Anchor = Vector2.new(0, 0), H = true, V = true },
{ Pos = UDim2.new(1, 0, 0, 0), Anchor = Vector2.new(1, 0), H = true, V = true },
{ Pos = UDim2.new(0, 0, 1, 0), Anchor = Vector2.new(0, 1), H = true, V = true },
{ Pos = UDim2.new(1, 0, 1, 0), Anchor = Vector2.new(1, 1), H = true, V = true },
}
for i, d in ipairs(defs) do
local hBar = Instance.new("Frame")
hBar.Name = "CornerH_" .. i
hBar.Size = UDim2.fromOffset(size, thick)
hBar.Position = d.Pos
hBar.AnchorPoint = d.Anchor
hBar.BackgroundColor3 = theme.AccentBright
hBar.BackgroundTransparency = 0.25
hBar.BorderSizePixel = 0
hBar.ZIndex = 12
hBar.Parent = parent
BindTheme(hBar, "BackgroundColor3", "AccentBright")
​local vBar = Instance.new("Frame")
vBar.Name = "CornerV_" .. i
vBar.Size = UDim2.fromOffset(thick, size)
vBar.Position = d.Pos
vBar.AnchorPoint = d.Anchor
vBar.BackgroundColor3 = theme.AccentBright
vBar.BackgroundTransparency = 0.25
vBar.BorderSizePixel = 0
vBar.ZIndex = 12
vBar.Parent = parent
BindTheme(vBar, "BackgroundColor3", "AccentBright")
end
end
​-- Component: CreateDivider
local function CreateDivider(parent: Instance, layoutOrder: number?): Frame
local div = Instance.new("Frame")
div.Name = "Divider"
div.Size = UDim2.new(1, 0, 0, 1)
div.BackgroundColor3 = GetTheme().Border
div.BackgroundTransparency = 0.25
div.BorderSizePixel = 0
if layoutOrder then
div.LayoutOrder = layoutOrder
end
div.Parent = parent
BindTheme(div, "BackgroundColor3", "Border")
return div
end
​-- Component: CreateStatusLabel
local function CreateStatusLabel(parent: Instance, initialText: string, statusType: string?): TextLabel
local lbl = Instance.new("TextLabel")
lbl.Name = "StatusLabel"
lbl.Size = UDim2.new(1, 0, 0, 24)
lbl.BackgroundTransparency = 1
lbl.Font = CONFIG.Fonts.Mono
lbl.TextSize = 12
lbl.TextXAlignment = Enum.TextXAlignment.Left
lbl.TextWrapped = true
lbl.Text = initialText
if statusType == "Success" then
lbl.TextColor3 = SEMANTIC_COLORS.Success
elseif statusType == "Warning" then
lbl.TextColor3 = SEMANTIC_COLORS.Warning
elseif statusType == "Error" then
lbl.TextColor3 = SEMANTIC_COLORS.Error
else
lbl.TextColor3 = GetTheme().TextSecondary
BindTheme(lbl, "TextColor3", "TextSecondary")
end
lbl.Parent = parent
return lbl
end
​-- Component: CreateSection
local function CreateSection(parent: Instance, options: { Code: string?, Title: string, Description: string?, LayoutOrder: number? }): Frame
local theme = GetTheme()
local sec = Instance.new("Frame")
sec.Name = "Section_" .. options.Title:gsub("%s+", "")
sec.Size = UDim2.new(1, 0, 0, 0)
sec.AutomaticSize = Enum.AutomaticSize.Y
sec.BackgroundTransparency = 1
sec.LayoutOrder = options.LayoutOrder or 1
sec.Parent = parent
​local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = sec
​local headerRow = Instance.new("Frame")
headerRow.Name = "HeaderRow"
headerRow.Size = UDim2.new(1, 0, 0, 20)
headerRow.BackgroundTransparency = 1
headerRow.LayoutOrder = 1
headerRow.Parent = sec
​local hLayout = Instance.new("UIListLayout")
hLayout.FillDirection = Enum.FillDirection.Horizontal
hLayout.VerticalAlignment = Enum.VerticalAlignment.Center
hLayout.Padding = UDim.new(0, 8)
hLayout.Parent = headerRow
​if options.Code then
local codeBadge = Instance.new("TextLabel")
codeBadge.Name = "SectionCode"
codeBadge.Size = UDim2.fromOffset(32, 18)
codeBadge.BackgroundColor3 = theme.PanelElevated
codeBadge.Font = CONFIG.Fonts.Mono
codeBadge.Text = options.Code
codeBadge.TextSize = 11
codeBadge.TextColor3 = GetEffectiveAccentBright()
codeBadge.Parent = headerRow
AddCorner(codeBadge, 3)
local st = AddStroke(codeBadge, theme.Border, 1, 0.3)
BindTheme(codeBadge, "BackgroundColor3", "PanelElevated")
BindTheme(codeBadge, "TextColor3", "AccentBright")
BindTheme(st, "Color", "Border")
end
​local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "SectionTitle"
titleLbl.Size = UDim2.new(1, -44, 0, 20)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Title
titleLbl.Text = string.upper(options.Title)
titleLbl.TextSize = 13
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = headerRow
BindTheme(titleLbl, "TextColor3", "TextPrimary")
​if options.Description then
local descLbl = Instance.new("TextLabel")
descLbl.Name = "SectionDesc"
descLbl.Size = UDim2.new(1, 0, 0, 0)
descLbl.AutomaticSize = Enum.AutomaticSize.Y
descLbl.BackgroundTransparency = 1
descLbl.Font = CONFIG.Fonts.Body
descLbl.Text = options.Description
descLbl.TextSize = 12
descLbl.TextColor3 = theme.TextSecondary
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextWrapped = true
descLbl.LayoutOrder = 2
descLbl.Parent = sec
BindTheme(descLbl, "TextColor3", "TextSecondary")
end
​CreateDivider(sec, 3)
return sec
end
​-- Component: CreateCard
local function CreateCard(parent: Instance, options: { Title: string?, Subtitle: string?, LayoutOrder: number?, MinHeight: number? }): (Frame, Frame)
local theme = GetTheme()
local card = Instance.new("Frame")
card.Name = "Card_" .. (options.Title and options.Title:gsub("%s+", "") or "Panel")
card.Size = UDim2.new(1, 0, 0, options.MinHeight or 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = theme.Panel
card.BackgroundTransparency = GetPanelTransparency()
card.BorderSizePixel = 0
card.LayoutOrder = options.LayoutOrder or 1
card.Parent = parent
​AddCorner(card, 4)
local stroke = AddStroke(card, theme.Border, 1, GetBorderTransparency())
BindTheme(card, "BackgroundColor3", "Panel")
BindTheme(stroke, "Color", "Border", function(t)
stroke.Color = t.Border
stroke.Transparency = GetBorderTransparency()
end)
​local pad = Instance.new("UIPadding")
pad.Name = "CardPadding"
pad.PaddingTop = UDim.new(0, 12)
pad.PaddingBottom = UDim.new(0, 12)
pad.PaddingLeft = UDim.new(0, 14)
pad.PaddingRight = UDim.new(0, 14)
pad.Parent = card
​local container = Instance.new("Frame")
container.Name = "CardContent"
container.Size = UDim2.new(1, 0, 0, 0)
container.AutomaticSize = Enum.AutomaticSize.Y
container.BackgroundTransparency = 1
container.Parent = card
​local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 8)
list.Parent = container
​if options.Title then
local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "CardTitle"
titleLbl.Size = UDim2.new(1, 0, 0, 16)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Title
titleLbl.Text = string.upper(options.Title)
titleLbl.TextSize = 12
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.LayoutOrder = 1
titleLbl.Parent = container
BindTheme(titleLbl, "TextColor3", "TextPrimary")
end
​if options.Subtitle then
local subLbl = Instance.new("TextLabel")
subLbl.Name = "CardSubtitle"
subLbl.Size = UDim2.new(1, 0, 0, 0)
subLbl.AutomaticSize = Enum.AutomaticSize.Y
subLbl.BackgroundTransparency = 1
subLbl.Font = CONFIG.Fonts.Body
subLbl.Text = options.Subtitle
subLbl.TextSize = 11
subLbl.TextColor3 = theme.TextMuted
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.TextWrapped = true
subLbl.LayoutOrder = 2
subLbl.Parent = container
BindTheme(subLbl, "TextColor3", "TextMuted")
end
​return card, container
end
​-- Component: CreateButton
local function CreateButton(parent: Instance, options: {
Text: string,
Variant: string?, -- "Primary" | "Secondary" | "Danger"
LayoutOrder: number?,
Height: number?,
Callback: (() -> ())?,
}): TextButton
local theme = GetTheme()
local variant = options.Variant or "Secondary"
​local btn = Instance.new("TextButton")
btn.Name = "Button_" .. options.Text:gsub("%s+", "")
btn.Size = UDim2.new(1, 0, 0, options.Height or 34)
btn.AutoButtonColor = false
btn.Font = CONFIG.Fonts.Medium
btn.Text = options.Text
btn.TextSize = 13
btn.BorderSizePixel = 0
btn.LayoutOrder = options.LayoutOrder or 10
btn.Parent = parent
​AddCorner(btn, 4)
local stroke = AddStroke(btn, theme.Border, 1, 0.15)
​local function getBaseColors(): (Color3, Color3, Color3)
local t = GetTheme()
if variant == "Primary" then
return GetEffectiveAccent(), GetEffectiveAccentBright(), Color3.fromRGB(245, 250, 255)
elseif variant == "Danger" then
return Color3.fromRGB(48, 20, 24), SEMANTIC_COLORS.Error, SEMANTIC_COLORS.Error
else
return t.PanelElevated, t.Border, t.TextPrimary
end
end
​local function applyBase()
local bg, brd, txt = getBaseColors()
btn.BackgroundColor3 = bg
stroke.Color = brd
btn.TextColor3 = txt
end
​applyBase()
BindTheme(btn, "BackgroundColor3", "Custom", function()
applyBase()
end)
​Connect(btn.MouseEnter, function()
if State.IsDestroyed then return end
PlaySound("Hover")
if State.Settings.HoverAnimation then
local t = GetTheme()
local hoverBg = if variant == "Primary" then GetEffectiveAccentBright()
elseif variant == "Danger" then Color3.fromRGB(68, 26, 32)
else t.Border
SafeTween(btn, 0.14, { BackgroundColor3 = hoverBg }, tostring(btn) .. "_bg")
SafeTween(stroke, 0.14, { Color = if variant == "Danger" then SEMANTIC_COLORS.Error else GetEffectiveAccentBright() }, tostring(btn) .. "_st")
end
end)
​Connect(btn.MouseLeave, function()
if State.IsDestroyed then return end
local bg, brd = getBaseColors()
SafeTween(btn, 0.15, { BackgroundColor3 = bg }, tostring(btn) .. "_bg")
SafeTween(stroke, 0.15, { Color = brd }, tostring(btn) .. "_st")
end)
​Connect(btn.MouseButton1Down, function()
if State.IsDestroyed then return end
if State.Settings.ButtonPressFeedback then
SafeTween(btn, 0.09, { BackgroundTransparency = 0.25 }, tostring(btn) .. "_press")
end
end)
​Connect(btn.MouseButton1Up, function()
if State.IsDestroyed then return end
SafeTween(btn, 0.10, { BackgroundTransparency = 0 }, tostring(btn) .. "_press")
end)
​Connect(btn.Activated, function()
if State.IsDestroyed then return end
PlaySound("Click")
if options.Callback then
local ok, err = pcall(options.Callback)
if not ok then
warn("[CYBERCORE UI] Button callback error (" .. options.Text .. "): " .. tostring(err))
end
end
end)
​return btn
end
​-- Component: CreateToggle
local function CreateToggle(parent: Instance, options: {
Title: string,
Description: string?,
Default: boolean?,
SettingKey: string?,
LayoutOrder: number?,
Callback: ((boolean) -> ())?,
}): (Frame, (boolean, boolean?) -> ())
local theme = GetTheme()
local currentVal = if options.Default ~= nil then options.Default else false
​local row = Instance.new("TextButton")
row.Name = "Toggle_" .. options.Title:gsub("%s+", "")
row.Size = UDim2.new(1, 0, 0, options.Description and 48 or 36)
row.AutomaticSize = Enum.AutomaticSize.Y
row.BackgroundColor3 = theme.PanelElevated
row.BackgroundTransparency = 0.35
row.AutoButtonColor = false
row.Text = ""
row.BorderSizePixel = 0
row.LayoutOrder = options.LayoutOrder or 10
row.Parent = parent
​AddCorner(row, 4)
local rowStroke = AddStroke(row, theme.Border, 1, 0.45)
BindTheme(row, "BackgroundColor3", "PanelElevated")
BindTheme(rowStroke, "Color", "Border")
​local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.Parent = row
​local textCol = Instance.new("Frame")
textCol.Name = "TextColumn"
textCol.Size = UDim2.new(1, -92, 0, 0)
textCol.AutomaticSize = Enum.AutomaticSize.Y
textCol.BackgroundTransparency = 1
textCol.Parent = row
​local textList = Instance.new("UIListLayout")
textList.SortOrder = Enum.SortOrder.LayoutOrder
textList.Padding = UDim.new(0, 2)
textList.Parent = textCol
​local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(1, 0, 0, 16)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Medium
titleLbl.Text = options.Title
titleLbl.TextSize = 13
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.LayoutOrder = 1
titleLbl.Parent = textCol
BindTheme(titleLbl, "TextColor3", "TextPrimary")
​if options.Description then
local descLbl = Instance.new("TextLabel")
descLbl.Name = "Description"
descLbl.Size = UDim2.new(1, 0, 0, 0)
descLbl.AutomaticSize = Enum.AutomaticSize.Y
descLbl.BackgroundTransparency = 1
descLbl.Font = CONFIG.Fonts.Body
descLbl.Text = options.Description
descLbl.TextSize = 11
descLbl.TextColor3 = theme.TextSecondary
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextWrapped = true
descLbl.LayoutOrder = 2
descLbl.Parent = textCol
BindTheme(descLbl, "TextColor3", "TextSecondary")
end
​-- Accessible state text + visual switch
local rightBox = Instance.new("Frame")
rightBox.Name = "SwitchBox"
rightBox.Size = UDim2.fromOffset(82, 22)
rightBox.Position = UDim2.new(1, 0, 0.5, 0)
rightBox.AnchorPoint = Vector2.new(1, 0.5)
rightBox.BackgroundTransparency = 1
rightBox.Parent = row
​local stateLbl = Instance.new("TextLabel")
stateLbl.Name = "StateText"
stateLbl.Size = UDim2.fromOffset(30, 20)
stateLbl.Position = UDim2.new(0, 0, 0.5, 0)
stateLbl.AnchorPoint = Vector2.new(0, 0.5)
stateLbl.BackgroundTransparency = 1
stateLbl.Font = CONFIG.Fonts.Mono
stateLbl.TextSize = 10
stateLbl.TextXAlignment = Enum.TextXAlignment.Right
stateLbl.Parent = rightBox
​local track = Instance.new("Frame")
track.Name = "Track"
track.Size = UDim2.fromOffset(42, 20)
track.Position = UDim2.new(1, 0, 0.5, 0)
track.AnchorPoint = Vector2.new(1, 0.5)
track.BorderSizePixel = 0
track.Parent = rightBox
AddCorner(track, 3)
local trackStroke = AddStroke(track, theme.Border, 1, 0.2)
​local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.Size = UDim2.fromOffset(14, 14)
knob.AnchorPoint = Vector2.new(0, 0.5)
knob.BorderSizePixel = 0
knob.Parent = track
AddCorner(knob, 2)
​local function renderVisual(animate: boolean)
local t = GetTheme()
local accent = GetEffectiveAccent()
local accentBright = GetEffectiveAccentBright()
local dur = if animate then 0.14 else 0
​stateLbl.Text = if currentVal then "ON" else "OFF"
stateLbl.TextColor3 = if currentVal then accentBright else t.TextMuted
​local targetTrackColor = if currentVal then accent else t.BackgroundSecondary
local targetStrokeColor = if currentVal then accentBright else t.Border
local targetKnobPos = if currentVal then UDim2.new(1, -17, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
local targetKnobColor = if currentVal then Color3.fromRGB(240, 248, 255) else t.TextMuted
​SafeTween(track, dur, { BackgroundColor3 = targetTrackColor }, tostring(track) .. "_bg")
SafeTween(trackStroke, dur, { Color = targetStrokeColor }, tostring(track) .. "_st")
SafeTween(knob, dur, { Position = targetKnobPos, BackgroundColor3 = targetKnobColor }, tostring(knob) .. "_pos")
end
​renderVisual(false)
BindTheme(track, "BackgroundColor3", "Custom", function()
renderVisual(false)
end)
​local function setValue(newVal: boolean, silent: boolean?)
if type(newVal) ~= "boolean" then
return
end
if currentVal == newVal and silent then
return
end
currentVal = newVal
renderVisual(true)
if not silent then
if options.SettingKey then
BroadcastSetting(options.SettingKey, currentVal)
end
if options.Callback then
local ok, err = pcall(options.Callback, currentVal)
if not ok then
warn("[CYBERCORE UI] Toggle callback error (" .. options.Title .. "): " .. tostring(err))
end
end
end
end
​if options.SettingKey then
RegisterSettingControl(options.SettingKey, function(val)
if type(val) == "boolean" and val ~= currentVal then
currentVal = val
renderVisual(true)
end
end)
end
​Connect(row.MouseEnter, function()
if State.IsDestroyed then return end
PlaySound("Hover")
if State.Settings.HoverAnimation then
SafeTween(rowStroke, 0.14, { Color = GetEffectiveAccent(), Transparency = 0.15 }, tostring(row) .. "_hover")
end
end)
​Connect(row.MouseLeave, function()
if State.IsDestroyed then return end
SafeTween(rowStroke, 0.15, { Color = GetTheme().Border, Transparency = 0.45 }, tostring(row) .. "_hover")
end)
​Connect(row.Activated, function()
if State.IsDestroyed then return end
PlaySound("Toggle")
setValue(not currentVal, false)
end)
​return row, setValue
end
​-- Component: CreateSlider
local function CreateSlider(parent: Instance, options: {
Title: string,
Description: string?,
Min: number,
Max: number,
Step: number?,
Default: number,
Suffix: string?,
SettingKey: string?,
LayoutOrder: number?,
Callback: ((number) -> ())?,
}): (Frame, (number, boolean?) -> ())
local theme = GetTheme()
local minVal = options.Min
local maxVal = options.Max
local step = options.Step or 1
local suffix = options.Suffix or ""
local currentVal = math.clamp(options.Default, minVal, maxVal)
local dragging = false
​local box = Instance.new("Frame")
box.Name = "Slider_" .. options.Title:gsub("%s+", "")
box.Size = UDim2.new(1, 0, 0, options.Description and 64 or 52)
box.AutomaticSize = Enum.AutomaticSize.Y
box.BackgroundColor3 = theme.PanelElevated
box.BackgroundTransparency = 0.35
box.BorderSizePixel = 0
box.LayoutOrder = options.LayoutOrder or 10
box.Parent = parent
​AddCorner(box, 4)
local boxStroke = AddStroke(box, theme.Border, 1, 0.45)
BindTheme(box, "BackgroundColor3", "PanelElevated")
BindTheme(boxStroke, "Color", "Border")
​local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 10)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.Parent = box
​local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 5)
layout.Parent = box
​local header = Instance.new("Frame")
header.Name = "SliderHeader"
header.Size = UDim2.new(1, 0, 0, 18)
header.BackgroundTransparency = 1
header.LayoutOrder = 1
header.Parent = box
​local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(1, -66, 1, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Medium
titleLbl.Text = options.Title
titleLbl.TextSize = 13
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = header
BindTheme(titleLbl, "TextColor3", "TextPrimary")
​local valLbl = Instance.new("TextLabel")
valLbl.Name = "ValueLabel"
valLbl.Size = UDim2.fromOffset(62, 18)
valLbl.Position = UDim2.new(1, 0, 0, 0)
valLbl.AnchorPoint = Vector2.new(1, 0)
valLbl.BackgroundTransparency = 1
valLbl.Font = CONFIG.Fonts.Mono
valLbl.TextSize = 12
valLbl.TextColor3 = GetEffectiveAccentBright()
valLbl.TextXAlignment = Enum.TextXAlignment.Right
valLbl.Parent = header
BindTheme(valLbl, "TextColor3", "AccentBright")
​if options.Description then
local descLbl = Instance.new("TextLabel")
descLbl.Name = "Description"
descLbl.Size = UDim2.new(1, 0, 0, 0)
descLbl.AutomaticSize = Enum.AutomaticSize.Y
descLbl.BackgroundTransparency = 1
descLbl.Font = CONFIG.Fonts.Body
descLbl.Text = options.Description
descLbl.TextSize = 11
descLbl.TextColor3 = theme.TextSecondary
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextWrapped = true
descLbl.LayoutOrder = 2
descLbl.Parent = box
BindTheme(descLbl, "TextColor3", "TextSecondary")
end
​-- Touch-friendly hit area for the bar
local hitArea = Instance.new("TextButton")
hitArea.Name = "SliderHitArea"
hitArea.Size = UDim2.new(1, 0, 0, 22)
hitArea.BackgroundTransparency = 1
hitArea.Text = ""
hitArea.AutoButtonColor = false
hitArea.LayoutOrder = 3
hitArea.Parent = box
​local barBg = Instance.new("Frame")
barBg.Name = "Track"
barBg.Size = UDim2.new(1, 0, 0, 6)
barBg.Position = UDim2.new(0, 0, 0.5, 0)
barBg.AnchorPoint = Vector2.new(0, 0.5)
barBg.BackgroundColor3 = theme.BackgroundSecondary
barBg.BorderSizePixel = 0
barBg.Parent = hitArea
AddCorner(barBg, 2)
BindTheme(barBg, "BackgroundColor3", "BackgroundSecondary")
​local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.new(0, 0, 1, 0)
fill.BackgroundColor3 = GetEffectiveAccent()
fill.BorderSizePixel = 0
fill.Parent = barBg
AddCorner(fill, 2)
BindTheme(fill, "BackgroundColor3", "Accent")
​local thumb = Instance.new("Frame")
thumb.Name = "Thumb"
thumb.Size = UDim2.fromOffset(12, 14)
thumb.AnchorPoint = Vector2.new(0.5, 0.5)
thumb.Position = UDim2.new(0, 0, 0.5, 0)
thumb.BackgroundColor3 = GetEffectiveAccentBright()
thumb.BorderSizePixel = 0
thumb.Parent = barBg
AddCorner(thumb, 2)
BindTheme(thumb, "BackgroundColor3", "AccentBright")
​local function formatValue(v: number): string
if step < 1 then
return string.format("%.1f%s", v, suffix)
end
return string.format("%d%s", math.floor(v + 0.5), suffix)
end
​local function snapValue(v: number): number
local clamped = math.clamp(v, minVal, maxVal)
local snapped = math.floor(((clamped - minVal) / step) + 0.5) * step + minVal
-- Eliminate floating point artifacts
snapped = math.floor(snapped * 1000 + 0.5) / 1000
return math.clamp(snapped, minVal, maxVal)
end
​local function renderVisual()
local alpha = if maxVal > minVal then math.clamp((currentVal - minVal) / (maxVal - minVal), 0, 1) else 0
fill.Size = UDim2.new(alpha, 0, 1, 0)
thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
valLbl.Text = formatValue(currentVal)
end
​local function setValue(newVal: number, silent: boolean?)
if type(newVal) ~= "number" or newVal ~= newVal then
return
end
local snapped = snapValue(newVal)
local changed = snapped ~= currentVal
currentVal = snapped
renderVisual()
​if changed and not silent then
if options.SettingKey then
BroadcastSetting(options.SettingKey, currentVal)
end
if options.Callback then
local ok, err = pcall(options.Callback, currentVal)
if not ok then
warn("[CYBERCORE UI] Slider callback error (" .. options.Title .. "): " .. tostring(err))
end
end
end
end
​local function updateFromInputX(inputX: number)
local absPos = barBg.AbsolutePosition.X
local absSize = barBg.AbsoluteSize.X
if absSize <= 0 then
return
end
local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
local rawVal = minVal + alpha * (maxVal - minVal)
setValue(rawVal, false)
end
​renderVisual()
​if options.SettingKey then
RegisterSettingControl(options.SettingKey, function(val)
if type(val) == "number" and val ~= currentVal then
currentVal = snapValue(val)
renderVisual()
end
end)
end
​Connect(hitArea.InputBegan, function(input: InputObject)
if State.IsDestroyed then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
updateFromInputX(input.Position.X)
end
end)
​Connect(UserInputService.InputChanged, function(input: InputObject)
if State.IsDestroyed or not dragging then return end
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
updateFromInputX(input.Position.X)
end
end)
​Connect(UserInputService.InputEnded, function(input: InputObject)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end)
​return box, setValue
end
​-- Component: CreateDropdown
local function CreateDropdown(parent: Instance, options: {
Title: string,
Options: { string },
Default: string?,
SettingKey: string?,
LayoutOrder: number?,
Callback: ((string) -> ())?,
}): (Frame, (string, boolean?) -> ())
local theme = GetTheme()
local items = options.Options
local selected = options.Default or items[1] or "None"
local expanded = false
​local wrapper = Instance.new("Frame")
wrapper.Name = "Dropdown_" .. options.Title:gsub("%s+", "")
wrapper.Size = UDim2.new(1, 0, 0, 56)
wrapper.AutomaticSize = Enum.AutomaticSize.Y
wrapper.BackgroundTransparency = 1
wrapper.LayoutOrder = options.LayoutOrder or 10
wrapper.ZIndex = 6
wrapper.Parent = parent
​local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 4)
layout.Parent = wrapper
​local lbl = Instance.new("TextLabel")
lbl.Name = "Label"
lbl.Size = UDim2.new(1, 0, 0, 16)
lbl.BackgroundTransparency = 1
lbl.Font = CONFIG.Fonts.Medium
lbl.Text = options.Title
lbl.TextSize = 12
lbl.TextColor3 = theme.TextSecondary
lbl.TextXAlignment = Enum.TextXAlignment.Left
lbl.LayoutOrder = 1
lbl.Parent = wrapper
BindTheme(lbl, "TextColor3", "TextSecondary")
​local trigger = Instance.new("TextButton")
trigger.Name = "Trigger"
trigger.Size = UDim2.new(1, 0, 0, 34)
trigger.BackgroundColor3 = theme.PanelElevated
trigger.AutoButtonColor = false
trigger.Text = ""
trigger.BorderSizePixel = 0
trigger.LayoutOrder = 2
trigger.ZIndex = 7
trigger.Parent = wrapper
AddCorner(trigger, 4)
local trigStroke = AddStroke(trigger, theme.Border, 1, 0.25)
BindTheme(trigger, "BackgroundColor3", "PanelElevated")
BindTheme(trigStroke, "Color", "Border")
​local selText = Instance.new("TextLabel")
selText.Name = "SelectedValue"
selText.Size = UDim2.new(1, -34, 1, 0)
selText.Position = UDim2.fromOffset(10, 0)
selText.BackgroundTransparency = 1
selText.Font = CONFIG.Fonts.Body
selText.Text = selected
selText.TextSize = 13
selText.TextColor3 = theme.TextPrimary
selText.TextXAlignment = Enum.TextXAlignment.Left
selText.ZIndex = 8
selText.Parent = trigger
BindTheme(selText, "TextColor3", "TextPrimary")
​local arrow = Instance.new("TextLabel")
arrow.Name = "Arrow"
arrow.Size = UDim2.fromOffset(24, 34)
arrow.Position = UDim2.new(1, -28, 0, 0)
arrow.BackgroundTransparency = 1
arrow.Font = CONFIG.Fonts.Mono
arrow.Text = "v"
arrow.TextSize = 12
arrow.TextColor3 = theme.TextSecondary
arrow.ZIndex = 8
arrow.Parent = trigger
BindTheme(arrow, "TextColor3", "TextSecondary")
​local listFrame = Instance.new("ScrollingFrame")
listFrame.Name = "OptionsList"
listFrame.Size = UDim2.new(1, 0, 0, 0)
listFrame.Visible = false
listFrame.BackgroundColor3 = theme.BackgroundSecondary
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.LayoutOrder = 3
listFrame.ZIndex = 10
listFrame.Parent = wrapper
AddCorner(listFrame, 4)
local listStroke = AddStroke(listFrame, theme.BorderActive, 1, 0.25)
BindTheme(listFrame, "BackgroundColor3", "BackgroundSecondary")
BindTheme(listStroke, "Color", "BorderActive")
​local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 4)
listPad.PaddingBottom = UDim.new(0, 4)
listPad.PaddingLeft = UDim.new(0, 4)
listPad.PaddingRight = UDim.new(0, 4)
listPad.Parent = listFrame
​local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 2)
listLayout.Parent = listFrame
​local function setExpanded(open: boolean)
expanded = open
arrow.Text = if expanded then "^" else "v"
if expanded then
local targetH = math.min(#items * 30 + 10, 148)
listFrame.Visible = true
SafeTween(listFrame, 0.14, { Size = UDim2.new(1, 0, 0, targetH) }, tostring(listFrame) .. "_h")
else
SafeTween(listFrame, 0.12, { Size = UDim2.new(1, 0, 0, 0) }, tostring(listFrame) .. "_h")
task.delay(0.13, function()
if not expanded and listFrame and listFrame.Parent then
listFrame.Visible = false
end
end)
end
end
​local function setValue(val: string, silent: boolean?)
if type(val) ~= "string" then return end
selected = val
selText.Text = selected
if not silent then
if options.SettingKey then
BroadcastSetting(options.SettingKey, selected)
end
if options.Callback then
local ok, err = pcall(options.Callback, selected)
if not ok then
warn("[CYBERCORE UI] Dropdown callback error (" .. options.Title .. "): " .. tostring(err))
end
end
end
end
​for i, optName in ipairs(items) do
local optBtn = Instance.new("TextButton")
optBtn.Name = "Option_" .. i
optBtn.Size = UDim2.new(1, 0, 0, 28)
optBtn.BackgroundColor3 = theme.Panel
optBtn.BackgroundTransparency = 0.2
optBtn.AutoButtonColor = false
optBtn.Font = CONFIG.Fonts.Body
optBtn.Text = "  " .. optName
optBtn.TextSize = 12
optBtn.TextColor3 = theme.TextPrimary
optBtn.TextXAlignment = Enum.TextXAlignment.Left
optBtn.BorderSizePixel = 0
optBtn.LayoutOrder = i
optBtn.ZIndex = 11
optBtn.Parent = listFrame
AddCorner(optBtn, 3)
BindTheme(optBtn, "BackgroundColor3", "Panel")
BindTheme(optBtn, "TextColor3", "TextPrimary")
​Connect(optBtn.MouseEnter, function()
if State.Settings.HoverAnimation then
SafeTween(optBtn, 0.12, { BackgroundColor3 = GetEffectiveAccent() }, tostring(optBtn) .. "_h")
end
end)
Connect(optBtn.MouseLeave, function()
SafeTween(optBtn, 0.12, { BackgroundColor3 = GetTheme().Panel }, tostring(optBtn) .. "_h")
end)
Connect(optBtn.Activated, function()
PlaySound("Click")
setValue(optName, false)
setExpanded(false)
end)
end
​if options.SettingKey then
RegisterSettingControl(options.SettingKey, function(val)
if type(val) == "string" then
selected = val
selText.Text = val
end
end)
end
​Connect(trigger.Activated, function()
PlaySound("Click")
setExpanded(not expanded)
end)
​return wrapper, setValue
end
​-- Component: CreateTextInput
local function CreateTextInput(parent: Instance, options: {
Title: string,
Placeholder: string?,
Default: string?,
MaxLength: number?,
Validate: ((string) -> (boolean, string?))?,
SettingKey: string?,
LayoutOrder: number?,
Callback: ((string) -> ())?,
}): (Frame, (string) -> ())
local theme = GetTheme()
local maxLen = options.MaxLength or 32
​local wrapper = Instance.new("Frame")
wrapper.Name = "TextInput_" .. options.Title:gsub("%s+", "")
wrapper.Size = UDim2.new(1, 0, 0, 56)
wrapper.AutomaticSize = Enum.AutomaticSize.Y
wrapper.BackgroundTransparency = 1
wrapper.LayoutOrder = options.LayoutOrder or 10
wrapper.Parent = parent
​local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 4)
layout.Parent = wrapper
​local lbl = Instance.new("TextLabel")
lbl.Name = "Label"
lbl.Size = UDim2.new(1, 0, 0, 16)
lbl.BackgroundTransparency = 1
lbl.Font = CONFIG.Fonts.Medium
lbl.Text = options.Title
lbl.TextSize = 12
lbl.TextColor3 = theme.TextSecondary
lbl.TextXAlignment = Enum.TextXAlignment.Left
lbl.LayoutOrder = 1
lbl.Parent = wrapper
BindTheme(lbl, "TextColor3", "TextSecondary")
​local box = Instance.new("TextBox")
box.Name = "InputBox"
box.Size = UDim2.new(1, 0, 0, 34)
box.BackgroundColor3 = theme.BackgroundSecondary
box.Font = CONFIG.Fonts.Body
box.Text = options.Default or ""
box.PlaceholderText = options.Placeholder or ""
box.TextSize = 13
box.TextColor3 = theme.TextPrimary
box.PlaceholderColor3 = theme.TextMuted
box.TextXAlignment = Enum.TextXAlignment.Left
box.ClearTextOnFocus = false
box.BorderSizePixel = 0
box.LayoutOrder = 2
box.Parent = wrapper
AddCorner(box, 4)
local boxStroke = AddStroke(box, theme.Border, 1, 0.25)
BindTheme(box, "BackgroundColor3", "BackgroundSecondary")
BindTheme(box, "TextColor3", "TextPrimary")
BindTheme(box, "PlaceholderColor3", "TextMuted")
BindTheme(boxStroke, "Color", "Border")
​local boxPad = Instance.new("UIPadding")
boxPad.PaddingLeft = UDim.new(0, 10)
boxPad.PaddingRight = UDim.new(0, 10)
boxPad.Parent = box
​local errLbl = Instance.new("TextLabel")
errLbl.Name = "ErrorLabel"
errLbl.Size = UDim2.new(1, 0, 0, 0)
errLbl.AutomaticSize = Enum.AutomaticSize.Y
errLbl.Visible = false
errLbl.BackgroundTransparency = 1
errLbl.Font = CONFIG.Fonts.Mono
errLbl.TextSize = 11
errLbl.TextColor3 = SEMANTIC_COLORS.Error
errLbl.TextXAlignment = Enum.TextXAlignment.Left
errLbl.TextWrapped = true
errLbl.LayoutOrder = 3
errLbl.Parent = wrapper
​Connect(box.Focused, function()
SafeTween(boxStroke, 0.14, { Color = GetEffectiveAccentBright(), Transparency = 0 }, tostring(box) .. "_focus")
end)
​Connect(box.FocusLost, function()
local raw = box.Text
if #raw > maxLen then
raw = string.sub(raw, 1, maxLen)
box.Text = raw
end
​if options.Validate then
local valid, msg = options.Validate(raw)
if not valid then
errLbl.Text = msg or "Invalid input."
errLbl.Visible = true
SafeTween(boxStroke, 0.14, { Color = SEMANTIC_COLORS.Error, Transparency = 0 }, tostring(box) .. "_focus")
return
end
end
​errLbl.Visible = false
SafeTween(boxStroke, 0.14, { Color = GetTheme().Border, Transparency = 0.25 }, tostring(box) .. "_focus")
if options.SettingKey then
BroadcastSetting(options.SettingKey, raw)
end
if options.Callback then
local ok, err = pcall(options.Callback, raw)
if not ok then
warn("[CYBERCORE UI] TextInput callback error (" .. options.Title .. "): " .. tostring(err))
end
end
end)
​local function setText(v: string)
box.Text = string.sub(v, 1, maxLen)
errLbl.Visible = false
end
​if options.SettingKey then
RegisterSettingControl(options.SettingKey, function(val)
if type(val) == "string" and box.Text ~= val then
box.Text = val
end
end)
end
​return wrapper, setText
end
​-- Component: CreateKeybindDisplay
local function CreateKeybindDisplay(parent: Instance, options: {
Title: string,
Description: string?,
DefaultKey: string,
LayoutOrder: number?,
Callback: ((string) -> ())?,
}): (Frame, TextButton)
local theme = GetTheme()
​local row = Instance.new("Frame")
row.Name = "Keybind_" .. options.Title:gsub("%s+", "")
row.Size = UDim2.new(1, 0, 0, options.Description and 48 or 38)
row.AutomaticSize = Enum.AutomaticSize.Y
row.BackgroundColor3 = theme.PanelElevated
row.BackgroundTransparency = 0.35
row.BorderSizePixel = 0
row.LayoutOrder = options.LayoutOrder or 10
row.Parent = parent
AddCorner(row, 4)
local st = AddStroke(row, theme.Border, 1, 0.45)
BindTheme(row, "BackgroundColor3", "PanelElevated")
BindTheme(st, "Color", "Border")
​local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.Parent = row
​local textCol = Instance.new("Frame")
textCol.Size = UDim2.new(1, -110, 0, 0)
textCol.AutomaticSize = Enum.AutomaticSize.Y
textCol.BackgroundTransparency = 1
textCol.Parent = row
​local tl = Instance.new("UIListLayout")
tl.Padding = UDim.new(0, 2)
tl.Parent = textCol
​local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, 0, 0, 16)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Medium
titleLbl.Text = options.Title
titleLbl.TextSize = 13
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = textCol
BindTheme(titleLbl, "TextColor3", "TextPrimary")
​if options.Description then
local descLbl = Instance.new("TextLabel")
descLbl.Size = UDim2.new(1, 0, 0, 0)
descLbl.AutomaticSize = Enum.AutomaticSize.Y
descLbl.BackgroundTransparency = 1
descLbl.Font = CONFIG.Fonts.Body
descLbl.Text = options.Description
descLbl.TextSize = 11
descLbl.TextColor3 = theme.TextSecondary
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextWrapped = true
descLbl.Parent = textCol
BindTheme(descLbl, "TextColor3", "TextSecondary")
end
​local keyBtn = Instance.new("TextButton")
keyBtn.Name = "KeyButton"
keyBtn.Size = UDim2.fromOffset(100, 26)
keyBtn.Position = UDim2.new(1, 0, 0.5, 0)
keyBtn.AnchorPoint = Vector2.new(1, 0.5)
keyBtn.BackgroundColor3 = theme.BackgroundSecondary
keyBtn.AutoButtonColor = false
keyBtn.Font = CONFIG.Fonts.Mono
keyBtn.Text = "[ " .. options.DefaultKey .. " ]"
keyBtn.TextSize = 11
keyBtn.TextColor3 = GetEffectiveAccentBright()
keyBtn.BorderSizePixel = 0
keyBtn.Parent = row
AddCorner(keyBtn, 3)
local kStroke = AddStroke(keyBtn, theme.BorderActive, 1, 0.25)
BindTheme(keyBtn, "BackgroundColor3", "BackgroundSecondary")
BindTheme(keyBtn, "TextColor3", "AccentBright")
BindTheme(kStroke, "Color", "BorderActive")
​Connect(keyBtn.Activated, function()
if State.IsDestroyed then return end
PlaySound("Click")
State.ListeningForKeybind = true
keyBtn.Text = "[ PRESS KEY ]"
end)
​RegisterSettingControl("ToggleKey", function(val)
if type(val) == "string" then
keyBtn.Text = "[ " .. val .. " ]"
end
end)
​return row, keyBtn
end
​-- Component: CreateNotification
CreateNotification = function(options: { Title: string, Message: string, Type: string?, Duration: number? })
if State.IsDestroyed or not UI.NotificationHolder then
return
end
​-- Cap simultaneous notifications
while #ActiveNotifications >= CONFIG.MaxNotifications do
local oldest = table.remove(ActiveNotifications, 1)
if oldest and oldest.Parent then
oldest:Destroy()
end
end
​local theme = GetTheme()
local notifType = options.Type or "Info"
local accentColor = if notifType == "Success" then SEMANTIC_COLORS.Success
elseif notifType == "Warning" then SEMANTIC_COLORS.Warning
elseif notifType == "Error" then SEMANTIC_COLORS.Error
else GetEffectiveAccentBright()
​local card = Instance.new("Frame")
card.Name = "Notification"
card.Size = UDim2.new(1, 0, 0, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = theme.PanelElevated
card.BackgroundTransparency = 1
card.BorderSizePixel = 0
card.Parent = UI.NotificationHolder
AddCorner(card, 4)
local st = AddStroke(card, accentColor, 1, 0.35)
​local bar = Instance.new("Frame")
bar.Name = "AccentStrip"
bar.Size = UDim2.new(0, 3, 1, -8)
bar.Position = UDim2.fromOffset(4, 4)
bar.BackgroundColor3 = accentColor
bar.BorderSizePixel = 0
bar.Parent = card
​local inner = Instance.new("Frame")
inner.Size = UDim2.new(1, -18, 0, 0)
inner.Position = UDim2.fromOffset(14, 0)
inner.AutomaticSize = Enum.AutomaticSize.Y
inner.BackgroundTransparency = 1
inner.Parent = card
​local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)
pad.Parent = inner
​local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 2)
list.Parent = inner
​local tLbl = Instance.new("TextLabel")
tLbl.Size = UDim2.new(1, 0, 0, 15)
tLbl.BackgroundTransparency = 1
tLbl.Font = CONFIG.Fonts.Title
tLbl.Text = string.upper(options.Title)
tLbl.TextSize = 11
tLbl.TextColor3 = accentColor
tLbl.TextXAlignment = Enum.TextXAlignment.Left
tLbl.Parent = inner
​local mLbl = Instance.new("TextLabel")
mLbl.Size = UDim2.new(1, 0, 0, 0)
mLbl.AutomaticSize = Enum.AutomaticSize.Y
mLbl.BackgroundTransparency = 1
mLbl.Font = CONFIG.Fonts.Body
mLbl.Text = options.Message
mLbl.TextSize = 12
mLbl.TextColor3 = theme.TextPrimary
mLbl.TextXAlignment = Enum.TextXAlignment.Left
mLbl.TextWrapped = true
mLbl.Parent = inner
​table.insert(ActiveNotifications, card)
SafeTween(card, 0.18, { BackgroundTransparency = 0.06 }, tostring(card) .. "_in")
​local duration = math.clamp(options.Duration or 3.2, 1.2, 10)
task.delay(duration, function()
if State.IsDestroyed or not card or not card.Parent then
return
end
SafeTween(card, 0.18, { BackgroundTransparency = 1 }, tostring(card) .. "_out")
SafeTween(st, 0.18, { Transparency = 1 }, tostring(st) .. "_out")
task.delay(0.20, function()
local idx = table.find(ActiveNotifications, card)
if idx then
table.remove(ActiveNotifications, idx)
end
if card and card.Parent then
card:Destroy()
end
end)
end)
end
​-- ============================================================================
-- 6. STRUCTURAL SHELL COMPONENTS (WINDOW, TOPBAR, SIDEBAR, PAGE)
-- ============================================================================
​-- Component: CreateWindow
local function CreateWindow(): (ScreenGui, Frame)
local theme = GetTheme()
​local screenGui = Instance.new("ScreenGui")
screenGui.Name = EXISTING_GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = false
screenGui.Parent = PlayerGui
UI.ScreenGui = screenGui
​-- Ensure external destruction triggers Cleanup
Connect(screenGui.Destroying, function()
if not State.IsDestroyed then
Cleanup()
end
end)
​InitSounds(screenGui)
​local mainWindow = Instance.new("Frame")
mainWindow.Name = "MainWindow"
mainWindow.Size = UDim2.fromOffset(CONFIG.BaseWindowSize.X, CONFIG.BaseWindowSize.Y)
mainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
mainWindow.Position = UDim2.fromScale(0.5, 0.5)
mainWindow.BackgroundColor3 = theme.Background
mainWindow.BackgroundTransparency = GetPanelTransparency()
mainWindow.BorderSizePixel = 0
mainWindow.ClipsDescendants = true
mainWindow.Parent = screenGui
UI.MainWindow = mainWindow
​AddCorner(mainWindow, 5)
local mainStroke = AddStroke(mainWindow, theme.BorderActive, 1.2, GetBorderTransparency())
UI.MainStroke = mainStroke
​-- Subtle local outer glow container (no excessive blur)
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(320, 380)
sizeConstraint.MaxSize = Vector2.new(1100, 740)
sizeConstraint.Parent = mainWindow
​local uiScale = Instance.new("UIScale")
uiScale.Name = "WindowScale"
uiScale.Scale = 1
uiScale.Parent = mainWindow
UI.WindowScale = uiScale
​BindTheme(mainWindow, "BackgroundColor3", "Background")
BindTheme(mainStroke, "Color", "BorderActive")
​AddCornerBrackets(mainWindow)
​-- Lightweight CRT Scanline Overlay (static thin lines, zero per-frame loop, Active = false)
local scanlineLayer = Instance.new("Frame")
scanlineLayer.Name = "ScanlineOverlay"
scanlineLayer.Size = UDim2.fromScale(1, 1)
scanlineLayer.BackgroundTransparency = 1
scanlineLayer.ZIndex = 20
scanlineLayer.Active = false
scanlineLayer.Visible = State.Settings.ScanlineOverlay
scanlineLayer.Parent = mainWindow
UI.ScanlineLayer = scanlineLayer
​-- Create 24 faint horizontal CRT scan bands (very low cost, fixed pool)
for i = 0, 23 do
local band = Instance.new("Frame")
band.Name = "Scan_" .. i
band.Size = UDim2.new(1, 0, 0, 1)
band.Position = UDim2.new(0, 0, i / 24, 0)
band.BackgroundColor3 = Color3.fromRGB(160, 210, 255)
band.BackgroundTransparency = 0.955
band.BorderSizePixel = 0
band.Active = false
band.ZIndex = 20
band.Parent = scanlineLayer
end
​-- Lightweight Static Noise Overlay (subtle industrial grain grid, zero per-frame loop)
local noiseLayer = Instance.new("Frame")
noiseLayer.Name = "BackgroundNoiseOverlay"
noiseLayer.Size = UDim2.fromScale(1, 1)
noiseLayer.BackgroundTransparency = 1
noiseLayer.ZIndex = 19
noiseLayer.Active = false
noiseLayer.Visible = State.Settings.BackgroundNoise
noiseLayer.Parent = mainWindow
UI.NoiseLayer = noiseLayer
​local noiseGrad = Instance.new("UIGradient")
noiseGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 40, 75)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(5, 8, 16)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 35, 68)),
})
noiseGrad.Rotation = 35
noiseGrad.Parent = noiseLayer
​-- Subtle static ambient film tint inside noiseLayer
local film = Instance.new("Frame")
film.Size = UDim2.fromScale(1, 1)
film.BackgroundColor3 = Color3.fromRGB(110, 160, 220)
film.BackgroundTransparency = 0.96
film.BorderSizePixel = 0
film.Active = false
film.Parent = noiseLayer
​-- Notification holder (bottom-right of screen, outside MainWindow so always visible)
local notifHolder = Instance.new("Frame")
notifHolder.Name = "NotificationHolder"
notifHolder.Size = UDim2.fromOffset(300, 320)
notifHolder.Position = UDim2.new(1, -16, 1, -16)
notifHolder.AnchorPoint = Vector2.new(1, 1)
notifHolder.BackgroundTransparency = 1
notifHolder.ZIndex = 30
notifHolder.Parent = screenGui
UI.NotificationHolder = notifHolder
​local notifList = Instance.new("UIListLayout")
notifList.SortOrder = Enum.SortOrder.LayoutOrder
notifList.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifList.Padding = UDim.new(0, 8)
notifList.Parent = notifHolder
​-- Floating Restore Pill (visible when minimized or closed; touch-accessible)
local restorePill = Instance.new("TextButton")
restorePill.Name = "RestoreCyberCorePill"
restorePill.Size = UDim2.fromOffset(146, 36)
restorePill.Position = UDim2.new(0, 16, 0, 16)
restorePill.BackgroundColor3 = theme.Panel
restorePill.AutoButtonColor = false
restorePill.Font = CONFIG.Fonts.Mono
restorePill.Text = "[ S ] CYBERCORE"
restorePill.TextSize = 12
restorePill.TextColor3 = GetEffectiveAccentBright()
restorePill.Visible = false
restorePill.ZIndex = 25
restorePill.Parent = screenGui
AddCorner(restorePill, 4)
local pillStroke = AddStroke(restorePill, theme.BorderActive, 1.2, 0.15)
BindTheme(restorePill, "BackgroundColor3", "Panel")
BindTheme(restorePill, "TextColor3", "AccentBright")
BindTheme(pillStroke, "Color", "BorderActive")
UI.RestorePill = restorePill
​return screenGui, mainWindow
end
​-- Helper to clamp window position inside viewport
local function ClampWindowPosition(pos: UDim2): UDim2
if not UI.MainWindow then return pos end
local cam = workspace.CurrentCamera
local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
local scale = if UI.WindowScale then UI.WindowScale.Scale else 1
local halfW = (UI.MainWindow.AbsoluteSize.X * 0.5)
local halfH = (UI.MainWindow.AbsoluteSize.Y * 0.5)
if halfW <= 0 then
halfW = (CONFIG.BaseWindowSize.X * scale) * 0.5
halfH = (CONFIG.BaseWindowSize.Y * scale) * 0.5
end
​local px = pos.X.Scale * vp.X + pos.X.Offset
local py = pos.Y.Scale * vp.Y + pos.Y.Offset
local minX = math.min(vp.X * 0.5, math.max(60, halfW * 0.35))
local maxX = math.max(minX, vp.X - minX)
local minY = math.min(vp.Y * 0.5, math.max(40, halfH * 0.35))
local maxY = math.max(minY, vp.Y - minY)
local clampedX = math.clamp(px, minX, maxX)
local clampedY = math.clamp(py, minY, maxY)
return UDim2.fromOffset(clampedX, clampedY)
end
​-- Set window visibility / minimize state cleanly
local function SetWindowOpen(open: boolean)
if State.IsDestroyed or not UI.MainWindow or not UI.RestorePill then
return
end
State.IsOpen = open
if open then
State.IsMinimized = false
UI.RestorePill.Visible = false
UI.MainWindow.Visible = true
PlaySound("Open")
if State.Settings.EnableAnimations and not State.Settings.ReducedMotion and UI.WindowScale then
local targetScale = UI.WindowScale.Scale
UI.WindowScale.Scale = math.max(0.4, targetScale * 0.94)
SafeTween(UI.WindowScale, 0.22, { Scale = targetScale }, "window_open", Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end
else
PlaySound("Close")
UI.MainWindow.Visible = false
UI.RestorePill.Visible = true
end
end
​local function SetWindowMinimized(minimized: boolean)
if State.IsDestroyed or not UI.MainWindow or not UI.RestorePill then
return
end
State.IsMinimized = minimized
if minimized then
PlaySound("Close")
UI.MainWindow.Visible = false
UI.RestorePill.Visible = true
LogActivity("Interface minimized")
else
SetWindowOpen(true)
LogActivity("Interface restored")
end
end
​-- Component: CreateTopBar
local function CreateTopBar(parent: Frame): Frame
local theme = GetTheme()
​local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, CONFIG.TopBarHeight)
topBar.BackgroundColor3 = theme.BackgroundSecondary
topBar.BorderSizePixel = 0
topBar.ZIndex = 5
topBar.Parent = parent
UI.TopBar = topBar
BindTheme(topBar, "BackgroundColor3", "BackgroundSecondary")
​local bottomLine = Instance.new("Frame")
bottomLine.Name = "TopBarDivider"
bottomLine.Size = UDim2.new(1, 0, 0, 1)
bottomLine.Position = UDim2.new(0, 0, 1, -1)
bottomLine.BackgroundColor3 = theme.Border
bottomLine.BorderSizePixel = 0
bottomLine.Parent = topBar
BindTheme(bottomLine, "BackgroundColor3", "Border")
​-- Left cluster: Mobile menu button + Brand monogram + Title + Version
local leftCluster = Instance.new("Frame")
leftCluster.Name = "Brand"
leftCluster.Size = UDim2.new(0.55, 0, 1, 0)
leftCluster.BackgroundTransparency = 1
leftCluster.Parent = topBar
​local lPad = Instance.new("UIPadding")
lPad.PaddingLeft = UDim.new(0, 12)
lPad.Parent = leftCluster
​local lLayout = Instance.new("UIListLayout")
lLayout.FillDirection = Enum.FillDirection.Horizontal
lLayout.VerticalAlignment = Enum.VerticalAlignment.Center
lLayout.Padding = UDim.new(0, 8)
lLayout.Parent = leftCluster
​-- Sidebar toggle button (especially useful on narrow screens)
local menuBtn = Instance.new("TextButton")
menuBtn.Name = "SidebarToggleButton"
menuBtn.Size = UDim2.fromOffset(28, 28)
menuBtn.BackgroundColor3 = theme.PanelElevated
menuBtn.AutoButtonColor = false
menuBtn.Font = CONFIG.Fonts.Mono
menuBtn.Text = "="
menuBtn.TextSize = 15
menuBtn.TextColor3 = theme.TextPrimary
menuBtn.BorderSizePixel = 0
menuBtn.Parent = leftCluster
AddCorner(menuBtn, 3)
local mStroke = AddStroke(menuBtn, theme.Border, 1, 0.3)
BindTheme(menuBtn, "BackgroundColor3", "PanelElevated")
BindTheme(menuBtn, "TextColor3", "TextPrimary")
BindTheme(mStroke, "Color", "Border")
UI.SidebarToggleBtn = menuBtn
​Connect(menuBtn.Activated, function()
PlaySound("Click")
BroadcastSetting("ShowSidebar", not State.Settings.ShowSidebar)
ApplyResponsiveLayout()
LogActivity(if State.Settings.ShowSidebar then "Sidebar shown" else "Sidebar hidden")
end)
​-- Monogram badge
local mono = Instance.new("TextLabel")
mono.Name = "Monogram"
mono.Size = UDim2.fromOffset(26, 26)
mono.BackgroundColor3 = GetEffectiveAccent()
mono.Font = CONFIG.Fonts.Title
mono.Text = CONFIG.ShortMonogram
mono.TextSize = 14
mono.TextColor3 = Color3.fromRGB(245, 250, 255)
mono.Parent = leftCluster
AddCorner(mono, 3)
BindTheme(mono, "BackgroundColor3", "Accent")
​local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "ProjectTitle"
titleLbl.Size = UDim2.new(0, 0, 0, 20)
titleLbl.AutomaticSize = Enum.AutomaticSize.X
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Title
titleLbl.Text = State.Settings.WindowTitle
titleLbl.TextSize = 13
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.Parent = leftCluster
BindTheme(titleLbl, "TextColor3", "TextPrimary")
UI.TitleLabel = titleLbl
​local verBadge = Instance.new("TextLabel")
verBadge.Name = "Version"
verBadge.Size = UDim2.fromOffset(48, 18)
verBadge.BackgroundColor3 = theme.Panel
verBadge.Font = CONFIG.Fonts.Mono
verBadge.Text = CONFIG.Version
verBadge.TextSize = 10
verBadge.TextColor3 = theme.TextSecondary
verBadge.Parent = leftCluster
AddCorner(verBadge, 3)
local vStroke = AddStroke(verBadge, theme.Border, 1, 0.35)
BindTheme(verBadge, "BackgroundColor3", "Panel")
BindTheme(verBadge, "TextColor3", "TextSecondary")
BindTheme(vStroke, "Color", "Border")
​-- Right cluster: SystemStatus + Clock + Minimize + Close
local rightCluster = Instance.new("Frame")
rightCluster.Name = "WindowControls"
rightCluster.Size = UDim2.new(0.45, 0, 1, 0)
rightCluster.Position = UDim2.new(1, 0, 0, 0)
rightCluster.AnchorPoint = Vector2.new(1, 0)
rightCluster.BackgroundTransparency = 1
rightCluster.Parent = topBar
​local rPad = Instance.new("UIPadding")
rPad.PaddingRight = UDim.new(0, 10)
rPad.Parent = rightCluster
​local rLayout = Instance.new("UIListLayout")
rLayout.FillDirection = Enum.FillDirection.Horizontal
rLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
rLayout.VerticalAlignment = Enum.VerticalAlignment.Center
rLayout.Padding = UDim.new(0, 8)
rLayout.Parent = rightCluster
​-- Neutral System Status Pill
local statusPill = Instance.new("Frame")
statusPill.Name = "SystemStatus"
statusPill.Size = UDim2.fromOffset(88, 22)
statusPill.BackgroundColor3 = theme.Panel
statusPill.BorderSizePixel = 0
statusPill.LayoutOrder = 1
statusPill.Parent = rightCluster
AddCorner(statusPill, 3)
local spStroke = AddStroke(statusPill, theme.Border, 1, 0.3)
BindTheme(statusPill, "BackgroundColor3", "Panel")
BindTheme(spStroke, "Color", "Border")
​local statusDot = Instance.new("Frame")
statusDot.Name = "StatusDot"
statusDot.Size = UDim2.fromOffset(6, 6)
statusDot.Position = UDim2.new(0, 8, 0.5, 0)
statusDot.AnchorPoint = Vector2.new(0, 0.5)
statusDot.BackgroundColor3 = SEMANTIC_COLORS.Success
statusDot.BorderSizePixel = 0
statusDot.Parent = statusPill
AddCorner(statusDot, 3)
​local statusTxt = Instance.new("TextLabel")
statusTxt.Size = UDim2.new(1, -20, 1, 0)
statusTxt.Position = UDim2.fromOffset(18, 0)
statusTxt.BackgroundTransparency = 1
statusTxt.Font = CONFIG.Fonts.Mono
statusTxt.Text = CONFIG.StatusText
statusTxt.TextSize = 10
statusTxt.TextColor3 = theme.TextPrimary
statusTxt.TextXAlignment = Enum.TextXAlignment.Left
statusTxt.Parent = statusPill
BindTheme(statusTxt, "TextColor3", "TextPrimary")
​-- Digital Clock
local clockLbl = Instance.new("TextLabel")
clockLbl.Name = "ClockDisplay"
clockLbl.Size = UDim2.fromOffset(64, 22)
clockLbl.BackgroundColor3 = theme.Panel
clockLbl.Font = CONFIG.Fonts.Mono
clockLbl.Text = GetFormattedTime()
clockLbl.TextSize = 11
clockLbl.TextColor3 = theme.TextSecondary
clockLbl.LayoutOrder = 2
clockLbl.Parent = rightCluster
AddCorner(clockLbl, 3)
local cStroke = AddStroke(clockLbl, theme.Border, 1, 0.35)
BindTheme(clockLbl, "BackgroundColor3", "Panel")
BindTheme(clockLbl, "TextColor3", "TextSecondary")
BindTheme(cStroke, "Color", "Border")
UI.ClockLabel = clockLbl
​-- Minimize button
local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeButton"
minBtn.Size = UDim2.fromOffset(28, 26)
minBtn.BackgroundColor3 = theme.PanelElevated
minBtn.AutoButtonColor = false
minBtn.Font = CONFIG.Fonts.Title
minBtn.Text = "_"
minBtn.TextSize = 13
minBtn.TextColor3 = theme.TextPrimary
minBtn.BorderSizePixel = 0
minBtn.LayoutOrder = 3
minBtn.Parent = rightCluster
AddCorner(minBtn, 3)
local minStroke = AddStroke(minBtn, theme.Border, 1, 0.3)
BindTheme(minBtn, "BackgroundColor3", "PanelElevated")
BindTheme(minBtn, "TextColor3", "TextPrimary")
BindTheme(minStroke, "Color", "Border")
​Connect(minBtn.Activated, function()
SetWindowMinimized(true)
end)
​-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.fromOffset(28, 26)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 18, 22)
closeBtn.AutoButtonColor = false
closeBtn.Font = CONFIG.Fonts.Title
closeBtn.Text = "X"
closeBtn.TextSize = 12
closeBtn.TextColor3 = SEMANTIC_COLORS.Error
closeBtn.BorderSizePixel = 0
closeBtn.LayoutOrder = 4
closeBtn.Parent = rightCluster
AddCorner(closeBtn, 3)
AddStroke(closeBtn, SEMANTIC_COLORS.Error, 1, 0.45)
​Connect(closeBtn.Activated, function()
SetWindowOpen(false)
LogActivity("Interface closed")
end)
​-- Window Dragging (Mouse + Touch, safe against TextBox focus & ScrollingFrames)
local dragging = false
local dragStart = Vector2.zero
local startPos = UDim2.new()
local dragInput: InputObject? = nil
​Connect(topBar.InputBegan, function(input: InputObject)
if State.IsDestroyed or UserInputService:GetFocusedTextBox() then
return
end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
dragInput = input
dragStart = Vector2.new(input.Position.X, input.Position.Y)
if UI.MainWindow then
local absCenter = UI.MainWindow.AbsolutePosition + UI.MainWindow.AbsoluteSize * 0.5
startPos = UDim2.fromOffset(absCenter.X, absCenter.Y)
end
end
end)
​Connect(UserInputService.InputChanged, function(input: InputObject)
if State.IsDestroyed or not dragging or not UI.MainWindow then
return
end
if input.UserInputType == Enum.UserInputType.MouseMovement or (dragInput and input == dragInput) then
local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
local target = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
UI.MainWindow.Position = ClampWindowPosition(target)
end
end)
​Connect(UserInputService.InputEnded, function(input: InputObject)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
dragInput = nil
end
end)
​return topBar
end
​-- Component: CreateSidebar
local NAV_ITEMS = {
{ Id = "DASHBOARD", Icon = "01", Title = "DASHBOARD", Desc = "Status & quick actions" },
{ Id = "VISUALS", Icon = "02", Title = "VISUALS", Desc = "Glow, CRT & opacity" },
{ Id = "ANIMATIONS", Icon = "03", Title = "ANIMATIONS", Desc = "Motion & transitions" },
{ Id = "AUDIO", Icon = "04", Title = "AUDIO", Desc = "UI feedback sounds" },
{ Id = "INTERFACE", Icon = "05", Title = "INTERFACE", Desc = "Scale, layout & keys" },
{ Id = "THEME", Icon = "06", Title = "THEME", Desc = "Color core presets" },
{ Id = "CONFIG", Icon = "07", Title = "CONFIG", Desc = "Save & load settings" },
{ Id = "ABOUT", Icon = "08", Title = "ABOUT", Desc = "Version & project info" },
}
​local function CreateSidebar(parent: Frame): Frame
local theme = GetTheme()
​local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, CONFIG.SidebarWidth, 1, -(CONFIG.TopBarHeight + CONFIG.StatusBarHeight))
sidebar.Position = UDim2.fromOffset(0, CONFIG.TopBarHeight)
sidebar.BackgroundColor3 = theme.BackgroundSecondary
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 4
sidebar.Parent = parent
UI.Sidebar = sidebar
BindTheme(sidebar, "BackgroundColor3", "BackgroundSecondary")
​local rightBorder = Instance.new("Frame")
rightBorder.Name = "SidebarBorder"
rightBorder.Size = UDim2.new(0, 1, 1, 0)
rightBorder.Position = UDim2.new(1, -1, 0, 0)
rightBorder.BackgroundColor3 = theme.Border
rightBorder.BorderSizePixel = 0
rightBorder.Parent = sidebar
BindTheme(rightBorder, "BackgroundColor3", "Border")
​-- Navigation scroll container
local navScroll = Instance.new("ScrollingFrame")
navScroll.Name = "Navigation"
navScroll.Size = UDim2.new(1, -2, 1, -66)
navScroll.BackgroundTransparency = 1
navScroll.BorderSizePixel = 0
navScroll.ScrollBarThickness = 3
navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
navScroll.Parent = sidebar
​local navPad = Instance.new("UIPadding")
navPad.PaddingTop = UDim.new(0, 10)
navPad.PaddingBottom = UDim.new(0, 10)
navPad.PaddingLeft = UDim.new(0, 10)
navPad.PaddingRight = UDim.new(0, 10)
navPad.Parent = navScroll
​local navList = Instance.new("UIListLayout")
navList.SortOrder = Enum.SortOrder.LayoutOrder
navList.Padding = UDim.new(0, 5)
navList.Parent = navScroll
​for idx, item in ipairs(NAV_ITEMS) do
local btn = Instance.new("TextButton")
btn.Name = "Nav_" .. item.Id
btn.Size = UDim2.new(1, 0, 0, 44)
btn.BackgroundColor3 = theme.Panel
btn.BackgroundTransparency = 0.65
btn.AutoButtonColor = false
btn.Text = ""
btn.BorderSizePixel = 0
btn.LayoutOrder = idx
btn.Parent = navScroll
AddCorner(btn, 4)
​local stroke = AddStroke(btn, theme.Border, 1, 0.75)
​local indicator = Instance.new("Frame")
indicator.Name = "ActiveIndicator"
indicator.Size = UDim2.new(0, 3, 1, -10)
indicator.Position = UDim2.fromOffset(0, 5)
indicator.BackgroundColor3 = GetEffectiveAccentBright()
indicator.BackgroundTransparency = 1
indicator.BorderSizePixel = 0
indicator.Parent = btn
AddCorner(indicator, 2)
​local iconLbl = Instance.new("TextLabel")
iconLbl.Name = "Icon"
iconLbl.Size = UDim2.fromOffset(26, 26)
iconLbl.Position = UDim2.new(0, 10, 0.5, 0)
iconLbl.AnchorPoint = Vector2.new(0, 0.5)
iconLbl.BackgroundColor3 = theme.PanelElevated
iconLbl.Font = CONFIG.Fonts.Mono
iconLbl.Text = item.Icon
iconLbl.TextSize = 11
iconLbl.TextColor3 = theme.TextSecondary
iconLbl.Parent = btn
AddCorner(iconLbl, 3)
​local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(1, -48, 0, 16)
titleLbl.Position = UDim2.fromOffset(44, 7)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = CONFIG.Fonts.Title
titleLbl.Text = item.Title
titleLbl.TextSize = 12
titleLbl.TextColor3 = theme.TextSecondary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = btn
​local descLbl = Instance.new("TextLabel")
descLbl.Name = "Description"
descLbl.Size = UDim2.new(1, -48, 0, 13)
descLbl.Position = UDim2.fromOffset(44, 24)
descLbl.BackgroundTransparency = 1
descLbl.Font = CONFIG.Fonts.Body
descLbl.Text = item.Desc
descLbl.TextSize = 10
descLbl.TextColor3 = theme.TextMuted
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.Parent = btn
​UI.NavButtons[item.Id] = {
Button = btn,
Indicator = indicator,
Title = titleLbl,
Desc = descLbl,
Icon = iconLbl,
Stroke = stroke,
}
​Connect(btn.MouseEnter, function()
if State.IsDestroyed or State.CurrentPage == item.Id then return end
PlaySound("Hover")
if State.Settings.HoverAnimation then
SafeTween(btn, 0.14, { BackgroundTransparency = 0.25 }, tostring(btn) .. "_bg")
SafeTween(titleLbl, 0.14, { TextColor3 = GetTheme().TextPrimary }, tostring(btn) .. "_txt")
end
end)
​Connect(btn.MouseLeave, function()
if State.IsDestroyed or State.CurrentPage == item.Id then return end
SafeTween(btn, 0.15, { BackgroundTransparency = 0.65 }, tostring(btn) .. "_bg")
SafeTween(titleLbl, 0.15, { TextColor3 = GetTheme().TextSecondary }, tostring(btn) .. "_txt")
end)
​Connect(btn.Activated, function()
if State.IsDestroyed then return end
PlaySound("Click")
SwitchPage(item.Id)
end)
end
​-- Profile Area at bottom of Sidebar
local profileArea = Instance.new("Frame")
profileArea.Name = "ProfileArea"
profileArea.Size = UDim2.new(1, -1, 0, 62)
profileArea.Position = UDim2.new(0, 0, 1, -62)
profileArea.BackgroundColor3 = theme.Panel
profileArea.BorderSizePixel = 0
profileArea.Parent = sidebar
BindTheme(profileArea, "BackgroundColor3", "Panel")
​local pTopLine = Instance.new("Frame")
pTopLine.Size = UDim2.new(1, 0, 0, 1)
pTopLine.BackgroundColor3 = theme.Border
pTopLine.BorderSizePixel = 0
pTopLine.Parent = profileArea
BindTheme(pTopLine, "BackgroundColor3", "Border")
​local avatar = Instance.new("ImageLabel")
avatar.Name = "PlayerAvatar"
avatar.Size = UDim2.fromOffset(36, 36)
avatar.Position = UDim2.new(0, 12, 0.5, 0)
avatar.AnchorPoint = Vector2.new(0, 0.5)
avatar.BackgroundColor3 = theme.PanelElevated
avatar.BorderSizePixel = 0
avatar.Parent = profileArea
AddCorner(avatar, 4)
local avStroke = AddStroke(avatar, theme.BorderActive, 1, 0.35)
BindTheme(avatar, "BackgroundColor3", "PanelElevated")
BindTheme(avStroke, "Color", "BorderActive")
​-- Safe async avatar load
task.spawn(function()
local ok, thumb = pcall(function()
return Players:GetUserThumbnailAsync(
LocalPlayer.UserId,
Enum.ThumbnailType.HeadShot,
Enum.ThumbnailSize.Size100x100
)
end)
if ok and thumb and not State.IsDestroyed and avatar.Parent then
avatar.Image = thumb
end
end)
​local displayLbl = Instance.new("TextLabel")
displayLbl.Name = "DisplayName"
displayLbl.Size = UDim2.new(1, -94, 0, 16)
displayLbl.Position = UDim2.fromOffset(56, 13)
displayLbl.BackgroundTransparency = 1
displayLbl.Font = CONFIG.Fonts.Title
displayLbl.Text = LocalPlayer.DisplayName
displayLbl.TextSize = 12
displayLbl.TextColor3 = theme.TextPrimary
displayLbl.TextXAlignment = Enum.TextXAlignment.Left
displayLbl.TextTruncate = Enum.TextTruncate.AtEnd
displayLbl.Parent = profileArea
BindTheme(displayLbl, "TextColor3", "TextPrimary")
​local handleLbl = Instance.new("TextLabel")
handleLbl.Name = "Username"
handleLbl.Size = UDim2.new(1, -94, 0, 14)
handleLbl.Position = UDim2.fromOffset(56, 31)
handleLbl.BackgroundTransparency = 1
handleLbl.Font = CONFIG.Fonts.Mono
handleLbl.Text = "@" .. LocalPlayer.Name
handleLbl.TextSize = 10
handleLbl.TextColor3 = theme.TextMuted
handleLbl.TextXAlignment = Enum.TextXAlignment.Left
handleLbl.TextTruncate = Enum.TextTruncate.AtEnd
handleLbl.Parent = profileArea
BindTheme(handleLbl, "TextColor3", "TextMuted")
​local gearBtn = Instance.new("TextButton")
gearBtn.Name = "QuickInterfaceBtn"
gearBtn.Size = UDim2.fromOffset(26, 26)
gearBtn.Position = UDim2.new(1, -12, 0.5, 0)
gearBtn.AnchorPoint = Vector2.new(1, 0.5)
gearBtn.BackgroundColor3 = theme.PanelElevated
gearBtn.AutoButtonColor = false
gearBtn.Font = CONFIG.Fonts.Mono
gearBtn.Text = "CFG"
gearBtn.TextSize = 9
gearBtn.TextColor3 = theme.TextSecondary
gearBtn.BorderSizePixel = 0
gearBtn.Parent = profileArea
AddCorner(gearBtn, 3)
local gStroke = AddStroke(gearBtn, theme.Border, 1, 0.35)
BindTheme(gearBtn, "BackgroundColor3", "PanelElevated")
BindTheme(gearBtn, "TextColor3", "TextSecondary")
BindTheme(gStroke, "Color", "Border")
​Connect(gearBtn.Activated, function()
PlaySound("Click")
SwitchPage("INTERFACE")
end)
​return sidebar
end
​-- Component: CreatePage
local function CreatePage(parent: Frame, options: { Id: string, Code: string, Title: string }): ScrollingFrame
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Page_" .. options.Id
scroll.Size = UDim2.fromScale(1, 1)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = GetEffectiveAccent()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Visible = false
scroll.Parent = parent
BindTheme(scroll, "ScrollBarImageColor3", "Accent")
​local pad = Instance.new("UIPadding")
pad.Name = "PagePadding"
pad.PaddingTop = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 18)
pad.PaddingLeft = UDim.new(0, 16)
pad.PaddingRight = UDim.new(0, 16)
pad.Parent = scroll
​local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 12)
list.Parent = scroll
​UI.Pages[options.Id] = {
Frame = scroll,
GridLayouts = {},
PaddingList = { pad },
Code = options.Code,
Title = options.Title,
}
​return scroll
end
​-- Helper to create a responsive 2-column grid container inside a page
local function CreateResponsiveGrid(pageId: string, parent: Instance, layoutOrder: number, cellHeight: number?): Frame
local gridFrame = Instance.new("Frame")
gridFrame.Name = "GridContainer_" .. layoutOrder
gridFrame.Size = UDim2.new(1, 0, 0, 0)
gridFrame.AutomaticSize = Enum.AutomaticSize.Y
gridFrame.BackgroundTransparency = 1
gridFrame.LayoutOrder = layoutOrder
gridFrame.Parent = parent
​local grid = Instance.new("UIGridLayout")
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.CellPadding = UDim2.fromOffset(10, 10)
grid.CellSize = UDim2.new(0.5, -5, 0, cellHeight or 108)
grid.Parent = gridFrame
​if UI.Pages[pageId] then
table.insert(UI.Pages[pageId].GridLayouts, grid)
end
​return gridFrame
end
​-- ============================================================================
-- 7. THEME & PAGE SWITCHING ENGINE
-- ============================================================================
​ApplyTheme = function(themeKey: string)
local theme = CONFIG.Themes[themeKey]
if not theme then
warn("[CYBERCORE UI] Unknown theme: " .. tostring(themeKey))
return
end
​State.Settings.Theme = themeKey
local accent = GetEffectiveAccent()
local accentBright = GetEffectiveAccentBright()
​for _, binding in ipairs(ThemeBindings) do
local inst = binding.Instance
if inst and inst.Parent then
if binding.CustomFn then
pcall(binding.CustomFn, theme)
else
local colorVal: Color3? = nil
if binding.Role == "Accent" then
colorVal = accent
elseif binding.Role == "AccentBright" then
colorVal = accentBright
elseif binding.Role == "BorderActive" then
colorVal = AdjustColorBrightness(theme.BorderActive, State.Settings.AccentBrightness)
else
colorVal = (theme :: any)[binding.Role]
end
if colorVal then
pcall(function()
(inst :: any)[binding.Property] = colorVal
end)
end
end
end
end
​-- Update NavButtons to match new palette
for id, nav in pairs(UI.NavButtons) do
local isActive = (id == State.CurrentPage)
nav.Button.BackgroundColor3 = if isActive then theme.PanelElevated else theme.Panel
nav.Button.BackgroundTransparency = if isActive then 0.05 else 0.65
nav.Stroke.Color = if isActive then accent else theme.Border
nav.Stroke.Transparency = if isActive then 0.15 else 0.75
nav.Indicator.BackgroundColor3 = accentBright
nav.Indicator.BackgroundTransparency = if isActive then 0 else 1
nav.Icon.BackgroundColor3 = if isActive then accent else theme.PanelElevated
nav.Icon.TextColor3 = if isActive then Color3.fromRGB(245, 250, 255) else theme.TextSecondary
nav.Title.TextColor3 = if isActive then theme.TextPrimary else theme.TextSecondary
nav.Desc.TextColor3 = theme.TextMuted
end
​-- Update Theme Preview Cards
for key, cardRef in pairs(UI.ThemeCards) do
local selected = (key == themeKey)
cardRef.Badge.Text = if selected then "ACTIVE" else "READY"
cardRef.Badge.TextColor3 = if selected then SEMANTIC_COLORS.Success else theme.TextMuted
cardRef.Stroke.Color = if selected then accentBright else theme.Border
cardRef.Stroke.Thickness = if selected then 1.6 else 1
end
​if UI.StatusBarTheme then
UI.StatusBarTheme.Text = "THEME: " .. theme.Name
end
if UI.DashThemeVal then
UI.DashThemeVal.Text = theme.Name
end
​ApplyVisualSettings()
end
​SwitchPage = function(pageId: string)
if State.IsDestroyed or not UI.Pages[pageId] then
return
end
​local prevPage = State.CurrentPage
State.CurrentPage = pageId
local theme = GetTheme()
local accent = GetEffectiveAccent()
local accentBright = GetEffectiveAccentBright()
​-- Update sidebar active visuals smoothly
for id, nav in pairs(UI.NavButtons) do
local isActive = (id == pageId)
SafeTween(nav.Button, 0.16, {
BackgroundColor3 = if isActive then theme.PanelElevated else theme.Panel,
BackgroundTransparency = if isActive then 0.05 else 0.65,
}, tostring(nav.Button) .. "_nav")
SafeTween(nav.Stroke, 0.16, {
Color = if isActive then accent else theme.Border,
Transparency = if isActive then 0.15 else 0.75,
}, tostring(nav.Stroke) .. "_nav")
SafeTween(nav.Indicator, 0.16, {
BackgroundTransparency = if isActive then 0 else 1,
}, tostring(nav.Indicator) .. "_nav")
SafeTween(nav.Icon, 0.16, {
BackgroundColor3 = if isActive then accent else theme.PanelElevated,
TextColor3 = if isActive then Color3.fromRGB(245, 250, 255) else theme.TextSecondary,
}, tostring(nav.Icon) .. "_nav")
SafeTween(nav.Title, 0.16, {
TextColor3 = if isActive then theme.TextPrimary else theme.TextSecondary,
}, tostring(nav.Title) .. "_nav")
end
​-- Switch visible page
for id, pageData in pairs(UI.Pages) do
pageData.Frame.Visible = (id == pageId)
end
​local activePage = UI.Pages[pageId]
if UI.PageHeaderCode then
UI.PageHeaderCode.Text = "SYS // " .. activePage.Code
end
if UI.PageHeaderTitle then
UI.PageHeaderTitle.Text = activePage.Title
end
​-- Smooth page entry transition (position nudge only, no overlap)
if State.Settings.PageTransition and State.Settings.EnableAnimations and not State.Settings.ReducedMotion and prevPage ~= pageId then
activePage.Frame.Position = UDim2.fromOffset(0, 10)
SafeTween(activePage.Frame, 0.18, { Position = UDim2.fromOffset(0, 0) }, "page_transition", Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
else
activePage.Frame.Position = UDim2.fromOffset(0, 0)
end
​-- Auto-hide sidebar on compact mobile viewports after picking a page
if State.IsCompactViewport and State.Settings.ShowSidebar then
BroadcastSetting("ShowSidebar", false)
ApplyResponsiveLayout()
end
end
​-- ============================================================================
-- 8. VISUAL, COMPACT & RESPONSIVE LAYOUT CONTROLLERS
-- ============================================================================
​ApplyVisualSettings = function()
if State.IsDestroyed then return end
local s = State.Settings
local panelAlpha = GetPanelTransparency()
local borderAlpha = GetBorderTransparency()
​if UI.MainWindow then
SafeTween(UI.MainWindow, 0.15, { BackgroundTransparency = panelAlpha }, "main_alpha")
end
​if UI.MainStroke then
local glowThickness = if s.InterfaceGlow then 1.6 else 1.0
local glowColor = if s.InterfaceGlow then GetEffectiveAccentBright() else GetTheme().Border
SafeTween(UI.MainStroke, 0.16, {
Thickness = glowThickness,
Color = glowColor,
Transparency = borderAlpha,
}, "main_stroke")
end
​if UI.ScanlineLayer then
UI.ScanlineLayer.Visible = s.ScanlineOverlay
end
​if UI.NoiseLayer then
UI.NoiseLayer.Visible = s.BackgroundNoise
end
​-- Update all card panel transparencies & strokes
for , binding in ipairs(ThemeBindings) do
local inst = binding.Instance
if inst and inst.Parent then
if binding.Role == "Panel" and inst:IsA("Frame") and inst.Name:sub(1, 5) == "Card" then
inst.BackgroundTransparency = panelAlpha
elseif binding.Role == "Border" and inst:IsA("UIStroke") then
inst.Transparency = borderAlpha
end
end
end
​-- Compact layout spacing adjustments
local padPx = if s.CompactMode then 8 else 14
for _, pageData in pairs(UI.Pages) do
for _, pad in ipairs(pageData.PaddingList) do
if pad and pad.Parent then
pad.PaddingTop = UDim.new(0, padPx)
pad.PaddingLeft = UDim.new(0, padPx)
pad.PaddingRight = UDim.new(0, padPx)
end
end
end
end
​ApplyResponsiveLayout = function()
if State.IsDestroyed or not UI.MainWindow or not UI.WindowScale then
return
end
​local cam = workspace.CurrentCamera
local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
local isNarrow = vp.X < 780
State.IsCompactViewport = isNarrow
​-- Compute base fit scale so the window never overflows any screen (1920x1080, 1366x768, tablets, phones)
local fitW = (vp.X - 24) / CONFIG.BaseWindowSize.X
local fitH = (vp.Y - 24) / CONFIG.BaseWindowSize.Y
local autoScale = math.min(1, fitW, fitH)
local userScale = math.clamp(State.Settings.UIScale / 100, 0.70, 1.30)
local finalScale = math.clamp(autoScale * userScale, 0.48, 1.25)
​-- Ensure scaled window still stays inside viewport
local maxScaleW = (vp.X - 16) / CONFIG.BaseWindowSize.X
local maxScaleH = (vp.Y - 16) / CONFIG.BaseWindowSize.Y
finalScale = math.min(finalScale, math.max(0.45, math.min(maxScaleW, maxScaleH)))
​UI.WindowScale.Scale = finalScale
​local showSidebar = State.Settings.ShowSidebar
local showStatus = State.Settings.ShowStatusBar
local statusH = if showStatus then CONFIG.StatusBarHeight else 0
​if UI.StatusBar then
UI.StatusBar.Visible = showStatus
end
​if UI.Sidebar then
UI.Sidebar.Visible = showSidebar
UI.Sidebar.Size = UDim2.new(0, CONFIG.SidebarWidth, 1, -(CONFIG.TopBarHeight + statusH))
end
​if UI.ContentArea then
local leftOffset = if showSidebar then CONFIG.SidebarWidth else 0
UI.ContentArea.Position = UDim2.fromOffset(leftOffset, CONFIG.TopBarHeight)
UI.ContentArea.Size = UDim2.new(1, -leftOffset, 1, -(CONFIG.TopBarHeight + statusH))
end
​-- Switch 2-column grids to 1 column on narrow screens
for _, pageData in pairs(UI.Pages) do
for _, grid in ipairs(pageData.GridLayouts) do
if grid and grid.Parent then
local h = grid.CellSize.Y.Offset
if isNarrow then
grid.CellSize = UDim2.new(1, 0, 0, h)
else
grid.CellSize = UDim2.new(0.5, -5, 0, h)
end
end
end
end
​UI.MainWindow.Position = ClampWindowPosition(UI.MainWindow.Position)
end
​-- ============================================================================
-- 9. DASHBOARD LIVE UPDATERS
-- ============================================================================
​RefreshDashboardStats = function()
if State.IsDestroyed then return end
local s = State.Settings
local activeCount = 0
local trackedToggles = {
s.InterfaceGlow,
s.ScanlineOverlay,
s.BackgroundNoise,
s.CompactMode,
s.EnableAnimations,
s.HoverAnimation,
s.PageTransition,
s.ButtonPressFeedback,
s.GlowPulse,
s.EnableSounds,
}
for _, enabled in ipairs(trackedToggles) do
if enabled then
activeCount += 1
end
end
​if UI.DashStatusVal then
UI.DashStatusVal.Text = CONFIG.StatusText
end
if UI.DashThemeVal then
UI.DashThemeVal.Text = GetTheme().Name
end
if UI.DashModulesVal then
UI.DashModulesVal.Text = string.format("%d / %d", activeCount, #trackedToggles)
end
end
​RefreshActivityUI = function()
if State.IsDestroyed or not UI.ActivityListFrame then
return
end
​for _, child in ipairs(UI.ActivityListFrame:GetChildren()) do
if child:IsA("TextLabel") then
child:Destroy()
end
end
​local theme = GetTheme()
if #State.ActivityLog == 0 then
local empty = Instance.new("TextLabel")
empty.Name = "EmptyActivity"
empty.Size = UDim2.new(1, 0, 0, 22)
empty.BackgroundTransparency = 1
empty.Font = CONFIG.Fonts.Mono
empty.Text = ">> " .. CONFIG.Strings.EmptyActivity
empty.TextSize = 11
empty.TextColor3 = theme.TextMuted
empty.TextXAlignment = Enum.TextXAlignment.Left
empty.TextWrapped = true
empty.Parent = UI.ActivityListFrame
return
end
​for i, entry in ipairs(State.ActivityLog) do
local line = Instance.new("TextLabel")
line.Name = "Activity_" .. i
line.Size = UDim2.new(1, 0, 0, 18)
line.BackgroundTransparency = 1
line.Font = CONFIG.Fonts.Mono
line.Text = string.format("[%s] >> %s", entry.Time, entry.Text)
line.TextSize = 11
line.TextColor3 = if i == 1 then theme.TextPrimary else theme.TextSecondary
line.TextXAlignment = Enum.TextXAlignment.Left
line.TextTruncate = Enum.TextTruncate.AtEnd
line.LayoutOrder = i
line.Parent = UI.ActivityListFrame
end
end
​-- ============================================================================
-- 10. CONFIG SAVE / LOAD / RESET ENGINE (SAFE WHITELIST)
-- ============================================================================
​local function ExportSanitizedSettings(): { [string]: any }
local s = State.Settings
return {
InterfaceGlow = s.InterfaceGlow == true,
ScanlineOverlay = s.ScanlineOverlay == true,
BackgroundNoise = s.BackgroundNoise == true,
PanelTransparency = math.clamp(tonumber(s.PanelTransparency) or 6, 0, 30),
BorderIntensity = math.clamp(tonumber(s.BorderIntensity) or 75, 0, 100),
AccentBrightness = math.clamp(tonumber(s.AccentBrightness) or 100, 0, 100),
CompactMode = s.CompactMode == true,
EnableAnimations = s.EnableAnimations == true,
ReducedMotion = s.ReducedMotion == true,
HoverAnimation = s.HoverAnimation == true,
PageTransition = s.PageTransition == true,
ButtonPressFeedback = s.ButtonPressFeedback == true,
GlowPulse = s.GlowPulse == true,
AnimationSpeed = math.clamp(tonumber(s.AnimationSpeed) or 1.0, 0.5, 2.0),
EnableSounds = s.EnableSounds == true,
SoundVolume = math.clamp(tonumber(s.SoundVolume) or 50, 0, 100),
SelectedSoundSlot = tostring(s.SelectedSoundSlot or "Click"),
UIScale = math.clamp(tonumber(s.UIScale) or 100, 70, 130),
ShowSidebar = s.ShowSidebar == true,
ShowStatusBar = s.ShowStatusBar == true,
ToggleKey = tostring(s.ToggleKey or "RightShift"),
WindowTitle = string.sub(tostring(s.WindowTitle or CONFIG.AppName), 1, 28),
Theme = if CONFIG.Themes[s.Theme] then s.Theme else "DEEP_CYBER",
ConfigProfile = string.sub(tostring(s.ConfigProfile or "default"), 1, 24),
}
end
​local function ApplySettingsTable(tbl: { [string]: any })
local defaults = GetDefaultSettings()
for k, defaultVal in pairs(defaults) do
local incoming = tbl[k]
if incoming ~= nil and typeof(incoming) == typeof(defaultVal) then
BroadcastSetting(k, incoming)
else
BroadcastSetting(k, defaultVal)
end
end
​if UI.TitleLabel then
UI.TitleLabel.Text = State.Settings.WindowTitle
end
ApplyTheme(State.Settings.Theme)
ApplyVisualSettings()
ApplyResponsiveLayout()
RefreshDashboardStats()
end
​local function SetConfigStatus(msg: string, statusType: string)
if not UI.ConfigStatusLabel then return end
UI.ConfigStatusLabel.Text = "[" .. GetFormattedTime() .. "] " .. msg
if statusType == "Success" then
UI.ConfigStatusLabel.TextColor3 = SEMANTIC_COLORS.Success
elseif statusType == "Warning" then
UI.ConfigStatusLabel.TextColor3 = SEMANTIC_COLORS.Warning
elseif statusType == "Error" then
UI.ConfigStatusLabel.TextColor3 = SEMANTIC_COLORS.Error
else
UI.ConfigStatusLabel.TextColor3 = GetTheme().TextSecondary
end
end
​local function SaveConfiguration()
local now = os.clock()
if now - State.LastConfigOpTime < 2.0 then
SetConfigStatus("Rate limited: wait 2 seconds between config operations.", "Warning")
return
end
State.LastConfigOpTime = now
​local payload = ExportSanitizedSettings()
State.LocalSavedSnapshot = payload
​local remote = ReplicatedStorage:FindFirstChild(CONFIG.RemoteName)
if remote and remote:IsA("RemoteFunction") then
local ok, success, errMsg = pcall(function()
return remote:InvokeServer("Save", State.Settings.ConfigProfile, payload)
end)
if ok and success then
SetConfigStatus("Saved profile '" .. State.Settings.ConfigProfile .. "' to DataStore.", "Success")
CreateNotification({ Title = "CONFIG SAVED", Message = "Settings persisted via server DataStore.", Type = "Success" })
LogActivity("Config saved to DataStore")
else
SetConfigStatus("Server save failed: " .. tostring(errMsg or success) .. " (stored locally for session).", "Warning")
CreateNotification({ Title = "LOCAL SNAPSHOT SAVED", Message = "Server DataStore unavailable; kept in local session.", Type = "Warning" })
LogActivity("Config saved locally (server fallback)")
end
else
SetConfigStatus("Saved locally for this session. Add CyberCore_ConfigServer for DataStore persistence.", "Success")
CreateNotification({ Title = "SESSION CONFIG SAVED", Message = "Stored locally. Add ServerScript for cross-session saving.", Type = "Info" })
LogActivity("Config snapshot saved (local session)")
end
end
​local function LoadConfiguration()
local now = os.clock()
if now - State.LastConfigOpTime < 2.0 then
SetConfigStatus("Rate limited: wait 2 seconds between config operations.", "Warning")
return
end
State.LastConfigOpTime = now
​local remote = ReplicatedStorage:FindFirstChild(CONFIG.RemoteName)
if remote and remote:IsA("RemoteFunction") then
local ok, success, dataOrErr = pcall(function()
return remote:InvokeServer("Load", State.Settings.ConfigProfile)
end)
if ok and success and type(dataOrErr) == "table" then
ApplySettingsTable(dataOrErr)
SetConfigStatus("Loaded profile '" .. State.Settings.ConfigProfile .. "' from DataStore.", "Success")
CreateNotification({ Title = "CONFIG LOADED", Message = "Settings restored from server DataStore.", Type = "Success" })
LogActivity("Config loaded from DataStore")
return
elseif ok and not success then
SetConfigStatus("Server load returned: " .. tostring(dataOrErr), "Warning")
else
SetConfigStatus("Server load error: " .. tostring(success), "Error")
end
end
​if State.LocalSavedSnapshot then
ApplySettingsTable(State.LocalSavedSnapshot)
SetConfigStatus("Restored local session snapshot.", "Success")
CreateNotification({ Title = "SESSION CONFIG LOADED", Message = "Restored settings from local snapshot.", Type = "Success" })
LogActivity("Config loaded from local snapshot")
else
SetConfigStatus("No saved snapshot found. Save settings first or configure ServerScript.", "Warning")
CreateNotification({ Title = "NO CONFIG FOUND", Message = "Save a snapshot before loading.", Type = "Warning" })
end
end
​local function ResetAllDefaults()
ApplySettingsTable(GetDefaultSettings())
if UI.MainWindow then
UI.MainWindow.Position = UDim2.fromScale(0.5, 0.5)
end
SetConfigStatus("All interface settings restored to factory defaults.", "Info")
CreateNotification({ Title = "DEFAULTS RESTORED", Message = "Interface reset to CyberCore defaults.", Type = "Info" })
LogActivity("Reset all settings to defaults")
end
​-- ============================================================================
-- 11. BUILD ALL 8 PAGES
-- ============================================================================
​local function BuildPages(pageContainer: Frame)
-- ------------------------------------------------------------------------
-- PAGE 1: DASHBOARD
-- ------------------------------------------------------------------------
local pDash = CreatePage(pageContainer, { Id = "DASHBOARD", Code = "01", Title = "DASHBOARD" })
CreateSection(pDash, {
Code = "01",
Title = CONFIG.Strings.DashboardTitle,
Description = CONFIG.Strings.DashboardDesc,
LayoutOrder = 1,
})
​local statGrid = CreateResponsiveGrid("DASHBOARD", pDash, 2, 76)
local function makeStatCard(title: string, initVal: string, order: number, isAccent: boolean?): TextLabel
local _, inner = CreateCard(statGrid, { Title = title, LayoutOrder = order, MinHeight = 72 })
local valLbl = Instance.new("TextLabel")
valLbl.Name = "MetricValue"
valLbl.Size = UDim2.new(1, 0, 0, 24)
valLbl.BackgroundTransparency = 1
valLbl.Font = CONFIG.Fonts.Mono
valLbl.Text = initVal
valLbl.TextSize = 16
valLbl.TextColor3 = if isAccent then GetEffectiveAccentBright() else SEMANTIC_COLORS.Success
valLbl.TextXAlignment = Enum.TextXAlignment.Left
valLbl.LayoutOrder = 5
valLbl.Parent = inner
if isAccent then
BindTheme(valLbl, "TextColor3", "AccentBright")
end
return valLbl
end
​UI.DashStatusVal = makeStatCard("UI STATUS", CONFIG.StatusText, 1, false)
UI.DashThemeVal = makeStatCard("CURRENT THEME", GetTheme().Name, 2, true)
UI.DashModulesVal = makeStatCard("ACTIVE MODULES", "0 / 10", 3, true)
UI.DashSessionVal = makeStatCard("SESSION", "00:00", 4, true)
​local _, quickInner = CreateCard(pDash, {
Title = "QUICK SETTINGS",
Subtitle = "Immediate access to core usability and comfort controls.",
LayoutOrder = 3,
})
​CreateToggle(quickInner, {
Title = "Compact Mode",
Description = "Tighten card and page spacing for denser layouts.",
Default = State.Settings.CompactMode,
SettingKey = "CompactMode",
LayoutOrder = 10,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Compact Mode: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(quickInner, {
Title = "Reduced Motion",
Description = "Disable decorative transitions while keeping clear state feedback.",
Default = State.Settings.ReducedMotion,
SettingKey = "ReducedMotion",
LayoutOrder = 11,
Callback = function(v)
LogActivity("Reduced Motion: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(quickInner, {
Title = "UI Sounds",
Description = "Toggle interface audio feedback across buttons and controls.",
Default = State.Settings.EnableSounds,
SettingKey = "EnableSounds",
LayoutOrder = 12,
Callback = function(v)
LogActivity("UI Sounds: " .. (if v then "ON" else "OFF"))
end,
})
​CreateButton(quickInner, {
Text = "Reset Interface",
Variant = "Danger",
LayoutOrder = 13,
Callback = function()
ResetAllDefaults()
end,
})
​local _, actInner = CreateCard(pDash, {
Title = "RECENT ACTIVITY",
Subtitle = "Last " .. tostring(CONFIG.MaxActivityItems) .. " local UI events.",
LayoutOrder = 4,
})
​local actListFrame = Instance.new("Frame")
actListFrame.Name = "ActivityList"
actListFrame.Size = UDim2.new(1, 0, 0, 0)
actListFrame.AutomaticSize = Enum.AutomaticSize.Y
actListFrame.BackgroundTransparency = 1
actListFrame.LayoutOrder = 10
actListFrame.Parent = actInner
​local actLayout = Instance.new("UIListLayout")
actLayout.SortOrder = Enum.SortOrder.LayoutOrder
actLayout.Padding = UDim.new(0, 3)
actLayout.Parent = actListFrame
UI.ActivityListFrame = actListFrame
​-- ------------------------------------------------------------------------
-- PAGE 2: VISUALS
-- ------------------------------------------------------------------------
local pVis = CreatePage(pageContainer, { Id = "VISUALS", Code = "02", Title = "VISUALS" })
CreateSection(pVis, {
Code = "02",
Title = "VISUAL SURFACE & CRT EFFECTS",
Description = "Tune restrained industrial glow, CRT scanlines, opacity, and border contrast.",
LayoutOrder = 1,
})
​local _, visEffects = CreateCard(pVis, {
Title = "ATMOSPHERE & OVERLAYS",
Subtitle = "Lightweight effects that never block text or input.",
LayoutOrder = 2,
})
​CreateToggle(visEffects, {
Title = "Interface Glow",
Description = "Highlight window borders and active controls with local accent luminance.",
Default = State.Settings.InterfaceGlow,
SettingKey = "InterfaceGlow",
LayoutOrder = 10,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Interface Glow: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(visEffects, {
Title = "Scanline Overlay",
Description = "Subtle horizontal CRT scanline bands across the terminal chassis.",
Default = State.Settings.ScanlineOverlay,
SettingKey = "ScanlineOverlay",
LayoutOrder = 11,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Scanline Overlay: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(visEffects, {
Title = "Background Noise",
Description = "Static low-intensity industrial film tint (zero per-frame cost).",
Default = State.Settings.BackgroundNoise,
SettingKey = "BackgroundNoise",
LayoutOrder = 12,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Background Noise: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(visEffects, {
Title = "Compact Layout",
Description = "Reduce internal padding without breaking responsive alignment.",
Default = State.Settings.CompactMode,
SettingKey = "CompactMode",
LayoutOrder = 13,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Compact Layout: " .. (if v then "ON" else "OFF"))
end,
})
​local _, visSliders = CreateCard(pVis, {
Title = "SURFACE CALIBRATION",
Subtitle = "Precision adjustments for transparency, border strength, and accent luminance.",
LayoutOrder = 3,
})
​CreateSlider(visSliders, {
Title = "Panel Transparency",
Description = "Adjust background opacity of the main chassis and cards (0-30%).",
Min = 0,
Max = 30,
Step = 1,
Default = State.Settings.PanelTransparency,
Suffix = "%",
SettingKey = "PanelTransparency",
LayoutOrder = 10,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Panel Transparency set to " .. v .. "%")
end,
})
​CreateSlider(visSliders, {
Title = "Border Intensity",
Description = "Control visibility and sharpness of structural panel borders.",
Min = 0,
Max = 100,
Step = 5,
Default = State.Settings.BorderIntensity,
Suffix = "%",
SettingKey = "BorderIntensity",
LayoutOrder = 11,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Border Intensity set to " .. v .. "%")
end,
})
​CreateSlider(visSliders, {
Title = "Accent Brightness",
Description = "Scale brightness of the active accent color across the UI.",
Min = 35,
Max = 100,
Step = 5,
Default = State.Settings.AccentBrightness,
Suffix = "%",
SettingKey = "AccentBrightness",
LayoutOrder = 12,
Callback = function(v)
ApplyTheme(State.Settings.Theme)
LogActivity("Accent Brightness set to " .. v .. "%")
end,
})
​-- ------------------------------------------------------------------------
-- PAGE 3: ANIMATIONS
-- ------------------------------------------------------------------------
local pAnim = CreatePage(pageContainer, { Id = "ANIMATIONS", Code = "03", Title = "ANIMATIONS" })
CreateSection(pAnim, {
Code = "03",
Title = "MOTION & TRANSITION CONTROL",
Description = "TweenService-driven transitions with safe cancellation and Reduced Motion support.",
LayoutOrder = 1,
})
​local _, animCard = CreateCard(pAnim, {
Title = "TRANSITION PIPELINE",
LayoutOrder = 2,
})
​CreateToggle(animCard, {
Title = "Enable UI Animations",
Description = "Master toggle for all smooth TweenService transitions.",
Default = State.Settings.EnableAnimations,
SettingKey = "EnableAnimations",
LayoutOrder = 10,
Callback = function(v)
LogActivity("UI Animations: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(animCard, {
Title = "Reduced Motion",
Description = "Suppress decorative movement while keeping crisp visual feedback.",
Default = State.Settings.ReducedMotion,
SettingKey = "ReducedMotion",
LayoutOrder = 11,
Callback = function(v)
LogActivity("Reduced Motion: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(animCard, {
Title = "Hover Animation",
Description = "Smooth color and border highlights when hovering controls.",
Default = State.Settings.HoverAnimation,
SettingKey = "HoverAnimation",
LayoutOrder = 12,
Callback = function(v)
LogActivity("Hover Animation: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(animCard, {
Title = "Page Transition",
Description = "Subtle vertical slide when switching navigation pages.",
Default = State.Settings.PageTransition,
SettingKey = "PageTransition",
LayoutOrder = 13,
Callback = function(v)
LogActivity("Page Transition: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(animCard, {
Title = "Button Press Feedback",
Description = "Tactile opacity response on button press and release.",
Default = State.Settings.ButtonPressFeedback,
SettingKey = "ButtonPressFeedback",
LayoutOrder = 14,
Callback = function(v)
LogActivity("Button Press Feedback: " .. (if v then "ON" else "OFF"))
end,
})
​CreateToggle(animCard, {
Title = "Glow Pulse",
Description = "Slow, restrained border luminance pulse (disabled under Reduced Motion).",
Default = State.Settings.GlowPulse,
SettingKey = "GlowPulse",
LayoutOrder = 15,
Callback = function(v)
LogActivity("Glow Pulse: " .. (if v then "ON" else "OFF"))
end,
})
​CreateSlider(animCard, {
Title = "Animation Speed",
Description = "Global multiplier for Tween durations (0.5x slower to 2.0x faster).",
Min = 0.5,
Max = 2.0,
Step = 0.1,
Default = State.Settings.AnimationSpeed,
Suffix = "x",
SettingKey = "AnimationSpeed",
LayoutOrder = 16,
Callback = function(v)
LogActivity(string.format("Animation Speed set to %.1fx", v))
end,
})
​-- ------------------------------------------------------------------------
-- PAGE 4: AUDIO
-- ------------------------------------------------------------------------
local pAudio = CreatePage(pageContainer, { Id = "AUDIO", Code = "04", Title = "AUDIO" })
CreateSection(pAudio, {
Code = "04",
Title = "INTERFACE SOUND SYSTEM",
Description = "Reusable Sound instances configured via CONFIG.SoundIds. Runs silently if IDs are empty.",
LayoutOrder = 1,
})
​local _, audioCard = CreateCard(pAudio, {
Title = "SOUND OUTPUT",
LayoutOrder = 2,
})
​CreateToggle(audioCard, {
Title = "Enable UI Sounds",
Description = "Allow click, hover, toggle, open, and close audio cues.",
Default = State.Settings.EnableSounds,
SettingKey = "EnableSounds",
LayoutOrder = 10,
Callback = function(v)
LogActivity("UI Sounds: " .. (if v then "ON" else "OFF"))
end,
})
​CreateSlider(audioCard, {
Title = "Volume",
Description = "Master output level for all UI Sound objects.",
Min = 0,
Max = 100,
Step = 5,
Default = State.Settings.SoundVolume,
Suffix = "%",
SettingKey = "SoundVolume",
LayoutOrder = 11,
Callback = function(v)
for _, snd in pairs(SoundObjects) do
snd.Volume = math.clamp(v / 100, 0, 1) * 0.5
end
LogActivity("Audio Volume set to " .. v .. "%")
end,
})
​CreateDropdown(audioCard, {
Title = "Preview Sound Slot",
Options = { "Click", "Hover", "Toggle", "Open", "Close" },
Default = State.Settings.SelectedSoundSlot,
SettingKey = "SelectedSoundSlot",
LayoutOrder = 12,
Callback = function(choice)
LogActivity("Selected audio preview slot: " .. choice)
end,
})
​CreateButton(audioCard, {
Text = "Test Sound",
Variant = "Primary",
LayoutOrder = 13,
Callback = function()
local slot = State.Settings.SelectedSoundSlot
local played = PlaySound(slot)
if played then
CreateNotification({ Title = "AUDIO TEST", Message = "Played slot: " .. slot, Type = "Success" })
else
CreateNotification({
Title = "NO SOUND ID SET",
Message = "Slot '" .. slot .. "' is empty or muted. Set CONFIG.SoundIds." .. slot .. " to a valid rbxassetid.",
Type = "Warning",
})
end
LogActivity("Tested audio slot: " .. slot)
end,
})
​-- ------------------------------------------------------------------------
-- PAGE 5: INTERFACE
-- ------------------------------------------------------------------------
local pIface = CreatePage(pageContainer, { Id = "INTERFACE", Code = "05", Title = "INTERFACE" })
CreateSection(pIface, {
Code = "05",
Title = "WINDOW & ERGONOMICS",
Description = "Scale via UIScale, toggle chrome panels, customize title and toggle keybind.",
LayoutOrder = 1,
})
​local _, ifaceCard = CreateCard(pIface, {
Title = "LAYOUT & CONTROLS",
LayoutOrder = 2,
})
​CreateSlider(ifaceCard, {
Title = "UI Scale",
Description = "Uniform UIScale multiplier clamped automatically to your screen.",
Min = 70,
Max = 130,
Step = 5,
Default = State.Settings.UIScale,
Suffix = "%",
SettingKey = "UIScale",
LayoutOrder = 10,
Callback = function(v)
ApplyResponsiveLayout()
LogActivity("UI Scale set to " .. v .. "%")
end,
})
​CreateToggle(ifaceCard, {
Title = "Show Sidebar",
Description = "Display or collapse the left navigation rail.",
Default = State.Settings.ShowSidebar,
SettingKey = "ShowSidebar",
LayoutOrder = 11,
Callback = function(v)
ApplyResponsiveLayout()
LogActivity("Sidebar: " .. (if v then "SHOWN" else "HIDDEN"))
end,
})
​CreateToggle(ifaceCard, {
Title = "Show Status Bar",
Description = "Toggle the bottom terminal telemetry bar.",
Default = State.Settings.ShowStatusBar,
SettingKey = "ShowStatusBar",
LayoutOrder = 12,
Callback = function(v)
ApplyResponsiveLayout()
LogActivity("Status Bar: " .. (if v then "SHOWN" else "HIDDEN"))
end,
})
​CreateToggle(ifaceCard, {
Title = "Compact Mode",
Description = "Tighter internal spacing across sections and cards.",
Default = State.Settings.CompactMode,
SettingKey = "CompactMode",
LayoutOrder = 13,
Callback = function(v)
ApplyVisualSettings()
LogActivity("Compact Mode: " .. (if v then "ON" else "OFF"))
end,
})
​local _, keyBtn = CreateKeybindDisplay(ifaceCard, {
Title = "Toggle Interface Keybind",
Description = "Click and press any key to rebind (ignored while typing in TextBox).",
DefaultKey = State.Settings.ToggleKey,
LayoutOrder = 14,
})
UI.KeybindButton = keyBtn
​CreateTextInput(ifaceCard, {
Title = "Window Header Title",
Placeholder = "Enter project title...",
Default = State.Settings.WindowTitle,
MaxLength = 28,
SettingKey = "WindowTitle",
LayoutOrder = 15,
Validate = function(txt)
if #txt < 2 then
return false, "Title must be at least 2 characters."
end
return true, nil
end,
Callback = function(txt)
if UI.TitleLabel then
UI.TitleLabel.Text = txt
end
LogActivity("Window title updated")
end,
})
​local _, winActions = CreateCard(pIface, {
Title = "WINDOW ACTIONS",
LayoutOrder = 3,
})
​local actionGrid = CreateResponsiveGrid("INTERFACE", winActions, 10, 38)
CreateButton(actionGrid, {
Text = "Reset Position",
LayoutOrder = 1,
Callback = function()
if UI.MainWindow then
SafeTween(UI.MainWindow, 0.2, { Position = UDim2.fromScale(0.5, 0.5) }, "win_reset_pos")
end
LogActivity("Window position centered")
end,
})
​CreateButton(actionGrid, {
Text = "Reset UI Settings",
LayoutOrder = 2,
Callback = function()
ResetAllDefaults()
end,
})
​CreateButton(actionGrid, {
Text = "Minimize Interface",
LayoutOrder = 3,
Callback = function()
SetWindowMinimized(true)
end,
})
​CreateButton(actionGrid, {
Text = "Close Interface",
Variant = "Danger",
LayoutOrder = 4,
Callback = function()
SetWindowOpen(false)
LogActivity("Interface closed")
end,
})
​-- ------------------------------------------------------------------------
-- PAGE 6: THEME
-- ------------------------------------------------------------------------
local pTheme = CreatePage(pageContainer, { Id = "THEME", Code = "06", Title = "THEME" })
CreateSection(pTheme, {
Code = "06",
Title = "COLOR CORE PRESETS",
Description = "Switch complete palettes dynamically while preserving text contrast and semantic colors.",
LayoutOrder = 1,
})
​local themeGrid = CreateResponsiveGrid("THEME", pTheme, 2, 138)
for i, key in ipairs(CONFIG.ThemeOrder) do
local pal = CONFIG.Themes[key]
local card = Instance.new("Frame")
card.Name = "ThemeCard_" .. key
card.BackgroundColor3 = pal.Panel
card.BorderSizePixel = 0
card.LayoutOrder = i
card.Parent = themeGrid
AddCorner(card, 4)
local st = AddStroke(card, pal.Border, 1, 0.15)
​local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 10)
pad.PaddingBottom = UDim.new(0, 10)
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 12)
pad.Parent = card
​local headRow = Instance.new("Frame")
headRow.Size = UDim2.new(1, 0, 0, 18)
headRow.BackgroundTransparency = 1
headRow.Parent = card
​local tName = Instance.new("TextLabel")
tName.Size = UDim2.new(1, -60, 1, 0)
tName.BackgroundTransparency = 1
tName.Font = CONFIG.Fonts.Title
tName.Text = pal.Name
tName.TextSize = 12
tName.TextColor3 = pal.TextPrimary
tName.TextXAlignment = Enum.TextXAlignment.Left
tName.Parent = headRow
​local badge = Instance.new("TextLabel")
badge.Name = "ActiveBadge"
badge.Size = UDim2.fromOffset(54, 16)
badge.Position = UDim2.new(1, 0, 0.5, 0)
badge.AnchorPoint = Vector2.new(1, 0.5)
badge.BackgroundTransparency = 1
badge.Font = CONFIG.Fonts.Mono
badge.Text = if key == State.Settings.Theme then "ACTIVE" else "READY"
badge.TextSize = 10
badge.TextColor3 = if key == State.Settings.Theme then SEMANTIC_COLORS.Success else pal.TextMuted
badge.TextXAlignment = Enum.TextXAlignment.Right
badge.Parent = headRow
​local tDesc = Instance.new("TextLabel")
tDesc.Size = UDim2.new(1, 0, 0, 28)
tDesc.Position = UDim2.fromOffset(0, 22)
tDesc.BackgroundTransparency = 1
tDesc.Font = CONFIG.Fonts.Body
tDesc.Text = pal.Description
tDesc.TextSize = 11
tDesc.TextColor3 = pal.TextSecondary
tDesc.TextXAlignment = Enum.TextXAlignment.Left
tDesc.TextWrapped = true
tDesc.Parent = card
​-- Swatch strip
local swatchRow = Instance.new("Frame")
swatchRow.Size = UDim2.new(1, 0, 0, 14)
swatchRow.Position = UDim2.fromOffset(0, 56)
swatchRow.BackgroundTransparency = 1
swatchRow.Parent = card
​local swList = Instance.new("UIListLayout")
swList.FillDirection = Enum.FillDirection.Horizontal
swList.Padding = UDim.new(0, 6)
swList.Parent = swatchRow
​local swatches = { pal.Background, pal.PanelElevated, pal.Accent, pal.AccentBright, pal.TextPrimary }
for sIdx, swCol in ipairs(swatches) do
local sw = Instance.new("Frame")
sw.Name = "Swatch_" .. sIdx
sw.Size = UDim2.fromOffset(22, 12)
sw.BackgroundColor3 = swCol
sw.BorderSizePixel = 0
sw.Parent = swatchRow
AddCorner(sw, 2)
AddStroke(sw, pal.Border, 1, 0.25)
end
​local applyBtn = Instance.new("TextButton")
applyBtn.Name = "ApplyThemeBtn"
applyBtn.Size = UDim2.new(1, 0, 0, 28)
applyBtn.Position = UDim2.new(0, 0, 1, -28)
applyBtn.BackgroundColor3 = pal.Accent
applyBtn.AutoButtonColor = false
applyBtn.Font = CONFIG.Fonts.Medium
applyBtn.Text = "Apply " .. pal.Name
applyBtn.TextSize = 12
applyBtn.TextColor3 = if key == "MONOCHROME" then Color3.fromRGB(12, 14, 18) else Color3.fromRGB(245, 250, 255)
applyBtn.BorderSizePixel = 0
applyBtn.Parent = card
AddCorner(applyBtn, 3)
​Connect(applyBtn.Activated, function()
PlaySound("Click")
ApplyTheme(key)
CreateNotification({ Title = "THEME APPLIED", Message = "Active theme: " .. pal.Name, Type = "Success" })
LogActivity("Theme switched to " .. pal.Name)
end)
​UI.ThemeCards[key] = {
Card = card,
Badge = badge,
Stroke = st,
}
end
​-- ------------------------------------------------------------------------
-- PAGE 7: CONFIG
-- ------------------------------------------------------------------------
local pCfg = CreatePage(pageContainer, { Id = "CONFIG", Code = "07", Title = "CONFIG" })
CreateSection(pCfg, {
Code = "07",
Title = "CONFIGURATION & PERSISTENCE",
Description = "Uses local session snapshots out of the box, or Roblox DataStoreService when CyberCore_ConfigServer is installed.",
LayoutOrder = 1,
})
​local _, cfgCard = CreateCard(pCfg, {
Title = "PROFILE MANAGEMENT",
LayoutOrder = 2,
})
​CreateTextInput(cfgCard, {
Title = "Profile Identifier",
Placeholder = "default",
Default = State.Settings.ConfigProfile,
MaxLength = 24,
SettingKey = "ConfigProfile",
LayoutOrder = 10,
Validate = function(txt)
if #txt < 1 or not string.match(txt, "^[%w_%-]+$") then
return false, "Use 1-24 alphanumeric characters, '_' or '-' only."
end
return true, nil
end,
Callback = function(txt)
LogActivity("Config profile set to '" .. txt .. "'")
end,
})
​local cfgBtnGrid = CreateResponsiveGrid("CONFIG", cfgCard, 11, 36)
CreateButton(cfgBtnGrid, {
Text = "Save Settings",
Variant = "Primary",
LayoutOrder = 1,
Callback = SaveConfiguration,
})
CreateButton(cfgBtnGrid, {
Text = "Load Settings",
LayoutOrder = 2,
Callback = LoadConfiguration,
})
​CreateButton(cfgCard, {
Text = "Reset Defaults",
Variant = "Danger",
LayoutOrder = 12,
Callback = ResetAllDefaults,
})
​CreateDivider(cfgCard, 13)
UI.ConfigStatusLabel = CreateStatusLabel(cfgCard, "Ready. Waiting for save/load operation.", "Info")
UI.ConfigStatusLabel.LayoutOrder = 14
​-- ------------------------------------------------------------------------
-- PAGE 8: ABOUT
-- ------------------------------------------------------------------------
local pAbout = CreatePage(pageContainer, { Id = "ABOUT", Code = "08", Title = "ABOUT" })
CreateSection(pAbout, {
Code = "08",
Title = "SYSTEM INFORMATION",
Description = CONFIG.Strings.AboutDesc,
LayoutOrder = 1,
})
​local _, aboutCard = CreateCard(pAbout, {
Title = CONFIG.AppName .. " " .. CONFIG.Version,
Subtitle = "Modular CyberCore Interface Architecture",
LayoutOrder = 2,
})
​local featuresText = table.concat({
"• Pure standard Roblox Luau LocalScript (zero external libraries)",
"• 5 switchable CyberCore color palettes with contrast preservation",
"• Responsive UIScale & mobile/touch layout adaptation",
"• TweenService transition pipeline with Reduced Motion support",
"• Whitelisted server DataStore persistence protocol (optional ServerScript)",
"• Centralized RBXScriptConnection & Tween cleanup lifecycle",
}, "\n")
​local featLbl = Instance.new("TextLabel")
featLbl.Size = UDim2.new(1, 0, 0, 0)
featLbl.AutomaticSize = Enum.AutomaticSize.Y
featLbl.BackgroundTransparency = 1
featLbl.Font = CONFIG.Fonts.Body
featLbl.Text = featuresText
featLbl.TextSize = 12
featLbl.TextColor3 = GetTheme().TextPrimary
featLbl.TextXAlignment = Enum.TextXAlignment.Left
featLbl.TextWrapped = true
featLbl.LayoutOrder = 10
featLbl.Parent = aboutCard
BindTheme(featLbl, "TextColor3", "TextPrimary")
​CreateDivider(aboutCard, 11)
​local noticeLbl = Instance.new("TextLabel")
noticeLbl.Size = UDim2.new(1, 0, 0, 0)
noticeLbl.AutomaticSize = Enum.AutomaticSize.Y
noticeLbl.BackgroundTransparency = 1
noticeLbl.Font = CONFIG.Fonts.Mono
noticeLbl.Text = CONFIG.Strings.LegalNotice
noticeLbl.TextSize = 11
noticeLbl.TextColor3 = SEMANTIC_COLORS.Warning
noticeLbl.TextXAlignment = Enum.TextXAlignment.Left
noticeLbl.TextWrapped = true
noticeLbl.LayoutOrder = 12
noticeLbl.Parent = aboutCard
​CreateButton(aboutCard, {
Text = "Show Keybind & Usage Summary",
Variant = "Secondary",
LayoutOrder = 13,
Callback = function()
CreateNotification({
Title = "CYBERCORE CONTROLS",
Message = "Toggle UI: [" .. State.Settings.ToggleKey .. "] | Drag header bar to move | Tap '=' to toggle sidebar.",
Type = "Info",
Duration = 4.5,
})
end,
})
end
​-- ============================================================================
-- 12. ASSEMBLE MAIN INTERFACE & LIFECYCLE
-- ============================================================================
​local function BuildInterface()
local _, mainWindow = CreateWindow()
local theme = GetTheme()
​CreateTopBar(mainWindow)
CreateSidebar(mainWindow)
​-- ContentArea
local contentArea = Instance.new("Frame")
contentArea.Name = "ContentArea"
contentArea.Size = UDim2.new(1, -CONFIG.SidebarWidth, 1, -(CONFIG.TopBarHeight + CONFIG.StatusBarHeight))
contentArea.Position = UDim2.fromOffset(CONFIG.SidebarWidth, CONFIG.TopBarHeight)
contentArea.BackgroundColor3 = theme.Background
contentArea.BackgroundTransparency = 0.25
contentArea.BorderSizePixel = 0
contentArea.ClipsDescendants = true
contentArea.Parent = mainWindow
UI.ContentArea = contentArea
BindTheme(contentArea, "BackgroundColor3", "Background")
​-- Page sub-header strip
local pageHeader = Instance.new("Frame")
pageHeader.Name = "PageHeader"
pageHeader.Size = UDim2.new(1, 0, 0, 34)
pageHeader.BackgroundColor3 = theme.BackgroundSecondary
pageHeader.BackgroundTransparency = 0.25
pageHeader.BorderSizePixel = 0
pageHeader.Parent = contentArea
BindTheme(pageHeader, "BackgroundColor3", "BackgroundSecondary")
​local phLine = Instance.new("Frame")
phLine.Size = UDim2.new(1, 0, 0, 1)
phLine.Position = UDim2.new(0, 0, 1, -1)
phLine.BackgroundColor3 = theme.Border
phLine.BorderSizePixel = 0
phLine.Parent = pageHeader
BindTheme(phLine, "BackgroundColor3", "Border")
​local phCode = Instance.new("TextLabel")
phCode.Name = "HeaderCode"
phCode.Size = UDim2.fromOffset(74, 34)
phCode.Position = UDim2.fromOffset(16, 0)
phCode.BackgroundTransparency = 1
phCode.Font = CONFIG.Fonts.Mono
phCode.Text = "SYS // 01"
phCode.TextSize = 11
phCode.TextColor3 = GetEffectiveAccentBright()
phCode.TextXAlignment = Enum.TextXAlignment.Left
phCode.Parent = pageHeader
BindTheme(phCode, "TextColor3", "AccentBright")
UI.PageHeaderCode = phCode
​local phTitle = Instance.new("TextLabel")
phTitle.Name = "HeaderTitle"
phTitle.Size = UDim2.new(1, -110, 1, 0)
phTitle.Position = UDim2.fromOffset(92, 0)
phTitle.BackgroundTransparency = 1
phTitle.Font = CONFIG.Fonts.Title
phTitle.Text = "DASHBOARD"
phTitle.TextSize = 12
phTitle.TextColor3 = theme.TextPrimary
phTitle.TextXAlignment = Enum.TextXAlignment.Left
phTitle.Parent = pageHeader
BindTheme(phTitle, "TextColor3", "TextPrimary")
UI.PageHeaderTitle = phTitle
​-- PageContainer
local pageContainer = Instance.new("Frame")
pageContainer.Name = "PageContainer"
pageContainer.Size = UDim2.new(1, 0, 1, -34)
pageContainer.Position = UDim2.fromOffset(0, 34)
pageContainer.BackgroundTransparency = 1
pageContainer.ClipsDescendants = true
pageContainer.Parent = contentArea
UI.PageContainer = pageContainer
​-- StatusBar
local statusBar = Instance.new("Frame")
statusBar.Name = "StatusBar"
statusBar.Size = UDim2.new(1, 0, 0, CONFIG.StatusBarHeight)
statusBar.Position = UDim2.new(0, 0, 1, -CONFIG.StatusBarHeight)
statusBar.BackgroundColor3 = theme.BackgroundSecondary
statusBar.BorderSizePixel = 0
statusBar.ZIndex = 5
statusBar.Parent = mainWindow
UI.StatusBar = statusBar
BindTheme(statusBar, "BackgroundColor3", "BackgroundSecondary")
​local sbTopLine = Instance.new("Frame")
sbTopLine.Size = UDim2.new(1, 0, 0, 1)
sbTopLine.BackgroundColor3 = theme.Border
sbTopLine.BorderSizePixel = 0
sbTopLine.Parent = statusBar
BindTheme(sbTopLine, "BackgroundColor3", "Border")
​local sbLeft = Instance.new("TextLabel")
sbLeft.Name = "StatusLeft"
sbLeft.Size = UDim2.new(0.6, -16, 1, 0)
sbLeft.Position = UDim2.fromOffset(12, 0)
sbLeft.BackgroundTransparency = 1
sbLeft.Font = CONFIG.Fonts.Mono
sbLeft.Text = ">> " .. CONFIG.StatusText .. " // " .. CONFIG.Version
sbLeft.TextSize = 11
sbLeft.TextColor3 = theme.TextSecondary
sbLeft.TextXAlignment = Enum.TextXAlignment.Left
sbLeft.Parent = statusBar
BindTheme(sbLeft, "TextColor3", "TextSecondary")
UI.StatusBarLeft = sbLeft
​local sbRight = Instance.new("TextLabel")
sbRight.Name = "StatusRight"
sbRight.Size = UDim2.new(0.4, -16, 1, 0)
sbRight.Position = UDim2.new(0.6, 4, 0, 0)
sbRight.BackgroundTransparency = 1
sbRight.Font = CONFIG.Fonts.Mono
sbRight.Text = "THEME: " .. theme.Name
sbRight.TextSize = 11
sbRight.TextColor3 = theme.TextMuted
sbRight.TextXAlignment = Enum.TextXAlignment.Right
sbRight.Parent = statusBar
BindTheme(sbRight, "TextColor3", "TextMuted")
UI.StatusBarTheme = sbRight
​-- Build all 8 pages
BuildPages(pageContainer)
​-- Restore pill click handler
if UI.RestorePill then
Connect(UI.RestorePill.Activated, function()
SetWindowOpen(true)
LogActivity("Interface opened")
end)
end
​-- Global Keyboard Input (Toggle Keybind + Rebinding, ignores TextBox focus)
Connect(UserInputService.InputBegan, function(input: InputObject, gameProcessed: boolean)
if State.IsDestroyed then return end
if input.UserInputType ~= Enum.UserInputType.Keyboard then
return
end
if UserInputService:GetFocusedTextBox() then
return
end
​if State.ListeningForKeybind then
State.ListeningForKeybind = false
if input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode ~= Enum.KeyCode.Unknown then
local keyName = input.KeyCode.Name
BroadcastSetting("ToggleKey", keyName)
LogActivity("Toggle keybind set to " .. keyName)
CreateNotification({ Title = "KEYBIND UPDATED", Message = "Toggle UI key: " .. keyName, Type = "Success" })
elseif UI.KeybindButton then
UI.KeybindButton.Text = "[ " .. State.Settings.ToggleKey .. " ]"
end
return
end
​if gameProcessed then
return
end
​local targetKey = (Enum.KeyCode :: any)[State.Settings.ToggleKey]
if targetKey and input.KeyCode == targetKey then
SetWindowOpen(not State.IsOpen)
end
end)
​-- Viewport resize listener
local function bindCameraViewport()
local cam = workspace.CurrentCamera
if cam then
Connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
ApplyResponsiveLayout()
end)
end
end
bindCameraViewport()
Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), bindCameraViewport)
​-- Single lightweight 1-second background loop for Clock, Session Timer, and optional Glow Pulse
task.spawn(function()
local pulseHigh = false
while not State.IsDestroyed and UI.ScreenGui and UI.ScreenGui.Parent do
if UI.ClockLabel then
UI.ClockLabel.Text = GetFormattedTime()
end
if UI.DashSessionVal then
local elapsed = math.floor(os.clock() - State.SessionStart)
local mins = math.floor(elapsed / 60)
local secs = elapsed % 60
UI.DashSessionVal.Text = string.format("%02d:%02d", mins, secs)
end
if State.Settings.GlowPulse and State.Settings.InterfaceGlow and State.Settings.EnableAnimations and not State.Settings.ReducedMotion and UI.MainStroke then
pulseHigh = not pulseHigh
local baseAlpha = GetBorderTransparency()
local targetAlpha = if pulseHigh then math.clamp(baseAlpha + 0.28, 0, 0.9) else baseAlpha
SafeTween(UI.MainStroke, 0.9, { Transparency = targetAlpha }, "glow_pulse", Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
end
task.wait(1)
end
end)
​-- Initial sync
ApplyTheme(State.Settings.Theme)
ApplyVisualSettings()
ApplyResponsiveLayout()
SwitchPage("DASHBOARD")
RefreshActivityUI()
RefreshDashboardStats()
LogActivity("CyberCore UI initialized")
end
​-- ============================================================================
-- 13. CENTRALIZED CLEANUP
-- ============================================================================
​Cleanup = function()
if State.IsDestroyed then
return
end
State.IsDestroyed = true
​-- Cancel all active tweens
for key, tween in pairs(ActiveTweens) do
pcall(function()
tween:Cancel()
end)
ActiveTweens[key] = nil
end
​-- Disconnect all event connections
for i = #Connections, 1, -1 do
local conn = Connections[i]
if conn and conn.Connected then
conn:Disconnect()
end
Connections[i] = nil
end
​-- Clear registries
table.clear(ThemeBindings)
table.clear(SettingSyncControls)
table.clear(SoundObjects)
table.clear(ActiveNotifications)
table.clear(UI.NavButtons)
table.clear(UI.Pages)
table.clear(UI.ThemeCards)
​-- Destroy ScreenGui if still mounted
if UI.ScreenGui and UI.ScreenGui.Parent then
UI.ScreenGui:Destroy()
end
UI.ScreenGui = nil
end
​-- ============================================================================
-- 14. ENTRYPOINT
-- ============================================================================
​local ok, initErr = pcall(BuildInterface)
if not ok then
warn("[CYBERCORE UI] Initialization error: " .. tostring(initErr))
Cleanup()
end
