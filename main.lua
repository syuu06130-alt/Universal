-- サービス定義
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

-- 既存のGUIがあれば削除 (多重起動防止)
for _, v in pairs(CoreGui:GetChildren()) do
	if v.Name == "Cloudscripts" then
		v:Destroy()
	end
end

-- --- UI作成ヘルパー関数 ---
local function Create(className, properties)
	local instance = Instance.new(className)
	for k, v in pairs(properties) do
		instance[k] = v
	end
	return instance
end

-- --- GUI構築 ---
local Cloudscripts = Create("ScreenGui", {
	Name = "Cloudscripts",
	Parent = CoreGui,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local Bckg = Create("Frame", {
	Name = "Bckg",
	Parent = Cloudscripts,
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.5, -- 背景を少し暗くする
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Visible = true, -- 最初は表示
})

local Main = Create("Frame", {
	Name = "Main",
	Parent = Bckg,
	BackgroundColor3 = Color3.fromRGB(37, 37, 37),
	Size = UDim2.new(0, 253, 0, 467),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1, -- アニメーション用に最初は透明
})

local UICorner = Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = Main })

local Title = Create("TextLabel", {
	Name = "Title",
	Parent = Main,
	BackgroundTransparency = 1,
	Position = UDim2.new(0.067, 0, 0.038, 0),
	Size = UDim2.new(0, 105, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "Cloud Scripts (K)",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTransparency = 1, -- アニメーション用に最初は透明
})

local ScrollingFrame = Create("ScrollingFrame", {
	Parent = Main,
	Active = true,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.new(0.043, 0, 0.105, 0),
	Size = UDim2.new(0, 230, 0, 410),
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = Color3.fromRGB(57, 57, 57),
	CanvasSize = UDim2.new(0, 0, 0, 0), -- 自動計算させる
})

local UIListLayout = Create("UIListLayout", {
	Parent = ScrollingFrame,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 10),
})

local UIPadding = Create("UIPadding", {
	Parent = ScrollingFrame,
	PaddingTop = UDim.new(0, 5),
	PaddingBottom = UDim.new(0, 5),
})

-- --- ドラッグ機能 (Draggableプロパティの代替) ---
local function MakeDraggable(frame)
	local dragging, dragInput, dragStart, startPos

	local function update(input)
		local delta = input.Position - dragStart
		local targetPos = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
		TweenService:Create(frame, TweenInfo.new(0.1), {Position = targetPos}):Play()
	end

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

MakeDraggable(Main)

-- --- キー入力による表示切り替え (UserInputService) ---
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == Enum.KeyCode.K then
		Bckg.Visible = not Bckg.Visible
	end
end)

-- --- オープニングアニメーション ---
local function PlayOpenAnimation()
	TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Title, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
end
PlayOpenAnimation()

-- --- ユーティリティ関数 ---
local function UpdateCanvasSize()
	local contentSize = UIListLayout.AbsoluteContentSize
	ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, contentSize.Y + 10)
end

local function ApplyStroke(instance, border)
	local stroke = Instance.new('UIStroke')
	stroke.Color = Color3.fromHex("#414141")
	stroke.ApplyStrokeMode = border and Enum.ApplyStrokeMode.Border or Enum.ApplyStrokeMode.Contextual
	stroke.Parent = instance
end

-- --- スクリプトカード作成テンプレート ---
local function CreateScriptCard(data)
	local CardMain = Create("Frame", {
		Name = "ScriptCard",
		Parent = ScrollingFrame,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 212, 0, 141),
	})

	local Image = Create("ImageLabel", {
		Name = "Thumbnail",
		Parent = CardMain,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		Image = ("https://www.roblox.com/asset-thumbnail/image?assetId=%s&width=768&height=432&format=png"):format(game.PlaceId)
	})
	ApplyStroke(Image, true)
	Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = Image })

	local Blur = Create("Frame", {
		Name = "Blur",
		Parent = Image,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.3,
		Size = UDim2.fromScale(1, 1),
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = Blur })

	local ViewLabel = Create("TextLabel", {
		Parent = Image,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.05, 0, 0.14, 0),
		Size = UDim2.new(0, 119, 0, 11),
		Font = Enum.Font.GothamBlack,
		Text = "VIEWS: " .. (data.views or 0),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 13,
		TextTransparency = 0.46,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local NameLabel = Create("TextLabel", {
		Parent = Image,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.05, 0, 0.22, 0),
		Size = UDim2.new(0.9, 0, 0.4, 0),
		Font = Enum.Font.GothamBlack,
		Text = "NAME: " .. (data.title or "Unknown"),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 13,
		TextTransparency = 0.46,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	})

	local ExecBtn = Create("TextButton", {
		Name = "Execute",
		Parent = Image,
		BackgroundColor3 = Color3.fromRGB(36, 36, 36),
		Position = UDim2.new(0.7, 0, 0.75, 0),
		Size = UDim2.new(0, 57, 0, 32),
		Font = Enum.Font.GothamSemibold,
		Text = "Execute",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 11,
		TextTransparency = 0.15,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = ExecBtn })
	ApplyStroke(ExecBtn, true)

	ExecBtn.MouseButton1Click:Connect(function()
		if data.script then
			-- loadstringを実行 (Executor環境でのみ動作)
			local success, err = pcall(function()
				loadstring(data.script)()
			end)
			if not success then
				warn("Script execution failed:", err)
			end
		end
	end)
end

-- --- APIからスクリプト取得 ---
task.spawn(function()
	local success, placeInfo = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	
	if not success then 
		warn("Failed to get game info")
		return 
	end

	local gameName = HttpService:UrlEncode(placeInfo.Name)
	-- ScriptBlox API
	local apiUrl = "https://www.scriptblox.com/api/script/search?q=" .. gameName .. "&mode=free"

	local apiSuccess, response = pcall(function()
		return game:HttpGetAsync(apiUrl) -- Executor環境独自の関数
	end)

	if apiSuccess then
		local decoded = HttpService:JSONDecode(response)
		
		-- ScriptBlox API構造の変更に対応 (result -> scripts)
		if decoded and decoded.result and decoded.result.scripts then
			for _, scriptData in pairs(decoded.result.scripts) do
				CreateScriptCard(scriptData)
			end
			UpdateCanvasSize()
		else
			print("No scripts found or API format changed.")
		end
	else
		warn("Failed to fetch scripts from ScriptBlox.")
	end
end)

print("Modernized CloudScripts Loaded!")
