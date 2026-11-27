--[[
	══════════════════════════════════════════════════════════════════════════════
	  AXIOM UI v5.0 — Pixel-Perfect Hard Edge Modern Design Engine
	  • Pure Authentic Hard-Edge Styling (Clean Bevels, Razor-Sharp Borders, No Fake Glow)
	  • 100% Native 2D Saturation/Value Palette & 7-Stop Hue Rainbow Bar
	  • Fully Dynamic Live Theme System (Fonts, Accents, Backgrounds, Outlines)
	  • Non-Clipping Floating Dropdowns (Single & Multi-Select with Auto-List Sizing)
	  • Pixel-Aligned Groupboxes with Clean Border-Breaking Header Badges
	  • High-Contrast Keybind Buttons with Right-Click Context Menu (Hold/Toggle/Always)
	  • Smooth Sliders, Responsive Textboxes & Polished Buttons
	  • Watermark & Real-Time Draggable Keybinds List HUD
	  • Notification System with Animated Header Timer
	══════════════════════════════════════════════════════════════════════════════
--]]

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService       = game:GetService("GuiService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")
local CoreGui          = game:GetService("CoreGui")
local SoundService     = game:GetService("SoundService")
local HttpService      = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

--============================================================================--
-- TAHOMA XP CUSTOM FONT LOADER
--============================================================================--
local AxiomDir = "AxiomUI"
local AxiomAssets = AxiomDir .. "/Assets"

pcall(function()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		if not isfolder(AxiomDir) then makefolder(AxiomDir) end
		if not isfolder(AxiomAssets) then makefolder(AxiomAssets) end
	end
end)

local TahomaFont = nil
pcall(function()
	local getAsset = getcustomasset or getsynasset
	if typeof(isfile) == "function" and typeof(writefile) == "function" and getAsset then
		local ttfPath = AxiomAssets .. "/TahomaXP.ttf"
		if not isfile(ttfPath) then
			writefile(ttfPath, game:HttpGet("https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/windows-xp-tahoma.ttf"))
		end

		local fontData = {
			name = "TahomaXP",
			faces = {
				{
					name = "TahomaXP",
					weight = 400,
					style = "Regular",
					assetId = getAsset(ttfPath)
				}
			}
		}

		local fontPath = AxiomAssets .. "/TahomaXP.font"
		writefile(fontPath, HttpService:JSONEncode(fontData))
		TahomaFont = Font.new(getAsset(fontPath))
	end
end)

--============================================================================--
-- ANIMATED LOGO BRANDING LOADER (Spritesheet & Frame Cycler Engine)
--============================================================================--
local BrandSpritesheet = {
	Loaded = false,
	Uri = nil,
	FrameWidth = 64,
	FrameHeight = 64,
	Columns = 10,
	TotalFrames = 89,
	Delay = 0.05,
}
local BrandGifFrames = {}
local BrandGifLoaded = false

pcall(function()
	local getAsset = getcustomasset or getsynasset
	if typeof(isfile) == "function" and typeof(writefile) == "function" and getAsset then
		-- 1. Check for compiled spritesheet first (fastest, smoothest, lowest memory)
		local sheet96Path = AxiomAssets .. "/logosheet_96.png"
		local sheetPath = AxiomAssets .. "/logosheet.png"
		if not isfile(sheetPath) and not isfile(sheet96Path) then
			pcall(function()
				writefile(sheetPath, game:HttpGet("https://raw.githubusercontent.com/7xtrnl/SkeetUIkl/main/logosheet.png"))
			end)
		end
		if isfile(sheet96Path) then
			local sheetUri = getAsset(sheet96Path)
			if sheetUri then
				BrandSpritesheet.Uri = sheetUri
				BrandSpritesheet.FrameWidth = 96
				BrandSpritesheet.FrameHeight = 96
				BrandSpritesheet.Loaded = true
				BrandGifLoaded = true
			end
		elseif isfile(sheetPath) then
			local sheetUri = getAsset(sheetPath)
			if sheetUri then
				BrandSpritesheet.Uri = sheetUri
				BrandSpritesheet.FrameWidth = 64
				BrandSpritesheet.FrameHeight = 64
				BrandSpritesheet.Loaded = true
				BrandGifLoaded = true
			end
		end

		-- 2. Fallback to raw brand.gif / logoaxiom.gif if sheet is unavailable
		if not BrandGifLoaded then
			local gifPath = AxiomAssets .. "/brand.gif"
			if not isfile(gifPath) then
				pcall(function()
					writefile(gifPath, game:HttpGet("https://raw.githubusercontent.com/7xtrnl/SkeetUIkl/main/logoaxiom.gif"))
				end)
			end
			if isfile(gifPath) then
				local assetUri = getAsset(gifPath)
				if assetUri then
					BrandGifFrames = { assetUri }
					BrandGifLoaded = true
				end
			end
		end
	end
end)

local function getSafeGuiParent()
	local ok, res = pcall(function()
		if typeof(gethui) == "function" then
			return gethui()
		elseif (syn and syn.protect_gui) or (typeof(protect_gui) == "function") then
			local g = Instance.new("Folder")
			if syn and syn.protect_gui then syn.protect_gui(g) elseif protect_gui then protect_gui(g) end
			g.Parent = CoreGui
			return g
		else
			return CoreGui
		end
	end)
	if ok and res then return res end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local oldGui = getSafeGuiParent():FindFirstChild("AxiomUI") or getSafeGuiParent():FindFirstChild("AxiomOS")
if oldGui then oldGui:Destroy() end

-- Clean up old blur effects
pcall(function()
	local lighting = game:GetService("Lighting")
	local oldBlur = lighting:FindFirstChild("AxiomBlur") or lighting:FindFirstChild("AxiomBlur")
	if oldBlur then oldBlur:Destroy() end
end)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AxiomUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = getSafeGuiParent()

-- Blur overlay system
local blurEffect = nil
pcall(function()
	local lighting = game:GetService("Lighting")
	blurEffect = Instance.new("BlurEffect")
	blurEffect.Name = "AxiomBlur"
	blurEffect.Size = 0
	blurEffect.Parent = lighting
end)

local blurOverlay = Instance.new("Frame")
blurOverlay.Name = "BlurOverlay"
blurOverlay.Size = UDim2.fromScale(1, 1)
blurOverlay.Position = UDim2.fromScale(0, 0)
blurOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
blurOverlay.BackgroundTransparency = 1
blurOverlay.BorderSizePixel = 0
blurOverlay.ZIndex = 5
blurOverlay.Visible = false
blurOverlay.Parent = screenGui

-- Subtle vignette gradient on blur overlay for depth
local blurVignette = Instance.new("UIGradient")
blurVignette.Rotation = 0
blurVignette.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.15),
	NumberSequenceKeypoint.new(0.5, 0),
	NumberSequenceKeypoint.new(1, 0.15),
})
blurVignette.Parent = blurOverlay

local Library = {
	Version   = "5.0.0",
	Open      = true,
	ToggleKey = Enum.KeyCode.Insert,
	Flags     = {},
	Registry  = {},
	FlagRegistry = {},
	TextSizeRegistry = {},
	ThemeSignals = {},
	KeybindList = nil,
	Watermark   = nil,
	ScreenGui   = screenGui,
	SoundsEnabled = true,
	SearchQuery = "",
	SearchableControls = {},
	Connections = {},
	Unloaded = false,
	OnUnload = nil,
	Windows = {},
	Build      = "5.2.1",
	ParticleEffects = {},
	RainbowGradients = {},
	RainbowAnimation = true,

	Theme = {
		Accent1       = Color3.fromRGB(168, 219, 95),  -- Skeet Green
		Accent2       = Color3.fromRGB(94, 158, 219),  -- Skeet Cyan
		AccentDark    = Color3.fromRGB(105, 160, 50),
		MainTop       = Color3.fromRGB(32, 32, 38),
		MainBottom    = Color3.fromRGB(18, 18, 22),
		GroupTop      = Color3.fromRGB(28, 28, 34),
		GroupBottom   = Color3.fromRGB(20, 20, 24),
		ControlTop    = Color3.fromRGB(42, 42, 48),
		ControlBottom = Color3.fromRGB(28, 28, 32),
		ControlHover  = Color3.fromRGB(54, 54, 62),
		OuterBorder   = Color3.fromRGB(0, 0, 0),
		MidBorder     = Color3.fromRGB(58, 58, 68),
		Text          = Color3.fromRGB(240, 240, 248),
		TextDim       = Color3.fromRGB(165, 165, 180),
		TextDark      = Color3.fromRGB(105, 105, 120),
		Risky         = Color3.fromRGB(245, 85, 85),
		RiskyDark     = Color3.fromRGB(180, 50, 50),
		Font          = Enum.Font.GothamMedium,
		FontBold      = Enum.Font.GothamBold,
		FontSize      = 12,
		GlowEnabled   = true,
	},

	Icons = {
		Target    = "rbxassetid://10734977012",
		Crosshair = "rbxassetid://10709818534",
		Eye       = "rbxassetid://10723346959",
		Users     = "rbxassetid://10747373426",
		User      = "rbxassetid://10747373176",
		Shield    = "rbxassetid://10734951847",
		Sliders   = "rbxassetid://10734963400",
		Settings  = "rbxassetid://10734950309",
		Palette   = "rbxassetid://10734910430",
		Save      = "rbxassetid://10734941499",
		Trash     = "rbxassetid://10747362241",
		Zap       = "rbxassetid://10723376114",
		Skull     = "rbxassetid://10734962068",
		Swords    = "rbxassetid://10734975692",
		Check     = "rbxassetid://10709790644",
		Chevron   = "rbxassetid://10709790948",
		Search    = "rbxassetid://10734943763",
		Info      = "rbxassetid://10723415903",
		Alert     = "rbxassetid://10734950020",
		Key       = "rbxassetid://10709791437",
		Edit      = "rbxassetid://10734944444",
		Copy      = "rbxassetid://10709790757",
		Refresh   = "rbxassetid://10734942548",
		Close     = "rbxassetid://10709791108",
		Layers    = "rbxassetid://10723387563",
		Folder    = "rbxassetid://10723387693",
	}
}

--============================================================================--
-- UTILITIES & THEME REGISTRY
--============================================================================--
local Util = {}

function Util.Create(class, props, children)
	local inst = Instance.new(class)
	local isTextClass = (class == "TextLabel" or class == "TextButton" or class == "TextBox")
	if class == "TextBox" and (not props or props.Text == nil) then
		inst.Text = ""
	end
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			if isTextClass and (k == "Text" or k == "PlaceholderText") and typeof(v) == "string" then
				inst[k] = string.lower(v)
			else
				inst[k] = v
			end
		end
	end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	if props and props.Parent then inst.Parent = props.Parent end
	-- Apply TahomaXP custom font to all text elements
	if isTextClass then
		if TahomaFont and not (props and props.FontFace) then
			pcall(function() inst.FontFace = TahomaFont end)
		end
		-- Force size 12 for clean pixel-perfect look
		if not (props and props.TextSize) then
			inst.TextSize = 12
		end
		-- Register for live font-size scaling
		if Library.TextSizeRegistry then
			local baseSize = inst.TextSize or 12
			table.insert(Library.TextSizeRegistry, {
				Instance = inst,
				Delta = baseSize - ((Library.Theme and Library.Theme.FontSize) or 12),
			})
		end
		-- Enforce strictly lowercase text across all dynamic assignments
		inst:GetPropertyChangedSignal("Text"):Connect(function()
			local current = inst.Text
			if typeof(current) == "string" and current ~= string.lower(current) then
				inst.Text = string.lower(current)
			end
		end)
		if class == "TextBox" then
			inst:GetPropertyChangedSignal("PlaceholderText"):Connect(function()
				local current = inst.PlaceholderText
				if typeof(current) == "string" and current ~= string.lower(current) then
					inst.PlaceholderText = string.lower(current)
				end
			end)
		end
		-- Subtle white-to-gray text gradient for polished look
		if class ~= "TextBox" then
			local grad = Instance.new("UIGradient")
			grad.Rotation = 90
			grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 190, 190))
			})
			grad.Parent = inst
		end
	end
	return inst
end
local New = Util.Create

function Util.RegisterTheme(inst, propName, themeKey)
	if not Library.Registry[themeKey] then
		Library.Registry[themeKey] = {}
	end
	table.insert(Library.Registry[themeKey], { Instance = inst, Property = propName })
	return inst
end

-- Registers a component under its flag so SaveManager can push values back via :Set()
function Util.RegisterFlag(flag, component)
	if flag and component and component.Set then
		Library.FlagRegistry[flag] = component
	end
	return component
end

-- Registers a callback that fires whenever a theme key is repainted
function Util.OnTheme(key, cb)
	if not key or typeof(cb) ~= "function" then return end
	Library.ThemeSignals[key] = Library.ThemeSignals[key] or {}
	table.insert(Library.ThemeSignals[key], cb)
end

function Util.Tween(inst, dur, props, style, dir)
	local t = TweenService:Create(inst, TweenInfo.new(dur or 0.15, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- Utility: add accent glow (UIStroke) to a frame
function Util.AddGlow(inst, color, thickness, transparency)
	if not Library.Theme.GlowEnabled then return nil end
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Library.Theme.Accent1
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.7
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = inst
	Util.RegisterTheme(stroke, "Color", "AccentColor")
	return stroke
end

local hasCanvasGroup = false
pcall(function()
	local cg = Instance.new("CanvasGroup")
	cg:Destroy()
	hasCanvasGroup = true
end)

function Util.CreateHardBorder(parent, size, pos, bgTop, bgBottom, isMainWin)
	local outer = New((isMainWin and hasCanvasGroup) and "CanvasGroup" or "Frame", {
		Size = size or UDim2.fromScale(1, 1),
		Position = pos or UDim2.fromScale(0, 0),
		BackgroundColor3 = Library.Theme.OuterBorder,
		BorderSizePixel = 0,
		Parent = parent,
	})
	Util.RegisterTheme(outer, "BackgroundColor3", "OutlineColor")

	local mid = New("Frame", {
		Size = UDim2.new(1, -2, 1, -2),
		Position = UDim2.fromOffset(1, 1),
		BackgroundColor3 = Library.Theme.MidBorder,
		BorderSizePixel = 0,
		Parent = outer,
	})
	Util.RegisterTheme(mid, "BackgroundColor3", "MidBorder")

	local inner = New("Frame", {
		Size = UDim2.new(1, -2, 1, -2),
		Position = UDim2.fromOffset(1, 1),
		BackgroundColor3 = bgTop or (isMainWin and Library.Theme.MainTop or Library.Theme.GroupTop),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Parent = mid,
	})

	if isMainWin then
		Util.RegisterTheme(inner, "BackgroundColor3", "BackgroundColor")
		Util.RegisterTheme(inner, "BackgroundColor3", "WindowColor")
	else
		Util.RegisterTheme(inner, "BackgroundColor3", "MainColor")
	end

	-- Subtle dark shading gradient that scales with dynamic theme colors
	local shade = New("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.15, Color3.fromRGB(240, 240, 240)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(215, 215, 215)),
			ColorSequenceKeypoint.new(0.85, Color3.fromRGB(195, 195, 195)),
			ColorSequenceKeypoint.new(1.0, Color3.fromRGB(175, 175, 175)),
		}),
		Parent = inner,
	})

	return outer, inner
end

local function makeChromaSequence(shift)
	shift = shift or 0
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromHSV((shift + 0.00) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.14, Color3.fromHSV((shift + 0.14) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.28, Color3.fromHSV((shift + 0.28) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.42, Color3.fromHSV((shift + 0.42) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.57, Color3.fromHSV((shift + 0.57) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.71, Color3.fromHSV((shift + 0.71) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.85, Color3.fromHSV((shift + 0.85) % 1, 1, 1)),
		ColorSequenceKeypoint.new(1.00, Color3.fromHSV((shift + 1.00) % 1, 1, 1)),
	})
end

function Util.AddSkeetGradientBar(parent, height)
	local barH = height or 2

	local barContainer = New("Frame", {
		Name = "SkeetRainbowBar",
		Size = UDim2.new(1, 0, 0, barH),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
		ClipsDescendants = false,
		Parent = parent,
	})

	local glowGrads = {}

	-- 1. Soft blurred 9-slice neon glow centered on the bar (pure continuous blur, ZERO lines/steps)
	local glowAura = New("ImageLabel", {
		Name = "RgbGlowAura",
		Size = UDim2.new(1, 4, 0, barH + 12),
		Position = UDim2.fromOffset(-2, -3),
		BackgroundTransparency = 1,
		Image = "rbxassetid://18245826428",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(21, 21, 79, 79),
		ImageTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 10,
		ClipsDescendants = false,
		Parent = barContainer,
	})
	local auraGrad = New("UIGradient", {
		Rotation = 0,
		Color = makeChromaSequence(0),
		Parent = glowAura,
	})
	table.insert(glowGrads, auraGrad)

	-- 2. Pure smooth vertical fade-out beam directly below the bar (continuous downward alpha blend, 0 visible lines)
	local smoothFade = New("ImageLabel", {
		Name = "RgbSmoothFade",
		Size = UDim2.new(1, 0, 0, 6),
		Position = UDim2.fromOffset(0, barH),
		BackgroundTransparency = 1,
		Image = "rbxassetid://6015897843",
		ImageTransparency = 0.30,
		BorderSizePixel = 0,
		ZIndex = 14,
		ClipsDescendants = false,
		Parent = barContainer,
	})
	local fadeGrad = New("UIGradient", {
		Rotation = 0,
		Color = makeChromaSequence(0),
		Parent = smoothFade,
	})
	table.insert(glowGrads, fadeGrad)

	-- 3. Core Razor-Sharp Neon RGB Bar
	local coreBar = New("Frame", {
		Name = "CoreRgbBar",
		Size = UDim2.new(1, 0, 0, barH),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 16,
		ClipsDescendants = false,
		Parent = barContainer,
	})
	local coreGrad = New("UIGradient", {
		Rotation = 0,
		Color = makeChromaSequence(0),
		Parent = coreBar,
	})
	table.insert(glowGrads, coreGrad)

	-- 4. Top Crisp Laser Highlight Line
	New("Frame", {
		Name = "RgbGlossLine",
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = coreBar,
	})

	if Library.RainbowGradients then
		table.insert(Library.RainbowGradients, glowGrads)
	end

	return barContainer
end

-- Ambient Live Flowing RGB Chroma Engine
table.insert(Library.Connections, RunService.RenderStepped:Connect(function()
	if Library.Unloaded or not Library.RainbowAnimation or not Library.RainbowGradients then return end
	local shift = (tick() * 0.13) % 1
	local chroma = makeChromaSequence(shift)

	for i = #Library.RainbowGradients, 1, -1 do
		local group = Library.RainbowGradients[i]
		local active = false
		for j = 1, #group do
			local grad = group[j]
			if grad and grad.Parent then
				grad.Color = chroma
				active = true
			end
		end
		if not active then
			table.remove(Library.RainbowGradients, i)
		end
	end
end))

--============================================================================--
-- SOUND EFFECTS SYSTEM
--============================================================================--
local SoundCache = {}

function Util.PlaySound(soundType)
	if not Library.SoundsEnabled then return end

	local soundId = ""
	local volume = 0.3

	if soundType == "hover" then
		soundId = "rbxassetid://6895079853" -- Subtle hover sound
		volume = 0.15
	elseif soundType == "click" then
		soundId = "rbxassetid://6895080306" -- Click sound
		volume = 0.25
	elseif soundType == "toggle" then
		soundId = "rbxassetid://6895081020" -- Toggle sound
		volume = 0.2
	elseif soundType == "open" then
		soundId = "rbxassetid://6895081807" -- Menu open sound
		volume = 0.3
	elseif soundType == "close" then
		soundId = "rbxassetid://6895082448" -- Menu close sound
		volume = 0.3
	end

	if soundId == "" then return end

	local sound = SoundCache[soundType]
	if not sound then
		sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = volume
		sound.Parent = SoundService
		SoundCache[soundType] = sound
	end

	if not sound.IsPlaying then
		sound:Play()
	end
end

--============================================================================--
-- HOVER TOOLTIP SYSTEM
--============================================================================--
local tooltipRef = nil

function Util.ShowTooltip(text)
	if not text or text == "" then return end

	if not tooltipRef then
		local tOuter, tInner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(40, 18), UDim2.fromOffset(0, 0), Library.Theme.MainTop, Library.Theme.MainBottom, true)
		tOuter.ZIndex = 5000
		tOuter.Visible = false
		tOuter.ClipsDescendants = true
		Util.AddSkeetGradientBar(tInner, 1)

		local tLbl = New("TextLabel", {
			Size = UDim2.new(1, -10, 1, 0),
			Position = UDim2.fromOffset(5, 0),
			BackgroundTransparency = 1,
			Font = Library.Theme.Font,
			TextSize = Library.Theme.FontSize - 1,
			TextColor3 = Library.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Parent = tInner,
		})
		Util.RegisterTheme(tLbl, "TextColor3", "FontColor")
		tooltipRef = { Outer = tOuter, Label = tLbl }
	end

	tooltipRef.Label.Text = text
	local lineH = 15
	local w = math.clamp(tooltipRef.Label.TextBounds.X + 14, 40, 300)
	local h = math.clamp(math.ceil(tooltipRef.Label.TextBounds.Y / lineH) * lineH + 6, 18, 92)
	tooltipRef.Outer.Size = UDim2.fromOffset(w, h)

	local m = UserInputService:GetMouseLocation()
	tooltipRef.Outer.Position = UDim2.fromOffset(m.X + 14, m.Y + 18)
	tooltipRef.Outer.Visible = true
end

function Util.HideTooltip()
	if tooltipRef then tooltipRef.Outer.Visible = false end
end

UserInputService.InputChanged:Connect(function(input)
	if tooltipRef and tooltipRef.Outer.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
		local m = input.Position
		tooltipRef.Outer.Position = UDim2.fromOffset(m.X + 14, m.Y + 18)
	end
end)

--============================================================================--
-- PARTICLE EFFECTS SYSTEM
--============================================================================--
function Library:CreateParticleEffect(uiElement, color, count, duration)
	if Library.Unloaded then return end
	
	local particleContainer = New("Frame", {
		Name = "ParticleContainer",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		Parent = screenGui,
	})
	
	local particles = {}
	count = count or 12
	duration = duration or 0.8
	
	-- Get the position relative to screenGui
	local elementPos = uiElement.AbsolutePosition
	local elementSize = uiElement.AbsoluteSize
	local centerX = elementPos.X + elementSize.X / 2
	local centerY = elementPos.Y + elementSize.Y / 2
	
	for i = 1, count do
		local angle = (i / count) * math.pi * 2
		local distance = 20 + math.random() * 30
		local particle = New("Frame", {
			Size = UDim2.fromOffset(3 + math.random() * 3, 3 + math.random() * 3),
			Position = UDim2.fromOffset(centerX, centerY),
			BackgroundColor3 = color or Library.Theme.Accent1,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Rotation = math.random() * 360,
			Parent = particleContainer,
		})
		New("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = particle })
		
		local targetX = centerX + math.cos(angle) * distance
		local targetY = centerY + math.sin(angle) * distance
		
		table.insert(particles, {
			Frame = particle,
			TargetX = targetX,
			TargetY = targetY,
			StartX = centerX,
			StartY = centerY
		})
	end
	
	local startTime = tick()
	local particleConn
	particleConn = RunService.RenderStepped:Connect(function()
		if Library.Unloaded or not particleContainer.Parent then
			if particleContainer.Parent then particleContainer:Destroy() end
			if particleConn then particleConn:Disconnect() end
			return
		end
		
		local elapsed = tick() - startTime
		local progress = math.min(elapsed / duration, 1)
		
		if progress >= 1 then
			particleContainer:Destroy()
			if particleConn then particleConn:Disconnect() end
			return
		end
		
		for _, particle in ipairs(particles) do
			local currentX = particle.Frame.Position.X.Offset
			local currentY = particle.Frame.Position.Y.Offset
			
			-- Smooth interpolation
			local t = progress
			local newX = particle.StartX + (particle.TargetX - particle.StartX) * t
			local newY = particle.StartY + (particle.TargetY - particle.StartY) * t
			
			particle.Frame.Position = UDim2.fromOffset(newX, newY)
			particle.Frame.BackgroundTransparency = progress * 0.8
			particle.Frame.Size = UDim2.fromOffset(
				particle.Frame.Size.X.Offset * (1 - progress * 0.5),
				particle.Frame.Size.Y.Offset * (1 - progress * 0.5)
			)
		end
	end)
	table.insert(Library.Connections, particleConn)
end

function Library:CreateSuccessBurst(uiElement)
	Library:CreateParticleEffect(uiElement, Library.Theme.Accent1, 16, 1.0)
end

function Library:CreateWarningBurst(uiElement)
	Library:CreateParticleEffect(uiElement, Library.Theme.Risky, 12, 0.8)
end

--============================================================================--
-- SNOW OVERLAY (falls over the blurred game while the menu is open)
--============================================================================--
local snowLayer = nil
local snowFlakes = {}
local SNOW_COUNT = 48

local function initSnow()
	if snowLayer then return end

	snowLayer = New("Frame", {
		Name = "AxiomSnow",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
		Visible = false,
		Parent = screenGui,
	})

	for i = 1, SNOW_COUNT do
		local size = 2 + ((i * 37) % 3)
		local flake = New("Frame", {
			Size = UDim2.fromOffset(size, size),
			Position = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.35 + ((i * 53) % 100) / 200,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = snowLayer,
		})
		New("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = flake })

		snowFlakes[i] = {
			Frame = flake,
			X = math.random() * 1000,
			Y = math.random() * 800,
			Speed = 24 + math.random() * 42,
			SwayAmp = 6 + math.random() * 12,
			SwayFreq = 0.4 + math.random() * 1.2,
			Phase = math.random() * math.pi * 2,
			Drift = 3 + math.random() * 8,
		}
	end

	table.insert(Library.Connections, RunService.RenderStepped:Connect(function(dt)
		if not snowLayer or not snowLayer.Visible then return end
		local size = screenGui.AbsoluteSize
		local t = tick()
		for i = 1, #snowFlakes do
			local f = snowFlakes[i]
			f.Y = f.Y + f.Speed * dt
			f.X = f.X + (math.sin(t * f.SwayFreq + f.Phase) * f.SwayAmp + f.Drift) * dt
			if f.Y > size.Y + 8 then
				f.Y = -8
				f.X = math.random() * size.X
			end
			if f.X < -8 then
				f.X = size.X + 8
			elseif f.X > size.X + 8 then
				f.X = -8
			end
			f.Frame.Position = UDim2.fromOffset(f.X, f.Y)
		end
	end))
end

initSnow()

--============================================================================--
-- WATERMARK HUD
--============================================================================--
function Library:CreateWatermark(customTitle)
	local title = customTitle or "axiom"
	local wmOuter, wmInner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(300, 24), UDim2.fromOffset(20, 20), Library.Theme.MainTop, Library.Theme.MainBottom, true)
	wmOuter.ZIndex = 50
	Util.AddSkeetGradientBar(wmInner, 2)

	local wmIcon = New("ImageLabel", {
		Size = UDim2.fromOffset(13, 13),
		Position = UDim2.fromOffset(6, 5),
		BackgroundTransparency = 1,
		Image = Library.Icons.Shield,
		ImageColor3 = Library.Theme.Accent1,
		Parent = wmInner,
	})
	Util.RegisterTheme(wmIcon, "ImageColor3", "AccentColor")

	local wmLabel = New("TextLabel", {
		Size = UDim2.new(1, -26, 1, -2),
		Position = UDim2.fromOffset(24, 2),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = Library.Theme.FontSize - 1,
		TextColor3 = Library.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = title .. " | 60 fps | 14 ms",
		Parent = wmInner,
	})
	Util.RegisterTheme(wmLabel, "TextColor3", "FontColor")

	-- Restore saved watermark position from config flags
	local savedWmPos = Library.Flags["__wm_pos"]
	if typeof(savedWmPos) == "table" and savedWmPos.X and savedWmPos.Y then
		wmOuter.Position = UDim2.fromOffset(savedWmPos.X, savedWmPos.Y)
	end

	-- Draggable watermark
	do
		local dragging, dragStart, startPos
		wmInner.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				dragStart = input.Position
				startPos = wmOuter.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - dragStart
				wmOuter.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
				dragging = false
				Library.Flags["__wm_pos"] = { X = wmOuter.Position.X.Offset, Y = wmOuter.Position.Y.Offset }
			end
		end)
	end

	local fpsCount = 0
	local lastFpsUpdate = tick()
	table.insert(Library.Connections, RunService.RenderStepped:Connect(function()
		if Library.Unloaded or not wmLabel.Parent then return end
		fpsCount = fpsCount + 1
		if tick() - lastFpsUpdate >= 0.5 then
			local fps = math.floor(fpsCount / (tick() - lastFpsUpdate))
			local ping = math.floor((LocalPlayer and LocalPlayer:GetNetworkPing() or 0.015) * 1000)
			local okClk, clock = pcall(os.date, "%H:%M")
			wmLabel.Text = string.format("%s | %s | %d fps | %d ms | %s", title, LocalPlayer and LocalPlayer.DisplayName or "User", fps, ping, okClk and clock or "")
			fpsCount = 0
			lastFpsUpdate = tick()
		end
	end))

	Library.Watermark = wmOuter
	return wmOuter
end

--============================================================================--
-- KEYBINDS LIST HUD
--============================================================================--
function Library:CreateKeybindList()
	local kbOuter, kbInner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(190, 26), UDim2.fromOffset(20, 56), Library.Theme.MainTop, Library.Theme.MainBottom, true)
	kbOuter.ZIndex = 50
	Util.AddSkeetGradientBar(kbInner, 2)

	-- Restore saved keybind-list position from config flags
	local savedKbPos = Library.Flags["__kb_pos"]
	if typeof(savedKbPos) == "table" and savedKbPos.X and savedKbPos.Y then
		kbOuter.Position = UDim2.fromOffset(savedKbPos.X, savedKbPos.Y)
	end

	local header = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.fromOffset(0, 2),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = Library.Theme.FontSize,
		TextColor3 = Library.Theme.Text,
		Text = "keybinds",
		Parent = kbInner,
	})
	Util.RegisterTheme(header, "TextColor3", "FontColor")

	local listContainer = New("Frame", {
		Size = UDim2.new(1, -12, 0, 0),
		Position = UDim2.fromOffset(6, 24),
		BackgroundTransparency = 1,
		Parent = kbInner,
	})
	New("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = listContainer,
	})

	local binds = {}
	local function updateSize()
		local count = 0
		for _ in pairs(binds) do count = count + 1 end
		local h = count > 0 and (28 + (count * 18)) or 26
		Util.Tween(kbOuter, 0.15, { Size = UDim2.fromOffset(190, h) })
	end

	local KeybindHUD = {}
	function KeybindHUD:SetBind(name, key, mode, active)
		if binds[name] then
			if not active then
				binds[name]:Destroy()
				binds[name] = nil
				updateSize()
				return
			end
			local valLbl = binds[name]:FindFirstChild("Val")
			if valLbl then
				valLbl.Text = string.format("[%s] (%s)", key, mode)
			end
		else
			if not active then return end
			local row = New("Frame", {
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Parent = listContainer,
			})
			local nameLbl = New("TextLabel", {
				Size = UDim2.new(0.55, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Library.Theme.Font,
				TextSize = Library.Theme.FontSize - 1,
				TextColor3 = Library.Theme.TextDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = name,
				Parent = row,
			})
			local valLbl = New("TextLabel", {
				Name = "Val",
				Size = UDim2.new(0.45, 0, 1, 0),
				Position = UDim2.new(0.55, 0, 0, 0),
				BackgroundTransparency = 1,
				Font = Library.Theme.Font,
				TextSize = Library.Theme.FontSize - 1,
				TextColor3 = Library.Theme.Accent1,
				TextXAlignment = Enum.TextXAlignment.Right,
				Text = string.format("[%s] (%s)", key, mode),
				Parent = row,
			})
			Util.RegisterTheme(valLbl, "TextColor3", "AccentColor")

			binds[name] = row
			updateSize()
		end
	end

	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = kbOuter.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - dragStart
			kbOuter.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
			dragging = false
			Library.Flags["__kb_pos"] = { X = kbOuter.Position.X.Offset, Y = kbOuter.Position.Y.Offset }
		end
	end)

	Library.KeybindListFrame = kbOuter
	Library.KeybindList = KeybindHUD
	return KeybindHUD
end

--============================================================================--
-- ESP PREVIEW WIDGET (EXPERIMENTAL — set Library.EspPreview = nil or call
-- Library.EspPreview:Destroy() to remove)
-- Draggable/lockable floating panel with a 2D mannequin shown from 3 angles
-- (front / 3-quarter / back), plus live-toggling bounding box, name, health
-- and distance bars driven by whatever flags your script feeds via :BindFlag.
--============================================================================--
function Library:CreateEspPreview(cfg)
cfg = cfg or {}
local W, H = cfg.Width or 190, cfg.Height or 240
local self = {}

local outer, inner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(W, H), UDim2.fromOffset(cfg.X or 240, cfg.Y or 180), Library.Theme.MainTop, Library.Theme.MainBottom, true)
outer.ZIndex = 60
Util.AddSkeetGradientBar(inner, 2)

-- Restore position
local savedPos = Library.Flags["__esppreview_pos"]
if typeof(savedPos) == "table" and savedPos.X and savedPos.Y then
outer.Position = UDim2.fromOffset(savedPos.X, savedPos.Y)
end

-- Header (drag handle)
local header = New("TextLabel", {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
Font = Library.Theme.FontBold,
TextSize = Library.Theme.FontSize,
TextColor3 = Library.Theme.Text,
Text = cfg.Title or "esp preview",
Parent = inner,
})
Util.RegisterTheme(header, "TextColor3", "FontColor")

-- Lock pin (toggles drag)
local locked = false
local lockBtn = New("TextButton", {
Size = UDim2.fromOffset(16, 16),
Position = UDim2.new(1, -18, 0, 2),
BackgroundTransparency = 1,
Font = Library.Theme.FontBold,
TextSize = Library.Theme.FontSize - 1,
TextColor3 = Library.Theme.TextDim,
Text = "[+]",
ZIndex = 62,
Parent = inner,
})
lockBtn.MouseButton1Click:Connect(function()
locked = not locked
lockBtn.Text = locked and "[-]" or "[+]"
lockBtn.TextColor3 = locked and Library.Theme.Accent1 or Library.Theme.TextDim
	Util.PlaySound("toggle")
end)

	-- Spin state first so the drag handlers + render loop below can reference it
	local spin, manualYaw, manualPitch = 0, 0, 0

	-- Single viewport for model preview
	local mannequin = New("Frame", {
		Size = UDim2.new(1, -20, 1, -28),
		Position = UDim2.fromOffset(10, 24),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = inner,
	})

	-- Load the REAL Springtrap mesh from Roblox Creator Store once.
	-- Target asset: 14622192591 (SpringTrap-Killer)
	-- Priority: 1) Direct model (cfg.Model), 2) ReplicatedStorage / Workspace, 3) Asset ID stream, 4) Fallback
	local rigSource = nil
	local loadStatus = "none" -- "loaded" | "fallback" | "error"
	local targetModelId = cfg.ModelId or 14622192591

	local function prepareModel(candidate)
		if not candidate then return nil end
		local modelInstance = nil
		if candidate:IsA("Model") then
			modelInstance = candidate
		elseif candidate:IsA("Folder") then
			modelInstance = candidate:FindFirstChildOfClass("Model") or candidate
		end
		if not modelInstance then return nil end

		local ok, cloned = pcall(function() return modelInstance:Clone() end)
		if not ok or not cloned then return nil end

		-- Destroy non-essential instances that consume CPU / physics / sound / anims
		for _, d in ipairs(cloned:GetDescendants()) do
			if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript")
				or d:IsA("Sound")
				or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
				or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles")
				or d:IsA("Light") or d:IsA("Highlight")
				or d:IsA("BillboardGui") or d:IsA("SurfaceGui")
				or d:IsA("Humanoid") or d:IsA("AnimationController") or d:IsA("Animator") then
				d:Destroy()
			end
		end

		local partCount = 0
		for _, d in ipairs(cloned:GetDescendants()) do
			if d:IsA("BasePart") then
				partCount = partCount + 1
				d.Anchored = true
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
				d.CastShadow = false
				d.Massless = true
			end
		end

		if partCount == 0 then return nil end
		return cloned, partCount
	end

	do
		-- Option 1: Direct model reference (passed in config)
		if cfg.Model and typeof(cfg.Model) == "Instance" then
			local cloned, partCount = prepareModel(cfg.Model)
			if cloned then
				rigSource = cloned
				loadStatus = "loaded"
				print("[axiom] esp preview: Springtrap loaded from direct model reference — " .. partCount .. " parts")
			else
				warn("[axiom] esp preview: cfg.Model provided but has 0 BaseParts or failed to clone")
			end
		end

		-- Option 2: Search ReplicatedStorage and Workspace for pre-placed Springtrap model
		if not rigSource then
			local searchContainers = {
				workspace,
				game:GetService("ReplicatedStorage"),
			}
			local namesToFind = { "SpringTrap-Killer", "Springtrap", "SpringTrap", "springtrap" }

			for _, container in ipairs(searchContainers) do
				for _, name in ipairs(namesToFind) do
					local found = container:FindFirstChild(name)
					if found and (found:IsA("Model") or found:IsA("Folder")) then
						local cloned, partCount = prepareModel(found)
						if cloned then
							rigSource = cloned
							loadStatus = "loaded"
							print("[axiom] esp preview: Springtrap loaded from " .. container.Name .. "/" .. name .. " — " .. partCount .. " parts")
							break
						end
					end
				end
				if rigSource then break end

				-- Fuzzy match on children names
				for _, child in ipairs(container:GetChildren()) do
					if (child:IsA("Model") or child:IsA("Folder")) and string.find(child.Name:lower(), "springtrap") then
						local cloned, partCount = prepareModel(child)
						if cloned then
							rigSource = cloned
							loadStatus = "loaded"
							print("[axiom] esp preview: Springtrap matched in " .. container.Name .. " as " .. child.Name .. " — " .. partCount .. " parts")
							break
						end
					end
				end
				if rigSource then break end
			end
		end

		-- Option 3: Load from Roblox Asset ID (Executors / Elevated Studio context)
		if not rigSource then
			local ok, loaded = pcall(function()
				local uri = "rbxassetid://" .. tostring(targetModelId)
				if typeof(getobjects) == "function" then
					local res = getobjects(uri)
					if typeof(res) == "table" and res[1] then return res[1] end
				end
				local res = game:GetObjects(uri)
				if typeof(res) == "table" and res[1] then return res[1] end
				return nil
			end)

			if (not ok or not loaded) then
				pcall(function()
					local insert = game:GetService("InsertService")
					local res = insert:LoadAsset(tonumber(targetModelId))
					if res then loaded = res end
				end)
			end

			if loaded then
				local cloned, partCount = prepareModel(loaded)
				if cloned then
					rigSource = cloned
					loadStatus = "loaded"
					print("[axiom] esp preview: Real Springtrap mesh (ID: " .. tostring(targetModelId) .. ") loaded — " .. partCount .. " parts")
				else
					loadStatus = "empty"
					warn("[axiom] esp preview: Springtrap asset loaded but contained 0 BaseParts")
				end
			else
				loadStatus = "error"
				warn("[axiom] esp preview: Could not stream Springtrap asset (" .. tostring(targetModelId) .. ") — using fallback rig. (Tip: In Roblox Studio, place SpringTrap-Killer in ReplicatedStorage or Workspace)")
			end
		end
	end

	-- Build a fallback blocky rig (used if the real mesh could not stream)
	if not rigSource then
		local m = Instance.new("Model")
		m.Name = "SpringtrapFallback"
		local function part(name, size, cf)
			local p = Instance.new("Part")
			p.Name = name
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CastShadow = false
			p.Size = size
			p.CFrame = cf
			p.Color = Library.Theme.Accent1
			p.Material = Enum.Material.SmoothPlastic
			p.Parent = m
			return p
		end
		part("Torso", Vector3.new(2, 2.6, 1), CFrame.new(0, 3.3, 0))
		part("Head", Vector3.new(1.5, 1.5, 1.2), CFrame.new(0, 5.15, 0))
		part("EarL", Vector3.new(0.35, 1.1, 0.3), CFrame.new(0.45, 6.2, 0) * CFrame.Angles(0, 0, math.rad(8)))
		part("EarR", Vector3.new(0.35, 1.1, 0.3), CFrame.new(-0.45, 6.2, 0) * CFrame.Angles(0, 0, math.rad(-8)))
		part("ArmL", Vector3.new(0.55, 2.4, 0.55), CFrame.new(1.35, 3.5, 0))
		part("ArmR", Vector3.new(0.55, 2.4, 0.55), CFrame.new(-1.35, 3.5, 0))
		part("LegL", Vector3.new(0.7, 2, 0.7), CFrame.new(0.45, 1, 0))
		part("LegR", Vector3.new(0.7, 2, 0.7), CFrame.new(-0.45, 1, 0))
		rigSource = m
		loadStatus = "fallback"
	end

	-- Show load path on the panel header so users see what rendered
	header.Text = (cfg.Title or "esp preview") .. " · " .. loadStatus

	-- Single ViewportFrame with WorldModel
	local viewport = nil
	local rigClone = nil
	local renderConn = nil

	do
		local vp = Instance.new("ViewportFrame")
		vp.Size = UDim2.fromScale(1, 1)
		vp.BackgroundTransparency = 1
		vp.Active = true -- sink mouse input so drag-to-rotate receives events
		-- Balanced lighting with specular depth for 3D textures
		vp.Ambient = Color3.fromRGB(120, 120, 125)
		vp.LightColor = Color3.fromRGB(245, 245, 250)
		vp.LightDirection = Vector3.new(-1, -1.6, -2)
		vp.ImageTransparency = 0
		vp.Parent = mannequin
		viewport = vp

		-- WorldModel containing the rig
		local wm = Instance.new("WorldModel")
		rigClone = rigSource:Clone()
		rigClone.Name = "PreviewRig"
		rigClone.Parent = wm
		wm.Parent = vp

		-- Normalize model position: calculate center of VISIBLE parts only!
		local minB = Vector3.new(math.huge, math.huge, math.huge)
		local maxB = Vector3.new(-math.huge, -math.huge, -math.huge)
		local countVis = 0

		for _, d in ipairs(rigClone:GetDescendants()) do
			if d:IsA("BasePart") then
				-- Ignore giant invisible collision capsules / hitboxes
				if d.Transparency < 0.95 and d.Size.Magnitude < 80 then
					countVis = countVis + 1
					local cf = d.CFrame
					local half = d.Size * 0.5
					local corners = {
						cf:PointToWorldSpace(Vector3.new( half.X,  half.Y,  half.Z)),
						cf:PointToWorldSpace(Vector3.new( half.X,  half.Y, -half.Z)),
						cf:PointToWorldSpace(Vector3.new( half.X, -half.Y,  half.Z)),
						cf:PointToWorldSpace(Vector3.new( half.X, -half.Y, -half.Z)),
						cf:PointToWorldSpace(Vector3.new(-half.X,  half.Y,  half.Z)),
						cf:PointToWorldSpace(Vector3.new(-half.X,  half.Y, -half.Z)),
						cf:PointToWorldSpace(Vector3.new(-half.X, -half.Y,  half.Z)),
						cf:PointToWorldSpace(Vector3.new(-half.X, -half.Y, -half.Z)),
					}
					for _, c in ipairs(corners) do
						minB = Vector3.new(math.min(minB.X, c.X), math.min(minB.Y, c.Y), math.min(minB.Z, c.Z))
						maxB = Vector3.new(math.max(maxB.X, c.X), math.max(maxB.Y, c.Y), math.max(maxB.Z, c.Z))
					end
				else
					if d.Transparency >= 0.95 then
						d.Transparency = 1
					end
				end
			end
		end

		local visualCenter, visualSize
		if countVis > 0 then
			visualCenter = (minB + maxB) * 0.5
			visualSize = maxB - minB
		else
			local ok, cf, sz = pcall(function() return rigClone:GetBoundingBox() end)
			visualCenter = (ok and cf.Position) or Vector3.zero
			visualSize = (ok and sz) or Vector3.new(2, 6, 2)
		end

		-- Center all parts at origin (0, 0, 0) ONCE
		for _, part in ipairs(rigClone:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CFrame = CFrame.new(-visualCenter) * part.CFrame
			end
		end

		-- Camera auto-fit: frame the rig cleanly at origin (0, 0, 0)
		local cam = Instance.new("Camera")
		cam.Parent = vp
		cam.FieldOfView = 48
		local h = math.max(visualSize.Y, 1.5)
		local w = math.max(visualSize.X, visualSize.Z, 1)
		local fitH = math.max(h, w * 1.45)
		local fovRad = math.rad(cam.FieldOfView * 0.5)
		local camDist = math.max((fitH * 0.5) / math.tan(fovRad) * 1.15, 4)

		cam.CFrame = CFrame.lookAt(Vector3.new(0, 0, camDist), Vector3.zero)
		vp.CurrentCamera = cam

		-- Dynamic Skeet & LuckyHub Style ESP Elements driven by 3D-to-2D projection
		-- TargetHolder
		local espBox = New("Frame", {
			Size = UDim2.fromOffset(106, 172),
			Position = UDim2.fromOffset(0, 0),
			AnchorPoint = Vector2.new(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 65,
			Parent = mannequin,
		})

		-- BoxGlow (9-slice box glow matching esp (1).txt)
		local boxGlow = New("ImageLabel", {
			Image = "rbxassetid://110204605000367",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79)),
			Position = UDim2.fromOffset(-21, -21),
			Size = UDim2.new(1, 42, 1, 42),
			BackgroundTransparency = 1,
			ImageTransparency = 0.65,
			BorderSizePixel = 0,
			ZIndex = 64,
			Visible = true,
			Parent = espBox,
		})
		local boxGlowGrad = New("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(216, 126, 157)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 126, 157)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.75),
				NumberSequenceKeypoint.new(1, 0.75),
			}),
			Parent = boxGlow,
		})

		-- Outer black outline (1px)
		New("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = espBox,
		})

		-- Main colored box stroke
		local bboxMain = New("Frame", {
			Size = UDim2.new(1, -2, 1, -2),
			Position = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 66,
			Parent = espBox,
		})
		local bboxStroke = New("UIStroke", {
			Color = Color3.fromRGB(216, 126, 157),
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = bboxMain,
		})

		-- Inner black outline (1px)
		local bboxInner = New("Frame", {
			Size = UDim2.new(1, -2, 1, -2),
			Position = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 67,
			Parent = bboxMain,
		})
		New("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = bboxInner,
		})

		-- Box Fill (from esp (1).txt: Color3.fromRGB(216, 126, 157), transparency gradient 1 to 0.5)
		local boxFill = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.fromRGB(216, 126, 157),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 65,
			Visible = true,
			Parent = espBox,
		})
		local boxFillGrad = New("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(216, 126, 157)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 126, 157)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.5),
			}),
			Parent = boxFill,
		})

		-- Holders matching esp (1).txt structure:
		-- TopHolder (Name)
		local topHolder = New("Frame", {
			Size = UDim2.new(1, 4, 0, 0),
			Position = UDim2.new(0, -2, 0, -5),
			AnchorPoint = Vector2.new(0, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 68,
			Parent = espBox,
		})
		New("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = topHolder,
		})
		local topTextHolder = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = topHolder,
		})
		New("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = topTextHolder,
		})
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 2),
			Parent = topTextHolder,
		})

		local nameLbl = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Font = Library.Theme.FontBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Text = "springtrap",
			TextXAlignment = Enum.TextXAlignment.Center,
			Visible = true,
			ZIndex = 68,
			Parent = topTextHolder,
		})

		-- BottomHolder (Distance, Weapon, ArmorBar)
		local bottomHolder = New("Frame", {
			Size = UDim2.new(1, 4, 0, 0),
			Position = UDim2.new(0, -2, 1, 3),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 68,
			Parent = espBox,
		})
		New("UIListLayout", {
			Padding = UDim.new(0, 1),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = bottomHolder,
		})

		-- ArmorBar in BottomHolder
		local armorBarHolder = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Visible = true,
			Parent = bottomHolder,
		})
		New("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 1),
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = armorBarHolder,
		})
		New("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			Parent = armorBarHolder,
		})
		local armorBarOutline = New("Frame", {
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 68,
			Parent = armorBarHolder,
		})
		local armorBarFill = New("Frame", {
			Size = UDim2.new(0.85, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(52, 131, 235),
			BorderSizePixel = 0,
			ZIndex = 69,
			Parent = armorBarOutline,
		})

		local bottomTextHolder = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Parent = bottomHolder,
		})
		New("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = bottomTextHolder,
		})
		New("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			Parent = bottomTextHolder,
		})

		-- Distance label
		local distLbl = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Font = Library.Theme.Font,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Text = "82st",
			TextXAlignment = Enum.TextXAlignment.Center,
			Visible = true,
			ZIndex = 68,
			Parent = bottomTextHolder,
		})

		-- Weapon label
		local weaponLbl = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Font = Library.Theme.Font,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Text = "axe",
			TextXAlignment = Enum.TextXAlignment.Center,
			Visible = true,
			ZIndex = 68,
			Parent = bottomTextHolder,
		})

		-- LeftHolder (HealthBar)
		local leftHolder = New("Frame", {
			Size = UDim2.new(0, 0, 1, 4),
			Position = UDim2.new(0, -4, 0, -2),
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 68,
			Parent = espBox,
		})
		New("UIPadding", {
			PaddingRight = UDim.new(0, 1),
			Parent = leftHolder,
		})
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = leftHolder,
		})
		local leftBarHolder = New("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = true,
			Parent = leftHolder,
		})
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 1),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = leftBarHolder,
		})

		local healthBarBg = New("Frame", {
			Size = UDim2.new(0, 2, 1, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Visible = true,
			ZIndex = 68,
			Parent = leftBarHolder,
		})
		local healthBarFill = New("Frame", {
			Size = UDim2.new(1, 0, 0.72, 0),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(131, 245, 78),
			BorderSizePixel = 0,
			ZIndex = 69,
			Parent = healthBarBg,
		})
		local healthGrad = New("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(131, 245, 78)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(252, 71, 77)),
			}),
			Parent = healthBarFill,
		})

		local healthText = New("TextLabel", {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(0, -3, 0.28, 0),
			BackgroundTransparency = 1,
			Font = Library.Theme.Font,
			TextSize = 10,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Text = "72",
			Visible = true,
			ZIndex = 70,
			Parent = healthBarBg,
		})

		-- RightHolder (Flags)
		local rightHolder = New("Frame", {
			Size = UDim2.new(0, 0, 1, 4),
			Position = UDim2.new(1, 8, 0, -2),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 68,
			Parent = espBox,
		})
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = rightHolder,
		})
		local rightTextHolder = New("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Parent = rightHolder,
		})
		New("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = rightTextHolder,
		})
		New("UIPadding", {
			PaddingTop = UDim.new(0, -3),
			Parent = rightTextHolder,
		})
		local flagsLbl = New("TextLabel", {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Font = Library.Theme.Font,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Text = "moving\njumping",
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = true,
			ZIndex = 68,
			Parent = rightTextHolder,
		})

		-- Store refs for flag binding
		self.Boxes = {
			BBox = espBox,
			BBoxStroke = bboxStroke,
			BBoxGlow = boxGlow,
			BBoxGlowGrad = boxGlowGrad,
			BBoxFill = boxFill,
			BBoxFillGrad = boxFillGrad,
			Name = nameLbl,
			HealthBg = healthBarBg,
			HealthFill = healthBarFill,
			HealthText = healthText,
			Dist = distLbl,
			Weapon = weaponLbl,
			Flags = flagsLbl,
			ArmorBg = armorBarHolder,
			ArmorFill = armorBarFill,
		}

		-- Cache model part visual bounds corners for projection
		local cachedPartCorners = {}
		for _, part in ipairs(rigClone:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 0.95 and part.Size.Magnitude < 80 then
				local sz = part.Size * 0.5
				local pcf = part.CFrame
				local localCorners = {
					Vector3.new( sz.X,  sz.Y,  sz.Z),
					Vector3.new( sz.X,  sz.Y, -sz.Z),
					Vector3.new( sz.X, -sz.Y,  sz.Z),
					Vector3.new( sz.X, -sz.Y, -sz.Z),
					Vector3.new(-sz.X,  sz.Y,  sz.Z),
					Vector3.new(-sz.X,  sz.Y, -sz.Z),
					Vector3.new(-sz.X, -sz.Y,  sz.Z),
					Vector3.new(-sz.X, -sz.Y, -sz.Z),
				}
				for _, lc in ipairs(localCorners) do
					table.insert(cachedPartCorners, pcf:PointToWorldSpace(lc))
				end
			end
		end
		if #cachedPartCorners == 0 then
			local hsz = visualSize * 0.5
			cachedPartCorners = {
				Vector3.new( hsz.X,  hsz.Y,  hsz.Z),
				Vector3.new( hsz.X,  hsz.Y, -hsz.Z),
				Vector3.new( hsz.X, -hsz.Y,  hsz.Z),
				Vector3.new( hsz.X, -hsz.Y, -hsz.Z),
				Vector3.new(-hsz.X,  hsz.Y,  hsz.Z),
				Vector3.new(-hsz.X,  hsz.Y, -hsz.Z),
				Vector3.new(-hsz.X, -hsz.Y,  hsz.Z),
				Vector3.new(-hsz.X, -hsz.Y, -hsz.Z),
			}
		end

		-- ZERO-LAG 3D XYZ ROTATION ORBIT & LIVE BOUNDING BOX PROJECTION
		local hpAnimTime = 0
		renderConn = RunService.RenderStepped:Connect(function(dt)
			if Library.Unloaded or not mannequin.Parent or not outer.Parent then
				if renderConn then renderConn:Disconnect() renderConn = nil end
				return
			end
			spin = (spin + dt * 0.65) % (math.pi * 2)
			hpAnimTime = hpAnimTime + dt

			-- Full 3D Multi-Axis (X, Y, Z) smooth continuous rotation
			local yaw = spin + manualYaw
			local pitch = math.rad(manualPitch) + math.sin(spin * 0.75) * math.rad(14)
			local roll = math.sin(spin * 0.5) * math.rad(8)

			local camRot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.Angles(0, 0, roll)
			local camPos = (camRot * CFrame.new(0, 0, camDist)).Position
			cam.CFrame = CFrame.lookAt(camPos, Vector3.zero, camRot.UpVector)

			-- Project 3D Model Corners into Viewport 2D Screen Space
			local viewW = mannequin.AbsoluteSize.X
			local viewH = mannequin.AbsoluteSize.Y
			if viewW > 10 and viewH > 10 then
				local camCF = cam.CFrame
				local fov = math.rad(cam.FieldOfView)
				local tanHalfFov = math.tan(fov * 0.5)
				local aspectRatio = viewW / viewH

				local minX, maxX = math.huge, -math.huge
				local minY, maxY = math.huge, -math.huge

				for _, wPos in ipairs(cachedPartCorners) do
					local camPoint = camCF:PointToObjectSpace(wPos)
					local depth = -camPoint.Z
					if depth > 0.01 then
						local normY = camPoint.Y / (depth * tanHalfFov)
						local normX = camPoint.X / (depth * tanHalfFov * aspectRatio)

						local px = (normX + 1) * 0.5 * viewW
						local py = (1 - normY) * 0.5 * viewH

						if px < minX then minX = px end
						if px > maxX then maxX = px end
						if py < minY then minY = py end
						if py > maxY then maxY = py end
					end
				end

				if maxX > minX and maxY > minY then
					local padX = 3
					local padY = 3
					local boxW = math.clamp((maxX - minX) + (padX * 2), 24, viewW)
					local boxH = math.clamp((maxY - minY) + (padY * 2), 32, viewH)
					local boxX = math.clamp(minX - padX, 0, viewW - boxW)
					local boxY = math.clamp(minY - padY, 0, viewH - boxH)

					espBox.Position = UDim2.fromOffset(math.floor(boxX + 0.5), math.floor(boxY + 0.5))
					espBox.Size = UDim2.fromOffset(math.floor(boxW + 0.5), math.floor(boxH + 0.5))
				end
			end

			-- Dynamic health bar animation: cycles smoothly between low (red) and high (green)
			local animatedHp = 0.5 + 0.48 * math.sin(hpAnimTime * 2.2)
			healthBarFill.Size = UDim2.new(1, 0, animatedHp, 0)
			healthText.Text = tostring(math.floor(animatedHp * 100))
			healthText.Position = UDim2.new(0, -3, 1 - animatedHp, 0)
			healthText.Visible = (animatedHp < 0.98)

			-- Smooth Hue fade from Red (0°) at 0% HP to Bright Green (120°) at 100% HP
			local hue = (animatedHp * 0.33) -- 0.0 (pure red) -> 0.33 (pure green)
			healthBarFill.BackgroundColor3 = Color3.fromHSV(hue, 0.88, 0.95)

			-- Dynamic Armor Bar animation
			local animatedArmor = 0.5 + 0.45 * math.cos(hpAnimTime * 1.8)
			armorBarFill.Size = UDim2.new(animatedArmor, 0, 1, 0)

			-- Live sync with menu flags (automatically reflects toggle & colorpicker changes!)
			if Library.Flags then
				if Library.Flags.esp_box ~= nil then
					espBox.Visible = (Library.Flags.esp_box == true)
				end
				if Library.Flags.esp_name ~= nil then nameLbl.Visible = (Library.Flags.esp_name == true) end
				if Library.Flags.esp_health ~= nil then leftBarHolder.Visible = (Library.Flags.esp_health == true) end
				if Library.Flags.esp_distance ~= nil then distLbl.Visible = (Library.Flags.esp_distance == true) end
				if Library.Flags.esp_weapon ~= nil then weaponLbl.Visible = (Library.Flags.esp_weapon == true) end
				if Library.Flags.esp_flags ~= nil then flagsLbl.Visible = (Library.Flags.esp_flags == true) end
				if Library.Flags.esp_armor ~= nil then armorBarHolder.Visible = (Library.Flags.esp_armor == true) end
				if Library.Flags.esp_glow ~= nil then boxGlow.Visible = (Library.Flags.esp_glow == true) end
				if Library.Flags.esp_fill ~= nil then boxFill.Visible = (Library.Flags.esp_fill == true) end

				local curCol = Library.Flags.esp_tracer_col or Library.Theme.Accent1
				if curCol then
					bboxStroke.Color = curCol
					boxGlowGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, curCol),
						ColorSequenceKeypoint.new(1, curCol),
					})
					boxFillGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, curCol),
						ColorSequenceKeypoint.new(1, curCol),
					})
				end
			end
		end)
		table.insert(Library.Connections, renderConn)
	end

	-- Method: toggle preview elements driven by external ESP flags
	function self:Set(flagState)
		flagState = flagState or {}
		if rigClone and (loadStatus == "fallback" or cfg.RecolorMesh == true) then
			local rigColor = flagState.Color or Library.Theme.Accent1
			for _, d in ipairs(rigClone:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Color = rigColor
				end
			end
		end
		local boxes = self.Boxes
		if boxes then
			if flagState.Box ~= nil then boxes.BBox.Visible = flagState.Box == true end
			if flagState.Name ~= nil then boxes.Name.Visible = flagState.Name == true end
			if flagState.Health ~= nil then boxes.HealthBg.Parent.Visible = flagState.Health == true end
			if flagState.Distance ~= nil then boxes.Dist.Visible = flagState.Distance == true end
			if flagState.Weapon ~= nil then boxes.Weapon.Visible = flagState.Weapon == true end
			if flagState.Flags ~= nil then boxes.Flags.Visible = flagState.Flags == true end
			if flagState.Armor ~= nil then boxes.ArmorBg.Visible = flagState.Armor == true end
			if flagState.Glow ~= nil then boxes.BBoxGlow.Visible = flagState.Glow == true end
			if flagState.Fill ~= nil then boxes.BBoxFill.Visible = flagState.Fill == true end

			if flagState.ShowName then boxes.Name.Text = tostring(flagState.ShowName) end
			if flagState.ShowDist then boxes.Dist.Text = tostring(flagState.ShowDist) end
			if flagState.ShowWeapon then boxes.Weapon.Text = tostring(flagState.ShowWeapon) end
			if flagState.ShowFlags then boxes.Flags.Text = tostring(flagState.ShowFlags) end

			if flagState.HealthValue then
				local val = math.clamp(flagState.HealthValue, 0, 1)
				boxes.HealthFill.Size = UDim2.new(1, 0, val, 0)
				boxes.HealthText.Text = tostring(math.floor(val * 100))
				boxes.HealthText.Position = UDim2.new(0, -3, 1 - val, 0)
				boxes.HealthText.Visible = (val < 0.98)
			end
			if flagState.ArmorValue then
				boxes.ArmorFill.Size = UDim2.new(math.clamp(flagState.ArmorValue, 0, 1), 0, 1, 0)
			end
			if flagState.Color then
				boxes.BBoxStroke.Color = flagState.Color
				if boxes.BBoxGlowGrad then
					boxes.BBoxGlowGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, flagState.Color),
						ColorSequenceKeypoint.new(1, flagState.Color),
					})
				end
				if boxes.BBoxFillGrad then
					boxes.BBoxFillGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, flagState.Color),
						ColorSequenceKeypoint.new(1, flagState.Color),
					})
				end
			end
		end
	end

-- Drag on header, lock prevents it
local dragging, dragStart, startPos
local function onDragStart(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and not locked then
		dragging = true
		dragStart = input.Position
		startPos = outer.Position
	end
end
header.InputBegan:Connect(onDragStart)
table.insert(Library.Connections, UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		outer.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
	end
end))
table.insert(Library.Connections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
		dragging = false
		Library.Flags["__esppreview_pos"] = { X = outer.Position.X.Offset, Y = outer.Position.Y.Offset }
	end
end))

-- Drag-to-rotate / Pan on the viewport
-- Left Click Drag: Rotates model (X = yaw horizontally, Y = pitch vertically, all directions)
-- Right Click Drag: Drags preview window freely in every direction (horizontally and vertically)
	if viewport then
		local rotActive, rotStart, startYaw, startPitch = false, nil, 0, 0
		local vpDragActive, vpDragStart, vpStartPos = false, nil, nil

		viewport.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				rotActive = true
				rotStart = input.Position
				startYaw, startPitch = manualYaw, manualPitch
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 and not locked then
				vpDragActive = true
				vpDragStart = input.Position
				vpStartPos = outer.Position
			end
		end)
		viewport.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				rotActive = false
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 and vpDragActive then
				vpDragActive = false
				Library.Flags["__esppreview_pos"] = { X = outer.Position.X.Offset, Y = outer.Position.Y.Offset }
			end
		end)
		table.insert(Library.Connections, UserInputService.InputChanged:Connect(function(input)
			if rotActive and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - rotStart
				manualYaw = startYaw + (delta.X * 0.01)
				manualPitch = math.clamp(startPitch + (delta.Y * 0.01), -80, 80)
			elseif vpDragActive and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - vpDragStart
				outer.Position = UDim2.fromOffset(vpStartPos.X.Offset + delta.X, vpStartPos.Y.Offset + delta.Y)
			end
		end))
		table.insert(Library.Connections, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton2 and vpDragActive then
				vpDragActive = false
				Library.Flags["__esppreview_pos"] = { X = outer.Position.X.Offset, Y = outer.Position.Y.Offset }
			end
		end))
	end

	-- Draggable mannequin canvas (background drag = move whole panel horizontally and vertically in every direction)
	mannequin.InputBegan:Connect(onDragStart)

function self:Destroy()
	if outer and outer.Parent then outer:Destroy() end
	Library.EspPreview = nil
	end

Library.EspPreview = self
return self
end

--============================================================================--
-- NOTIFICATIONS
--============================================================================--
local notifHolder = New("Frame", {
	Name = "NotifHolder",
	Size = UDim2.new(0, 260, 1, -40),
	Position = UDim2.new(1, -280, 0, 20),
	BackgroundTransparency = 1,
	ZIndex = 90,
	Parent = screenGui,
})
New("UIListLayout", {
	Padding = UDim.new(0, 8),
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = notifHolder,
})

function Library:Notify(cfg)
	local title    = cfg.Title or "Notification"
	local text     = cfg.Text or ""
	local dur      = cfg.Duration or 3.5
	local nType    = cfg.Type or "Info"
	local iconId   = cfg.Icon or (nType == "Success" and Library.Icons.Check or (nType == "Warning" and Library.Icons.Alert or Library.Icons.Info))

	local notifOuter, notifInner = Util.CreateHardBorder(notifHolder, UDim2.fromOffset(270, 56), nil, Library.Theme.MainTop, Library.Theme.MainBottom, true)
	notifOuter.ClipsDescendants = true
	notifOuter.Position = UDim2.fromOffset(60, 0)
	Util.AddSkeetGradientBar(notifInner, 2)

	local iconBadge = New("ImageLabel", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(8, 7),
		BackgroundTransparency = 1,
		Image = iconId,
		ImageColor3 = (nType == "Warning" or nType == "Error") and Library.Theme.Risky or Library.Theme.Accent1,
		Parent = notifInner,
	})
	if nType ~= "Warning" and nType ~= "Error" then
		Util.RegisterTheme(iconBadge, "ImageColor3", "AccentColor")
	end

	local titleLbl = New("TextLabel", {
		Size = UDim2.new(1, -34, 0, 16),
		Position = UDim2.fromOffset(28, 6),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = Library.Theme.FontSize,
		TextColor3 = (nType == "Warning" or nType == "Error") and Library.Theme.Risky or Library.Theme.Accent1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = title,
		Parent = notifInner,
	})
	if nType ~= "Warning" and nType ~= "Error" then
		Util.RegisterTheme(titleLbl, "TextColor3", "AccentColor")
	end

	local textLbl = New("TextLabel", {
		Size = UDim2.new(1, -16, 0, 24),
		Position = UDim2.fromOffset(8, 24),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = Library.Theme.FontSize - 1,
		TextColor3 = Library.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextWrapped = true,
		Text = text,
		Parent = notifInner,
	})
	Util.RegisterTheme(textLbl, "TextColor3", "FontColor")

	local timerBar = New("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		Position = UDim2.new(0, 0, 1, -2),
		BackgroundColor3 = (nType == "Warning" or nType == "Error") and Library.Theme.Risky or Library.Theme.Accent1,
		BorderSizePixel = 0,
		Parent = notifInner,
	})
	if nType ~= "Warning" and nType ~= "Error" then
		Util.RegisterTheme(timerBar, "BackgroundColor3", "AccentColor")
	end

	-- Slide-in animation
	Util.Tween(notifOuter, 0.22, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	Util.Tween(timerBar, dur, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

	task.delay(dur, function()
		local out = Util.Tween(notifOuter, 0.2, { Position = UDim2.fromOffset(120, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		out.Completed:Connect(function() notifOuter:Destroy() end)
	end)
end

--============================================================================--
-- SKEETUI AUTHENTIC GAME LAUNCHER / PRE-LOADER
--============================================================================--
function Library:CreateLoader(cfg)
	cfg = cfg or {}
	local title        = cfg.Title or "Axiom | Gamesense"
	local subTitle     = cfg.SubTitle or "External Client Loader"
	local autoLoad     = cfg.AutoLoad or false
	local autoLoadSecs = cfg.AutoLoadDelay or 2.5
	local onLoaded     = cfg.OnLoaded
	local onExit       = cfg.OnExit

	local gameName = "Unknown Game"
	local updatedStr = "Recent"
	pcall(function()
		local mkt = game:GetService("MarketplaceService")
		local info = mkt:GetProductInfo(game.PlaceId)
		if info then
			if info.Name then gameName = info.Name end
			if info.Updated then
				local s = tostring(info.Updated)
				local yr, mo, dy, hr, mn = s:match("(%d+)-(%d+)-(%d+)T(%d+):(%d+)")
				if yr then
					updatedStr = yr .. "/" .. mo .. "/" .. dy .. " " .. tonumber(hr) .. ":" .. mn
				else
					updatedStr = s
				end
			end
		end
	end)

	local loaderContainer = New("Frame", {
		Name = "AxiomLoaderContainer",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 500,
		Parent = screenGui,
	})

	local loaderBlur = nil
	pcall(function()
		local lighting = game:GetService("Lighting")
		loaderBlur = Instance.new("BlurEffect")
		loaderBlur.Name = "AxiomLoaderBlur"
		loaderBlur.Size = 12
		loaderBlur.Parent = lighting
	end)

	local loaderOuter, loaderInner = Util.CreateHardBorder(
		loaderContainer,
		UDim2.fromOffset(580, 410),
		UDim2.fromScale(0.5, 0.5),
		Library.Theme.MainTop,
		Library.Theme.MainBottom,
		true
	)
	loaderOuter.AnchorPoint = Vector2.new(0.5, 0.5)
	loaderOuter.ZIndex = 502
	loaderOuter.ClipsDescendants = true

	local loaderScale = New("UIScale", { Scale = 0.94, Parent = loaderOuter })
	Util.Tween(loaderScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	Util.AddSkeetGradientBar(loaderInner, 3)

	-- Top Brand Bar
	local topBar = New("Frame", {
		Size = UDim2.new(1, -6, 0, 26),
		Position = UDim2.fromOffset(3, 4),
		BackgroundColor3 = Color3.fromRGB(18, 18, 22),
		BorderSizePixel = 0,
		ZIndex = 504,
		Parent = loaderInner,
	})

	local titleLbl = New("TextLabel", {
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = Library.Theme.FontSize + 1,
		TextColor3 = Library.Theme.Accent1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.lower(title .. " — " .. subTitle),
		ZIndex = 505,
		Parent = topBar,
	})
	Util.RegisterTheme(titleLbl, "TextColor3", "AccentColor")

	-- Game Banner Panel
	local gamePanel = New("Frame", {
		Size = UDim2.new(0, 340, 0, 175),
		Position = UDim2.fromOffset(12, 38),
		BackgroundColor3 = Color3.fromRGB(16, 16, 20),
		BorderSizePixel = 0,
		ZIndex = 504,
		Parent = loaderInner,
	})
	local _, gamePanelInner = Util.CreateHardBorder(gamePanel, UDim2.fromScale(1, 1), nil, Color3.fromRGB(22, 22, 28), Color3.fromRGB(16, 16, 20))

	local gameIconOuter = New("Frame", {
		Size = UDim2.fromOffset(68, 68),
		Position = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Color3.fromRGB(10, 10, 12),
		BorderSizePixel = 0,
		ZIndex = 506,
		Parent = gamePanelInner,
	})
	Util.CreateHardBorder(gameIconOuter, UDim2.fromScale(1, 1), nil, Color3.fromRGB(12, 12, 14), Color3.fromRGB(8, 8, 10))

	local gameIconImg = New("ImageLabel", {
		Size = UDim2.new(1, -4, 1, -4),
		Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = Library.Theme.Accent1,
		BorderSizePixel = 0,
		Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 508,
		Parent = gameIconOuter,
	})

	local gameTitle = New("TextLabel", {
		Size = UDim2.new(1, -94, 0, 20),
		Position = UDim2.fromOffset(88, 10),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = 13,
		TextColor3 = Library.Theme.Accent1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = gameName,
		ZIndex = 506,
		Parent = gamePanelInner,
	})
	Util.RegisterTheme(gameTitle, "TextColor3", "AccentColor")

	local updateLbl = New("TextLabel", {
		Size = UDim2.new(1, -94, 0, 16),
		Position = UDim2.fromOffset(88, 32),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = 11,
		TextColor3 = Library.Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "updated: " .. updatedStr,
		ZIndex = 506,
		Parent = gamePanelInner,
	})

	local placeIdLbl = New("TextLabel", {
		Size = UDim2.new(1, -94, 0, 16),
		Position = UDim2.fromOffset(88, 50),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = 11,
		TextColor3 = Library.Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "place id: " .. tostring(game.PlaceId),
		ZIndex = 506,
		Parent = gamePanelInner,
	})

	-- Account details line
	local sepLine = New("Frame", {
		Size = UDim2.new(1, -20, 0, 1),
		Position = UDim2.fromOffset(10, 88),
		BackgroundColor3 = Library.Theme.MidBorder,
		BorderSizePixel = 0,
		ZIndex = 506,
		Parent = gamePanelInner,
	})

	local userLbl = New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.fromOffset(10, 96),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = 12,
		TextColor3 = Library.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "authenticated: " .. LocalPlayer.Name .. " (" .. tostring(LocalPlayer.UserId) .. ")",
		ZIndex = 506,
		Parent = gamePanelInner,
	})

	local pingLbl = New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.fromOffset(10, 116),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = 11,
		TextColor3 = Library.Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "build: axiom v" .. Library.Version .. " [production release]",
		ZIndex = 506,
		Parent = gamePanelInner,
	})

	local statusBadge = New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.fromOffset(10, 138),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(120, 220, 120),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "● status: secured & undetected",
		ZIndex = 506,
		Parent = gamePanelInner,
	})

	-- Right Action Buttons Panel
	local actionPanel = New("Frame", {
		Size = UDim2.new(1, -374, 0, 175),
		Position = UDim2.fromOffset(362, 38),
		BackgroundColor3 = Color3.fromRGB(16, 16, 20),
		BorderSizePixel = 0,
		ZIndex = 504,
		Parent = loaderInner,
	})
	local _, actionInner = Util.CreateHardBorder(actionPanel, UDim2.fromScale(1, 1), nil, Color3.fromRGB(22, 22, 28), Color3.fromRGB(16, 16, 20))

	local function makeSkeetButton(parent, pos, size, label, isAccent)
		local btnOuter, btnInner = Util.CreateHardBorder(
			parent,
			size,
			pos,
			isAccent and Color3.fromRGB(36, 48, 30) or Color3.fromRGB(36, 36, 42),
			isAccent and Color3.fromRGB(20, 28, 18) or Color3.fromRGB(24, 24, 28)
		)
		btnOuter.ZIndex = 506

		local btnLbl = New("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Library.Theme.FontBold,
			TextSize = 12,
			TextColor3 = isAccent and Library.Theme.Accent1 or Library.Theme.Text,
			Text = label,
			ZIndex = 507,
			Parent = btnInner,
		})
		if isAccent then
			Util.RegisterTheme(btnLbl, "TextColor3", "AccentColor")
		end

		local hit = New("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 509,
			Parent = btnOuter,
		})

		hit.MouseEnter:Connect(function()
			Util.Tween(btnInner, 0.12, { BackgroundColor3 = isAccent and Color3.fromRGB(44, 60, 36) or Color3.fromRGB(48, 48, 56) })
		end)
		hit.MouseLeave:Connect(function()
			Util.Tween(btnInner, 0.12, { BackgroundColor3 = isAccent and Color3.fromRGB(36, 48, 30) or Color3.fromRGB(36, 36, 42) })
		end)

		return hit, btnLbl, btnInner
	end

	local loadBtn, loadLbl = makeSkeetButton(actionInner, UDim2.fromOffset(14, 16), UDim2.new(1, -28, 0, 40), "LOAD AXIOM UI", true)
	local exitBtn = makeSkeetButton(actionInner, UDim2.fromOffset(14, 64), UDim2.new(1, -28, 0, 34), "EXIT LOADER", false)

	local autoLoadInfo = New("TextLabel", {
		Size = UDim2.new(1, -28, 0, 36),
		Position = UDim2.fromOffset(14, 110),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = 11,
		TextColor3 = Library.Theme.TextDark,
		TextWrapped = true,
		Text = "press load to inject axiom interface. click exit to close safely.",
		ZIndex = 506,
		Parent = actionInner,
	})

	-- Status Log Console at Bottom
	local statusPanel = New("Frame", {
		Size = UDim2.new(1, -24, 0, 160),
		Position = UDim2.fromOffset(12, 224),
		BackgroundColor3 = Color3.fromRGB(14, 14, 18),
		BorderSizePixel = 0,
		ZIndex = 504,
		Parent = loaderInner,
	})
	local _, statusInner = Util.CreateHardBorder(statusPanel, UDim2.fromScale(1, 1), nil, Color3.fromRGB(16, 16, 20), Color3.fromRGB(12, 12, 15))

	local statusHeader = New("TextLabel", {
		Size = UDim2.new(1, -16, 0, 18),
		Position = UDim2.fromOffset(8, 6),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = 11,
		TextColor3 = Library.Theme.Accent1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "DIAGNOSTICS & SYSTEM STATUS",
		ZIndex = 506,
		Parent = statusInner,
	})
	Util.RegisterTheme(statusHeader, "TextColor3", "AccentColor")

	local logContainer = New("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -30),
		Position = UDim2.fromOffset(8, 26),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Color3.fromRGB(60, 60, 70),
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 506,
		Parent = statusInner,
	})

	local logLayout = New("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = logContainer,
	})

	local logLines = {}
	local function addLog(msg, color)
		local lbl = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundTransparency = 1,
			Font = Library.Theme.Font,
			TextSize = 11,
			TextColor3 = color or Library.Theme.TextDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "[axiom] " .. msg,
			ZIndex = 507,
			Parent = logContainer,
		})
		table.insert(logLines, lbl)
		logContainer.CanvasPosition = Vector2.new(0, 9999)
	end

	addLog("client initialized successfully.", Color3.fromRGB(140, 210, 140))
	addLog("verifying roblox place metadata... ok.", Library.Theme.TextDim)
	addLog("binding fonts & theme palettes... ready.", Library.Theme.TextDim)
	addLog("ready for user instruction.", Library.Theme.Text)

	local loaderDone = false
	local function dismissLoader(launch)
		if loaderDone then return end
		loaderDone = true

		if launch then
			addLog("injecting axiom user interface...", Library.Theme.Accent1)
			loadLbl.Text = "INJECTING..."
		end

		task.wait(0.2)
		Util.Tween(loaderContainer, 0.28, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		local t = Util.Tween(loaderScale, 0.25, { Scale = 0.90 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

		if loaderBlur then
			Util.Tween(loaderBlur, 0.25, { Size = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		end

		t.Completed:Connect(function()
			loaderContainer:Destroy()
			if loaderBlur then loaderBlur:Destroy() end
			if launch and onLoaded then
				onLoaded()
			end
		end)
	end

	loadBtn.MouseButton1Click:Connect(function()
		dismissLoader(true)
	end)

	exitBtn.MouseButton1Click:Connect(function()
		if onExit then
			onExit()
		end
		dismissLoader(false)
	end)

	if autoLoad then
		task.spawn(function()
			local rem = autoLoadSecs
			while rem > 0 and not loaderDone do
				loadLbl.Text = string.format("LOAD AXIOM UI (%.1fs)", rem)
				task.wait(0.1)
				rem = rem - 0.1
			end
			if not loaderDone then
				dismissLoader(true)
			end
		end)
	end

	return {
		Dismiss = function() dismissLoader(true) end,
		AddLog = addLog,
	}
end

--============================================================================--
-- CREATE MAIN WINDOW
--============================================================================--
function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local title   = cfg.Title or "axiom"
	local winSize = cfg.Size or UDim2.fromOffset(720, 520)

	local winOuter, winInner = Util.CreateHardBorder(screenGui, winSize, UDim2.fromScale(0.5, 0.5), Library.Theme.MainTop, Library.Theme.MainBottom, true)
	winOuter.AnchorPoint = Vector2.new(0.5, 0.5)
	winOuter.ZIndex = 10
	local winScale = New("UIScale", { Scale = 1, Parent = winOuter })

	-- Full-bleed ambient wash with animated gradient
	local animBg = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.fromRGB(22, 22, 26),
		BorderSizePixel = 0,
		ZIndex = 1,
		ClipsDescendants = true,
		Parent = winInner,
	})

	local bgGradient = New("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(30, 30, 36)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(22, 22, 26)),
			ColorSequenceKeypoint.new(1.0, Color3.fromRGB(14, 14, 17)),
		}),
		Parent = animBg,
	})

	-- Animated background gradient that slowly shifts colors
	local bgAnimationTime = 0
	table.insert(Library.Connections, RunService.RenderStepped:Connect(function(dt)
		if Library.Unloaded then return end
		bgAnimationTime = bgAnimationTime + dt * 0.3 -- Slow animation speed
		
		-- Create subtle color shifts based on time
		local colorShift = math.sin(bgAnimationTime) * 0.05
		local topColor = Color3.fromRGB(
			math.clamp(30 + colorShift * 20, 20, 40),
			math.clamp(30 + colorShift * 15, 20, 35),
			math.clamp(36 + colorShift * 10, 25, 45)
		)
		local midColor = Color3.fromRGB(
			math.clamp(22 + colorShift * 15, 15, 30),
			math.clamp(22 + colorShift * 10, 15, 28),
			math.clamp(26 + colorShift * 8, 18, 32)
		)
		local bottomColor = Color3.fromRGB(
			math.clamp(14 + colorShift * 10, 10, 20),
			math.clamp(14 + colorShift * 8, 10, 20),
			math.clamp(17 + colorShift * 5, 12, 22)
		)
		
		bgGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, topColor),
			ColorSequenceKeypoint.new(0.45, midColor),
			ColorSequenceKeypoint.new(1.0, bottomColor),
		})
		
		-- Slowly rotate the gradient for extra movement
		bgGradient.Rotation = 90 + math.sin(bgAnimationTime * 0.5) * 15
	end))

	-- Ambient Particle Dots Canvas (floating celestial particle grid)
	local dotsContainer = New("Frame", {
		Name = "ParticleDotsCanvas",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		ClipsDescendants = true,
		Parent = animBg,
	})

	local particleDots = {}
	local dotCount = 42
	for i = 1, dotCount do
		local size = (i % 3 == 0 and 3) or (i % 2 == 0 and 2) or 1
		local dot = New("Frame", {
			Size = UDim2.fromOffset(size, size),
			Position = UDim2.new(math.random(), 0, math.random(), 0),
			BackgroundColor3 = (i % 4 == 0 and Library.Theme.Accent1) or Color3.fromRGB(200, 215, 230),
			BackgroundTransparency = 0.35 + (math.random() * 0.45),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = dotsContainer,
		})
		if size > 1 then
			New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
		end
		table.insert(particleDots, {
			Obj = dot,
			X = math.random(),
			Y = math.random(),
			SpeedX = (math.random() - 0.5) * 0.018,
			SpeedY = -0.012 - (math.random() * 0.024),
			BaseAlpha = dot.BackgroundTransparency,
			PulseOffset = math.random() * math.pi * 2,
			IsAccent = (i % 4 == 0),
		})
	end

	table.insert(Library.Connections, RunService.RenderStepped:Connect(function(dt)
		if Library.Unloaded or not dotsContainer.Parent then return end
		local now = os.clock()
		for _, p in ipairs(particleDots) do
			p.X = (p.X + p.SpeedX * dt) % 1
			p.Y = p.Y + p.SpeedY * dt
			if p.Y < -0.02 then
				p.Y = 1.02
				p.X = math.random()
			end
			p.Obj.Position = UDim2.new(p.X, 0, p.Y, 0)
			local alpha = math.clamp(p.BaseAlpha + math.sin(now * 2 + p.PulseOffset) * 0.18, 0.2, 0.9)
			p.Obj.BackgroundTransparency = alpha
			if p.IsAccent then
				p.Obj.BackgroundColor3 = Library.Theme.Accent1
			end
		end
	end))

	Util.AddSkeetGradientBar(winInner, 3)
	local sidebar = New("Frame", {
		Size = UDim2.new(0, 140, 1, -6),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Library.Theme.GroupTop,
		BorderSizePixel = 0,
		ZIndex = 10,
		ClipsDescendants = true,
		Parent = winInner,
	})
	Util.RegisterTheme(sidebar, "BackgroundColor3", "MainColor")

	-- Black sidebar with a light vertical fade (no orbs / rounded blobs)
	New("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(32, 32, 36)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(24, 24, 28)),
			ColorSequenceKeypoint.new(1.0, Color3.fromRGB(16, 16, 18)),
		}),
		Parent = sidebar,
	})

	local sidebarFade = New("Frame", {
		Size = UDim2.new(1, 0, 0, 96),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Library.Theme.Accent1,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = sidebar,
	})
	Util.RegisterTheme(sidebarFade, "BackgroundColor3", "AccentColor")
	New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = sidebarFade,
	})

	-- Sidebar right edge separator with gradient fade
	local sidebarEdge = New("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, -1, 0, 0),
		BackgroundColor3 = Library.Theme.MidBorder,
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = sidebar,
	})
	New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Parent = sidebarEdge,
	})

	-- Branding section with enlarged animated Axiom logo
	local brandingSection = New("Frame", {
		Size = UDim2.new(1, 0, 0, 82),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 11,
		Parent = sidebar,
	})

	local brandIcon = New("ImageLabel", {
		Size = UDim2.fromOffset(72, 72),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = (BrandSpritesheet.Loaded and BrandSpritesheet.Uri) or (BrandGifLoaded and BrandGifFrames[1]) or Library.Icons.Shield,
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 12,
		Parent = brandingSection,
	})

	-- Gentle breathing/pulse scale effect (smoothly scales between ~0.90 and 1.05)
	local brandScale = New("UIScale", {
		Scale = 1,
		Parent = brandIcon,
	})
	task.spawn(function()
		while brandIcon and brandIcon.Parent do
			-- Smooth sine pulse: 1.0 base + 0.08 sine wave (~0.92 to 1.08 scale)
			local t = tick()
			local scale = 1 + math.sin(t * 2.2) * 0.08
			brandScale.Scale = scale
			RunService.RenderStepped:Wait()
		end
	end)

	-- Animated logo player engine (Spritesheet with 89 frames or multi-frame sequence)
	if BrandSpritesheet.Loaded then
		brandIcon.Image = BrandSpritesheet.Uri
		brandIcon.ImageRectSize = Vector2.new(BrandSpritesheet.FrameWidth, BrandSpritesheet.FrameHeight)
		task.spawn(function()
			local frame = 0
			local total = BrandSpritesheet.TotalFrames
			local cols = BrandSpritesheet.Columns
			local fw = BrandSpritesheet.FrameWidth
			local fh = BrandSpritesheet.FrameHeight
			local delay = BrandSpritesheet.Delay or 0.05
			while brandIcon and brandIcon.Parent do
				local c = frame % cols
				local r = math.floor(frame / cols)
				brandIcon.ImageRectOffset = Vector2.new(c * fw, r * fh)
				frame = (frame + 1) % total
				task.wait(delay)
			end
		end)
	elseif #BrandGifFrames > 1 then
		task.spawn(function()
			local idx = 1
			while brandIcon and brandIcon.Parent do
				brandIcon.Image = BrandGifFrames[idx]
				idx = (idx % #BrandGifFrames) + 1
				task.wait(0.05)
			end
		end)
	end

	-- Tab list in sidebar
	local sidebarTabList = New("Frame", {
		Size = UDim2.new(1, 0, 1, -92),
		Position = UDim2.fromOffset(0, 86),
		BackgroundTransparency = 1,
		ZIndex = 11,
		Parent = sidebar,
	})
	New("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = sidebarTabList,
	})

	local titleBar = New("Frame", {
		Size = UDim2.new(1, -150, 0, 32),
		Position = UDim2.fromOffset(147, 3),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = winInner,
	})

	local titleLabel = New("TextLabel", {
		Size = UDim2.new(0.4, 0, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		Font = Library.Theme.FontBold,
		TextSize = Library.Theme.FontSize + 1,
		TextColor3 = Library.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(title),
		ZIndex = 11,
		Parent = titleBar,
	})
	Util.RegisterTheme(titleLabel, "TextColor3", "FontColor")

	-- Integrated sleek search box on the right of title bar
	local searchOuter, searchInner = Util.CreateHardBorder(titleBar, UDim2.new(0, 175, 0, 22), UDim2.new(1, -185, 0.5, -11), Library.Theme.ControlTop, Library.Theme.ControlBottom)
	searchOuter.ZIndex = 11

	local searchIcon = New("ImageLabel", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.fromOffset(6, 5),
		BackgroundTransparency = 1,
		Image = Library.Icons.Search,
		ImageColor3 = Library.Theme.TextDim,
		ZIndex = 12,
		Parent = searchInner,
	})
	Util.OnTheme("TextDim", function(col) searchIcon.ImageColor3 = col end)

	local searchInput = New("TextBox", {
		Size = UDim2.new(1, -26, 1, 0),
		Position = UDim2.fromOffset(22, 0),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = Library.Theme.FontSize - 1,
		TextColor3 = Library.Theme.Text,
		Text = "",
		PlaceholderText = "search...",
		PlaceholderColor3 = Library.Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 12,
		Parent = searchInner,
	})

	searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		Library.SearchQuery = string.lower(searchInput.Text)
		local query = Library.SearchQuery
		local total = 0

		for _, control in ipairs(Library.SearchableControls) do
			if control.Row and control.SearchText then
				local matches = query == "" or string.find(control.SearchText, query, 1, true) ~= nil
				control.Row.Visible = matches
				if matches then total = total + 1 end
			end
		end

		-- Hide whole groupboxes that no longer have any visible rows
		local seen = {}
		for _, control in ipairs(Library.SearchableControls) do
			if control.Groupbox then
				seen[control.Groupbox] = (seen[control.Groupbox] or 0) + (control.Row.Visible and 1 or 0)
			end
		end
		for gb, count in pairs(seen) do
			gb.Visible = count > 0
		end

		if Library.NoResultsLabel then
			Library.NoResultsLabel.Visible = query ~= "" and total == 0
		end
	end)

	New("Frame", {
		Size = UDim2.new(1, -147, 0, 1),
		Position = UDim2.fromOffset(147, 35),
		BackgroundColor3 = Library.Theme.MidBorder,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = winInner,
	})

	-- Window dragging support from titleBar & branding
	do
		local dragging, dragStart, startPos
		local function startDrag(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				dragStart = input.Position
				startPos = winOuter.Position
			end
		end
		titleBar.InputBegan:Connect(startDrag)
		brandingSection.InputBegan:Connect(startDrag)

		UserInputService.InputChanged:Connect(function(input)
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - dragStart
				winOuter.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
		end)
	end

	table.insert(Library.Connections, UserInputService.InputBegan:Connect(function(input, gp)
		if Library.Unloaded then return end
		if not gp and input.KeyCode == Library.ToggleKey then
			if not winOuter or not winOuter.Parent then return end
			Library.Open = not Library.Open
			if Library.Open then
				-- Show blur overlay with smooth fade
				blurOverlay.Visible = true
				blurOverlay.BackgroundTransparency = 1
				Util.Tween(blurOverlay, 0.28, { BackgroundTransparency = 0.55 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				if blurEffect then
					blurEffect.Size = 0
					Util.Tween(blurEffect, 0.32, { Size = 14 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				end
				if snowLayer then snowLayer.Visible = true end

				winOuter.Visible = true
				winScale.Scale = 0.94
				winOuter.Size = winSize

				if hasCanvasGroup and winOuter:IsA("CanvasGroup") then
					winOuter.GroupTransparency = 1
					Util.Tween(winOuter, 0.28, { GroupTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				end
				Util.Tween(winScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				Util.PlaySound("open")
			else
				-- Hide blur overlay with smooth fade
				Util.Tween(blurOverlay, 0.22, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
				if blurEffect then
					Util.Tween(blurEffect, 0.22, { Size = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
				end

				if hasCanvasGroup and winOuter:IsA("CanvasGroup") then
					Util.Tween(winOuter, 0.20, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
				end
				local t = Util.Tween(winScale, 0.20, { Scale = 0.94 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
				t.Completed:Connect(function()
					winOuter.Visible = false
					winScale.Scale = 1
					if hasCanvasGroup and winOuter:IsA("CanvasGroup") then
						winOuter.GroupTransparency = 0
					end
					blurOverlay.Visible = false
					if snowLayer then snowLayer.Visible = false end
				end)
				Util.PlaySound("close")
			end
		end
	end))

	-- Single dedicated contentHolder strictly placed right of the sidebar
	local contentHolder = New("Frame", {
		Size = UDim2.new(1, -155, 1, -62),
		Position = UDim2.fromOffset(148, 38),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 10,
		Parent = winInner,
	})

	-- Soft top wash so the content area isn't a hard rectangle of color
	local contentAccentGlow = New("Frame", {
		Size = UDim2.new(1, 0, 0, 90),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Library.Theme.Accent1,
		BackgroundTransparency = 0.97,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = contentHolder,
	})
	Util.RegisterTheme(contentAccentGlow, "BackgroundColor3", "AccentColor")
	New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = contentAccentGlow,
	})

	-- "No results" feedback shown when search matches nothing
	local noResultsLbl = New("TextLabel", {
		Size = UDim2.new(1, -20, 0, 24),
		Position = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = Library.Theme.FontSize,
		TextColor3 = Library.Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "no features match your search.",
		Visible = false,
		ZIndex = 50,
		Parent = contentHolder,
	})
	Library.NoResultsLabel = noResultsLbl

	-- Sleek authentic bottom footer status bar
	local footerBar = New("Frame", {
		Size = UDim2.new(1, -6, 0, 20),
		Position = UDim2.new(0, 3, 1, -23),
		BackgroundColor3 = Library.Theme.GroupBottom,
		BorderSizePixel = 0,
		ZIndex = 10,
		ClipsDescendants = true,
		Parent = winInner,
	})
	Util.RegisterTheme(footerBar, "BackgroundColor3", "BackgroundColor")

	-- Footer multi-tone gradient for depth
	New("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(20, 20, 24)),
			ColorSequenceKeypoint.new(0.3, Color3.fromRGB(24, 24, 28)),
			ColorSequenceKeypoint.new(0.7, Color3.fromRGB(22, 22, 26)),
			ColorSequenceKeypoint.new(1.0, Color3.fromRGB(18, 18, 21)),
		}),
		Parent = footerBar,
	})

	-- Subtle accent line on footer left
	local footerAccentLine = New("Frame", {
		Size = UDim2.new(0.3, 0, 0, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Library.Theme.Accent1,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = footerBar,
	})
	Util.RegisterTheme(footerAccentLine, "BackgroundColor3", "AccentColor")
	New("UIGradient", {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = footerAccentLine,
	})

	New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Library.Theme.MidBorder,
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = footerBar,
	})

	local footerUser = New("TextLabel", {
		Size = UDim2.new(0.5, -10, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = Library.Theme.FontSize - 2,
		TextColor3 = Library.Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.format("axiom | %s", LocalPlayer and LocalPlayer.DisplayName or "User"),
		ZIndex = 11,
		Parent = footerBar,
	})

	local footerStats = New("TextLabel", {
		Size = UDim2.new(0.5, -10, 1, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = Library.Theme.Font,
		TextSize = Library.Theme.FontSize - 2,
		TextColor3 = Library.Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = string.format("60 fps | 14 ms | [%s]", Library.ToggleKey and Library.ToggleKey.Name or "INSERT"),
		ZIndex = 11,
		Parent = footerBar,
	})

	local fFpsCount = 0
	local fLastUpdate = tick()
	RunService.RenderStepped:Connect(function()
		fFpsCount = fFpsCount + 1
		if tick() - fLastUpdate >= 0.5 then
			local curFps = math.floor(fFpsCount / (tick() - fLastUpdate))
			local curPing = math.floor((LocalPlayer and LocalPlayer:GetNetworkPing() or 0.015) * 1000)
			footerStats.Text = string.format("%d fps | %d ms | [%s]", curFps, curPing, Library.ToggleKey and Library.ToggleKey.Name or "INSERT")
			fFpsCount = 0
			fLastUpdate = tick()
		end
	end)


	-- Smooth, rock-solid window resizing handles (Edges + Corners)
	local RESIZE_SIZE = 8
	local CORNER_SIZE = 16
	local MIN_SIZE = Vector2.new(480, 340)
	local resizeData = {
		resizing = false,
		direction = nil,
		startMouse = nil,
		startSize = nil,
		startPos = nil,
	}

	local function createResizeHandle(size, position, parent, zIndex)
		return New("TextButton", {
			Size = size,
			Position = position,
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = zIndex,
			Parent = parent,
		})
	end

	-- Edge resize handles
	local topResize = createResizeHandle(UDim2.new(1, -CORNER_SIZE * 2, 0, RESIZE_SIZE), UDim2.fromOffset(CORNER_SIZE, 0), winOuter, 100)
	local bottomResize = createResizeHandle(UDim2.new(1, -CORNER_SIZE * 2, 0, RESIZE_SIZE), UDim2.new(0, CORNER_SIZE, 1, -RESIZE_SIZE), winOuter, 100)
	local leftResize = createResizeHandle(UDim2.new(0, RESIZE_SIZE, 1, -CORNER_SIZE * 2), UDim2.fromOffset(0, CORNER_SIZE), winOuter, 100)
	local rightResize = createResizeHandle(UDim2.new(0, RESIZE_SIZE, 1, -CORNER_SIZE * 2), UDim2.new(1, -RESIZE_SIZE, 0, CORNER_SIZE), winOuter, 100)

	-- Corner resize handles
	local topLeftResize = createResizeHandle(UDim2.fromOffset(CORNER_SIZE, CORNER_SIZE), UDim2.fromOffset(0, 0), winOuter, 101)
	local topRightResize = createResizeHandle(UDim2.fromOffset(CORNER_SIZE, CORNER_SIZE), UDim2.new(1, -CORNER_SIZE, 0, 0), winOuter, 101)
	local bottomLeftResize = createResizeHandle(UDim2.fromOffset(CORNER_SIZE, CORNER_SIZE), UDim2.new(0, 0, 1, -CORNER_SIZE), winOuter, 101)
	local bottomRightResize = createResizeHandle(UDim2.fromOffset(CORNER_SIZE, CORNER_SIZE), UDim2.new(1, -CORNER_SIZE, 1, -CORNER_SIZE), winOuter, 101)

	-- Visual corner grip indicator in bottom-right corner
	local gripFrame = New("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.new(1, -14, 1, -14),
		BackgroundTransparency = 1,
		ZIndex = 25,
		Parent = winInner,
	})
	local gripLine1 = New("Frame", {
		Size = UDim2.new(0, 8, 0, 1),
		Position = UDim2.fromOffset(4, 10),
		BackgroundColor3 = Library.Theme.TextDark,
		BorderSizePixel = 0,
		ZIndex = 26,
		Parent = gripFrame,
	})
	local gripLine2 = New("Frame", {
		Size = UDim2.new(0, 4, 0, 1),
		Position = UDim2.fromOffset(8, 6),
		BackgroundColor3 = Library.Theme.TextDark,
		BorderSizePixel = 0,
		ZIndex = 26,
		Parent = gripFrame,
	})
	Util.RegisterTheme(gripLine1, "BackgroundColor3", "OutlineColor")
	Util.RegisterTheme(gripLine2, "BackgroundColor3", "OutlineColor")

	local function startResize(direction)
		resizeData.resizing = true
		resizeData.direction = direction
		resizeData.startMouse = UserInputService:GetMouseLocation()
		resizeData.startSize = Vector2.new(winOuter.AbsoluteSize.X, winOuter.AbsoluteSize.Y)
		resizeData.startPos = winOuter.Position
	end

	local function handleResize()
		if not resizeData.resizing or not resizeData.startMouse then return end

		local currentMouse = UserInputService:GetMouseLocation()
		local delta = currentMouse - resizeData.startMouse
		local sW = resizeData.startSize.X
		local sH = resizeData.startSize.Y
		local dir = resizeData.direction

		local targetW = sW
		local targetH = sH

		if dir:find("right") then
			targetW = sW + delta.X
		elseif dir:find("left") then
			targetW = sW - delta.X
		end

		if dir:find("bottom") then
			targetH = sH + delta.Y
		elseif dir:find("top") then
			targetH = sH - delta.Y
		end

		local clampedW = math.max(MIN_SIZE.X, targetW)
		local clampedH = math.max(MIN_SIZE.Y, targetH)
		local actualDeltaW = clampedW - sW
		local actualDeltaH = clampedH - sH

		local posXDelta = 0
		local posYDelta = 0

		if dir:find("right") then
			posXDelta = actualDeltaW * 0.5
		elseif dir:find("left") then
			posXDelta = -actualDeltaW * 0.5
		end

		if dir:find("bottom") then
			posYDelta = actualDeltaH * 0.5
		elseif dir:find("top") then
			posYDelta = -actualDeltaH * 0.5
		end

		winOuter.Size = UDim2.fromOffset(clampedW, clampedH)
		winOuter.Position = UDim2.new(
			resizeData.startPos.X.Scale,
			resizeData.startPos.X.Offset + posXDelta,
			resizeData.startPos.Y.Scale,
			resizeData.startPos.Y.Offset + posYDelta
		)
		winSize = winOuter.Size
	end

	local function endResize()
		if resizeData.resizing then
			resizeData.resizing = false
			resizeData.direction = nil
			resizeData.startMouse = nil
			resizeData.startSize = nil
			resizeData.startPos = nil
			winSize = winOuter.Size
			pcall(function() UserInputService.MouseIcon = "" end)
		end
	end

	topResize.MouseButton1Down:Connect(function() startResize("top") end)
	bottomResize.MouseButton1Down:Connect(function() startResize("bottom") end)
	leftResize.MouseButton1Down:Connect(function() startResize("left") end)
	rightResize.MouseButton1Down:Connect(function() startResize("right") end)

	topLeftResize.MouseButton1Down:Connect(function() startResize("topleft") end)
	topRightResize.MouseButton1Down:Connect(function() startResize("topright") end)
	bottomLeftResize.MouseButton1Down:Connect(function() startResize("bottomleft") end)
	bottomRightResize.MouseButton1Down:Connect(function() startResize("bottomright") end)

	table.insert(Library.Connections, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			handleResize()
		end
	end))

	table.insert(Library.Connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			endResize()
		end
	end))

	local resizeHandles = {
		{ handle = topResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = bottomResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = leftResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = rightResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = topLeftResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = topRightResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = bottomLeftResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
		{ handle = bottomRightResize, cursor = "rbxasset://textures/StudioToolbox/Scale.png" },
	}

	for _, data in ipairs(resizeHandles) do
		data.handle.MouseEnter:Connect(function()
			if not resizeData.resizing then
				pcall(function() UserInputService.MouseIcon = data.cursor end)
			end
		end)
		data.handle.MouseLeave:Connect(function()
			if not resizeData.resizing then
				pcall(function() UserInputService.MouseIcon = "" end)
			end
		end)
	end

	local Window = { Tabs = {} }

	function Window:AddTab(tabName, iconAsset)
		local tabBtnOuter, tabBtnInner = Util.CreateHardBorder(sidebarTabList, UDim2.new(1, -8, 0, 32), nil, Library.Theme.ControlTop, Library.Theme.ControlBottom)

		local activePill = New("Frame", {
			Size = UDim2.new(0, 3, 0, 0),
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Library.Theme.Accent1,
			BorderSizePixel = 0,
			ZIndex = 14,
			Parent = tabBtnInner,
		})
		Util.RegisterTheme(activePill, "BackgroundColor3", "AccentColor")

		-- Gradient line on tab button pill for smooth stylish accent
		New("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1.0, Color3.fromRGB(150, 200, 150)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.0, 0.2),
				NumberSequenceKeypoint.new(0.5, 0.0),
				NumberSequenceKeypoint.new(1.0, 0.3),
			}),
			Parent = activePill,
		})

		local hasIcon = (iconAsset ~= nil and typeof(iconAsset) == "string")
		local tabIcon = nil

		if hasIcon then
			tabIcon = New("ImageLabel", {
				Size = UDim2.fromOffset(16, 16),
				Position = UDim2.new(0, 8, 0.5, -8),
				BackgroundTransparency = 1,
				Image = iconAsset,
				ImageColor3 = Library.Theme.TextDim,
				ZIndex = 13,
				Parent = tabBtnInner,
			})
		end

		local tabLabel = New("TextLabel", {
			Size = UDim2.new(1, hasIcon and -32 or 0, 1, 0),
			Position = UDim2.fromOffset(hasIcon and 30 or 8, 0),
			BackgroundTransparency = 1,
			Font = Library.Theme.FontBold,
			TextSize = Library.Theme.FontSize,
			TextColor3 = Library.Theme.TextDim,
			Text = string.upper(tabName or "TAB"),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 13,
			Parent = tabBtnInner,
		})
		Util.RegisterTheme(tabLabel, "TextColor3", "FontColor")

		local tabPage = New(hasCanvasGroup and "CanvasGroup" or "Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			Parent = contentHolder,
		})

		-- State-aware live repaint: the ACTIVE tab icon follows the accent and
		-- inactive tabs follow the dim tone. Tab tweens capture the color at
		-- click time, so these signals keep them correct when the theme changes.
		Util.OnTheme("AccentColor", function(col)
			if tabPage.Visible and tabIcon then
				tabIcon.ImageColor3 = col
			end
		end)
		Util.OnTheme("TextDim", function(col)
			if not tabPage.Visible then
				if tabLabel then tabLabel.TextColor3 = col end
				if tabIcon then tabIcon.ImageColor3 = col end
			end
		end)
		Util.OnTheme("FontColor", function(col)
			if tabPage.Visible then
				tabLabel.TextColor3 = col
			else
				tabLabel.TextColor3 = Library.Theme.TextDim
			end
		end)

		local leftCol = New("ScrollingFrame", {
			Size = UDim2.new(0.5, -6, 1, 0),
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Library.Theme.Accent1,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Selectable = false,
			ClipsDescendants = true,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Parent = tabPage,
		})
		Util.RegisterTheme(leftCol, "ScrollBarImageColor3", "AccentColor")
		New("UIListLayout", {
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = leftCol,
		})
		New("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 4),
			Parent = leftCol,
		})

		local rightCol = New("ScrollingFrame", {
			Size = UDim2.new(0.5, -6, 1, 0),
			Position = UDim2.new(0.5, 6, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Library.Theme.Accent1,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Selectable = false,
			ClipsDescendants = true,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Parent = tabPage,
		})
		Util.RegisterTheme(rightCol, "ScrollBarImageColor3", "AccentColor")
		New("UIListLayout", {
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = rightCol,
		})
		New("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 4),
			Parent = rightCol,
		})

		local Tab = { Page = tabPage, Left = leftCol, Right = rightCol, SubTabs = {} }

		function Tab:AddSubTab(subTabName)
			if not self.SubTabBar then
				leftCol.Size = UDim2.new(0.5, -6, 1, -28)
				leftCol.Position = UDim2.fromOffset(0, 28)
				rightCol.Size = UDim2.new(0.5, -6, 1, -28)
				rightCol.Position = UDim2.new(0.5, 6, 0, 28)

				local subBar = New("Frame", {
					Size = UDim2.new(1, 0, 0, 22),
					Position = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
					Parent = tabPage,
				})
				New("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder,
					Parent = subBar,
				})
				self.SubTabBar = subBar

				local hasExistingControls = (#leftCol:GetChildren() > 2) or (#rightCol:GetChildren() > 2)
				if hasExistingControls then
					local mainBtnOuter, mainBtnInner = Util.CreateHardBorder(self.SubTabBar, UDim2.fromOffset(80, 22), nil, Library.Theme.ControlTop, Library.Theme.ControlBottom)
					local mainLine = New("Frame", {
						Size = UDim2.new(1, 0, 0, 2),
						Position = UDim2.new(0, 0, 1, -2),
						BackgroundColor3 = Library.Theme.Accent1,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ZIndex = 14,
						Parent = mainBtnInner,
					})
					Util.RegisterTheme(mainLine, "BackgroundColor3", "AccentColor")

					local mainLabel = New("TextLabel", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Font = Library.Theme.FontBold,
						TextSize = Library.Theme.FontSize - 1,
						TextColor3 = Library.Theme.TextDim,
						Text = "main",
						ZIndex = 13,
						Parent = mainBtnInner,
					})

					local RootSubTab = {
						Btn = mainBtnOuter,
						Inner = mainBtnInner,
						Label = mainLabel,
						Line = mainLine,
						Left = leftCol,
						Right = rightCol,
					}

					local function selectRootSubTab()
						for _, other in ipairs(self.SubTabs) do
							other.Left.Visible = false
							other.Right.Visible = false
							Util.Tween(other.Label, 0.12, { TextColor3 = Library.Theme.TextDim })
							Util.Tween(other.Line, 0.12, { BackgroundTransparency = 1 })
							Util.Tween(other.Inner, 0.12, { BackgroundColor3 = Library.Theme.ControlTop })
						end
						RootSubTab.Left.Position = UDim2.fromOffset(0, 32)
						RootSubTab.Right.Position = UDim2.new(0.5, 6, 0, 32)
						RootSubTab.Left.Visible = true
						RootSubTab.Right.Visible = true
						Util.Tween(mainLabel, 0.14, { TextColor3 = Library.Theme.Accent1 })
						Util.Tween(mainLine, 0.14, { BackgroundTransparency = 0 })
						Util.Tween(mainBtnInner, 0.14, { BackgroundColor3 = Library.Theme.GroupTop })
						Util.Tween(RootSubTab.Left, 0.16, { Position = UDim2.fromOffset(0, 28) }, Enum.EasingStyle.Quart)
						Util.Tween(RootSubTab.Right, 0.16, { Position = UDim2.new(0.5, 6, 0, 28) }, Enum.EasingStyle.Quart)
					end

					mainBtnInner.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							Util.PlaySound("click")
							selectRootSubTab()
						end
					end)

					function RootSubTab:AddGroupbox(gCfg)
						gCfg = gCfg or {}
						local side = (gCfg.Side and string.lower(gCfg.Side) == "right") and rightCol or leftCol
						return Tab.CreateGroupbox(side, gCfg)
					end

					table.insert(self.SubTabs, RootSubTab)
				end
			end

			local subLeftCol = New("ScrollingFrame", {
				Size = UDim2.new(0.5, -6, 1, -28),
				Position = UDim2.fromOffset(0, 28),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = Library.Theme.Accent1,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = false,
				ClipsDescendants = true,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Visible = false,
				Parent = tabPage,
			})
			Util.RegisterTheme(subLeftCol, "ScrollBarImageColor3", "AccentColor")
			New("UIListLayout", {
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = subLeftCol,
			})
			New("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 2),
				PaddingRight = UDim.new(0, 4),
				Parent = subLeftCol,
			})

			local subRightCol = New("ScrollingFrame", {
				Size = UDim2.new(0.5, -6, 1, -28),
				Position = UDim2.new(0.5, 6, 0, 28),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = Library.Theme.Accent1,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = false,
				ClipsDescendants = true,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Visible = false,
				Parent = tabPage,
			})
			Util.RegisterTheme(subRightCol, "ScrollBarImageColor3", "AccentColor")
			New("UIListLayout", {
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = subRightCol,
			})
			New("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 2),
				PaddingRight = UDim.new(0, 4),
				Parent = subRightCol,
			})

			if #self.SubTabs == 0 then
				leftCol.Visible = false
				rightCol.Visible = false
			end

			local subBtnOuter, subBtnInner = Util.CreateHardBorder(self.SubTabBar, UDim2.fromOffset(80, 22), nil, Library.Theme.ControlTop, Library.Theme.ControlBottom)

			local subLine = New("Frame", {
				Size = UDim2.new(1, 0, 0, 2),
				Position = UDim2.new(0, 0, 1, -2),
				BackgroundColor3 = Library.Theme.Accent1,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 14,
				Parent = subBtnInner,
			})
			Util.RegisterTheme(subLine, "BackgroundColor3", "AccentColor")

			local subLabel = New("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Font = Library.Theme.FontBold,
				TextSize = Library.Theme.FontSize - 1,
				TextColor3 = Library.Theme.TextDim,
				Text = string.upper(subTabName or "SUBTAB"),
				ZIndex = 13,
				Parent = subBtnInner,
			})

			local SubTab = {
				Btn = subBtnOuter,
				Inner = subBtnInner,
				Label = subLabel,
				Line = subLine,
				Left = subLeftCol,
				Right = subRightCol,
			}

			local function selectSubTab()
				for _, other in ipairs(self.SubTabs) do
					other.Left.Visible = false
					other.Right.Visible = false
					Util.Tween(other.Label, 0.12, { TextColor3 = Library.Theme.TextDim })
					Util.Tween(other.Line, 0.12, { BackgroundTransparency = 1 })
					Util.Tween(other.Inner, 0.12, { BackgroundColor3 = Library.Theme.ControlTop })
				end
				SubTab.Left.Position = UDim2.fromOffset(0, 32)
				SubTab.Right.Position = UDim2.new(0.5, 6, 0, 32)
				SubTab.Left.Visible = true
				SubTab.Right.Visible = true
				Util.Tween(subLabel, 0.14, { TextColor3 = Library.Theme.Accent1 })
				Util.Tween(subLine, 0.14, { BackgroundTransparency = 0 })
				Util.Tween(subBtnInner, 0.14, { BackgroundColor3 = Library.Theme.GroupTop })
				Util.Tween(SubTab.Left, 0.16, { Position = UDim2.fromOffset(0, 28) }, Enum.EasingStyle.Quart)
				Util.Tween(SubTab.Right, 0.16, { Position = UDim2.new(0.5, 6, 0, 28) }, Enum.EasingStyle.Quart)
			end

			subBtnInner.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					Util.PlaySound("click")
					selectSubTab()
				end
			end)

			table.insert(self.SubTabs, SubTab)
			if #self.SubTabs == 1 then
				selectSubTab()
			end

			function SubTab:AddGroupbox(gCfg)
				gCfg = gCfg or {}
				local side = (gCfg.Side and string.lower(gCfg.Side) == "right") and subRightCol or subLeftCol
				return Tab.CreateGroupbox(side, gCfg)
			end

			return SubTab
		end

		local function selectTab()
			-- Re-apply the live menu theme on every tab switch so colors
			-- always show correctly without needing to re-click the tab
			for k, col in pairs(Library.CurrentTheme or {}) do
				Library:SetThemeColor(k, col)
			end
			
			-- Hide every other tab page immediately (no blocking :Wait()).
			for _, other in ipairs(Window.Tabs) do
				other.Page.Visible = false
				if hasCanvasGroup and other.Page:IsA("CanvasGroup") then
					other.Page.GroupTransparency = 1
				end
				Util.Tween(other.Pill, 0.16, { Size = UDim2.new(0, 3, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				Util.Tween(other.Label, 0.18, { TextColor3 = Library.Theme.TextDim }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				if other.Icon then Util.Tween(other.Icon, 0.18, { ImageColor3 = Library.Theme.TextDim }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
				Util.Tween(other.Inner, 0.18, { BackgroundColor3 = Library.Theme.ControlTop }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end
			
			-- Smooth fade & glide in new tab
			tabPage.Position = UDim2.fromOffset(0, 8)
			if hasCanvasGroup and tabPage:IsA("CanvasGroup") then
				tabPage.GroupTransparency = 1
			end
			tabPage.Visible = true

			local tabTweenProps = { Position = UDim2.fromOffset(0, 0) }
			if hasCanvasGroup and tabPage:IsA("CanvasGroup") then
				tabTweenProps.GroupTransparency = 0
			end
			Util.Tween(tabPage, 0.26, tabTweenProps, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			
			Util.Tween(activePill, 0.24, { Size = UDim2.new(0, 3, 0.70, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			Util.Tween(tabLabel, 0.20, { TextColor3 = Library.Theme.Text }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			if tabIcon then Util.Tween(tabIcon, 0.20, { ImageColor3 = Library.Theme.Accent1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
			Util.Tween(tabBtnInner, 0.20, { BackgroundColor3 = Library.Theme.GroupTop }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end

		tabBtnInner.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				Util.PlaySound("click")
				selectTab()
			end
		end)

		tabBtnInner.MouseEnter:Connect(function()
			Util.PlaySound("hover")
			if not tabPage.Visible then
				Util.Tween(tabBtnInner, 0.1, { BackgroundColor3 = Library.Theme.ControlHover })
			end
		end)
		tabBtnInner.MouseLeave:Connect(function()
			if not tabPage.Visible then
				Util.Tween(tabBtnInner, 0.1, { BackgroundColor3 = Library.Theme.ControlTop })
			end
		end)

		Tab.Btn   = tabBtnOuter
		Tab.Inner = tabBtnInner
		Tab.Label = tabLabel
		Tab.Icon  = tabIcon
		Tab.Pill  = activePill
		table.insert(Window.Tabs, Tab)

		if #Window.Tabs == 1 then selectTab() end

		-- Helper function to generate groupbox inside any column
		function Tab.CreateGroupbox(parentCol, gCfg)
			gCfg = gCfg or {}
			local gTitle = gCfg.Title or "Group"

			local gbOuter, gbInner = Util.CreateHardBorder(parentCol, UDim2.new(1, 0, 0, 0), nil, Library.Theme.GroupTop, Library.Theme.GroupBottom)
			gbOuter.AutomaticSize = Enum.AutomaticSize.Y
			-- Hard-edge skeet: no rounded corners, no soft gradient overlay
			gbOuter.Name = "SkeetGroupbox"

			-- Clean Skeet-style header badge seamlessly breaking top border line
			local titleHold = New("Frame", {
				Size = UDim2.fromOffset(0, 15),
				AutomaticSize = Enum.AutomaticSize.X,
				Position = UDim2.fromOffset(10, -8),
				BackgroundColor3 = Library.Theme.MainTop,
				BorderSizePixel = 0,
				ZIndex = 8,
				Parent = gbOuter,
			})
			Util.RegisterTheme(titleHold, "BackgroundColor3", "BackgroundColor")

			New("UIPadding", {
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
				PaddingTop = UDim.new(0, 0),
				PaddingBottom = UDim.new(0, 0),
				Parent = titleHold,
			})

			local titleText = New("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Library.Theme.FontBold,
				TextSize = Library.Theme.FontSize - 1,
				TextColor3 = Library.Theme.Text,
				Text = string.upper(gTitle),
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 9,
				Parent = titleHold,
			})
			Util.RegisterTheme(titleText, "TextColor3", "FontColor")

			local elemList = New("Frame", {
				Size = UDim2.new(1, -16, 1, -16),
				Position = UDim2.fromOffset(8, 12),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = gbInner,
			})
			New("UIListLayout", {
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = elemList,
			})
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				Parent = elemList,
			})

			-- Optional hover tooltip via cfg.Description
			local function hookTooltip(obj, text)
				if text and text ~= "" then
					obj.MouseEnter:Connect(function() Util.ShowTooltip(text) end)
					obj.MouseLeave:Connect(function() Util.HideTooltip() end)
				end
			end

			local Group = {}

			--============================================================================
			-- FEATURE SETTINGS (GEAR ICON + FLOATING DEEP-MENU)
			-- Pass Settings = { { Type = "Toggle", Text = "flag", ... }, ... } on any
			-- toggle/slider/dropdown/button cfg to attach a small gear that opens a
			-- floating mini-menu with nested controls.
			--============================================================================
			local activeSettingsPop = nil
			local function closeSettingsPop()
				if activeSettingsPop then
					if activeSettingsPop.blocker then activeSettingsPop.blocker:Destroy() end
					if activeSettingsPop.root then activeSettingsPop.root:Destroy() end
					activeSettingsPop = nil
				end
			end

			local function openSettingsPop(anchor, cfg)
				closeSettingsPop()
				local absPos = anchor.AbsolutePosition
				local absSize = anchor.AbsoluteSize
				local blocker = New("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 9980,
					Parent = screenGui,
				})
				blocker.MouseButton1Click:Connect(closeSettingsPop)

				local popW = cfg.Width or 200
				local outer, inner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(popW, 38), UDim2.fromOffset(absPos.X + absSize.X + 6, absPos.Y), Library.Theme.MainTop, Library.Theme.MainBottom, true)
				outer.ZIndex = 9985
				outer.ClipsDescendants = true
				Util.AddSkeetGradientBar(inner, 1)

				-- grow-in animation: start small, final height tweens after content build
				outer.Size = UDim2.fromOffset(popW, 20)

				local list = New("Frame", {
					Size = UDim2.new(1, -14, 0, 0),
					Position = UDim2.fromOffset(7, 6),
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 9986,
					Parent = inner,
				})
				New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

				-- header
				New("TextLabel", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Font = Library.Theme.FontBold,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Accent1,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = cfg.Title or "settings",
					ZIndex = 9987,
					Parent = list,
				})

				-- mini control builders (reuse Group builders inside the popup)
				local miniGroup = setmetatable({}, { __index = Group })
				for key, fn in pairs(Group) do
					miniGroup[key] = fn
				end
				-- swap parent into elemList-equivalent
				local realElemList = elemList
				elemList = list
				local okBuild, err = pcall(function()
					local spec = cfg.Settings or cfg.Items or {}
					for _, sub in ipairs(spec) do
						local kind = string.lower(sub.Type or sub.type or "toggle")
						if kind == "toggle" then
							miniGroup:AddToggle(sub)
						elseif kind == "slider" then
							miniGroup:AddSlider(sub)
						elseif kind == "dropdown" then
							miniGroup:AddDropdown(sub)
						elseif kind == "button" then
							miniGroup:AddButton(sub)
						elseif kind == "colorpicker" then
							miniGroup:AddColorpicker(sub)
						elseif kind == "keybind" then
							miniGroup:AddKeybind(sub)
						end
					end
				end)
				elemList = realElemList
				if not okBuild then
					warn("[axiom] settings popup build failed:", err)
				end
				-- compute height after autosize pass
				task.defer(function()
					if outer.Parent and list.Parent then
						local h = math.clamp(list.AbsoluteSize.Y + 14, 40, 260)
						Util.Tween(outer, 0.18, { Size = UDim2.fromOffset(popW, h) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					end
				end)

				activeSettingsPop = { root = outer, blocker = blocker }
				return outer
			end

			-- Small gear button that opens the settings popup anchored to it
			local function AttachGear(cfg, anchorParent)
				local gear = New("ImageButton", {
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					Image = Library.Icons.Settings,
					ImageColor3 = Library.Theme.TextDim,
					ImageTransparency = 0.25,
					ZIndex = 8,
					Parent = anchorParent,
				})
				Util.RegisterTheme(gear, "ImageColor3", "TextDim")
				local gearBtn = New("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 9,
					Parent = gear,
				})
				gearBtn.MouseEnter:Connect(function()
					Util.Tween(gear, 0.12, { ImageColor3 = Library.Theme.Accent1, ImageTransparency = 0 })
					Util.Tween(gear, 0.35, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				end)
				gearBtn.MouseLeave:Connect(function()
					Util.Tween(gear, 0.12, { ImageColor3 = Library.Theme.TextDim, ImageTransparency = 0.25 })
				end)
				gearBtn.MouseButton1Click:Connect(function()
					Util.PlaySound("click")
					openSettingsPop(gear, cfg)
				end)
				hookTooltip(gearBtn, cfg.GearTitle or "open feature settings")
				return gear
			end

			-- COLORPICKER (100% NATIVE SV + HUE GRADIENTS)
			local function createColorPicker(parentHold, defaultCol, flag, callback)
				local curColor = defaultCol or Library.Theme.Accent1
				local curH, curS, curV = curColor:ToHSV()

				local cpOuter = New("TextButton", {
					Size = UDim2.fromOffset(28, 14),
					BackgroundColor3 = Library.Theme.OuterBorder,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Text = "",
					Parent = parentHold,
				})
				Util.RegisterTheme(cpOuter, "BackgroundColor3", "OutlineColor")

				local cpMid = New("Frame", {
					Size = UDim2.new(1, -2, 1, -2),
					Position = UDim2.fromOffset(1, 1),
					BackgroundColor3 = Library.Theme.MidBorder,
					BorderSizePixel = 0,
					Parent = cpOuter,
				})
				local cpPreview = New("Frame", {
					Size = UDim2.new(1, -2, 1, -2),
					Position = UDim2.fromOffset(1, 1),
					BackgroundColor3 = curColor,
					BorderSizePixel = 0,
					Parent = cpMid,
				})
				New("Frame", {
					Size = UDim2.new(1, 0, 0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.85,
					BorderSizePixel = 0,
					Parent = cpPreview,
				})

				local isOpen = false
				local popOuter = nil
				local blocker = nil
				local svBaseRef = nil
				local svPinRef = nil
				local huePinRef = nil
				local hexLabelRef = nil

				local function closePicker()
					if not isOpen then return end
					isOpen = false
					if blocker then blocker:Destroy() blocker = nil end
					if popOuter then popOuter:Destroy() popOuter = nil end
				end

				local function applyColor(newCol)
					curColor = newCol
					curH, curS, curV = newCol:ToHSV()
					cpPreview.BackgroundColor3 = newCol
					if svBaseRef then svBaseRef.BackgroundColor3 = Color3.fromHSV(curH, 1, 1) end
					if svPinRef then svPinRef.Position = UDim2.fromScale(curS, 1 - curV) end
					if huePinRef then huePinRef.Position = UDim2.fromScale(0, 1 - curH) end
					if hexLabelRef then hexLabelRef.Text = "#" .. newCol:ToHex():upper() end
					if flag then Library.Flags[flag] = newCol end
					callback(newCol)
				end

				local function openPicker()
					if isOpen then closePicker() return end
					isOpen = true

					blocker = New("TextButton", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "",
						ZIndex = 9990,
						Parent = screenGui,
					})
					blocker.MouseButton1Click:Connect(closePicker)

					local absPos = cpOuter.AbsolutePosition
					local pOuter, pInner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(175, 148), UDim2.fromOffset(math.clamp(absPos.X - 145, 10, 1500), absPos.Y + 16), Library.Theme.MainTop, Library.Theme.MainBottom, true)
					pOuter.ZIndex = 9995
					Util.AddSkeetGradientBar(pInner, 2)
					popOuter = pOuter

					-- 1. NATIVE SV PALETTE (Layer 1: Base Hue Color)
					local svBorder = New("Frame", {
						Size = UDim2.fromOffset(130, 100),
						Position = UDim2.fromOffset(8, 8),
						BackgroundColor3 = Library.Theme.OuterBorder,
						BorderSizePixel = 0,
						ZIndex = 9996,
						Parent = pInner,
					})
					local svBase = New("Frame", {
						Size = UDim2.new(1, -2, 1, -2),
						Position = UDim2.fromOffset(1, 1),
						BackgroundColor3 = Color3.fromHSV(curH, 1, 1),
						BorderSizePixel = 0,
						ClipsDescendants = true,
						ZIndex = 9996,
						Parent = svBorder,
					})
					svBaseRef = svBase

					-- Layer 2: White to Transparent Horizontal Gradient (Saturation)
					local satLayer = New("Frame", {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BorderSizePixel = 0,
						ZIndex = 9997,
						Parent = svBase,
					})
					New("UIGradient", {
						Rotation = 0,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
						Parent = satLayer,
					})

					-- Layer 3: Transparent to Black Vertical Gradient (Value)
					local valLayer = New("Frame", {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						ZIndex = 9998,
						Parent = svBase,
					})
					New("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(1, 0),
						}),
						Parent = valLayer,
					})

					-- SV Cursor Reticle
					local svPin = New("Frame", {
						Size = UDim2.fromOffset(5, 5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(curS, 1 - curV),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BorderSizePixel = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						ZIndex = 9999,
						Parent = svBase,
					})
					svPinRef = svPin

					-- 2. NATIVE HUE RAINBOW BAR
					local hueBorder = New("Frame", {
						Size = UDim2.fromOffset(16, 100),
						Position = UDim2.fromOffset(148, 8),
						BackgroundColor3 = Library.Theme.OuterBorder,
						BorderSizePixel = 0,
						ZIndex = 9996,
						Parent = pInner,
					})
					local hueBase = New("Frame", {
						Size = UDim2.new(1, -2, 1, -2),
						Position = UDim2.fromOffset(1, 1),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BorderSizePixel = 0,
						ZIndex = 9997,
						Parent = hueBorder,
					})
					New("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
							ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
							ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
							ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
							ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
							ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
							ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
						}),
						Parent = hueBase,
					})

					-- Hue Pin
					local huePin = New("Frame", {
						Size = UDim2.new(1, 0, 0, 3),
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 1 - curH),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BorderSizePixel = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						ZIndex = 9999,
						Parent = hueBase,
					})
					huePinRef = huePin

					-- Hex Text
					local hexLabel = New("TextLabel", {
						Size = UDim2.new(1, -16, 0, 22),
						Position = UDim2.fromOffset(8, 116),
						BackgroundTransparency = 1,
						Font = Library.Theme.Font,
						TextSize = Library.Theme.FontSize - 1,
						TextColor3 = Library.Theme.TextDim,
						TextXAlignment = Enum.TextXAlignment.Left,
						Text = "#" .. curColor:ToHex():upper(),
						ZIndex = 9996,
						Parent = pInner,
					})
					hexLabelRef = hexLabel

					local draggingSV, draggingHue = false, false

					valLayer.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							draggingSV = true
							local mPos = input.Position
							curS = math.clamp((mPos.X - svBase.AbsolutePosition.X) / svBase.AbsoluteSize.X, 0, 1)
							curV = 1 - math.clamp((mPos.Y - svBase.AbsolutePosition.Y) / svBase.AbsoluteSize.Y, 0, 1)
							applyColor(Color3.fromHSV(curH, curS, curV))
						end
					end)

					hueBase.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							draggingHue = true
							local mPos = input.Position
							curH = 1 - math.clamp((mPos.Y - hueBase.AbsolutePosition.Y) / hueBase.AbsoluteSize.Y, 0, 1)
							applyColor(Color3.fromHSV(curH, curS, curV))
						end
					end)

					local moveConn = UserInputService.InputChanged:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement then
							if draggingSV then
								local mPos = input.Position
								curS = math.clamp((mPos.X - svBase.AbsolutePosition.X) / svBase.AbsoluteSize.X, 0, 1)
								curV = 1 - math.clamp((mPos.Y - svBase.AbsolutePosition.Y) / svBase.AbsoluteSize.Y, 0, 1)
								applyColor(Color3.fromHSV(curH, curS, curV))
							elseif draggingHue then
								local mPos = input.Position
								curH = 1 - math.clamp((mPos.Y - hueBase.AbsolutePosition.Y) / hueBase.AbsoluteSize.Y, 0, 1)
								applyColor(Color3.fromHSV(curH, curS, curV))
							end
						end
					end)

					local endConn = UserInputService.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							draggingSV = false
							draggingHue = false
						end
					end)

					pOuter.AncestryChanged:Connect(function()
						if not pOuter.Parent then
							moveConn:Disconnect()
							endConn:Disconnect()
							svBaseRef = nil
							svPinRef = nil
							huePinRef = nil
							hexLabelRef = nil
						end
					end)
				end

				cpOuter.MouseButton1Click:Connect(openPicker)

				local Colorpicker = {
					Frame = cpOuter,
					Set = function(self, newColor)
						applyColor(newColor)
					end,
					Get = function(self)
						return curColor
					end
				}

				if flag then Library.Flags[flag] = curColor end
				Util.RegisterFlag(flag, Colorpicker)
				return Colorpicker
			end

			-- KEYBIND
			local function createKeybindElement(parentHold, defaultKey, defaultMode, flag, elemName, onToggleVal)
				local currentKey = defaultKey or Enum.KeyCode.E
				local bindMode   = defaultMode or "Toggle"
				local listening  = false
				Library.Flags[flag] = { Key = currentKey, Type = bindMode }

				local bindBtnOuter, bindBtnInner = Util.CreateHardBorder(parentHold, UDim2.fromOffset(48, 15), nil, Library.Theme.ControlTop, Library.Theme.ControlBottom)
				bindBtnOuter.ZIndex = 6

				local bindLabel = New("TextLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Font = Library.Theme.FontBold,
					TextSize = Library.Theme.FontSize - 2,
					TextColor3 = Library.Theme.Text,
					Text = "[" .. (currentKey.Name or "NONE") .. "]",
					ZIndex = 7,
					Parent = bindBtnInner,
				})
				Util.RegisterTheme(bindLabel, "TextColor3", "FontColor")

				-- Active/armed keybind text follows the accent live
				Util.OnTheme("AccentColor", function(col)
					if onToggleVal and onToggleVal() then
						bindLabel.TextColor3 = col
					end
				end)

				local clickArea = New("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 8,
					Parent = bindBtnOuter,
				})

				local function refreshBindState(isActive)
					if listening then
						bindLabel.Text = "[...]"
						bindLabel.TextColor3 = Library.Theme.Accent1
					elseif isActive then
						bindLabel.Text = "[" .. (currentKey.Name or "NONE") .. "]"
						bindLabel.TextColor3 = Library.Theme.Accent1
					else
						bindLabel.Text = "[" .. (currentKey.Name or "NONE") .. "]"
						bindLabel.TextColor3 = Library.Theme.Text
					end
				end

				clickArea.MouseButton1Click:Connect(function()
					listening = true
					refreshBindState(false)
				end)

				clickArea.MouseButton2Click:Connect(function()
					local blocker = New("TextButton", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "",
						ZIndex = 9990,
						Parent = screenGui,
					})
					local absPos = bindBtnOuter.AbsolutePosition
					local menuOuter, menuInner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(80, 68), UDim2.fromOffset(absPos.X - 32, absPos.Y + 18), Library.Theme.MainTop, Library.Theme.MainBottom, true)
					menuOuter.ZIndex = 9995
					Util.AddSkeetGradientBar(menuInner, 1)

					local modes = {"Toggle", "Hold", "Always"}
					for i, modeName in ipairs(modes) do
						local mBtn = New("TextButton", {
							Size = UDim2.new(1, 0, 0, 20),
							Position = UDim2.fromOffset(0, (i-1)*22 + 2),
							BackgroundTransparency = 1,
							BackgroundColor3 = Library.Theme.ControlHover,
							BorderSizePixel = 0,
							Font = Library.Theme.Font,
							TextSize = Library.Theme.FontSize - 1,
							TextColor3 = (bindMode == modeName) and Library.Theme.Accent1 or Library.Theme.TextDim,
							Text = modeName,
							ZIndex = 9996,
							Parent = menuInner,
						})
						mBtn.MouseEnter:Connect(function() Util.Tween(mBtn, 0.08, { BackgroundTransparency = 0 }) end)
						mBtn.MouseLeave:Connect(function() Util.Tween(mBtn, 0.08, { BackgroundTransparency = 1 }) end)
						mBtn.MouseButton1Click:Connect(function()
							bindMode = modeName
							Library.Flags[flag] = { Key = currentKey, Type = bindMode }
							if Library.KeybindList and currentKey ~= Enum.KeyCode.Unknown then
								Library.KeybindList:SetBind(elemName, currentKey.Name, bindMode, true)
							end
							blocker:Destroy()
							menuOuter:Destroy()
						end)
					end

					blocker.MouseButton1Click:Connect(function()
						blocker:Destroy()
						menuOuter:Destroy()
					end)
				end)

				table.insert(Library.Connections, UserInputService.InputBegan:Connect(function(input, gp)
					if Library.Unloaded then return end
					if listening then
						if input.UserInputType == Enum.UserInputType.Keyboard then
							listening = false
							if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
								currentKey = Enum.KeyCode.Unknown
							else
								currentKey = input.KeyCode
							end
							refreshBindState(onToggleVal and onToggleVal())
							Library.Flags[flag] = { Key = currentKey, Type = bindMode }
							if Library.KeybindList and currentKey ~= Enum.KeyCode.Unknown then
								Library.KeybindList:SetBind(elemName, currentKey.Name, bindMode, onToggleVal and onToggleVal())
							end
						end
					elseif not gp and currentKey ~= Enum.KeyCode.Unknown and input.KeyCode == currentKey then
						if bindMode == "Toggle" then
							local nxt = not (onToggleVal and onToggleVal())
							if onToggleVal then onToggleVal(nxt) end
							refreshBindState(nxt)
						elseif bindMode == "Hold" then
							if onToggleVal then onToggleVal(true) end
							refreshBindState(true)
						end
						if Library.KeybindList then
							Library.KeybindList:SetBind(elemName, currentKey.Name, bindMode, onToggleVal and onToggleVal())
						end
					end
				end))

				table.insert(Library.Connections, UserInputService.InputEnded:Connect(function(input)
					if Library.Unloaded then return end
					if currentKey ~= Enum.KeyCode.Unknown and input.KeyCode == currentKey and bindMode == "Hold" then
						if onToggleVal then onToggleVal(false) end
						refreshBindState(false)
						if Library.KeybindList then
							Library.KeybindList:SetBind(elemName, currentKey.Name, bindMode, false)
						end
					end
				end))

				-- Handle so SaveManager can restore keybind state from configs
				local KeybindHandle = {
					Set = function(_, data)
						if typeof(data) == "table" then
							if data.Key ~= nil then currentKey = data.Key end
							if data.Type ~= nil then bindMode = data.Type end
						elseif typeof(data) == "EnumItem" then
							currentKey = data
						end
						Library.Flags[flag] = { Key = currentKey, Type = bindMode }
						if Library.KeybindList and currentKey ~= Enum.KeyCode.Unknown then
							Library.KeybindList:SetBind(elemName, currentKey.Name, bindMode, onToggleVal and onToggleVal() or false)
						end
						refreshBindState(onToggleVal and onToggleVal() or false)
					end,
					Get = function()
						return { Key = currentKey, Type = bindMode }
					end,
				}
				Library.FlagRegistry[flag] = KeybindHandle

				return bindBtnOuter
			end

			-- TOGGLE (hard-edged checkbox)
			function Group:AddToggle(tCfg)
				tCfg = tCfg or {}
				local tText    = tCfg.Text or "Toggle"
				local state    = tCfg.Default or false
				local flag     = tCfg.Flag or tText
				local callback = tCfg.Callback or function() end

				local BOX = 14
				local offFill = Color3.fromRGB(28, 28, 32)

				local row = New("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Parent = elemList,
				})

				table.insert(Library.SearchableControls, {
					Row = row,
					SearchText = string.lower(tText),
					Type = "Toggle",
					Groupbox = gbOuter,
				})

				local hoverBg = New("Frame", {
					Size = UDim2.new(1, 4, 1, 2),
					Position = UDim2.fromOffset(-2, -1),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 0,
					Parent = row,
				})

				local boxOuter, boxInner = Util.CreateHardBorder(
					row,
					UDim2.fromOffset(BOX, BOX),
					UDim2.fromOffset(0, 2),
					state and Library.Theme.Accent1 or offFill,
					offFill
				)
				boxOuter.ZIndex = 2

				-- Soft gradient sheen on checkbox
				local boxGrad = New("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1.0, Color3.fromRGB(190, 190, 190)),
					}),
					Parent = boxInner,
				})

				-- Completely filled accent indicator (fills the boxInner when active)
				local fillIndicator = New("Frame", {
					Size = state and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 0),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Library.Theme.Accent1,
					BackgroundTransparency = state and 0 or 1,
					BorderSizePixel = 0,
					ZIndex = 4,
					Parent = boxInner,
				})
				Util.RegisterTheme(fillIndicator, "BackgroundColor3", "AccentColor")

				local label = New("TextLabel", {
					Size = UDim2.new(1, -22, 1, 0),
					Position = UDim2.fromOffset(20, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = state and Library.Theme.Text or Library.Theme.TextDim,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = tText,
					Parent = row,
				})
				Util.RegisterTheme(label, "TextColor3", "FontColor")

				local inlineHold = New("Frame", {
					Size = UDim2.new(0, 0, 1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					AnchorPoint = Vector2.new(1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					ZIndex = 5,
					Parent = row,
				})
				New("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					Padding = UDim.new(0, 5),
					Parent = inlineHold,
				})

				local Toggle = { Value = state, Active = state }

			-- State-aware live repaint: ON toggles follow the accent, OFF stay
			-- dark. The hard-border inner is registered to MainColor, so these
			-- signals override that when the theme changes.
			Util.OnTheme("AccentColor", function(col)
				if Toggle.Value then boxInner.BackgroundColor3 = col end
			end)
			Util.OnTheme("MainColor", function(col)
				boxInner.BackgroundColor3 = Toggle.Value and Library.Theme.Accent1 or offFill
			end)
			Util.OnTheme("FontColor", function(col)
				label.TextColor3 = Toggle.Value and col or Library.Theme.TextDim
			end)
			Util.OnTheme("TextDim", function(col)
				if not Toggle.Value then label.TextColor3 = col end
			end)

				local function setToggle(val)
					Toggle.Value = val
					Toggle.Active = val
					Library.Flags[flag] = val

					if val then
						Util.Tween(boxInner, 0.16, { BackgroundColor3 = Library.Theme.Accent1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						Util.Tween(fillIndicator, 0.16, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						-- Fill sweep: a quick accent flash that washes over the box when turning ON
						do
							local sweep = New("Frame", {
								Size = UDim2.fromScale(1, 1),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 0.55,
								BorderSizePixel = 0,
								ZIndex = 5,
								Parent = boxInner,
							})
							local sweepGrad = New("UIGradient", {
								Rotation = 0,
								Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 0),
									NumberSequenceKeypoint.new(0.7, 0.35),
									NumberSequenceKeypoint.new(1, 1),
								}),
								Parent = sweep,
							})
							local sweepConn
							sweepConn = RunService.RenderStepped:Connect(function()
								if not sweep or not sweep.Parent then
									if sweepConn then sweepConn:Disconnect() end
									return
								end
								local t = (tick() * 2.2) % 1
								sweepGrad.Offset = Vector2.new(t * 2 - 1, 0)
							end)
							Util.Tween(sweep, 0.35, { BackgroundTransparency = 1 })
							task.delay(0.4, function()
								if sweepConn then sweepConn:Disconnect() end
								if sweep then sweep:Destroy() end
							end)
						end
						Util.Tween(label, 0.16, { TextColor3 = Library.Theme.Text }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						-- Subtle particle feedback when switching a toggle ON
						task.delay(0.06, function()
							if boxOuter and boxOuter.Parent then Library:CreateSuccessBurst(boxOuter) end
						end)
					else
						Util.Tween(boxInner, 0.14, { BackgroundColor3 = offFill }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
						Util.Tween(fillIndicator, 0.14, { Size = UDim2.fromScale(0, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
						Util.Tween(label, 0.14, { TextColor3 = Library.Theme.TextDim }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
					end

					Util.PlaySound("toggle")
					callback(val)
				end

				-- Keybind activation flips only the feature state. The menu checkbox
				-- stays checked as the feature's master switch, so the checkbox no
				-- longer appears to turn itself off when a bound key is pressed.
				local function setActive(val)
					if not Toggle.Value then
						Toggle.Active = false
						return
					end
					Toggle.Active = val == true
					callback(Toggle.Active)
				end

				local clickBtn = New("TextButton", {
					Size = UDim2.new(1, -65, 1, 0),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 6,
					Parent = row,
				})
				clickBtn.MouseEnter:Connect(function()
					-- Enhanced hover effect with subtle glow
					Util.Tween(hoverBg, 0.12, { BackgroundTransparency = 0.92 })
					Util.Tween(boxOuter, 0.12, { Size = UDim2.fromOffset(BOX + 1, BOX + 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					Util.PlaySound("hover")
				end)
				clickBtn.MouseLeave:Connect(function()
					-- Return to normal state
					Util.Tween(hoverBg, 0.12, { BackgroundTransparency = 1 })
					Util.Tween(boxOuter, 0.12, { Size = UDim2.fromOffset(BOX, BOX) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				end)
				clickBtn.MouseButton1Click:Connect(function()
					Util.PlaySound("click")
					setToggle(not Toggle.Value)
				end)
				hookTooltip(clickBtn, tCfg.Description)
				-- Feature settings gear (Settings = {...} spec)
				if tCfg.Settings then
					AttachGear({ Title = tCfg.GearTitle or tText, Settings = tCfg.Settings, Width = tCfg.GearWidth }, inlineHold)
				end

				function Toggle:Set(val) setToggle(val) end
				function Toggle:Get() return Toggle.Value end
				function Toggle:SetActive(val) setActive(val == true) end
				function Toggle:GetActive() return Toggle.Active end

				function Toggle:AddColorpicker(cpCfg)
					cpCfg = cpCfg or {}
					local cp = createColorPicker(inlineHold, cpCfg.Default, cpCfg.Flag or (flag .. "_Color"), cpCfg.Callback or function() end)
					hookTooltip(cp.Frame, cpCfg.Description)
					return Toggle, cp
				end

				function Toggle:AddKeybind(kbCfg)
					kbCfg = kbCfg or {}
					local kbEl = createKeybindElement(inlineHold, kbCfg.Default or Enum.KeyCode.E, kbCfg.Mode or "Toggle", kbCfg.Flag or (flag .. "_Bind"), tText, function(newVal)
						if newVal ~= nil then setActive(newVal) end
						return Toggle.Active
					end)
					hookTooltip(kbEl, kbCfg.Description)
					return Toggle
				end

				Library.Flags[flag] = state
				Util.RegisterFlag(flag, Toggle)
				return Toggle
			end

			-- STANDALONE COLORPICKER
			function Group:AddColorpicker(cpCfg)
				cpCfg = cpCfg or {}
				local row = New("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Parent = elemList,
				})
				local label = New("TextLabel", {
					Size = UDim2.new(1, -34, 1, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = cpCfg.Text or "Colorpicker",
					Parent = row,
				})
				Util.RegisterTheme(label, "TextColor3", "FontColor")

				local pickerHold = New("Frame", {
					Size = UDim2.new(0, 28, 1, 0),
					Position = UDim2.new(1, -28, 0, 0),
					BackgroundTransparency = 1,
					Parent = row,
				})
				local cp = createColorPicker(pickerHold, cpCfg.Default, cpCfg.Flag or cpCfg.Text, cpCfg.Callback or function() end)
				hookTooltip(cp.Frame, cpCfg.Description)
				return cp
			end

			-- STANDALONE KEYBIND
			function Group:AddKeybind(kbCfg)
				kbCfg = kbCfg or {}
				local kbText     = kbCfg.Text or "Keybind"
				local callback   = kbCfg.Callback or function() end
				local active     = false

				local row = New("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Parent = elemList,
				})
				local label = New("TextLabel", {
					Size = UDim2.new(1, -54, 1, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = kbText,
					Parent = row,
				})
				Util.RegisterTheme(label, "TextColor3", "FontColor")

				local bindHold = New("Frame", {
					Size = UDim2.new(0, 48, 1, 0),
					Position = UDim2.new(1, -48, 0, 0),
					BackgroundTransparency = 1,
					Parent = row,
				})
				createKeybindElement(bindHold, kbCfg.Default or Enum.KeyCode.F, kbCfg.Mode or "Toggle", kbCfg.Flag or kbText, kbText, function(newVal)
					if newVal ~= nil then
						active = newVal
						callback(active)
					end
					return active
				end)
				hookTooltip(bindHold, kbCfg.Description)

				end

			-- Alias so external code (settings manager) can call :AddKeybindPicker.
			-- Assigned at the group level (AFTER the function def) so it exists
			-- on ANY fresh groupbox, not only after AddKeybind was called once.
			Group.AddKeybindPicker = Group.AddKeybind

			-- SLIDER (Smooth animations + Floating tooltip + Direct manual number input)
			function Group:AddSlider(sCfg)
				sCfg = sCfg or {}
				local sText  = sCfg.Text or "Slider"
				local min    = sCfg.Min or 0
				local max    = sCfg.Max or 100
				local curVal = sCfg.Default or min
				local defaultVal = sCfg.Default or min
				local suffix = sCfg.Suffix or ""
				local flag   = sCfg.Flag or sText
				local cb     = sCfg.Callback or function() end

				local row = New("Frame", {
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
					Parent = elemList,
				})

				-- Register for search
				table.insert(Library.SearchableControls, {
					Row = row,
					SearchText = string.lower(sText),
					Type = "Slider",
					Groupbox = gbOuter,
				})
				hookTooltip(row, sCfg.Description)
				-- Feature settings gear (Settings = {...} spec), anchored top-right of the row
				local sGearHold = nil
				if sCfg.Settings then
					sGearHold = New("Frame", {
						Size = UDim2.fromOffset(14, 14),
						Position = UDim2.new(1, -16, 0, 0),
						BackgroundTransparency = 1,
						ZIndex = 8,
						Parent = row,
					})
					AttachGear({ Title = sCfg.GearTitle or sText, Settings = sCfg.Settings, Width = sCfg.GearWidth }, sGearHold)
				end

				local label = New("TextLabel", {
					Size = UDim2.new(0.65, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = sText,
					Parent = row,
				})
				Util.RegisterTheme(label, "TextColor3", "FontColor")

				local valLabel = New("TextLabel", {
					Size = UDim2.new(0.35, 0, 0, 14),
					Position = UDim2.new(0.65, 0, 0, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.TextDim,
					TextXAlignment = Enum.TextXAlignment.Right,
					Text = tostring(curVal) .. suffix,
					Parent = row,
				})

				-- Direct manual typing box on clicking valLabel
				local manualInput = New("TextBox", {
					Size = UDim2.new(0.35, 0, 0, 14),
					Position = UDim2.new(0.65, 0, 0, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.FontBold,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Accent1,
					TextXAlignment = Enum.TextXAlignment.Right,
					ClearTextOnFocus = true,
					Visible = false,
					Parent = row,
				})

				local trackOuter, trackInner = Util.CreateHardBorder(row, UDim2.new(1, 0, 0, 8), UDim2.fromOffset(0, 18), Library.Theme.ControlTop, Library.Theme.ControlBottom)

				local pct = math.clamp((curVal - min) / (max - min), 0, 1)
				local fill = New("Frame", {
					Size = UDim2.new(pct, 0, 1, 0),
					BackgroundColor3 = Library.Theme.Accent1,
					BorderSizePixel = 0,
					Parent = trackInner,
				})
				Util.RegisterTheme(fill, "BackgroundColor3", "AccentColor")

				-- Gradient that spans the fill so colors read positionally.
				New("UIGradient", {
					Rotation = 0,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1.0, Color3.fromRGB(190, 210, 255)),
					}),
					Offset = Vector2.new(0, 0),
					Parent = fill,
				})

				-- Floating value tooltip badge
				local tooltip = New("Frame", {
					Size = UDim2.fromOffset(36, 16),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(pct, 0, 0, -3),
					BackgroundColor3 = Library.Theme.MainTop,
					BorderSizePixel = 1,
					BorderColor3 = Library.Theme.OuterBorder,
					BackgroundTransparency = 1,
					ZIndex = 25,
					Visible = false,
					Parent = trackInner,
				})
				local tooltipText = New("TextLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Font = Library.Theme.FontBold,
					TextSize = Library.Theme.FontSize - 2,
					TextColor3 = Library.Theme.Accent1,
					Text = tostring(curVal),
					ZIndex = 26,
					Parent = tooltip,
				})
				Util.RegisterTheme(tooltipText, "TextColor3", "AccentColor")

				-- Slider thumb knob with smooth hover glow
				local thumb = New("Frame", {
					Size = UDim2.fromOffset(4, 12),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(pct, 0, 0.5, 0),
					BackgroundColor3 = Color3.fromRGB(240, 240, 245),
					BorderSizePixel = 1,
					BorderColor3 = Library.Theme.OuterBorder,
					ZIndex = trackInner.ZIndex + 3,
					Parent = trackInner,
				})

				-- 50% center notch so the middle reads clearly
				New("Frame", {
					Size = UDim2.new(0, 1, 0.7, 0),
					Position = UDim2.new(0.5, -1, 0.15, 0),
					BackgroundColor3 = Library.Theme.TextDark,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					ZIndex = trackInner.ZIndex + 1,
					Parent = trackInner,
				})

				local dragging = false
				local function updateSlider(xPos)
					local x = math.clamp((xPos - trackInner.AbsolutePosition.X) / trackInner.AbsoluteSize.X, 0, 1)
					local val = math.floor(min + ((max - min) * x))
					curVal = val
					Library.Flags[flag] = val
					valLabel.Text = tostring(val) .. suffix
					tooltipText.Text = tostring(val)
					Util.Tween(fill, 0.08, { Size = UDim2.new(x, 0, 1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					Util.Tween(thumb, 0.08, { Position = UDim2.new(x, 0, 0.5, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					Util.Tween(tooltip, 0.08, { Position = UDim2.new(x, 0, 0, -3) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					cb(val)
				end

				local lastValClick = 0
				valLabel.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						-- Double-click the value = reset to the config default
						if tick() - lastValClick < 0.35 then
							lastValClick = 0
							curVal = defaultVal
							Library.Flags[flag] = defaultVal
							local resetPct = (defaultVal - min) / (max - min)
							valLabel.Text = tostring(defaultVal) .. suffix
							tooltipText.Text = tostring(defaultVal)
							Util.Tween(fill, 0.12, { Size = UDim2.new(resetPct, 0, 1, 0) })
							Util.Tween(thumb, 0.12, { Position = UDim2.new(resetPct, 0, 0.5, 0) })
							Util.Tween(tooltip, 0.12, { Position = UDim2.new(resetPct, 0, 0, -3) })
							cb(defaultVal)
							Util.PlaySound("toggle")
							return
						end
						lastValClick = tick()
						valLabel.Visible = false
						manualInput.Visible = true
						manualInput.Text = tostring(curVal)
						manualInput:CaptureFocus()
					end
				end)

				manualInput.FocusLost:Connect(function()
					local num = tonumber(manualInput.Text)
					if num then
						num = math.clamp(math.floor(num), min, max)
						curVal = num
						Library.Flags[flag] = num
						local newPct = (num - min) / (max - min)
						valLabel.Text = tostring(num) .. suffix
						Util.Tween(fill, 0.12, { Size = UDim2.new(newPct, 0, 1, 0) })
						Util.Tween(thumb, 0.12, { Position = UDim2.new(newPct, 0, 0.5, 0) })
						cb(num)
					end
					manualInput.Visible = false
					valLabel.Visible = true
				end)

				local trackBtn = New("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					Parent = trackOuter,
				})

			trackBtn.MouseEnter:Connect(function()
				Util.Tween(thumb, 0.12, { Size = UDim2.fromOffset(6, 14), BackgroundColor3 = Library.Theme.Accent1 })
				tooltip.Visible = true
				Util.Tween(tooltip, 0.12, { BackgroundTransparency = 0 })
				Util.Tween(fill, 0.15, { BackgroundColor3 = Library.Theme.Accent2 })
				Util.PlaySound("hover")
			end)

			trackBtn.MouseLeave:Connect(function()
				if not dragging then
					Util.Tween(thumb, 0.12, { Size = UDim2.fromOffset(4, 12), BackgroundColor3 = Color3.fromRGB(240, 240, 245) })
					Util.Tween(fill, 0.15, { BackgroundColor3 = Library.Theme.Accent1 })
					local out = Util.Tween(tooltip, 0.12, { BackgroundTransparency = 1 })
					out.Completed:Connect(function() if not dragging then tooltip.Visible = false end end)
				end
			end)

				trackBtn.MouseButton1Down:Connect(function()
					dragging = true
					Util.PlaySound("click")
					tooltip.Visible = true
					Util.Tween(tooltip, 0.1, { BackgroundTransparency = 0 })
					Util.Tween(thumb, 0.1, { Size = UDim2.fromOffset(6, 14), BackgroundColor3 = Library.Theme.Accent1 })
					local mouse = UserInputService:GetMouseLocation()
					updateSlider(mouse.X)
				end)

				UserInputService.InputChanged:Connect(function(input)
					if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
						updateSlider(input.Position.X)
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
						dragging = false
						Util.Tween(thumb, 0.12, { Size = UDim2.fromOffset(4, 12), BackgroundColor3 = Color3.fromRGB(240, 240, 245) })
						local out = Util.Tween(tooltip, 0.14, { BackgroundTransparency = 1 })
						out.Completed:Connect(function() if not dragging then tooltip.Visible = false end end)
					end
				end)

				local Slider = { Value = curVal }
				function Slider:Set(v)
					v = math.clamp(v, min, max)
					curVal = v
					local pctNew = (v - min) / (max - min)
					valLabel.Text = tostring(v) .. suffix
					tooltipText.Text = tostring(v)
					Util.Tween(fill, 0.1, { Size = UDim2.new(pctNew, 0, 1, 0) })
					Util.Tween(thumb, 0.1, { Position = UDim2.new(pctNew, 0, 0.5, 0) })
					Util.Tween(tooltip, 0.1, { Position = UDim2.new(pctNew, 0, 0, -3) })
					cb(v)
				end
				function Slider:Get() return curVal end
				Util.RegisterFlag(flag, Slider)
				return Slider
			end

			-- DROPDOWN (Supports Options, List, Items, Values)
			function Group:AddDropdown(dCfg)
				dCfg = dCfg or {}
				local dText  = dCfg.Text or "Dropdown"
				local list   = dCfg.Options or dCfg.List or dCfg.Items or dCfg.Values or {}
				local isMulti= dCfg.Multi or false
				local flag   = dCfg.Flag or dText
				local cb     = dCfg.Callback or function() end

				local multiSelected = {}
				local curVal = "None"

				if isMulti then
					if typeof(dCfg.Default) == "table" then
						for k, v in pairs(dCfg.Default) do
							if typeof(k) == "string" and v == true then
								multiSelected[k] = true
							elseif typeof(v) == "string" then
								multiSelected[v] = true
							end
						end
					end
				else
					curVal = dCfg.Default or list[1] or "None"
				end

				local row = New("Frame", {
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundTransparency = 1,
					Parent = elemList,
				})

				-- Register for search
				table.insert(Library.SearchableControls, {
					Row = row,
					SearchText = string.lower(dText),
					Type = "Dropdown",
					Groupbox = gbOuter,
				})

				local label = New("TextLabel", {
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = dText,
					Parent = row,
				})
				Util.RegisterTheme(label, "TextColor3", "FontColor")

				local ddOuter, ddInner = Util.CreateHardBorder(row, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 16), Library.Theme.ControlTop, Library.Theme.ControlBottom)

				local function getDisplayString()
					if isMulti then
						local str = {}
						for _, item in ipairs(list) do
							if multiSelected[item] then table.insert(str, tostring(item)) end
						end
						return #str > 0 and table.concat(str, ", ") or "None"
					end
					return tostring(curVal or "None")
				end

				local currentLabel = New("TextLabel", {
					Size = UDim2.new(1, -24, 1, 0),
					Position = UDim2.fromOffset(8, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.TextDim,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = getDisplayString(),
					Parent = ddInner,
				})

				local arrow = New("ImageLabel", {
					Size = UDim2.fromOffset(12, 12),
					Position = UDim2.new(1, -16, 0.5, -6),
					BackgroundTransparency = 1,
					Image = Library.Icons.Chevron,
					ImageColor3 = Library.Theme.TextDim,
					Parent = ddInner,
				})

				local popOuter = nil
				local blocker  = nil
				local isOpen   = false

			-- Keep the dropdown arrow in sync with the accent when it's open
			Util.OnTheme("AccentColor", function(col)
				if isOpen then arrow.ImageColor3 = col end
			end)
			Util.OnTheme("TextDim", function(col)
				if not isOpen then arrow.ImageColor3 = col end
			end)

				local function closeDropdown()
					if not isOpen then return end
					isOpen = false
					Util.Tween(arrow, 0.14, { Rotation = 0, ImageColor3 = Library.Theme.TextDim })
					if blocker then blocker:Destroy() blocker = nil end
					if popOuter then
						local anim = Util.Tween(popOuter, 0.12, { Size = UDim2.fromOffset(popOuter.AbsoluteSize.X, 0) })
						anim.Completed:Connect(function()
							if popOuter then popOuter:Destroy() popOuter = nil end
						end)
					end
				end

				local function openDropdown()
					if isOpen then closeDropdown() return end
					isOpen = true
					Util.Tween(arrow, 0.14, { Rotation = 180, ImageColor3 = Library.Theme.Accent1 })

					blocker = New("TextButton", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "",
						ZIndex = 9990,
						Parent = screenGui,
					})
					blocker.MouseButton1Click:Connect(closeDropdown)

					local absPos  = ddOuter.AbsolutePosition
					local absSize = ddOuter.AbsoluteSize
					local listCount = math.max(#list, 1)
					local listH   = math.clamp(listCount * 22, 22, 134)

					local pOuter, pInner = Util.CreateHardBorder(screenGui, UDim2.fromOffset(absSize.X, 0), UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 2), Library.Theme.MainTop, Library.Theme.MainBottom, true)
					pOuter.ClipsDescendants = true
					pOuter.ZIndex = 9995
					Util.AddSkeetGradientBar(pInner, 1)
					-- Slide-in entrance: drop slightly above final spot and fade in
					pOuter.BackgroundTransparency = 1
					popOuter = pOuter

					local scroll = New("ScrollingFrame", {
						Size = UDim2.new(1, 0, 1, -2),
						Position = UDim2.fromOffset(0, 2),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 2,
						ScrollBarImageColor3 = Library.Theme.Accent1,
						CanvasSize = UDim2.new(0, 0, 0, #list * 22),
						AutomaticCanvasSize = Enum.AutomaticSize.None,
						ZIndex = 9996,
						Parent = pInner,
					})
					Util.RegisterTheme(scroll, "ScrollBarImageColor3", "AccentColor")
					New("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Parent = scroll,
					})

					if #list == 0 then
						New("TextLabel", {
							Size = UDim2.new(1, 0, 0, 22),
							BackgroundTransparency = 1,
							Font = Library.Theme.Font,
							TextSize = Library.Theme.FontSize,
							TextColor3 = Library.Theme.TextDark,
							Text = "  None",
							ZIndex = 9997,
							Parent = scroll,
						})
					else
						for _, item in ipairs(list) do
							local isSelected = isMulti and (multiSelected[item] == true) or (curVal == item)
							local itemBtn = New("TextButton", {
								Size = UDim2.new(1, 0, 0, 22),
								BackgroundTransparency = 1,
								BackgroundColor3 = Library.Theme.ControlHover,
								BorderSizePixel = 0,
								Font = Library.Theme.Font,
								TextSize = Library.Theme.FontSize,
								TextXAlignment = Enum.TextXAlignment.Left,
								Text = "   " .. tostring(item),
								TextColor3 = isSelected and Library.Theme.Accent1 or Library.Theme.TextDim,
								ZIndex = 9997,
								Parent = scroll,
							})

							local itemCheck = nil
							if isMulti then
								itemCheck = New("ImageLabel", {
									Size = isSelected and UDim2.fromOffset(10, 10) or UDim2.fromOffset(0, 0),
									Position = UDim2.new(1, -16, 0.5, 0),
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundTransparency = 1,
									Image = Library.Icons.Check,
									ImageColor3 = Library.Theme.Accent1,
									ImageTransparency = isSelected and 0 or 1,
									ZIndex = 9998,
									Parent = itemBtn,
								})
								Util.RegisterTheme(itemCheck, "ImageColor3", "AccentColor")
							end

				itemBtn.MouseEnter:Connect(function()
					Util.Tween(itemBtn, 0.08, { BackgroundTransparency = 0 })
				end)
				itemBtn.MouseLeave:Connect(function()
					Util.Tween(itemBtn, 0.08, { BackgroundTransparency = 1 })
				end)

							itemBtn.MouseButton1Click:Connect(function()
								-- Subtle particle feedback on dropdown selection
								task.delay(0.04, function()
									if itemBtn and itemBtn.Parent then Library:CreateSuccessBurst(itemBtn) end
								end)
								if isMulti then
									multiSelected[item] = not multiSelected[item]
									local sel = multiSelected[item]
									Util.Tween(itemBtn, 0.12, { TextColor3 = sel and Library.Theme.Accent1 or Library.Theme.TextDim })
									if itemCheck then
										if sel then
											itemCheck.ImageTransparency = 0
											itemCheck.Size = UDim2.fromOffset(4, 4)
											Util.Tween(itemCheck, 0.15, { Size = UDim2.fromOffset(10, 10) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
										else
											Util.Tween(itemCheck, 0.1, { Size = UDim2.fromOffset(0, 0), ImageTransparency = 1 })
										end
									end
									currentLabel.Text = getDisplayString()
									Library.Flags[flag] = multiSelected
									cb(multiSelected)
								else
									curVal = item
									currentLabel.Text = tostring(item)
									Library.Flags[flag] = item
									cb(item)
									closeDropdown()
								end
							end)
						end
					end

					local targetSize = UDim2.fromOffset(absSize.X, listH + 4)
					local startPos = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 2)
					pOuter.Position = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y - 10)
					pOuter.BackgroundTransparency = 1
					pInner.BackgroundTransparency = 1
					Util.Tween(pOuter, 0.22, { Position = startPos, BackgroundTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					Util.Tween(pInner, 0.22, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					local sizeTween = Util.Tween(pOuter, 0.2, { Size = targetSize }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					-- Stagger-reveal: items slide down + fade in with a cascade
					local itemIndex = 0
					for _, child in ipairs(scroll:GetChildren()) do
						if child:IsA("TextButton") then
							itemIndex = itemIndex + 1
							local targetPos = child.Position
							child.TextTransparency = 1
							child.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset - 8)
							task.delay(0.03 + itemIndex * 0.025, function()
								if child and child.Parent then
									Util.Tween(child, 0.18, { TextTransparency = 0, Position = targetPos }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
								end
							end)
						end
					end
					-- Flash the rainbow bar on open for extra pop
					local barFlash = pInner:FindFirstChild("SkeetRainbowBar", true)
					if barFlash then
						local coreBar = barFlash:FindFirstChild("CoreRgbBar")
						if coreBar then
							Util.Tween(coreBar, 0.25, { Size = UDim2.new(1, 0, 0, 3) })
							task.delay(0.3, function()
								if coreBar and coreBar.Parent then
									Util.Tween(coreBar, 0.3, { Size = UDim2.new(1, 0, 0, 1) })
								end
							end)
						end
					end
				end

				local clickBtn = New("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					Parent = ddOuter,
				})
				clickBtn.MouseButton1Click:Connect(openDropdown)
				hookTooltip(clickBtn, dCfg.Description)
				-- Feature settings gear (Settings = {...} spec), anchored right of the dd block
				if dCfg.Settings then
					local dGearHold = New("Frame", {
						Size = UDim2.fromOffset(14, 14),
						Position = UDim2.new(1, -16, 0, 18),
						BackgroundTransparency = 1,
						ZIndex = 8,
						Parent = row,
					})
					AttachGear({ Title = dCfg.GearTitle or dText, Settings = dCfg.Settings, Width = dCfg.GearWidth }, dGearHold)
				end

				Library.Flags[flag] = isMulti and multiSelected or curVal

				local Dropdown = {}
				function Dropdown:Set(val)
					if isMulti then
						multiSelected = {}
						if typeof(val) == "table" then
							for k, v in pairs(val) do
								if typeof(k) == "string" and v == true then
									multiSelected[k] = true
								elseif typeof(v) == "string" then
									multiSelected[v] = true
								end
							end
						end
						currentLabel.Text = getDisplayString()
						Library.Flags[flag] = multiSelected
						cb(multiSelected)
					else
						curVal = val
						currentLabel.Text = tostring(val)
						Library.Flags[flag] = val
						cb(val)
					end
				end

				function Dropdown:Get()
					return isMulti and multiSelected or curVal
				end

				function Dropdown:Refresh(newList, retainSelection)
					list = newList or {}
					if not retainSelection then
						if isMulti then
							multiSelected = {}
						else
							curVal = list[1] or ""
						end
					end
					currentLabel.Text = getDisplayString()
					Library.Flags[flag] = isMulti and multiSelected or curVal
				end

				Util.RegisterFlag(flag, Dropdown)
				return Dropdown
			end

			-- BUTTON (Icon support + Press compression + Ripple sweep + Sound)
			function Group:AddButton(bCfg)
				bCfg = bCfg or {}
				local bText   = bCfg.Text or "Button"
				local isRisky = bCfg.Risky or false
				local iconId  = bCfg.Icon
				local cb      = bCfg.Callback or function() end

				local topCol = isRisky and Library.Theme.Risky or Library.Theme.ControlTop
				local botCol = isRisky and Library.Theme.RiskyDark or Library.Theme.ControlBottom

				local btnOuter, btnInner = Util.CreateHardBorder(elemList, UDim2.new(1, 0, 0, 24), nil, topCol, botCol)

				-- Register for search
				table.insert(Library.SearchableControls, {
					Row = btnOuter,
					SearchText = string.lower(bText),
					Type = "Button",
					Groupbox = gbOuter,
				})

				local hasIcon = (iconId ~= nil and typeof(iconId) == "string")
				if hasIcon then
					local bIcon = New("ImageLabel", {
						Size = UDim2.fromOffset(13, 13),
						Position = UDim2.new(0, 8, 0.5, -6),
						BackgroundTransparency = 1,
						Image = iconId,
						ImageColor3 = isRisky and Color3.fromRGB(255, 255, 255) or Library.Theme.Accent1,
						ZIndex = btnInner.ZIndex + 2,
						Parent = btnInner,
					})
					if not isRisky then
						Util.RegisterTheme(bIcon, "ImageColor3", "AccentColor")
					end
				end

				local btnLabel = New("TextLabel", {
					Name = "ButtonLabel",
					Size = UDim2.new(1, hasIcon and -24 or 0, 1, 0),
					Position = UDim2.fromOffset(hasIcon and 24 or 0, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.FontBold,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					Text = bText,
					ZIndex = btnInner.ZIndex + 2,
					Parent = btnInner,
				})
				Util.RegisterTheme(btnLabel, "TextColor3", "FontColor")

				local clickBtn = New("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = btnInner.ZIndex + 4,
					Parent = btnOuter,
				})

				clickBtn.MouseEnter:Connect(function()
					-- Enhanced hover effect with subtle glow
					Util.Tween(btnInner, 0.1, { BackgroundColor3 = isRisky and Library.Theme.Risky or Library.Theme.ControlHover })
					Util.Tween(btnOuter, 0.1, { Size = UDim2.new(1, 2, 0, 26), Position = UDim2.new(0, -1, 0, -1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					Util.PlaySound("hover")
				end)
				clickBtn.MouseLeave:Connect(function()
					-- Return to normal state
					Util.Tween(btnInner, 0.1, { BackgroundColor3 = topCol })
					Util.Tween(btnOuter, 0.1, { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				end)
				clickBtn.MouseButton1Down:Connect(function()
					Util.Tween(btnInner, 0.06, { Size = UDim2.new(1, -3, 1, -1), Position = UDim2.fromOffset(1.5, 0.5) })
				end)
				clickBtn.MouseButton1Up:Connect(function()
					Util.Tween(btnInner, 0.1, { Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1) })
				end)
				clickBtn.MouseButton1Click:Connect(function()
					Util.PlaySound("click")
					-- Color flash (risky buttons don't flash accent green)
					local flashCol = isRisky and Color3.fromRGB(255, 130, 130) or Library.Theme.Accent1
					Util.Tween(btnInner, 0.04, { BackgroundColor3 = flashCol })
					task.delay(0.08, function() Util.Tween(btnInner, 0.14, { BackgroundColor3 = topCol }) end)

					-- Ripple sweep left → right
					local ripple = New("Frame", {
						Size = UDim2.new(0, 0, 1, 0),
						Position = UDim2.fromScale(0, 0),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 0.5,
						BorderSizePixel = 0,
						ZIndex = btnInner.ZIndex + 3,
						Parent = btnInner,
					})
					New("UIGradient", {
						Rotation = 0,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.45, 0.35),
							NumberSequenceKeypoint.new(1, 1),
						}),
						Parent = ripple,
					})
					local sweep = Util.Tween(ripple, 0.3, { Size = UDim2.new(1.6, 0, 1, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
					sweep.Completed:Connect(function() if ripple.Parent then ripple:Destroy() end end)

					-- Subtle particle burst on the button
					local pColor = isRisky and Library.Theme.Risky or Library.Theme.Accent1
					task.delay(0.05, function()
						if btnOuter and btnOuter.Parent then Library:CreateParticleEffect(btnOuter, pColor, 8, 0.6) end
					end)

					cb()
				end)
				hookTooltip(clickBtn, bCfg.Description)

				return btnOuter
			end

			-- TEXTBOX
			function Group:AddTextbox(tbCfg)
				tbCfg = tbCfg or {}
				local tbText = tbCfg.Text or tbCfg.Placeholder or ""
				local holder = tbCfg.Placeholder or ""
				local flag   = tbCfg.Flag or tbText
				local cb     = tbCfg.Callback or function() end
				local boxText = tbCfg.Default or ""

				local row = New("Frame", {
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundTransparency = 1,
					Parent = elemList,
				})

				local label = New("TextLabel", {
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = tbText,
					Parent = row,
				})
				Util.RegisterTheme(label, "TextColor3", "FontColor")

				local boxOuter, boxInner = Util.CreateHardBorder(row, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 16), Library.Theme.ControlTop, Library.Theme.ControlBottom)

				local box = New("TextBox", {
					Size = UDim2.new(1, -12, 1, 0),
					Position = UDim2.fromOffset(6, 0),
					BackgroundTransparency = 1,
					Font = Library.Theme.Font,
					TextSize = Library.Theme.FontSize,
					TextColor3 = Library.Theme.Text,
					PlaceholderText = holder,
					Text = boxText,
					PlaceholderColor3 = Library.Theme.TextDark,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
					Parent = boxInner,
				})
				Util.RegisterTheme(box, "TextColor3", "FontColor")

				box.FocusLost:Connect(function()
					Library.Flags[flag] = box.Text
					cb(box.Text)
				end)
				hookTooltip(box, tbCfg.Description)

				return box
			end

			return Group
		end

		function Tab:AddGroupbox(gCfg)
			gCfg = gCfg or {}
			local side = (gCfg.Side and string.lower(gCfg.Side) == "right") and rightCol or leftCol
			return Tab.CreateGroupbox(side, gCfg)
		end

		return Tab
	end

	-- Menu starts open → animate clean initial fade in
	if Library.Open then
		winOuter.Visible = true
		winScale.Scale = 0.94
		if hasCanvasGroup and winOuter:IsA("CanvasGroup") then
			winOuter.GroupTransparency = 1
			Util.Tween(winOuter, 0.35, { GroupTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		Util.Tween(winScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

		if blurOverlay then
			blurOverlay.Visible = true
			blurOverlay.BackgroundTransparency = 1
			Util.Tween(blurOverlay, 0.35, { BackgroundTransparency = 0.55 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		if blurEffect then
			blurEffect.Size = 0
			Util.Tween(blurEffect, 0.35, { Size = 14 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		if snowLayer then
			snowLayer.Visible = true
		end
	end

	Window.Root = winOuter
	return Window
end

function Library:SetFontSize(size)
	if not size or typeof(size) ~= "number" then return end
	self.Theme.FontSize = size
	if self.TextSizeRegistry then
		for _, reg in ipairs(self.TextSizeRegistry) do
			pcall(function()
				if reg.Instance and reg.Instance.Parent then
					reg.Instance.TextSize = math.clamp(math.floor(size + (reg.Delta or 0)), 8, 32)
				end
			end)
		end
	end
	if self.Registry and self.Registry["FontSize"] then
		for _, reg in ipairs(self.Registry["FontSize"]) do
			pcall(function()
				if reg.Instance and reg.Instance.Parent then
					reg.Instance[reg.Property] = size
				end
			end)
		end
	end
end

function Library:SetThemeColor(colorType, newColor)
	if not colorType or not newColor then return end

	-- Keep a global snapshot of the 5 public theme keys so we can re-apply
	-- on tab switches without needing to track each window separately
	if colorType == "AccentColor" or colorType == "Accent1" then
		Library.CurrentTheme = Library.CurrentTheme or {}
		Library.CurrentTheme.AccentColor = newColor
	elseif colorType == "FontColor" or colorType == "Text" then
		Library.CurrentTheme = Library.CurrentTheme or {}
		Library.CurrentTheme.FontColor = newColor
	elseif colorType == "MainColor" or colorType == "GroupTop" then
		Library.CurrentTheme = Library.CurrentTheme or {}
		Library.CurrentTheme.MainColor = newColor
	elseif colorType == "WindowColor" then
		Library.CurrentTheme = Library.CurrentTheme or {}
		Library.CurrentTheme.WindowColor = newColor
		Library.CurrentTheme.BackgroundColor = newColor
	elseif colorType == "BackgroundColor" or colorType == "MainTop" then
		Library.CurrentTheme = Library.CurrentTheme or {}
		Library.CurrentTheme.BackgroundColor = newColor
		Library.CurrentTheme.WindowColor = newColor
	elseif colorType == "OutlineColor" or colorType == "OuterBorder" then
		Library.CurrentTheme = Library.CurrentTheme or {}
		Library.CurrentTheme.OutlineColor = newColor
	end

	-- Repaint helper: updates the Theme key, every registered instance & signal callbacks
	local function applyKey(key, col)
		Library.Theme[key] = col
		if Library.Registry[key] then
			for _, item in ipairs(Library.Registry[key]) do
				if item.Instance and item.Instance.Parent then
					pcall(function()
						item.Instance[item.Property] = col
					end)
				end
			end
		end
		if Library.ThemeSignals[key] then
			for _, cb in ipairs(Library.ThemeSignals[key]) do
				pcall(cb, col)
			end
		end
	end

	-- Multiplies a color (clamped) to derive matching shades
	local function shade(col, mul)
		return Color3.new(
			math.clamp(col.R * mul, 0, 1),
			math.clamp(col.G * mul, 0, 1),
			math.clamp(col.B * mul, 0, 1)
		)
	end

	-- Live-update all registered UI elements across the whole menu, deriving related tones
	if colorType == "FontColor" or colorType == "Text" then
		applyKey("FontColor", newColor)
		applyKey("TextDim", shade(newColor, 0.69))
		applyKey("TextDark", shade(newColor, 0.44))
		-- Keep the old "Text" alias in sync so tweens use the live color
		Library.Theme.Text = newColor
	elseif colorType == "MainColor" or colorType == "GroupTop" then
		applyKey("MainColor", newColor)
		applyKey("GroupTop", newColor)
		applyKey("GroupBottom", shade(newColor, 0.71))
		applyKey("ControlTop", shade(newColor, 1.5))
		applyKey("ControlBottom", shade(newColor, 1.0))
		applyKey("ControlHover", shade(newColor, 1.93))
		applyKey("MidBorder", shade(newColor, 2.07))
	elseif colorType == "AccentColor" or colorType == "Accent1" then
		applyKey("AccentColor", newColor)
		applyKey("Accent1", newColor)
		applyKey("AccentDark", shade(newColor, 0.63))
	elseif colorType == "WindowColor" then
		applyKey("WindowColor", newColor)
		applyKey("BackgroundColor", newColor)
		applyKey("MainTop", newColor)
		applyKey("MainBottom", shade(newColor, 0.56))
	elseif colorType == "BackgroundColor" or colorType == "MainTop" then
		applyKey("BackgroundColor", newColor)
		applyKey("WindowColor", newColor)
		applyKey("MainTop", newColor)
		applyKey("MainBottom", shade(newColor, 0.56))
	elseif colorType == "OutlineColor" or colorType == "OuterBorder" then
		applyKey("OutlineColor", newColor)
		applyKey("OuterBorder", newColor)
	end
end

function Library:SetTheme(themeTable)
	for name, col in pairs(themeTable or {}) do
		Library:SetThemeColor(name, col)
	end
end

function Library:Unload()
	if self.Unloaded then return end
	self.Unloaded = true
	self.Open = false

	if typeof(self.OnUnload) == "function" then
		pcall(self.OnUnload)
	end

	for _, conn in ipairs(self.Connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(self.Connections)

	if blurEffect then
		pcall(function()
			blurEffect:Destroy()
		end)
		blurEffect = nil
	end

	if screenGui then
		pcall(function()
			screenGui:Destroy()
		end)
	end
end

print(("[Axiom] build %s loaded | searchbar = 'search...' | %d registered theme keys"):format(
	Library.Build or "?", (function() local n = 0 for _ in pairs(Library.ThemeSignals) do n = n + 1 end return n end)()))

return Library
