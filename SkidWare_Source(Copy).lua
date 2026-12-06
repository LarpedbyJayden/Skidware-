seelocal cloneref = (typeof(cloneref) == "function" and cloneref) or function(o) return o end
local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService = cloneref(game:GetService("GuiService"))
local Workspace = cloneref(game:GetService("Workspace"))
local Lighting = cloneref(game:GetService("Lighting"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local HttpService = cloneref(game:GetService("HttpService"))
local VirtualUser = cloneref(game:GetService("VirtualUser"))

local lp = Players.LocalPlayer
while not lp do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	lp = Players.LocalPlayer
end

local cam = Workspace.CurrentCamera
local mouse = lp:GetMouse()
local alive = true

local function getPointer()
	local m = UserInputService:GetMouseLocation()
	local ok, inset = pcall(function() return GuiService:GetGuiInset() end)
	if ok and inset then m = m - inset end
	return m
end

local function resolveGuiParent()
	if typeof(gethui) == "function" then
		local ok, holder = pcall(gethui)
		if ok and typeof(holder) == "Instance" then return holder end
	end
	local ok = pcall(function()
		local probe = Instance.new("ScreenGui")
		probe.Parent = CoreGui
		probe:Destroy()
	end)
	if ok then return CoreGui end
	return lp:WaitForChild("PlayerGui")
end

local GUI_PARENT = resolveGuiParent()
local GUI_NAME = "SkidWare_UI"
local OVERLAY_NAME = "SkidWare_Overlay"

for _, old in ipairs(GUI_PARENT:GetChildren()) do
	if old.Name == GUI_NAME or old.Name == OVERLAY_NAME then
		old:Destroy()
	end
end

local ThemePresets = {
	RoseSlate = {
		scheme = Color3.fromRGB(195, 129, 133),
		bg = Color3.fromRGB(14, 14, 14),
		bg2 = Color3.fromRGB(17, 17, 17),
		bg3 = Color3.fromRGB(22, 22, 22),
		bg4 = Color3.fromRGB(32, 32, 32),
		text = Color3.fromRGB(234, 234, 234),
		text2 = Color3.fromRGB(185, 185, 185),
	},
	CrimsonVoid = {
		scheme = Color3.fromRGB(230, 55, 70),
		bg = Color3.fromRGB(10, 10, 12),
		bg2 = Color3.fromRGB(15, 13, 16),
		bg3 = Color3.fromRGB(22, 18, 22),
		bg4 = Color3.fromRGB(34, 24, 30),
		text = Color3.fromRGB(242, 236, 238),
		text2 = Color3.fromRGB(190, 172, 176),
	},
	CyberBlue = {
		scheme = Color3.fromRGB(85, 175, 255),
		bg = Color3.fromRGB(11, 14, 20),
		bg2 = Color3.fromRGB(15, 19, 27),
		bg3 = Color3.fromRGB(20, 26, 36),
		bg4 = Color3.fromRGB(28, 36, 50),
		text = Color3.fromRGB(232, 240, 250),
		text2 = Color3.fromRGB(168, 185, 208),
	},
	EmeraldDark = {
		scheme = Color3.fromRGB(80, 215, 135),
		bg = Color3.fromRGB(11, 16, 14),
		bg2 = Color3.fromRGB(15, 21, 18),
		bg3 = Color3.fromRGB(20, 28, 24),
		bg4 = Color3.fromRGB(28, 39, 34),
		text = Color3.fromRGB(232, 245, 238),
		text2 = Color3.fromRGB(170, 198, 182),
	},
	Amethyst = {
		scheme = Color3.fromRGB(175, 115, 245),
		bg = Color3.fromRGB(14, 11, 18),
		bg2 = Color3.fromRGB(19, 15, 25),
		bg3 = Color3.fromRGB(25, 20, 33),
		bg4 = Color3.fromRGB(35, 28, 46),
		text = Color3.fromRGB(240, 234, 248),
		text2 = Color3.fromRGB(185, 172, 204),
	},
	AmberGold = {
		scheme = Color3.fromRGB(240, 175, 65),
		bg = Color3.fromRGB(16, 14, 11),
		bg2 = Color3.fromRGB(21, 18, 14),
		bg3 = Color3.fromRGB(28, 24, 18),
		bg4 = Color3.fromRGB(38, 33, 24),
		text = Color3.fromRGB(246, 240, 230),
		text2 = Color3.fromRGB(196, 184, 164),
	},
}

local Theme = {
	scheme = ThemePresets.RoseSlate.scheme,
	bg = ThemePresets.RoseSlate.bg,
	bg2 = ThemePresets.RoseSlate.bg2,
	bg3 = ThemePresets.RoseSlate.bg3,
	bg4 = ThemePresets.RoseSlate.bg4,
	text = ThemePresets.RoseSlate.text,
	text2 = ThemePresets.RoseSlate.text2,
	green = Color3.fromRGB(95, 205, 130),
	red = Color3.fromRGB(225, 75, 85),
}

local themeBindings = {}
local function bindTheme(obj, prop, key, condFn)
	table.insert(themeBindings, {obj = obj, prop = prop, key = key, cond = condFn})
end

local function create(class, props)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
	end
	pcall(function() o.AutoLocalize = false end)
	local parent = props.Parent
	for k, v in pairs(props) do
		if k ~= "Parent" then
			o[k] = v
		end
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function inset(frame)
	frame.BorderMode = Enum.BorderMode.Inset
	frame.BorderSizePixel = 1
	frame.BorderColor3 = Color3.new(0, 0, 0)
	return frame
end

local screenGui = create("ScreenGui", {
	Name = GUI_NAME,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = GUI_PARENT,
})

local mainWin = inset(create("Frame", {
	Name = "SkidWare",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(660, 420),
	BackgroundColor3 = Theme.bg,
	Active = true,
	Parent = screenGui,
}))
bindTheme(mainWin, "BackgroundColor3", "bg")

local uiScale = create("UIScale", {
	Scale = 1,
	Parent = mainWin,
})

local function autoFitScreen()
	cam = Workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
	local sx = (vp.X - 24) / 660
	local sy = (vp.Y - 24) / 420
	uiScale.Scale = math.clamp(math.min(sx, sy, 1), 0.45, 1.25)
end
autoFitScreen()
if cam then
	cam:GetPropertyChangedSignal("ViewportSize"):Connect(autoFitScreen)
end

local topBar = create("Frame", {
	BackgroundColor3 = Theme.bg2,
	Size = UDim2.new(1, 0, 0, 34),
	Active = true,
	Parent = mainWin,
})
inset(topBar)
bindTheme(topBar, "BackgroundColor3", "bg2")

local titleLbl = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.new(1, -110, 1, 0),
	Font = Enum.Font.GothamBold,
	Text = "SkidWare",
	TextColor3 = Theme.text,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = topBar,
})
bindTheme(titleLbl, "TextColor3", "text")

local toggleBtn = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(64, 22),
	BackgroundColor3 = Theme.bg4,
	Font = Enum.Font.GothamBold,
	Text = "HIDE",
	TextColor3 = Theme.scheme,
	TextSize = 11,
	Parent = topBar,
})
inset(toggleBtn)
bindTheme(toggleBtn, "BackgroundColor3", "bg4")
bindTheme(toggleBtn, "TextColor3", "scheme")

local mobileShowBtn = create("TextButton", {
	Visible = false,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromOffset(12, 120),
	Size = UDim2.fromOffset(82, 32),
	BackgroundColor3 = Theme.bg2,
	Font = Enum.Font.GothamBold,
	Text = "SkidWare",
	TextColor3 = Theme.scheme,
	TextSize = 12,
	ZIndex = 999999,
	Parent = screenGui,
})
inset(mobileShowBtn)
bindTheme(mobileShowBtn, "BackgroundColor3", "bg2")
bindTheme(mobileShowBtn, "TextColor3", "scheme")

local function setMenuVisible(v)
	mainWin.Visible = v
	mobileShowBtn.Visible = not v
end

toggleBtn.Activated:Connect(function()
	setMenuVisible(false)
end)

mobileShowBtn.Activated:Connect(function()
	setMenuVisible(true)
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.J then
		setMenuVisible(not mainWin.Visible)
	end
end)

do
	local dragging = false
	local dragStart, startPos
	topBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainWin.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = (input.Position - dragStart) / math.max(0.25, uiScale.Scale)
			mainWin.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local sidebar = inset(create("Frame", {
	Position = UDim2.fromOffset(8, 42),
	Size = UDim2.fromOffset(132, 370),
	BackgroundColor3 = Theme.bg2,
	Parent = mainWin,
}))
bindTheme(sidebar, "BackgroundColor3", "bg2")

local contentArea = inset(create("Frame", {
	Position = UDim2.fromOffset(146, 42),
	Size = UDim2.fromOffset(506, 370),
	BackgroundColor3 = Theme.bg2,
	ClipsDescendants = true,
	Parent = mainWin,
}))
bindTheme(contentArea, "BackgroundColor3", "bg2")

local tabs = {}
local pages = {}
local tabCount = 0
local activeTabName = "Player"

local function selectTab(name)
	activeTabName = name
	for tName, page in pairs(pages) do
		page.Visible = (tName == name)
	end
	for tName, btn in pairs(tabs) do
		btn.TextColor3 = (tName == name) and Theme.scheme or Theme.text2
		btn.BackgroundColor3 = (tName == name) and Theme.bg4 or Theme.bg3
	end
end

local function createTab(name)
	tabCount += 1
	local idx = tabCount
	local btn = create("TextButton", {
		Position = UDim2.fromOffset(8, 8 + (idx - 1) * 34),
		Size = UDim2.fromOffset(116, 28),
		BackgroundColor3 = Theme.bg3,
		Font = Enum.Font.GothamMedium,
		Text = name,
		TextColor3 = Theme.text2,
		TextSize = 13,
		AutoButtonColor = false,
		Parent = sidebar,
	})
	inset(btn)
	bindTheme(btn, "TextColor3", "scheme", function() return activeTabName == name end)
	bindTheme(btn, "TextColor3", "text2", function() return activeTabName ~= name end)
	bindTheme(btn, "BackgroundColor3", "bg4", function() return activeTabName == name end)
	bindTheme(btn, "BackgroundColor3", "bg3", function() return activeTabName ~= name end)

	local page = create("Frame", {
		Visible = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(506, 370),
		Parent = contentArea,
	})

	local function makeCol(xPos)
		local col = inset(create("ScrollingFrame", {
			Position = UDim2.fromOffset(xPos, 8),
			Size = UDim2.fromOffset(241, 354),
			BackgroundColor3 = Theme.bg,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = Theme.scheme,
			CanvasSize = UDim2.fromOffset(0, 1200),
			ClipsDescendants = true,
			Parent = page,
		}))
		bindTheme(col, "BackgroundColor3", "bg")
		bindTheme(col, "ScrollBarImageColor3", "scheme")

		local holder = create("Frame", {
			Name = "Holder",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.fromOffset(229, 1200),
			Parent = col,
		})

		local yCursor = 0
		local function addWidget(h)
			local y = yCursor
			yCursor += h + 6
			col.CanvasSize = UDim2.fromOffset(0, math.max(354, yCursor + 12))
			holder.Size = UDim2.fromOffset(229, yCursor)
			return y
		end

		return holder, addWidget
	end

	local leftHolder, leftAdd = makeCol(8)
	local rightHolder, rightAdd = makeCol(257)

	tabs[name] = btn
	pages[name] = page

	btn.Activated:Connect(function()
		selectTab(name)
	end)

	local api = {}
	function api:Section(title, side)
		local parentHolder = (side == "Right") and rightHolder or leftHolder
		local addY = (side == "Right") and rightAdd or leftAdd

		local secHeader = create("TextLabel", {
			Position = UDim2.fromOffset(0, addY(18)),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(229, 18),
			Font = Enum.Font.GothamBold,
			Text = string.upper(tostring(title or "SECTION")),
			TextColor3 = Theme.scheme,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parentHolder,
		})
		bindTheme(secHeader, "TextColor3", "scheme")

		local secApi = {}

		function secApi:Toggle(text, default, cb)
			local state = default and true or false
			local row = create("TextButton", {
				Position = UDim2.fromOffset(0, addY(26)),
				Size = UDim2.fromOffset(229, 26),
				BackgroundColor3 = Theme.bg3,
				Text = "",
				AutoButtonColor = false,
				Parent = parentHolder,
			})
			inset(row)
			bindTheme(row, "BackgroundColor3", "bg3")

			local box = create("Frame", {
				Position = UDim2.fromOffset(7, 7),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = state and Theme.scheme or Theme.bg4,
				Parent = row,
			})
			inset(box)
			bindTheme(box, "BackgroundColor3", "scheme", function() return state end)
			bindTheme(box, "BackgroundColor3", "bg4", function() return not state end)

			local lbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(25, 0),
				Size = UDim2.fromOffset(198, 26),
				Font = Enum.Font.GothamMedium,
				Text = text,
				TextColor3 = state and Theme.text or Theme.text2,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})
			bindTheme(lbl, "TextColor3", "text", function() return state end)
			bindTheme(lbl, "TextColor3", "text2", function() return not state end)

			row.Activated:Connect(function()
				state = not state
				box.BackgroundColor3 = state and Theme.scheme or Theme.bg4
				lbl.TextColor3 = state and Theme.text or Theme.text2
				if cb then cb(state) end
			end)
		end

		function secApi:Slider(text, minVal, maxVal, defaultVal, cb)
			local val = defaultVal or minVal
			local sliding = false

			local holder = create("Frame", {
				Position = UDim2.fromOffset(0, addY(36)),
				Size = UDim2.fromOffset(229, 36),
				BackgroundColor3 = Theme.bg3,
				Parent = parentHolder,
			})
			inset(holder)
			bindTheme(holder, "BackgroundColor3", "bg3")

			local topLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(7, 3),
				Size = UDim2.fromOffset(215, 14),
				Font = Enum.Font.GothamMedium,
				Text = string.format("%s: %d", text, val),
				TextColor3 = Theme.text2,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = holder,
			})
			bindTheme(topLbl, "TextColor3", "text2")

			local track = create("Frame", {
				Position = UDim2.fromOffset(7, 21),
				Size = UDim2.fromOffset(215, 9),
				BackgroundColor3 = Theme.bg4,
				Parent = holder,
			})
			inset(track)
			bindTheme(track, "BackgroundColor3", "bg4")

			local span = math.max(1e-6, maxVal - minVal)
			local ratio = math.clamp((val - minVal) / span, 0, 1)
			local fill = create("Frame", {
				Size = UDim2.fromOffset(math.floor(215 * ratio), 9),
				BackgroundColor3 = Theme.scheme,
				Parent = track,
			})
			bindTheme(fill, "BackgroundColor3", "scheme")

			local hit = create("TextButton", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(215, 18),
				Position = UDim2.fromOffset(0, -4),
				Text = "",
				Parent = track,
			})

			local function setFromX(x)
				local r = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
				val = math.floor(minVal + (maxVal - minVal) * r + 0.5)
				fill.Size = UDim2.fromOffset(math.floor(215 * r), 9)
				topLbl.Text = string.format("%s: %d", text, val)
				if cb then cb(val) end
			end

			hit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					setFromX(getPointer().X)
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					setFromX(getPointer().X)
				end
			end)
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = false
				end
			end)
		end

		function secApi:Selector(text, options, defaultIndex, cb)
			local idx = defaultIndex or 1
			local btn = create("TextButton", {
				Position = UDim2.fromOffset(0, addY(26)),
				Size = UDim2.fromOffset(229, 26),
				BackgroundColor3 = Theme.bg3,
				Font = Enum.Font.GothamMedium,
				Text = string.format("%s: %s", text, tostring(options[idx])),
				TextColor3 = Theme.text,
				TextSize = 12,
				AutoButtonColor = false,
				Parent = parentHolder,
			})
			inset(btn)
			bindTheme(btn, "BackgroundColor3", "bg3")
			bindTheme(btn, "TextColor3", "text")

			btn.Activated:Connect(function()
				idx = (idx % #options) + 1
				btn.Text = string.format("%s: %s", text, tostring(options[idx]))
				if cb then cb(options[idx]) end
			end)

			return {
				setOptions = function(newOpts, newIdx)
					options = (#newOpts > 0) and newOpts or {"None"}
					idx = math.clamp(newIdx or 1, 1, #options)
					btn.Text = string.format("%s: %s", text, tostring(options[idx]))
				end,
				getCurrent = function()
					return options[idx]
				end,
			}
		end

		function secApi:Button(text, cb)
			local btn = create("TextButton", {
				Position = UDim2.fromOffset(0, addY(26)),
				Size = UDim2.fromOffset(229, 26),
				BackgroundColor3 = Theme.bg4,
				Font = Enum.Font.GothamBold,
				Text = text,
				TextColor3 = Theme.text,
				TextSize = 12,
				AutoButtonColor = false,
				Parent = parentHolder,
			})
			inset(btn)
			bindTheme(btn, "BackgroundColor3", "bg4")
			bindTheme(btn, "TextColor3", "text")

			btn.Activated:Connect(function()
				if cb then cb() end
			end)
			return btn
		end

		function secApi:Label(text)
			local lbl = create("TextLabel", {
				Position = UDim2.fromOffset(0, addY(24)),
				BackgroundColor3 = Theme.bg3,
				Size = UDim2.fromOffset(229, 24),
				Font = Enum.Font.Code,
				Text = text,
				TextColor3 = Theme.text2,
				TextSize = 11,
				Parent = parentHolder,
			})
			inset(lbl)
			bindTheme(lbl, "BackgroundColor3", "bg3")
			bindTheme(lbl, "TextColor3", "text2")
			return lbl
		end

		return secApi
	end

	return api
end

local overlayGui = create("ScreenGui", {
	Name = OVERLAY_NAME,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999997,
	Parent = GUI_PARENT,
})

local fovRing = create("Frame", {
	Name = "FovRing",
	Visible = false,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(300, 300),
	BackgroundTransparency = 1,
	Parent = overlayGui,
})
create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = fovRing})
local fovStroke = create("UIStroke", {
	Color = Theme.scheme,
	Thickness = 1.5,
	Transparency = 0.25,
	Parent = fovRing,
})
bindTheme(fovStroke, "Color", "scheme")

local function applyThemePreset(presetName)
	local p = ThemePresets[presetName]
	if not p then return end
	Theme.scheme = p.scheme
	Theme.bg = p.bg
	Theme.bg2 = p.bg2
	Theme.bg3 = p.bg3
	Theme.bg4 = p.bg4
	Theme.text = p.text
	Theme.text2 = p.text2
	for _, b in ipairs(themeBindings) do
		if b.obj and b.obj.Parent then
			if not b.cond or b.cond() then
				b.obj[b.prop] = Theme[b.key]
			end
		end
	end
end

local cfg = {
	speedEnabled = false,
	walkSpeed = 16,
	jumpEnabled = false,
	jumpPower = 50,
	spinEnabled = false,
	spinSpeed = 25,
	flyEnabled = false,
	flySpeed = 60,
	noclipEnabled = false,
	infJumpEnabled = false,
	bhopEnabled = false,
	clickTpEnabled = false,
	antiRagdollEnabled = false,
	hipHeightEnabled = false,
	hipHeight = 0,
	gravityEnabled = false,
	gravityVal = 196,
	freeCamEnabled = false,
	freeCamSpeed = 55,
	xrayEnabled = false,
	antiAfkEnabled = true,

	targetNpcs = true,
	targetPlayers = true,
	teamCheckEnabled = false,

	aimbotEnabled = false,
	aimbotHoldOnly = false,
	aimbotFov = 150,
	aimbotSmooth = 30,
	aimPart = "Head",
	wallCheckEnabled = true,
	fovEnabled = false,
	fovValue = 70,
	showFovCircle = false,
	fullbrightEnabled = false,
	noFogEnabled = false,

	npcEspEnabled = false,
	playerEspEnabled = false,
	espHighlight = true,
	espBox3D = false,
	espCornerBox = true,
	espSkeleton = false,
	espHpBar = true,
	espInfo = true,
	espTracers = false,
	espLookVec = false,
	espHeadDot = true,
	espMaxDist = 500,
	espRefreshRate = 45,
	npcEspColor = Color3.fromRGB(195, 129, 133),
	playerEspColor = Color3.fromRGB(115, 175, 235),

	silentAimEnabled = false,
	silentAimFov = 180,
	silentAimChance = 100,
	silentAimSnapCam = true,
	noCooldownEnabled = false,
	rapidFireEnabled = false,
	triggerBotEnabled = false,
	triggerBoxEnabled = false,
	triggerBoxSize = 32,
	triggerDelay = 50,
	hitboxExpandEnabled = false,
	hitboxSize = 6,
	noRecoilEnabled = false,

	fpsBoostActive = false,
	fpsDisableParticles = true,
	fpsSmoothMaterials = true,
	fpsNoShadows = true,
}

local playerCharLookup = {}
local cachedNpcModels = {}
local playerRigCache = {}

local JOINT_NAMES = {
	{"Head", "UpperTorso"}, {"Head", "Torso"},
	{"UpperTorso", "LowerTorso"},
	{"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
	{"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
	{"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
	{"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
	{"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function buildRigCache(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not hum or not root then return nil end
	local head = model:FindFirstChild("Head") or root
	local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or root
	local joints = {}
	for _, pair in ipairs(JOINT_NAMES) do
		local pA = model:FindFirstChild(pair[1])
		local pB = model:FindFirstChild(pair[2])
		if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
			table.insert(joints, {pA, pB})
		end
	end
	return {
		model = model,
		hum = hum,
		root = root,
		head = head,
		torso = torso,
		joints = joints,
	}
end

local function registerPotentialNpc(model)
	if not model or not model:IsA("Model") then return end
	if playerCharLookup[model] then return end
	if cachedNpcModels[model] then return end
	local data = buildRigCache(model)
	if data then
		cachedNpcModels[model] = data
	end
end

local function rebuildTargetCaches()
	table.clear(playerCharLookup)
	table.clear(cachedNpcModels)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			playerCharLookup[plr.Character] = plr
		end
	end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and not playerCharLookup[obj] then
			registerPotentialNpc(obj)
		end
	end
end

local function bindPlayer(plr)
	if plr.Character then
		playerCharLookup[plr.Character] = plr
		cachedNpcModels[plr.Character] = nil
	end
	plr.CharacterAdded:Connect(function(char)
		playerCharLookup[char] = plr
		cachedNpcModels[char] = nil
		playerRigCache[char] = nil
	end)
	plr.CharacterRemoving:Connect(function(char)
		playerCharLookup[char] = nil
		playerRigCache[char] = nil
	end)
end

for _, plr in ipairs(Players:GetPlayers()) do
	bindPlayer(plr)
end
Players.PlayerAdded:Connect(bindPlayer)
Players.PlayerRemoving:Connect(function(plr)
	if plr.Character then
		playerCharLookup[plr.Character] = nil
		playerRigCache[plr.Character] = nil
	end
end)

rebuildTargetCaches()

Workspace.DescendantAdded:Connect(function(desc)
	if desc:IsA("Model") then
		task.defer(function()
			if desc.Parent and not playerCharLookup[desc] then
				registerPotentialNpc(desc)
			end
		end)
	elseif desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
		local mdl = desc.Parent
		task.defer(function()
			if mdl.Parent and not playerCharLookup[mdl] then
				registerPotentialNpc(mdl)
			end
		end)
	end
end)

Workspace.DescendantRemoving:Connect(function(desc)
	if cachedNpcModels[desc] then
		cachedNpcModels[desc] = nil
	end
end)

local function isTeammate(plr)
	if not cfg.teamCheckEnabled or not plr then return false end
	if lp.Team and plr.Team and lp.Team == plr.Team then
		return true
	end
	return false
end

local sharedRayParams = RaycastParams.new()
sharedRayParams.FilterType = Enum.RaycastFilterType.Exclude
local rayIgnoreList = {}

local function isPartVisible(fromPos, targetPart)
	if not cfg.wallCheckEnabled then return true end
	table.clear(rayIgnoreList)
	if cam then table.insert(rayIgnoreList, cam) end
	if lp.Character then table.insert(rayIgnoreList, lp.Character) end
	if targetPart and targetPart.Parent then table.insert(rayIgnoreList, targetPart.Parent) end
	sharedRayParams.FilterDescendantsInstances = rayIgnoreList
	local res = Workspace:Raycast(fromPos, targetPart.Position - fromPos, sharedRayParams)
	return res == nil
end

local function getTargets(includeNpcs, includePlayers)
	local list = {}

	if includePlayers then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= lp and not isTeammate(plr) then
				local char = plr.Character
				if char then
					local cached = playerRigCache[char]
					if not cached or not cached.root or not cached.root.Parent then
						cached = buildRigCache(char)
						playerRigCache[char] = cached
					end
					if cached and cached.hum and cached.hum.Health > 0 and cached.root and cached.root.Parent then
						table.insert(list, {
							model = char,
							hum = cached.hum,
							root = cached.root,
							head = cached.head,
							torso = cached.torso,
							joints = cached.joints,
							isPlayer = true,
							label = plr.DisplayName or plr.Name,
						})
					end
				end
			end
		end
	end

	if includeNpcs then
		for model, data in pairs(cachedNpcModels) do
			if not model.Parent or playerCharLookup[model] then
				cachedNpcModels[model] = nil
			elseif data.hum and data.hum.Health > 0 and data.root and data.root.Parent then
				table.insert(list, {
					model = model,
					hum = data.hum,
					root = data.root,
					head = data.head,
					torso = data.torso,
					joints = data.joints,
					isPlayer = false,
					label = model.Name,
				})
			end
		end
	end

	return list
end

local function getAimPartFromTarget(t)
	if cfg.aimPart == "Head" then
		return t.head or t.root
	elseif cfg.aimPart == "Root" then
		return t.root
	elseif cfg.aimPart == "Torso" then
		return t.torso or t.root
	end
	return t.head or t.root
end

local function getClosestTarget(maxFov)
	cam = Workspace.CurrentCamera
	if not cam then return nil end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestDist = maxFov

	for _, t in ipairs(getTargets(cfg.targetNpcs, cfg.targetPlayers)) do
		local part = getAimPartFromTarget(t)
		if part then
			local sp, onScreen = cam:WorldToViewportPoint(part.Position)
			if onScreen and sp.Z > 0 then
				local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
				if d < bestDist and isPartVisible(cam.CFrame.Position, part) then
					bestDist = d
					bestPart = part
				end
			end
		end
	end

	return bestPart
end

local function getTargetInTriggerZone(useBox, halfBoxPx, maxFov)
	cam = Workspace.CurrentCamera
	if not cam then return nil end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestDist = useBox and math.huge or maxFov

	for _, t in ipairs(getTargets(cfg.targetNpcs, cfg.targetPlayers)) do
		local part = getAimPartFromTarget(t)
		if part and part:IsA("BasePart") then
			local sp, onScreen = cam:WorldToViewportPoint(part.Position)
			if onScreen and sp.Z > 0 then
				local dx = math.abs(sp.X - center.X)
				local dy = math.abs(sp.Y - center.Y)
				local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
				local inside = useBox and (dx <= halfBoxPx and dy <= halfBoxPx) or (dist <= maxFov)
				if inside and dist < bestDist and isPartVisible(cam.CFrame.Position, part) then
					bestDist = dist
					bestPart = part
				end
			end
		end
	end

	return bestPart
end

local function fireEquippedGun(targetPart)
	local char = lp.Character
	if not char then return end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return end

	if targetPart and targetPart:IsA("BasePart") and cfg.silentAimEnabled and cfg.silentAimSnapCam and cam then
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetPart.Position)
	end

	pcall(function()
		tool:Activate()
	end)

	pcall(function()
		if mouse and mouse.Button1Down then
			mouse.Button1Down:Fire()
		end
	end)

	local containers = {tool, char, ReplicatedStorage}
	for _, rootObj in ipairs(containers) do
		for _, desc in ipairs(rootObj:GetDescendants()) do
			if desc:IsA("RemoteEvent") then
				local lower = string.lower(desc.Name)
				if string.find(lower, "fire") or string.find(lower, "shoot") or string.find(lower, "gun") or string.find(lower, "hit") or string.find(lower, "damage") or string.find(lower, "attack") then
					local hitPos = (targetPart and targetPart.Position) or (mouse and mouse.Hit and mouse.Hit.Position)
					if hitPos then
						pcall(function()
							desc:FireServer(hitPos, targetPart)
						end)
					end
				end
			end
		end
	end
end

local function clearGunCooldowns()
	local char = lp.Character
	if not char then return end
	local tool = char:FindFirstChildOfClass("Tool")
	local targets = {char}
	if tool then table.insert(targets, tool) end

	for _, rootObj in ipairs(targets) do
		for _, desc in ipairs(rootObj:GetDescendants()) do
			if desc:IsA("NumberValue") or desc:IsA("IntValue") then
				local n = string.lower(desc.Name)
				if string.find(n, "cooldown") or string.find(n, "cd") or string.find(n, "debounce") or string.find(n, "reload") or string.find(n, "firerate") or string.find(n, "delay") then
					desc.Value = 0
				end
			elseif desc:IsA("BoolValue") then
				local n = string.lower(desc.Name)
				if string.find(n, "cooldown") or string.find(n, "debounce") or string.find(n, "reload") or string.find(n, "equip") or string.find(n, "busy") then
					desc.Value = false
				end
			end
		end
		for attrName in pairs(rootObj:GetAttributes()) do
			local n = string.lower(attrName)
			if string.find(n, "cooldown") or string.find(n, "cd") or string.find(n, "debounce") or string.find(n, "reload") or string.find(n, "delay") then
				rootObj:SetAttribute(attrName, 0)
			end
		end
	end
end

local fpsConn = nil
local function optimizeInstance(obj)
	if not cfg.fpsBoostActive then return end
	if cfg.fpsSmoothMaterials and obj:IsA("BasePart") then
		obj.Material = Enum.Material.SmoothPlastic
		obj.Reflectance = 0
		if cfg.fpsNoShadows then
			obj.CastShadow = false
		end
	elseif cfg.fpsDisableParticles then
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
			obj.Enabled = false
		elseif obj:IsA("Beam") then
			obj.Enabled = false
		elseif obj:IsA("Decal") or obj:IsA("Texture") then
			obj.Transparency = 1
		end
	end
end

local function applyFpsBooster(enable)
	cfg.fpsBoostActive = enable
	if enable then
		if cfg.fpsNoShadows then
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 9e9
		end
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") then
				eff.Enabled = false
			end
		end
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 0
			pcall(function()
				terrain.Decoration = false
			end)
		end
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		for _, obj in ipairs(Workspace:GetDescendants()) do
			optimizeInstance(obj)
		end
		if not fpsConn then
			fpsConn = Workspace.DescendantAdded:Connect(function(obj)
				if cfg.fpsBoostActive then
					optimizeInstance(obj)
				end
			end)
		end
	else
		Lighting.GlobalShadows = true
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
		end)
	end
end

local xraySaved = {}
local function applyXray(enable)
	cfg.xrayEnabled = enable
	if enable then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("BasePart") and not obj:IsDescendantOf(lp.Character or Workspace) and obj.Transparency < 0.5 then
				local parentMdl = obj:FindFirstAncestorOfClass("Model")
				local isChar = parentMdl and (playerCharLookup[parentMdl] or cachedNpcModels[parentMdl])
				if not isChar then
					xraySaved[obj] = obj.LocalTransparencyModifier
					obj.LocalTransparencyModifier = 0.65
				end
			end
		end
	else
		for part, oldVal in pairs(xraySaved) do
			if part and part.Parent then
				part.LocalTransparencyModifier = oldVal
			end
		end
		table.clear(xraySaved)
	end
end

local freeCamPos = Vector3.zero
local freeCamRot = Vector2.zero
local function setFreeCam(enable)
	cfg.freeCamEnabled = enable
	cam = Workspace.CurrentCamera
	if enable and cam then
		freeCamPos = cam.CFrame.Position
		local rx, ry = cam.CFrame:ToOrientation()
		freeCamRot = Vector2.new(rx, ry)
		cam.CameraType = Enum.CameraType.Scriptable
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if root then root.Anchored = true end
	else
		if cam then cam.CameraType = Enum.CameraType.Custom end
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if root then root.Anchored = false end
	end
end

local function rejoinServer()
	pcall(function()
		if #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, lp)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
		end
	end)
end

local function serverHop(smallestFirst, statusLabel)
	if statusLabel then statusLabel.Text = "Scanning servers..." end
	task.spawn(function()
		local sortOrder = smallestFirst and "Asc" or "Desc"
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", game.PlaceId, sortOrder)
		local ok, raw = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and raw then
			local decOk, data = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if decOk and data and data.data then
				local candidates = {}
				for _, srv in ipairs(data.data) do
					if srv.id and srv.id ~= game.JobId and srv.playing and srv.maxPlayers and srv.playing < srv.maxPlayers then
						table.insert(candidates, srv.id)
					end
				end
				if #candidates > 0 then
					local chosen = smallestFirst and candidates[1] or candidates[math.random(1, #candidates)]
					if statusLabel then statusLabel.Text = "Hopping server..." end
					TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen, lp)
					return
				end
			end
		end
		if statusLabel then statusLabel.Text = "Fallback teleport..." end
		TeleportService:Teleport(game.PlaceId, lp)
	end)
end

local triggerBoxFrame = create("Frame", {
	Name = "TriggerBoxIndicator",
	Visible = false,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(64, 64),
	BackgroundTransparency = 1,
	Parent = overlayGui,
})
create("UIStroke", {
	Color = Theme.green,
	Thickness = 1.2,
	Transparency = 0.35,
	Parent = triggerBoxFrame,
})

local espFolder = Instance.new("Folder")
espFolder.Name = "SkidWare_ESP"
espFolder.Parent = screenGui

local espEntries = {}
local linePool = {}
local lineUsed = 0
local prevLineUsed = 0

local function beginLineBatch()
	prevLineUsed = lineUsed
	lineUsed = 0
end

local function endLineBatch()
	for i = lineUsed + 1, prevLineUsed do
		local fr = linePool[i]
		if fr then fr.Visible = false end
	end
end

local function drawLine2D(p1, p2, thickness, color, transparency)
	lineUsed += 1
	local fr = linePool[lineUsed]
	if not fr then
		fr = Instance.new("Frame")
		fr.AnchorPoint = Vector2.new(0.5, 0.5)
		fr.BorderSizePixel = 0
		fr.Parent = overlayGui
		linePool[lineUsed] = fr
	end
	local delta = p2 - p1
	local len = delta.Magnitude
	fr.Visible = true
	fr.BackgroundColor3 = color
	fr.BackgroundTransparency = transparency or 0.15
	fr.Size = UDim2.fromOffset(math.max(1, len), thickness or 2)
	fr.Position = UDim2.fromOffset((p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5)
	fr.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local function drawCornerBox2D(minX, minY, maxX, maxY, color)
	local w = maxX - minX
	local h = maxY - minY
	if w < 4 or h < 4 then return end
	local cw = math.min(12, w * 0.25)
	local ch = math.min(14, h * 0.25)

	local tl = Vector2.new(minX, minY)
	local tr = Vector2.new(maxX, minY)
	local bl = Vector2.new(minX, maxY)
	local br = Vector2.new(maxX, maxY)

	drawLine2D(tl, tl + Vector2.new(cw, 0), 1.5, color, 0.1)
	drawLine2D(tl, tl + Vector2.new(0, ch), 1.5, color, 0.1)
	drawLine2D(tr, tr + Vector2.new(-cw, 0), 1.5, color, 0.1)
	drawLine2D(tr, tr + Vector2.new(0, ch), 1.5, color, 0.1)
	drawLine2D(bl, bl + Vector2.new(cw, 0), 1.5, color, 0.1)
	drawLine2D(bl, bl + Vector2.new(0, -ch), 1.5, color, 0.1)
	drawLine2D(br, br + Vector2.new(-cw, 0), 1.5, color, 0.1)
	drawLine2D(br, br + Vector2.new(0, -ch), 1.5, color, 0.1)
end

local BOX_EDGES = {
	{1, 2}, {2, 3}, {3, 4}, {4, 1},
	{5, 6}, {6, 7}, {7, 8}, {8, 5},
	{1, 5}, {2, 6}, {3, 7}, {4, 8},
}

local function projectBoundsAnd3DBox(cf, size, color, draw3D)
	local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
	local corners3D = {
		cf * Vector3.new(-hx, -hy, -hz),
		cf * Vector3.new(hx, -hy, -hz),
		cf * Vector3.new(hx, hy, -hz),
		cf * Vector3.new(-hx, hy, -hz),
		cf * Vector3.new(-hx, -hy, hz),
		cf * Vector3.new(hx, -hy, hz),
		cf * Vector3.new(hx, hy, hz),
		cf * Vector3.new(-hx, hy, hz),
	}
	local pts = {}
	local minX, minY = math.huge, math.huge
	local maxX, maxY = -math.huge, -math.huge
	for i = 1, 8 do
		local sp, ok = cam:WorldToViewportPoint(corners3D[i])
		if not ok or sp.Z <= 0 then return nil end
		pts[i] = Vector2.new(sp.X, sp.Y)
		if sp.X < minX then minX = sp.X end
		if sp.Y < minY then minY = sp.Y end
		if sp.X > maxX then maxX = sp.X end
		if sp.Y > maxY then maxY = sp.Y end
	end
	if draw3D then
		for _, e in ipairs(BOX_EDGES) do
			drawLine2D(pts[e[1]], pts[e[2]], 1.5, color, 0.25)
		end
	end
	return minX, minY, maxX, maxY
end

local function drawSkeletonCached(joints, color)
	for _, pair in ipairs(joints) do
		local pA, pB = pair[1], pair[2]
		if pA.Parent and pB.Parent then
			local sA, okA = cam:WorldToViewportPoint(pA.Position)
			local sB, okB = cam:WorldToViewportPoint(pB.Position)
			if okA and okB and sA.Z > 0 and sB.Z > 0 then
				drawLine2D(Vector2.new(sA.X, sA.Y), Vector2.new(sB.X, sB.Y), 1.5, color, 0.2)
			end
		end
	end
end

local function removeEsp(model)
	local entry = espEntries[model]
	if entry then
		for _, inst in ipairs(entry.objs) do
			if inst and inst.Parent then inst:Destroy() end
		end
		espEntries[model] = nil
	end
end

local function getOrCreateEsp(target)
	if espEntries[target.model] then return espEntries[target.model] end

	local hl = Instance.new("Highlight")
	hl.Adornee = target.model
	hl.FillTransparency = 0.65
	hl.OutlineTransparency = 0.1
	hl.Parent = espFolder

	local bb = Instance.new("BillboardGui")
	bb.Adornee = target.head
	bb.Size = UDim2.fromOffset(195, 54)
	bb.StudsOffset = Vector3.new(0, 2.7, 0)
	bb.AlwaysOnTop = true
	bb.Parent = espFolder

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0.72, 0)
	lbl.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
	lbl.BackgroundTransparency = 0.3
	lbl.TextColor3 = Color3.fromRGB(234, 234, 234)
	lbl.Font = Enum.Font.Code
	lbl.TextScaled = true
	lbl.Parent = bb

	local hpBg = Instance.new("Frame")
	hpBg.Position = UDim2.new(0.05, 0, 0.78, 0)
	hpBg.Size = UDim2.new(0.9, 0, 0.16, 0)
	hpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	hpBg.BorderSizePixel = 0
	hpBg.Parent = bb

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Color3.fromRGB(95, 205, 130)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBg

	local headDot = nil
	if target.head and target.head:IsA("BasePart") then
		headDot = Instance.new("BillboardGui")
		headDot.Adornee = target.head
		headDot.Size = UDim2.fromOffset(10, 10)
		headDot.AlwaysOnTop = true
		headDot.Parent = espFolder

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromScale(1, 1)
		dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		dot.BorderSizePixel = 0
		dot.Parent = headDot
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	end

	local objs = {hl, bb}
	if headDot then table.insert(objs, headDot) end

	local entry = {
		model = target.model,
		hl = hl,
		bb = bb,
		lbl = lbl,
		hpBg = hpBg,
		hpFill = hpFill,
		headDot = headDot,
		objs = objs,
		lastHp = -1,
		lastDist = -1,
	}
	espEntries[target.model] = entry
	return entry
end

local function updateEsp()
	beginLineBatch()
	cam = Workspace.CurrentCamera
	if not cam then
		endLineBatch()
		return
	end
	local active = {}
	local origin = (lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") and lp.Character.HumanoidRootPart.Position) or cam.CFrame.Position
	local vpSize = cam.ViewportSize
	local bottomCenter = Vector2.new(vpSize.X * 0.5, vpSize.Y)
	local need2DBox = cfg.espBox3D or cfg.espCornerBox

	fovRing.Visible = cfg.showFovCircle and (cfg.aimbotEnabled or cfg.silentAimEnabled)
	if fovRing.Visible then
		local diam = (cfg.aimbotEnabled and cfg.aimbotFov or cfg.silentAimFov) * 2
		fovRing.Size = UDim2.fromOffset(diam, diam)
	end

	triggerBoxFrame.Visible = cfg.triggerBoxEnabled
	if triggerBoxFrame.Visible then
		local side = cfg.triggerBoxSize * 2
		triggerBoxFrame.Size = UDim2.fromOffset(side, side)
	end

	if cfg.npcEspEnabled or cfg.playerEspEnabled then
		for _, t in ipairs(getTargets(cfg.npcEspEnabled, cfg.playerEspEnabled)) do
			local dist = (t.root.Position - origin).Magnitude
			if dist <= cfg.espMaxDist then
				active[t.model] = true
				local entry = getOrCreateEsp(t)
				local col = t.isPlayer and cfg.playerEspColor or cfg.npcEspColor

				if entry.hl.Enabled ~= cfg.espHighlight then
					entry.hl.Enabled = cfg.espHighlight
				end
				if cfg.espHighlight then
					entry.hl.FillColor = col
					entry.hl.OutlineColor = Color3.new(1, 1, 1)
				end

				if entry.headDot and entry.headDot.Enabled ~= cfg.espHeadDot then
					entry.headDot.Enabled = cfg.espHeadDot
				end

				local showBb = cfg.espInfo or cfg.espHpBar
				if entry.bb.Enabled ~= showBb then
					entry.bb.Enabled = showBb
				end
				if showBb then
					entry.lbl.Visible = cfg.espInfo
					entry.hpBg.Visible = cfg.espHpBar
					local hpInt = math.floor(t.hum.Health)
					local distInt = math.floor(dist)
					if cfg.espInfo and (hpInt ~= entry.lastHp or distInt ~= entry.lastDist) then
						entry.lastHp = hpInt
						entry.lastDist = distInt
						local tagPrefix = t.isPlayer and "[PLR]" or "[NPC]"
						entry.lbl.Text = string.format("%s %s | %d HP | %dm", tagPrefix, t.label, hpInt, distInt)
					end
					if cfg.espHpBar then
						local ratio = math.clamp(t.hum.Health / math.max(1, t.hum.MaxHealth), 0, 1)
						entry.hpFill.Size = UDim2.fromScale(ratio, 1)
						entry.hpFill.BackgroundColor3 = ratio > 0.45 and Theme.green or Theme.red
					end
				end

				if cfg.espTracers or need2DBox or cfg.espSkeleton or cfg.espLookVec then
					local sp, onScreen = cam:WorldToViewportPoint(t.root.Position)
					if onScreen and sp.Z > 0 then
						if cfg.espTracers then
							drawLine2D(bottomCenter, Vector2.new(sp.X, sp.Y), 1.5, col, 0.25)
						end
						if need2DBox then
							local _, bSize = t.model:GetBoundingBox()
							local minX, minY, maxX, maxY = projectBoundsAnd3DBox(t.root.CFrame, bSize, col, cfg.espBox3D)
							if cfg.espCornerBox and minX then
								drawCornerBox2D(minX, minY, maxX, maxY, col)
							end
						end
						if cfg.espSkeleton then
							drawSkeletonCached(t.joints, col)
						end
						if cfg.espLookVec and t.head and t.head:IsA("BasePart") then
							local hStart, hOk = cam:WorldToViewportPoint(t.head.Position)
							local hEnd, eOk = cam:WorldToViewportPoint(t.head.Position + t.head.CFrame.LookVector * 4)
							if hOk and eOk and hStart.Z > 0 and hEnd.Z > 0 then
								drawLine2D(Vector2.new(hStart.X, hStart.Y), Vector2.new(hEnd.X, hEnd.Y), 1.5, Theme.green, 0.15)
							end
						end
					end
				end
			end
		end
	end

	for model in pairs(espEntries) do
		if not active[model] or not model.Parent then
			removeEsp(model)
		end
	end
	endLineBatch()
end

local savedHitboxes = {}
local function updateHitboxes()
	for part, oldData in pairs(savedHitboxes) do
		if not part or not part.Parent or not cfg.hitboxExpandEnabled then
			if part and part.Parent then
				pcall(function()
					part.Size = oldData.size
					part.Transparency = oldData.transparency
					part.CanCollide = oldData.canCollide
				end)
			end
			savedHitboxes[part] = nil
		end
	end
	if not cfg.hitboxExpandEnabled then return end
	for _, t in ipairs(getTargets(cfg.targetNpcs, cfg.targetPlayers)) do
		local tPart = getAimPartFromTarget(t)
		if tPart and tPart:IsA("BasePart") and not savedHitboxes[tPart] then
			savedHitboxes[tPart] = {
				size = tPart.Size,
				transparency = tPart.Transparency,
				canCollide = tPart.CanCollide,
			}
			pcall(function()
				tPart.Size = Vector3.new(cfg.hitboxSize, cfg.hitboxSize, cfg.hitboxSize)
				tPart.Transparency = 0.65
				tPart.CanCollide = false
			end)
		end
	end
end

local function applyNoclip()
	if not cfg.noclipEnabled then return end
	local char = lp.Character
	if not char then return end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BasePart") and obj.CanCollide then
			obj.CanCollide = false
		end
	end
end

local PlayerTab = createTab("Player")
local VisualTab = createTab("Visual")
local CombatTab = createTab("Combat")
local WorldTab = createTab("World")
local SettingsTab = createTab("Settings")

local pMove = PlayerTab:Section("Movement", "Left")
local pUtil = PlayerTab:Section("Character & Physics", "Right")

local vAim = VisualTab:Section("Aimbot & Camera", "Left")
local vEsp = VisualTab:Section("ESP (NPC & Player)", "Right")

local cSilent = CombatTab:Section("Silent Aim & Trigger", "Left")
local cMods = CombatTab:Section("Target Mode & Gun Mods", "Right")

local wTp = WorldTab:Section("Player Teleport & Spectate", "Left")
local wWp = WorldTab:Section("Waypoints & FreeCam", "Right")

local sTheme = SettingsTab:Section("Themes & UI", "Left")
local sServer = SettingsTab:Section("Server & Performance", "Right")

pMove:Toggle("Speed Boost", false, function(v)
	cfg.speedEnabled = v
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum and not v then hum.WalkSpeed = 16 end
end)

pMove:Slider("WalkSpeed", 16, 220, 16, function(v)
	cfg.walkSpeed = v
end)

pMove:Toggle("Jump Boost", false, function(v)
	cfg.jumpEnabled = v
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum and not v then hum.JumpPower = 50 end
end)

pMove:Slider("JumpPower", 50, 300, 50, function(v)
	cfg.jumpPower = v
end)

pMove:Toggle("Fly", false, function(v)
	cfg.flyEnabled = v
end)

pMove:Slider("Fly Speed", 10, 250, 60, function(v)
	cfg.flySpeed = v
end)

pMove:Toggle("Spin Bot", false, function(v)
	cfg.spinEnabled = v
end)

pMove:Slider("Spin Speed", 1, 120, 25, function(v)
	cfg.spinSpeed = v
end)

pUtil:Toggle("Noclip", false, function(v)
	cfg.noclipEnabled = v
	applyNoclip()
end)

pUtil:Toggle("Infinite Jump", false, function(v)
	cfg.infJumpEnabled = v
end)

pUtil:Toggle("Auto Bhop", false, function(v)
	cfg.bhopEnabled = v
end)

pUtil:Toggle("Click TP (Ctrl+Click)", false, function(v)
	cfg.clickTpEnabled = v
end)

pUtil:Toggle("Anti-Ragdoll", false, function(v)
	cfg.antiRagdollEnabled = v
end)

pUtil:Toggle("Custom HipHeight", false, function(v)
	cfg.hipHeightEnabled = v
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum and not v then hum.HipHeight = 0 end
end)

pUtil:Slider("HipHeight", -5, 30, 0, function(v)
	cfg.hipHeight = v
end)

pUtil:Toggle("Custom Gravity", false, function(v)
	cfg.gravityEnabled = v
	if not v then Workspace.Gravity = 196.2 end
end)

pUtil:Slider("Gravity", 10, 400, 196, function(v)
	cfg.gravityVal = v
end)

pUtil:Button("Respawn Character", function()
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.Health = 0 end
end)

vAim:Toggle("Aimbot", false, function(v)
	cfg.aimbotEnabled = v
end)

vAim:Toggle("Hold Right Click Only", false, function(v)
	cfg.aimbotHoldOnly = v
end)

vAim:Selector("Aim Part", {"Head", "Torso", "Root"}, 1, function(opt)
	cfg.aimPart = opt
end)

vAim:Slider("Aimbot FOV", 30, 500, 150, function(v)
	cfg.aimbotFov = v
end)

vAim:Slider("Aimbot Smoothness", 5, 100, 30, function(v)
	cfg.aimbotSmooth = v
end)

vAim:Toggle("FOV Changer", false, function(v)
	cfg.fovEnabled = v
	if not v and cam then cam.FieldOfView = 70 end
end)

vAim:Slider("Field of View", 50, 120, 70, function(v)
	cfg.fovValue = v
end)

vAim:Toggle("Show FOV Ring", false, function(v)
	cfg.showFovCircle = v
end)

vAim:Toggle("Fullbright", false, function(v)
	cfg.fullbrightEnabled = v
	if v then
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
	else
		Lighting.GlobalShadows = true
	end
end)

vAim:Toggle("Remove Fog", false, function(v)
	cfg.noFogEnabled = v
	if v then
		Lighting.FogEnd = 100000
	end
end)

vAim:Toggle("X-Ray Vision", false, function(v)
	applyXray(v)
end)

vEsp:Toggle("NPC ESP", false, function(v)
	cfg.npcEspEnabled = v
end)

vEsp:Toggle("Player ESP", false, function(v)
	cfg.playerEspEnabled = v
end)

vEsp:Toggle("Highlight", true, function(v)
	cfg.espHighlight = v
end)

vEsp:Toggle("Corner Box", true, function(v)
	cfg.espCornerBox = v
end)

vEsp:Toggle("3D Box (Heavier)", false, function(v)
	cfg.espBox3D = v
end)

vEsp:Toggle("Skeleton (Heavier)", false, function(v)
	cfg.espSkeleton = v
end)

vEsp:Toggle("HP Bar", true, function(v)
	cfg.espHpBar = v
end)

vEsp:Toggle("Info Tag", true, function(v)
	cfg.espInfo = v
end)

vEsp:Toggle("Head Dot", true, function(v)
	cfg.espHeadDot = v
end)

vEsp:Toggle("Tracers", false, function(v)
	cfg.espTracers = v
end)

vEsp:Toggle("Look Vector", false, function(v)
	cfg.espLookVec = v
end)

vEsp:Slider("ESP Refresh Rate", 15, 60, 45, function(v)
	cfg.espRefreshRate = v
end)

vEsp:Slider("Max Distance", 50, 1500, 500, function(v)
	cfg.espMaxDist = v
end)

cSilent:Toggle("Silent Aim", false, function(v)
	cfg.silentAimEnabled = v
end)

cSilent:Toggle("Snap Cam On Gun Fire", true, function(v)
	cfg.silentAimSnapCam = v
end)

cSilent:Slider("Silent Aim FOV", 30, 500, 180, function(v)
	cfg.silentAimFov = v
end)

cSilent:Slider("Hit Chance %", 1, 100, 100, function(v)
	cfg.silentAimChance = v
end)

cSilent:Toggle("Trigger Bot (FOV)", false, function(v)
	cfg.triggerBotEnabled = v
end)

cSilent:Toggle("Trigger Box (Center)", false, function(v)
	cfg.triggerBoxEnabled = v
end)

cSilent:Slider("Trigger Box Size", 8, 100, 32, function(v)
	cfg.triggerBoxSize = v
end)

cSilent:Slider("Trigger Delay (ms)", 15, 400, 50, function(v)
	cfg.triggerDelay = v
end)

cMods:Toggle("Target NPCs", true, function(v)
	cfg.targetNpcs = v
end)

cMods:Toggle("Target Players", true, function(v)
	cfg.targetPlayers = v
end)

cMods:Toggle("Team Check", false, function(v)
	cfg.teamCheckEnabled = v
end)

cMods:Toggle("Wallcheck", true, function(v)
	cfg.wallCheckEnabled = v
end)

cMods:Toggle("No Cooldown", false, function(v)
	cfg.noCooldownEnabled = v
	if v then clearGunCooldowns() end
end)

cMods:Toggle("Rapid Fire", false, function(v)
	cfg.rapidFireEnabled = v
end)

cMods:Toggle("No Recoil / Spread", false, function(v)
	cfg.noRecoilEnabled = v
end)

cMods:Toggle("Hitbox Expander", false, function(v)
	cfg.hitboxExpandEnabled = v
	updateHitboxes()
end)

cMods:Slider("Hitbox Size", 2, 20, 6, function(v)
	cfg.hitboxSize = v
	if cfg.hitboxExpandEnabled then
		for part in pairs(savedHitboxes) do
			if part and part.Parent then
				pcall(function()
					part.Size = Vector3.new(v, v, v)
				end)
			end
		end
	end
end)

local selectedPlayerName = "None"
local function getOtherPlayerNames()
	local names = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp then
			table.insert(names, plr.Name)
		end
	end
	if #names == 0 then
		table.insert(names, "None")
	end
	return names
end

local plrSelector = wTp:Selector("Player", getOtherPlayerNames(), 1, function(opt)
	selectedPlayerName = opt
end)
selectedPlayerName = plrSelector.getCurrent()

wTp:Button("Refresh Player List", function()
	local names = getOtherPlayerNames()
	plrSelector.setOptions(names, 1)
	selectedPlayerName = plrSelector.getCurrent()
end)

wTp:Button("Teleport To Player", function()
	local targetPlr = Players:FindFirstChild(selectedPlayerName)
	local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	local tRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
	if myRoot and tRoot then
		myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 2, 3)
	end
end)

local spectating = false
wTp:Toggle("Spectate Player", false, function(v)
	spectating = v
	cam = Workspace.CurrentCamera
	if not v and cam and lp.Character then
		local hum = lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then cam.CameraSubject = hum end
	end
end)

wTp:Button("Teleport To Nearest NPC", function()
	local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	local bestRoot, bestDist = nil, math.huge
	for _, t in ipairs(getTargets(true, false)) do
		local d = (t.root.Position - myRoot.Position).Magnitude
		if d < bestDist then
			bestDist = d
			bestRoot = t.root
		end
	end
	if bestRoot then
		myRoot.CFrame = bestRoot.CFrame * CFrame.new(0, 2, 4)
	end
end)

local savedWaypoint = nil
local wpLbl = wWp:Label("Waypoint: Not Set")

wWp:Button("Save Current Position", function()
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if root then
		savedWaypoint = root.CFrame
		wpLbl.Text = string.format("Saved: %.0f, %.0f, %.0f", root.Position.X, root.Position.Y, root.Position.Z)
	end
end)

wWp:Button("Teleport To Waypoint", function()
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if root and savedWaypoint then
		root.CFrame = savedWaypoint
	end
end)

wWp:Toggle("FreeCam", false, function(v)
	setFreeCam(v)
end)

wWp:Slider("FreeCam Speed", 10, 200, 55, function(v)
	cfg.freeCamSpeed = v
end)

sTheme:Selector("Theme Preset", {"RoseSlate", "CrimsonVoid", "CyberBlue", "EmeraldDark", "Amethyst", "AmberGold"}, 1, function(opt)
	applyThemePreset(opt)
end)

sTheme:Selector("Accent Color", {"Rose", "Crimson", "Cyan", "Emerald", "Purple", "Gold", "White"}, 1, function(opt)
	local map = {
		Rose = Color3.fromRGB(195, 129, 133),
		Crimson = Color3.fromRGB(230, 55, 70),
		Cyan = Color3.fromRGB(85, 195, 255),
		Emerald = Color3.fromRGB(80, 215, 135),
		Purple = Color3.fromRGB(175, 115, 245),
		Gold = Color3.fromRGB(240, 175, 65),
		White = Color3.fromRGB(240, 240, 240),
	}
	if map[opt] then
		Theme.scheme = map[opt]
		for _, b in ipairs(themeBindings) do
			if b.key == "scheme" and b.obj and b.obj.Parent then
				if not b.cond or b.cond() then
					b.obj[b.prop] = Theme.scheme
				end
			end
		end
	end
end)

sTheme:Slider("UI Scale %", 45, 125, 100, function(v)
	uiScale.Scale = v / 100
end)

sTheme:Toggle("Anti-AFK", true, function(v)
	cfg.antiAfkEnabled = v
end)

sTheme:Label("Toggle Key: J | Touch HIDE/SkidWare")

local serverStatusLbl = sServer:Label("Server: Ready")

sServer:Button("Rejoin Server", function()
	serverStatusLbl.Text = "Rejoining..."
	rejoinServer()
end)

sServer:Button("Server Hop (Random)", function()
	serverHop(false, serverStatusLbl)
end)

sServer:Button("Server Hop (Smallest)", function()
	serverHop(true, serverStatusLbl)
end)

sServer:Button("Copy JobId", function()
	if typeof(setclipboard) == "function" then
		pcall(function() setclipboard(tostring(game.JobId)) end)
		serverStatusLbl.Text = "JobId Copied!"
	else
		serverStatusLbl.Text = "No Clipboard API"
	end
end)

sServer:Toggle("FPS Booster", false, function(v)
	applyFpsBooster(v)
end)

local fpsLbl = sServer:Label("FPS: 60 | NPCs: 0 | Plrs: 0")

sServer:Button("Reset Hitboxes & ESP", function()
	cfg.hitboxExpandEnabled = false
	cfg.npcEspEnabled = false
	cfg.playerEspEnabled = false
	updateHitboxes()
	for model in pairs(espEntries) do
		removeEsp(model)
	end
	beginLineBatch()
	endLineBatch()
end)

sServer:Button("Unload SkidWare", function()
	alive = false
	cfg.hitboxExpandEnabled = false
	cfg.npcEspEnabled = false
	cfg.playerEspEnabled = false
	if cfg.freeCamEnabled then setFreeCam(false) end
	if cfg.xrayEnabled then applyXray(false) end
	updateHitboxes()
	for model in pairs(espEntries) do
		removeEsp(model)
	end
	if screenGui then screenGui:Destroy() end
	if overlayGui then overlayGui:Destroy() end
end)

selectTab("Player")

_G.SkidWare_GetSilentTarget = function(originPos)
	if not cfg.silentAimEnabled then return nil end
	if math.random(1, 100) > cfg.silentAimChance then return nil end
	local part = getClosestTarget(cfg.silentAimFov)
	if not part then return nil end
	local dir = originPos and (part.Position - originPos).Unit or nil
	return part, part.Position, dir
end

_G.SkidWare_GetSpreadMultiplier = function()
	return cfg.noRecoilEnabled and 0 or 1
end

lp.Idled:Connect(function()
	if alive and cfg.antiAfkEnabled then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.zero)
		end)
	end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if not alive or gpe then return end
	if cfg.infJumpEnabled and input.KeyCode == Enum.KeyCode.Space then
		local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
	if cfg.silentAimEnabled and cfg.silentAimSnapCam and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		local char = lp.Character
		if char and char:FindFirstChildOfClass("Tool") and cam then
			if math.random(1, 100) <= cfg.silentAimChance then
				local targetPart = getClosestTarget(cfg.silentAimFov)
				if targetPart then
					cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetPart.Position)
				end
			end
		end
	end
end)

mouse.Button1Down:Connect(function()
	if not alive then return end
	if cfg.clickTpEnabled and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if root and mouse.Hit then
			root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
		end
	end
end)

RunService.Stepped:Connect(function()
	if not alive then return end
	applyNoclip()
	local char = lp.Character
	if cfg.antiRagdollEnabled and char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		end
	end
end)

local lastTriggerShot = 0
local lastRapidShot = 0
local lastEspTick = 0
local lastHudTick = 0
local frameCounter = 0

RunService.RenderStepped:Connect(function(dt)
	if not alive then return end
	applyNoclip()
	cam = Workspace.CurrentCamera
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local now = os.clock()

	frameCounter += 1
	if (now - lastHudTick) >= 0.35 then
		local fps = math.floor(frameCounter / (now - lastHudTick) + 0.5)
		frameCounter = 0
		lastHudTick = now
		local npcCount = 0
		for _ in pairs(cachedNpcModels) do npcCount += 1 end
		local plrCount = math.max(0, #Players:GetPlayers() - 1)
		fpsLbl.Text = string.format("FPS: %d | NPCs: %d | Plrs: %d", fps, npcCount, plrCount)
	end

	if spectating and cam then
		local targetPlr = Players:FindFirstChild(selectedPlayerName)
		local tHum = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChildOfClass("Humanoid")
		if tHum then
			cam.CameraSubject = tHum
		end
	end

	if cfg.freeCamEnabled and cam then
		local delta = UserInputService:GetMouseDelta()
		freeCamRot = Vector2.new(
			math.clamp(freeCamRot.X - delta.Y * 0.004, -1.5, 1.5),
			freeCamRot.Y - delta.X * 0.004
		)
		local rotCf = CFrame.fromOrientation(freeCamRot.X, freeCamRot.Y, 0)
		local move = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rotCf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rotCf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rotCf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rotCf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
		if move.Magnitude > 0 then
			freeCamPos += move.Unit * cfg.freeCamSpeed * dt
		end
		cam.CFrame = CFrame.new(freeCamPos) * rotCf
	end

	if cfg.gravityEnabled then
		Workspace.Gravity = cfg.gravityVal
	end

	if hum then
		if cfg.speedEnabled then
			hum.WalkSpeed = cfg.walkSpeed
		end
		if cfg.jumpEnabled then
			hum.UseJumpPower = true
			hum.JumpPower = cfg.jumpPower
		end
		if cfg.hipHeightEnabled then
			hum.HipHeight = cfg.hipHeight
		end
		if cfg.bhopEnabled and hum.FloorMaterial ~= Enum.Material.Air and hum.MoveDirection.Magnitude > 0 then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end

	if cfg.flyEnabled and root and cam and not cfg.freeCamEnabled then
		local moveVec = Vector3.zero
		if hum and hum.MoveDirection.Magnitude > 0 then
			local rightFlat = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
			if rightFlat.Magnitude > 0 then rightFlat = rightFlat.Unit end
			local forwardAmt = hum.MoveDirection:Dot(cam.CFrame.LookVector)
			local rightAmt = hum.MoveDirection:Dot(cam.CFrame.RightVector)
			moveVec = (cam.CFrame.LookVector * forwardAmt) + (rightFlat * rightAmt)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec -= Vector3.yAxis end
		root.AssemblyLinearVelocity = Vector3.zero
		if moveVec.Magnitude > 0 then
			root.CFrame = root.CFrame + (moveVec.Unit * cfg.flySpeed * dt)
		end
	end

	if cfg.spinEnabled and root then
		root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(cfg.spinSpeed * 12) * dt, 0)
	end

	if cfg.fovEnabled and cam then
		cam.FieldOfView = cfg.fovValue
	end

	local aimActive = cfg.aimbotEnabled and (not cfg.aimbotHoldOnly or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
	if aimActive and cam and not cfg.freeCamEnabled then
		local targetPart = getClosestTarget(cfg.aimbotFov)
		if targetPart then
			local desired = CFrame.lookAt(cam.CFrame.Position, targetPart.Position)
			cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(cfg.aimbotSmooth / 100, 0.05, 1))
		end
	end

	if cfg.noCooldownEnabled and char then
		clearGunCooldowns()
	end

	if (cfg.triggerBotEnabled or cfg.triggerBoxEnabled) and char then
		local tool = char:FindFirstChildOfClass("Tool")
		local trigTarget = nil
		if cfg.triggerBoxEnabled then
			trigTarget = getTargetInTriggerZone(true, cfg.triggerBoxSize, cfg.silentAimFov)
		end
		if not trigTarget and cfg.triggerBotEnabled then
			trigTarget = getTargetInTriggerZone(false, cfg.triggerBoxSize, cfg.silentAimFov)
		end
		if tool and trigTarget and (now - lastTriggerShot) >= (cfg.triggerDelay / 1000) then
			lastTriggerShot = now
			fireEquippedGun(trigTarget)
		end
	end

	if cfg.rapidFireEnabled and char then
		local tool = char:FindFirstChildOfClass("Tool")
		local holdingFire = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		if tool and holdingFire and (now - lastRapidShot) >= 0.045 then
			lastRapidShot = now
			local targetPart = cfg.silentAimEnabled and getClosestTarget(cfg.silentAimFov) or nil
			fireEquippedGun(targetPart)
		end
	end

	if cfg.hitboxExpandEnabled then
		updateHitboxes()
	end

	if (now - lastEspTick) >= (1 / math.max(15, cfg.espRefreshRate)) then
		lastEspTick = now
		updateEsp()
	end
end)
-- ============================================================
-- CONFIG SYSTEM
-- ============================================================
local HttpService = game:GetService("HttpService")
local CONFIG_FOLDER = "SkidWare_Configs"
local AUTOLOAD_FILE = CONFIG_FOLDER .. "/autoload.txt"

if not isfolder(CONFIG_FOLDER) then
    makefolder(CONFIG_FOLDER)
end

local function getConfigs()
    local list = {}
    for _, file in ipairs(listfiles(CONFIG_FOLDER)) do
        local name = file:match("([^/\\]+)%.json$")
        if name then table.insert(list, name) end
    end
    return list
end

local function saveConfig(name)
    if not name or name == "" then return false end
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    local success, encoded = pcall(function()
        return HttpService:JSONEncode(cfg) -- 'cfg' is the table from the source
    end)
    if success then
        writefile(path, encoded)
        return true
    end
    return false
end

local function loadConfig(name)
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    if isfile(path) then
        local success, decoded = pcall(function()
            return HttpService:JSONDecode(readfile(path))
        end)
        if success and type(decoded) == "table" then
            for k, v in pairs(decoded) do
                cfg[k] = v -- Applies settings to SkidWare
            end
            return true
        end
    end
    return false
end

local function deleteConfig(name)
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    if isfile(path) then
        delfile(path)
        return true
    end
    return false
end

-- Auto Load Logic
if isfile(AUTOLOAD_FILE) then
    local autoName = readfile(AUTOLOAD_FILE)
    if autoName and autoName ~= "" then
        loadConfig(autoName)
    end
end
-- ============================================================
-- CONFIG UI TAB (Change syntax to match SkidWare's UI library)
-- ============================================================
local ConfigTab = Window:CreateTab("Configs", 4483362458) -- Or Window:AddTab("Configs")

local currentConfigName = "default"

ConfigTab:CreateInput({
    Name = "Config Name",
    CurrentValue = currentConfigName,
    PlaceholderText = "Enter config name...",
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        currentConfigName = text
    end,
})

ConfigTab:CreateButton({
    Name = "Save Config",
    Callback = function()
        if saveConfig(currentConfigName) then
            -- Replace with the library's Notify function
            print("Config Saved: " .. currentConfigName) 
        end
    end,
})

ConfigTab:CreateButton({
    Name = "Load Config",
    Callback = function()
        if loadConfig(currentConfigName) then
            print("Config Loaded: " .. currentConfigName)
        end
    end,
})

ConfigTab:CreateButton({
    Name = "Delete Config",
    Callback = function()
        if deleteConfig(currentConfigName) then
            print("Config Deleted: " .. currentConfigName)
        end
    end,
})

ConfigTab:CreateToggle({
    Name = "Auto Load on Execute",
    CurrentValue = isfile(AUTOLOAD_FILE),
    Flag = "AutoLoadToggle",
    Callback = function(state)
        if state then
            writefile(AUTOLOAD_FILE, currentConfigName)
        else
            if isfile(AUTOLOAD_FILE) then delfile(AUTOLOAD_FILE) end
        end
    end,
})
