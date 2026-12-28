-- Atlas combo/value/dont-stack panels: integrated with modal/schema code above,
-- handlers registered in OnChange block, tabs in sidebar list. Runs before
-- Atlas UI builds; watchers hook buttons when they appear, no yields.

do
-- Atlas Hive Combos panel: cards like metabee.bssmvalues.com/tools/combos
-- Name + buff + bees needed + shape, read live from HiveCombos.GetAll().
-- Small open animation (fade + scale). Tap "Combos" button to open/close.

const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const LocalPlayer = Players.LocalPlayer

local HiveCombos = nil
pcall(function()
	const M = ReplicatedStorage:FindFirstChild("HiveCombos") if M then HiveCombos = require(M) end
end)
-- Re-running Atlas must not leave a second panel or stale button hooks behind.
getgenv().AtlasCombosSession = (getgenv().AtlasCombosSession or 0) + 1
const Session = getgenv().AtlasCombosSession
pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Atlas panel", Text = "Panel code loaded", Duration = 5 }) end)
local GuiParent = nil
pcall(function() GuiParent = gethui and gethui() end)
GuiParent = GuiParent or LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
const OldGui = GuiParent:FindFirstChild("AtlasCombos")
if OldGui then OldGui:Destroy() end

const Gui = Instance.new("ScreenGui")
Gui.Name = "AtlasCombos"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = GuiParent

-- Drag like the Atlas main window: UIDragDetector (CustomOffset) on the
-- header bar, DragStart stores pointer + Position, moves coalesce on
-- PreRender. Header only, so buttons/search/scroll/cards never drag.
-- Touch + mouse both work through UIDragDetector. Position is clamped
-- on screen (Filter: inside the combo panel) and remembered in getgenv
-- for the session, so reopening/re-running keeps panels where left.
const RunService = game:GetService("RunService")
getgenv().AtlasPanelPositions = getgenv().AtlasPanelPositions or {}
const DragPanels = {}
local function ClampDragPosition(Obj, Pos)
	const Parent = Obj.Parent
	if not Parent then return Pos end
	const Bounds = Parent.AbsoluteSize
	const Size = Obj.AbsoluteSize
	if Bounds.X <= 0 or Bounds.Y <= 0 or Size.X <= 0 or Size.Y <= 0 then return Pos end
	const AnchorPx = Vector2.new(Pos.X.Scale * Bounds.X + Pos.X.Offset, Pos.Y.Scale * Bounds.Y + Pos.Y.Offset)
	const TopLeft = AnchorPx - Vector2.new(Obj.AnchorPoint.X * Size.X, Obj.AnchorPoint.Y * Size.Y)
	-- Wider than screen: stay centered. Taller than screen: pin header
	-- to the top so it is always reachable to drag back.
	const Left = if Size.X >= Bounds.X then (Bounds.X - Size.X) / 2 else math.clamp(TopLeft.X, 0, Bounds.X - Size.X)
	const Top = if Size.Y >= Bounds.Y then 0 else math.clamp(TopLeft.Y, 0, Bounds.Y - Size.Y)
	return UDim2.fromOffset(Left + Obj.AnchorPoint.X * Size.X, Top + Obj.AnchorPoint.Y * Size.Y)
end
local function MakeDraggable(Obj, Key, HeaderHeight, RightReserve)
	const Saved = getgenv().AtlasPanelPositions[Key]
	if typeof(Saved) == "UDim2" then Obj.Position = Saved end
	table.insert(DragPanels, { Obj = Obj, Key = Key })
	const Handle = Instance.new("Frame")
	Handle.Name = "DragHandle"
	Handle.Active = true
	Handle.BackgroundTransparency = 1
	Handle.BorderSizePixel = 0
	Handle.Size = UDim2.new(1, -(RightReserve or 0), 0, HeaderHeight)
	Handle.Position = UDim2.fromOffset(0, 0)
	Handle.ZIndex = Obj.ZIndex + 5
	Handle.Parent = Obj
	const Detector = Instance.new("UIDragDetector")
	Detector.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	Detector.Parent = Handle
	local StartPointer, StartPos, Pending = nil, nil, nil
	local function ApplyPending()
		if Pending then
			Obj.Position = Pending
			getgenv().AtlasPanelPositions[Key] = Pending
			Pending = nil
		end
	end
	local function QueueMove(Pointer)
		if not StartPointer or not StartPos then return end
		const WasPending = Pending ~= nil
		const Delta = Pointer - StartPointer
		Pending = ClampDragPosition(Obj, StartPos + UDim2.fromOffset(Delta.X, Delta.Y))
		if not WasPending then RunService.PreRender:Once(ApplyPending) end
	end
	Detector.DragStart:Connect(function(Pointer)
		StartPointer = Pointer
		StartPos = Obj.Position
		Pending = nil
	end)
	Detector.DragContinue:Connect(QueueMove)
	Detector.DragEnd:Connect(function(Pointer)
		QueueMove(Pointer)
		ApplyPending()
		StartPointer, StartPos = nil, nil
	end)
	-- Clamp once layout sizes are real: remembered spots AND first-open
	-- spots (Value starts right-of-center and overflowed small screens).
	task.defer(function()
		if Obj.Parent then
			Obj.Position = ClampDragPosition(Obj, Obj.Position)
			getgenv().AtlasPanelPositions[Key] = Obj.Position
		end
	end)
end
Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	for _, Entry in ipairs(DragPanels) do
		if Entry.Obj.Parent and typeof(getgenv().AtlasPanelPositions[Entry.Key]) == "UDim2" then
			Entry.Obj.Position = ClampDragPosition(Entry.Obj, Entry.Obj.Position)
			getgenv().AtlasPanelPositions[Entry.Key] = Entry.Obj.Position
		end
	end
end)

const OpenButton = Instance.new("TextButton")
OpenButton.Name = "CombosButton"
OpenButton.Size = UDim2.fromOffset(110, 44)
OpenButton.Position = UDim2.new(0, 16, 0, 90)
OpenButton.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
OpenButton.TextColor3 = Color3.new(1, 1, 1)
OpenButton.Font = Enum.Font.GothamBold
OpenButton.TextSize = 14
OpenButton.Text = "Combos"
OpenButton.ZIndex = 999
OpenButton.Parent = Gui
OpenButton.Visible = false
Instance.new("UICorner", OpenButton).CornerRadius = UDim.new(0, 8)
-- Drag the floating button like every panel header; a drag must not
-- toggle the panel on release (same 14px rule as combo cards).
local OpenButtonMoved = false
do
	const Saved = getgenv().AtlasPanelPositions.CombosButton
	if typeof(Saved) == "UDim2" then OpenButton.Position = Saved end
	const Detector = Instance.new("UIDragDetector")
	Detector.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	Detector.Parent = OpenButton
	local StartPointer, StartPos = nil, nil
	Detector.DragStart:Connect(function(Pointer)
		StartPointer, StartPos, OpenButtonMoved = Pointer, OpenButton.Position, false
	end)
	Detector.DragContinue:Connect(function(Pointer)
		if not StartPointer or not StartPos then return end
		const Delta = Pointer - StartPointer
		if Delta.Magnitude > 14 then OpenButtonMoved = true end
		OpenButton.Position = ClampDragPosition(OpenButton, StartPos + UDim2.fromOffset(Delta.X, Delta.Y))
		getgenv().AtlasPanelPositions.CombosButton = OpenButton.Position
	end)
	Detector.DragEnd:Connect(function() StartPointer, StartPos = nil, nil end)
end

-- Image refs: game data may give bare ids, double prefixes, or
-- rbxgameasset:// names. Normalize once; never invent an id.
local function NormalizeImage(Image)
	if type(Image) ~= "string" or Image == "" then return "" end
	Image = string.gsub(Image, "^%s+", "")
	Image = string.gsub(Image, "%s+$", "")
	Image = string.gsub(Image, "^rbxassetid://%s+", "rbxassetid://")
	while string.sub(Image, 1, 26) == "rbxassetid://rbxassetid://" do Image = string.sub(Image, 14) end
	if string.match(Image, "^%d+$") then return "rbxassetid://" .. Image end
	return Image
end
-- PreloadAsync YIELDS until done: always spawn it, never block a tap/
-- build. No success-cache skip: a cached "loaded" for an asset whose
-- label still shows IsLoaded=false poisoned retries forever.
-- IsLoaded is the truth; in-flight dedupe below is not a success cache.
const PreloadInFlight = {} -- normalized image id -> true while preloading
local function PreloadKey(Image)
	-- PreloadAsync callback ids may drop the rbxassetid:// prefix;
	-- key on the numeric id when there is one so clear/retry match.
	return string.match(tostring(Image), "%d+") or tostring(Image)
end
local function PreloadImages(Imgs)
	-- Bounded + deduped across calls: 204 cards share ~45 bee faces, so
	-- one batched call replaces hundreds of per-tile spawns. In-flight
	-- only (never a success cache): cleared per asset below, and by a
	-- 15s safety clear if a callback never fires. The ImageLabel still
	-- loads its own image either way; preload is only a head start.
	const Pending, Seen, Rest = {}, {}, {}
	for _, Img in ipairs(Imgs) do
		if Img.Parent and Img.Image ~= "" and not Img.IsLoaded and not Seen[PreloadKey(Img.Image)] and not PreloadInFlight[PreloadKey(Img.Image)] then
			Seen[PreloadKey(Img.Image)] = true
			if #Pending < 96 then table.insert(Pending, Img) else table.insert(Rest, Img) end
		end
	end
	if #Rest > 0 then task.delay(1, function() PreloadImages(Rest) end) end
	if #Pending == 0 then return end
	for _, Img in ipairs(Pending) do PreloadInFlight[PreloadKey(Img.Image)] = true end
	task.delay(15, function()
		for _, Img in ipairs(Pending) do PreloadInFlight[PreloadKey(Img.Image)] = nil end
	end)
	task.spawn(function()
		const Ok = pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(Pending, function(ContentId, Status)
				PreloadInFlight[PreloadKey(ContentId)] = nil
				if Status ~= Enum.AssetFetchStatus.Success then
					-- Retry only the asset that failed, not the whole batch:
					-- retrying all Pending per failure multiplied spawns.
					for _, Img in ipairs(Pending) do
						if PreloadKey(Img.Image) == PreloadKey(ContentId) and Img.Parent and not Img.IsLoaded then
							const Tries = (Img:GetAttribute("AtlasPreloadTries") or 0) + 1
							Img:SetAttribute("AtlasPreloadTries", Tries)
							if Tries <= 2 then task.delay(2, function() PreloadImages({ Img }) end) end
						end
					end
				end
			end)
		end)
		if not Ok then
			for _, Img in ipairs(Pending) do PreloadInFlight[PreloadKey(Img.Image)] = nil end
		end
	end)
end

const Panel = Instance.new("Frame")
Panel.Name = "Panel"
Panel.ZIndex = 998
Panel.AnchorPoint = Vector2.new(0.5, 0.5)
Panel.Size = UDim2.new(0.92, 0, 0.86, 0)
Panel.Position = UDim2.fromScale(0.5, 0.5)
Panel.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
Panel.BackgroundTransparency = 1
Panel.Visible = false
Panel.Parent = Gui
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 12)
const PanelLimit = Instance.new("UISizeConstraint")
PanelLimit.MaxSize = Vector2.new(520, 430)
PanelLimit.MinSize = Vector2.new(300, 300)
PanelLimit.Parent = Panel
const Scale = Instance.new("UIScale")
Scale.Scale = 0.92
Scale.Parent = Panel

-- Atlas main color is user-configurable (Configure Color): never hardcode
-- blue. Read the live color off the Atlas UI button and match it.
local AccentColor = Color3.fromRGB(42, 42, 42)
const AccentObjects = {}
local AccentButton = nil -- set by watcher when it hooks View All Combos
local ThemeBound = {}
const AccentHooks = {} -- stroke/painter refreshers, run on accent change
local function RefreshAccent()
	pcall(function()
		if type(a) == "table" and a.V then
			const Theme = a.V()
			AccentColor = Theme.MainColor()
			for _, Obj in ipairs(AccentObjects) do
				if Obj.Parent and not ThemeBound[Obj] then ThemeBound[Obj] = true Theme.BindMainColor(Obj) end
			end
		end
	end)
	-- No GetDescendants scan here: scanning gethui on every open could
	-- stall RefreshHive on "Loading your hive..." forever. The watcher
	-- already finds the button; just read its live Configure Color.
	if AccentButton and AccentButton.Parent then
		AccentColor = AccentButton.BackgroundColor3
	end
	for _, Obj in ipairs(AccentObjects) do
		if Obj.Parent then Obj.BackgroundColor3 = AccentColor end
	end
	for _, Hook in ipairs(AccentHooks) do pcall(Hook) end
	return AccentColor
end
const Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = AccentColor
Header.BorderSizePixel = 0
Header.Parent = Panel
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)
table.insert(AccentObjects, Header)
table.insert(AccentObjects, OpenButton)
const Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 0, 20)
Title.Position = UDim2.fromOffset(10, 3)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Text = "Hive Combos"
Title.Parent = Panel
const PanelHelp = Instance.new("TextLabel")
PanelHelp.Size = UDim2.new(1, -70, 0, 14)
PanelHelp.Position = UDim2.fromOffset(10, 21)
PanelHelp.BackgroundTransparency = 1
PanelHelp.TextColor3 = Color3.fromRGB(200, 200, 200)
PanelHelp.Font = Enum.Font.GothamMedium
PanelHelp.TextSize = 11
PanelHelp.TextXAlignment = Enum.TextXAlignment.Left
PanelHelp.Text = "Tap a combo. Best = can use now. Filter = color + goal."
PanelHelp.TextTruncate = Enum.TextTruncate.AtEnd
PanelHelp.Parent = Panel

const Search = Instance.new("TextBox")
Search.Name = "Search"
Search.Size = UDim2.new(1, -20, 0, 34) -- shrinks when Clear appears
Search.Position = UDim2.fromOffset(10, 40)
Search.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Search.TextColor3 = Color3.new(1, 1, 1)
Search.PlaceholderText = "Search bees, combos, or rewards..."
Search.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
Search.Font = Enum.Font.GothamMedium
Search.TextSize = 12
Search.Text = ""
Search.ClearTextOnFocus = false
Search.Parent = Panel
Instance.new("UICorner", Search).CornerRadius = UDim.new(0, 8)
const ClearSearch = Instance.new("TextButton")
ClearSearch.Name = "ClearSearch"
ClearSearch.Size = UDim2.fromOffset(48, 34)
ClearSearch.Position = UDim2.new(1, -128, 0, 40)
ClearSearch.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
ClearSearch.TextColor3 = Color3.new(1, 1, 1)
ClearSearch.Font = Enum.Font.GothamMedium
ClearSearch.TextSize = 12
ClearSearch.Text = "Clear"
ClearSearch.Visible = false -- only show when there is text to clear
ClearSearch.Parent = Panel
Instance.new("UICorner", ClearSearch).CornerRadius = UDim.new(0, 8)

const Close = Instance.new("TextButton")
Close.Name = "Close"
Close.Size = UDim2.fromOffset(34, 34)
Close.Position = UDim2.new(1, -44, 0, 4)
Close.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Font = Enum.Font.GothamBold
Close.TextSize = 14
Close.Text = "X"
Close.Parent = Panel
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)
MakeDraggable(Panel, "Combos", 34, 44) -- header drag, X stays tappable

-- Simple filters only: All / Best / Red / Blue / White / Lobs.
-- (More pills = clutter; search covers pollen/tokens/etc.)
local ActiveFilter = "All"
const BestColor = {}
for _, Name in ipairs({ "Red Team Go!", "Red Buds", "Red Faction", "Flames of Fury", "Fervent Wish", "Hot Shot", "Candlestack", "Molotovers" }) do BestColor[Name] = "Red" end
for _, Name in ipairs({ "Emboldening Song", "Blue Team Go!", "Puddle Buddies", "Bloat Buddies", "True Blue", "Hyper Pop", "Floating Wish", "Dazzling Drain", "Crystal Snowballs" }) do BestColor[Name] = "Blue" end
for _, Name in ipairs({ "Getting Revenge", "Gummy Force", "Greyscale", "Tri-Toss", "Pentamarks", "Petals in the Wind", "Fighter Jet", "Bleached Boosters", "Safari" }) do BestColor[Name] = "White" end
for _, Name in ipairs({ "Fusion Bomb", "TNT Time", "Microboosters", "Sillies", "The Three Kings", "Normies", "Bounce Brigade", "Jugglers", "Quick Converters", "Better Off Alone" }) do BestColor[Name] = "Best" end
local function NormComboName(Name)
	return string.gsub(string.lower(tostring(Name or "")), "^the ", "")
end
const BestNorm = {}
for Name, Color in pairs(BestColor) do BestNorm[NormComboName(Name)] = Color end
-- Curated community seed order (Dec 2026 picks): guidance for a
-- simple player, re-ranked by fits-your-hive first. Not a power
-- promise; top hives are not settled yet.
const SeedRank = {}
for I, Name in ipairs({ "Emboldening Song", "Sillies", "Bloat Buddies", "Red Buds", "Safari", "Fusion Bomb", "Normies", "Blue Team Go!", "Red Team Go!", "Puddle Buddies", "Getting Revenge", "Bounce Brigade", "Dazzling Drain", "Hyper Pop", "Gummy Force", "Better Off Alone" }) do SeedRank[NormComboName(Name)] = I end
const QuestCombos = { [NormComboName("Blue Team Go!")] = true, [NormComboName("Red Team Go!")] = true }
-- One odd combo entry must not blank the whole panel: only real
-- string names go on a card, anything else falls back to "Combo".
local function ComboTitle(Combo)
	for _, Field in ipairs({ "PlainName", "DisplayName", "Name" }) do
		if type(Combo[Field]) == "string" and Combo[Field] ~= "" then return Combo[Field] end
	end
	return "Combo"
end
const BestCache = {}
local function BestOf(Combo)
	if BestCache[Combo] ~= nil then return BestCache[Combo] end
	const Found = BestNorm[NormComboName(Combo.PlainName)] or BestNorm[NormComboName(Combo.Name)] or BestNorm[NormComboName(Combo.DisplayName)]
	-- Cache only a real "yes": a partial read (one name field in, the
	-- Best name field still blank) froze "not Best" forever, so that
	-- combo vanished from Best and its color pill even after the rest
	-- loaded. A "no" is three cheap lookups, so it is never cached.
	if Found then BestCache[Combo] = Found end
	return Found
end
-- Filtering lives in the Filter overlay only (user: what's the point of
-- Filter if pills already sit on the main panel). Main panel stays
-- header + search + Filter + cards, cards get the freed space.
local ActiveGoal = "All"
const PillButtons = {} -- All / Best, inside Filter overlay
const GoalButtons = {} -- Honey/Capacity/Lobs/Pollen/Convert/Attack, in Filter
const GearButtons = {} -- Blue/Red/White gear cards, in Filter
local function RefreshPills()
	for FilterName, Pill in pairs(PillButtons) do
		const Stroke = Pill:FindFirstChild("PickedStroke")
		if Stroke then Stroke.Enabled = FilterName == ActiveFilter and ActiveGoal == "All" Stroke.Color = AccentColor end
		Pill.BackgroundColor3 = if FilterName == ActiveFilter and ActiveGoal == "All" then Color3.fromRGB(52, 53, 56) else Color3.fromRGB(42, 42, 42)
	end
	for ColorName, Btn in pairs(GearButtons) do
		const Stroke = Btn:FindFirstChild("GearStroke")
		if Stroke then
			-- Selected gear = user accent, thicker; others keep gear tint.
			Stroke.Color = if ColorName == ActiveFilter then AccentColor else Btn:GetAttribute("GearTint")
			Stroke.Thickness = if ColorName == ActiveFilter then 3 else 2
		end
	end
end
local function RefreshGoalPills()
	for GoalName, Pill in pairs(GoalButtons) do
		const Stroke = Pill:FindFirstChild("PickedStroke")
		if Stroke then Stroke.Enabled = GoalName == ActiveGoal Stroke.Color = AccentColor end
		Pill.BackgroundColor3 = if GoalName == ActiveGoal then Color3.fromRGB(52, 53, 56) else Color3.fromRGB(42, 42, 42)
	end
end
table.insert(AccentHooks, function() RefreshPills() RefreshGoalPills() end)
-- Filter button: pick hive color by endgame gear, then goal counts.
local ListRef = nil
local BuildCardsRef = nil
const FilterButton = Instance.new("TextButton")
FilterButton.Size = UDim2.fromOffset(64, 34)
FilterButton.Position = UDim2.new(1, -74, 0, 40)
FilterButton.BackgroundColor3 = AccentColor
table.insert(AccentObjects, FilterButton)
FilterButton.TextColor3 = Color3.new(1, 1, 1)
FilterButton.Font = Enum.Font.GothamBold
FilterButton.TextSize = 12
FilterButton.Text = "Filter"
FilterButton.AutoButtonColor = false
FilterButton.Parent = Panel
Instance.new("UICorner", FilterButton).CornerRadius = UDim.new(0, 8)
Search.Size = UDim2.new(1, -90, 0, 34)
const FilterPanel = Instance.new("Frame")
FilterPanel.Size = UDim2.new(1, -16, 0, 246)
FilterPanel.Position = UDim2.fromOffset(8, 80)
FilterPanel.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
FilterPanel.BorderSizePixel = 0
FilterPanel.Visible = false
FilterPanel.ZIndex = 50
FilterPanel.Parent = Panel
Instance.new("UICorner", FilterPanel).CornerRadius = UDim.new(0, 12)
const FilterTitle = Instance.new("TextLabel")
FilterTitle.Size = UDim2.new(1, -16, 0, 20)
FilterTitle.Position = UDim2.fromOffset(8, 6)
FilterTitle.BackgroundTransparency = 1
FilterTitle.TextColor3 = Color3.new(1, 1, 1)
FilterTitle.Font = Enum.Font.GothamBold
FilterTitle.TextSize = 14
FilterTitle.TextXAlignment = Enum.TextXAlignment.Left
FilterTitle.Text = "Filter: hive color, then goal"
FilterTitle.ZIndex = 51
FilterTitle.Parent = FilterPanel
MakeDraggable(FilterPanel, "CombosFilter", 28, 0) -- drag by title, stays inside combo panel
-- Combo detail (BSS Tools detail page, slim Atlas style): tap a card
-- for title + bee count, Bees needed with rarity, mutation, gold hex
-- shape, buff/reward, then Select Position. Static frame here so
-- Filter/close can hide it; rows are filled by ShowComboDetail below.
const DetailPanel = Instance.new("Frame")
DetailPanel.Name = "ComboDetail"
DetailPanel.Size = UDim2.new(1, -16, 1, -88)
DetailPanel.Position = UDim2.fromOffset(8, 80)
DetailPanel.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
DetailPanel.BorderSizePixel = 0
DetailPanel.Visible = false
DetailPanel.ZIndex = 60
DetailPanel.Parent = Panel
Instance.new("UICorner", DetailPanel).CornerRadius = UDim.new(0, 12)
local DetailCombo = nil
const DetailBack = Instance.new("TextButton")
DetailBack.Size = UDim2.fromOffset(64, 30)
DetailBack.Position = UDim2.fromOffset(8, 6)
DetailBack.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
DetailBack.TextColor3 = Color3.new(1, 1, 1)
DetailBack.Font = Enum.Font.GothamBold
DetailBack.TextSize = 12
DetailBack.Text = "< Back"
DetailBack.AutoButtonColor = false
DetailBack.ZIndex = 61
DetailBack.Parent = DetailPanel
Instance.new("UICorner", DetailBack).CornerRadius = UDim.new(0, 8)
DetailBack.MouseButton1Click:Connect(function() DetailPanel.Visible = false end)
const DetailTitle = Instance.new("TextLabel")
DetailTitle.Size = UDim2.new(1, -86, 0, 30)
DetailTitle.Position = UDim2.fromOffset(78, 6)
DetailTitle.BackgroundTransparency = 1
DetailTitle.TextColor3 = Color3.new(1, 1, 1)
DetailTitle.Font = Enum.Font.GothamBold
DetailTitle.TextSize = 14
DetailTitle.TextXAlignment = Enum.TextXAlignment.Left
DetailTitle.TextTruncate = Enum.TextTruncate.AtEnd
DetailTitle.ZIndex = 61
DetailTitle.Parent = DetailPanel
const DetailMeta = Instance.new("TextLabel")
DetailMeta.Size = UDim2.new(1, -16, 0, 16)
DetailMeta.Position = UDim2.fromOffset(8, 38)
DetailMeta.BackgroundTransparency = 1
DetailMeta.TextColor3 = Color3.fromRGB(200, 200, 200)
DetailMeta.Font = Enum.Font.GothamMedium
DetailMeta.TextSize = 11
DetailMeta.TextXAlignment = Enum.TextXAlignment.Left
DetailMeta.TextTruncate = Enum.TextTruncate.AtEnd
DetailMeta.ZIndex = 61
DetailMeta.Parent = DetailPanel
const DetailScroll = Instance.new("ScrollingFrame")
DetailScroll.Size = UDim2.new(1, -16, 1, -118)
DetailScroll.Position = UDim2.fromOffset(8, 58)
DetailScroll.BackgroundTransparency = 1
DetailScroll.BorderSizePixel = 0
DetailScroll.ScrollBarThickness = 6
DetailScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DetailScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DetailScroll.ZIndex = 61
DetailScroll.Parent = DetailPanel
const DetailLayout = Instance.new("UIListLayout")
DetailLayout.Padding = UDim.new(0, 6)
DetailLayout.SortOrder = Enum.SortOrder.LayoutOrder
DetailLayout.Parent = DetailScroll
const DetailSelect = Instance.new("TextButton")
DetailSelect.Size = UDim2.new(1, -16, 0, 42)
DetailSelect.Position = UDim2.new(0, 8, 1, -50)
DetailSelect.BackgroundColor3 = AccentColor
table.insert(AccentObjects, DetailSelect)
DetailSelect.TextColor3 = Color3.new(1, 1, 1)
DetailSelect.Font = Enum.Font.GothamBold
DetailSelect.TextSize = 14
DetailSelect.Text = "Select Position"
DetailSelect.AutoButtonColor = false
DetailSelect.ZIndex = 61
DetailSelect.Parent = DetailPanel
Instance.new("UICorner", DetailSelect).CornerRadius = UDim.new(0, 8)
DetailSelect.MouseButton1Click:Connect(function()
	if not DetailCombo then return end
	getgenv().AtlasSelectedCombo = DetailCombo
	DetailPanel.Visible = false
	-- Hive grid is built later in this file; bridge is set by then.
	if getgenv().AtlasHiveToggle then
		getgenv().AtlasHiveToggle()
	else
		PanelHelp.Text = `Picked: {ComboTitle(DetailCombo)} - tap Select Bees`
	end
end)
const GearCards = {
	{ Color = "Blue", Gear = "Tide Popper", Tint = Color3.fromRGB(40, 90, 180) },
	{ Color = "Red", Gear = "Dark Scythe", Tint = Color3.fromRGB(170, 45, 45) },
	{ Color = "White", Gear = "Gummyballer", Label = "Gummy Baller", Tint = Color3.fromRGB(210, 210, 210) },
}
local StickerTypesCache = nil
local function GearImage(GearName)
	local Image = nil
	pcall(function()
		-- Same path Atlas sticker grid uses, no background sticker image.
		-- Refresh every call: caching the first non-empty read froze a
		-- partial StickerTypes table forever, so gear/sticker/value
		-- pictures stayed blank even after the rest finished loading.
		-- require/getupvalue are cheap; keep the old table only when
		-- this read comes back empty.
		const Stickers = ReplicatedStorage:FindFirstChild("Stickers")
		const ModuleInst = Stickers and Stickers:FindFirstChild("StickerTypes")
		if ModuleInst then
			const Module = require(ModuleInst)
			-- Atlas reads upvalue 1; if that shape ever changes, the
			-- module's own getter is the fallback, not a blank card.
			local Fresh = debug.getupvalue(Module.GetTypes, 1)
			if type(Fresh) ~= "table" or next(Fresh) == nil then
				const Ok, Got = pcall(Module.GetTypes)
				if Ok and type(Got) == "table" then Fresh = Got end
			end
			if type(Fresh) == "table" and next(Fresh) ~= nil then StickerTypesCache = Fresh end
		end
		const Types = StickerTypesCache
		if type(Types) ~= "table" or next(Types) == nil then StickerTypesCache = nil return end
		const Want = string.gsub(string.lower(GearName), "[^%a%d]", "")
		local Contain, ContainCount = nil, 0
		for Name, Entry in pairs(Types) do
			const Have = string.gsub(string.lower(tostring(Name)), "[^%a%d]", "")
			if type(Entry) == "table" and type(Entry.Image) == "string" and Entry.Image ~= "" then
				if Have == Want or Have == Want .. "sticker" then
					Image = Entry.Image
					break
				elseif string.find(Have, Want, 1, true) then
					-- e.g. key carries a prefix/suffix we do not know;
					-- only trust it when exactly one entry matches.
					Contain, ContainCount = Entry.Image, ContainCount + 1
				end
			end
		end
		if not Image and ContainCount == 1 then Image = Contain end
	end)
	return Image
end
const GearImageLabels = {}
for I, Card in ipairs(GearCards) do
	const Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1 / 3, -11, 0, 84)
	Btn.Position = UDim2.new((I - 1) / 3, 8, 0, 30)
	Btn.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
	Btn.Text = ""
	Btn.AutoButtonColor = false
	Btn.ZIndex = 51
	Btn.Parent = FilterPanel
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 10)
	const Stroke = Instance.new("UIStroke")
	Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	Stroke.Name = "GearStroke"
	Stroke.Color = Card.Tint
	Stroke.Thickness = 2
	Stroke.Parent = Btn
	Btn:SetAttribute("GearTint", Card.Tint)
	GearButtons[Card.Color] = Btn
	const Img = Instance.new("ImageLabel")
	Img.Size = UDim2.fromOffset(40, 40)
	Img.Position = UDim2.new(0.5, -20, 0, 4)
	Img.ImageColor3 = Color3.new(1, 1, 1)
	Img.BackgroundTransparency = 1
	Img.ScaleType = Enum.ScaleType.Fit
	Img.ZIndex = 52
	Img.Parent = Btn
	GearImageLabels[Card.Gear] = Img
	const Name = Instance.new("TextLabel")
	Name.Size = UDim2.new(1, -8, 0, 34)
	Name.Position = UDim2.fromOffset(4, 46)
	Name.BackgroundTransparency = 1
	Name.TextColor3 = Color3.new(1, 1, 1)
	Name.Font = Enum.Font.GothamBold
	Name.TextSize = 11
	Name.TextWrapped = true
	Name.Text = `{Card.Color}\n{Card.Label or Card.Gear}`
	Name.ZIndex = 52
	Name.Parent = Btn
	Btn.MouseButton1Click:Connect(function()
		-- Gear tap picks hive color and reloads goal counts for it;
		-- overlay stays open, goal tap below applies + closes.
		ActiveFilter = Card.Color
		RefreshPills()
		RefreshGoalPills()
		if ListRef then ListRef.CanvasPosition = Vector2.new(0, 0) end
		const Ok, Err = pcall(BuildCardsRef)
		if not Ok then warn("[Atlas Combos]", Err) end
		RefreshPills()
		RefreshGoalPills()
	end)
end
const FilterGoalTitle = Instance.new("TextLabel")
FilterGoalTitle.Size = UDim2.new(1, -16, 0, 18)
FilterGoalTitle.Position = UDim2.fromOffset(8, 120)
FilterGoalTitle.BackgroundTransparency = 1
FilterGoalTitle.TextColor3 = Color3.new(1, 1, 1)
FilterGoalTitle.Font = Enum.Font.GothamBold
FilterGoalTitle.TextSize = 13
FilterGoalTitle.TextXAlignment = Enum.TextXAlignment.Left
FilterGoalTitle.Text = "Goal (counts for your color)"
FilterGoalTitle.ZIndex = 51
FilterGoalTitle.Parent = FilterPanel
-- All/Best reset the color filter; goals combine with gear color.
-- Tap applies, closes Filter, loads cards. No pills on main panel.
for I, ChoiceName in ipairs({ "All", "Best", "Honey", "Capacity", "Lobs", "Pollen", "Convert", "Attack" }) do
	const Pill = Instance.new("TextButton")
	Pill.Name = "FilterChoice" .. ChoiceName
	Pill.Size = UDim2.new(0.25, -11, 0, 30)
	Pill.Position = UDim2.new(((I - 1) % 4) * 0.25, 8, 0, 140 + math.floor((I - 1) / 4) * 36)
	Pill.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
	Pill.TextColor3 = Color3.new(1, 1, 1)
	Pill.Font = Enum.Font.GothamMedium
	Pill.TextSize = 11
	Pill.Text = ChoiceName
	Pill.TextScaled = true
	const Lim = Instance.new("UITextSizeConstraint")
	Lim.MaxTextSize = 11
	Lim.MinTextSize = 8
	Lim.Parent = Pill
	Pill.AutoButtonColor = false
	Pill.ZIndex = 51
	Pill.Parent = FilterPanel
	Instance.new("UICorner", Pill).CornerRadius = UDim.new(0, 10)
	const Stroke = Instance.new("UIStroke")
	Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	Stroke.Name = "PickedStroke"
	Stroke.Color = AccentColor
	Stroke.Thickness = 2
	Stroke.Enabled = ChoiceName == "All"
	Stroke.Parent = Pill
	if ChoiceName == "All" or ChoiceName == "Best" then PillButtons[ChoiceName] = Pill else GoalButtons[ChoiceName] = Pill end
end
const FilterNote = Instance.new("TextLabel")
FilterNote.Size = UDim2.new(1, -16, 0, 28)
FilterNote.Position = UDim2.fromOffset(8, 212)
FilterNote.BackgroundTransparency = 1
FilterNote.TextColor3 = Color3.fromRGB(165, 165, 165)
FilterNote.Font = Enum.Font.GothamMedium
FilterNote.TextSize = 11
FilterNote.TextWrapped = true
FilterNote.TextXAlignment = Enum.TextXAlignment.Left
FilterNote.TextYAlignment = Enum.TextYAlignment.Top
FilterNote.Text = "Blue = Tide Popper, Red = Dark Scythe, White = Gummy Baller. Goal tap loads cards."
FilterNote.ZIndex = 51
FilterNote.Parent = FilterPanel
FilterButton.MouseButton1Click:Connect(function()
	FilterPanel.Visible = not FilterPanel.Visible
	if FilterPanel.Visible then
		DetailPanel.Visible = false
		RefreshAccent()
		RefreshPills()
		RefreshGoalPills()
		const Ok, Err = pcall(BuildCardsRef)
		if not Ok then warn("[Atlas Combos]", Err) end
		RefreshPills()
		RefreshGoalPills()
		-- Lazy: requiring StickerTypes at panel build could yield/delay.
		task.spawn(function()
			for GearName, Img in pairs(GearImageLabels) do
				-- Re-resolve every open, not only when blank/unloaded: a
				-- half-loaded StickerTypes read can pick a wrong
				-- containment match, and once that wrong picture loads
				-- the old check never replaced it with the exact one.
				const Found = GearImage(GearName)
				if Found then
					const Want = NormalizeImage(Found)
					if Img.Image ~= Want then Img.Image = Want end
					if not Img.IsLoaded then PreloadImages({ Img }) end
				end
			end
		end)
	end
end)
const List = Instance.new("ScrollingFrame")
List.Size = UDim2.new(1, -16, 1, -88)
List.Position = UDim2.fromOffset(8, 80)
List.BackgroundTransparency = 1
List.BorderSizePixel = 0
List.ScrollBarThickness = 6
List.CanvasSize = UDim2.new(0, 0, 0, 0)
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.Parent = Panel
ListRef = List
table.insert(AccentHooks, function()
	if ListRef then
		for _, Card in ipairs(ListRef:GetChildren()) do
			const Sel = Card:IsA("Frame") and Card:FindFirstChild("SelectedStroke")
			if Sel then Sel.Color = AccentColor end
		end
	end
end)
const Layout = Instance.new("UIGridLayout")
Layout.CellSize = UDim2.fromOffset(118, 212)
Layout.CellPadding = UDim2.fromOffset(6, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List
const EmptyLabel = Instance.new("TextLabel")
EmptyLabel.Size = UDim2.new(1, -20, 0, 44)
EmptyLabel.Position = UDim2.fromOffset(10, 140)
EmptyLabel.BackgroundTransparency = 1
EmptyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
EmptyLabel.Font = Enum.Font.GothamMedium
EmptyLabel.TextSize = 12
EmptyLabel.TextWrapped = true
EmptyLabel.Text = "No combos found. Try another bee or reward."
EmptyLabel.Visible = false
EmptyLabel.Parent = Panel

local BeeTypes = nil
pcall(function()
	const M = ReplicatedStorage:FindFirstChild("BeeTypes") if M then BeeTypes = require(M) end
end)
local AllBeeTypes = nil
local BeeTypesReady = false
local BeeTypesRefreshAt = 0
-- BeeTypes can load late or PARTIAL: freezing the first non-empty
-- read left missing bees grey/Mixed forever. Re-read at most every
-- 5s (one call per open/search burst, never per bee/card).
local function RefreshBeeTypes()
	if os.clock() < BeeTypesRefreshAt then return end
	BeeTypesRefreshAt = os.clock() + 5
	if not BeeTypes then
		-- Module itself can load late (5s wait timed out): retry the
		-- require with no yield, or faces/colors stay grey/Mixed and
		-- pill counts stay plain until Atlas is re-run, even though
		-- closing/reopening is what the help text tells players to do.
		const Module = ReplicatedStorage:FindFirstChild("BeeTypes")
		if Module then pcall(function() BeeTypes = require(Module) end) end
		if not BeeTypes then return end
	end
	const Ok, Result = pcall(BeeTypes.GetAllTypes)
	if Ok and type(Result) == "table" and next(Result) ~= nil then
		AllBeeTypes = Result
		BeeTypesReady = true
	end
end
local function BeeEntry(BeeName)
	if not BeeTypesReady then return nil end
	const Entry = AllBeeTypes[BeeName] or AllBeeTypes[string.gsub(tostring(BeeName), "Bee$", "")] or AllBeeTypes[tostring(BeeName) .. "Bee"]
	return if type(Entry) == "table" then Entry else nil
end
local function GetBeeImage(BeeName)
	if not BeeTypesReady then RefreshBeeTypes() end
	local Entry = BeeEntry(BeeName)
	-- Missing/half-read entry: one throttled re-read, then look again.
	if not Entry or type(Entry.FaceOutline) ~= "string" or Entry.FaceOutline == "" then
		RefreshBeeTypes()
		Entry = BeeEntry(BeeName)
	end
	return Entry
end
-- Fingerprint for the same-view guard: when more bees/faces land,
-- reopen must rebuild instead of showing the frozen grey tiles.
local function BeeTypesSig()
	if not BeeTypesReady then return "0" end
	local Count, Faces = 0, 0
	for _, Entry in pairs(AllBeeTypes) do
		Count += 1
		if type(Entry) == "table" and type(Entry.FaceOutline) == "string" then Faces += #Entry.FaceOutline end
	end
	return Count .. ":" .. Faces
end

-- A combo counts as fully read only when EVERY slot names a bee:
-- caching a partial list (2 of 3 slots read) froze wrong Needs text,
-- search and shape even after the rest loaded.
local function SlotsComplete(Combo)
	if type(Combo.Slots) ~= "table" or #Combo.Slots == 0 then return false end
	for _, Slot in ipairs(Combo.Slots) do
		if type(Slot) ~= "table" or type(Slot[3]) ~= "string" or Slot[3] == "" then return false end
	end
	return true
end
-- Shape also needs every slot's place read real: names alone let a
-- blank-coordinate first read collapse all tiles onto one spot, cache
-- that shape, and the same-view guard then blocked healing on reopen.
local function SlotsPlaced(Combo)
	if not SlotsComplete(Combo) then return false end
	for _, Slot in ipairs(Combo.Slots) do
		if tonumber(Slot[1]) == nil or tonumber(Slot[2]) == nil then return false end
	end
	return true
end
const BeeNamesCache = {}
local function BeeNames(Combo)
	if BeeNamesCache[Combo] then return BeeNamesCache[Combo] end
	local Names = {}
	-- Slots must be a real table: a string/number here errors in ipairs
	-- and blanks the whole panel (BuildCards is pcall'd).
	for _, Slot in ipairs(if type(Combo.Slots) == "table" then Combo.Slots else {}) do
		if type(Slot) == "table" and type(Slot[3]) == "string" and Slot[3] ~= "" then
			table.insert(Names, Slot[3])
		end
	end
	-- Empty read (odd/late Slots) must not stick: caching it would show
	-- "Needs 0 bees" plus wrong color/search until Atlas is re-run.
	if SlotsComplete(Combo) then BeeNamesCache[Combo] = Names end
	return Names
end

-- Bee colors are Red / Blue / Colorless: there is no "White" bee.
-- The pill says White (white hive), so Colorless must count as White
-- or colorless-majority combos never show under White at all.
local function NormColor(Value)
	if type(Value) ~= "string" then return nil end
	const Lower = string.gsub(string.lower(Value), "^%s*(.-)%s*$", "%1")
	if Lower == "red" then return "Red" end
	if Lower == "blue" then return "Blue" end
	if Lower == "white" or Lower == "colorless" or Lower == "none" then return "White" end
	return nil
end
const ComboColorCache = {}
local function ComboColor(Combo)
	-- Cache by the combo itself, not its name: nameless/odd entries all
	-- shared the "" key, so the first one's color stuck on every other.
	if ComboColorCache[Combo] then return ComboColorCache[Combo] end
	-- The combo's own Color field (confirmed in game data) beats
	-- guessing from its bees, and needs no BeeTypes load to work.
	const OwnColor = NormColor(Combo.Color)
	if OwnColor then
		ComboColorCache[Combo] = OwnColor
		return OwnColor
	end
	const Names = BeeNames(Combo)
	const Counts = { Red = 0, Blue = 0, White = 0 }
	local Resolved = 0
	for _, Bee in ipairs(Names) do
		const Entry = GetBeeImage(Bee)
		const Color = NormColor(Entry and (Entry.ColorTag or Entry.ColorType))
		if Color then
			Counts[Color] += 1
			Resolved += 1
		end
	end
	local Best, BestCount, Tie = "Mixed", 0, false
	for Color, Count in pairs(Counts) do
		if Count > BestCount then
			Best, BestCount, Tie = Color, Count, false
		elseif Count == BestCount and Count > 0 then
			Tie = true
		end
	end
	const Result = if Tie or BestCount == 0 then "Mixed" else Best
	-- Only cache once EVERY slot names a bee and every color could be
	-- read: Resolved == #Names is also true for a PARTIAL slot read
	-- (2 of 3 slots named), and caching that majority locked this
	-- combo into the wrong filter + pill count forever.
	if BeeTypesReady and BestCount > 0 and Resolved == #Names and SlotsComplete(Combo) then ComboColorCache[Combo] = Result end
	return Result
end
const LobCache = {}
local function GoalOf(Combo)
	-- Every name field, like the Lobs pill: PlainName alone missed a
	-- combo whose goal word (Bounce/Honey/...) sat only in Name or
	-- DisplayName, so goal pills disagreed with the main pills.
	const Text = string.lower(tostring(Combo.Display or "") .. " " .. tostring(Combo.PlainName or "") .. " " .. tostring(Combo.Name or "") .. " " .. tostring(Combo.DisplayName or ""))
	-- Whole-word starts only: plain find made "goo" match "good" and
	-- "lob" match "global", putting combos under the wrong goal.
	const Words = {}
	for Word in string.gmatch(Text, "%a+") do Words[Word] = true end
	local function HasPrefix(Prefix)
		for Word in pairs(Words) do if string.sub(Word, 1, #Prefix) == Prefix then return true end end
		return false
	end
	const Goals = {}
	if HasPrefix("capacity") then Goals.Capacity = true end
	if HasPrefix("lob") or HasPrefix("bounce") or HasPrefix("juggler") then Goals.Lobs = true end
	if HasPrefix("convert") or HasPrefix("conversion") then Goals.Convert = true end
	if HasPrefix("attack") or HasPrefix("damage") then Goals.Attack = true end
	if HasPrefix("pollen") then Goals.Pollen = true end
	if HasPrefix("honey") or Words.goo then Goals.Honey = true end
	return Goals
end
local function MatchesFilter(Combo, FilterName, GoalName)
	const Filter = FilterName or ActiveFilter
	const Goal = GoalName or ActiveGoal
	if Goal ~= "All" and not GoalOf(Combo)[Goal] then return false end
	if Filter == "All" then return true end
	if Filter == "Best" then return BestOf(Combo) ~= nil end
	if Filter == "Lobs" then
		if LobCache[Combo] ~= nil then return LobCache[Combo] end
		const IsLob = GoalOf(Combo).Lobs == true
		-- Cache only a real "yes": a partial read (Display in, name blank,
		-- or the reverse) froze "not Lobs" forever, so that combo vanished
		-- from Lobs and its pill count even after the missing half loaded.
		-- A "no" is one cheap string check, so it is never cached.
		if IsLob then LobCache[Combo] = IsLob end
		return IsLob
	end
	return BestOf(Combo) == Filter or ComboColor(Combo) == Filter
end

local CachedCombos = nil
local LastComboCheck = 0
local PillCountsKey = nil
local function UpdatePillCounts()
	-- Counts need bee colors; wait for BeeTypes instead of freezing
	-- wrong Red/Blue/White numbers on the pills forever.
	const CountsKey = ActiveFilter .. "\0" .. ActiveGoal
	if PillCountsKey == CountsKey or not CachedCombos or #CachedCombos == 0 then return end
	if not BeeTypesReady then GetBeeImage("Basic") end
	if not BeeTypesReady then
		-- BeeTypes late is fine if every combo carries its own Color:
		-- counts are still real, so pills do not sit numberless.
		for _, Combo in ipairs(CachedCombos) do
			if not NormColor(Combo.Color) then return end
		end
	end
	for FilterName, Pill in pairs(PillButtons) do
		local N = 0
		for _, Combo in ipairs(CachedCombos) do
			-- After gear tap counts are for that color: All = color total
			-- (not 204), Best = best in color. Tap All/Best still resets.
			const InColor = ActiveFilter == "All" or ActiveFilter == "Best" or MatchesFilter(Combo, ActiveFilter, "All")
			if InColor and (FilterName == "All" or BestOf(Combo) ~= nil) then N += 1 end
		end
		Pill.Text = FilterName .. " " .. N
	end
	for GoalName, Pill in pairs(GoalButtons) do
		local N = 0
		for _, Combo in ipairs(CachedCombos) do
			-- Goal count = cards that goal tap will show: color/Best
			-- filter plus goal (All = every combo with that goal).
			if (ActiveFilter == "All" or MatchesFilter(Combo, ActiveFilter, "All")) and GoalOf(Combo)[GoalName] then N += 1 end
		end
		Pill.Text = GoalName .. " " .. N
	end
	-- Only freeze counts once every combo's name + Display read real:
	-- an empty first read would lock wrong Best/Lobs numbers on the
	-- pills forever, even though BestOf/Lobs themselves now heal.
	-- (Legit blank Display just recounts on open; counts stay right.)
	local AllRead = true
	for _, Combo in ipairs(CachedCombos) do
		if ComboTitle(Combo) == "Combo" or type(Combo.Display) ~= "string" or Combo.Display == "" or not ComboColorCache[Combo] then AllRead = false break end
	end
	PillCountsKey = if AllRead then CountsKey else nil
end
local SelectedCard = nil
local HaystackCache = {}
local NeedsTextCache = {}
-- Reward/mutation can load after name/Display: a plain text cache froze
-- a card/search entry with no "First find"/mutation line forever, and
-- legit no-reward combos look the same as not-loaded-yet. Cache the
-- text with this cheap signature and rebuild when it changes.
local function ComboExtraSig(Combo)
	const Reward = if type(Combo.DiscoveryReward) == "table" then Combo.DiscoveryReward else nil
	local GiftSig = ""
	if type(Combo.Slots) == "table" then
		for _, Slot in ipairs(Combo.Slots) do
			if type(Slot) == "table" and (Slot[4] == true or Slot.Gifted == true) then GiftSig ..= "G" else GiftSig ..= "-" end
		end
	end
	return tostring(Combo.Mutation or "") .. "\0" .. tostring(Reward and Reward.Amount or "") .. "\0" .. tostring(Reward and Reward.Type or "") .. "\0" .. GiftSig
end
const ShapeCache = {}
const BeeTileCache = {}
-- Fill + open the combo detail. Gifted is claimed ONLY from game slot
-- flags (Slot[4]/Slot.Gifted); the combo keys dump has no Gifted field,
-- so site-known all-gifted combos are labeled unconfirmed, never faked.
const SiteGifted = { ["flow state"] = true, ["cat nap"] = true, ["gummy force"] = true, ["hyper pop"] = true, ["floating wish"] = true, ["dazzling drain"] = true, ["petals in the wind"] = true, ["pentamarks"] = true, ["fighter jet"] = true, ["flames of fury"] = true, ["fervent wish"] = true, ["better off alone"] = true }
local function ShowComboDetail(Combo)
	DetailCombo = Combo
	RefreshAccent()
	RefreshBeeTypes()
	FilterPanel.Visible = false
	for _, Child in ipairs(DetailScroll:GetChildren()) do
		if not Child:IsA("UIListLayout") then Child:Destroy() end
	end
	DetailTitle.Text = ComboTitle(Combo)
	const Bees = BeeNames(Combo)
	local GiftedCount, SlotTotal = 0, 0
	if type(Combo.Slots) == "table" then
		for _, Slot in ipairs(Combo.Slots) do
			if type(Slot) == "table" and type(Slot[3]) == "string" then
				SlotTotal += 1
				if Slot[4] == true or Slot.Gifted == true then GiftedCount += 1 end
			end
		end
	end
	const AllGifted = SlotTotal > 0 and GiftedCount == SlotTotal
	DetailMeta.Text = `{#Bees} bee{if #Bees == 1 then "" else "s"}` .. (if AllGifted then "  -  All gifted" else "")
	local Order = 0
	local function AddLabel(Text, Bold, Size, Color)
		Order += 1
		const Label = Instance.new("TextLabel")
		Label.LayoutOrder = Order
		Label.Size = UDim2.new(1, -8, 0, 0)
		Label.AutomaticSize = Enum.AutomaticSize.Y
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Color or Color3.fromRGB(200, 200, 200)
		Label.Font = if Bold then Enum.Font.GothamBold else Enum.Font.GothamMedium
		Label.TextSize = Size or 12
		Label.LineHeight = 1.18
		Label.TextWrapped = true
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextYAlignment = Enum.TextYAlignment.Top
		Label.Text = Text
		Label.ZIndex = 62
		Label.Parent = DetailScroll
		return Label
	end
	local function AddBeeTile(Parent, Bee, X, Y, TileSize)
		-- Gold hex look like the cards: rotated gold diamond behind an
		-- upright face tile; face is real BeeTypes FaceOutline only.
		const Hex = Instance.new("Frame")
		Hex.Size = UDim2.fromOffset(TileSize, TileSize)
		Hex.Position = UDim2.fromOffset(X, Y)
		Hex.Rotation = 45
		Hex.BackgroundColor3 = Color3.fromRGB(184, 134, 11)
		Hex.BorderSizePixel = 0
		Hex.ZIndex = 62
		Hex.Parent = Parent
		Instance.new("UICorner", Hex).CornerRadius = UDim.new(0, 4)
		const Tile = Instance.new("TextLabel")
		const Inner = TileSize * 0.86
		Tile.Size = UDim2.fromOffset(Inner, Inner)
		Tile.Position = UDim2.fromOffset(X + TileSize * 0.07, Y + TileSize * 0.07)
		const Entry = GetBeeImage(Bee)
		const Bg = if Entry and typeof(Entry.BodyColor) == "Color3" then Entry.BodyColor elseif Entry and typeof(Entry.ColorType3) == "Color3" then Entry.ColorType3 else Color3.fromRGB(237, 237, 237)
		Tile.BackgroundColor3 = Bg
		Tile.TextColor3 = Color3.fromRGB(30, 30, 30)
		Tile.Font = Enum.Font.GothamBold
		Tile.TextSize = 13
		Tile.Text = string.sub(Bee, 1, 1)
		Tile.ZIndex = 63
		Tile.Parent = Parent
		Instance.new("UICorner", Tile).CornerRadius = UDim.new(0, 6)
		const Stroke = Instance.new("UIStroke")
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Color = Color3.fromRGB(184, 134, 11)
		Stroke.Thickness = 2
		Stroke.Parent = Tile
		if Entry and type(Entry.FaceOutline) == "string" and Entry.FaceOutline ~= "" then
			const Img = Instance.new("ImageLabel")
			Img.Size = UDim2.fromScale(1, 1)
			Img.BackgroundTransparency = 1
			Img.ScaleType = Enum.ScaleType.Fit
			Img.Image = NormalizeImage(Entry.FaceOutline)
			Img.ImageColor3 = if Bg.R + Bg.G + Bg.B < 0.9 then Color3.new(1, 1, 1) else Color3.fromRGB(30, 30, 30)
			Img.ZIndex = 64
			Img.Parent = Tile
			if not Img.IsLoaded then PreloadImages({ Img }) end
			Tile.Text = ""
		end
	end
	if type(Combo.Display) == "string" and Combo.Display ~= "" then
		AddLabel(Combo.Display, true, 13, Color3.new(1, 1, 1))
	end
	AddLabel("Bees needed", true, 13, Color3.new(1, 1, 1))
	-- One row per bee kind (xN for repeats), rarity from BeeTypes.
	const Rows, RowByBee = {}, {}
	if type(Combo.Slots) == "table" then
		for _, Slot in ipairs(Combo.Slots) do
			if type(Slot) == "table" and type(Slot[3]) == "string" and Slot[3] ~= "" then
				local Row = RowByBee[Slot[3]]
				if not Row then
					Row = { Bee = Slot[3], Count = 0, Gifted = 0 }
					RowByBee[Slot[3]] = Row
					table.insert(Rows, Row)
				end
				Row.Count += 1
				if Slot[4] == true or Slot.Gifted == true then Row.Gifted += 1 end
			end
		end
	end
	for _, Row in ipairs(Rows) do
		Order += 1
		const Frame = Instance.new("Frame")
		Frame.LayoutOrder = Order
		Frame.Size = UDim2.new(1, -8, 0, 34)
		Frame.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		Frame.BorderSizePixel = 0
		Frame.ZIndex = 62
		Frame.Parent = DetailScroll
		Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)
		AddBeeTile(Frame, Row.Bee, 6, 4, 26)
		const Entry = BeeEntry(Row.Bee)
		const Rarity = if Entry and type(Entry.Rarity) == "string" and Entry.Rarity ~= "" then Entry.Rarity else nil
		const GiftedWord = if Row.Gifted == Row.Count then "Gifted " elseif Row.Gifted > 0 then `{Row.Gifted} gifted ` else ""
		const CountWord = if Row.Count > 1 then ` x{Row.Count}` else ""
		const Name = Instance.new("TextLabel")
		Name.Size = UDim2.new(1, -46, 0, 34)
		Name.Position = UDim2.fromOffset(40, 0)
		Name.BackgroundTransparency = 1
		Name.TextColor3 = Color3.new(1, 1, 1)
		Name.Font = Enum.Font.GothamMedium
		Name.TextSize = 12
		Name.TextXAlignment = Enum.TextXAlignment.Left
		Name.TextTruncate = Enum.TextTruncate.AtEnd
		Name.Text = `{GiftedWord}{Row.Bee} Bee{CountWord}` .. (if Rarity then `  -  {Rarity}` else "")
		Name.ZIndex = 63
		Name.Parent = Frame
	end
	if AllGifted then
		AddLabel("All gifted (from game data).", false, 12)
	elseif GiftedCount > 0 then
		AddLabel(`{GiftedCount} of {SlotTotal} bees must be gifted (from game data).`, false, 12)
	elseif SiteGifted[string.lower(ComboTitle(Combo))] then
		AddLabel("Site says all gifted - game flag unconfirmed", false, 12, Color3.fromRGB(165, 165, 165))
	end
	if Combo.Mutation then
		AddLabel(`Every bee in this combo needs a {tostring(Combo.Mutation)} mutation.`, false, 12)
	else
		AddLabel("Mutation: none in game data.", false, 12, Color3.fromRGB(165, 165, 165))
	end
	-- Shape box: same staggered gold tiles as the card, a bit bigger.
	Order += 1
	const ShapeBox = Instance.new("Frame")
	ShapeBox.LayoutOrder = Order
	ShapeBox.Size = UDim2.new(1, -8, 0, 96)
	ShapeBox.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
	ShapeBox.BorderSizePixel = 0
	ShapeBox.ZIndex = 62
	ShapeBox.Parent = DetailScroll
	Instance.new("UICorner", ShapeBox).CornerRadius = UDim.new(0, 10)
	const Slots = if type(Combo.Slots) == "table" then Combo.Slots else {}
	local MinX, MinY, MaxX, MaxY, FirstSlot = 1, 1, 1, 1, true
	for _, Slot in ipairs(Slots) do
		if type(Slot) == "table" and type(Slot[3]) == "string" and Slot[3] ~= "" then
			const X, Y = tonumber(Slot[1]) or 1, tonumber(Slot[2]) or 1
			if FirstSlot then MinX, MinY, MaxX, MaxY, FirstSlot = X, Y, X, Y, false
			else MinX, MinY = math.min(MinX, X), math.min(MinY, Y) MaxX, MaxY = math.max(MaxX, X), math.max(MaxY, Y) end
		end
	end
	const Cols, RowsN = math.max(1, MaxX - MinX + 1), math.max(1, MaxY - MinY + 1)
	DetailPanel.Visible = true -- real width before centering the shape
	const BoxW = if DetailScroll.AbsoluteSize.X > 40 then DetailScroll.AbsoluteSize.X - 8 else 300
	const Step = math.min(44, (BoxW - 24) / Cols, 78 / RowsN)
	const TileSize = Step * 0.84
	const ShapeW = (Cols - 1) * Step + TileSize + Step / 2
	const ShapeH = (RowsN - 1) * Step + TileSize
	for _, Slot in ipairs(Slots) do
		if type(Slot) == "table" and type(Slot[3]) == "string" and Slot[3] ~= "" then
			const SX, SY = tonumber(Slot[1]) or 1, tonumber(Slot[2]) or 1
			AddBeeTile(ShapeBox, Slot[3], (BoxW - ShapeW) / 2 + (SX - MinX) * Step + (if SY % 2 == 0 then Step / 2 else 0), (96 - ShapeH) / 2 + (SY - MinY) * Step, TileSize)
		end
	end
	AddLabel("Place them in this shape anywhere in your hive. The shape can be moved but not turned or flipped.", false, 12)
	const Reward = if type(Combo.DiscoveryReward) == "table" then Combo.DiscoveryReward else nil
	if Reward then
		AddLabel(`First find reward: {tostring(Reward.Amount or 1)}x {tostring(Reward.Type or "")}`, false, 12)
	else
		AddLabel("First find reward: none listed in game data.", false, 12, Color3.fromRGB(165, 165, 165))
	end
	DetailScroll.CanvasPosition = Vector2.new(0, 0)
end
-- Best = "can I use this now", not a power ranking: fits your hive
-- bees > no mutation/site-gifted > your hive color > curated seed >
-- smaller. Site gifted is only a penalty, always labeled
-- unconfirmed: game combo data has no Gifted field to confirm it.
local function NormBeeName(Name)
	-- Slot names ("Bumble") vs CellType values may differ by a "Bee"
	-- suffix/spacing; normalize both sides the same way.
	const Clean = string.gsub(string.lower(tostring(Name or "")), "%s+", "")
	return if #Clean > 3 then string.gsub(Clean, "bee$", "") else Clean
end
-- Owned bees from hive cells (same game data as Select Position):
-- Honeycombs Owner -> Cells -> CellType. Unreadable = nil (unknown,
-- never guessed); sort then falls back to seed order, and the
-- same-view guard stays off so reopening re-reads the hive.
local function ReadOwnedBees()
	local Owned = nil
	pcall(function()
		const Folder = workspace:FindFirstChild("Honeycombs")
		if not Folder then return end
		for _, H in ipairs(Folder:GetChildren()) do
			const Owner = H:FindFirstChild("Owner")
			if Owner and Owner.Value == LocalPlayer then
				const Cells = H:FindFirstChild("Cells")
				if not Cells then return end
				const Counts, Colors = {}, { Red = 0, Blue = 0, White = 0 }
				local Total = 0
				for _, Cell in ipairs(Cells:GetChildren()) do
					const T = Cell:FindFirstChild("CellType")
					const V = T and T.Value
					if type(V) == "string" and V ~= "" and V ~= "Empty" and V ~= "None" then
						Counts[NormBeeName(V)] = (Counts[NormBeeName(V)] or 0) + 1
						Total += 1
						const Entry = BeeEntry(V)
						const C = NormColor(Entry and (Entry.ColorTag or Entry.ColorType))
						if C then Colors[C] += 1 end
					end
				end
				-- Cells there but no bee readable: unknown, not "owns none".
				if Total == 0 then return end
				local HiveColor, Top, Tie = "Mixed", 0, false
				for C, N in pairs(Colors) do
					if N > Top then HiveColor, Top, Tie = C, N, false elseif N == Top and N > 0 then Tie = true end
				end
				if Tie then HiveColor = "Mixed" end
				const Parts = {}
				for Name, N in pairs(Counts) do table.insert(Parts, Name .. ":" .. N) end
				table.sort(Parts)
				Owned = { Counts = Counts, Total = Total, Color = HiveColor, Sig = table.concat(Parts, ",") }
				return
			end
		end
	end)
	return Owned
end
local function ComboScore(Combo, Owned)
	const Bees = BeeNames(Combo)
	const Need = {}
	for _, Bee in ipairs(Bees) do Need[NormBeeName(Bee)] = (Need[NormBeeName(Bee)] or 0) + 1 end
	local Have = 0
	if Owned then for Name, N in pairs(Need) do Have += math.min(N, Owned.Counts[Name] or 0) end end
	local GameGifted = 0
	if type(Combo.Slots) == "table" then
		for _, Slot in ipairs(Combo.Slots) do
			if type(Slot) == "table" and (Slot[4] == true or Slot.Gifted == true) then GameGifted += 1 end
		end
	end
	const Title = NormComboName(ComboTitle(Combo))
	const SiteGift = SiteGifted[string.lower(ComboTitle(Combo))] == true and GameGifted == 0
	const HasMut = Combo.Mutation ~= nil
	const Hard = HasMut or SiteGift or GameGifted > 0
	const BestCol = BestOf(Combo)
	const ComboCol = if BestCol and BestCol ~= "Best" then BestCol else ComboColor(Combo)
	local ColorRank = 1 -- neutral: mixed combo, mixed hive, or unknown
	if Owned and Owned.Color ~= "Mixed" and ComboCol ~= "Mixed" then ColorRank = if ComboCol == Owned.Color then 2 else 0 end
	const Display = if type(Combo.Display) == "string" then Combo.Display else ""
	const Down = string.match(Display, "(%-%d+%% %a+)") or string.match(Display, "(%-%d+%%)")
	const Seed = SeedRank[Title] or 999
	-- One short why line, plain words: tag + have/missing + hard part.
	const Tag = if Hard then "Hard later" elseif QuestCombos[Title] then "Quest" elseif Owned and #Bees > 0 and Have == #Bees then "Good for hive" elseif not Hard and (Seed <= 12 or #Bees <= 3) then "Easy start" else nil
	const Parts = {}
	if Tag then table.insert(Parts, Tag) end
	if Owned and #Bees > 0 then table.insert(Parts, if Have == #Bees then `You have {Have}/{#Bees}` else `Needs {#Bees - Have} more`) end
	if HasMut then table.insert(Parts, `{tostring(Combo.Mutation)} mutation`) end
	if GameGifted > 0 then table.insert(Parts, "Gifted needed") elseif SiteGift then table.insert(Parts, "Gifted? Not confirmed") end
	if not Hard then table.insert(Parts, "No mutation") end
	if Title == "getting revenge" then table.insert(Parts, "Bad for blue quests") elseif Down then table.insert(Parts, `Downside {Down}`) end
	return { Missing = if Owned then #Bees - Have else 0, Hard = Hard, Downside = Down ~= nil or Title == "getting revenge", ColorRank = ColorRank, Seed = Seed, Why = table.concat(Parts, " - ") }
end
local LastBuildKey = nil
local BuildGen = 0 -- stale progressive-render batches check this
local function BuildCards()
	if Gui.Parent == nil then return end
	const Query = string.gsub(string.gsub(string.lower(Search.Text or ""), "^%s*(.-)%s*$", "%1"), "%s+", " ")
	if not CachedCombos or os.clock() - LastComboCheck >= 5 then
		LastComboCheck = os.clock()
		-- HiveCombos can load late too: retry the require (no yield) and
		-- never cache an empty read, or the panel stays empty until re-run
		-- even though closing/reopening is what the empty label tells you.
		-- A partial first read is just as bad: it froze a short combo list
		-- (and its pill counts) forever. Re-check at most every 5s and
		-- only swap in a LONGER list, so a stable full read never churns
		-- the per-combo caches or the picked combo.
		if not HiveCombos then
			const Module = ReplicatedStorage:FindFirstChild("HiveCombos")
			if Module then pcall(function() HiveCombos = require(Module) end) end
		end
		if HiveCombos then
			const Ok, All = pcall(HiveCombos.GetAll)
			if Ok and type(All) == "table" then
				const Loaded = {}
				for _, Combo in pairs(All) do
					if type(Combo) == "table" then table.insert(Loaded, Combo) end
				end
				if #Loaded > (CachedCombos and #CachedCombos or 0) then
					table.sort(Loaded, function(A, B) return (tonumber(A.Index) or 0) < (tonumber(B.Index) or 0) end)
					CachedCombos = Loaded
					PillCountsKey = nil -- counts must recount for the longer list
				end
			end
		end
	end
	-- Re-running Atlas reloads the combo tables, but the picked combo in
	-- getgenv is the OLD table: help said "Picked: X" yet no card got the
	-- accent outline. Re-point it at the same combo (Index + name) in the
	-- new list, or clear it if that combo is gone.
	const Picked = getgenv().AtlasSelectedCombo
	if type(Picked) == "table" and Picked.Index ~= nil and CachedCombos then
		local StillThere = false
		for _, Combo in ipairs(CachedCombos) do
			if Combo == Picked then StillThere = true break end
		end
		if not StillThere then
			local Replacement = nil
			for _, Combo in ipairs(CachedCombos) do
				if tonumber(Combo.Index) == tonumber(Picked.Index) and ComboTitle(Combo) == ComboTitle(Picked) then
					Replacement = Combo
					break
				end
			end
			getgenv().AtlasSelectedCombo = Replacement
		end
	end
	UpdatePillCounts()
	pcall(function()
		const GoalCounts = { All = 0, Honey = 0, Capacity = 0, Lobs = 0, Pollen = 0, Convert = 0, Attack = 0 }
		for _, Combo in ipairs(CachedCombos or {}) do
			if MatchesFilter(Combo, ActiveFilter, "All") then
				GoalCounts.All += 1
				for GoalName in pairs(GoalOf(Combo)) do GoalCounts[GoalName] += 1 end
			end
		end
		for GoalName, Pill in pairs(GoalButtons) do
			Pill.Text = `{GoalName} {GoalCounts[GoalName] or 0}`
		end
	end)
	-- Same filter + search as last finished build: cards on screen are already
	-- right, so reopen / Enter / Clear-on-empty must not rebuild all 204.
	local ExtraKey = ""
	if CachedCombos then
		for _, Combo in ipairs(CachedCombos) do ExtraKey ..= ComboExtraSig(Combo) .. "\1" end
	end
	RefreshBeeTypes() -- throttled; heals a partial BeeTypes read on reopen
	const OwnedNow = ReadOwnedBees() -- hive change must re-sort Best
	const BuildKey = ActiveFilter .. "\0" .. ActiveGoal .. "\0" .. Query .. "\0" .. ExtraKey .. "\0" .. BeeTypesSig() .. "\0" .. (OwnedNow and OwnedNow.Sig or "?")
	if CachedCombos and LastBuildKey == BuildKey then return end
	-- New filter/search = new list: start at the top, or a deep scroll in
	-- All can leave a short search result looking blank. Guard-skip above
	-- (reopen, same view) keeps the player's scroll spot.
	List.CanvasPosition = Vector2.new(0, 0)
	SelectedCard = nil
	for _, Child in ipairs(List:GetChildren()) do
		if Child:IsA("Frame") then
			Child:Destroy()
		end
	end
	local Count = 0
	const Sorted = CachedCombos or {}
	const Matched = {}
	-- Search words can be in any order: "bomb red" finds Red Bomb combos.
	const QueryWords = {}
	if Query ~= "" then
		for Word in string.gmatch(Query, "%S+") do table.insert(QueryWords, Word) end
	end
	for _, Combo in ipairs(Sorted) do
		if not MatchesFilter(Combo) then
			continue
		end
		const Reward = if type(Combo.DiscoveryReward) == "table" then Combo.DiscoveryReward else nil
		if Query ~= "" then
			const CachedHaystack = HaystackCache[Combo]
			local Haystack = if CachedHaystack and CachedHaystack.Sig == ComboExtraSig(Combo) then CachedHaystack.Text else nil
			if not Haystack then
				Haystack = string.lower(tostring(Combo.PlainName or "") .. " " .. tostring(Combo.Name or "") .. " " .. tostring(Combo.DisplayName or "") .. " " .. tostring(Combo.Display or "") .. " " .. table.concat(BeeNames(Combo), " ") .. " " .. tostring(Reward and Reward.Amount or "") .. "x " .. tostring(Reward and Reward.Type or "") .. " " .. tostring(Combo.Mutation or ""))
				-- Same empty-read rule for name/Display: caching a haystack
				-- built from blanks makes search miss this combo forever.
				if SlotsComplete(Combo) and ComboTitle(Combo) ~= "Combo" and type(Combo.Display) == "string" and Combo.Display ~= "" then HaystackCache[Combo] = { Text = Haystack, Sig = ComboExtraSig(Combo) } end
			end
			local MatchesSearch = true
			for _, Word in ipairs(QueryWords) do
				if not string.find(Haystack, Word, 1, true) then
					MatchesSearch = false
					break
				end
			end
			if not MatchesSearch then
				continue
			end
		end
		table.insert(Matched, { Combo = Combo, Reward = Reward, IsBest = BestOf(Combo) ~= nil, Score = ComboScore(Combo, OwnedNow), BeeCount = if type(Combo.Slots) == "table" then #Combo.Slots else 0, Idx = tonumber(Combo.Index) or 0 })
	end
	-- Filtered view (Best first of all): can-use-now order - fits your
	-- hive, no mutation/site-gifted, no downside, your color, curated
	-- seed, smaller. Counts above come from this same list, so the
	-- pill/title numbers always match the cards on screen.
	if ActiveFilter ~= "All" or ActiveGoal ~= "All" then
		table.sort(Matched, function(A, B)
			if A.IsBest ~= B.IsBest then return A.IsBest end
			if A.Score.Missing ~= B.Score.Missing then return A.Score.Missing < B.Score.Missing end
			if A.Score.Hard ~= B.Score.Hard then return not A.Score.Hard end
			if A.Score.Downside ~= B.Score.Downside then return not A.Score.Downside end
			if A.Score.ColorRank ~= B.Score.ColorRank then return A.Score.ColorRank > B.Score.ColorRank end
			if A.Score.Seed ~= B.Score.Seed then return A.Score.Seed < B.Score.Seed end
			if A.BeeCount ~= B.BeeCount then return A.BeeCount < B.BeeCount end
			return A.Idx < B.Idx
		end)
	end
	-- Progressive render: first 36 cards now (panel opens fast on
	-- mobile), the rest 36 per frame. Every matched card still renders
	-- and title/pill counts use #Matched, so counts never disagree
	-- with the list. A new filter/search bumps BuildGen and stale
	-- batches stop instead of painting over the new list. Detail and
	-- Select Position read getgenv, not card instances, so they work
	-- while later batches are still landing.
	BuildGen += 1
	const Gen = BuildGen
	local RenderFrom = 1
	local function RenderBatch()
		if Gen ~= BuildGen then return end
		const CardImages = {}
		const BatchEnd = math.min(#Matched, RenderFrom + 35)
		for EntryIdx = RenderFrom, BatchEnd do
		const Entry = Matched[EntryIdx]
		const Combo = Entry.Combo
		const Reward = Entry.Reward
		Count = EntryIdx
		const Card = Instance.new("Frame")
		Card.LayoutOrder = Count
		Card.Size = UDim2.fromOffset(118, 212)
		Card.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		Card.Parent = List
		Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 10)
		const CardStroke = Instance.new("UIStroke")
		CardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		CardStroke.Color = Color3.fromRGB(58, 58, 60)
		CardStroke.Thickness = 1
		CardStroke.Parent = Card

		const NameLabel = Instance.new("TextLabel")
		NameLabel.Size = UDim2.new(1, -10, 0, 26)
		NameLabel.Position = UDim2.fromOffset(5, 78)
		NameLabel.BackgroundTransparency = 1
		NameLabel.TextColor3 = Color3.new(1, 1, 1)
		NameLabel.Font = Enum.Font.GothamBold
		NameLabel.TextSize = 12
		NameLabel.TextYAlignment = Enum.TextYAlignment.Top
		NameLabel.LineHeight = 1.1
		NameLabel.TextWrapped = true
		NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		NameLabel.TextXAlignment = Enum.TextXAlignment.Left
		NameLabel.Text = ComboTitle(Combo)
		NameLabel.Parent = Card

		-- Why this spot in Best: tag + have/missing + hard part, plain.
		const WhyLabel = Instance.new("TextLabel")
		WhyLabel.Size = UDim2.new(1, -10, 0, 37)
		WhyLabel.Position = UDim2.fromOffset(5, 105)
		WhyLabel.BackgroundTransparency = 1
		WhyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
		WhyLabel.Font = Enum.Font.GothamMedium
		WhyLabel.TextSize = 11
		WhyLabel.LineHeight = 1.1
		WhyLabel.TextWrapped = true
		WhyLabel.TextTruncate = Enum.TextTruncate.AtEnd
		WhyLabel.TextXAlignment = Enum.TextXAlignment.Left
		WhyLabel.TextYAlignment = Enum.TextYAlignment.Top
		WhyLabel.Text = Entry.Score.Why
		WhyLabel.Parent = Card

		const Bees = BeeNames(Combo)
		const Needs = Instance.new("TextLabel")
		Needs.Size = UDim2.new(1, -10, 0, 66)
		Needs.Position = UDim2.fromOffset(5, 142)
		Needs.BackgroundTransparency = 1
		Needs.TextColor3 = Color3.fromRGB(200, 200, 200)
		Needs.Font = Enum.Font.GothamMedium
		Needs.TextSize = 11
		Needs.LineHeight = 1.18
		Needs.TextWrapped = true
		Needs.TextTruncate = Enum.TextTruncate.AtEnd
		Needs.TextXAlignment = Enum.TextXAlignment.Left
		Needs.TextYAlignment = Enum.TextYAlignment.Top
		const CachedNeeds = NeedsTextCache[Combo]
		local NeedsText = if CachedNeeds and CachedNeeds.Sig == ComboExtraSig(Combo) then CachedNeeds.Text else nil
		if not NeedsText then
			NeedsText = (if type(Combo.Display) == "string" then Combo.Display else "") .. `\nNeeds {#Bees}: {table.concat(Bees, ", ")}`
			if Reward then
				NeedsText ..= `\nFirst find: {tostring(Reward.Amount or 1)}x {tostring(Reward.Type or "")}`
			end
			if Combo.Mutation then
				NeedsText ..= `\nAll need {tostring(Combo.Mutation)} mutation`
			end
			-- Gifted requirement only when the game slot itself flags
			-- it (Slot[4]/Gifted); never copied from a website list.
			local GiftedBees, SlotTotal = {}, 0
			if type(Combo.Slots) == "table" then
				for _, Slot in ipairs(Combo.Slots) do
					if type(Slot) == "table" and type(Slot[3]) == "string" then
						SlotTotal += 1
						if Slot[4] == true or Slot.Gifted == true then table.insert(GiftedBees, Slot[3]) end
					end
				end
			end
			if SlotTotal > 0 and #GiftedBees == SlotTotal then
				NeedsText ..= "\nAll gifted"
			elseif #GiftedBees > 0 then
				NeedsText ..= `\nGifted: {table.concat(GiftedBees, ", ")}`
			end
			-- Empty Display first read must not freeze a blank card line.
			if SlotsComplete(Combo) and type(Combo.Display) == "string" and Combo.Display ~= "" then NeedsTextCache[Combo] = { Text = NeedsText, Sig = ComboExtraSig(Combo) } end
		end
		Needs.Text = NeedsText
		Needs.Parent = Card

		-- bee tiles (initials) in a row, tap-friendly
		const ShapeBox = Instance.new("Frame")
		ShapeBox.Size = UDim2.fromOffset(104, 70)
		ShapeBox.Position = UDim2.fromOffset(7, 5)
		ShapeBox.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
		ShapeBox.BorderSizePixel = 0
		ShapeBox.Parent = Card
		Instance.new("UICorner", ShapeBox).CornerRadius = UDim.new(0, 10)
		const Slots = if type(Combo.Slots) == "table" then Combo.Slots else {}
		-- Shape layout never changes for a combo: compute once, reuse every rebuild.
		local Shape = ShapeCache[Combo]
		if not Shape then
			local MinX, MinY, MaxX, MaxY = 1, 1, 1, 1
			local FirstSlot = true
			for _, Slot in ipairs(Slots) do
				if type(Slot) == "table" and type(Slot[3]) == "string" and Slot[3] ~= "" then
					const X = tonumber(Slot[1]) or 1
					const Y = tonumber(Slot[2]) or 1
					if FirstSlot then
						MinX, MinY, MaxX, MaxY = X, Y, X, Y
						FirstSlot = false
					else
						MinX = math.min(MinX, X)
						MinY = math.min(MinY, Y)
						MaxX = math.max(MaxX, X)
						MaxY = math.max(MaxY, Y)
					end
				end
			end
			const Cols = math.max(1, MaxX - MinX + 1)
			const Rows = math.max(1, MaxY - MinY + 1)
			const Step = math.min(38, 96 / Cols, 60 / Rows)
			const TileSize = Step * 0.84
			-- Hive rows stagger half a slot; shape box mirrors that or
			-- diagonal combos read as a plain square grid, not the hive.
			Shape = { MinX = MinX, MinY = MinY, Step = Step, TileSize = TileSize, ShapeW = (Cols - 1) * Step + TileSize + Step / 2, ShapeH = (Rows - 1) * Step + TileSize }
			if SlotsPlaced(Combo) then ShapeCache[Combo] = Shape end
		end
		local MinX, MinY, Step, TileSize, ShapeW, ShapeH = Shape.MinX, Shape.MinY, Shape.Step, Shape.TileSize, Shape.ShapeW, Shape.ShapeH
		for _, Slot in ipairs(Slots) do
			if type(Slot) ~= "table" or type(Slot[3]) ~= "string" or Slot[3] == "" then
				continue
			end
			const Bee = Slot[3]
			-- BSS Tools hex look, Roblox-safe: gold diamond (rotated
			-- square) behind an upright face tile, face never rotates.
			const Hex = Instance.new("Frame")
			Hex.Size = UDim2.fromOffset(TileSize, TileSize)
			Hex.Position = UDim2.fromOffset((104 - ShapeW) / 2 + ((tonumber(Slot[1]) or 1) - MinX) * Step + (if (tonumber(Slot[2]) or 1) % 2 == 0 then Step / 2 else 0), (70 - ShapeH) / 2 + ((tonumber(Slot[2]) or 1) - MinY) * Step)
			Hex.Rotation = 45
			Hex.BackgroundColor3 = Color3.fromRGB(184, 134, 11)
			Hex.BorderSizePixel = 0
			Hex.Parent = ShapeBox
			Instance.new("UICorner", Hex).CornerRadius = UDim.new(0, 4)
			const Tile = Instance.new("TextLabel")
			Tile.Size = UDim2.fromOffset(TileSize * 0.86, TileSize * 0.86)
			Tile.Position = UDim2.fromOffset((104 - ShapeW) / 2 + ((tonumber(Slot[1]) or 1) - MinX) * Step + (if (tonumber(Slot[2]) or 1) % 2 == 0 then Step / 2 else 0) + TileSize * 0.07, (70 - ShapeH) / 2 + ((tonumber(Slot[2]) or 1) - MinY) * Step + TileSize * 0.07)
			-- Bee look never changes: read BeeTypes once per bee, reuse every rebuild.
			local Look = BeeTileCache[Bee]
			if not Look then
				const Entry = GetBeeImage(Bee)
				const Bg = if Entry and typeof(Entry.BodyColor) == "Color3" then Entry.BodyColor elseif Entry and typeof(Entry.ColorType3) == "Color3" then Entry.ColorType3 else Color3.fromRGB(237, 237, 237)
				Look = { Bg = Bg, Face = if Entry and type(Entry.FaceOutline) == "string" and Entry.FaceOutline ~= "" then Entry.FaceOutline else nil, FaceColor = if Bg.R + Bg.G + Bg.B < 0.9 then Color3.new(1, 1, 1) else Color3.fromRGB(30, 30, 30) }
				-- No-face look is not cached: an empty first read must heal to the
				-- real face on next rebuild, not freeze a blank/grey tile. Face
				-- alone is not enough either: FaceOutline can load before
				-- BodyColor, and caching then froze a white tile with the
				-- wrong face contrast even after the real color loaded.
				if Entry and Look.Face and (typeof(Entry.BodyColor) == "Color3" or typeof(Entry.ColorType3) == "Color3") then BeeTileCache[Bee] = Look end
			end
			Tile.BackgroundColor3 = Look.Bg
			Tile.TextColor3 = Color3.fromRGB(30, 30, 30)
			Tile.Font = Enum.Font.GothamBold
			Tile.TextSize = 14
			Tile.Text = string.sub(Bee, 1, 1)
			const BeeImage = Look.Face
			if BeeImage then
				const Img = Instance.new("ImageLabel")
				Img.Size = UDim2.fromScale(1, 1)
				Img.BackgroundTransparency = 1
				Img.ScaleType = Enum.ScaleType.Fit
				Img.Image = NormalizeImage(BeeImage)
				Img.ImageColor3 = Look.FaceColor
				Img.Parent = Tile
				if not Img.IsLoaded then table.insert(CardImages, Img) end
				Tile.Text = ""
			end
			Tile.Parent = ShapeBox -- upright sibling over the diamond
			Instance.new("UICorner", Tile).CornerRadius = UDim.new(0, 6)
			const Stroke = Instance.new("UIStroke")
			Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			Stroke.Color = Color3.fromRGB(184, 134, 11)
			Stroke.Thickness = 2
			Stroke.Parent = Tile
		end
		const Tap = Instance.new("TextButton")
		Tap.Size = UDim2.fromScale(1, 1)
		Tap.BackgroundTransparency = 1
		Tap.Text = ""
		Tap.AutoButtonColor = false
		Tap.Parent = Card
		if getgenv().AtlasSelectedCombo == Combo then
			SelectedCard = Card
			const Sel = Instance.new("UIStroke")
			Sel.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			Sel.Name = "SelectedStroke"
			Sel.Color = AccentColor
			Sel.Thickness = 2
			Sel.Parent = Card
		end
		local DownPos, UpPos = nil, nil
		Tap.MouseButton1Down:Connect(function(X, Y) DownPos = Vector2.new(X, Y) end)
		Tap.MouseButton1Up:Connect(function(X, Y) UpPos = Vector2.new(X, Y) end)
		Tap.MouseButton1Click:Connect(function()
			-- A scroll drag over a card must not pick it by accident.
			if DownPos and UpPos and (UpPos - DownPos).Magnitude > 14 then
				DownPos, UpPos = nil, nil
				return
			end
			DownPos, UpPos = nil, nil
			getgenv().AtlasSelectedCombo = Combo
			PanelHelp.Text = `Picked: {ComboTitle(Combo)} - tap Select Bees`
			if SelectedCard and SelectedCard ~= Card then
				const Old = SelectedCard:FindFirstChild("SelectedStroke")
				if Old then Old:Destroy() end
			end
			SelectedCard = Card
			if not Card:FindFirstChild("SelectedStroke") then
				const Sel = Instance.new("UIStroke")
				Sel.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Sel.Name = "SelectedStroke"
				Sel.Color = AccentColor
				Sel.Thickness = 2
				Sel.Parent = Card
			end
			ShowComboDetail(Combo)
		end)
		end
		PreloadImages(CardImages)
		RenderFrom = BatchEnd + 1
		if RenderFrom <= #Matched then task.defer(RenderBatch) return end
		Count = #Matched
	EmptyLabel.Text = if not CachedCombos then "Combos did not load. Close and open again." elseif Query ~= "" then "No combos here. Clear search, or Filter > All." elseif ActiveFilter ~= "All" or ActiveGoal ~= "All" then "No combos here. Tap Filter > All to see every combo." else "No combos found. Try another bee or reward."
	EmptyLabel.Visible = Count == 0
	const Selected = getgenv().AtlasSelectedCombo
	-- Title always names the list on screen (pill tap must visibly work even
	-- after a pick); the help line underneath carries the picked combo.
	PanelHelp.Text = if Selected then `Picked: {ComboTitle(Selected)} - tap Select Bees` else "Tap a combo. Best = can use now. Filter = color + goal."
	Title.Text = if ActiveGoal ~= "All" then `{ActiveFilter} {ActiveGoal} combos ({Count})` elseif ActiveFilter ~= "All" then `{ActiveFilter} combos ({Count})` elseif Query ~= "" then `Combos ({Count} found)` else `Hive Combos ({Count})`
	-- No guard-skip until every combo read real: blank Display/name/color
	-- cards must heal on close/open, not freeze behind the same-view guard
	-- (pill counts already heal above; the cards have to match them).
	local AllRead = CachedCombos and BeeTypesReady and OwnedNow ~= nil
	if AllRead then
		for _, Combo in ipairs(CachedCombos) do
			if ComboTitle(Combo) == "Combo" or type(Combo.Display) ~= "string" or Combo.Display == "" or not SlotsPlaced(Combo) or not ComboColorCache[Combo] then AllRead = false break end
		end
	end
	LastBuildKey = if AllRead then BuildKey else nil
	end
	-- Title/empty/help name the full matched list from the first frame,
	-- before later batches land; RenderBatch re-sets the same text.
	const Total = #Matched
	EmptyLabel.Visible = Total == 0
	const PickedNow = getgenv().AtlasSelectedCombo
	PanelHelp.Text = if PickedNow then `Picked: {ComboTitle(PickedNow)} - tap Select Bees` else "Tap a combo. Best = can use now. Filter = color + goal."
	Title.Text = if ActiveGoal ~= "All" then `{ActiveFilter} {ActiveGoal} combos ({Total})` elseif ActiveFilter ~= "All" then `{ActiveFilter} combos ({Total})` elseif Query ~= "" then `Combos ({Total} found)` else `Hive Combos ({Total})`
	RenderBatch()
end

BuildCardsRef = BuildCards
local Open = false
local ToggleHiveLocal = nil
local LastPanelToggle = 0
local function TogglePanel()
	if Gui.Parent == nil then return end
	-- One tap can fire twice (Atlas button handler + text watcher):
	-- without this the panel opens and closes in the same tap.
	const Now = os.clock()
	if Now - LastPanelToggle < 0.4 then return end
	LastPanelToggle = Now
	Open = not Open
	if Open then RefreshAccent()
		const Ok, Err = pcall(BuildCards)
		if not Ok then warn("[Atlas Combos]", Err) end
		Panel.Visible = true
		Scale.Scale = 0.92
		Panel.BackgroundTransparency = 1
		TweenService:Create(Scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(Panel, TweenInfo.new(0.18), { BackgroundTransparency = 0.05 }):Play()
	else
		DetailPanel.Visible = false
		const Tween = TweenService:Create(Scale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.92 })
		Tween:Play()
		Tween.Completed:Once(function()
			if not Open then
				Panel.Visible = false
			end
		end)
	end
end
for FilterName, Pill in pairs(PillButtons) do
	Pill.MouseButton1Click:Connect(function()
		-- Tapping All must always reset, even if All is already on: the empty
		-- state tells players to tap All, so it has to clear a stuck search.
		if FilterName == "All" then Search.Text = "" end
		ActiveFilter = FilterName
		ActiveGoal = "All"
		RefreshPills()
		RefreshGoalPills()
		FilterPanel.Visible = false
		List.CanvasPosition = Vector2.new(0, 0)
		const Ok, Err = pcall(BuildCards)
		if not Ok then warn("[Atlas Combos]", Err) end
	end)
end
for GoalName, Pill in pairs(GoalButtons) do
	Pill.MouseButton1Click:Connect(function()
		ActiveGoal = GoalName
		RefreshPills()
		RefreshGoalPills()
		FilterPanel.Visible = false
		List.CanvasPosition = Vector2.new(0, 0)
		const Ok, Err = pcall(BuildCards)
		if not Ok then warn("[Atlas Combos]", Err) end
	end)
end
OpenButton.MouseButton1Click:Connect(function()
	if OpenButtonMoved then OpenButtonMoved = false return end
	TogglePanel()
end)
Close.MouseButton1Click:Connect(function()
	if Open then TogglePanel() end
end)
getgenv().AtlasCombosToggle = TogglePanel

-- Hook the Atlas UI buttons (Select Bees / View All Combos) by their text,
-- and keep the Royal Jellies label reading real inventory from the game.
task.spawn(function()
	local ClientStatCache = nil
	pcall(function()
		const M = ReplicatedStorage:FindFirstChild("ClientStatCache") if M then ClientStatCache = require(M) end
	end)
	local RjLabel = nil
	local HookedCount = 0
	local HookedButtons = {}
	local ScanTries = 0
	local SteadyWaits = 0
	local function UpdateRjLabel()
		if not RjLabel then return end
		if not ClientStatCache then
			-- Module itself can load late (5s wait timed out): retry the
			-- require with no yield, or the label stays "Royal Jellies: ?"
			-- forever even though the player owns jellies.
			local Module = ReplicatedStorage:FindFirstChild("ClientStatCache")
			if Module then pcall(function() ClientStatCache = require(Module) end) end
		end
		local Count = "?"
		pcall(function()
			const Stats = debug.getupvalue(ClientStatCache.Get, 1)
			if type(Stats) == "table" and type(Stats.Eggs) == "table" and type(Stats.Eggs.RoyalJelly) == "number" then
				Count = tostring(Stats.Eggs.RoyalJelly)
			end
		end)
		local Text = "Royal Jellies: " .. Count
		if RjLabel.Text ~= Text then RjLabel.Text = Text end
	end
	while Session == getgenv().AtlasCombosSession do
		if (RjLabel and HookedCount >= 2) or ScanTries >= 12 then
			-- Atlas UI can be rebuilt (re-run/respawn): the hooked buttons
			-- and RJ label are new instances then. Old code broke here, so
			-- Select Bees / View All Combos taps and the jelly count stayed
			-- dead until Atlas Combos was re-run. Rescan instead, but only
			-- when something that was found has actually died -- a panel
			-- running without Atlas UI must not scan forever.
			local Died = false
			if RjLabel and RjLabel.Parent == nil then RjLabel = nil Died = true end
			for i = #HookedButtons, 1, -1 do
				if HookedButtons[i].Parent == nil then
					table.remove(HookedButtons, i)
					HookedCount -= 1
					Died = true
				end
			end
			if Died then
				ScanTries = 0
				SteadyWaits = 0
			elseif not RjLabel and HookedCount == 0 then
				break
			elseif HookedCount < 2 or not RjLabel then
				-- Something was found but not everything: the missing
				-- button/label may be built later (tab opened late).
				-- Old code went steady here and never rescanned, so
				-- that tap / jelly count stayed dead. Rescan ~every 30s.
				SteadyWaits += 1
				if SteadyWaits >= 6 then
					SteadyWaits = 0
					ScanTries = 11 -- one rescan, then back to waiting
				else
					UpdateRjLabel()
					task.wait(5)
					continue
				end
			else
				UpdateRjLabel()
				task.wait(5)
				continue
			end
		end
		ScanTries += 1
		const Roots = { GuiParent }
		const PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
		if PlayerGui and PlayerGui ~= GuiParent then table.insert(Roots, PlayerGui) end
		for _, Root in ipairs(Roots) do
			for _, Obj in ipairs(Root:GetDescendants()) do
				-- TextButton only: ImageButton has no Text, reading it errors and
				-- kills this watcher (jelly count + re-hook) on the first scan.
				if Obj:IsA("TextButton") and (Obj.Text == "Select Bees To Switch" or Obj.Text == "View All Combos") and Obj:GetAttribute("AtlasHookedSession") ~= Session then
					Obj:SetAttribute("AtlasHookedSession", Session)
					HookedCount += 1
					table.insert(HookedButtons, Obj)
					const IsSelect = Obj.Text == "Select Bees To Switch"
					if not IsSelect then AccentButton = Obj RefreshAccent() end
					Obj.Activated:Connect(function()
						if Session ~= getgenv().AtlasCombosSession then return end
						if IsSelect then
							if ToggleHiveLocal then ToggleHiveLocal() end
						elseif not Open then
							TogglePanel()
						end
					end)
				elseif Obj:IsA("TextLabel") and string.sub(Obj.Text, 1, 14) == "Royal Jellies:" then
					RjLabel = Obj
				end
			end
		end
		UpdateRjLabel()
		task.wait(5)
	end
end)

ClearSearch.MouseButton1Click:Connect(function()
	Search.Text = ""
	Search:ReleaseFocus()
	if Open then pcall(BuildCards) end
end)
Search.FocusLost:Connect(function(EnterPressed)
	if EnterPressed and Open then pcall(BuildCards) end
end)
local SearchToken = 0
Search:GetPropertyChangedSignal("Text"):Connect(function()
	const HasText = (Search.Text or "") ~= ""
	ClearSearch.Visible = HasText
	Search.Size = if HasText then UDim2.new(1, -144, 0, 34) else UDim2.new(1, -90, 0, 34)
	SearchToken += 1
	const Token = SearchToken
	task.delay(0.25, function()
		if Open and Token == SearchToken then pcall(BuildCards) end
	end)
end)

-- Full build: no auto-open. Tap View All Combos in the Combos tab.



-- Select Position hive grid: plain words, big tap targets, real bee faces when readable
local HiveOpen = false
const HivePanel = Instance.new("Frame")
HivePanel.Name = "AtlasHiveSelect"
HivePanel.AnchorPoint = Vector2.new(0.5, 0.5)
HivePanel.Size = UDim2.new(0.92, 0, 0.88, 0)
HivePanel.Position = UDim2.fromScale(0.5, 0.5)
HivePanel.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
HivePanel.BorderSizePixel = 0
HivePanel.Visible = false
HivePanel.ZIndex = 1000
HivePanel.Parent = Gui
Instance.new("UICorner", HivePanel).CornerRadius = UDim.new(0, 12)
const HiveLimit = Instance.new("UISizeConstraint")
HiveLimit.MaxSize = Vector2.new(340, 420)
HiveLimit.MinSize = Vector2.new(316, 300)
HiveLimit.Parent = HivePanel
const HiveHeader = Instance.new("Frame")
HiveHeader.Size = UDim2.new(1, 0, 0, 34)
HiveHeader.BackgroundColor3 = AccentColor
HiveHeader.BorderSizePixel = 0
HiveHeader.Parent = HivePanel
Instance.new("UICorner", HiveHeader).CornerRadius = UDim.new(0, 12)
table.insert(AccentObjects, HiveHeader)
const HiveTitle = Instance.new("TextLabel")
HiveTitle.Size = UDim2.new(1, -50, 0, 24)
HiveTitle.Position = UDim2.fromOffset(10, 5)
HiveTitle.BackgroundTransparency = 1
HiveTitle.TextColor3 = Color3.new(1, 1, 1)
HiveTitle.Font = Enum.Font.GothamBold
HiveTitle.TextSize = 14
HiveTitle.TextXAlignment = Enum.TextXAlignment.Left
HiveTitle.Text = "Select Position"
HiveTitle.Parent = HivePanel
const HiveHelp = Instance.new("TextLabel")
HiveHelp.Size = UDim2.new(1, -16, 0, 32)
HiveHelp.Position = UDim2.fromOffset(8, 38)
HiveHelp.BackgroundTransparency = 1
HiveHelp.TextColor3 = Color3.fromRGB(200, 200, 200)
HiveHelp.Font = Enum.Font.GothamMedium
HiveHelp.TextSize = 11
HiveHelp.TextWrapped = true
HiveHelp.TextXAlignment = Enum.TextXAlignment.Left
HiveHelp.TextYAlignment = Enum.TextYAlignment.Top
HiveHelp.Text = "Tap bees to switch. Tap again to keep them. Outline = will switch."
HiveHelp.Parent = HivePanel
const HiveCount = Instance.new("TextLabel")
HiveCount.Size = UDim2.new(1, -16, 0, 28)
HiveCount.Position = UDim2.fromOffset(8, 72)
HiveCount.BackgroundTransparency = 1
HiveCount.TextColor3 = Color3.fromRGB(165, 165, 165)
HiveCount.Font = Enum.Font.GothamMedium
HiveCount.TextSize = 11
HiveCount.TextWrapped = true
HiveCount.TextYAlignment = Enum.TextYAlignment.Top
HiveCount.TextXAlignment = Enum.TextXAlignment.Left
HiveCount.Text = "0 bees selected"
HiveCount.Parent = HivePanel
const HiveClose = Instance.new("TextButton")
HiveClose.Size = UDim2.fromOffset(34, 34)
HiveClose.Position = UDim2.new(1, -42, 0, 4)
HiveClose.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
HiveClose.TextColor3 = Color3.new(1, 1, 1)
HiveClose.Font = Enum.Font.GothamBold
HiveClose.TextSize = 14
HiveClose.Text = "X"
HiveClose.Parent = HivePanel
Instance.new("UICorner", HiveClose).CornerRadius = UDim.new(0, 8)
MakeDraggable(HivePanel, "HiveSelect", 34, 44) -- header drag, X stays tappable
const HiveScroll = Instance.new("ScrollingFrame")
HiveScroll.Size = UDim2.new(1, -16, 1, -192)
HiveScroll.Position = UDim2.fromOffset(8, 102)
HiveScroll.BackgroundTransparency = 1
HiveScroll.BorderSizePixel = 0
HiveScroll.ScrollBarThickness = 6
HiveScroll.CanvasSize = UDim2.fromOffset(0, 10 * 42)
HiveScroll.Parent = HivePanel
const HiveDone = Instance.new("TextButton")
HiveDone.Size = UDim2.new(1, -16, 0, 38)
HiveDone.Position = UDim2.new(0, 8, 1, -46)
HiveDone.BackgroundColor3 = AccentColor
table.insert(AccentObjects, HiveDone)
HiveDone.TextColor3 = Color3.new(1, 1, 1)
HiveDone.Font = Enum.Font.GothamBold
HiveDone.TextSize = 14
HiveDone.Text = "Done"
HiveDone.Parent = HivePanel
Instance.new("UICorner", HiveDone).CornerRadius = UDim.new(0, 8)
const HiveBack = Instance.new("TextButton")
HiveBack.Size = UDim2.new(1, -16, 0, 32)
HiveBack.Position = UDim2.new(0, 8, 1, -84)
HiveBack.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
HiveBack.TextColor3 = Color3.new(1, 1, 1)
HiveBack.Font = Enum.Font.GothamBold
HiveBack.TextSize = 12
HiveBack.Text = "Pick a combo first - back to combos"
HiveBack.Visible = false
HiveBack.Parent = HivePanel
Instance.new("UICorner", HiveBack).CornerRadius = UDim.new(0, 8)
getgenv().AtlasSelectedSlots = getgenv().AtlasSelectedSlots or {}
const SlotButtons = {}
const SlotBeeNames = {} -- bee name per slot, read on open; taps reuse it
const SlotLocked = {}
local ValidAnchors = {} -- "x,y" -> placement, only spots combo can go
local PlaceCells = {} -- anchor "x,y" -> { {Key=, Need=}, ... } hive cells
local ChosenShape = {} -- "x,y" -> true, outline of chosen placement
local ChosenBeeByKey = {} -- "x,y" -> bee face needed there
-- Placement coords are game data, but their scale vs hive cells
-- (C1,1..C5,10) is not dump-proven: Battle Momentum Steps are doubled
-- ({0,0},{0,2},{0,4}) while Slots step by 1. Try identity first, then
-- doubled-axis readings, and keep the first reading where every slot
-- lands on a real hive cell AND every needed bee maps by shape offset.
-- List order is never trusted (shuffled slots would show wrong bees).
local function PlacementCells(Place, Picked)
	local Raw = {}
	for _, S in ipairs(if type(Place.Slots) == "table" then Place.Slots else {}) do
		if type(S) == "table" and tonumber(S[1]) and tonumber(S[2]) then
			table.insert(Raw, { X = tonumber(S[1]), Y = tonumber(S[2]) })
		end
	end
	if #Raw == 0 then return nil, nil end
	local ComboSlots = {}
	if type(Picked.Slots) == "table" then
		for _, S in ipairs(Picked.Slots) do
			if type(S) == "table" and tonumber(S[1]) and tonumber(S[2]) and type(S[3]) == "string" then
				table.insert(ComboSlots, { X = tonumber(S[1]), Y = tonumber(S[2]), Bee = S[3] })
			end
		end
	end
	local MinCX, MinCY = math.huge, math.huge
	for _, S in ipairs(ComboSlots) do MinCX = math.min(MinCX, S.X) MinCY = math.min(MinCY, S.Y) end
	local MinPX, MinPY = math.huge, math.huge
	for _, S in ipairs(Raw) do MinPX = math.min(MinPX, S.X) MinPY = math.min(MinPY, S.Y) end
	-- Needed bee by offset at each candidate scale.
	local function BeeMap(ScaleX, ScaleY)
		local Map = {}
		for _, S in ipairs(ComboSlots) do
			Map[`{(S.X - MinCX) * ScaleX},{(S.Y - MinCY) * ScaleY}`] = S.Bee
		end
		return Map
	end
	local Scales = { { 1, 1 }, { 1, 2 }, { 2, 1 }, { 1, 0.5 }, { 0.5, 1 } }
	-- Cell readings: identity, then halved doubled axis.
	local Readings = {
		function(X, Y) return X, Y end,
		function(X, Y) return X, math.ceil(Y / 2) end,
		function(X, Y) return math.ceil(X / 2), Y end,
	}
	-- Pass 1: exact offset match (scale 1,1) only. Doubled coords
	-- (slots at y 1,3,5) also fit identity with a scale-2 bee map,
	-- but that leaves gap rows in the hive grid; the halved reading
	-- (y 1,2,3) is the real shape, so it must win first.
	for Pass = 1, 2 do
	for _, Read in ipairs(Readings) do
		local Cells, Seen, InGrid = {}, {}, true
		local MinCellX, MinCellY = math.huge, math.huge
		for _, S in ipairs(Raw) do
			local CX, CY = Read(S.X, S.Y)
			local Key = `{CX},{CY}`
			if CX < 1 or CX > 5 or CY < 1 or CY > 10 or Seen[Key] then InGrid = false break end
			Seen[Key] = true
			MinCellX = math.min(MinCellX, CX) MinCellY = math.min(MinCellY, CY)
			table.insert(Cells, { Key = Key, CX = CX, CY = CY })
		end
		-- Offsets from the READ cells, not raw coords: doubled slots
		-- (y 1,3,5) read halved to 1,2,3 and must offset-match the
		-- combo shape (dy 0,1,2), not the raw dy 0,2,4.
		for _, Cell in ipairs(Cells) do
			Cell.DX = Cell.CX - MinCellX
			Cell.DY = Cell.CY - MinCellY
		end
		if InGrid then
			for _, Scale in ipairs(Scales) do
				if Pass == 1 and not (Scale[1] == 1 and Scale[2] == 1) then continue end
				local Map = BeeMap(Scale[1], Scale[2])
				local Covered = 0
				for _, Cell in ipairs(Cells) do
					Cell.Need = Map[`{Cell.DX},{Cell.DY}`]
					if Cell.Need then Covered += 1 end
				end
				if #ComboSlots == 0 or (Covered == #Cells and #Cells == #ComboSlots) then
					local AX, AY = Read(tonumber(Place.X) or Raw[1].X, tonumber(Place.Y) or Raw[1].Y)
					local AnchorKey = `{AX},{AY}`
					if AX < 1 or AX > 5 or AY < 1 or AY > 10 then AnchorKey = Cells[1].Key end
					return Cells, AnchorKey
				end
			end
		end
	end
	end
	return nil, nil
end
local function PickedPlacements()
	const Picked = getgenv().AtlasSelectedCombo
	if type(Picked) ~= "table" or type(Picked.Placements) ~= "table" then return nil end
	return Picked
end
local function UpdateHiveCount()
	local SelectedCount = 0
	for _ in pairs(getgenv().AtlasSelectedSlots) do SelectedCount += 1 end
	HiveCount.Text = `{SelectedCount} bee{if SelectedCount == 1 then "" else "s"} selected`
end
-- Bee name from game data: Workspace.Honeycombs.Hive#.Cells.Cx,y,
-- CellType StringValue / Bee ObjectValue (confirmed kids in dump).
local CachedCells = nil
local CachedHive = nil
local function RealHive()
	-- Direct game-data lookup, no yields: Runes.GetHive() could yield
	-- waiting on hive state and froze RefreshHive at "Loading your
	-- hive..." with blank slots and no error. Owner ObjectValue is
	-- confirmed on Workspace.Honeycombs.Hive#.
	if CachedHive and CachedHive.Parent then return CachedHive end
	local Hive = nil
	pcall(function()
		const Folder = workspace:FindFirstChild("Honeycombs")
		if not Folder then return end
		for _, H in ipairs(Folder:GetChildren()) do
			const Owner = H:FindFirstChild("Owner")
			if Owner and Owner.Value == LocalPlayer then Hive = H break end
		end
	end)
	CachedHive = Hive
	return Hive
end
-- Game code data, not macro guessing: Honeycombs Owner -> Cells.Cx,y ->
-- CellType StringValue ("Empty" or bee), CellLocked BoolValue, Bee value.
local function CellBeeName(Col, Row)
	local BeeName = nil
	local Locked = false
	pcall(function()
		const Cells = CachedCells
		const Cell = Cells and Cells:FindFirstChild(`C{Col},{Row}`)
		if not Cell then return end
		const LockVal = Cell:FindFirstChild("CellLocked")
		Locked = LockVal ~= nil and LockVal.Value == true
		const function TryName(Value, Trust)
			if type(Value) ~= "string" or Value == "" or Value == "Empty" or Value == "None" then return false end
			if GetBeeImage(Value) then BeeName = Value return true end
			-- CellType is game data: a real value there is the bee even
			-- if BeeTypes has not loaded yet. Requiring BeeTypes first
			-- blanked every face on a slow load.
			if Trust then BeeName = Value return true end
			return false
		end
		const TypeVal = Cell:FindFirstChild("CellType")
		if TypeVal and TryName(TypeVal.Value, true) then return end
		for _, Attr in ipairs({ "BeeType", "Bee", "Type", "BeeName" }) do
			if TryName(Cell:GetAttribute(Attr)) then return end
		end
		const BeeVal = Cell:FindFirstChild("Bee")
		const BeeObj = BeeVal and BeeVal.Value
		if BeeObj then
			if TryName(BeeObj.Name) then return end
			for _, Attr in ipairs({ "BeeType", "Bee", "Type", "BeeName" }) do
				if TryName(BeeObj:GetAttribute(Attr)) then return end
			end
			for _, Child in ipairs(BeeObj:GetChildren()) do
				if Child:IsA("StringValue") and TryName(Child.Value) then return end
			end
		end
		for _, Child in ipairs(Cell:GetChildren()) do
			if Child:IsA("StringValue") and Child.Name ~= "CellType" and Child.Name ~= "BeequipType" and TryName(Child.Value) then return end
		end
	end)
	return BeeName, Locked
end
-- One slot's look. A tap refreshes only the tapped slot: re-reading all
-- 50 hive cells on every tap made picking bees feel laggy on mobile.
-- Returns true when a real bee face loaded for this slot.
local function RefreshSlot(Key, SlotButton, Reread)
	-- Taps reuse the name read on open: scanning the hive cell (attributes
	-- + children) on every tap is wasted work, the bee cannot change
	-- while this panel is open. Open (Reread) always reads fresh.
	local BeeName = SlotBeeNames[Key]
	if Reread or BeeName == nil then
		const Col, Row = string.match(Key, "(%d+),(%d+)")
		local Locked = false
		BeeName, Locked = CellBeeName(tonumber(Col), tonumber(Row))
		SlotBeeNames[Key] = BeeName or false
		SlotLocked[Key] = Locked
	end
	if BeeName == false then BeeName = nil end
	const Img = SlotButton:FindFirstChild("Face")
	if not Img then return false end
	SlotButton.TextColor3 = if getgenv().AtlasSelectedSlots[Key] then Color3.fromRGB(21, 22, 23) else Color3.fromRGB(200, 200, 200)
	const Outline = SlotButton:FindFirstChild("Outline")
	if Outline then
		if ChosenShape[Key] then
			Outline.Color = AccentColor Outline.Thickness = 3 Outline.Enabled = true
		elseif ValidAnchors[Key] then
			Outline.Color = AccentColor Outline.Thickness = 2 Outline.Enabled = true
		else
			Outline.Enabled = false
		end
	end
	const Dimmed = PickedPlacements() ~= nil and not ValidAnchors[Key] and not ChosenShape[Key]
	SlotButton.BackgroundTransparency = if Dimmed then 0.55 else 0
	const ShowBee = ChosenBeeByKey[Key] or BeeName
	const NameTag = SlotButton:FindFirstChild("BeeName")
	if NameTag then NameTag.Text = ShowBee or "" end
	const Entry = ShowBee and GetBeeImage(ShowBee)
	if Entry and type(Entry.FaceOutline) == "string" and Entry.FaceOutline ~= "" then
		SlotButton.Text = ""
		SlotButton.BackgroundColor3 = if getgenv().AtlasSelectedSlots[Key] then AccentColor elseif typeof(Entry.BodyColor) == "Color3" then Entry.BodyColor else Color3.fromRGB(237, 237, 237)
		const WantFace = NormalizeImage(Entry.FaceOutline)
		if Img.Image ~= WantFace then Img.Image = WantFace end
		if not Img.IsLoaded then PreloadImages({ Img }) end
		Img.ImageColor3 = if SlotButton.BackgroundColor3.R + SlotButton.BackgroundColor3.G + SlotButton.BackgroundColor3.B < 0.9 then Color3.new(1, 1, 1) else Color3.fromRGB(30, 30, 30)
		Img.Visible = true
		return true
	else
		Img.Visible = false
		-- No face asset yet: initial + name tag still say which bee.
		-- "?" / numbers looked like bee names and confused players.
		SlotButton.Text = if SlotLocked[Key] then "Locked" elseif ShowBee then string.sub(ShowBee, 1, 1) else ""
		SlotButton.BackgroundColor3 = if getgenv().AtlasSelectedSlots[Key] then AccentColor else Color3.fromRGB(33, 33, 33)
		return false
	end
end
local function RefreshHive()
	if Gui.Parent == nil then return end
	HiveHelp.Text = "Loading your hive..."
	const HiveNow = RealHive()
	CachedCells = HiveNow and HiveNow:FindFirstChild("Cells")
	HiveHelp.Text = `Hive {HiveNow and HiveNow.Name or "nil"} cells {CachedCells and #CachedCells:GetChildren() or 0}...`
	RefreshAccent()
	ValidAnchors = {}
	PlaceCells = {}
	ChosenShape = {}
	ChosenBeeByKey = {}
	const Picked = PickedPlacements()
	local PickedNoPlaces = false
	if Picked then
		for _, Place in pairs(Picked.Placements) do
			if type(Place) == "table" then
				const Cells, AnchorKey = PlacementCells(Place, Picked)
				if Cells and AnchorKey and not ValidAnchors[AnchorKey] then
					ValidAnchors[AnchorKey] = Place
					PlaceCells[AnchorKey] = Cells
				end
			end
		end
		if next(ValidAnchors) == nil then PickedNoPlaces = true end
		const Chosen = getgenv().AtlasComboPlacement
		local ChosenKey = nil
		if type(Chosen) == "table" and Chosen.Index == Picked.Index then
			if ValidAnchors[`{Chosen.X},{Chosen.Y}`] then
				ChosenKey = `{Chosen.X},{Chosen.Y}`
			else
				-- Older build stored raw placement coords: re-read them.
				for AnchorKey, Place in pairs(ValidAnchors) do
					if tonumber(Place.X) == tonumber(Chosen.X) and tonumber(Place.Y) == tonumber(Chosen.Y) then ChosenKey = AnchorKey break end
				end
			end
		end
		if ChosenKey and PlaceCells[ChosenKey] then
			for _, Cell in ipairs(PlaceCells[ChosenKey]) do
				ChosenShape[Cell.Key] = true
				if Cell.Need then ChosenBeeByKey[Cell.Key] = Cell.Need end
			end
		end
	end
	local FacesLoaded = 0
	for Key, SlotButton in pairs(SlotButtons) do
		if RefreshSlot(Key, SlotButton, true) then FacesLoaded += 1 end
	end
	-- Plain words if faces could not be read: never pretend numbers are bees.
	HiveBack.Visible = not Picked
	HiveHelp.Text = if PickedNoPlaces then `Places for {ComboTitle(Picked)} did not load. Close, reopen View All Combos, pick it again.` elseif Picked then `Tap an outlined spot to place {ComboTitle(Picked)}. Needs: {table.concat(BeeNames(Picked), ", ")}.` elseif FacesLoaded > 0 then "Pick a combo first, then tap an outlined spot here. Or tap bees to switch." else "Your hive bees did not load yet. Close and open again."
	UpdateHiveCount()
	-- Self-check in the one file: no separate probe files needed.
	pcall(function()
		const Hive = HiveNow
		const Cells = CachedCells
		local Occupied, Sample = 0, "none"
		if Cells then
			for _, Cell in ipairs(Cells:GetChildren()) do
				const T = Cell:FindFirstChild("CellType")
				if T and T.Value ~= "Empty" and T.Value ~= "None" and T.Value ~= "" then
					Occupied += 1
					if Sample == "none" then Sample = Cell.Name .. "=" .. tostring(T.Value) end
				end
			end
		end
		local PlaceCount, AnchorCount, NeedCount = 0, 0, 0
		local PlaceSample = "none"
		if Picked then
			for _, Place in pairs(Picked.Placements) do
				PlaceCount += 1
				if PlaceSample == "none" and type(Place) == "table" and type(Place.Slots) == "table" then
					local Parts = {}
					for _, S in ipairs(Place.Slots) do
						if type(S) == "table" then table.insert(Parts, `{S[1]},{S[2]}`) end
					end
					PlaceSample = `anchor {Place.X},{Place.Y} slots {table.concat(Parts, " ")}`
				end
			end
		end
		for _ in pairs(ValidAnchors) do AnchorCount += 1 end
		for _ in pairs(ChosenBeeByKey) do NeedCount += 1 end
		HiveCount.Text ..= if Picked then ` | {Hive and Hive.Name or "nil"} bees{Occupied} faces{FacesLoaded} spots{AnchorCount}` else ` | {Hive and Hive.Name or "nil"} bees{Occupied} faces{FacesLoaded}`
	end)
	if getgenv().AtlasRjCheck and not getgenv().AtlasRjBusy then getgenv().AtlasRjCheck(false) end
end
for Row = 1, 10 do
	for Col = 1, 5 do
		const Key = `{Col},{Row}`
		const SlotButton = Instance.new("TextButton")
		SlotButton.Name = "Slot" .. Key
		SlotButton.Size = UDim2.fromOffset(44, 40)
		SlotButton.Position = UDim2.new((Col - 0.5) / 5, -22 + (if Row % 2 == 0 then 7 else -7), 0, (Row - 1) * 42)
		SlotButton.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		SlotButton.TextColor3 = Color3.fromRGB(200, 200, 200)
		SlotButton.Font = Enum.Font.GothamMedium
		SlotButton.TextSize = 12
		SlotButton.Text = ""
		SlotButton.AutoButtonColor = false
		SlotButton.Parent = HiveScroll
		Instance.new("UICorner", SlotButton).CornerRadius = UDim.new(0, 6)
		const SlotOutline = Instance.new("UIStroke")
		SlotOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		SlotOutline.Name = "Outline"
		SlotOutline.Thickness = 2
		SlotOutline.Enabled = false
		SlotOutline.Parent = SlotButton
		const Img = Instance.new("ImageLabel")
		Img.Name = "Face"
		Img.Size = UDim2.fromScale(1, 1)
		Img.BackgroundTransparency = 1
		Img.ScaleType = Enum.ScaleType.Fit
		Img.Visible = false
		Img.Parent = SlotButton
		const NameTag = Instance.new("TextLabel")
		NameTag.Name = "BeeName"
		NameTag.Size = UDim2.new(1, -4, 0, 14)
		NameTag.Position = UDim2.new(0, 2, 1, -15)
		NameTag.BackgroundTransparency = 1
		NameTag.TextColor3 = Color3.new(1, 1, 1)
		NameTag.Font = Enum.Font.GothamBold
		NameTag.TextSize = 11
		NameTag.TextScaled = true
		const NameLim = Instance.new("UITextSizeConstraint")
		NameLim.MaxTextSize = 11
		NameLim.MinTextSize = 8
		NameLim.Parent = NameTag
		NameTag.Text = ""
		const NameStroke = Instance.new("UIStroke")
		NameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		NameStroke.Color = Color3.fromRGB(21, 22, 23)
		NameStroke.Thickness = 2
		NameStroke.Parent = NameTag
		NameTag.Parent = SlotButton
		SlotButtons[Key] = SlotButton
		local DownPos, UpPos = nil, nil
		SlotButton.MouseButton1Down:Connect(function(X, Y) DownPos = Vector2.new(X, Y) end)
		SlotButton.MouseButton1Up:Connect(function(X, Y) UpPos = Vector2.new(X, Y) end)
		SlotButton.MouseButton1Click:Connect(function()
			if DownPos and UpPos and (UpPos - DownPos).Magnitude > 14 then
				DownPos, UpPos = nil, nil
				return
			end
			DownPos, UpPos = nil, nil
			const Picked = PickedPlacements()
			if Picked then
				const Place = ValidAnchors[Key]
				if not Place then return end
				const Chosen = getgenv().AtlasComboPlacement
				getgenv().AtlasSelectedSlots = {}
				if type(Chosen) == "table" and Chosen.Index == Picked.Index and `{Chosen.X},{Chosen.Y}` == Key then
					getgenv().AtlasComboPlacement = nil
				else
					const AnchorCol, AnchorRow = string.match(Key, "(%d+),(%d+)")
					getgenv().AtlasComboPlacement = { Index = Picked.Index, X = tonumber(AnchorCol), Y = tonumber(AnchorRow) }
					for _, Cell in ipairs(PlaceCells[Key] or {}) do
						getgenv().AtlasSelectedSlots[Cell.Key] = true
					end
				end
				RefreshHive()
				return
			end
			if getgenv().AtlasSelectedSlots[Key] then
				getgenv().AtlasSelectedSlots[Key] = nil
			else
				getgenv().AtlasSelectedSlots[Key] = true
			end
			RefreshSlot(Key, SlotButton)
			UpdateHiveCount()
			if getgenv().AtlasRjCheck then getgenv().AtlasRjCheck(false) end
		end)
	end
end
local LastHiveToggle = 0
local ComboWasOpen = false
local function ToggleHive()
	if Gui.Parent == nil then return end
	const Now = os.clock()
	if Now - LastHiveToggle < 0.4 then return end
	LastHiveToggle = Now
	HiveOpen = not HiveOpen
	HivePanel.Visible = HiveOpen
	-- Combo panel must not show/count behind Select Position.
	if HiveOpen then
		ComboWasOpen = Panel.Visible
		Panel.Visible = false
	elseif ComboWasOpen then
		Panel.Visible = true
		ComboWasOpen = false
	end
	-- Always open at the top row: reopening scrolled to the bottom made
	-- a simple player think their top bees were missing.
	if HiveOpen then HiveScroll.CanvasPosition = Vector2.new(0, 0) task.spawn(function() const Ok, Err = pcall(RefreshHive) if not Ok then HiveHelp.Text = "Hive error: " .. tostring(Err) end end) end
end
HiveClose.MouseButton1Click:Connect(function() if HiveOpen then ToggleHive() end end)
HiveDone.MouseButton1Click:Connect(function() if HiveOpen then ToggleHive() end end)
HiveBack.MouseButton1Click:Connect(function() if HiveOpen then ToggleHive() end if not Open then TogglePanel() end end)
ToggleHiveLocal = ToggleHive
getgenv().AtlasHiveToggle = ToggleHive

-- Auto RJ prep / self-check (no spend): reads the picked combo, the
-- selected hive slots, real Royal Jelly inventory and hive cells, then
-- says plainly if a plan would be safe to confirm. It NEVER uses a
-- jelly. Execution audit 2026-12-28: Atlas has NO proven call that
-- spends an egg/item on a hive cell (Event names used anywhere are
-- only PlayerActivesCommand field consumables, StickerPrinterActivate
-- egg-at-printer, ItemPackageEvent Equip, PlayerSettingsEvent; Feed
-- Bees / quest Use Royal Jelly are labels/classify only), so RJ spend
-- stays Not Wired Yet and AutoJellyTools is only listed (key names +
-- types), never called blind. RJ odds (wiki, checked
-- 2026-12-28): Rare 69.996%, Epic 27%, Legendary 3%, Mythic 0.004%
-- (1/25,000), Common/Event 0%, Gifted 0.4% (1/250) on top, Mutated
-- 0.02% (1/5,000). Rerolling a gifted/mutated bee almost always loses
-- it, and rarity does not carry over, so protected bees block the plan.
-- Atlas tab labels are one line each (no wrap in the core builder),
-- so long text word-wraps across companion labels Id, Id2, Id3...
const RjLabelLines = { hive_combo_rj_status = 4, hive_combo_rj_debug = 10 }
local function RjLabel(Id, Text)
	pcall(function()
		if type(a) ~= "table" or not a.h then return end
		const Lines, Max = {}, RjLabelLines[Id] or 1
		local Line = ""
		for Word in string.gmatch(tostring(Text), "%S+") do
			while #Word > 42 do
				if Line ~= "" then table.insert(Lines, Line) Line = "" end
				table.insert(Lines, string.sub(Word, 1, 42))
				Word = string.sub(Word, 43)
			end
			if Line == "" then Line = Word
			elseif #Line + 1 + #Word <= 42 then Line ..= " " .. Word
			else table.insert(Lines, Line) Line = Word end
		end
		if Line ~= "" then table.insert(Lines, Line) end
		for I = 1, Max do
			const Update = a.h().GetUpdateEvent(if I == 1 then Id else Id .. I)
			if Update then Update(Lines[I] or "") end
		end
	end)
end
local function RjSettings()
	local State = {}
	pcall(function() if type(a) == "table" and a.h then State = a.h().State or {} end end)
	return {
		UseAll = State.hive_combo_rj_all == true,
		Max = tonumber(State.hive_combo_rj_max),
		Confirm = State.hive_combo_confirm ~= false,
		StopGifted = State.hive_combo_stop_gifted ~= false,
		StopMythic = State.hive_combo_stop_mythic ~= false,
		StopLegendary = State.hive_combo_stop_legendary == true,
		StopMutation = State.hive_combo_stop_mutation ~= false,
		StopNeeded = State.hive_combo_stop_needed ~= false,
	}
end
-- Same real inventory read as the Royal Jellies label watcher:
-- ClientStatCache.Get upvalue -> Stats.Eggs.RoyalJelly. Nil = unknown,
-- never guessed as 0.
local function ReadRoyalJellies()
	local Count = nil
	pcall(function()
		const Module = ReplicatedStorage:FindFirstChild("ClientStatCache")
		if not Module then return end
		const Cache = require(Module)
		const Stats = debug.getupvalue(Cache.Get, 1)
		if type(Stats) == "table" and type(Stats.Eggs) == "table" and type(Stats.Eggs.RoyalJelly) == "number" and Stats.Eggs.RoyalJelly >= 0 then
			Count = math.floor(Stats.Eggs.RoyalJelly)
		end
	end)
	return Count
end
-- Gifted/mutation fields on hive cells are NOT dump-proven yet, so scan
-- cell + Bee object attributes/values by name and report what was seen.
-- No gift/mutation field on THAT selected cell = unknown, and unknown
-- blocks. Field names seen are returned for the debug screenshot.
local function CellFlags(Cell)
	local Gifted, Mutated, SawGift, SawMut = false, false, false, false
	const GiftNames, MutNames = {}, {}
	local function Scan(Name, Value)
		const Key = string.lower(tostring(Name))
		if string.find(Key, "gift", 1, true) then
			SawGift = true
			GiftNames[tostring(Name)] = true
			if Value == true or (type(Value) == "string" and Value ~= "" and string.lower(Value) ~= "false" and string.lower(Value) ~= "none") then Gifted = true end
		elseif string.find(Key, "mutat", 1, true) then
			SawMut = true
			MutNames[tostring(Name)] = true
			if Value == true or (type(Value) == "string" and Value ~= "" and string.lower(Value) ~= "false" and string.lower(Value) ~= "none") or (type(Value) == "number" and Value ~= 0) then Mutated = true end
		end
	end
	pcall(function()
		for Name, Value in pairs(Cell:GetAttributes()) do Scan(Name, Value) end
		for _, Child in ipairs(Cell:GetChildren()) do
			if Child:IsA("ValueBase") then Scan(Child.Name, Child.Value) end
		end
		const BeeVal = Cell:FindFirstChild("Bee")
		const BeeObj = BeeVal and BeeVal.Value
		if BeeObj then
			for Name, Value in pairs(BeeObj:GetAttributes()) do Scan(Name, Value) end
			for _, Child in ipairs(BeeObj:GetChildren()) do
				if Child:IsA("ValueBase") then Scan(Child.Name, Child.Value) end
			end
		end
	end)
	return Gifted, Mutated, SawGift, SawMut, GiftNames, MutNames
end
-- Bounded one-screenshot dump of one hive cell: kids (name:class=value),
-- attributes, and the Bee object (class/name + its kids/attributes).
-- Read-only; values capped so the debug labels cannot overflow.
local function RjShort(Value, Max)
	if typeof(Value) == "Instance" then
		return string.sub(`{Value.ClassName}:{Value.Name}`, 1, Max)
	end
	if type(Value) == "table" then return "table" end
	return string.sub(tostring(Value), 1, Max)
end
local function RjKids(Obj, Cap)
	const Parts = {}
	pcall(function()
		for _, Child in ipairs(Obj:GetChildren()) do
			if #Parts >= 12 then table.insert(Parts, "+more") break end
			if Child:IsA("ValueBase") then
				table.insert(Parts, `{Child.Name}:{Child.ClassName}={RjShort(Child.Value, 18)}`)
			else
				table.insert(Parts, `{Child.Name}:{Child.ClassName}`)
			end
		end
	end)
	return string.sub(#Parts > 0 and table.concat(Parts, ",") or "none", 1, Cap)
end
local function RjAttrs(Obj, Cap)
	const Parts = {}
	pcall(function()
		const Names = {}
		for Name in pairs(Obj:GetAttributes()) do table.insert(Names, Name) end
		table.sort(Names)
		for _, Name in ipairs(Names) do
			if #Parts >= 8 then table.insert(Parts, "+more") break end
			table.insert(Parts, `{Name}={RjShort(Obj:GetAttribute(Name), 18)}`)
		end
	end)
	return string.sub(#Parts > 0 and table.concat(Parts, ",") or "none", 1, Cap)
end
local function RjCellDump(Cell, Key)
	if not Cell then return `cell {Key or "?"}: not found` end
	local BeeText = "bee=none"
	pcall(function()
		const BeeVal = Cell:FindFirstChild("Bee")
		const BeeObj = BeeVal and BeeVal.Value
		if BeeObj then
			BeeText = `bee={BeeObj.ClassName}:{BeeObj.Name} beekids[{RjKids(BeeObj, 110)}] beeattrs[{RjAttrs(BeeObj, 70)}]`
		end
	end)
	return `cell {Key or Cell.Name} {Cell.ClassName} kids[{RjKids(Cell, 150)}] attrs[{RjAttrs(Cell, 70)}] {BeeText}`
end
local function RjCheck(Notify)
	RefreshBeeTypes()
	getgenv().AtlasRjBusy = true
	pcall(RefreshHive) -- fresh cells + chosen placement bee map
	getgenv().AtlasRjBusy = false
	const Settings = RjSettings()
	const Picked = getgenv().AtlasSelectedCombo
	const Jellies = ReadRoyalJellies()
	const SlotKeys = {}
	for Key in pairs(getgenv().AtlasSelectedSlots or {}) do table.insert(SlotKeys, Key) end
	table.sort(SlotKeys)
	-- Protection list from hive cells: gifted / mutated / mythic /
	-- legendary / event bees are never RJ targets.
	const Protected, ProtectedSelected, UnknownSelected = {}, {}, {}
	local SawGiftField, SawMutField, Occupied = false, false, 0
	const GiftFieldNames, MutFieldNames = {}, {}
	local SampleCell, SampleKey = nil, nil
	const CellInfo = {}
	if CachedCells then
		for Row = 1, 10 do
			for Col = 1, 5 do
				const Key = `{Col},{Row}`
				const BeeName, Locked = CellBeeName(Col, Row)
				const Cell = CachedCells:FindFirstChild(`C{Col},{Row}`)
				if BeeName then
					Occupied += 1
					-- Debug sample: first SELECTED occupied cell wins, else
					-- first occupied; a selected empty cell is the fallback.
					if Cell and (SampleCell == nil or (getgenv().AtlasSelectedSlots[Key] and not getgenv().AtlasSelectedSlots[SampleKey])) then
						SampleCell, SampleKey = Cell, Key
					end
					local Gifted, Mutated, SawGift, SawMut, GiftNames, MutNames = false, false, false, false, {}, {}
					if Cell then Gifted, Mutated, SawGift, SawMut, GiftNames, MutNames = CellFlags(Cell) end
					if SawGift then SawGiftField = true end
					if SawMut then SawMutField = true end
					for Name in pairs(GiftNames) do GiftFieldNames[Name] = true end
					for Name in pairs(MutNames) do MutFieldNames[Name] = true end
					const Entry = BeeEntry(BeeName)
					const Rarity = if Entry and type(Entry.Rarity) == "string" and Entry.Rarity ~= "" then Entry.Rarity else nil
					const Reasons = {}
					if Gifted then table.insert(Reasons, "gifted") end
					if Mutated then table.insert(Reasons, "mutated") end
					if Rarity == "Mythic" or Rarity == "Legendary" or Rarity == "Event" then table.insert(Reasons, string.lower(Rarity)) end
					CellInfo[Key] = { Bee = BeeName, Rarity = Rarity, Locked = Locked, Reasons = Reasons, SawGift = SawGift, SawMut = SawMut }
					if #Reasons > 0 then
						table.insert(Protected, `{Key} {BeeName} ({table.concat(Reasons, "+")})`)
						if getgenv().AtlasSelectedSlots[Key] then table.insert(ProtectedSelected, `{Key} {BeeName} ({table.concat(Reasons, "+")})`) end
					end
				elseif getgenv().AtlasSelectedSlots[Key] then
					CellInfo[Key] = { Bee = nil, Locked = Locked, Reasons = {}, SawGift = false, SawMut = false }
					if SampleCell == nil and Cell then SampleCell, SampleKey = Cell, Key end
				end
			end
		end
	end
	-- Unknown gifted/mutation/rarity on a selected bee blocks: Atlas
	-- cannot prove that bee is safe to reroll. Empty/locked spots and
	-- spots outside the chosen combo placement block too: jelly is used
	-- on a bee (wiki), never on an empty or locked slot, and a spot with
	-- no needed-bee mapping has no proven target.
	const EmptySelected, LockedSelected, NoPlaceSelected = {}, {}, {}
	for _, Key in ipairs(SlotKeys) do
		const Info = CellInfo[Key]
		if not Info or not Info.Bee then table.insert(EmptySelected, Key) end
		if Info and Info.Locked then table.insert(LockedSelected, Key) end
		if type(Picked) == "table" and not ChosenBeeByKey[Key] then table.insert(NoPlaceSelected, Key) end
		if Info and Info.Bee then
			if not Info.SawGift or not Info.SawMut or not Info.Rarity then
				table.insert(UnknownSelected, Key)
			end
		end
	end
	-- Needed bees: combo bees, minus ones already sitting in the
	-- chosen slots (those slots need no jelly at all).
	const Needed, AlreadyRight = {}, {}
	if type(Picked) == "table" then
		const NeedCount = {}
		for _, Bee in ipairs(BeeNames(Picked)) do NeedCount[NormBeeName(Bee)] = (NeedCount[NormBeeName(Bee)] or 0) + 1 end
		for _, Key in ipairs(SlotKeys) do
			const Want = ChosenBeeByKey[Key]
			const Info = CellInfo[Key]
			if Want and Info and Info.Bee and NormBeeName(Info.Bee) == NormBeeName(Want) and (NeedCount[NormBeeName(Want)] or 0) > 0 then
				NeedCount[NormBeeName(Want)] -= 1
				table.insert(AlreadyRight, `{Key} {Want}`)
			end
		end
		for _, Bee in ipairs(BeeNames(Picked)) do
			if (NeedCount[NormBeeName(Bee)] or 0) > 0 then
				NeedCount[NormBeeName(Bee)] -= 1
				table.insert(Needed, Bee)
			end
		end
	end
	-- Needed bees jelly can never roll (Common/Event = 0%, wiki) or
	-- whose rarity is unreadable block the plan outright.
	const NeverNeeded = {}
	for _, Bee in ipairs(Needed) do
		const Entry = BeeEntry(Bee)
		const Rarity = Entry and Entry.Rarity
		if Rarity ~= "Rare" and Rarity ~= "Epic" and Rarity ~= "Legendary" and Rarity ~= "Mythic" then
			table.insert(NeverNeeded, `{Bee} ({Rarity or "rarity?"})`)
		end
	end
	-- Budget: real inventory is the cap; Max Jellies can only lower it.
	-- Max 0 or blank = all owned (Use All does the same); below 0 is
	-- invalid and blocks instead of silently meaning something else.
	local Budget = Jellies
	local InvalidMax = Settings.Max ~= nil and Settings.Max < 0
	if Jellies and not Settings.UseAll and Settings.Max and Settings.Max > 0 then
		Budget = math.min(Jellies, math.floor(Settings.Max))
	end
	-- Honest odds: rarity chance is an upper bound for one named bee
	-- (the pool splits it further; Atlas does not invent that split).
	const RarityOdds = { Rare = 0.69996, Epic = 0.27, Legendary = 0.03, Mythic = 0.00004, Common = 0, Event = 0 }
	local OddsText = "odds R70/E27/L3/M1/25k G1/250 Mut1/5k nopity"
	if Budget and Budget > 0 and #Needed > 0 then
		const Entry = BeeEntry(Needed[1])
		const Rarity = Entry and Entry.Rarity
		const P = Rarity and RarityOdds[Rarity]
		if P and P > 0 then
			const AtLeast = math.floor((1 - (1 - P) ^ Budget) * 1000 + 0.5) / 10
			OddsText ..= ` {Budget} max {AtLeast}% any {Rarity}`
		elseif P == 0 then
			OddsText ..= ` {Needed[1]} never`
		end
	end
	-- AutoJellyTools: dump key names + value types only (one screenshot
	-- must name the real functions). Calling unknown functions could
	-- spend jellies, so nothing is called here, ever.
	local ToolsText = "tools[not found]"
	pcall(function()
		const Module = ReplicatedStorage:FindFirstChild("AutoJellyTools")
		if not Module then return end
		const Tools = require(Module)
		if type(Tools) ~= "table" then ToolsText = "tools[" .. type(Tools) .. "]" return end
		const Names = {}
		for Name, Value in pairs(Tools) do
			table.insert(Names, `{string.sub(tostring(Name), 1, 24)}:{string.sub(type(Value), 1, 1)}`)
		end
		table.sort(Names)
		local Shown = {}
		for I = 1, math.min(#Names, 14) do table.insert(Shown, Names[I]) end
		if #Names > 14 then table.insert(Shown, `+{#Names - 14}more`) end
		ToolsText = string.sub(`tools[{#Names} {table.concat(Shown, ",")}]`, 1, 180)
	end)
	const CellDump = RjCellDump(SampleCell, SampleKey)
	const function FieldList(Set)
		const Names = {}
		for Name in pairs(Set) do table.insert(Names, Name) end
		table.sort(Names)
		return #Names > 0 and string.sub(table.concat(Names, ","), 1, 60) or "none-seen"
	end
	-- Confirm plan verdict. Ready only means safe to ASK; spending is
	-- not wired, so nothing happens either way.
	local Ready, Reason = true, "safe to confirm"
	if type(Picked) ~= "table" then Ready, Reason = false, "pick a combo first (View All Combos)"
	elseif #SlotKeys == 0 then Ready, Reason = false, "tap Select Bees To Switch and pick spots"
	elseif #ProtectedSelected > 0 then Ready, Reason = false, "protected bee selected: " .. table.concat(ProtectedSelected, "; ")
	elseif #EmptySelected > 0 then Ready, Reason = false, "empty spot selected (" .. table.concat(EmptySelected, " ") .. ") - jelly needs a bee there"
	elseif #LockedSelected > 0 then Ready, Reason = false, "locked spot selected (" .. table.concat(LockedSelected, " ") .. ")"
	elseif #NoPlaceSelected > 0 then Ready, Reason = false, "spots are not the combo shape - tap an outlined spot in Select Bees"
	elseif #UnknownSelected > 0 then Ready, Reason = false, "selected bees may not be safe - screenshot debug"
	elseif #NeverNeeded > 0 then Ready, Reason = false, "jelly can never roll " .. table.concat(NeverNeeded, ",")
	elseif not Settings.Confirm then Ready, Reason = false, "Confirm First is OFF - turn it on first"
	elseif Jellies == nil then Ready, Reason = false, "Royal Jelly count unreadable"
	elseif InvalidMax then Ready, Reason = false, "Max Jellies cannot be below 0 (0 = all)"
	elseif Budget == 0 then Ready, Reason = false, "no jellies in budget (owned " .. tostring(Jellies) .. ")"
	elseif #Needed == 0 then Ready, Reason = false, "chosen spots already have the combo bees - no jelly needed"
	end
	const ComboName = if type(Picked) == "table" then ComboTitle(Picked) else "none"
	const Status = if Ready
		then `RJ plan: READY TO CONFIRM (no spend) - {ComboName}, {#SlotKeys} spot{if #SlotKeys == 1 then "" else "s"}, budget {Budget} of {Jellies} jellies. RJ spend: Not Wired Yet (no proven call).`
		else `RJ plan: NOT READY - {string.sub(Reason, 1, 90)}. No jellies spent.`
	const Stops = {}
	if Settings.StopGifted then table.insert(Stops, "gifted") end
	if Settings.StopMythic then table.insert(Stops, "mythic") end
	if Settings.StopLegendary then table.insert(Stops, "legendary") end
	if Settings.StopMutation then table.insert(Stops, "mutation") end
	if Settings.StopNeeded then table.insert(Stops, "needed bee") end
	const Debug = string.sub(
		`Debug: {ComboName} spots={#SlotKeys > 0 and table.concat(SlotKeys, " ") or "none"} jellies={Jellies or "?"} budget={Budget or "?"} need={#Needed > 0 and table.concat(Needed, ",") or "none"} right={#AlreadyRight} protected={#ProtectedSelected > 0 and table.concat(ProtectedSelected, ";") or #Protected} giftF={FieldList(GiftFieldNames)} mutF={FieldList(MutFieldNames)} bees={Occupied} stops={#Stops > 0 and table.concat(Stops, ",") or "none"} confirm={Settings.Confirm} spend=NotWired {ToolsText} {CellDump} {OddsText}`,
		1, 420)
	-- Snapshot for a future confirm step; nothing spends from it. The
	-- debug/tools/cell dump ride along so one screenshot (or the mock
	-- harness) can prove exactly what the game exposed.
	getgenv().AtlasRjPlan = { Ready = Ready, Reason = Reason, Combo = ComboName, Slots = SlotKeys, Needed = Needed, AlreadyRight = AlreadyRight, Jellies = Jellies, Budget = Budget, Protected = Protected, ProtectedSelected = ProtectedSelected, UnknownSelected = UnknownSelected, EmptySelected = EmptySelected, LockedSelected = LockedSelected, NoPlaceSelected = NoPlaceSelected, NeverNeeded = NeverNeeded, Confirm = Settings.Confirm, UseAll = Settings.UseAll, Max = Settings.Max, Stops = Stops, SpendWired = false, Debug = Debug, Tools = ToolsText, CellDump = CellDump, At = os.clock() }
	RjLabel("hive_combo_rj_status", Status)
	RjLabel("hive_combo_rj_debug", Debug)
	if Notify then
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Atlas RJ Plan (no spend)", Text = Status, Duration = 8 })
		end)
	end
	return Ready
end
getgenv().AtlasRjCheck = function(Notify) task.spawn(function() pcall(RjCheck, Notify == true) end) end

getgenv().AtlasPanelShared = { Gui=Gui, GuiParent=GuiParent, Session=Session, LocalPlayer=LocalPlayer, ReplicatedStorage=ReplicatedStorage, MakeDraggable=MakeDraggable, ClampDragPosition=ClampDragPosition, AccentObjects=AccentObjects, AccentHooks=AccentHooks, RefreshAccent=RefreshAccent, GearImage=GearImage, GetBeeImage=GetBeeImage, NormalizeImage=NormalizeImage, PreloadImages=PreloadImages, GetStickerTypes=function() return StickerTypesCache end }
end
