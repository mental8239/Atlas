do
const Shared = getgenv().AtlasPanelShared
const Gui = Shared.Gui
const GuiParent = Shared.GuiParent
const Session = Shared.Session
const LocalPlayer = Shared.LocalPlayer
const ReplicatedStorage = Shared.ReplicatedStorage
const MakeDraggable = Shared.MakeDraggable
const ClampDragPosition = Shared.ClampDragPosition
const AccentObjects = Shared.AccentObjects
const AccentHooks = Shared.AccentHooks
const GearImage = Shared.GearImage
const GetBeeImage = Shared.GetBeeImage
const NormalizeImage = Shared.NormalizeImage
const PreloadImages = Shared.PreloadImages
local AccentColor = Shared.RefreshAccent()
local function RefreshAccent() AccentColor = Shared.RefreshAccent() return AccentColor end
-- Don't Stack categories: valuable stickers never auto-stack by default.
getgenv().AtlasDontStackCategories = getgenv().AtlasDontStackCategories or {}
for _, Cat in ipairs({ "Star Signs", "Hive Skins", "Cub Skins", "Vouchers" }) do
	if getgenv().AtlasDontStackCategories[Cat] == nil then getgenv().AtlasDontStackCategories[Cat] = true end
end
const DontStackPainters = {}
const DontStackPanel = Instance.new("Frame")
DontStackPanel.Name = "AtlasDontStack"
DontStackPanel.AnchorPoint = Vector2.new(0.5, 0.5)
DontStackPanel.Size = UDim2.new(0.94, 0, 0.8, 0)
DontStackPanel.Position = UDim2.fromScale(0.5, 0.5)
DontStackPanel.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
DontStackPanel.Visible = false
DontStackPanel.ZIndex = 1001
DontStackPanel.Parent = Gui
Instance.new("UICorner", DontStackPanel).CornerRadius = UDim.new(0, 12)
const DontStackLimit = Instance.new("UISizeConstraint")
DontStackLimit.MaxSize = Vector2.new(380, 460)
DontStackLimit.Parent = DontStackPanel
const DontStackHeader = Instance.new("Frame")
DontStackHeader.Size = UDim2.new(1, 0, 0, 38)
DontStackHeader.BackgroundColor3 = AccentColor
DontStackHeader.BorderSizePixel = 0
DontStackHeader.ZIndex = 1002
DontStackHeader.Parent = DontStackPanel
Instance.new("UICorner", DontStackHeader).CornerRadius = UDim.new(0, 12)
table.insert(AccentObjects, DontStackHeader)
const DontStackTitle = Instance.new("TextLabel")
DontStackTitle.Size = UDim2.new(1, -60, 0, 38)
DontStackTitle.Position = UDim2.fromOffset(10, 0)
DontStackTitle.BackgroundTransparency = 1
DontStackTitle.TextColor3 = Color3.new(1, 1, 1)
DontStackTitle.Font = Enum.Font.GothamBold
DontStackTitle.TextSize = 14
DontStackTitle.TextXAlignment = Enum.TextXAlignment.Left
DontStackTitle.Text = "Don't Stack"
DontStackTitle.ZIndex = 1003
DontStackTitle.Parent = DontStackPanel
MakeDraggable(DontStackPanel, "DontStack", 38, 0)
const DontStackHelp = Instance.new("TextLabel")
DontStackHelp.Size = UDim2.new(1, -20, 0, 36)
DontStackHelp.Position = UDim2.fromOffset(10, 44)
DontStackHelp.BackgroundTransparency = 1
DontStackHelp.TextColor3 = Color3.fromRGB(200, 200, 200)
DontStackHelp.Font = Enum.Font.GothamMedium
DontStackHelp.TextSize = 11
DontStackHelp.TextWrapped = true
DontStackHelp.TextXAlignment = Enum.TextXAlignment.Left
DontStackHelp.Text = "Colored = never stack these. Tap to change."
DontStackHelp.ZIndex = 1002
DontStackHelp.Parent = DontStackPanel
const DontStackScroll = Instance.new("ScrollingFrame")
DontStackScroll.Size = UDim2.new(1, -20, 1, -148)
DontStackScroll.Position = UDim2.fromOffset(10, 86)
DontStackScroll.BackgroundTransparency = 1
DontStackScroll.BorderSizePixel = 0
DontStackScroll.ScrollBarThickness = 6
DontStackScroll.CanvasSize = UDim2.fromOffset(0, 6 * 52)
DontStackScroll.ZIndex = 1002
DontStackScroll.Parent = DontStackPanel
const DontStackCats = { "Star Signs", "Hive Skins", "Cub Skins", "Vouchers", "Bees", "Bears", "Mobs", "Gems", "Tools", "Beesmas", "Stamps", "Art" }
for I, Cat in ipairs(DontStackCats) do
	const Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0.5, -5, 0, 44)
	Btn.Position = UDim2.new(if I % 2 == 1 then 0 else 0.5, if I % 2 == 1 then 0 else 5, 0, math.floor((I - 1) / 2) * 52)
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 12
	Btn.Text = Cat
	Btn.AutoButtonColor = false
	Btn.ZIndex = 1002
	Btn.Parent = DontStackScroll
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
	const function Paint()
		Btn.BackgroundColor3 = if getgenv().AtlasDontStackCategories[Cat] then AccentColor else Color3.fromRGB(42, 42, 42)
		Btn.TextColor3 = Color3.new(1, 1, 1)
	end
	Paint()
	table.insert(DontStackPainters, Paint)
	Btn.MouseButton1Click:Connect(function()
		getgenv().AtlasDontStackCategories[Cat] = not getgenv().AtlasDontStackCategories[Cat]
		Paint()
	end)
end
table.insert(AccentHooks, function() for _, Paint in ipairs(DontStackPainters) do Paint() end end)
const DontStackDone = Instance.new("TextButton")
DontStackDone.Size = UDim2.new(1, -20, 0, 44)
DontStackDone.Position = UDim2.new(0, 10, 1, -54)
DontStackDone.BackgroundColor3 = AccentColor
table.insert(AccentObjects, DontStackDone)
DontStackDone.TextColor3 = Color3.new(1, 1, 1)
DontStackDone.Font = Enum.Font.GothamBold
DontStackDone.TextSize = 14
DontStackDone.Text = "Done"
DontStackDone.ZIndex = 1002
DontStackDone.Parent = DontStackPanel
Instance.new("UICorner", DontStackDone).CornerRadius = UDim.new(0, 8)
DontStackDone.MouseButton1Click:Connect(function() DontStackPanel.Visible = false end)
local LastDontStackToggle = 0
getgenv().AtlasDontStackToggle = function()
	const Now = os.clock()
	if Now - LastDontStackToggle < 0.4 then return end
	LastDontStackToggle = Now
	RefreshAccent()
	-- Buttons painted before accent loaded stayed gray; repaint so
	-- defaults (Star Signs/Hive Skins/Cub Skins/Vouchers) show colored.
	for _, Paint in ipairs(DontStackPainters) do Paint() end
	DontStackPanel.Visible = not DontStackPanel.Visible
end
task.spawn(function()
	local HookedBtn = nil
	local Misses = 0
	while Session == getgenv().AtlasCombosSession do
		if HookedBtn and HookedBtn.Parent then
			Misses = 0
			task.wait(5)
			continue
		end
		HookedBtn = nil
		Misses += 1
		pcall(function()
			for _, Obj in ipairs(GuiParent:GetDescendants()) do
				if Obj:IsA("TextButton") and Obj.Text == "Don't Stack List" and Obj:GetAttribute("AtlasDontStackHooked") ~= Session then
					Obj:SetAttribute("AtlasDontStackHooked", Session)
					HookedBtn = Obj
					Obj.Activated:Connect(function()
						if Session == getgenv().AtlasCombosSession then getgenv().AtlasDontStackToggle() end
					end)
					break
				end
			end
		end)
		-- Unbounded descendant scan: fast while Atlas UI builds, then
		-- every 30s so a missing button never scans gethui forever.
		task.wait(if Misses > 12 then 30 else 5)
	end
end)

-- Auto Value: bssmvalues data via BSS Index API (docs verified
-- 2026-12-28, v2.5.0, 330 items). Endpoint returns compact items:
-- name, category, categorySlug, value, valueLow, valueHigh, demand.
const ValuePanel = Instance.new("Frame")
ValuePanel.Name = "AtlasValue"
ValuePanel.AnchorPoint = Vector2.new(0.5, 0.5)
ValuePanel.Size = UDim2.new(0.94, 0, 0.9, 0)
ValuePanel.Position = UDim2.fromScale(0.84, 0.5)
ValuePanel.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
ValuePanel.Visible = false
ValuePanel.ZIndex = 1001
ValuePanel.Parent = Gui
Instance.new("UICorner", ValuePanel).CornerRadius = UDim.new(0, 12)
const ValueLimit = Instance.new("UISizeConstraint")
ValueLimit.MaxSize = Vector2.new(360, 540)
ValueLimit.MinSize = Vector2.new(300, 320)
ValueLimit.Parent = ValuePanel
const ValueHeader = Instance.new("Frame")
ValueHeader.Size = UDim2.new(1, 0, 0, 38)
ValueHeader.BackgroundColor3 = AccentColor
ValueHeader.BorderSizePixel = 0
ValueHeader.ZIndex = 1002
ValueHeader.Parent = ValuePanel
Instance.new("UICorner", ValueHeader).CornerRadius = UDim.new(0, 12)
table.insert(AccentObjects, ValueHeader)
const ValueTitle = Instance.new("TextLabel")
ValueTitle.Size = UDim2.new(1, -60, 0, 38)
ValueTitle.Position = UDim2.fromOffset(10, 0)
ValueTitle.BackgroundTransparency = 1
ValueTitle.TextColor3 = Color3.new(1, 1, 1)
ValueTitle.Font = Enum.Font.GothamBold
ValueTitle.TextSize = 14
ValueTitle.TextXAlignment = Enum.TextXAlignment.Left
ValueTitle.Text = "Values (bssmvalues) - trade beta"
ValueTitle.ZIndex = 1003
ValueTitle.Parent = ValuePanel
MakeDraggable(ValuePanel, "Value", 38, 0)
const ValueHelp = Instance.new("TextLabel")
ValueHelp.Size = UDim2.new(1, -20, 0, 32)
ValueHelp.Position = UDim2.fromOffset(10, 42)
ValueHelp.BackgroundTransparency = 1
ValueHelp.TextColor3 = Color3.fromRGB(200, 200, 200)
ValueHelp.Font = Enum.Font.GothamMedium
ValueHelp.TextSize = 11
ValueHelp.TextWrapped = true
ValueHelp.TextXAlignment = Enum.TextXAlignment.Left
ValueHelp.TextYAlignment = Enum.TextYAlignment.Top
ValueHelp.Text = "Fair = within your fair %. Estimate only. Bees/eggs can't be traded - scam."
ValueHelp.ZIndex = 1002
ValueHelp.Parent = ValuePanel
const ValueSearch = Instance.new("TextBox")
ValueSearch.Size = UDim2.new(1, -106, 0, 38)
ValueSearch.Position = UDim2.fromOffset(10, 76)
ValueSearch.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ValueSearch.TextColor3 = Color3.new(1, 1, 1)
ValueSearch.PlaceholderText = "Search stickers, vouchers, beequips..."
ValueSearch.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
ValueSearch.Font = Enum.Font.GothamMedium
ValueSearch.TextSize = 12
ValueSearch.Text = ""
ValueSearch.ClearTextOnFocus = false
ValueSearch.ZIndex = 1002
ValueSearch.Parent = ValuePanel
Instance.new("UICorner", ValueSearch).CornerRadius = UDim.new(0, 8)
const ValueRefresh = Instance.new("TextButton")
ValueRefresh.Size = UDim2.fromOffset(76, 38)
ValueRefresh.Position = UDim2.new(1, -86, 0, 76)
ValueRefresh.BackgroundColor3 = AccentColor
table.insert(AccentObjects, ValueRefresh)
ValueRefresh.TextColor3 = Color3.new(1, 1, 1)
ValueRefresh.Font = Enum.Font.GothamBold
ValueRefresh.TextSize = 12
ValueRefresh.Text = "Refresh"
ValueRefresh.AutoButtonColor = false
ValueRefresh.ZIndex = 1002
ValueRefresh.Parent = ValuePanel
Instance.new("UICorner", ValueRefresh).CornerRadius = UDim.new(0, 8)
const ValueCats = { "All", "Cub Skins", "Hive Skins", "Vouchers", "Bees", "Bears", "Mobs", "Art", "Gems", "Nectar Icons", "Flowers", "Mushrooms", "Leaves", "Tools", "Stamps", "Beesmas", "Services", "Miscellaneous", "Star Signs", "Beequips" }
local ValueCat = "All"
const ValueCatRow = Instance.new("ScrollingFrame")
ValueCatRow.Size = UDim2.new(1, -20, 0, 36)
ValueCatRow.Position = UDim2.fromOffset(10, 120)
ValueCatRow.BackgroundTransparency = 1
ValueCatRow.BorderSizePixel = 0
ValueCatRow.ScrollBarThickness = 0
ValueCatRow.CanvasSize = UDim2.fromOffset(#ValueCats * 104, 0)
ValueCatRow.ZIndex = 1002
ValueCatRow.Parent = ValuePanel
const ValueCatButtons = {}
for I, Cat in ipairs(ValueCats) do
	const Btn = Instance.new("TextButton")
	Btn.Size = UDim2.fromOffset(98, 36)
	Btn.Position = UDim2.fromOffset((I - 1) * 104, 0)
	Btn.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
	Btn.TextColor3 = Color3.new(1, 1, 1)
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 11
	Btn.Text = Cat
	Btn.TextScaled = true
	Btn.AutoButtonColor = false
	Btn.ZIndex = 1003
	Btn.Parent = ValueCatRow
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 10)
	const Stroke = Instance.new("UIStroke")
	Stroke.Name = "PickedStroke"
	Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	Stroke.Color = AccentColor
	Stroke.Thickness = 2
	Stroke.Enabled = Cat == "All"
	Stroke.Parent = Btn
	ValueCatButtons[Cat] = Btn
	Btn.MouseButton1Click:Connect(function()
		ValueCat = Cat
		for Name, B in pairs(ValueCatButtons) do
			const S = B:FindFirstChild("PickedStroke")
			if S then S.Enabled = Name == ValueCat S.Color = AccentColor end
		end
		if getgenv().AtlasValueRender then getgenv().AtlasValueRender() end
	end)
end
table.insert(AccentHooks, function()
	for Name, B in pairs(ValueCatButtons) do
		const S = B:FindFirstChild("PickedStroke")
		if S then S.Color = AccentColor end
	end
end)
const ValueList = Instance.new("ScrollingFrame")
ValueList.Size = UDim2.new(1, -20, 1, -216)
ValueList.Position = UDim2.fromOffset(10, 162)
ValueList.BackgroundTransparency = 1
ValueList.BorderSizePixel = 0
ValueList.ScrollBarThickness = 6
ValueList.CanvasSize = UDim2.new(0, 0, 0, 0)
ValueList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ValueList.ZIndex = 1002
ValueList.Parent = ValuePanel
const ValueLayout = Instance.new("UIListLayout")
ValueLayout.Padding = UDim.new(0, 6)
ValueLayout.SortOrder = Enum.SortOrder.LayoutOrder
ValueLayout.Parent = ValueList
const ValueDone = Instance.new("TextButton")
ValueDone.Size = UDim2.new(1, -20, 0, 44)
ValueDone.Position = UDim2.new(0, 10, 1, -54)
ValueDone.BackgroundColor3 = AccentColor
table.insert(AccentObjects, ValueDone)
ValueDone.TextColor3 = Color3.new(1, 1, 1)
ValueDone.Font = Enum.Font.GothamBold
ValueDone.TextSize = 14
ValueDone.Text = "Done"
ValueDone.ZIndex = 1002
ValueDone.Parent = ValuePanel
Instance.new("UICorner", ValueDone).CornerRadius = UDim.new(0, 8)
ValueDone.MouseButton1Click:Connect(function() ValuePanel.Visible = false getgenv().AtlasValueTradeDismissed = true end)
-- Trade reader (beta): slim box that only appears while a trade window
-- is open, so the value list keeps its full height the rest of the time.
-- Read-only GUI scan below; Atlas never clicks Accept/Cancel for you.
const ValueTradeBox = Instance.new("Frame")
ValueTradeBox.Name = "AtlasTradeBox"
ValueTradeBox.Size = UDim2.new(1, -20, 0, 168)
ValueTradeBox.Position = UDim2.fromOffset(10, 76)
ValueTradeBox.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
ValueTradeBox.Visible = false
ValueTradeBox.ZIndex = 1002
ValueTradeBox.Parent = ValuePanel
Instance.new("UICorner", ValueTradeBox).CornerRadius = UDim.new(0, 8)
const ValueTradeStroke = Instance.new("UIStroke")
ValueTradeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ValueTradeStroke.Color = AccentColor
ValueTradeStroke.Thickness = 2
ValueTradeStroke.Parent = ValueTradeBox
table.insert(AccentHooks, function() ValueTradeStroke.Color = AccentColor end)
const ValueTradeVerdict = Instance.new("TextLabel")
ValueTradeVerdict.Size = UDim2.new(1, -16, 0, 18)
ValueTradeVerdict.Position = UDim2.fromOffset(8, 4)
ValueTradeVerdict.BackgroundTransparency = 1
ValueTradeVerdict.TextColor3 = Color3.new(1, 1, 1)
ValueTradeVerdict.Font = Enum.Font.GothamBold
ValueTradeVerdict.TextSize = 13
ValueTradeVerdict.TextXAlignment = Enum.TextXAlignment.Left
ValueTradeVerdict.TextTruncate = Enum.TextTruncate.AtEnd
ValueTradeVerdict.Text = "Trade beta: reading offers..."
ValueTradeVerdict.ZIndex = 1003
ValueTradeVerdict.Parent = ValueTradeBox
const ValueTradeTotals = Instance.new("TextLabel")
ValueTradeTotals.Size = UDim2.new(1, -16, 0, 30)
ValueTradeTotals.Position = UDim2.fromOffset(8, 24)
ValueTradeTotals.BackgroundTransparency = 1
ValueTradeTotals.TextColor3 = Color3.fromRGB(200, 200, 200)
ValueTradeTotals.Font = Enum.Font.GothamMedium
ValueTradeTotals.TextSize = 11
ValueTradeTotals.TextXAlignment = Enum.TextXAlignment.Left
ValueTradeTotals.TextWrapped = true
ValueTradeTotals.TextYAlignment = Enum.TextYAlignment.Top
ValueTradeTotals.Text = "Never auto-accepts. Check the trade yourself."
ValueTradeTotals.ZIndex = 1003
ValueTradeTotals.Parent = ValueTradeBox
const ValueTradeItems = Instance.new("ScrollingFrame")
ValueTradeItems.Size = UDim2.new(1, -16, 0, 62)
ValueTradeItems.Position = UDim2.fromOffset(8, 56)
ValueTradeItems.BackgroundTransparency = 1
ValueTradeItems.BorderSizePixel = 0
ValueTradeItems.ScrollBarThickness = 4
ValueTradeItems.CanvasSize = UDim2.new(0, 0, 0, 0)
ValueTradeItems.AutomaticCanvasSize = Enum.AutomaticSize.Y
ValueTradeItems.ZIndex = 1003
ValueTradeItems.Parent = ValueTradeBox
const ValueTradeLayout = Instance.new("UIListLayout")
ValueTradeLayout.Padding = UDim.new(0, 4)
ValueTradeLayout.SortOrder = Enum.SortOrder.LayoutOrder
ValueTradeLayout.Parent = ValueTradeItems
const ValueTradeDebug = Instance.new("TextLabel")
ValueTradeDebug.Size = UDim2.new(1, -16, 0, 42)
ValueTradeDebug.Position = UDim2.fromOffset(8, 122)
ValueTradeDebug.BackgroundTransparency = 1
ValueTradeDebug.TextColor3 = Color3.fromRGB(165, 165, 165)
ValueTradeDebug.Font = Enum.Font.GothamMedium
ValueTradeDebug.TextSize = 11
ValueTradeDebug.TextWrapped = true
ValueTradeDebug.TextXAlignment = Enum.TextXAlignment.Left
ValueTradeDebug.TextYAlignment = Enum.TextYAlignment.Top
ValueTradeDebug.Text = "debug: no trade scanned yet"
ValueTradeDebug.ZIndex = 1003
ValueTradeDebug.Parent = ValueTradeBox
local ValueTradeOpen = false
local function LayoutValueTrade(Open)
	if Open == ValueTradeOpen and ValueTradeBox.Visible == Open then return end
	ValueTradeOpen = Open
	ValueTradeBox.Visible = Open
	if Open then
		ValueLimit.MinSize = Vector2.new(300, 450)
		ValueSearch.Position = UDim2.fromOffset(10, 252)
		ValueRefresh.Position = UDim2.new(1, -86, 0, 252)
		ValueCatRow.Position = UDim2.fromOffset(10, 296)
		ValueList.Position = UDim2.fromOffset(10, 338)
		ValueList.Size = UDim2.new(1, -20, 1, -398)
	else
		ValueLimit.MinSize = Vector2.new(300, 320)
		ValueSearch.Position = UDim2.fromOffset(10, 76)
		ValueRefresh.Position = UDim2.new(1, -86, 0, 76)
		ValueCatRow.Position = UDim2.fromOffset(10, 120)
		ValueList.Position = UDim2.fromOffset(10, 162)
		ValueList.Size = UDim2.new(1, -20, 1, -216)
	end
end

local ValueItems = getgenv().AtlasValueItems
local ValueLoading = false
const ValueCacheTtl = 600 -- values change slowly; do not hammer API
-- Cache age label: fresh under the TTL, stale after it (or when the
-- load time is unknown). Trade totals repeat the stale warning so
-- old prices never look current. ASCII only, like the rest of Atlas.
local function ValueCacheAge()
	const LoadedAt = getgenv().AtlasValueLoadedAt
	if type(LoadedAt) ~= "number" then return "age unknown", true end
	const Age = math.max(0, os.clock() - LoadedAt)
	const Text = if Age < 60 then "just now" elseif Age < 3600 then `{math.floor(Age / 60)}m ago` else `{math.floor(Age / 3600)}h ago`
	return Text, Age >= ValueCacheTtl
end
local function ValueFetch(ForceRefresh)
	if ValueLoading then return end
	const LoadedAt = getgenv().AtlasValueLoadedAt
	if not ForceRefresh and ValueItems and LoadedAt and os.clock() - LoadedAt < ValueCacheTtl then
		const AgeText = ValueCacheAge()
		ValueHelp.Text = `Loaded {#ValueItems} values (cached {AgeText}). Estimate only. Bees/eggs = scam. Never auto-accept.`
		if getgenv().AtlasValueRender then getgenv().AtlasValueRender() end
		return
	end
	ValueLoading = true
	ValueHelp.Text = "Loading values from bssmvalues..."
	task.spawn(function()
		local Items, LastStatus = nil, nil
		for Attempt = 1, 3 do
			if Attempt > 1 then
				ValueHelp.Text = `Values retry {Attempt}/3...`
				task.wait(math.min(4, 0.5 * 2 ^ (Attempt - 2)) + math.random() * 0.25)
			end
			local Body, Status = nil, nil
			pcall(function()
				if type(a) == "table" and a.X then
					Body, Status = a.X().Req({ Url = "https://bss-index.vercel.app/api/v1/items.json", Method = "GET" }, "Failed to fetch values")
				end
			end)
			if type(Body) ~= "string" or Body == "" then
				pcall(function()
					const ReqFn = request or http_request
					if ReqFn then
						const Resp = ReqFn({ Url = "https://bss-index.vercel.app/api/v1/items.json", Method = "GET" })
						if Resp then Status, Body = Resp.StatusCode, Resp.Body end
					end
				end)
			end
			if type(Body) ~= "string" or Body == "" then
				pcall(function() Body = game:HttpGet("https://bss-index.vercel.app/api/v1/items.json") Status = 200 end)
			end
			LastStatus = Status
			if type(Body) == "string" and Body ~= "" and (not Status or (Status >= 200 and Status < 300)) then
				const HttpService = game:GetService("HttpService")
				const Ok, Decoded = pcall(HttpService.JSONDecode, HttpService, Body)
				if Ok and type(Decoded) == "table" and #Decoded > 0 then
					-- Shape-valid = most items carry a usable name and a
					-- positive finite value; a few odd rows are filtered
					-- at render, a mostly-garbage body is a failed fetch.
					local Valid = 0
					for _, It in ipairs(Decoded) do
						if type(It) == "table" and type(It.name) == "string" and It.name ~= ""
							and type(It.value) == "number" and It.value > 0 and It.value < math.huge then Valid += 1 end
					end
					if Valid > 0 and Valid * 2 >= #Decoded then Items = Decoded break end
				end
			end
			-- Retry transient only: network/no status, 429, 5xx. Other 4xx will not heal.
			if Status and Status >= 400 and Status < 500 and Status ~= 429 then break end
		end
		ValueLoading = false
		if Items then
			ValueItems = Items
			getgenv().AtlasValueItems = Items
			getgenv().AtlasValueLoadedAt = os.clock()
			ValueHelp.Text = `Loaded {#Items} values (fresh). Estimate only. Bees/eggs = scam. Never auto-accept.`
		elseif ValueItems then
			-- Stale-if-error: old values beat blank, labeled honest.
			const AgeText, Stale = ValueCacheAge()
			ValueHelp.Text = `Refresh failed. Showing {if Stale then "stale " else ""}cached values ({AgeText}). Tap Refresh.`
		else
			ValueHelp.Text = "Values did not load. Tap Refresh. Unknown is never 0."
		end
		if getgenv().AtlasValueRender then getgenv().AtlasValueRender() end
		if getgenv().AtlasValueTradeScan then getgenv().AtlasValueTradeScan() end
	end)
end

-- Every value row gets a picture, no blank rows (user standard).
-- Fallback chain, real in-game assets only, no fake/generated ids:
-- exact/normalized sticker -> bee thumbnail -> egg decal -> collector/
-- trade-list key -> category representative sticker -> first real
-- sticker/Basic bee. Representative rows are not labeled "category picture"
-- anymore; the label says pic example, not exact.
local function ValueNorm(S)
	return string.gsub(string.lower(tostring(S or "")), "[^%a%d]", "")
end
-- Demand is 0-5 in API data, separate from price. Shown as stars +
-- a plain word so a simple player reads it fast (ASCII only: no
-- star glyphs in Atlas UI, Gotham may not have them). Text demand
-- passes through as-is; missing demand returns nil and every row
-- shows Demand: unknown instead of inventing a number.
local function DemandText(Demand)
	if Demand == nil or Demand == "" then return nil end
	const Num = tonumber(Demand)
	if not Num then return `Demand: {tostring(Demand)}` end
	const Clamped = math.clamp(Num, 0, 5)
	const Words = { [0] = "none", "low", "ok", "good", "high", "very high" }
	const Shown = if Clamped == math.floor(Clamped) then tostring(math.floor(Clamped)) else string.format("%.1f", Clamped)
	return `Demand {Shown}/5 stars ({Words[math.floor(Clamped + 0.5)]})`
end
const ValueCatImageCache = {}
local StickerIndexCache = nil
local StickerIndexSig = nil
local function StickerIndex()
	-- Reuse GearImage loader path; a nil result means types not loaded yet.
	GearImage("Tide Popper")
	const Types = Shared.GetStickerTypes()
	if type(Types) ~= "table" or next(Types) == nil then return nil end
	-- A partial first read must not freeze the index (and the category
	-- pictures picked from it) forever: fingerprint names+images and
	-- rebuild when more sticker data lands.
	local Sig = 0
	for Name, Entry in pairs(Types) do
		Sig += #tostring(Name)
		if type(Entry) == "table" and type(Entry.Image) == "string" then Sig += #Entry.Image end
	end
	if StickerIndexCache and StickerIndexSig == Sig then return StickerIndexCache end
	const Index = {}
	for Name, Entry in pairs(Types) do
		if type(Entry) == "table" and type(Entry.Image) == "string" and Entry.Image ~= "" then
			Index[ValueNorm(Name)] = Entry
		end
	end
	if next(Index) == nil then return nil end
	StickerIndexCache = Index
	StickerIndexSig = Sig
	table.clear(ValueCatImageCache)
	return Index
end
local function StickerImageFor(Name)
	const Index = StickerIndex()
	if not Index then return nil end
	const Base = ValueNorm(Name)
	const Singular = string.gsub(Base, "s$", "")
	const Variants = { Base, Base .. "sticker", string.gsub(Base, "sticker$", ""), string.gsub(Base, "voucher$", ""), Base .. "voucher", string.gsub(Base, "skin$", ""), Base .. "skin", Singular, Singular .. "sticker", Singular .. "voucher", Singular .. "skin" }
	for _, Key in ipairs(Variants) do
		const Entry = Index[Key]
		if Entry then return Entry.Image, true end
	end
	-- Containment match only when unambiguous-ish: shortest key that
	-- contains the full item name (e.g. "Bee Cub" -> "Bee Cub Skin").
	local Best, BestLen = nil, math.huge
	for Key, Entry in pairs(Index) do
		if #Base >= 4 and string.find(Key, Base, 1, true) and #Key < BestLen then
			Best, BestLen = Entry, #Key
		end
	end
	if Best then return Best.Image, false end
	return nil, false
end
const ValueCatKeywords = {
	cubskins = { "cub" }, hiveskins = { "hiveskin" }, vouchers = { "voucher" },
	bees = { "bee" }, bears = { "bear" }, mobs = { "bee", "bear" }, art = { "art", "painting" },
	gems = { "gem" }, nectaricons = { "nectar" }, flowers = { "flower" },
	mushrooms = { "mushroom" }, leaves = { "leaf", "leaves" }, tools = { "popper", "scythe", "baller", "tool" },
	stamps = { "stamp" }, beesmas = { "beesmas", "festive" }, services = { "voucher", "egg" },
	miscellaneous = { "sticker", "bee" }, starsigns = { "starsign" }, beequips = { "beequip", "shades", "tiara", "bandana" },
}
local function CategoryImage(Item)
	const Slug = ValueNorm(Item.categorySlug or Item.category)
	const CacheKey = tostring(Item.categorySlug or Item.category or "misc")
	if ValueCatImageCache[CacheKey] then return ValueCatImageCache[CacheKey] end
	const Index = StickerIndex()
	if not Index then return nil end
	const Keywords = ValueCatKeywords[Slug] or ValueCatKeywords[ValueNorm(Item.category)] or { Slug }
	local Best, BestScore = nil, math.huge
	for Key, Entry in pairs(Index) do
		for _, Word in ipairs(Keywords) do
			if Word ~= "" and string.find(Key, ValueNorm(Word), 1, true) then
				const Score = (tonumber(Entry.SortID) or 100000) * 1000 + #Key
				if Score < BestScore then Best, BestScore = Entry, Score end
				break
			end
		end
	end
	if not Best then
		-- Ultimate real-asset fallback: lowest SortID sticker in game data.
		for _, Entry in pairs(Index) do
			const Score = tonumber(Entry.SortID) or 100000
			if Score < BestScore then Best, BestScore = Entry, Score end
		end
	end
	if Best then ValueCatImageCache[CacheKey] = Best.Image return Best.Image end
	return nil
end
local function ValueImage(Item)
	-- 1. Exact/normalized sticker picture.
	const Sticker, StickerExact = StickerImageFor(Item.name)
	if Sticker then return Sticker, StickerExact end
	-- 2. Bee thumbnail (Bees category / bee-named items).
	local Bee = nil
	pcall(function() Bee = GetBeeImage(string.gsub(tostring(Item.name), " Bee$", "")) or GetBeeImage(Item.name) end)
	if type(Bee) == "table" then
		const Thumb = Bee.Thumbnail or Bee.GiftedThumbnail or Bee.FaceOutline
		if type(Thumb) == "string" and Thumb ~= "" then return Thumb, true end
	end
	-- 3. Egg decal icon (Atlas Materials/Memory Match path).
	local Egg = nil
	pcall(function()
		const Eggs = ReplicatedStorage:FindFirstChild("EggTypes")
		if not Eggs then return end
		for _, Cand in ipairs({ Item.name, string.gsub(tostring(Item.name), " Voucher$", " Egg"), string.gsub(tostring(Item.name), " ", "") }) do
			const Decal = Eggs:FindFirstChild(string.gsub(Cand, " ", "") .. "Icon") or Eggs:FindFirstChild(Cand .. "Icon")
			if Decal and Decal:IsA("Decal") and Decal.Texture ~= "" then Egg = Decal.Texture return end
		end
	end)
	if Egg then return Egg, true end
	-- 4. TradeLists key -> sticker picture (game trade data, if present).
	local Trade = nil
	pcall(function()
		const Mod = ReplicatedStorage:FindFirstChild("TradeLists")
		if not Mod then return end
		const Lists = require(Mod)
		const KeyFn = if Item.categorySlug == "beequips" then Lists.KeyForBeequip else Lists.KeyForSticker
		if type(KeyFn) ~= "function" then return end
		const Key = KeyFn(Item.name)
		if type(Key) == "string" then Trade = (StickerImageFor(Key))
		elseif type(Key) == "table" then
			for _, Field in ipairs({ "Image", "Icon", "Thumbnail", "Texture" }) do
				if type(Key[Field]) == "string" and Key[Field] ~= "" then Trade = Key[Field] break end
			end
		end
	end)
	if Trade then return Trade, true end
	-- 5. Category representative real sticker, labeled honest in row.
	const Cat = CategoryImage(Item)
	if Cat then return Cat, false end
	-- 6. Game data not loaded yet: Basic bee face, retry loop re-resolves.
	if type(Bee) == "table" and type(Bee.FaceOutline) == "string" then return Bee.FaceOutline, false end
	local Basic = nil
	pcall(function() Basic = GetBeeImage("Basic") end)
	if type(Basic) == "table" and type(Basic.Thumbnail) == "string" and Basic.Thumbnail ~= "" then return Basic.Thumbnail, false end
	return nil, false
end
-- Category pill counts from the loaded data (valid items only, same
-- match rule as the filter), so a simple player sees where the
-- values are before tapping. No data yet = plain category name.
local function UpdateValueCatCounts()
	for _, Cat in ipairs(ValueCats) do
		const Btn = ValueCatButtons[Cat]
		if Btn then
			if not ValueItems then Btn.Text = Cat
			else
				local N = 0
				for _, Item in ipairs(ValueItems) do
					if type(Item) == "table" and type(Item.name) == "string" and Item.name ~= "" and type(Item.value) == "number"
						and Item.value > 0 and Item.value < math.huge
						and (Cat == "All" or Item.category == Cat or ValueNorm(Item.categorySlug) == ValueNorm(Cat)) then N += 1 end
				end
				Btn.Text = `{Cat} ({N})`
			end
		end
	end
end
local ValueRenderGen = 0
local function ValueRender()
	ValueRenderGen += 1
	UpdateValueCatCounts()
	const RenderGen = ValueRenderGen
	for _, Child in ipairs(ValueList:GetChildren()) do
		if Child:IsA("Frame") then Child:Destroy() end
	end
	if not ValueItems then return end
	const Query = string.gsub(string.lower(ValueSearch.Text or ""), "^%s*(.-)%s*$", "%1")
	const QueryNorm = ValueNorm(Query)
	-- Rank exact name, then name starts with the search, then a word
	-- starts with it, then name contains it, then category contains
	-- it. Exact/prefix first so the 60-row cap can never bury the
	-- item the player typed. No search keeps API order.
	const Matches = {}
	for Index, Item in ipairs(ValueItems) do
		-- Unknown/invalid is never a price: zero, negative, NaN and
		-- infinite values are skipped, never rendered as 0 stars.
		if type(Item) ~= "table" or type(Item.name) ~= "string" or Item.name == "" or type(Item.value) ~= "number"
			or Item.value <= 0 or Item.value >= math.huge or Item.value ~= Item.value then continue end
		if ValueCat ~= "All" and Item.category ~= ValueCat and ValueNorm(Item.categorySlug) ~= ValueNorm(ValueCat) then continue end
		local Score = 0
		if Query ~= "" then
			const NameNorm = ValueNorm(Item.name)
			const NameLower = string.lower(Item.name)
			const CatLower = string.lower(tostring(Item.category or ""))
			-- Singular fallback: "stickers" / "poppers" still find the
			-- singular item names the API actually carries.
			const Singular = string.gsub(QueryNorm, "s$", "")
			if QueryNorm ~= "" and (NameNorm == QueryNorm or NameNorm == Singular) then Score = 0
			elseif QueryNorm ~= "" and string.sub(NameNorm, 1, #QueryNorm) == QueryNorm then Score = 1
			elseif string.find(" " .. NameLower, " " .. Query, 1, true) then Score = 2
			elseif string.find(NameLower, Query, 1, true)
				or (Singular ~= "" and Singular ~= QueryNorm and string.find(NameNorm, Singular, 1, true)) then Score = 3
			elseif string.find(CatLower, Query, 1, true) then Score = 4
			else
				-- Any-order words: "popper tide" finds Tide Popper.
				-- Every typed word must hit the name or category.
				local Words, AllHit = 0, true
				for Word in string.gmatch(Query, "%S+") do
					Words += 1
					const WNorm = ValueNorm(Word)
					const WSing = string.gsub(WNorm, "s$", "")
					if WNorm == "" or not (string.find(NameNorm, WNorm, 1, true) or string.find(NameNorm, WSing, 1, true)
						or string.find(ValueNorm(Item.category), WNorm, 1, true)) then AllHit = false break end
				end
				if Words > 1 and AllHit then Score = 5 else continue end
			end
		end
		table.insert(Matches, { Item = Item, Score = Score, Index = Index })
	end
	table.sort(Matches, function(A, B)
		if A.Score ~= B.Score then return A.Score < B.Score end
		if Query ~= "" then return string.lower(A.Item.name) < string.lower(B.Item.name) end
		return A.Index < B.Index
	end)
	local Count = 0
	const ValueRowImages = {}
	for _, Match in ipairs(Matches) do
		const Item = Match.Item
		Count += 1
		if Count > 60 then break end
		const Row = Instance.new("Frame")
		Row.LayoutOrder = Count
		Row.Size = UDim2.new(1, -8, 0, 64)
		Row.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		Row.ZIndex = 1003
		Row.Parent = ValueList
		Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8)
		const Stroke = Instance.new("UIStroke")
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Color = AccentColor
		Stroke.Thickness = 1
		Stroke.Parent = Row
		const Tile = Instance.new("Frame")
		Tile.Size = UDim2.fromOffset(48, 48)
		Tile.Position = UDim2.fromOffset(4, 8)
		Tile.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
		Tile.BorderSizePixel = 0
		Tile.ZIndex = 1004
		Tile.Parent = Row
		Instance.new("UICorner", Tile).CornerRadius = UDim.new(0, 6)
		const TileStroke = Instance.new("UIStroke")
		TileStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		TileStroke.Color = Color3.fromRGB(58, 58, 60)
		TileStroke.Thickness = 1
		TileStroke.Parent = Tile
		const Img = Instance.new("ImageLabel")
		Img.Size = UDim2.fromScale(1, 1)
		Img.BackgroundTransparency = 1
		Img.ScaleType = Enum.ScaleType.Fit
		Img.ZIndex = 1005
		Img.Parent = Tile
		const Found, ExactPic = ValueImage(Item)
		Img.Image = NormalizeImage(Found)
		table.insert(ValueRowImages, { Img = Img, Item = Item })
		const NameLabel = Instance.new("TextLabel")
		NameLabel.Size = UDim2.new(1, -64, 0, 16)
		NameLabel.Position = UDim2.fromOffset(58, 6)
		NameLabel.BackgroundTransparency = 1
		NameLabel.TextColor3 = Color3.new(1, 1, 1)
		NameLabel.Font = Enum.Font.GothamBold
		NameLabel.TextSize = 12
		NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		NameLabel.TextXAlignment = Enum.TextXAlignment.Left
		NameLabel.ZIndex = 1004
		NameLabel.Text = Item.name
		NameLabel.Parent = Row
		const Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -64, 0, 38)
		Label.Position = UDim2.fromOffset(58, 24)
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Color3.fromRGB(200, 200, 200)
		Label.Font = Enum.Font.GothamMedium
		Label.TextSize = 11
		Label.TextWrapped = true
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextYAlignment = Enum.TextYAlignment.Top
		Label.ZIndex = 1004
		local Low = if type(Item.valueLow) == "number" and Item.valueLow > 0 and Item.valueLow < math.huge then Item.valueLow else Item.value
		local High = if type(Item.valueHigh) == "number" and Item.valueHigh > 0 and Item.valueHigh < math.huge then Item.valueHigh else Item.value
		if Low > High then Low, High = High, Low end
		const Demand = DemandText(Item.demand) or "Demand: unknown"
		const PicNote = if ExactPic then "" else `  (pic: {tostring(Item.category or "category")} example, not exact)`
		Label.Text = `{Item.value} stars ({Low}-{High})  {Demand}{if Item.categorySlug == "beequips" or Item.category == "Beequips" then "  Estimate - depends on roll" else ""}{PicNote}`
		Label.Parent = Row
	end
	if Count == 0 then
		ValueHelp.Text = "No values found. Try another search. Unknown is never 0."
	elseif ValueHelp.Text == "No values found. Try another search. Unknown is never 0." then
		const AgeText = ValueCacheAge()
		ValueHelp.Text = `Loaded {#ValueItems} values (cached {AgeText}). Estimate only. Bees/eggs = scam. Never auto-accept.`
	end
	-- Preload + IsLoaded retry: a set-but-not-loaded image must not stay
	-- blank; re-resolve rows whose game data loaded late, up to ~10s.
	task.spawn(function()
		const Imgs = {}
		for _, RowImg in ipairs(ValueRowImages) do table.insert(Imgs, RowImg.Img) end
		PreloadImages(Imgs)
		for _ = 1, 5 do
			if RenderGen ~= ValueRenderGen then break end -- newer render owns the rows
			local Pending = false
			for _, RowImg in ipairs(ValueRowImages) do
				if RowImg.Img.Parent and (RowImg.Img.Image == "" or not RowImg.Img.IsLoaded) then
					Pending = true
					const Again = ValueImage(RowImg.Item)
					-- Normalize: raw bare ids here blanked the row forever.
					if Again and Again ~= "" then RowImg.Img.Image = NormalizeImage(Again) end
				end
			end
			if not Pending then break end
			task.wait(2)
			PreloadImages(Imgs)
		end
	end)
end
getgenv().AtlasValueRender = ValueRender
table.insert(AccentHooks, function()
	for _, List in ipairs({ ValueList, ValueTradeItems }) do
		for _, Row in ipairs(List:GetChildren()) do
			const S = Row:IsA("Frame") and Row:FindFirstChildOfClass("UIStroke")
			if S then S.Color = AccentColor end
		end
	end
end)
-- Trade GUI self-check + totals (beta, read-only). The game trade window
-- layout is NOT dump-proven yet (TradeLayer was empty with no trade), so
-- this scans descendants safely and bounded, parses only what it can
-- match to real API/sticker names or sticker pictures, and shows a
-- screenshot-able debug line. Totals come ONLY from parsed items matched
-- to the values API. Anything parsed but unmatched, any unmatched offer
-- picture, or values not loaded = UNKNOWN verdict, never counted as 0.
-- Beequip values are estimates (the roll matters). Never auto-accept:
-- nothing here clicks, fires, or touches Accept/Cancel.
local TradeApiCacheFor, TradeApiIndex = nil, nil
local function TradeApi()
	if not ValueItems then return nil end
	if TradeApiCacheFor == ValueItems and TradeApiIndex then return TradeApiIndex end
	const Index = {}
	for _, Item in ipairs(ValueItems) do
		if type(Item) == "table" and type(Item.name) == "string" then
			const Key = ValueNorm(Item.name)
			Index[Key] = Index[Key] or {}
			table.insert(Index[Key], Item)
		end
	end
	TradeApiCacheFor, TradeApiIndex = ValueItems, Index
	return Index
end
local function TradeMatchApi(Name, Hint)
	const Index = TradeApi()
	if not Index or type(Name) ~= "string" then return nil end
	const Base = ValueNorm(Name)
	const Singular = string.gsub(Base, "s$", "")
	const Variants = { Base, Base .. "sticker", string.gsub(Base, "sticker$", ""), string.gsub(Base, "voucher$", ""), Base .. "voucher", string.gsub(Base, "skin$", ""), Base .. "skin", Singular, Singular .. "sticker", Singular .. "voucher", Singular .. "skin" }
	for _, Key in ipairs(Variants) do
		const List = Index[Key]
		if List and #List > 0 then
			if Hint then
				for _, Item in ipairs(List) do
					if Item.categorySlug == Hint then return Item end
				end
			end
			-- Same name in two categories with no hint: ambiguous, so
			-- unknown beats guessing the wrong price.
			if #List == 1 then return List[1] end
			return nil
		end
	end
	return nil
end
local TradeImgCacheFor, TradeImgCacheCount, TradeImgIndex = nil, -1, nil
local function TradeImageName(Image)
	if type(Image) ~= "string" or Image == "" then return nil end
	GearImage("Tide Popper") -- lazy-load sticker types, same path as rows
	const Types = Shared.GetStickerTypes()
	if type(Types) ~= "table" or next(Types) == nil then return nil end
	local Count = 0
	for _ in pairs(Types) do Count += 1 end
	if TradeImgCacheFor ~= Types or TradeImgCacheCount ~= Count or not TradeImgIndex then
		const Map = {}
		for Name, Entry in pairs(Types) do
			if type(Entry) == "table" and type(Entry.Image) == "string" then
				const Id = string.match(NormalizeImage(Entry.Image), "(%d%d%d%d+)")
				-- One picture shared by two stickers cannot name an item.
				if Id then
					if Map[Id] and Map[Id].Name ~= Name then Map[Id] = false
					else Map[Id] = { Name = Name, Image = Entry.Image } end
				end
			end
		end
		TradeImgCacheFor, TradeImgCacheCount, TradeImgIndex = Types, Count, Map
	end
	const Id = string.match(NormalizeImage(Image), "(%d%d%d%d+)")
	const Hit = Id and TradeImgIndex[Id]
	if type(Hit) ~= "table" then return nil end
	return Hit.Name, Hit.Image
end
local function TradeSettings()
	local State = {}
	pcall(function() if type(a) == "table" and a.h then State = a.h().State or {} end end)
	return {
		Enabled = State.auto_value_enabled == true or State.auto_value == true,
		FairPct = math.clamp(tonumber(State.auto_value_fair_percent) or tonumber(State.auto_value_threshold) or 5, 0, 50),
	}
end
local CachedTradeLayer = nil
local function FindTradeLayer()
	-- Cache: FindFirstDescendant scans all of PlayerGui, and the trade
	-- loop runs every 1s. A replaced layer has no Parent, so re-find.
	if CachedTradeLayer and CachedTradeLayer.Parent then return CachedTradeLayer end
	local Layer = nil
	pcall(function()
		const Pg = LocalPlayer:FindFirstChild("PlayerGui")
		const Sg = Pg and Pg:FindFirstChild("ScreenGui")
		Layer = Sg and Sg:FindFirstChild("TradeLayer")
		if not Layer and Pg then Layer = Pg:FindFirstDescendant("TradeLayer") end
	end)
	CachedTradeLayer = Layer
	return Layer
end
local function TradeSideOf(X, Y, Your, Them, AcceptY, Path)
	if string.find(Path, "tradable", 1, true) or string.find(Path, "inspector", 1, true) or string.find(Path, "inventory", 1, true) then return nil end
	-- Geometry bounds apply to path-named slots too: a stale slot below
	-- Accept is not part of the live offer.
	if Your and Y < Your.Y - 12 then return nil end
	if Your and AcceptY and Y > AcceptY + 14 then return nil end
	if string.find(Path, "youroffer", 1, true) then return "You" end
	if string.find(Path, "theiroffer", 1, true) or string.find(Path, "otheroffer", 1, true) or string.find(Path, "partneroffer", 1, true) then return "Them" end
	if not Your then return nil end
	if Them then
		return if X < (Your.X + Them.X) / 2 then "You" else "Them"
	end
	-- One header only: near column is yours, far right is theirs, but the
	-- verdict stays UNKNOWN until both headers are readable.
	return if X < Your.X + 170 then "You" else "Them"
end
local function ScanTrade()
	const Layer = FindTradeLayer()
	if not Layer then return nil end
	if Layer:IsA("GuiObject") and not Layer.Visible then return nil end
	-- Bounded DFS (same preorder as GetDescendants, capped at 800
	-- visited): GetDescendants built the whole array first, so the
	-- 800 cap never bounded the allocation on a huge trade layer.
	const Desc = {}
	pcall(function()
		const Stack = {}
		const Kids = Layer:GetChildren()
		for I = #Kids, 1, -1 do table.insert(Stack, Kids[I]) end
		while #Stack > 0 and #Desc < 800 do
			const Obj = table.remove(Stack)
			table.insert(Desc, Obj)
			const Sub = Obj:GetChildren()
			for I = #Sub, 1, -1 do table.insert(Stack, Sub[I]) end
		end
	end)
	if #Desc == 0 then return nil end
	const Records, Sample = {}, {}
	local VisCount, TxtCount, ImgCount = 0, 0, 0
	for I, Obj in ipairs(Desc) do
		if I > 800 then break end -- bounded scan, never stall the client
		pcall(function()
			if not Obj:IsA("GuiObject") then return end
			-- Visible chain: own Visible plus every GuiObject ancestor
			-- up to the layer (a hidden parent hides the slot too).
			local Node, Shown = Obj, true
			while Node and Node ~= Layer do
				if Node:IsA("GuiObject") and not Node.Visible then Shown = false break end
				Node = Node.Parent
			end
			if not Shown then return end
			const Pos, Size = Obj.AbsolutePosition, Obj.AbsoluteSize
			if Size.X <= 0 or Size.Y <= 0 then return end
			const Rec = {
				Class = Obj.ClassName, Name = Obj.Name,
				X = Pos.X + Size.X / 2, Y = Pos.Y + Size.Y / 2,
				W = Size.X, H = Size.Y, Path = "",
			}
			local Depth, Up = 0, Obj
			while Up and Up ~= Layer and Depth < 8 do
				Rec.Path = ValueNorm(Up.Name) .. "/" .. Rec.Path
				Up = Up.Parent
				Depth += 1
			end
			if Obj:IsA("TextLabel") or Obj:IsA("TextButton") or Obj:IsA("TextBox") then
				Rec.Text = Obj.Text
				if Rec.Text ~= "" then TxtCount += 1 end
			end
			if Obj:IsA("ImageLabel") or Obj:IsA("ImageButton") then
				Rec.Image = Obj.Image
				if Rec.Image ~= "" then ImgCount += 1 end
			end
			pcall(function()
				local Attrs = Obj:GetAttributes()
				local N = 0
				for K, V in pairs(Attrs) do
					N += 1
					if N > 12 then break end
					const Lk = string.lower(K)
					if type(V) == "string" and (string.find(Lk, "item", 1, true) or string.find(Lk, "sticker", 1, true) or string.find(Lk, "beequip", 1, true) or string.find(Lk, "type", 1, true) or string.find(Lk, "name", 1, true)) then
						Rec.Attr = V
					end
				end
			end)
			VisCount += 1
			table.insert(Records, Rec)
		end)
	end
	if VisCount == 0 then return nil end
	local Your, Them, AcceptY = nil, nil, nil
	const Excl = {}
	for _, Rec in ipairs(Records) do
		const T = ValueNorm(Rec.Text)
		if T == "youroffer" or T == "myoffer" or T == "youoffer" then Your = Rec
		elseif T == "theiroffer" or T == "otheroffer" or T == "partneroffer" then Them = Them or Rec
		elseif string.find(T, "offer", 1, true) and #T <= 32 then Them = Them or Rec
		elseif T == "yourtradables" or T == "tradables" or T == "iteminspector" or T == "inspector" then table.insert(Excl, Rec)
		elseif T == "accept" then AcceptY = Rec.Y end
		if #Sample < 6 and (string.find(T, "offer", 1, true) or string.find(T, "tradable", 1, true) or string.find(T, "inspector", 1, true) or T == "accept" or T == "cancel" or string.find(T, "processing", 1, true)) then
			table.insert(Sample, `{Rec.Class}:{string.sub(Rec.Name, 1, 18)}='{string.sub(tostring(Rec.Text), 1, 24)}'`)
		end
	end
	-- No offer headers and no Accept: tradables/inspector alone is not a
	-- live trade, so the box stays closed.
	if not Your and not Them and not AcceptY then return nil end
	const function Excluded(X, Y)
		for _, E in ipairs(Excl) do
			const Half = math.min(190, math.max(90, (E.W or 0) / 2 + 24))
			if Y >= E.Y - 6 and math.abs(X - E.X) < Half then return true end
		end
		return false
	end
	const StickerNames = StickerIndex()
	const Cands, QtyTexts = {}, {}
	for _, Rec in ipairs(Records) do
		const Side = TradeSideOf(Rec.X, Rec.Y, Your, Them, AcceptY, Rec.Path)
		if Side and not Excluded(Rec.X, Rec.Y) then
			const Hint = if string.find(Rec.Path, "beequip", 1, true) then "beequips" else nil
			local Name, Api, Image = nil, nil, Rec.Image
			for _, Raw in ipairs({ Rec.Text, Rec.Attr, Rec.Name }) do
				if type(Raw) == "string" and #Raw >= 4 and #Raw <= 48 then
					const Hit = TradeMatchApi(Raw, Hint)
					if Hit then Name, Api = Hit.name, Hit break end
					if StickerNames and StickerNames[ValueNorm(Raw)] then Name = Raw break end
				end
			end
			if not Name and Rec.Image then
				const ImgName, ImgPic = TradeImageName(Rec.Image)
				if ImgName then
					Name = ImgName
					Api = TradeMatchApi(ImgName, Hint)
					if Api then Name = Api.name end
					Image = Image or ImgPic
				end
			end
			if Name then
				table.insert(Cands, { Name = Name, Api = Api, Image = Image, Side = Side, X = Rec.X, Y = Rec.Y, Qty = 1 })
			elseif Rec.Text then
				const Q = string.match(ValueNorm(Rec.Text), "^x(%d+)$") or string.match(ValueNorm(Rec.Text), "^(%d+)x$")
				if Q then table.insert(QtyTexts, { Qty = math.clamp(tonumber(Q) or 1, 1, 99), Side = Side, X = Rec.X, Y = Rec.Y }) end
			end
		end
	end
	-- One slot can report the same item as text + picture + name: cluster
	-- same-side same-name hits within a slot's width into one item.
	const Items = {}
	for _, Cand in ipairs(Cands) do
		local Merged = false
		for _, Item in ipairs(Items) do
			if Item.Side == Cand.Side and ValueNorm(Item.Name) == ValueNorm(Cand.Name) and math.abs(Item.X - Cand.X) < 46 and math.abs(Item.Y - Cand.Y) < 46 then
				Item.Api = Item.Api or Cand.Api
				Item.Image = Item.Image or Cand.Image
				Merged = true
				break
			end
		end
		if not Merged then table.insert(Items, Cand) end
	end
	for _, Q in ipairs(QtyTexts) do
		local Best, BestD = nil, 56
		for _, Item in ipairs(Items) do
			if Item.Side == Q.Side then
				const D = math.abs(Item.X - Q.X) + math.abs(Item.Y - Q.Y)
				if D < BestD then Best, BestD = Item, D end
			end
		end
		if Best then Best.Qty = math.max(Best.Qty, Q.Qty) end
	end
	-- Offer pictures that matched nothing are unknown items, not zero.
	local UnknownPics = { You = 0, Them = 0 }
	const UnknownPicItems = {}
	const PicUse = {}
	for _, Rec in ipairs(Records) do
		if Rec.Image and Rec.Image ~= "" then PicUse[Rec.Image] = (PicUse[Rec.Image] or 0) + 1 end
	end
	for _, Rec in ipairs(Records) do
		if Rec.Image and Rec.Image ~= "" and Rec.W >= 28 and Rec.W <= 140 and Rec.H >= 28 and Rec.H <= 140 and math.abs(Rec.W - Rec.H) <= 24 then
			const Side = TradeSideOf(Rec.X, Rec.Y, Your, Them, AcceptY, Rec.Path)
			const Divider = if Your and Them then math.abs(Rec.X - (Your.X + Them.X) / 2) < 42 else false
			const Art = string.find(Rec.Path, "arrow", 1, true) or string.find(Rec.Path, "processing", 1, true) or string.find(Rec.Path, "swap", 1, true)
			if Side and not Divider and not Art and (PicUse[Rec.Image] or 0) < 4 and not Excluded(Rec.X, Rec.Y) and not TradeImageName(Rec.Image) then
				local NearItem = false
				for _, Item in ipairs(Items) do
					if Item.Side == Side and math.abs(Item.X - Rec.X) < 46 and math.abs(Item.Y - Rec.Y) < 46 then NearItem = true break end
				end
				if not NearItem then
				local Dup = false
				for _, U in ipairs(UnknownPicItems) do
					if U.Side == Side and math.abs(U.X - Rec.X) < 46 and math.abs(U.Y - Rec.Y) < 46 then Dup = true break end
				end
				if not Dup then
					UnknownPics[Side] += 1
					table.insert(UnknownPicItems, { Side = Side, Image = Rec.Image, X = Rec.X, Y = Rec.Y })
				end
			end
			end
		end
	end
	const UnknownTextItems = {}
	const UiWords = { processing = true, accept = true, cancel = true, confirm = true, decline = true, ready = true, waiting = true, trade = true, offer = true, cosmetics = true, beequips = true, close = true, done = true }
	for _, Rec in ipairs(Records) do
		const Raw = Rec.Text
		if type(Raw) == "string" and #Raw >= 4 and #Raw <= 48 and string.find(Raw, "%a") then
			const Norm = ValueNorm(Raw)
			const Side = TradeSideOf(Rec.X, Rec.Y, Your, Them, AcceptY, Rec.Path)
			if Side and not Excluded(Rec.X, Rec.Y) and not UiWords[Norm]
				and not string.find(Norm, "offer", 1, true) and not string.find(Norm, "tradable", 1, true)
				and not string.find(Norm, "inspector", 1, true)
				and not string.match(Norm, "^x%d+$") and not string.match(Norm, "^%d+x$")
				and not TradeMatchApi(Raw, if string.find(Rec.Path, "beequip", 1, true) then "beequips" else nil)
				and not (StickerNames and StickerNames[Norm]) then
				local NearSlot = false
				for _, Item in ipairs(Items) do
					if Item.Side == Side and math.abs(Item.X - Rec.X) < 46 and math.abs(Item.Y - Rec.Y) < 46 then NearSlot = true break end
				end
				if not NearSlot then
					for _, Pic in ipairs(Records) do
						if Pic.Image and Pic.Image ~= "" and TradeSideOf(Pic.X, Pic.Y, Your, Them, AcceptY, Pic.Path) == Side
							and math.abs(Pic.X - Rec.X) < 46 and math.abs(Pic.Y - Rec.Y) < 46 then NearSlot = true break end
					end
				end
				if not NearSlot then
					local Dup = false
					for _, U in ipairs(UnknownTextItems) do
						if U.Side == Side and ValueNorm(U.Name) == Norm and math.abs(U.X - Rec.X) < 46 and math.abs(U.Y - Rec.Y) < 46 then Dup = true break end
					end
					if not Dup then table.insert(UnknownTextItems, { Side = Side, Name = Raw, X = Rec.X, Y = Rec.Y }) end
				end
			end
		end
	end
	const Totals = { You = 0, Them = 0, YouLow = 0, YouHigh = 0, ThemLow = 0, ThemHigh = 0, Unknown = 0, Beequip = false }
	for _, Item in ipairs(Items) do
		if Item.Api and type(Item.Api.value) == "number" then
			const Q = Item.Qty or 1
			Totals[Item.Side] += Item.Api.value * Q
			Totals[Item.Side .. "Low"] += (if type(Item.Api.valueLow) == "number" then Item.Api.valueLow else Item.Api.value) * Q
			Totals[Item.Side .. "High"] += (if type(Item.Api.valueHigh) == "number" then Item.Api.valueHigh else Item.Api.value) * Q
			if Item.Api.categorySlug == "beequips" then Totals.Beequip = true end
		else
			Totals.Unknown += 1
		end
	end
	Totals.Unknown += UnknownPics.You + UnknownPics.Them + #UnknownTextItems
	local Yours, Theirs = 0, 0
	for _, Item in ipairs(Items) do
		if Item.Side == "You" then Yours += 1 else Theirs += 1 end
	end
	const Debug = string.sub(`debug beta: kids={#Layer:GetChildren()} desc={#Desc} vis={VisCount} txt={TxtCount} img={ImgCount} hdrY={if Your then 1 else 0} hdrT={if Them then 1 else 0} parsed={Yours}/{Theirs} unk={Totals.Unknown} api={if ValueItems then #ValueItems else 0} sample:{table.concat(Sample, " ")}`, 1, 160)
	return { Items = Items, Totals = Totals, Your = Your ~= nil, Them = Them ~= nil, Debug = Debug, UnknownPics = UnknownPics, UnknownPicItems = UnknownPicItems, UnknownTextItems = UnknownTextItems }
end
local TradeSig = ""
local function RenderTrade(Result)
	LayoutValueTrade(true)
	if ValueTradeDebug.Text ~= Result.Debug then ValueTradeDebug.Text = Result.Debug end
	const T = Result.Totals
	const FairPct = TradeSettings().FairPct
	local Verdict, TotalsLine
	if #Result.Items == 0 and T.Unknown == 0 then
		Verdict = "Trade items not readable - screenshot debug"
		TotalsLine = "Trade found, no offer items read. Never auto-accepts."
	elseif not Result.Your or not Result.Them then
		Verdict = "UNKNOWN - one side not readable"
		TotalsLine = `Known: you give {T.You} stars | you get {T.Them} stars. Screenshot debug.`
	elseif T.Unknown > 0 or not ValueItems then
		Verdict = "UNKNOWN - check manually"
		TotalsLine = `Known: you give {T.You} | you get {T.Them} + {T.Unknown} unknown (never 0).`
	else
		const Diff = T.Them - T.You
		const Base = math.max(T.You, T.Them, 1)
		const Pct = string.format("%.1f", math.abs(Diff) / Base * 100)
		-- Ranges decide clear win/loss: point values inside overlapping
		-- low-high ranges are CLOSE, never a promised win/loss. With no
		-- range data Low=High=value, so this matches the old verdict.
		if math.abs(Diff) <= Base * FairPct / 100 then
			Verdict = `FAIR - within {FairPct}% fair band ({Pct}% apart)`
		elseif Diff > 0 and T.ThemLow > T.YouHigh then
			Verdict = `WINNING +{Diff} stars (+{Pct}%)`
		elseif Diff < 0 and T.ThemHigh < T.YouLow then
			Verdict = `LOSING {Diff} stars ({Pct}%)`
		else
			Verdict = `CLOSE {if Diff > 0 then "+" else ""}{Diff} stars - ranges overlap`
		end
		const AgeText, Stale = ValueCacheAge()
		TotalsLine = `Give {T.You} ({T.YouLow}-{T.YouHigh}) | Get {T.Them} ({T.ThemLow}-{T.ThemHigh}){if Stale then "  Stale - Refresh" else ""}{if T.Beequip then "  Beequip est." else ""}`
	end
	if ValueTradeVerdict.Text ~= Verdict then ValueTradeVerdict.Text = Verdict end
	if ValueTradeTotals.Text ~= TotalsLine then ValueTradeTotals.Text = TotalsLine end
	const Parts = {}
	for _, Item in ipairs(Result.Items) do table.insert(Parts, Item.Side .. ":" .. Item.Name .. "x" .. (Item.Qty or 1)) end
	for _, Item in ipairs(Result.UnknownPicItems or {}) do table.insert(Parts, Item.Side .. ":pic:" .. tostring(Item.Image)) end
	for _, Item in ipairs(Result.UnknownTextItems or {}) do table.insert(Parts, Item.Side .. ":txt:" .. Item.Name) end
	table.sort(Parts)
	const Sig = table.concat(Parts, "|") .. "#" .. T.Unknown .. "#" .. tostring(ValueItems ~= nil) .. "#" .. tostring(getgenv().AtlasValueLoadedAt)
	if Sig == TradeSig then return end
	TradeSig = Sig
	for _, Child in ipairs(ValueTradeItems:GetChildren()) do
		if Child:IsA("Frame") then Child:Destroy() end
	end
	const Ordered = {}
	for _, Item in ipairs(Result.Items) do if Item.Side == "You" then table.insert(Ordered, Item) end end
	for _, Item in ipairs(Result.Items) do if Item.Side == "Them" then table.insert(Ordered, Item) end end
	for I, Item in ipairs(Ordered) do
		const Row = Instance.new("Frame")
		Row.LayoutOrder = I
		Row.Size = UDim2.new(1, -8, 0, 44)
		Row.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		Row.ZIndex = 1004
		Row.Parent = ValueTradeItems
		Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 6)
		const Stroke = Instance.new("UIStroke")
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Color = AccentColor
		Stroke.Thickness = if Item.Api then 1 else 2
		Stroke.Parent = Row
		const Tile = Instance.new("Frame")
		Tile.Size = UDim2.fromOffset(36, 36)
		Tile.Position = UDim2.fromOffset(4, 4)
		Tile.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
		Tile.BorderSizePixel = 0
		Tile.ZIndex = 1005
		Tile.Parent = Row
		Instance.new("UICorner", Tile).CornerRadius = UDim.new(0, 6)
		const TileStroke = Instance.new("UIStroke")
		TileStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		TileStroke.Color = Color3.fromRGB(58, 58, 60)
		TileStroke.Thickness = 1
		TileStroke.Parent = Tile
		const Img = Instance.new("ImageLabel")
		Img.Size = UDim2.fromScale(1, 1)
		Img.BackgroundTransparency = 1
		Img.ScaleType = Enum.ScaleType.Fit
		Img.ZIndex = 1006
		Img.Parent = Tile
		local Pic = Item.Image
		if (not Pic or Pic == "") and Item.Api then Pic = ValueImage(Item.Api) end
		if (not Pic or Pic == "") then Pic = StickerImageFor(Item.Name) end
		Img.Image = NormalizeImage(Pic)
		if Img.Image ~= "" and not Img.IsLoaded then PreloadImages({ Img }) end
		const Q = Item.Qty or 1
		const NameLabel = Instance.new("TextLabel")
		NameLabel.Size = UDim2.new(1, -50, 0, 16)
		NameLabel.Position = UDim2.fromOffset(46, 3)
		NameLabel.BackgroundTransparency = 1
		NameLabel.TextColor3 = Color3.new(1, 1, 1)
		NameLabel.Font = Enum.Font.GothamBold
		NameLabel.TextSize = 12
		NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		NameLabel.TextXAlignment = Enum.TextXAlignment.Left
		NameLabel.ZIndex = 1005
		NameLabel.Text = `{if Item.Side == "You" then "YOU GIVE" else "YOU GET"}: {Item.Name}{if Q > 1 then " x" .. Q else ""}`
		NameLabel.Parent = Row
		const Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -50, 0, 21)
		Label.Position = UDim2.fromOffset(46, 20)
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Color3.fromRGB(200, 200, 200)
		Label.Font = Enum.Font.GothamMedium
		Label.TextSize = 11
		Label.TextWrapped = true
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextYAlignment = Enum.TextYAlignment.Top
		Label.ZIndex = 1005
		if Item.Api and type(Item.Api.value) == "number" then
			const Low = if type(Item.Api.valueLow) == "number" then Item.Api.valueLow else Item.Api.value
			const High = if type(Item.Api.valueHigh) == "number" then Item.Api.valueHigh else Item.Api.value
			const Demand = DemandText(Item.Api.demand) or "Demand: unknown"
			Label.Text = `{Item.Api.value * Q} stars ({Low * Q}-{High * Q})  {Demand}{if Item.Api.categorySlug == "beequips" then "  Estimate" else ""}`
		else
			Label.Text = "Unknown value (never 0)  Demand: unknown"
		end
		Label.Parent = Row
	end
	const UnknownRows = Result.UnknownPicItems or {}
	for U, Item in ipairs(UnknownRows) do
		if U > 12 then break end
		const Row = Instance.new("Frame")
		Row.LayoutOrder = #Ordered + U
		Row.Size = UDim2.new(1, -8, 0, 44)
		Row.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		Row.ZIndex = 1004
		Row.Parent = ValueTradeItems
		Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 6)
		const Stroke = Instance.new("UIStroke")
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Color = AccentColor
		Stroke.Thickness = 2
		Stroke.Parent = Row
		const Tile = Instance.new("Frame")
		Tile.Size = UDim2.fromOffset(36, 36)
		Tile.Position = UDim2.fromOffset(4, 4)
		Tile.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
		Tile.BorderSizePixel = 0
		Tile.ZIndex = 1005
		Tile.Parent = Row
		Instance.new("UICorner", Tile).CornerRadius = UDim.new(0, 6)
		const Img = Instance.new("ImageLabel")
		Img.Size = UDim2.fromScale(1, 1)
		Img.BackgroundTransparency = 1
		Img.ScaleType = Enum.ScaleType.Fit
		Img.Image = NormalizeImage(Item.Image)
		Img.ZIndex = 1006
		Img.Parent = Tile
		if Img.Image ~= "" and not Img.IsLoaded then PreloadImages({ Img }) end
		const NameLabel = Instance.new("TextLabel")
		NameLabel.Size = UDim2.new(1, -50, 0, 16)
		NameLabel.Position = UDim2.fromOffset(46, 3)
		NameLabel.BackgroundTransparency = 1
		NameLabel.TextColor3 = Color3.new(1, 1, 1)
		NameLabel.Font = Enum.Font.GothamBold
		NameLabel.TextSize = 12
		NameLabel.TextXAlignment = Enum.TextXAlignment.Left
		NameLabel.ZIndex = 1005
		NameLabel.Text = `{if Item.Side == "You" then "YOU GIVE" else "YOU GET"}: unknown item`
		NameLabel.Parent = Row
		const Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -50, 0, 21)
		Label.Position = UDim2.fromOffset(46, 20)
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Color3.fromRGB(200, 200, 200)
		Label.Font = Enum.Font.GothamMedium
		Label.TextSize = 11
		Label.TextWrapped = true
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextYAlignment = Enum.TextYAlignment.Top
		Label.ZIndex = 1005
		Label.Text = "Unknown value (never 0)  Demand: unknown"
		Label.Parent = Row
	end
	const UnknownTextRows = Result.UnknownTextItems or {}
	for U, Item in ipairs(UnknownTextRows) do
		if U > 12 then break end
		const Row = Instance.new("Frame")
		Row.LayoutOrder = #Ordered + #UnknownRows + U
		Row.Size = UDim2.new(1, -8, 0, 44)
		Row.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
		Row.ZIndex = 1004
		Row.Parent = ValueTradeItems
		Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 6)
		const Stroke = Instance.new("UIStroke")
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Color = AccentColor
		Stroke.Thickness = 2
		Stroke.Parent = Row
		const Tile = Instance.new("Frame")
		Tile.Size = UDim2.fromOffset(36, 36)
		Tile.Position = UDim2.fromOffset(4, 4)
		Tile.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
		Tile.BorderSizePixel = 0
		Tile.ZIndex = 1005
		Tile.Parent = Row
		Instance.new("UICorner", Tile).CornerRadius = UDim.new(0, 6)
		const NameLabel = Instance.new("TextLabel")
		NameLabel.Size = UDim2.new(1, -50, 0, 16)
		NameLabel.Position = UDim2.fromOffset(46, 3)
		NameLabel.BackgroundTransparency = 1
		NameLabel.TextColor3 = Color3.new(1, 1, 1)
		NameLabel.Font = Enum.Font.GothamBold
		NameLabel.TextSize = 12
		NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		NameLabel.TextXAlignment = Enum.TextXAlignment.Left
		NameLabel.ZIndex = 1005
		NameLabel.Text = `{if Item.Side == "You" then "YOU GIVE" else "YOU GET"}: {Item.Name}`
		NameLabel.Parent = Row
		const Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -50, 0, 21)
		Label.Position = UDim2.fromOffset(46, 20)
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Color3.fromRGB(200, 200, 200)
		Label.Font = Enum.Font.GothamMedium
		Label.TextSize = 11
		Label.TextWrapped = true
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextYAlignment = Enum.TextYAlignment.Top
		Label.ZIndex = 1005
		Label.Text = "Unknown value (never 0)  Demand: unknown"
		Label.Parent = Row
	end
end
local function TradeCheck(AutoShow)
	const Ok, Result = pcall(ScanTrade)
	if not Ok then
		if ValuePanel.Visible then
			LayoutValueTrade(true)
			ValueTradeVerdict.Text = "trade items not readable yet - screenshot debug"
			ValueTradeDebug.Text = string.sub("debug beta: scan error " .. tostring(Result), 1, 160)
		end
		return false
	end
	if not Result then
		LayoutValueTrade(false)
		TradeSig = ""
		getgenv().AtlasValueTradeDismissed = false
		return false
	end
	if AutoShow and TradeSettings().Enabled and not ValuePanel.Visible and not getgenv().AtlasValueTradeDismissed then
		RefreshAccent()
		if typeof(getgenv().AtlasPanelPositions.Value) ~= "UDim2" then
			-- Beside the trade window on wide screens, draggable over it
			-- on phones; a dragged spot is remembered and never moved.
			ValuePanel.Position = ClampDragPosition(ValuePanel, UDim2.fromScale(0.84, 0.5))
		end
		ValuePanel.Visible = true
		ValueFetch(false)
	end
	if ValuePanel.Visible then RenderTrade(Result) end
	return true
end
getgenv().AtlasValueTradeScan = function() TradeCheck(false) end
task.spawn(function()
	while Session == getgenv().AtlasCombosSession do
		-- Only scan while it can matter: panel open, or Auto Value on so
		-- the panel can appear beside the trade. Bounded + read-only.
		if ValuePanel.Visible or TradeSettings().Enabled then
			TradeCheck(true)
		elseif getgenv().AtlasValueTradeDismissed then
			-- Cheap close check only (no scan): Done must stop reopening
			-- THIS trade, not every later trade if it closed while Auto
			-- was off and the panel was shut.
			const Layer = FindTradeLayer()
			if not Layer or (Layer:IsA("GuiObject") and not Layer.Visible) or #Layer:GetChildren() == 0 then
				getgenv().AtlasValueTradeDismissed = false
			end
		end
		task.wait(1)
	end
end)

local LastValueToggle = 0
getgenv().AtlasValueToggle = function(ForceRefresh)
	const Now = os.clock()
	if Now - LastValueToggle < 0.4 then return end
	LastValueToggle = Now
	-- Plaza gate only when toggle on and detection says elsewhere.
	local PlazaOnly = false
	pcall(function() if type(a) == "table" and a.h then PlazaOnly = a.h().State.auto_value_plaza_only == true end end)
	if PlazaOnly and not ValuePanel.Visible then
		local InPlaza = false
		pcall(function()
			const Tl = FindTradeLayer()
			if Tl and Tl.Visible and #Tl:GetChildren() > 0 then InPlaza = true end
		end)
		pcall(function()
			const Portal = workspace.Map.Ground.Campsite.TradeHubPortalPart
			const Root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if Portal and Root and (Portal.Position - Root.Position).Magnitude < 120 then InPlaza = true end
		end)
		if not InPlaza then
			pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Atlas Value", Text = "Only in Trading Plaza is on. Turn it off in Value tab to view anywhere.", Duration = 5 }) end)
			return
		end
	end
	RefreshAccent()
	ValuePanel.Visible = not ValuePanel.Visible
	if ValuePanel.Visible then
		if typeof(getgenv().AtlasPanelPositions.Value) ~= "UDim2" then
			task.defer(function() if ValuePanel.Parent then ValuePanel.Position = ClampDragPosition(ValuePanel, ValuePanel.Position) end end)
		end
		ValueFetch(ForceRefresh)
		TradeCheck(false)
	end
end
getgenv().AtlasValueRefresh = function()
	ValuePanel.Visible = true
	ValueFetch(true)
end
ValueRefresh.MouseButton1Click:Connect(function() ValueFetch(true) end)
local ValueSearchToken = 0
ValueSearch:GetPropertyChangedSignal("Text"):Connect(function()
	ValueSearchToken += 1
	const Token = ValueSearchToken
	task.delay(0.25, function()
		if Token == ValueSearchToken then ValueRender() end
	end)
end)
task.spawn(function()
	local HookedBtn = nil
	local Misses = 0
	while Session == getgenv().AtlasCombosSession do
		if HookedBtn and HookedBtn.Parent then
			Misses = 0
			task.wait(5)
			continue
		end
		HookedBtn = nil
		Misses += 1
		pcall(function()
			for _, Obj in ipairs(GuiParent:GetDescendants()) do
				if Obj:IsA("TextButton") and (Obj.Text == "Refresh Values" or Obj.Text == "View Values") and Obj:GetAttribute("AtlasValueHooked") ~= Session then
					Obj:SetAttribute("AtlasValueHooked", Session)
					HookedBtn = Obj
					const IsRefresh = Obj.Text == "Refresh Values"
					Obj.Activated:Connect(function()
						if Session ~= getgenv().AtlasCombosSession then return end
						if IsRefresh and getgenv().AtlasValueRefresh then getgenv().AtlasValueRefresh()
						elseif getgenv().AtlasValueToggle then getgenv().AtlasValueToggle() end
					end)
					break
				end
			end
		end)
		task.wait(if Misses > 12 then 30 else 5)
	end
end)
end
