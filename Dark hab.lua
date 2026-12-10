local function SafeCloneRef(obj)
	if type(cloneref) == "function" then
		local ok, res = pcall(cloneref, obj)
		if ok and res then return res end
	end
	return obj
end

local function SafeService(name)
	return SafeCloneRef(game:GetService(name))
end

local Players = SafeService("Players")
local TweenService = SafeService("TweenService")
local UserInputService = SafeService("UserInputService")
local ReplicatedStorage = SafeService("ReplicatedStorage")
local HttpService = SafeService("HttpService")
local CoreGui = nil
pcall(function() CoreGui = SafeService("CoreGui") end)

local tSpawn = (type(task) == "table" and task.spawn) or spawn
local tDelay = (type(task) == "table" and task.delay) or delay
local tWait = (type(task) == "table" and task.wait) or wait

local function iff(cond, a, b)
	if cond then return a end
	return b
end

local function ClearTable(t)
	if type(t) ~= "table" then return end
	for k in pairs(t) do t[k] = nil end
end

local function HexToColor3(hex)
	if type(hex) ~= "string" then return Color3.fromRGB(255, 255, 255) end
	local clean = hex:gsub("#", "")
	if #clean ~= 6 then return Color3.fromRGB(255, 255, 255) end
	return Color3.fromRGB(
		tonumber(clean:sub(1, 2), 16) or 255,
		tonumber(clean:sub(3, 4), 16) or 255,
		tonumber(clean:sub(5, 6), 16) or 255
	)
end

if not game:IsLoaded() then
	pcall(function() game.Loaded:Wait() end)
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	local tries = 0
	while not Players.LocalPlayer and tries < 50 do
		tWait(0.1)
		tries = tries + 1
	end
	LocalPlayer = Players.LocalPlayer
end
if not LocalPlayer then
	warn("[CYBERCORE UI] LocalPlayer not found.")
	return
end

local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)

local function GetGuiParent()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	if CoreGui then
		local ok = pcall(function() local _ = CoreGui.Name end)
		if ok then return CoreGui end
	end
	return PlayerGui
end

local GUI_NAME = "CyberCoreUI_Main"
if type(getgenv) == "function" then
	local ok, env = pcall(getgenv)
	if ok and type(env) == "table" and type(env.CyberCoreUI_Cleanup) == "function" then
		pcall(env.CyberCoreUI_Cleanup)
		env.CyberCoreUI_Cleanup = nil
	end
end

local function DestroyExistingIn(container)
	if not container then return end
	pcall(function()
		local old = container:FindFirstChild(GUI_NAME)
		if old then old:Destroy() end
	end)
end

if type(gethui) == "function" then
	local ok, hui = pcall(gethui)
	if ok and hui then DestroyExistingIn(hui) end
end
DestroyExistingIn(CoreGui)
DestroyExistingIn(PlayerGui)

local SEMANTIC = {
	Success = HexToColor3("#63D6A0"),
	Warning = HexToColor3("#E8BD68"),
	Error = HexToColor3("#E47777"),
}

local CONFIG = {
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
	SoundIds = { Click = "", Hover = "", Toggle = "", Open = "", Close = "" },
	Fonts = {
		Title = Enum.Font.GothamBold,
		Body = Enum.Font.Gotham,
		Medium = Enum.Font.GothamMedium,
		Mono = Enum.Font.Code,
	},
	ThemeOrder = { "DEEP_CYBER", "ICE_BLUE", "BLOOD_RED", "VIOLET_CORE", "MONOCHROME" },
	Themes = {
		DEEP_CYBER = {
			Name = "DEEP CYBER",
			Description = "Deep obsidian surfaces with cold cobalt-blue terminal glow.",
			Background = HexToColor3("#05070D"), BackgroundSecondary = HexToColor3("#080D18"),
			Panel = HexToColor3("#0A1020"), PanelElevated = HexToColor3("#0D1628"),
			Border = HexToColor3("#172B4A"), BorderActive = HexToColor3("#347BCE"),
			Accent = HexToColor3("#287BFF"), AccentBright = HexToColor3("#55A8FF"),
			TextPrimary = HexToColor3("#DCEBFF"), TextSecondary = HexToColor3("#8298B8"), TextMuted = HexToColor3("#4E6384"),
		},
		ICE_BLUE = {
			Name = "ICE BLUE",
			Description = "Cryo-lab navy chassis with crisp cyan-ice telemetry accents.",
			Background = HexToColor3("#050A0F"), BackgroundSecondary = HexToColor3("#08121B"),
			Panel = HexToColor3("#0B1824"), PanelElevated = HexToColor3("#102233"),
			Border = HexToColor3("#1B3B54"), BorderActive = HexToColor3("#38BDF8"),
			Accent = HexToColor3("#0EA5E9"), AccentBright = HexToColor3("#7DD3FC"),
			TextPrimary = HexToColor3("#E6F6FF"), TextSecondary = HexToColor3("#89B0C9"), TextMuted = HexToColor3("#52748A"),
		},
		BLOOD_RED = {
			Name = "BLOOD RED",
			Description = "Dark bio-lab graphite paired with restrained crimson highlights.",
			Background = HexToColor3("#090608"), BackgroundSecondary = HexToColor3("#110B0E"),
			Panel = HexToColor3("#170F13"), PanelElevated = HexToColor3("#20141A"),
			Border = HexToColor3("#3D1E26"), BorderActive = HexToColor3("#B83B4A"),
			Accent = HexToColor3("#C93B4B"), AccentBright = HexToColor3("#EB5E6E"),
			TextPrimary = HexToColor3("#F5E1E4"), TextSecondary = HexToColor3("#B08990"), TextMuted = HexToColor3("#6E5056"),
		},
		VIOLET_CORE = {
			Name = "VIOLET CORE",
			Description = "Shadowed indigo terminal housing with ultraviolet core energy.",
			Background = HexToColor3("#07060E"), BackgroundSecondary = HexToColor3("#0D0A1A"),
			Panel = HexToColor3("#130F24"), PanelElevated = HexToColor3("#1A1430"),
			Border = HexToColor3("#2F2454"), BorderActive = HexToColor3("#7C5CFF"),
			Accent = HexToColor3("#7C5CFF"), AccentBright = HexToColor3("#A78BFA"),
			TextPrimary = HexToColor3("#EAE6FF"), TextSecondary = HexToColor3("#988EC2"), TextMuted = HexToColor3("#5E5680"),
		},
		MONOCHROME = {
			Name = "MONOCHROME",
			Description = "Industrial matte black, brushed steel gray, and crisp white.",
			Background = HexToColor3("#070708"), BackgroundSecondary = HexToColor3("#0E0E10"),
			Panel = HexToColor3("#141417"), PanelElevated = HexToColor3("#1C1C21"),
			Border = HexToColor3("#2C2C34"), BorderActive = HexToColor3("#94A3B8"),
			Accent = HexToColor3("#CBD5E1"), AccentBright = HexToColor3("#F8FAFC"),
			TextPrimary = HexToColor3("#F1F5F9"), TextSecondary = HexToColor3("#94A3B8"), TextMuted = HexToColor3("#5B6472"),
		},
	},
}

local function GetDefaultSettings()
	return {
		InterfaceGlow = true, ScanlineOverlay = true, BackgroundNoise = false,
		PanelTransparency = 6, BorderIntensity = 75, AccentBrightness = 100, CompactMode = false,
		EnableAnimations = true, ReducedMotion = false, HoverAnimation = true,
		PageTransition = true, ButtonPressFeedback = true, GlowPulse = false, AnimationSpeed = 1.0,
		EnableSounds = true, SoundVolume = 50, SelectedSoundSlot = "Click",
		UIScale = 100, ShowSidebar = true, ShowStatusBar = true,
		ToggleKey = "RightShift", WindowTitle = CONFIG.AppName,
		Theme = "DEEP_CYBER", ConfigProfile = "default",
	}
end

local State = {
	Settings = GetDefaultSettings(),
	LocalSavedSnapshot = nil,
	CurrentPage = "DASHBOARD",
	IsOpen = true,
	IsMinimized = false,
	IsCompactViewport = false,
	IsDestroyed = false,
	ListeningForKeybind = false,
	SessionStart = os.clock(),
	LastConfigOpTime = 0,
	ActivityLog = {},
}

local Connections = {}
local ActiveTweens = {}
local ThemeBindings = {}
local SettingSyncControls = {}
local SoundObjects = {}
local ActiveNotifications = {}

local UI = {
	NavButtons = {},
	Pages = {},
	ThemeCards = {},
}

local RefreshDashboardStats, RefreshActivityUI, ApplyVisualSettings, ApplyResponsiveLayout
local ApplyTheme, SwitchPage, CreateNotification, Cleanup

local function Connect(signal, callback)
	local conn = signal:Connect(callback)
	table.insert(Connections, conn)
	return conn
end

local function GetTheme()
	return CONFIG.Themes[State.Settings.Theme] or CONFIG.Themes.DEEP_CYBER
end

local function AdjustBrightness(color, pct)
	local h, s, v = color:ToHSV()
	local factor = math.clamp(pct / 100, 0.35, 1.25)
	return Color3.fromHSV(h, s, math.clamp(v * factor, 0.15, 1))
end

local function GetAccent()
	return AdjustBrightness(GetTheme().Accent, State.Settings.AccentBrightness)
end

local function GetAccentBright()
	return AdjustBrightness(GetTheme().AccentBright, State.Settings.AccentBrightness)
end

local function GetBorderTransparency()
	return math.clamp(0.88 - (math.clamp(State.Settings.BorderIntensity, 0, 100) / 100) * 0.88, 0, 0.88)
end

local function GetPanelTransparency()
	return math.clamp(State.Settings.PanelTransparency / 100, 0, 0.30)
end

local function SafeTween(instance, duration, props, key, style, dir)
	if State.IsDestroyed or not instance or not instance.Parent then return end
	local tKey = key or (tostring(instance) .. "_" .. tostring(next(props) or "p"))
	if ActiveTweens[tKey] then
		pcall(function() ActiveTweens[tKey]:Cancel() end)
		ActiveTweens[tKey] = nil
	end
	local dur = duration / math.clamp(State.Settings.AnimationSpeed, 0.5, 2.0)
	if not State.Settings.EnableAnimations or State.Settings.ReducedMotion or dur <= 0.01 then
		for prop, val in pairs(props) do
			pcall(function() instance[prop] = val end)
		end
		return
	end
	local ok, tw = pcall(function()
		return TweenService:Create(instance, TweenInfo.new(dur, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	end)
	if ok and tw then
		ActiveTweens[tKey] = tw
		tw.Completed:Connect(function()
			if ActiveTweens[tKey] == tw then ActiveTweens[tKey] = nil end
		end)
		tw:Play()
	end
end

local function BindTheme(instance, property, role, customFn)
	table.insert(ThemeBindings, { Instance = instance, Property = property, Role = role, CustomFn = customFn })
end

local function RegisterControl(key, fn)
	if not SettingSyncControls[key] then SettingSyncControls[key] = {} end
	table.insert(SettingSyncControls[key], fn)
end

local function BroadcastSetting(key, val)
	State.Settings[key] = val
	local list = SettingSyncControls[key]
	if list then
		for _, fn in ipairs(list) do pcall(fn, val) end
	end
end

local function InitSounds(parent)
	local folder = Instance.new("Folder")
	folder.Name = "CyberCoreSounds"
	folder.Parent = parent
	for slot, id in pairs(CONFIG.SoundIds) do
		local snd = Instance.new("Sound")
		snd.Name = "UI_" .. slot
		snd.SoundId = id
		snd.Volume = math.clamp(State.Settings.SoundVolume / 100, 0, 1) * 0.5
		snd.Parent = folder
		SoundObjects[slot] = snd
	end
end

local function PlaySound(slot)
	if State.IsDestroyed or not State.Settings.EnableSounds then return false end
	local snd = SoundObjects[slot]
	if not snd or snd.SoundId == "" then return false end
	snd.Volume = math.clamp(State.Settings.SoundVolume / 100, 0, 1) * 0.5
	return pcall(function() snd:Play() end)
end

local function GetTimeStr()
	local ok, res = pcall(function() return os.date("%H:%M:%S") end)
	if ok and type(res) == "string" then return res end
	return "00:00:00"
end

local function LogActivity(text)
	if State.IsDestroyed then return end
	table.insert(State.ActivityLog, 1, { Time = GetTimeStr(), Text = text })
	while #State.ActivityLog > CONFIG.MaxActivityItems do
		table.remove(State.ActivityLog)
	end
	if RefreshActivityUI then RefreshActivityUI() end
	if RefreshDashboardStats then RefreshDashboardStats() end
end

local function AddCorner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
	return c
end

local function AddStroke(parent, col, thick, alpha)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = thick
	s.Transparency = alpha or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function AddCornerBrackets(parent)
	local accent = GetAccentBright()
	local defs = {
		{ UDim2.new(0, 0, 0, 0), Vector2.new(0, 0) },
		{ UDim2.new(1, 0, 0, 0), Vector2.new(1, 0) },
		{ UDim2.new(0, 0, 1, 0), Vector2.new(0, 1) },
		{ UDim2.new(1, 0, 1, 0), Vector2.new(1, 1) },
	}
	for i, d in ipairs(defs) do
		local h = Instance.new("Frame")
		h.Name = "CornerH_" .. i
		h.Size = UDim2.fromOffset(10, 2)
		h.Position = d[1]
		h.AnchorPoint = d[2]
		h.BackgroundColor3 = accent
		h.BackgroundTransparency = 0.25
		h.BorderSizePixel = 0
		h.ZIndex = 12
		h.Parent = parent
		BindTheme(h, "BackgroundColor3", "AccentBright")

		local v = Instance.new("Frame")
		v.Name = "CornerV_" .. i
		v.Size = UDim2.fromOffset(2, 10)
		v.Position = d[1]
		v.AnchorPoint = d[2]
		v.BackgroundColor3 = accent
		v.BackgroundTransparency = 0.25
		v.BorderSizePixel = 0
		v.ZIndex = 12
		v.Parent = parent
		BindTheme(v, "BackgroundColor3", "AccentBright")
	end
end

local function CreateDivider(parent, order)
	local d = Instance.new("Frame")
	d.Name = "Divider"
	d.Size = UDim2.new(1, 0, 0, 1)
	d.BackgroundColor3 = GetTheme().Border
	d.BackgroundTransparency = 0.25
	d.BorderSizePixel = 0
	if order then d.LayoutOrder = order end
	d.Parent = parent
	BindTheme(d, "BackgroundColor3", "Border")
	return d
end

local function CreateStatusLabel(parent, text, statusType)
	local lbl = Instance.new("TextLabel")
	lbl.Name = "StatusLabel"
	lbl.Size = UDim2.new(1, 0, 0, 24)
	lbl.BackgroundTransparency = 1
	lbl.Font = CONFIG.Fonts.Mono
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextWrapped = true
	lbl.Text = text
	if statusType == "Success" then lbl.TextColor3 = SEMANTIC.Success
	elseif statusType == "Warning" then lbl.TextColor3 = SEMANTIC.Warning
	elseif statusType == "Error" then lbl.TextColor3 = SEMANTIC.Error
	else
		lbl.TextColor3 = GetTheme().TextSecondary
		BindTheme(lbl, "TextColor3", "TextSecondary")
	end
	lbl.Parent = parent
	return lbl
end

local function CreateSection(parent, opts)
	local t = GetTheme()
	local sec = Instance.new("Frame")
	sec.Name = "Section_" .. opts.Title:gsub("%s+", "")
	sec.Size = UDim2.new(1, 0, 0, 0)
	sec.AutomaticSize = Enum.AutomaticSize.Y
	sec.BackgroundTransparency = 1
	sec.LayoutOrder = opts.LayoutOrder or 1
	sec.Parent = parent

	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 6)
	l.Parent = sec

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 20)
	row.BackgroundTransparency = 1
	row.LayoutOrder = 1
	row.Parent = sec

	local hl = Instance.new("UIListLayout")
	hl.FillDirection = Enum.FillDirection.Horizontal
	hl.VerticalAlignment = Enum.VerticalAlignment.Center
	hl.Padding = UDim.new(0, 8)
	hl.Parent = row

	if opts.Code then
		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.fromOffset(32, 18)
		badge.BackgroundColor3 = t.PanelElevated
		badge.Font = CONFIG.Fonts.Mono
		badge.Text = opts.Code
		badge.TextSize = 11
		badge.TextColor3 = GetAccentBright()
		badge.Parent = row
		AddCorner(badge, 3)
		local st = AddStroke(badge, t.Border, 1, 0.3)
		BindTheme(badge, "BackgroundColor3", "PanelElevated")
		BindTheme(badge, "TextColor3", "AccentBright")
		BindTheme(st, "Color", "Border")
	end

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -44, 0, 20)
	title.BackgroundTransparency = 1
	title.Font = CONFIG.Fonts.Title
	title.Text = string.upper(opts.Title)
	title.TextSize = 13
	title.TextColor3 = t.TextPrimary
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = row
	BindTheme(title, "TextColor3", "TextPrimary")

	if opts.Description then
		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(1, 0, 0, 0)
		desc.AutomaticSize = Enum.AutomaticSize.Y
		desc.BackgroundTransparency = 1
		desc.Font = CONFIG.Fonts.Body
		desc.Text = opts.Description
		desc.TextSize = 12
		desc.TextColor3 = t.TextSecondary
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.TextWrapped = true
		desc.LayoutOrder = 2
		desc.Parent = sec
		BindTheme(desc, "TextColor3", "TextSecondary")
	end

	CreateDivider(sec, 3)
	return sec
end

local function CreateCard(parent, opts)
	local t = GetTheme()
	local card = Instance.new("Frame")
	card.Name = "Card_" .. (opts.Title and opts.Title:gsub("%s+", "") or "Panel")
	card.Size = UDim2.new(1, 0, 0, opts.MinHeight or 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = t.Panel
	card.BackgroundTransparency = GetPanelTransparency()
	card.BorderSizePixel = 0
	card.LayoutOrder = opts.LayoutOrder or 1
	card.Parent = parent
	AddCorner(card, 4)

	local st = AddStroke(card, t.Border, 1, GetBorderTransparency())
	BindTheme(card, "BackgroundColor3", "Panel")
	BindTheme(st, "Color", "Border", function(pal)
		st.Color = pal.Border
		st.Transparency = GetBorderTransparency()
	end)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 12)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.Parent = card

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, 0, 0, 0)
	inner.AutomaticSize = Enum.AutomaticSize.Y
	inner.BackgroundTransparency = 1
	inner.Parent = card

	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 8)
	l.Parent = inner

	if opts.Title then
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, 0, 0, 16)
		tl.BackgroundTransparency = 1
		tl.Font = CONFIG.Fonts.Title
		tl.Text = string.upper(opts.Title)
		tl.TextSize = 12
		tl.TextColor3 = t.TextPrimary
		tl.TextXAlignment = Enum.TextXAlignment.Left
		tl.LayoutOrder = 1
		tl.Parent = inner
		BindTheme(tl, "TextColor3", "TextPrimary")
	end

	if opts.Subtitle then
		local sl = Instance.new("TextLabel")
		sl.Size = UDim2.new(1, 0, 0, 0)
		sl.AutomaticSize = Enum.AutomaticSize.Y
		sl.BackgroundTransparency = 1
		sl.Font = CONFIG.Fonts.Body
		sl.Text = opts.Subtitle
		sl.TextSize = 11
		sl.TextColor3 = t.TextMuted
		sl.TextXAlignment = Enum.TextXAlignment.Left
		sl.TextWrapped = true
		sl.LayoutOrder = 2
		sl.Parent = inner
		BindTheme(sl, "TextColor3", "TextMuted")
	end

	return card, inner
end

local function CreateButton(parent, opts)
	local t = GetTheme()
	local variant = opts.Variant or "Secondary"
	local btn = Instance.new("TextButton")
	btn.Name = "Button_" .. opts.Text:gsub("%s+", "")
	btn.Size = UDim2.new(1, 0, 0, opts.Height or 34)
	btn.AutoButtonColor = false
	btn.Font = CONFIG.Fonts.Medium
	btn.Text = opts.Text
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.LayoutOrder = opts.LayoutOrder or 10
	btn.Parent = parent
	AddCorner(btn, 4)
	local st = AddStroke(btn, t.Border, 1, 0.15)

	local function getColors()
		local pal = GetTheme()
		if variant == "Primary" then
			return GetAccent(), GetAccentBright(), Color3.fromRGB(245, 250, 255)
		elseif variant == "Danger" then
			return Color3.fromRGB(48, 20, 24), SEMANTIC.Error, SEMANTIC.Error
		end
		return pal.PanelElevated, pal.Border, pal.TextPrimary
	end

	local function applyBase()
		local bg, brd, txt = getColors()
		btn.BackgroundColor3 = bg
		st.Color = brd
		btn.TextColor3 = txt
	end
	applyBase()
	BindTheme(btn, "BackgroundColor3", "Custom", applyBase)

	Connect(btn.MouseEnter, function()
		if State.IsDestroyed then return end
		PlaySound("Hover")
		if State.Settings.HoverAnimation then
			local pal = GetTheme()
			local hBg = pal.Border
			if variant == "Primary" then hBg = GetAccentBright()
			elseif variant == "Danger" then hBg = Color3.fromRGB(68, 26, 32) end
			SafeTween(btn, 0.14, { BackgroundColor3 = hBg }, tostring(btn) .. "_bg")
			SafeTween(st, 0.14, { Color = iff(variant == "Danger", SEMANTIC.Error, GetAccentBright()) }, tostring(btn) .. "_st")
		end
	end)

	Connect(btn.MouseLeave, function()
		if State.IsDestroyed then return end
		local bg, brd = getColors()
		SafeTween(btn, 0.15, { BackgroundColor3 = bg }, tostring(btn) .. "_bg")
		SafeTween(st, 0.15, { Color = brd }, tostring(btn) .. "_st")
	end)

	Connect(btn.MouseButton1Down, function()
		if not State.IsDestroyed and State.Settings.ButtonPressFeedback then
			SafeTween(btn, 0.09, { BackgroundTransparency = 0.25 }, tostring(btn) .. "_pr")
		end
	end)
	Connect(btn.MouseButton1Up, function()
		if not State.IsDestroyed then
			SafeTween(btn, 0.10, { BackgroundTransparency = 0 }, tostring(btn) .. "_pr")
		end
	end)

	Connect(btn.Activated, function()
		if State.IsDestroyed then return end
		PlaySound("Click")
		if opts.Callback then
			local ok, err = pcall(opts.Callback)
			if not ok then warn("[CYBERCORE UI] Button error: " .. tostring(err)) end
		end
	end)

	return btn
end

local function CreateToggle(parent, opts)
	local t = GetTheme()
	local val = iff(opts.Default ~= nil, opts.Default, false)

	local row = Instance.new("TextButton")
	row.Name = "Toggle_" .. opts.Title:gsub("%s+", "")
	row.Size = UDim2.new(1, 0, 0, iff(opts.Description, 48, 36))
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.BackgroundColor3 = t.PanelElevated
	row.BackgroundTransparency = 0.35
	row.AutoButtonColor = false
	row.Text = ""
	row.BorderSizePixel = 0
	row.LayoutOrder = opts.LayoutOrder or 10
	row.Parent = parent
	AddCorner(row, 4)
	local rSt = AddStroke(row, t.Border, 1, 0.45)
	BindTheme(row, "BackgroundColor3", "PanelElevated")
	BindTheme(rSt, "Color", "Border")

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = row

	local col = Instance.new("Frame")
	col.Size = UDim2.new(1, -92, 0, 0)
	col.AutomaticSize = Enum.AutomaticSize.Y
	col.BackgroundTransparency = 1
	col.Parent = row
	local cl = Instance.new("UIListLayout")
	cl.Padding = UDim.new(0, 2)
	cl.Parent = col

	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, 0, 0, 16)
	tl.BackgroundTransparency = 1
	tl.Font = CONFIG.Fonts.Medium
	tl.Text = opts.Title
	tl.TextSize = 13
	tl.TextColor3 = t.TextPrimary
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Parent = col
	BindTheme(tl, "TextColor3", "TextPrimary")

	if opts.Description then
		local dl = Instance.new("TextLabel")
		dl.Size = UDim2.new(1, 0, 0, 0)
		dl.AutomaticSize = Enum.AutomaticSize.Y
		dl.BackgroundTransparency = 1
		dl.Font = CONFIG.Fonts.Body
		dl.Text = opts.Description
		dl.TextSize = 11
		dl.TextColor3 = t.TextSecondary
		dl.TextXAlignment = Enum.TextXAlignment.Left
		dl.TextWrapped = true
		dl.Parent = col
		BindTheme(dl, "TextColor3", "TextSecondary")
	end

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(82, 22)
	box.Position = UDim2.new(1, 0, 0.5, 0)
	box.AnchorPoint = Vector2.new(1, 0.5)
	box.BackgroundTransparency = 1
	box.Parent = row

	local stateLbl = Instance.new("TextLabel")
	stateLbl.Size = UDim2.fromOffset(30, 20)
	stateLbl.Position = UDim2.new(0, 0, 0.5, 0)
	stateLbl.AnchorPoint = Vector2.new(0, 0.5)
	stateLbl.BackgroundTransparency = 1
	stateLbl.Font = CONFIG.Fonts.Mono
	stateLbl.TextSize = 10
	stateLbl.TextXAlignment = Enum.TextXAlignment.Right
	stateLbl.Parent = box

	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(42, 20)
	track.Position = UDim2.new(1, 0, 0.5, 0)
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.BorderSizePixel = 0
	track.Parent = box
	AddCorner(track, 3)
	local tSt = AddStroke(track, t.Border, 1, 0.2)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.BorderSizePixel = 0
	knob.Parent = track
	AddCorner(knob, 2)

	local function render(anim)
		local pal = GetTheme()
		local acc = GetAccent()
		local accB = GetAccentBright()
		local dur = iff(anim, 0.14, 0)
		stateLbl.Text = iff(val, "ON", "OFF")
		stateLbl.TextColor3 = iff(val, accB, pal.TextMuted)
		SafeTween(track, dur, { BackgroundColor3 = iff(val, acc, pal.BackgroundSecondary) }, tostring(track) .. "_bg")
		SafeTween(tSt, dur, { Color = iff(val, accB, pal.Border) }, tostring(track) .. "_st")
		SafeTween(knob, dur, {
			Position = iff(val, UDim2.new(1, -17, 0.5, 0), UDim2.new(0, 3, 0.5, 0)),
			BackgroundColor3 = iff(val, Color3.fromRGB(240, 248, 255), pal.TextMuted),
		}, tostring(knob) .. "_pos")
	end

	render(false)
	BindTheme(track, "BackgroundColor3", "Custom", function() render(false) end)

	local function setVal(newVal, silent)
		if type(newVal) ~= "boolean" then return end
		if val == newVal and silent then return end
		val = newVal
		render(true)
		if not silent then
			if opts.SettingKey then BroadcastSetting(opts.SettingKey, val) end
			if opts.Callback then
				local ok, err = pcall(opts.Callback, val)
				if not ok then warn("[CYBERCORE UI] Toggle error: " .. tostring(err)) end
			end
		end
	end

	if opts.SettingKey then
		RegisterControl(opts.SettingKey, function(v)
			if type(v) == "boolean" and v ~= val then
				val = v
				render(true)
			end
		end)
	end

	Connect(row.MouseEnter, function()
		if State.IsDestroyed then return end
		PlaySound("Hover")
		if State.Settings.HoverAnimation then
			SafeTween(rSt, 0.14, { Color = GetAccent(), Transparency = 0.15 }, tostring(row) .. "_h")
		end
	end)
	Connect(row.MouseLeave, function()
		if State.IsDestroyed then return end
		SafeTween(rSt, 0.15, { Color = GetTheme().Border, Transparency = 0.45 }, tostring(row) .. "_h")
	end)
	Connect(row.Activated, function()
		if State.IsDestroyed then return end
		PlaySound("Toggle")
		setVal(not val, false)
	end)

	return row, setVal
end

local function CreateSlider(parent, opts)
	local t = GetTheme()
	local minV, maxV, step = opts.Min, opts.Max, opts.Step or 1
	local suffix = opts.Suffix or ""
	local val = math.clamp(opts.Default, minV, maxV)
	local dragging = false

	local box = Instance.new("Frame")
	box.Name = "Slider_" .. opts.Title:gsub("%s+", "")
	box.Size = UDim2.new(1, 0, 0, iff(opts.Description, 64, 52))
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.BackgroundColor3 = t.PanelElevated
	box.BackgroundTransparency = 0.35
	box.BorderSizePixel = 0
	box.LayoutOrder = opts.LayoutOrder or 10
	box.Parent = parent
	AddCorner(box, 4)
	local bSt = AddStroke(box, t.Border, 1, 0.45)
	BindTheme(box, "BackgroundColor3", "PanelElevated")
	BindTheme(bSt, "Color", "Border")

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = box

	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 5)
	l.Parent = box

	local hdr = Instance.new("Frame")
	hdr.Size = UDim2.new(1, 0, 0, 18)
	hdr.BackgroundTransparency = 1
	hdr.LayoutOrder = 1
	hdr.Parent = box

	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, -66, 1, 0)
	tl.BackgroundTransparency = 1
	tl.Font = CONFIG.Fonts.Medium
	tl.Text = opts.Title
	tl.TextSize = 13
	tl.TextColor3 = t.TextPrimary
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Parent = hdr
	BindTheme(tl, "TextColor3", "TextPrimary")

	local vl = Instance.new("TextLabel")
	vl.Size = UDim2.fromOffset(62, 18)
	vl.Position = UDim2.new(1, 0, 0, 0)
	vl.AnchorPoint = Vector2.new(1, 0)
	vl.BackgroundTransparency = 1
	vl.Font = CONFIG.Fonts.Mono
	vl.TextSize = 12
	vl.TextColor3 = GetAccentBright()
	vl.TextXAlignment = Enum.TextXAlignment.Right
	vl.Parent = hdr
	BindTheme(vl, "TextColor3", "AccentBright")

	if opts.Description then
		local dl = Instance.new("TextLabel")
		dl.Size = UDim2.new(1, 0, 0, 0)
		dl.AutomaticSize = Enum.AutomaticSize.Y
		dl.BackgroundTransparency = 1
		dl.Font = CONFIG.Fonts.Body
		dl.Text = opts.Description
		dl.TextSize = 11
		dl.TextColor3 = t.TextSecondary
		dl.TextXAlignment = Enum.TextXAlignment.Left
		dl.TextWrapped = true
		dl.LayoutOrder = 2
		dl.Parent = box
		BindTheme(dl, "TextColor3", "TextSecondary")
	end

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 0, 22)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.LayoutOrder = 3
	hit.Parent = box

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 6)
	bar.Position = UDim2.new(0, 0, 0.5, 0)
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.BackgroundColor3 = t.BackgroundSecondary
	bar.BorderSizePixel = 0
	bar.Parent = hit
	AddCorner(bar, 2)
	BindTheme(bar, "BackgroundColor3", "BackgroundSecondary")

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = GetAccent()
	fill.BorderSizePixel = 0
	fill.Parent = bar
	AddCorner(fill, 2)
	BindTheme(fill, "BackgroundColor3", "Accent")

	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.fromOffset(12, 14)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Position = UDim2.new(0, 0, 0.5, 0)
	thumb.BackgroundColor3 = GetAccentBright()
	thumb.BorderSizePixel = 0
	thumb.Parent = bar
	AddCorner(thumb, 2)
	BindTheme(thumb, "BackgroundColor3", "AccentBright")

	local function snap(v)
		local c = math.clamp(v, minV, maxV)
		local s = math.floor(((c - minV) / step) + 0.5) * step + minV
		return math.clamp(math.floor(s * 1000 + 0.5) / 1000, minV, maxV)
	end

	local function render()
		local alpha = iff(maxV > minV, math.clamp((val - minV) / (maxV - minV), 0, 1), 0)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
		vl.Text = iff(step < 1, string.format("%.1f%s", val, suffix), string.format("%d%s", math.floor(val + 0.5), suffix))
	end

	local function setVal(newV, silent)
		if type(newV) ~= "number" or newV ~= newV then return end
		local sn = snap(newV)
		local changed = (sn ~= val)
		val = sn
		render()
		if changed and not silent then
			if opts.SettingKey then BroadcastSetting(opts.SettingKey, val) end
			if opts.Callback then
				local ok, err = pcall(opts.Callback, val)
				if not ok then warn("[CYBERCORE UI] Slider error: " .. tostring(err)) end
			end
		end
	end

	local function fromX(x)
		local w = bar.AbsoluteSize.X
		if w <= 0 then return end
		setVal(minV + math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1) * (maxV - minV), false)
	end

	render()
	if opts.SettingKey then
		RegisterControl(opts.SettingKey, function(v)
			if type(v) == "number" and v ~= val then
				val = snap(v)
				render()
			end
		end)
	end

	Connect(hit.InputBegan, function(inp)
		if State.IsDestroyed then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromX(inp.Position.X)
		end
	end)
	Connect(UserInputService.InputChanged, function(inp)
		if not State.IsDestroyed and dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			fromX(inp.Position.X)
		end
	end)
	Connect(UserInputService.InputEnded, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	return box, setVal
end

local function CreateDropdown(parent, opts)
	local t = GetTheme()
	local items = opts.Options
	local selected = opts.Default or items[1] or "None"
	local open = false

	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 56)
	wrap.AutomaticSize = Enum.AutomaticSize.Y
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = opts.LayoutOrder or 10
	wrap.ZIndex = 6
	wrap.Parent = parent

	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 4)
	l.Parent = wrap

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 16)
	lbl.BackgroundTransparency = 1
	lbl.Font = CONFIG.Fonts.Medium
	lbl.Text = opts.Title
	lbl.TextSize = 12
	lbl.TextColor3 = t.TextSecondary
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.LayoutOrder = 1
	lbl.Parent = wrap
	BindTheme(lbl, "TextColor3", "TextSecondary")

	local trig = Instance.new("TextButton")
	trig.Size = UDim2.new(1, 0, 0, 34)
	trig.BackgroundColor3 = t.PanelElevated
	trig.AutoButtonColor = false
	trig.Text = ""
	trig.BorderSizePixel = 0
	trig.LayoutOrder = 2
	trig.ZIndex = 7
	trig.Parent = wrap
	AddCorner(trig, 4)
	local tSt = AddStroke(trig, t.Border, 1, 0.25)
	BindTheme(trig, "BackgroundColor3", "PanelElevated")
	BindTheme(tSt, "Color", "Border")

	local selTxt = Instance.new("TextLabel")
	selTxt.Size = UDim2.new(1, -34, 1, 0)
	selTxt.Position = UDim2.fromOffset(10, 0)
	selTxt.BackgroundTransparency = 1
	selTxt.Font = CONFIG.Fonts.Body
	selTxt.Text = selected
	selTxt.TextSize = 13
	selTxt.TextColor3 = t.TextPrimary
	selTxt.TextXAlignment = Enum.TextXAlignment.Left
	selTxt.ZIndex = 8
	selTxt.Parent = trig
	BindTheme(selTxt, "TextColor3", "TextPrimary")

	local arr = Instance.new("TextLabel")
	arr.Size = UDim2.fromOffset(24, 34)
	arr.Position = UDim2.new(1, -28, 0, 0)
	arr.BackgroundTransparency = 1
	arr.Font = CONFIG.Fonts.Mono
	arr.Text = "v"
	arr.TextSize = 12
	arr.TextColor3 = t.TextSecondary
	arr.ZIndex = 8
	arr.Parent = trig
	BindTheme(arr, "TextColor3", "TextSecondary")

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 0, 0)
	list.Visible = false
	list.BackgroundColor3 = t.BackgroundSecondary
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.LayoutOrder = 3
	list.ZIndex = 10
	list.Parent = wrap
	AddCorner(list, 4)
	local lSt = AddStroke(list, t.BorderActive, 1, 0.25)
	BindTheme(list, "BackgroundColor3", "BackgroundSecondary")
	BindTheme(lSt, "Color", "BorderActive")

	local lp = Instance.new("UIPadding")
	lp.PaddingTop = UDim.new(0, 4)
	lp.PaddingBottom = UDim.new(0, 4)
	lp.PaddingLeft = UDim.new(0, 4)
	lp.PaddingRight = UDim.new(0, 4)
	lp.Parent = list
	local ll = Instance.new("UIListLayout")
	ll.SortOrder = Enum.SortOrder.LayoutOrder
	ll.Padding = UDim.new(0, 2)
	ll.Parent = list

	local function setOpen(state)
		open = state
		arr.Text = iff(open, "^", "v")
		if open then
			list.Visible = true
			SafeTween(list, 0.14, { Size = UDim2.new(1, 0, 0, math.min(#items * 30 + 10, 148)) }, tostring(list) .. "_h")
		else
			SafeTween(list, 0.12, { Size = UDim2.new(1, 0, 0, 0) }, tostring(list) .. "_h")
			tDelay(0.13, function()
				if not open and list and list.Parent then list.Visible = false end
			end)
		end
	end

	local function setVal(v, silent)
		if type(v) ~= "string" then return end
		selected = v
		selTxt.Text = v
		if not silent then
			if opts.SettingKey then BroadcastSetting(opts.SettingKey, v) end
			if opts.Callback then pcall(opts.Callback, v) end
		end
	end

	for i, name in ipairs(items) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 28)
		b.BackgroundColor3 = t.Panel
		b.BackgroundTransparency = 0.2
		b.AutoButtonColor = false
		b.Font = CONFIG.Fonts.Body
		b.Text = "  " .. name
		b.TextSize = 12
		b.TextColor3 = t.TextPrimary
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.BorderSizePixel = 0
		b.LayoutOrder = i
		b.ZIndex = 11
		b.Parent = list
		AddCorner(b, 3)
		BindTheme(b, "BackgroundColor3", "Panel")
		BindTheme(b, "TextColor3", "TextPrimary")

		Connect(b.MouseEnter, function()
			if State.Settings.HoverAnimation then
				SafeTween(b, 0.12, { BackgroundColor3 = GetAccent() }, tostring(b) .. "_h")
			end
		end)
		Connect(b.MouseLeave, function()
			SafeTween(b, 0.12, { BackgroundColor3 = GetTheme().Panel }, tostring(b) .. "_h")
		end)
		Connect(b.Activated, function()
			PlaySound("Click")
			setVal(name, false)
			setOpen(false)
		end)
	end

	if opts.SettingKey then
		RegisterControl(opts.SettingKey, function(v)
			if type(v) == "string" then selected = v; selTxt.Text = v end
		end)
	end

	Connect(trig.Activated, function()
		PlaySound("Click")
		setOpen(not open)
	end)

	return wrap, setVal
end

local function CreateTextInput(parent, opts)
	local t = GetTheme()
	local maxLen = opts.MaxLength or 32

	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 56)
	wrap.AutomaticSize = Enum.AutomaticSize.Y
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = opts.LayoutOrder or 10
	wrap.Parent = parent

	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 4)
	l.Parent = wrap

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 16)
	lbl.BackgroundTransparency = 1
	lbl.Font = CONFIG.Fonts.Medium
	lbl.Text = opts.Title
	lbl.TextSize = 12
	lbl.TextColor3 = t.TextSecondary
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.LayoutOrder = 1
	lbl.Parent = wrap
	BindTheme(lbl, "TextColor3", "TextSecondary")

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, 0, 0, 34)
	box.BackgroundColor3 = t.BackgroundSecondary
	box.Font = CONFIG.Fonts.Body
	box.Text = opts.Default or ""
	box.PlaceholderText = opts.Placeholder or ""
	box.TextSize = 13
	box.TextColor3 = t.TextPrimary
	box.PlaceholderColor3 = t.TextMuted
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.LayoutOrder = 2
	box.Parent = wrap
	AddCorner(box, 4)
	local bSt = AddStroke(box, t.Border, 1, 0.25)
	BindTheme(box, "BackgroundColor3", "BackgroundSecondary")
	BindTheme(box, "TextColor3", "TextPrimary")
	BindTheme(box, "PlaceholderColor3", "TextMuted")
	BindTheme(bSt, "Color", "Border")

	local bp = Instance.new("UIPadding")
	bp.PaddingLeft = UDim.new(0, 10)
	bp.PaddingRight = UDim.new(0, 10)
	bp.Parent = box

	local errLbl = Instance.new("TextLabel")
	errLbl.Size = UDim2.new(1, 0, 0, 0)
	errLbl.AutomaticSize = Enum.AutomaticSize.Y
	errLbl.Visible = false
	errLbl.BackgroundTransparency = 1
	errLbl.Font = CONFIG.Fonts.Mono
	errLbl.TextSize = 11
	errLbl.TextColor3 = SEMANTIC.Error
	errLbl.TextXAlignment = Enum.TextXAlignment.Left
	errLbl.TextWrapped = true
	errLbl.LayoutOrder = 3
	errLbl.Parent = wrap

	Connect(box.Focused, function()
		SafeTween(bSt, 0.14, { Color = GetAccentBright(), Transparency = 0 }, tostring(box) .. "_f")
	end)
	Connect(box.FocusLost, function()
		local raw = box.Text
		if #raw > maxLen then
			raw = string.sub(raw, 1, maxLen)
			box.Text = raw
		end
		if opts.Validate then
			local ok, msg = opts.Validate(raw)
			if not ok then
				errLbl.Text = msg or "Invalid input."
				errLbl.Visible = true
				SafeTween(bSt, 0.14, { Color = SEMANTIC.Error, Transparency = 0 }, tostring(box) .. "_f")
				return
			end
		end
		errLbl.Visible = false
		SafeTween(bSt, 0.14, { Color = GetTheme().Border, Transparency = 0.25 }, tostring(box) .. "_f")
		if opts.SettingKey then BroadcastSetting(opts.SettingKey, raw) end
		if opts.Callback then pcall(opts.Callback, raw) end
	end)

	if opts.SettingKey then
		RegisterControl(opts.SettingKey, function(v)
			if type(v) == "string" and box.Text ~= v then box.Text = v end
		end)
	end

	return wrap, function(v) box.Text = string.sub(v, 1, maxLen); errLbl.Visible = false end
end

local function CreateKeybindDisplay(parent, opts)
	local t = GetTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, iff(opts.Description, 48, 38))
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.BackgroundColor3 = t.PanelElevated
	row.BackgroundTransparency = 0.35
	row.BorderSizePixel = 0
	row.LayoutOrder = opts.LayoutOrder or 10
	row.Parent = parent
	AddCorner(row, 4)
	local st = AddStroke(row, t.Border, 1, 0.45)
	BindTheme(row, "BackgroundColor3", "PanelElevated")
	BindTheme(st, "Color", "Border")

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = row

	local col = Instance.new("Frame")
	col.Size = UDim2.new(1, -110, 0, 0)
	col.AutomaticSize = Enum.AutomaticSize.Y
	col.BackgroundTransparency = 1
	col.Parent = row
	local cl = Instance.new("UIListLayout")
	cl.Padding = UDim.new(0, 2)
	cl.Parent = col

	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, 0, 0, 16)
	tl.BackgroundTransparency = 1
	tl.Font = CONFIG.Fonts.Medium
	tl.Text = opts.Title
	tl.TextSize = 13
	tl.TextColor3 = t.TextPrimary
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Parent = col
	BindTheme(tl, "TextColor3", "TextPrimary")

	if opts.Description then
		local dl = Instance.new("TextLabel")
		dl.Size = UDim2.new(1, 0, 0, 0)
		dl.AutomaticSize = Enum.AutomaticSize.Y
		dl.BackgroundTransparency = 1
		dl.Font = CONFIG.Fonts.Body
		dl.Text = opts.Description
		dl.TextSize = 11
		dl.TextColor3 = t.TextSecondary
		dl.TextXAlignment = Enum.TextXAlignment.Left
		dl.TextWrapped = true
		dl.Parent = col
		BindTheme(dl, "TextColor3", "TextSecondary")
	end

	local kb = Instance.new("TextButton")
	kb.Size = UDim2.fromOffset(100, 26)
	kb.Position = UDim2.new(1, 0, 0.5, 0)
	kb.AnchorPoint = Vector2.new(1, 0.5)
	kb.BackgroundColor3 = t.BackgroundSecondary
	kb.AutoButtonColor = false
	kb.Font = CONFIG.Fonts.Mono
	kb.Text = "[ " .. opts.DefaultKey .. " ]"
	kb.TextSize = 11
	kb.TextColor3 = GetAccentBright()
	kb.BorderSizePixel = 0
	kb.Parent = row
	AddCorner(kb, 3)
	local kSt = AddStroke(kb, t.BorderActive, 1, 0.25)
	BindTheme(kb, "BackgroundColor3", "BackgroundSecondary")
	BindTheme(kb, "TextColor3", "AccentBright")
	BindTheme(kSt, "Color", "BorderActive")

	Connect(kb.Activated, function()
		if State.IsDestroyed then return end
		PlaySound("Click")
		State.ListeningForKeybind = true
		kb.Text = "[ PRESS KEY ]"
	end)

	RegisterControl("ToggleKey", function(v)
		if type(v) == "string" then kb.Text = "[ " .. v .. " ]" end
	end)

	return row, kb
end

CreateNotification = function(opts)
	if State.IsDestroyed or not UI.NotificationHolder then return end
	while #ActiveNotifications >= CONFIG.MaxNotifications do
		local old = table.remove(ActiveNotifications, 1)
		if old and old.Parent then old:Destroy() end
	end
	local t = GetTheme()
	local nType = opts.Type or "Info"
	local acc = GetAccentBright()
	if nType == "Success" then acc = SEMANTIC.Success
	elseif nType == "Warning" then acc = SEMANTIC.Warning
	elseif nType == "Error" then acc = SEMANTIC.Error end

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = t.PanelElevated
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.Parent = UI.NotificationHolder
	AddCorner(card, 4)
	local st = AddStroke(card, acc, 1, 0.35)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -8)
	bar.Position = UDim2.fromOffset(4, 4)
	bar.BackgroundColor3 = acc
	bar.BorderSizePixel = 0
	bar.Parent = card

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -18, 0, 0)
	inner.Position = UDim2.fromOffset(14, 0)
	inner.AutomaticSize = Enum.AutomaticSize.Y
	inner.BackgroundTransparency = 1
	inner.Parent = card

	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 8)
	p.PaddingBottom = UDim.new(0, 8)
	p.PaddingRight = UDim.new(0, 8)
	p.Parent = inner
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 2)
	l.Parent = inner

	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, 0, 0, 15)
	tl.BackgroundTransparency = 1
	tl.Font = CONFIG.Fonts.Title
	tl.Text = string.upper(opts.Title)
	tl.TextSize = 11
	tl.TextColor3 = acc
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Parent = inner

	local ml = Instance.new("TextLabel")
	ml.Size = UDim2.new(1, 0, 0, 0)
	ml.AutomaticSize = Enum.AutomaticSize.Y
	ml.BackgroundTransparency = 1
	ml.Font = CONFIG.Fonts.Body
	ml.Text = opts.Message
	ml.TextSize = 12
	ml.TextColor3 = t.TextPrimary
	ml.TextXAlignment = Enum.TextXAlignment.Left
	ml.TextWrapped = true
	ml.Parent = inner

	table.insert(ActiveNotifications, card)
	SafeTween(card, 0.18, { BackgroundTransparency = 0.06 }, tostring(card) .. "_in")

	tDelay(math.clamp(opts.Duration or 3.2, 1.2, 10), function()
		if State.IsDestroyed or not card or not card.Parent then return end
		SafeTween(card, 0.18, { BackgroundTransparency = 1 }, tostring(card) .. "_out")
		SafeTween(st, 0.18, { Transparency = 1 }, tostring(st) .. "_out")
		tDelay(0.20, function()
			local idx = table.find(ActiveNotifications, card)
			if idx then table.remove(ActiveNotifications, idx) end
			if card and card.Parent then card:Destroy() end
		end)
	end)
end

local function CreateWindow()
	local t = GetTheme()
	local sg = Instance.new("ScreenGui")
	sg.Name = GUI_NAME
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.IgnoreGuiInset = false
	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, sg)
	elseif type(protectgui) == "function" then
		pcall(protectgui, sg)
	end
	sg.Parent = GetGuiParent()
	UI.ScreenGui = sg

	Connect(sg.Destroying, function()
		if not State.IsDestroyed then Cleanup() end
	end)
	InitSounds(sg)

	local win = Instance.new("Frame")
	win.Name = "MainWindow"
	win.Size = UDim2.fromOffset(CONFIG.BaseWindowSize.X, CONFIG.BaseWindowSize.Y)
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.BackgroundColor3 = t.Background
	win.BackgroundTransparency = GetPanelTransparency()
	win.BorderSizePixel = 0
	win.ClipsDescendants = true
	win.Parent = sg
	UI.MainWindow = win
	AddCorner(win, 5)
	UI.MainStroke = AddStroke(win, t.BorderActive, 1.2, GetBorderTransparency())

	local sc = Instance.new("UISizeConstraint")
	sc.MinSize = Vector2.new(320, 380)
	sc.MaxSize = Vector2.new(1100, 740)
	sc.Parent = win

	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = win
	UI.WindowScale = scale

	BindTheme(win, "BackgroundColor3", "Background")
	BindTheme(UI.MainStroke, "Color", "BorderActive")
	AddCornerBrackets(win)

	local scan = Instance.new("Frame")
	scan.Name = "ScanlineOverlay"
	scan.Size = UDim2.fromScale(1, 1)
	scan.BackgroundTransparency = 1
	scan.ZIndex = 20
	scan.Active = false
	scan.Visible = State.Settings.ScanlineOverlay
	scan.Parent = win
	UI.ScanlineLayer = scan
	for i = 0, 23 do
		local b = Instance.new("Frame")
		b.Size = UDim2.new(1, 0, 0, 1)
		b.Position = UDim2.new(0, 0, i / 24, 0)
		b.BackgroundColor3 = Color3.fromRGB(160, 210, 255)
		b.BackgroundTransparency = 0.955
		b.BorderSizePixel = 0
		b.Active = false
		b.ZIndex = 20
		b.Parent = scan
	end

	local noise = Instance.new("Frame")
	noise.Name = "BackgroundNoiseOverlay"
	noise.Size = UDim2.fromScale(1, 1)
	noise.BackgroundTransparency = 1
	noise.ZIndex = 19
	noise.Active = false
	noise.Visible = State.Settings.BackgroundNoise
	noise.Parent = win
	UI.NoiseLayer = noise
	local film = Instance.new("Frame")
	film.Size = UDim2.fromScale(1, 1)
	film.BackgroundColor3 = Color3.fromRGB(110, 160, 220)
	film.BackgroundTransparency = 0.96
	film.BorderSizePixel = 0
	film.Active = false
	film.Parent = noise

	local nh = Instance.new("Frame")
	nh.Size = UDim2.fromOffset(300, 320)
	nh.Position = UDim2.new(1, -16, 1, -16)
	nh.AnchorPoint = Vector2.new(1, 1)
	nh.BackgroundTransparency = 1
	nh.ZIndex = 30
	nh.Parent = sg
	UI.NotificationHolder = nh
	local nl = Instance.new("UIListLayout")
	nl.SortOrder = Enum.SortOrder.LayoutOrder
	nl.VerticalAlignment = Enum.VerticalAlignment.Bottom
	nl.Padding = UDim.new(0, 8)
	nl.Parent = nh

	local pill = Instance.new("TextButton")
	pill.Name = "RestoreCyberCorePill"
	pill.Size = UDim2.fromOffset(146, 36)
	pill.Position = UDim2.new(0, 16, 0, 16)
	pill.BackgroundColor3 = t.Panel
	pill.AutoButtonColor = false
	pill.Font = CONFIG.Fonts.Mono
	pill.Text = "[ S ] CYBERCORE"
	pill.TextSize = 12
	pill.TextColor3 = GetAccentBright()
	pill.Visible = false
	pill.ZIndex = 25
	pill.Parent = sg
	AddCorner(pill, 4)
	local pSt = AddStroke(pill, t.BorderActive, 1.2, 0.15)
	BindTheme(pill, "BackgroundColor3", "Panel")
	BindTheme(pill, "TextColor3", "AccentBright")
	BindTheme(pSt, "Color", "BorderActive")
	UI.RestorePill = pill

	return sg, win
end

local function ClampPos(pos)
	if not UI.MainWindow then return pos end
	local cam = workspace.CurrentCamera
	local vp = iff(cam, cam and cam.ViewportSize, Vector2.new(1920, 1080))
	local halfW = UI.MainWindow.AbsoluteSize.X * 0.5
	local halfH = UI.MainWindow.AbsoluteSize.Y * 0.5
	if halfW <= 0 then
		halfW = CONFIG.BaseWindowSize.X * 0.5
		halfH = CONFIG.BaseWindowSize.Y * 0.5
	end
	local px = pos.X.Scale * vp.X + pos.X.Offset
	local py = pos.Y.Scale * vp.Y + pos.Y.Offset
	local minX = math.min(vp.X * 0.5, math.max(60, halfW * 0.35))
	local minY = math.min(vp.Y * 0.5, math.max(40, halfH * 0.35))
	return UDim2.fromOffset(
		math.clamp(px, minX, math.max(minX, vp.X - minX)),
		math.clamp(py, minY, math.max(minY, vp.Y - minY))
	)
end

local function SetWindowOpen(open)
	if State.IsDestroyed or not UI.MainWindow or not UI.RestorePill then return end
	State.IsOpen = open
	if open then
		State.IsMinimized = false
		UI.RestorePill.Visible = false
		UI.MainWindow.Visible = true
		PlaySound("Open")
		if State.Settings.EnableAnimations and not State.Settings.ReducedMotion and UI.WindowScale then
			local target = UI.WindowScale.Scale
			UI.WindowScale.Scale = math.max(0.4, target * 0.94)
			SafeTween(UI.WindowScale, 0.22, { Scale = target }, "win_open", Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	else
		PlaySound("Close")
		UI.MainWindow.Visible = false
		UI.RestorePill.Visible = true
	end
end

local function SetWindowMinimized(minState)
	if State.IsDestroyed or not UI.MainWindow or not UI.RestorePill then return end
	State.IsMinimized = minState
	if minState then
		PlaySound("Close")
		UI.MainWindow.Visible = false
		UI.RestorePill.Visible = true
		LogActivity("Interface minimized")
	else
		SetWindowOpen(true)
		LogActivity("Interface restored")
	end
end

local function CreateTopBar(parent)
	local t = GetTheme()
	local top = Instance.new("Frame")
	top.Name = "TopBar"
	top.Size = UDim2.new(1, 0, 0, CONFIG.TopBarHeight)
	top.BackgroundColor3 = t.BackgroundSecondary
	top.BorderSizePixel = 0
	top.ZIndex = 5
	top.Parent = parent
	UI.TopBar = top
	BindTheme(top, "BackgroundColor3", "BackgroundSecondary")

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 1, -1)
	line.BackgroundColor3 = t.Border
	line.BorderSizePixel = 0
	line.Parent = top
	BindTheme(line, "BackgroundColor3", "Border")

	local left = Instance.new("Frame")
	left.Size = UDim2.new(0.55, 0, 1, 0)
	left.BackgroundTransparency = 1
	left.Parent = top
	local lp = Instance.new("UIPadding")
	lp.PaddingLeft = UDim.new(0, 12)
	lp.Parent = left
	local ll = Instance.new("UIListLayout")
	ll.FillDirection = Enum.FillDirection.Horizontal
	ll.VerticalAlignment = Enum.VerticalAlignment.Center
	ll.Padding = UDim.new(0, 8)
	ll.Parent = left

	local menuBtn = Instance.new("TextButton")
	menuBtn.Size = UDim2.fromOffset(28, 28)
	menuBtn.BackgroundColor3 = t.PanelElevated
	menuBtn.AutoButtonColor = false
	menuBtn.Font = CONFIG.Fonts.Mono
	menuBtn.Text = "="
	menuBtn.TextSize = 15
	menuBtn.TextColor3 = t.TextPrimary
	menuBtn.BorderSizePixel = 0
	menuBtn.Parent = left
	AddCorner(menuBtn, 3)
	local mSt = AddStroke(menuBtn, t.Border, 1, 0.3)
	BindTheme(menuBtn, "BackgroundColor3", "PanelElevated")
	BindTheme(menuBtn, "TextColor3", "TextPrimary")
	BindTheme(mSt, "Color", "Border")
	Connect(menuBtn.Activated, function()
		PlaySound("Click")
		BroadcastSetting("ShowSidebar", not State.Settings.ShowSidebar)
		ApplyResponsiveLayout()
	end)

	local mono = Instance.new("TextLabel")
	mono.Size = UDim2.fromOffset(26, 26)
	mono.BackgroundColor3 = GetAccent()
	mono.Font = CONFIG.Fonts.Title
	mono.Text = CONFIG.ShortMonogram
	mono.TextSize = 14
	mono.TextColor3 = Color3.fromRGB(245, 250, 255)
	mono.Parent = left
	AddCorner(mono, 3)
	BindTheme(mono, "BackgroundColor3", "Accent")

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0, 0, 0, 20)
	titleLbl.AutomaticSize = Enum.AutomaticSize.X
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = CONFIG.Fonts.Title
	titleLbl.Text = State.Settings.WindowTitle
	titleLbl.TextSize = 13
	titleLbl.TextColor3 = t.TextPrimary
	titleLbl.Parent = left
	BindTheme(titleLbl, "TextColor3", "TextPrimary")
	UI.TitleLabel = titleLbl

	local ver = Instance.new("TextLabel")
	ver.Size = UDim2.fromOffset(48, 18)
	ver.BackgroundColor3 = t.Panel
	ver.Font = CONFIG.Fonts.Mono
	ver.Text = CONFIG.Version
	ver.TextSize = 10
	ver.TextColor3 = t.TextSecondary
	ver.Parent = left
	AddCorner(ver, 3)
	local vSt = AddStroke(ver, t.Border, 1, 0.35)
	BindTheme(ver, "BackgroundColor3", "Panel")
	BindTheme(ver, "TextColor3", "TextSecondary")
	BindTheme(vSt, "Color", "Border")

	local right = Instance.new("Frame")
	right.Size = UDim2.new(0.45, 0, 1, 0)
	right.Position = UDim2.new(1, 0, 0, 0)
	right.AnchorPoint = Vector2.new(1, 0)
	right.BackgroundTransparency = 1
	right.Parent = top
	local rp = Instance.new("UIPadding")
	rp.PaddingRight = UDim.new(0, 10)
	rp.Parent = right
	local rl = Instance.new("UIListLayout")
	rl.FillDirection = Enum.FillDirection.Horizontal
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	rl.VerticalAlignment = Enum.VerticalAlignment.Center
	rl.Padding = UDim.new(0, 8)
	rl.Parent = right

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(88, 22)
	pill.BackgroundColor3 = t.Panel
	pill.BorderSizePixel = 0
	pill.LayoutOrder = 1
	pill.Parent = right
	AddCorner(pill, 3)
	local spSt = AddStroke(pill, t.Border, 1, 0.3)
	BindTheme(pill, "BackgroundColor3", "Panel")
	BindTheme(spSt, "Color", "Border")

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(6, 6)
	dot.Position = UDim2.new(0, 8, 0.5, 0)
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.BackgroundColor3 = SEMANTIC.Success
	dot.BorderSizePixel = 0
	dot.Parent = pill
	AddCorner(dot, 3)

	local stTxt = Instance.new("TextLabel")
	stTxt.Size = UDim2.new(1, -20, 1, 0)
	stTxt.Position = UDim2.fromOffset(18, 0)
	stTxt.BackgroundTransparency = 1
	stTxt.Font = CONFIG.Fonts.Mono
	stTxt.Text = CONFIG.StatusText
	stTxt.TextSize = 10
	stTxt.TextColor3 = t.TextPrimary
	stTxt.TextXAlignment = Enum.TextXAlignment.Left
	stTxt.Parent = pill
	BindTheme(stTxt, "TextColor3", "TextPrimary")

	local clock = Instance.new("TextLabel")
	clock.Size = UDim2.fromOffset(64, 22)
	clock.BackgroundColor3 = t.Panel
	clock.Font = CONFIG.Fonts.Mono
	clock.Text = GetTimeStr()
	clock.TextSize = 11
	clock.TextColor3 = t.TextSecondary
	clock.LayoutOrder = 2
	clock.Parent = right
	AddCorner(clock, 3)
	local cSt = AddStroke(clock, t.Border, 1, 0.35)
	BindTheme(clock, "BackgroundColor3", "Panel")
	BindTheme(clock, "TextColor3", "TextSecondary")
	BindTheme(cSt, "Color", "Border")
	UI.ClockLabel = clock

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(28, 26)
	minBtn.BackgroundColor3 = t.PanelElevated
	minBtn.AutoButtonColor = false
	minBtn.Font = CONFIG.Fonts.Title
	minBtn.Text = "_"
	minBtn.TextSize = 13
	minBtn.TextColor3 = t.TextPrimary
	minBtn.BorderSizePixel = 0
	minBtn.LayoutOrder = 3
	minBtn.Parent = right
	AddCorner(minBtn, 3)
	local mnSt = AddStroke(minBtn, t.Border, 1, 0.3)
	BindTheme(minBtn, "BackgroundColor3", "PanelElevated")
	BindTheme(minBtn, "TextColor3", "TextPrimary")
	BindTheme(mnSt, "Color", "Border")
	Connect(minBtn.Activated, function() SetWindowMinimized(true) end)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(28, 26)
	closeBtn.BackgroundColor3 = Color3.fromRGB(45, 18, 22)
	closeBtn.AutoButtonColor = false
	closeBtn.Font = CONFIG.Fonts.Title
	closeBtn.Text = "X"
	closeBtn.TextSize = 12
	closeBtn.TextColor3 = SEMANTIC.Error
	closeBtn.BorderSizePixel = 0
	closeBtn.LayoutOrder = 4
	closeBtn.Parent = right
	AddCorner(closeBtn, 3)
	AddStroke(closeBtn, SEMANTIC.Error, 1, 0.45)
	Connect(closeBtn.Activated, function()
		SetWindowOpen(false)
		LogActivity("Interface closed")
	end)

	local dragging, dragStart, startPos, dragInp = false, Vector2.zero, UDim2.new(), nil
	Connect(top.InputBegan, function(inp)
		if State.IsDestroyed or UserInputService:GetFocusedTextBox() then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInp = inp
			dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
			if UI.MainWindow then
				local c = UI.MainWindow.AbsolutePosition + UI.MainWindow.AbsoluteSize * 0.5
				startPos = UDim2.fromOffset(c.X, c.Y)
			end
		end
	end)
	Connect(UserInputService.InputChanged, function(inp)
		if State.IsDestroyed or not dragging or not UI.MainWindow then return end
		if inp.UserInputType == Enum.UserInputType.MouseMovement or (dragInp and inp == dragInp) then
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
			UI.MainWindow.Position = ClampPos(UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y))
		end
	end)
	Connect(UserInputService.InputEnded, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			dragInp = nil
		end
	end)

	return top
end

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

local function CreateSidebar(parent)
	local t = GetTheme()
	local sb = Instance.new("Frame")
	sb.Name = "Sidebar"
	sb.Size = UDim2.new(0, CONFIG.SidebarWidth, 1, -(CONFIG.TopBarHeight + CONFIG.StatusBarHeight))
	sb.Position = UDim2.fromOffset(0, CONFIG.TopBarHeight)
	sb.BackgroundColor3 = t.BackgroundSecondary
	sb.BorderSizePixel = 0
	sb.ZIndex = 4
	sb.Parent = parent
	UI.Sidebar = sb
	BindTheme(sb, "BackgroundColor3", "BackgroundSecondary")

	local rLine = Instance.new("Frame")
	rLine.Size = UDim2.new(0, 1, 1, 0)
	rLine.Position = UDim2.new(1, -1, 0, 0)
	rLine.BackgroundColor3 = t.Border
	rLine.BorderSizePixel = 0
	rLine.Parent = sb
	BindTheme(rLine, "BackgroundColor3", "Border")

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -2, 1, -66)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Parent = sb

	local np = Instance.new("UIPadding")
	np.PaddingTop = UDim.new(0, 10)
	np.PaddingBottom = UDim.new(0, 10)
	np.PaddingLeft = UDim.new(0, 10)
	np.PaddingRight = UDim.new(0, 10)
	np.Parent = scroll
	local nl = Instance.new("UIListLayout")
	nl.SortOrder = Enum.SortOrder.LayoutOrder
	nl.Padding = UDim.new(0, 5)
	nl.Parent = scroll

	for idx, item in ipairs(NAV_ITEMS) do
		local btn = Instance.new("TextButton")
		btn.Name = "Nav_" .. item.Id
		btn.Size = UDim2.new(1, 0, 0, 44)
		btn.BackgroundColor3 = t.Panel
		btn.BackgroundTransparency = 0.65
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.BorderSizePixel = 0
		btn.LayoutOrder = idx
		btn.Parent = scroll
		AddCorner(btn, 4)
		local st = AddStroke(btn, t.Border, 1, 0.75)

		local ind = Instance.new("Frame")
		ind.Size = UDim2.new(0, 3, 1, -10)
		ind.Position = UDim2.fromOffset(0, 5)
		ind.BackgroundColor3 = GetAccentBright()
		ind.BackgroundTransparency = 1
		ind.BorderSizePixel = 0
		ind.Parent = btn
		AddCorner(ind, 2)

		local ic = Instance.new("TextLabel")
		ic.Size = UDim2.fromOffset(26, 26)
		ic.Position = UDim2.new(0, 10, 0.5, 0)
		ic.AnchorPoint = Vector2.new(0, 0.5)
		ic.BackgroundColor3 = t.PanelElevated
		ic.Font = CONFIG.Fonts.Mono
		ic.Text = item.Icon
		ic.TextSize = 11
		ic.TextColor3 = t.TextSecondary
		ic.Parent = btn
		AddCorner(ic, 3)

		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -48, 0, 16)
		tl.Position = UDim2.fromOffset(44, 7)
		tl.BackgroundTransparency = 1
		tl.Font = CONFIG.Fonts.Title
		tl.Text = item.Title
		tl.TextSize = 12
		tl.TextColor3 = t.TextSecondary
		tl.TextXAlignment = Enum.TextXAlignment.Left
		tl.Parent = btn

		local dl = Instance.new("TextLabel")
		dl.Size = UDim2.new(1, -48, 0, 13)
		dl.Position = UDim2.fromOffset(44, 24)
		dl.BackgroundTransparency = 1
		dl.Font = CONFIG.Fonts.Body
		dl.Text = item.Desc
		dl.TextSize = 10
		dl.TextColor3 = t.TextMuted
		dl.TextXAlignment = Enum.TextXAlignment.Left
		dl.Parent = btn

		UI.NavButtons[item.Id] = { Button = btn, Indicator = ind, Title = tl, Desc = dl, Icon = ic, Stroke = st }

		Connect(btn.MouseEnter, function()
			if State.IsDestroyed or State.CurrentPage == item.Id then return end
			PlaySound("Hover")
			if State.Settings.HoverAnimation then
				SafeTween(btn, 0.14, { BackgroundTransparency = 0.25 }, tostring(btn) .. "_bg")
				SafeTween(tl, 0.14, { TextColor3 = GetTheme().TextPrimary }, tostring(btn) .. "_txt")
			end
		end)
		Connect(btn.MouseLeave, function()
			if State.IsDestroyed or State.CurrentPage == item.Id then return end
			SafeTween(btn, 0.15, { BackgroundTransparency = 0.65 }, tostring(btn) .. "_bg")
			SafeTween(tl, 0.15, { TextColor3 = GetTheme().TextSecondary }, tostring(btn) .. "_txt")
		end)
		Connect(btn.Activated, function()
			if State.IsDestroyed then return end
			PlaySound("Click")
			SwitchPage(item.Id)
		end)
	end

	local prof = Instance.new("Frame")
	prof.Size = UDim2.new(1, -1, 0, 62)
	prof.Position = UDim2.new(0, 0, 1, -62)
	prof.BackgroundColor3 = t.Panel
	prof.BorderSizePixel = 0
	prof.Parent = sb
	BindTheme(prof, "BackgroundColor3", "Panel")

	local pLine = Instance.new("Frame")
	pLine.Size = UDim2.new(1, 0, 0, 1)
	pLine.BackgroundColor3 = t.Border
	pLine.BorderSizePixel = 0
	pLine.Parent = prof
	BindTheme(pLine, "BackgroundColor3", "Border")

	local av = Instance.new("ImageLabel")
	av.Size = UDim2.fromOffset(36, 36)
	av.Position = UDim2.new(0, 12, 0.5, 0)
	av.AnchorPoint = Vector2.new(0, 0.5)
	av.BackgroundColor3 = t.PanelElevated
	av.BorderSizePixel = 0
	av.Parent = prof
	AddCorner(av, 4)
	local avSt = AddStroke(av, t.BorderActive, 1, 0.35)
	BindTheme(av, "BackgroundColor3", "PanelElevated")
	BindTheme(avSt, "Color", "BorderActive")
	tSpawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and img and not State.IsDestroyed and av.Parent then av.Image = img end
	end)

	local dn = Instance.new("TextLabel")
	dn.Size = UDim2.new(1, -94, 0, 16)
	dn.Position = UDim2.fromOffset(56, 13)
	dn.BackgroundTransparency = 1
	dn.Font = CONFIG.Fonts.Title
	dn.Text = LocalPlayer.DisplayName
	dn.TextSize = 12
	dn.TextColor3 = t.TextPrimary
	dn.TextXAlignment = Enum.TextXAlignment.Left
	dn.TextTruncate = Enum.TextTruncate.AtEnd
	dn.Parent = prof
	BindTheme(dn, "TextColor3", "TextPrimary")

	local un = Instance.new("TextLabel")
	un.Size = UDim2.new(1, -94, 0, 14)
	un.Position = UDim2.fromOffset(56, 31)
	un.BackgroundTransparency = 1
	un.Font = CONFIG.Fonts.Mono
	un.Text = "@" .. LocalPlayer.Name
	un.TextSize = 10
	un.TextColor3 = t.TextMuted
	un.TextXAlignment = Enum.TextXAlignment.Left
	un.TextTruncate = Enum.TextTruncate.AtEnd
	un.Parent = prof
	BindTheme(un, "TextColor3", "TextMuted")

	local gear = Instance.new("TextButton")
	gear.Size = UDim2.fromOffset(26, 26)
	gear.Position = UDim2.new(1, -12, 0.5, 0)
	gear.AnchorPoint = Vector2.new(1, 0.5)
	gear.BackgroundColor3 = t.PanelElevated
	gear.AutoButtonColor = false
	gear.Font = CONFIG.Fonts.Mono
	gear.Text = "CFG"
	gear.TextSize = 9
	gear.TextColor3 = t.TextSecondary
	gear.BorderSizePixel = 0
	gear.Parent = prof
	AddCorner(gear, 3)
	local gSt = AddStroke(gear, t.Border, 1, 0.35)
	BindTheme(gear, "BackgroundColor3", "PanelElevated")
	BindTheme(gear, "TextColor3", "TextSecondary")
	BindTheme(gSt, "Color", "Border")
	Connect(gear.Activated, function() PlaySound("Click"); SwitchPage("INTERFACE") end)

	return sb
end

local function CreatePage(parent, opts)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Page_" .. opts.Id
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = GetAccent()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Visible = false
	scroll.Parent = parent
	BindTheme(scroll, "ScrollBarImageColor3", "Accent")

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 14)
	pad.PaddingBottom = UDim.new(0, 18)
	pad.PaddingLeft = UDim.new(0, 16)
	pad.PaddingRight = UDim.new(0, 16)
	pad.Parent = scroll

	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 12)
	l.Parent = scroll

	UI.Pages[opts.Id] = { Frame = scroll, GridLayouts = {}, PaddingList = { pad }, Code = opts.Code, Title = opts.Title }
	return scroll
end

local function CreateGrid(pageId, parent, order, h)
	local gf = Instance.new("Frame")
	gf.Size = UDim2.new(1, 0, 0, 0)
	gf.AutomaticSize = Enum.AutomaticSize.Y
	gf.BackgroundTransparency = 1
	gf.LayoutOrder = order
	gf.Parent = parent
	local g = Instance.new("UIGridLayout")
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.CellPadding = UDim2.fromOffset(10, 10)
	g.CellSize = UDim2.new(0.5, -5, 0, h or 108)
	g.Parent = gf
	if UI.Pages[pageId] then table.insert(UI.Pages[pageId].GridLayouts, g) end
	return gf
end

ApplyTheme = function(themeKey)
	local theme = CONFIG.Themes[themeKey]
	if not theme then return end
	State.Settings.Theme = themeKey
	local acc = GetAccent()
	local accB = GetAccentBright()

	for _, b in ipairs(ThemeBindings) do
		if b.Instance and b.Instance.Parent then
			if b.CustomFn then
				pcall(b.CustomFn, theme)
			else
				local col = theme[b.Role]
				if b.Role == "Accent" then col = acc
				elseif b.Role == "AccentBright" then col = accB
				elseif b.Role == "BorderActive" then col = AdjustBrightness(theme.BorderActive, State.Settings.AccentBrightness) end
				if col then pcall(function() b.Instance[b.Property] = col end) end
			end
		end
	end

	for id, nav in pairs(UI.NavButtons) do
		local act = (id == State.CurrentPage)
		nav.Button.BackgroundColor3 = iff(act, theme.PanelElevated, theme.Panel)
		nav.Button.BackgroundTransparency = iff(act, 0.05, 0.65)
		nav.Stroke.Color = iff(act, acc, theme.Border)
		nav.Stroke.Transparency = iff(act, 0.15, 0.75)
		nav.Indicator.BackgroundColor3 = accB
		nav.Indicator.BackgroundTransparency = iff(act, 0, 1)
		nav.Icon.BackgroundColor3 = iff(act, acc, theme.PanelElevated)
		nav.Icon.TextColor3 = iff(act, Color3.fromRGB(245, 250, 255), theme.TextSecondary)
		nav.Title.TextColor3 = iff(act, theme.TextPrimary, theme.TextSecondary)
		nav.Desc.TextColor3 = theme.TextMuted
	end

	for key, c in pairs(UI.ThemeCards) do
		local sel = (key == themeKey)
		c.Badge.Text = iff(sel, "ACTIVE", "READY")
		c.Badge.TextColor3 = iff(sel, SEMANTIC.Success, theme.TextMuted)
		c.Stroke.Color = iff(sel, accB, theme.Border)
		c.Stroke.Thickness = iff(sel, 1.6, 1)
	end

	if UI.StatusBarTheme then UI.StatusBarTheme.Text = "THEME: " .. theme.Name end
	if UI.DashThemeVal then UI.DashThemeVal.Text = theme.Name end
	ApplyVisualSettings()
end

SwitchPage = function(pageId)
	if State.IsDestroyed or not UI.Pages[pageId] then return end
	local prev = State.CurrentPage
	State.CurrentPage = pageId
	local theme, acc = GetTheme(), GetAccent()

	for id, nav in pairs(UI.NavButtons) do
		local act = (id == pageId)
		SafeTween(nav.Button, 0.16, {
			BackgroundColor3 = iff(act, theme.PanelElevated, theme.Panel),
			BackgroundTransparency = iff(act, 0.05, 0.65),
		}, tostring(nav.Button) .. "_nav")
		SafeTween(nav.Stroke, 0.16, {
			Color = iff(act, acc, theme.Border),
			Transparency = iff(act, 0.15, 0.75),
		}, tostring(nav.Stroke) .. "_nav")
		SafeTween(nav.Indicator, 0.16, { BackgroundTransparency = iff(act, 0, 1) }, tostring(nav.Indicator) .. "_nav")
		SafeTween(nav.Icon, 0.16, {
			BackgroundColor3 = iff(act, acc, theme.PanelElevated),
			TextColor3 = iff(act, Color3.fromRGB(245, 250, 255), theme.TextSecondary),
		}, tostring(nav.Icon) .. "_nav")
		SafeTween(nav.Title, 0.16, { TextColor3 = iff(act, theme.TextPrimary, theme.TextSecondary) }, tostring(nav.Title) .. "_nav")
	end

	for id, pd in pairs(UI.Pages) do pd.Frame.Visible = (id == pageId) end
	local ap = UI.Pages[pageId]
	if UI.PageHeaderCode then UI.PageHeaderCode.Text = "SYS // " .. ap.Code end
	if UI.PageHeaderTitle then UI.PageHeaderTitle.Text = ap.Title end

	if State.Settings.PageTransition and State.Settings.EnableAnimations and not State.Settings.ReducedMotion and prev ~= pageId then
		ap.Frame.Position = UDim2.fromOffset(0, 10)
		SafeTween(ap.Frame, 0.18, { Position = UDim2.fromOffset(0, 0) }, "page_tr")
	else
		ap.Frame.Position = UDim2.fromOffset(0, 0)
	end

	if State.IsCompactViewport and State.Settings.ShowSidebar then
		BroadcastSetting("ShowSidebar", false)
		ApplyResponsiveLayout()
	end
end

ApplyVisualSettings = function()
	if State.IsDestroyed then return end
	local s = State.Settings
	local pAlpha, bAlpha = GetPanelTransparency(), GetBorderTransparency()

	if UI.MainWindow then SafeTween(UI.MainWindow, 0.15, { BackgroundTransparency = pAlpha }, "m_alpha") end
	if UI.MainStroke then
		SafeTween(UI.MainStroke, 0.16, {
			Thickness = iff(s.InterfaceGlow, 1.6, 1.0),
			Color = iff(s.InterfaceGlow, GetAccentBright(), GetTheme().Border),
			Transparency = bAlpha,
		}, "m_stroke")
	end
	if UI.ScanlineLayer then UI.ScanlineLayer.Visible = s.ScanlineOverlay end
	if UI.NoiseLayer then UI.NoiseLayer.Visible = s.BackgroundNoise end

	for _, b in ipairs(ThemeBindings) do
		local inst = b.Instance
		if inst and inst.Parent then
			if b.Role == "Panel" and inst:IsA("Frame") and inst.Name:sub(1, 5) == "Card_" then
				inst.BackgroundTransparency = pAlpha
			elseif b.Role == "Border" and inst:IsA("UIStroke") then
				inst.Transparency = bAlpha
			end
		end
	end

	local padPx = iff(s.CompactMode, 8, 14)
	for _, pd in pairs(UI.Pages) do
		for _, pad in ipairs(pd.PaddingList) do
			if pad and pad.Parent then
				pad.PaddingTop = UDim.new(0, padPx)
				pad.PaddingLeft = UDim.new(0, padPx)
				pad.PaddingRight = UDim.new(0, padPx)
			end
		end
	end
end

ApplyResponsiveLayout = function()
	if State.IsDestroyed or not UI.MainWindow or not UI.WindowScale then return end
	local cam = workspace.CurrentCamera
	local vp = iff(cam, cam and cam.ViewportSize, Vector2.new(1920, 1080))
	local narrow = vp.X < 780
	State.IsCompactViewport = narrow

	local autoScale = math.min(1, (vp.X - 24) / CONFIG.BaseWindowSize.X, (vp.Y - 24) / CONFIG.BaseWindowSize.Y)
	local finalScale = math.clamp(autoScale * math.clamp(State.Settings.UIScale / 100, 0.70, 1.30), 0.48, 1.25)
	finalScale = math.min(finalScale, math.max(0.45, math.min((vp.X - 16) / CONFIG.BaseWindowSize.X, (vp.Y - 16) / CONFIG.BaseWindowSize.Y)))
	UI.WindowScale.Scale = finalScale

	local showSb = State.Settings.ShowSidebar
	local showSt = State.Settings.ShowStatusBar
	local stH = iff(showSt, CONFIG.StatusBarHeight, 0)
	if UI.StatusBar then UI.StatusBar.Visible = showSt end
	if UI.Sidebar then
		UI.Sidebar.Visible = showSb
		UI.Sidebar.Size = UDim2.new(0, CONFIG.SidebarWidth, 1, -(CONFIG.TopBarHeight + stH))
	end
	if UI.ContentArea then
		local lOff = iff(showSb, CONFIG.SidebarWidth, 0)
		UI.ContentArea.Position = UDim2.fromOffset(lOff, CONFIG.TopBarHeight)
		UI.ContentArea.Size = UDim2.new(1, -lOff, 1, -(CONFIG.TopBarHeight + stH))
	end
	for _, pd in pairs(UI.Pages) do
		for _, g in ipairs(pd.GridLayouts) do
			if g and g.Parent then
				local h = g.CellSize.Y.Offset
				g.CellSize = iff(narrow, UDim2.new(1, 0, 0, h), UDim2.new(0.5, -5, 0, h))
			end
		end
	end
	UI.MainWindow.Position = ClampPos(UI.MainWindow.Position)
end

RefreshDashboardStats = function()
	if State.IsDestroyed then return end
	local s = State.Settings
	local list = {
		s.InterfaceGlow, s.ScanlineOverlay, s.BackgroundNoise, s.CompactMode,
		s.EnableAnimations, s.HoverAnimation, s.PageTransition, s.ButtonPressFeedback, s.GlowPulse, s.EnableSounds,
	}
	local active = 0
	for _, v in ipairs(list) do
		if v then active = active + 1 end
	end
	if UI.DashStatusVal then UI.DashStatusVal.Text = CONFIG.StatusText end
	if UI.DashThemeVal then UI.DashThemeVal.Text = GetTheme().Name end
	if UI.DashModulesVal then UI.DashModulesVal.Text = string.format("%d / %d", active, #list) end
end

RefreshActivityUI = function()
	if State.IsDestroyed or not UI.ActivityListFrame then return end
	for _, ch in ipairs(UI.ActivityListFrame:GetChildren()) do
		if ch:IsA("TextLabel") then ch:Destroy() end
	end
	local t = GetTheme()
	if #State.ActivityLog == 0 then
		local e = Instance.new("TextLabel")
		e.Size = UDim2.new(1, 0, 0, 22)
		e.BackgroundTransparency = 1
		e.Font = CONFIG.Fonts.Mono
		e.Text = ">> No UI actions recorded yet."
		e.TextSize = 11
		e.TextColor3 = t.TextMuted
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.Parent = UI.ActivityListFrame
		return
	end
	for i, entry in ipairs(State.ActivityLog) do
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, 0, 0, 18)
		l.BackgroundTransparency = 1
		l.Font = CONFIG.Fonts.Mono
		l.Text = string.format("[%s] >> %s", entry.Time, entry.Text)
		l.TextSize = 11
		l.TextColor3 = iff(i == 1, t.TextPrimary, t.TextSecondary)
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.LayoutOrder = i
		l.Parent = UI.ActivityListFrame
	end
end

local function ExportSettings()
	local s = State.Settings
	return {
		InterfaceGlow = s.InterfaceGlow == true,
		ScanlineOverlay = s.ScanlineOverlay == true,
		BackgroundNoise = s.BackgroundNoise == true,
		PanelTransparency = math.clamp(tonumber(s.PanelTransparency) or 6, 0, 30),
		BorderIntensity = math.clamp(tonumber(s.BorderIntensity) or 75, 0, 100),
		AccentBrightness = math.clamp(tonumber(s.AccentBrightness) or 100, 35, 100),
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
		Theme = iff(CONFIG.Themes[s.Theme], s.Theme, "DEEP_CYBER"),
		ConfigProfile = string.sub(tostring(s.ConfigProfile or "default"), 1, 24),
	}
end

local function ApplySettingsTable(tbl)
	local defs = GetDefaultSettings()
	for k, dv in pairs(defs) do
		local inc = tbl[k]
		if inc ~= nil and typeof(inc) == typeof(dv) then
			BroadcastSetting(k, inc)
		else
			BroadcastSetting(k, dv)
		end
	end
	if UI.TitleLabel then UI.TitleLabel.Text = State.Settings.WindowTitle end
	ApplyTheme(State.Settings.Theme)
	ApplyVisualSettings()
	ApplyResponsiveLayout()
	RefreshDashboardStats()
end

local function SetConfigStatus(msg, stType)
	if not UI.ConfigStatusLabel then return end
	UI.ConfigStatusLabel.Text = "[" .. GetTimeStr() .. "] " .. msg
	if stType == "Success" then UI.ConfigStatusLabel.TextColor3 = SEMANTIC.Success
	elseif stType == "Warning" then UI.ConfigStatusLabel.TextColor3 = SEMANTIC.Warning
	elseif stType == "Error" then UI.ConfigStatusLabel.TextColor3 = SEMANTIC.Error
	else UI.ConfigStatusLabel.TextColor3 = GetTheme().TextSecondary end
end

local function SaveConfiguration()
	if os.clock() - State.LastConfigOpTime < 2.0 then
		SetConfigStatus("Rate limited: wait 2 seconds.", "Warning")
		return
	end
	State.LastConfigOpTime = os.clock()
	local payload = ExportSettings()
	State.LocalSavedSnapshot = payload

	if type(writefile) == "function" and HttpService then
		local okEnc, json = pcall(function() return HttpService:JSONEncode(payload) end)
		if okEnc and type(json) == "string" then
			if type(isfolder) == "function" and type(makefolder) == "function" then
				pcall(function() if not isfolder("CyberCoreUI") then makefolder("CyberCoreUI") end end)
			end
			local path = "CyberCoreUI/config_" .. tostring(State.Settings.ConfigProfile) .. ".json"
			if pcall(writefile, path, json) then
				SetConfigStatus("Saved to " .. path, "Success")
				CreateNotification({ Title = "CONFIG SAVED", Message = "Saved to " .. path, Type = "Success" })
				LogActivity("Config saved: " .. path)
				return
			end
		end
	end

	local remote = ReplicatedStorage:FindFirstChild(CONFIG.RemoteName)
	if remote and remote:IsA("RemoteFunction") then
		local ok, suc = pcall(function() return remote:InvokeServer("Save", State.Settings.ConfigProfile, payload) end)
		if ok and suc then
			SetConfigStatus("Saved to DataStore.", "Success")
			CreateNotification({ Title = "CONFIG SAVED", Message = "Persisted via DataStore.", Type = "Success" })
			LogActivity("Config saved to DataStore")
			return
		end
	end

	SetConfigStatus("Saved locally for this session.", "Success")
	CreateNotification({ Title = "SESSION SAVED", Message = "Kept in local session memory.", Type = "Info" })
	LogActivity("Config snapshot saved")
end

local function LoadConfiguration()
	if os.clock() - State.LastConfigOpTime < 2.0 then
		SetConfigStatus("Rate limited: wait 2 seconds.", "Warning")
		return
	end
	State.LastConfigOpTime = os.clock()

	if type(readfile) == "function" and type(isfile) == "function" and HttpService then
		local path = "CyberCoreUI/config_" .. tostring(State.Settings.ConfigProfile) .. ".json"
		local okEx, exists = pcall(isfile, path)
		if okEx and exists then
			local okR, raw = pcall(readfile, path)
			if okR and type(raw) == "string" then
				local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
				if okD and type(dec) == "table" then
					ApplySettingsTable(dec)
					SetConfigStatus("Loaded from " .. path, "Success")
					CreateNotification({ Title = "CONFIG LOADED", Message = "Restored from " .. path, Type = "Success" })
					LogActivity("Config loaded: " .. path)
					return
				end
			end
		end
	end

	local remote = ReplicatedStorage:FindFirstChild(CONFIG.RemoteName)
	if remote and remote:IsA("RemoteFunction") then
		local ok, suc, data = pcall(function() return remote:InvokeServer("Load", State.Settings.ConfigProfile) end)
		if ok and suc and type(data) == "table" then
			ApplySettingsTable(data)
			SetConfigStatus("Loaded from DataStore.", "Success")
			CreateNotification({ Title = "CONFIG LOADED", Message = "Restored from DataStore.", Type = "Success" })
			LogActivity("Config loaded from DataStore")
			return
		end
	end

	if State.LocalSavedSnapshot then
		ApplySettingsTable(State.LocalSavedSnapshot)
		SetConfigStatus("Restored session snapshot.", "Success")
		CreateNotification({ Title = "SESSION LOADED", Message = "Restored from session snapshot.", Type = "Success" })
		LogActivity("Config loaded from session")
	else
		SetConfigStatus("No saved config found.", "Warning")
		CreateNotification({ Title = "NO CONFIG", Message = "Save settings first.", Type = "Warning" })
	end
end

local function ResetAllDefaults()
	ApplySettingsTable(GetDefaultSettings())
	if UI.MainWindow then UI.MainWindow.Position = UDim2.fromScale(0.5, 0.5) end
	SetConfigStatus("Settings restored to defaults.", "Info")
	CreateNotification({ Title = "DEFAULTS RESTORED", Message = "Interface reset to defaults.", Type = "Info" })
	LogActivity("Reset all settings")
end

local function BuildPages(pageContainer)
	local pDash = CreatePage(pageContainer, { Id = "DASHBOARD", Code = "01", Title = "DASHBOARD" })
	CreateSection(pDash, { Code = "01", Title = "SYSTEM OVERVIEW", Description = "Interface diagnostics, quick controls, and local session log.", LayoutOrder = 1 })
	local sGrid = CreateGrid("DASHBOARD", pDash, 2, 76)
	local function statCard(title, initV, ord, isAcc)
		local _, inner = CreateCard(sGrid, { Title = title, LayoutOrder = ord, MinHeight = 72 })
		local v = Instance.new("TextLabel")
		v.Size = UDim2.new(1, 0, 0, 24)
		v.BackgroundTransparency = 1
		v.Font = CONFIG.Fonts.Mono
		v.Text = initV
		v.TextSize = 16
		v.TextColor3 = iff(isAcc, GetAccentBright(), SEMANTIC.Success)
		v.TextXAlignment = Enum.TextXAlignment.Left
		v.LayoutOrder = 5
		v.Parent = inner
		if isAcc then BindTheme(v, "TextColor3", "AccentBright") end
		return v
	end
	UI.DashStatusVal = statCard("UI STATUS", CONFIG.StatusText, 1, false)
	UI.DashThemeVal = statCard("CURRENT THEME", GetTheme().Name, 2, true)
	UI.DashModulesVal = statCard("ACTIVE MODULES", "0 / 10", 3, true)
	UI.DashSessionVal = statCard("SESSION", "00:00", 4, true)

	local _, qIn = CreateCard(pDash, { Title = "QUICK SETTINGS", LayoutOrder = 3 })
	CreateToggle(qIn, { Title = "Compact Mode", Description = "Tighten card and page spacing.", Default = State.Settings.CompactMode, SettingKey = "CompactMode", LayoutOrder = 10, Callback = function(v) ApplyVisualSettings(); LogActivity("Compact Mode: " .. iff(v, "ON", "OFF")) end })
	CreateToggle(qIn, { Title = "Reduced Motion", Description = "Disable decorative transitions.", Default = State.Settings.ReducedMotion, SettingKey = "ReducedMotion", LayoutOrder = 11, Callback = function(v) LogActivity("Reduced Motion: " .. iff(v, "ON", "OFF")) end })
	CreateToggle(qIn, { Title = "UI Sounds", Description = "Toggle interface audio feedback.", Default = State.Settings.EnableSounds, SettingKey = "EnableSounds", LayoutOrder = 12, Callback = function(v) LogActivity("UI Sounds: " .. iff(v, "ON", "OFF")) end })
	CreateButton(qIn, { Text = "Reset Interface", Variant = "Danger", LayoutOrder = 13, Callback = ResetAllDefaults })

	local _, aIn = CreateCard(pDash, { Title = "RECENT ACTIVITY", Subtitle = "Last 10 local UI events.", LayoutOrder = 4 })
	local aList = Instance.new("Frame")
	aList.Size = UDim2.new(1, 0, 0, 0)
	aList.AutomaticSize = Enum.AutomaticSize.Y
	aList.BackgroundTransparency = 1
	aList.LayoutOrder = 10
	aList.Parent = aIn
	local al = Instance.new("UIListLayout")
	al.SortOrder = Enum.SortOrder.LayoutOrder
	al.Padding = UDim.new(0, 3)
	al.Parent = aList
	UI.ActivityListFrame = aList

	local pVis = CreatePage(pageContainer, { Id = "VISUALS", Code = "02", Title = "VISUALS" })
	CreateSection(pVis, { Code = "02", Title = "VISUAL SURFACE & CRT EFFECTS", Description = "Tune restrained glow, CRT scanlines, opacity, and border contrast.", LayoutOrder = 1 })
	local _, vFx = CreateCard(pVis, { Title = "ATMOSPHERE & OVERLAYS", LayoutOrder = 2 })
	CreateToggle(vFx, { Title = "Interface Glow", Description = "Highlight window borders with accent luminance.", Default = State.Settings.InterfaceGlow, SettingKey = "InterfaceGlow", LayoutOrder = 10, Callback = function(v) ApplyVisualSettings(); LogActivity("Interface Glow: " .. iff(v, "ON", "OFF")) end })
	CreateToggle(vFx, { Title = "Scanline Overlay", Description = "Subtle horizontal CRT scanline bands.", Default = State.Settings.ScanlineOverlay, SettingKey = "ScanlineOverlay", LayoutOrder = 11, Callback = function(v) ApplyVisualSettings(); LogActivity("Scanline Overlay: " .. iff(v, "ON", "OFF")) end })
	CreateToggle(vFx, { Title = "Background Noise", Description = "Static low-intensity industrial tint.", Default = State.Settings.BackgroundNoise, SettingKey = "BackgroundNoise", LayoutOrder = 12, Callback = function(v) ApplyVisualSettings(); LogActivity("Background Noise: " .. iff(v, "ON", "OFF")) end })
	CreateToggle(vFx, { Title = "Compact Layout", Description = "Reduce internal padding.", Default = State.Settings.CompactMode, SettingKey = "CompactMode", LayoutOrder = 13, Callback = function(v) ApplyVisualSettings(); LogActivity("Compact Layout: " .. iff(v, "ON", "OFF")) end })

	local _, vSl = CreateCard(pVis, { Title = "SURFACE CALIBRATION", LayoutOrder = 3 })
	CreateSlider(vSl, { Title = "Panel Transparency", Min = 0, Max = 30, Step = 1, Default = State.Settings.PanelTransparency, Suffix = "%", SettingKey = "PanelTransparency", LayoutOrder = 10, Callback = function(v) ApplyVisualSettings(); LogActivity("Panel Transparency: " .. v .. "%") end })
	CreateSlider(vSl, { Title = "Border Intensity", Min = 0, Max = 100, Step = 5, Default = State.Settings.BorderIntensity, Suffix = "%", SettingKey = "BorderIntensity", LayoutOrder = 11, Callback = function(v) ApplyVisualSettings(); LogActivity("Border Intensity: " .. v .. "%") end })
	CreateSlider(vSl, { Title = "Accent Brightness", Min = 35, Max = 100, Step = 5, Default = State.Settings.AccentBrightness, Suffix = "%", SettingKey = "AccentBrightness", LayoutOrder = 12, Callback = function(v) ApplyTheme(State.Settings.Theme); LogActivity("Accent Brightness: " .. v .. "%") end })

	local pAnim = CreatePage(pageContainer, { Id = "ANIMATIONS", Code = "03", Title = "ANIMATIONS" })
	CreateSection(pAnim, { Code = "03", Title = "MOTION & TRANSITION CONTROL", Description = "TweenService transitions with Reduced Motion support.", LayoutOrder = 1 })
	local _, anCard = CreateCard(pAnim, { Title = "TRANSITION PIPELINE", LayoutOrder = 2 })
	CreateToggle(anCard, { Title = "Enable UI Animations", Default = State.Settings.EnableAnimations, SettingKey = "EnableAnimations", LayoutOrder = 10 })
	CreateToggle(anCard, { Title = "Reduced Motion", Default = State.Settings.ReducedMotion, SettingKey = "ReducedMotion", LayoutOrder = 11 })
	CreateToggle(anCard, { Title = "Hover Animation", Default = State.Settings.HoverAnimation, SettingKey = "HoverAnimation", LayoutOrder = 12 })
	CreateToggle(anCard, { Title = "Page Transition", Default = State.Settings.PageTransition, SettingKey = "PageTransition", LayoutOrder = 13 })
	CreateToggle(anCard, { Title = "Button Press Feedback", Default = State.Settings.ButtonPressFeedback, SettingKey = "ButtonPressFeedback", LayoutOrder = 14 })
	CreateToggle(anCard, { Title = "Glow Pulse", Default = State.Settings.GlowPulse, SettingKey = "GlowPulse", LayoutOrder = 15 })
	CreateSlider(anCard, { Title = "Animation Speed", Min = 0.5, Max = 2.0, Step = 0.1, Default = State.Settings.AnimationSpeed, Suffix = "x", SettingKey = "AnimationSpeed", LayoutOrder = 16 })

	local pAud = CreatePage(pageContainer, { Id = "AUDIO", Code = "04", Title = "AUDIO" })
	CreateSection(pAud, { Code = "04", Title = "INTERFACE SOUND SYSTEM", Description = "Reusable Sound instances via CONFIG.SoundIds.", LayoutOrder = 1 })
	local _, auCard = CreateCard(pAud, { Title = "SOUND OUTPUT", LayoutOrder = 2 })
	CreateToggle(auCard, { Title = "Enable UI Sounds", Default = State.Settings.EnableSounds, SettingKey = "EnableSounds", LayoutOrder = 10 })
	CreateSlider(auCard, { Title = "Volume", Min = 0, Max = 100, Step = 5, Default = State.Settings.SoundVolume, Suffix = "%", SettingKey = "SoundVolume", LayoutOrder = 11, Callback = function(v)
		for _, snd in pairs(SoundObjects) do snd.Volume = math.clamp(v / 100, 0, 1) * 0.5 end
	end })
	CreateDropdown(auCard, { Title = "Preview Sound Slot", Options = { "Click", "Hover", "Toggle", "Open", "Close" }, Default = State.Settings.SelectedSoundSlot, SettingKey = "SelectedSoundSlot", LayoutOrder = 12 })
	CreateButton(auCard, { Text = "Test Sound", Variant = "Primary", LayoutOrder = 13, Callback = function()
		local slot = State.Settings.SelectedSoundSlot
		if PlaySound(slot) then
			CreateNotification({ Title = "AUDIO TEST", Message = "Played: " .. slot, Type = "Success" })
		else
			CreateNotification({ Title = "NO SOUND ID", Message = "Set CONFIG.SoundIds." .. slot, Type = "Warning" })
		end
	end })

	local pIface = CreatePage(pageContainer, { Id = "INTERFACE", Code = "05", Title = "INTERFACE" })
	CreateSection(pIface, { Code = "05", Title = "WINDOW & ERGONOMICS", Description = "UIScale, layout chrome, keybind, and window controls.", LayoutOrder = 1 })
	local _, ifCard = CreateCard(pIface, { Title = "LAYOUT & CONTROLS", LayoutOrder = 2 })
	CreateSlider(ifCard, { Title = "UI Scale", Min = 70, Max = 130, Step = 5, Default = State.Settings.UIScale, Suffix = "%", SettingKey = "UIScale", LayoutOrder = 10, Callback = function() ApplyResponsiveLayout() end })
	CreateToggle(ifCard, { Title = "Show Sidebar", Default = State.Settings.ShowSidebar, SettingKey = "ShowSidebar", LayoutOrder = 11, Callback = function() ApplyResponsiveLayout() end })
	CreateToggle(ifCard, { Title = "Show Status Bar", Default = State.Settings.ShowStatusBar, SettingKey = "ShowStatusBar", LayoutOrder = 12, Callback = function() ApplyResponsiveLayout() end })
	CreateToggle(ifCard, { Title = "Compact Mode", Default = State.Settings.CompactMode, SettingKey = "CompactMode", LayoutOrder = 13, Callback = function() ApplyVisualSettings() end })
	local _, kb = CreateKeybindDisplay(ifCard, { Title = "Toggle Interface Keybind", DefaultKey = State.Settings.ToggleKey, LayoutOrder = 14 })
	UI.KeybindButton = kb
	CreateTextInput(ifCard, { Title = "Window Header Title", Placeholder = "Project title...", Default = State.Settings.WindowTitle, MaxLength = 28, SettingKey = "WindowTitle", LayoutOrder = 15, Validate = function(txt)
		if #txt < 2 then return false, "Minimum 2 characters." end
		return true, nil
	end, Callback = function(txt)
		if UI.TitleLabel then UI.TitleLabel.Text = txt end
	end })

	local _, wa = CreateCard(pIface, { Title = "WINDOW ACTIONS", LayoutOrder = 3 })
	local ag = CreateGrid("INTERFACE", wa, 10, 38)
	CreateButton(ag, { Text = "Reset Position", LayoutOrder = 1, Callback = function()
		if UI.MainWindow then SafeTween(UI.MainWindow, 0.2, { Position = UDim2.fromScale(0.5, 0.5) }, "win_pos") end
	end })
	CreateButton(ag, { Text = "Reset UI Settings", LayoutOrder = 2, Callback = ResetAllDefaults })
	CreateButton(ag, { Text = "Minimize Interface", LayoutOrder = 3, Callback = function() SetWindowMinimized(true) end })
	CreateButton(ag, { Text = "Close Interface", Variant = "Danger", LayoutOrder = 4, Callback = function() SetWindowOpen(false) end })

	local pTheme = CreatePage(pageContainer, { Id = "THEME", Code = "06", Title = "THEME" })
	CreateSection(pTheme, { Code = "06", Title = "COLOR CORE PRESETS", Description = "Dynamic palette switching across all components.", LayoutOrder = 1 })
	local tGrid = CreateGrid("THEME", pTheme, 2, 138)
	for i, key in ipairs(CONFIG.ThemeOrder) do
		local pal = CONFIG.Themes[key]
		local card = Instance.new("Frame")
		card.BackgroundColor3 = pal.Panel
		card.BorderSizePixel = 0
		card.LayoutOrder = i
		card.Parent = tGrid
		AddCorner(card, 4)
		local st = AddStroke(card, pal.Border, 1, 0.15)
		local cp = Instance.new("UIPadding")
		cp.PaddingTop = UDim.new(0, 10)
		cp.PaddingBottom = UDim.new(0, 10)
		cp.PaddingLeft = UDim.new(0, 12)
		cp.PaddingRight = UDim.new(0, 12)
		cp.Parent = card

		local hr = Instance.new("Frame")
		hr.Size = UDim2.new(1, 0, 0, 18)
		hr.BackgroundTransparency = 1
		hr.Parent = card
		local tn = Instance.new("TextLabel")
		tn.Size = UDim2.new(1, -60, 1, 0)
		tn.BackgroundTransparency = 1
		tn.Font = CONFIG.Fonts.Title
		tn.Text = pal.Name
		tn.TextSize = 12
		tn.TextColor3 = pal.TextPrimary
		tn.TextXAlignment = Enum.TextXAlignment.Left
		tn.Parent = hr
		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.fromOffset(54, 16)
		badge.Position = UDim2.new(1, 0, 0.5, 0)
		badge.AnchorPoint = Vector2.new(1, 0.5)
		badge.BackgroundTransparency = 1
		badge.Font = CONFIG.Fonts.Mono
		badge.Text = iff(key == State.Settings.Theme, "ACTIVE", "READY")
		badge.TextSize = 10
		badge.TextColor3 = iff(key == State.Settings.Theme, SEMANTIC.Success, pal.TextMuted)
		badge.TextXAlignment = Enum.TextXAlignment.Right
		badge.Parent = hr

		local td = Instance.new("TextLabel")
		td.Size = UDim2.new(1, 0, 0, 28)
		td.Position = UDim2.fromOffset(0, 22)
		td.BackgroundTransparency = 1
		td.Font = CONFIG.Fonts.Body
		td.Text = pal.Description
		td.TextSize = 11
		td.TextColor3 = pal.TextSecondary
		td.TextXAlignment = Enum.TextXAlignment.Left
		td.TextWrapped = true
		td.Parent = card

		local swRow = Instance.new("Frame")
		swRow.Size = UDim2.new(1, 0, 0, 14)
		swRow.Position = UDim2.fromOffset(0, 56)
		swRow.BackgroundTransparency = 1
		swRow.Parent = card
		local sl = Instance.new("UIListLayout")
		sl.FillDirection = Enum.FillDirection.Horizontal
		sl.Padding = UDim.new(0, 6)
		sl.Parent = swRow
		for _, col in ipairs({ pal.Background, pal.PanelElevated, pal.Accent, pal.AccentBright, pal.TextPrimary }) do
			local sw = Instance.new("Frame")
			sw.Size = UDim2.fromOffset(22, 12)
			sw.BackgroundColor3 = col
			sw.BorderSizePixel = 0
			sw.Parent = swRow
			AddCorner(sw, 2)
			AddStroke(sw, pal.Border, 1, 0.25)
		end

		local apBtn = Instance.new("TextButton")
		apBtn.Size = UDim2.new(1, 0, 0, 28)
		apBtn.Position = UDim2.new(0, 0, 1, -28)
		apBtn.BackgroundColor3 = pal.Accent
		apBtn.AutoButtonColor = false
		apBtn.Font = CONFIG.Fonts.Medium
		apBtn.Text = "Apply " .. pal.Name
		apBtn.TextSize = 12
		apBtn.TextColor3 = iff(key == "MONOCHROME", Color3.fromRGB(12, 14, 18), Color3.fromRGB(245, 250, 255))
		apBtn.BorderSizePixel = 0
		apBtn.Parent = card
		AddCorner(apBtn, 3)
		Connect(apBtn.Activated, function()
			PlaySound("Click")
			ApplyTheme(key)
			CreateNotification({ Title = "THEME APPLIED", Message = pal.Name, Type = "Success" })
			LogActivity("Theme: " .. pal.Name)
		end)
		UI.ThemeCards[key] = { Card = card, Badge = badge, Stroke = st }
	end

	local pCfg = CreatePage(pageContainer, { Id = "CONFIG", Code = "07", Title = "CONFIG" })
	CreateSection(pCfg, { Code = "07", Title = "CONFIGURATION & PERSISTENCE", Description = "Saves to CyberCoreUI/*.json in Delta, DataStore, or session.", LayoutOrder = 1 })
	local _, cCard = CreateCard(pCfg, { Title = "PROFILE MANAGEMENT", LayoutOrder = 2 })
	CreateTextInput(cCard, { Title = "Profile Identifier", Placeholder = "default", Default = State.Settings.ConfigProfile, MaxLength = 24, SettingKey = "ConfigProfile", LayoutOrder = 10, Validate = function(txt)
		if #txt < 1 or not string.match(txt, "^[%w_%-]+$") then return false, "Alphanumeric, '_' or '-' only." end
		return true, nil
	end })
	local cg = CreateGrid("CONFIG", cCard, 11, 36)
	CreateButton(cg, { Text = "Save Settings", Variant = "Primary", LayoutOrder = 1, Callback = SaveConfiguration })
	CreateButton(cg, { Text = "Load Settings", LayoutOrder = 2, Callback = LoadConfiguration })
	CreateButton(cCard, { Text = "Reset Defaults", Variant = "Danger", LayoutOrder = 12, Callback = ResetAllDefaults })
	CreateDivider(cCard, 13)
	UI.ConfigStatusLabel = CreateStatusLabel(cCard, "Ready.", "Info")
	UI.ConfigStatusLabel.LayoutOrder = 14

	local pAbout = CreatePage(pageContainer, { Id = "ABOUT", Code = "08", Title = "ABOUT" })
	CreateSection(pAbout, { Code = "08", Title = "SYSTEM INFORMATION", Description = "Modular CyberCore dark-industrial UI framework.", LayoutOrder = 1 })
	local _, abCard = CreateCard(pAbout, { Title = CONFIG.AppName .. " " .. CONFIG.Version, LayoutOrder = 2 })
	local fl = Instance.new("TextLabel")
	fl.Size = UDim2.new(1, 0, 0, 0)
	fl.AutomaticSize = Enum.AutomaticSize.Y
	fl.BackgroundTransparency = 1
	fl.Font = CONFIG.Fonts.Body
	fl.Text = "• Self-contained Lua/Luau (Delta & Roblox Studio)\n• 5 switchable CyberCore themes\n• Responsive UIScale & touch support\n• TweenService pipeline with Reduced Motion\n• File / DataStore / Session config persistence"
	fl.TextSize = 12
	fl.TextColor3 = GetTheme().TextPrimary
	fl.TextXAlignment = Enum.TextXAlignment.Left
	fl.TextWrapped = true
	fl.LayoutOrder = 10
	fl.Parent = abCard
	BindTheme(fl, "TextColor3", "TextPrimary")
end

local function BuildInterface()
	local _, win = CreateWindow()
	local t = GetTheme()
	CreateTopBar(win)
	CreateSidebar(win)

	local ca = Instance.new("Frame")
	ca.Size = UDim2.new(1, -CONFIG.SidebarWidth, 1, -(CONFIG.TopBarHeight + CONFIG.StatusBarHeight))
	ca.Position = UDim2.fromOffset(CONFIG.SidebarWidth, CONFIG.TopBarHeight)
	ca.BackgroundColor3 = t.Background
	ca.BackgroundTransparency = 0.25
	ca.BorderSizePixel = 0
	ca.ClipsDescendants = true
	ca.Parent = win
	UI.ContentArea = ca
	BindTheme(ca, "BackgroundColor3", "Background")

	local ph = Instance.new("Frame")
	ph.Size = UDim2.new(1, 0, 0, 34)
	ph.BackgroundColor3 = t.BackgroundSecondary
	ph.BackgroundTransparency = 0.25
	ph.BorderSizePixel = 0
	ph.Parent = ca
	BindTheme(ph, "BackgroundColor3", "BackgroundSecondary")

	local phl = Instance.new("Frame")
	phl.Size = UDim2.new(1, 0, 0, 1)
	phl.Position = UDim2.new(0, 0, 1, -1)
	phl.BackgroundColor3 = t.Border
	phl.BorderSizePixel = 0
	phl.Parent = ph
	BindTheme(phl, "BackgroundColor3", "Border")

	local phCode = Instance.new("TextLabel")
	phCode.Size = UDim2.fromOffset(74, 34)
	phCode.Position = UDim2.fromOffset(16, 0)
	phCode.BackgroundTransparency = 1
	phCode.Font = CONFIG.Fonts.Mono
	phCode.Text = "SYS // 01"
	phCode.TextSize = 11
	phCode.TextColor3 = GetAccentBright()
	phCode.TextXAlignment = Enum.TextXAlignment.Left
	phCode.Parent = ph
	BindTheme(phCode, "TextColor3", "AccentBright")
	UI.PageHeaderCode = phCode

	local phTitle = Instance.new("TextLabel")
	phTitle.Size = UDim2.new(1, -110, 1, 0)
	phTitle.Position = UDim2.fromOffset(92, 0)
	phTitle.BackgroundTransparency = 1
	phTitle.Font = CONFIG.Fonts.Title
	phTitle.Text = "DASHBOARD"
	phTitle.TextSize = 12
	phTitle.TextColor3 = t.TextPrimary
	phTitle.TextXAlignment = Enum.TextXAlignment.Left
	phTitle.Parent = ph
	BindTheme(phTitle, "TextColor3", "TextPrimary")
	UI.PageHeaderTitle = phTitle

	local pc = Instance.new("Frame")
	pc.Size = UDim2.new(1, 0, 1, -34)
	pc.Position = UDim2.fromOffset(0, 34)
	pc.BackgroundTransparency = 1
	pc.ClipsDescendants = true
	pc.Parent = ca

	local sb = Instance.new("Frame")
	sb.Size = UDim2.new(1, 0, 0, CONFIG.StatusBarHeight)
	sb.Position = UDim2.new(0, 0, 1, -CONFIG.StatusBarHeight)
	sb.BackgroundColor3 = t.BackgroundSecondary
	sb.BorderSizePixel = 0
	sb.ZIndex = 5
	sb.Parent = win
	UI.StatusBar = sb
	BindTheme(sb, "BackgroundColor3", "BackgroundSecondary")

	local sbl = Instance.new("Frame")
	sbl.Size = UDim2.new(1, 0, 0, 1)
	sbl.BackgroundColor3 = t.Border
	sbl.BorderSizePixel = 0
	sbl.Parent = sb
	BindTheme(sbl, "BackgroundColor3", "Border")

	local sbLeft = Instance.new("TextLabel")
	sbLeft.Size = UDim2.new(0.6, -16, 1, 0)
	sbLeft.Position = UDim2.fromOffset(12, 0)
	sbLeft.BackgroundTransparency = 1
	sbLeft.Font = CONFIG.Fonts.Mono
	sbLeft.Text = ">> " .. CONFIG.StatusText .. " // " .. CONFIG.Version
	sbLeft.TextSize = 11
	sbLeft.TextColor3 = t.TextSecondary
	sbLeft.TextXAlignment = Enum.TextXAlignment.Left
	sbLeft.Parent = sb
	BindTheme(sbLeft, "TextColor3", "TextSecondary")

	local sbRight = Instance.new("TextLabel")
	sbRight.Size = UDim2.new(0.4, -16, 1, 0)
	sbRight.Position = UDim2.new(0.6, 4, 0, 0)
	sbRight.BackgroundTransparency = 1
	sbRight.Font = CONFIG.Fonts.Mono
	sbRight.Text = "THEME: " .. t.Name
	sbRight.TextSize = 11
	sbRight.TextColor3 = t.TextMuted
	sbRight.TextXAlignment = Enum.TextXAlignment.Right
	sbRight.Parent = sb
	BindTheme(sbRight, "TextColor3", "TextMuted")
	UI.StatusBarTheme = sbRight

	BuildPages(pc)

	if UI.RestorePill then
		Connect(UI.RestorePill.Activated, function()
			SetWindowOpen(true)
			LogActivity("Interface opened")
		end)
	end

	Connect(UserInputService.InputBegan, function(inp, gp)
		if State.IsDestroyed or inp.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
		if State.ListeningForKeybind then
			State.ListeningForKeybind = false
			if inp.KeyCode ~= Enum.KeyCode.Escape and inp.KeyCode ~= Enum.KeyCode.Unknown then
				BroadcastSetting("ToggleKey", inp.KeyCode.Name)
				LogActivity("Keybind: " .. inp.KeyCode.Name)
			elseif UI.KeybindButton then
				UI.KeybindButton.Text = "[ " .. State.Settings.ToggleKey .. " ]"
			end
			return
		end
		if gp then return end
		local target = Enum.KeyCode[State.Settings.ToggleKey]
		if target and inp.KeyCode == target then SetWindowOpen(not State.IsOpen) end
	end)

	local function bindCam()
		local cam = workspace.CurrentCamera
		if cam then Connect(cam:GetPropertyChangedSignal("ViewportSize"), ApplyResponsiveLayout) end
	end
	bindCam()
	Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), bindCam)

	tSpawn(function()
		local pulse = false
		while not State.IsDestroyed and UI.ScreenGui and UI.ScreenGui.Parent do
			if UI.ClockLabel then UI.ClockLabel.Text = GetTimeStr() end
			if UI.DashSessionVal then
				local el = math.floor(os.clock() - State.SessionStart)
				UI.DashSessionVal.Text = string.format("%02d:%02d", math.floor(el / 60), el % 60)
			end
			if State.Settings.GlowPulse and State.Settings.InterfaceGlow and State.Settings.EnableAnimations and not State.Settings.ReducedMotion and UI.MainStroke then
				pulse = not pulse
				local base = GetBorderTransparency()
				SafeTween(UI.MainStroke, 0.9, { Transparency = iff(pulse, math.clamp(base + 0.28, 0, 0.9), base) }, "
