local Version = "1.0.0"

local success, WindUI = pcall(function()
    return loadstring(game:HttpGet(
        "https://github.com/Footagesus/WindUI/releases/download/1.6.54/main.lua"
    ))()
end)

if not success then
    warn("Failed to load WindUI:", WindUI)
    return
end

local discord = "https://discord.gg/tJg2vfWEz6"

-- ── Services ──────────────────────────────────────────────────────────────────
local Players        = game:GetService("Players")
local HttpService    = game:GetService("HttpService")
local UIS            = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local Workspace      = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService   = game:GetService("TeleportService")
local Lighting          = game:GetService("Lighting")
local VirtualUser       = game:GetService("VirtualUser")
local Debris            = game:GetService("Debris")

local LP        = Players.LocalPlayer
local Camera    = workspace.CurrentCamera
local PlayerGui = LP:WaitForChild("PlayerGui")

-- ── Gradient helper ───────────────────────────────────────────────────────────
local function gradient(t)
    local r = ""
    local c = {
        Color3.fromRGB(120,220,255),
        Color3.fromRGB(70,180,255),
        Color3.fromRGB(0,140,255),
        Color3.fromRGB(0,100,255),
        Color3.fromRGB(80,120,255),
    }
    local clean = t:gsub("[^%w]", "")
    local len   = #clean
    local index = 1
    for i = 1, #t do
        local ch = t:sub(i,i)
        if ch:match("[%w]") then
            local x   = (index-1) / math.max(len-1,1)
            local pos  = x * (#c-1)
            local low  = math.clamp(math.floor(pos)+1,1,#c)
            local high = math.clamp(low+1,1,#c)
            local c1,c2 = c[low],c[high]
            local blend = pos % 1
            local rR = c1.R+(c2.R-c1.R)*blend
            local rG = c1.G+(c2.G-c1.G)*blend
            local rB = c1.B+(c2.B-c1.B)*blend
            r = r .. string.format(
                '<font color="rgb(%d,%d,%d)">%s</font>',
                math.floor(rR*255), math.floor(rG*255), math.floor(rB*255), ch
            )
            index = index+1
        else
            r = r .. ch
        end
    end
    return r
end

-- ══════════════════════════════════════════
--  LOADING SCREEN
-- ══════════════════════════════════════════
do
    local TS   = game:GetService("TweenService")
    local pGui = LP:WaitForChild("PlayerGui")

    local loadGui = Instance.new("ScreenGui")
    loadGui.Name           = "CashHubLoader"
    loadGui.ResetOnSpawn   = false
    loadGui.DisplayOrder   = 99999
    loadGui.IgnoreGuiInset = true
    loadGui.Parent         = pGui

    local overlay = Instance.new("Frame")
    overlay.Size                   = UDim2.new(1,0,1,0)
    overlay.BackgroundColor3       = Color3.fromRGB(0,0,0)
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel        = 0
    overlay.ZIndex                 = 1
    overlay.Parent                 = loadGui

    local card = Instance.new("Frame")
    card.Size                   = UDim2.new(0,340,0,110)
    card.AnchorPoint            = Vector2.new(0.5,0.5)
    card.Position               = UDim2.new(0.5,0,0.58,0)
    card.BackgroundColor3       = Color3.fromHex("#07101A")
    card.BackgroundTransparency = 1
    card.BorderSizePixel        = 0
    card.ZIndex                 = 2
    card.Parent                 = loadGui
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,14)

    local cardStroke = Instance.new("UIStroke")
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Thickness       = 2
    cardStroke.Transparency    = 1
    cardStroke.Parent          = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,    Color3.fromHex("#1B8FFF")),
        ColorSequenceKeypoint.new(0.33, Color3.fromHex("#78DCFF")),
        ColorSequenceKeypoint.new(0.66, Color3.fromHex("#CC44FF")),
        ColorSequenceKeypoint.new(1,    Color3.fromHex("#1B8FFF")),
    })
    strokeGrad.Rotation = 0
    strokeGrad.Parent   = cardStroke

    task.spawn(function()
        local a = 0
        while loadGui.Parent do
            a = (a+2) % 360
            strokeGrad.Rotation = a
            task.wait(0.03)
        end
    end)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size                    = UDim2.new(1,-20,0,28)
    titleLbl.Position                = UDim2.new(0,10,0,10)
    titleLbl.BackgroundTransparency  = 1
    titleLbl.Text                    = "❄  Cash Hub"
    titleLbl.TextColor3              = Color3.fromHex("#78DCFF")
    titleLbl.TextSize                = 16
    titleLbl.Font                    = Enum.Font.GothamBold
    titleLbl.TextXAlignment          = Enum.TextXAlignment.Left
    titleLbl.RichText                = true
    titleLbl.ZIndex                  = 3
    titleLbl.Parent                  = card

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size                   = UDim2.new(1,-20,0,18)
    statusLbl.Position               = UDim2.new(0,10,0,36)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text                   = "Starting..."
    statusLbl.TextColor3             = Color3.fromHex("#8ABBEA")
    statusLbl.TextSize               = 12
    statusLbl.Font                   = Enum.Font.Gotham
    statusLbl.TextXAlignment         = Enum.TextXAlignment.Left
    statusLbl.ZIndex                 = 3
    statusLbl.Parent                 = card

    local barTrack = Instance.new("Frame")
    barTrack.Size             = UDim2.new(1,-20,0,8)
    barTrack.Position         = UDim2.new(0,10,0,62)
    barTrack.BackgroundColor3 = Color3.fromHex("#0D1E2F")
    barTrack.BorderSizePixel  = 0
    barTrack.ZIndex           = 3
    barTrack.Parent           = card
    Instance.new("UICorner", barTrack).CornerRadius = UDim.new(1,0)

    local barFill = Instance.new("Frame")
    barFill.Size             = UDim2.new(0,0,1,0)
    barFill.BackgroundColor3 = Color3.fromHex("#1B8FFF")
    barFill.BorderSizePixel  = 0
    barFill.ZIndex           = 4
    barFill.Parent           = barTrack
    Instance.new("UICorner", barFill).CornerRadius = UDim.new(1,0)

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromHex("#1B8FFF")),
        ColorSequenceKeypoint.new(0.5, Color3.fromHex("#78DCFF")),
        ColorSequenceKeypoint.new(1,   Color3.fromHex("#CC44FF")),
    })
    fillGrad.Parent = barFill

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Size                   = UDim2.new(1,-20,0,18)
    pctLbl.Position               = UDim2.new(0,10,0,76)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Text                   = "0%"
    pctLbl.TextColor3             = Color3.fromHex("#78DCFF")
    pctLbl.TextSize               = 11
    pctLbl.Font                   = Enum.Font.GothamBold
    pctLbl.TextXAlignment         = Enum.TextXAlignment.Right
    pctLbl.ZIndex                 = 3
    pctLbl.Parent                 = card

    TS:Create(overlay,    TweenInfo.new(0.25,Enum.EasingStyle.Sine),                             {BackgroundTransparency=0.55}):Play()
    TS:Create(card,       TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),    {Position=UDim2.new(0.5,0,0.5,0),BackgroundTransparency=0}):Play()
    TS:Create(cardStroke, TweenInfo.new(0.35,Enum.EasingStyle.Sine),                             {Transparency=0}):Play()

    local function setProgress(pct, status, speed)
        local dur = speed or 0.3
        statusLbl.Text = status
        pctLbl.Text    = math.floor(pct*100).."%"
        TS:Create(barFill, TweenInfo.new(dur,Enum.EasingStyle.Sine,Enum.EasingDirection.Out), {
            Size = UDim2.new(math.clamp(pct,0,1),0,1,0)
        }):Play()
    end

    setProgress(0.08,"Connecting...",0.2)

    local pingStart = os.clock()
    local pingDone  = false
    local pingTime  = 1

    task.spawn(function()
        pcall(function()
            game:HttpGet("https://raw.githubusercontent.com/Zenn-vx/Synvextia-Hub-99-Nights/refs/heads/main/99NightsInTheForest", true)
        end)
        pingTime = math.clamp(os.clock()-pingStart, 0.05, 5)
        pingDone = true
    end)

    local animated = 0.08
    repeat
        task.wait(0.05)
        animated = math.min(animated+0.012, 0.30)
        setProgress(animated,"Measuring connection...",0.12)
    until pingDone

    local fillSpeed = math.clamp(pingTime*0.35, 0.15, 1.8)
    local quality   = pingTime < 0.3 and "Fast" or pingTime < 1.0 and "Good" or "Slow"

    setProgress(0.35,"Connection: "..quality.." ("..math.floor(pingTime*1000).."ms)",fillSpeed*0.5)
    task.wait(fillSpeed*0.4)
    setProgress(0.55,"Loading services...",fillSpeed*0.6)
    task.wait(fillSpeed*0.3)
    setProgress(0.72,"Building hub...",fillSpeed*0.5)
    task.wait(fillSpeed*0.25)
    setProgress(0.88,"Finalizing...",fillSpeed*0.4)
    task.wait(fillSpeed*0.2)
    setProgress(1.0,"Ready!",0.25)
    task.wait(0.35)

    TS:Create(card,       TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.In), {Position=UDim2.new(0.5,0,0.44,0),BackgroundTransparency=1}):Play()
    TS:Create(cardStroke, TweenInfo.new(0.2,Enum.EasingStyle.Sine),                         {Transparency=1}):Play()
    TS:Create(overlay,    TweenInfo.new(0.25,Enum.EasingStyle.Sine),                         {BackgroundTransparency=1}):Play()
    task.wait(0.35)
    loadGui:Destroy()
end

-- ══════════════════════════════════════════
--  THEME
-- ══════════════════════════════════════════
pcall(function()
    WindUI:AddTheme({
        Name        = "Cash Purple",
        Dialog      = Color3.fromHex("#110820"),
        Outline     = Color3.fromHex("#2A1040"),
        Text        = Color3.fromHex("#F0E8FF"),
        Placeholder = Color3.fromHex("#9B72CC"),
        Background  = Color3.fromHex("#0A0515"),
        Button      = Color3.fromHex("#8844DD"),
        Icon = WindUI:Gradient({
            ["0"]   = { Color = Color3.fromHex("#CC88FF"), Transparency = 0 },
            ["25"]  = { Color = Color3.fromHex("#AA55EE"), Transparency = 0 },
            ["50"]  = { Color = Color3.fromHex("#8844DD"), Transparency = 0 },
            ["75"]  = { Color = Color3.fromHex("#6622BB"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#5078FF"), Transparency = 0 },
        }, { Rotation = 20 })
    })
end)

-- ══════════════════════════════════════════
--  WINDOW
-- ══════════════════════════════════════════
local Window = WindUI:CreateWindow({
    Title               = gradient("Cash Hub"),
    Author              = "Cash Developments",
    Icon                = "snowflake",
    Folder              = "CashHub",
    Size                = UDim2.fromOffset(640, 380),
    Transparent         = true,
    Resizable           = true,
    Theme               = "Cash Purple",
    SideBarWidth        = 210,
    Background          = "rbxassetid://124138067839032",
    BackgroundTransparency = 0.65,
    HideSearchBar       = false,
    ScrollBarEnabled    = true,
})

if not Window then
    warn("[CashHub] Window failed to create.")
    return
end

pcall(function() Window:SetBackgroundImageTransparency(0.65) end)

pcall(function()
    Window:Tag({
        Title  = "v"..Version,
        Color  = WindUI:Gradient({
            ["0"]   = { Color = Color3.fromHex("#1B8FFF"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#78DCFF"), Transparency = 0 },
        }, { Rotation = 45 }),
        Radius = 13,
    })
end)

pcall(function()
    Window:Tag({
        Title  = "Freemium",
        Color  = WindUI:Gradient({
            ["0"]   = { Color = Color3.fromHex("#00CC66"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#AAFF44"), Transparency = 0 },
        }, { Rotation = 45 }),
        Radius = 13,
    })
end)

pcall(function()
    Window:EditOpenButton({
        Title           = "Cash Hub",
        CornerRadius    = UDim.new(0,16),
        StrokeThickness = 2,
        Color           = ColorSequence.new(Color3.fromHex("#1B8FFF"), Color3.fromHex("#78DCFF")),
        OnlyMobile      = false,
        Enabled         = true,
        Draggable       = true,
    })
end)

-- Eye button
local _bgVisible = true
pcall(function()
    Window:AddTopbarButton({
        Icon = "eye",
        Callback = function()
            _bgVisible = not _bgVisible
            pcall(function()
                Window:SetBackgroundImageTransparency(_bgVisible and 0.65 or 1)
            end)
        end,
    })
end)

-- Open animation
task.spawn(function()
    local _TS  = game:GetService("TweenService")
    local pGui = LP:WaitForChild("PlayerGui")
    local windGui
    for _ = 1, 60 do
        task.wait(0.1)
        for _, sg in ipairs(pGui:GetChildren()) do
            if sg:IsA("ScreenGui") then
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("Frame") and d.AbsoluteSize.X >= 400 then windGui = sg; break end
                end
            end
            if windGui then break end
        end
        if windGui then break end
    end
    if not windGui then return end
    local mainFrame
    for _, child in ipairs(windGui:GetDescendants()) do
        if child:IsA("Frame") and child.Visible then
            if not mainFrame or child.AbsoluteSize.X > mainFrame.AbsoluteSize.X then
                mainFrame = child
            end
        end
    end
    if not mainFrame then return end
    local origPos = mainFrame.Position
    mainFrame.Position = UDim2.new(origPos.X.Scale, origPos.X.Offset, origPos.Y.Scale+0.03, origPos.Y.Offset)
    _TS:Create(mainFrame, TweenInfo.new(0.30, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position=origPos}):Play()
end)

-- Keybinds (RightShift toggle)
task.spawn(function()
    local _TS2  = game:GetService("TweenService")
    local pGui2 = LP:WaitForChild("PlayerGui")
    local windGui2
    for _ = 1, 80 do
        task.wait(0.1)
        for _, sg in ipairs(pGui2:GetChildren()) do
            if sg:IsA("ScreenGui") then
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("Frame") and d.AbsoluteSize.X >= 400 then windGui2 = sg; break end
                end
            end
            if windGui2 then break end
        end
        if windGui2 then break end
    end
    if not windGui2 then return end
    local mainFrame2
    for _, child in ipairs(windGui2:GetDescendants()) do
        if child:IsA("Frame") and child.Visible then
            if not mainFrame2 or child.AbsoluteSize.X > mainFrame2.AbsoluteSize.X then
                mainFrame2 = child
            end
        end
    end
    if not mainFrame2 then return end

    local hubVisible = true
    local function showHub() hubVisible=true;  mainFrame2.Visible=true  end
    local function hideHub() hubVisible=false; mainFrame2.Visible=false end

    UIS.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            if hubVisible then hideHub() else showHub() end
        end
    end)
end)

-- ══════════════════════════════════════════
--  NOTIFY HELPER
-- ══════════════════════════════════════════
local function notify(text)
    WindUI:Notify({ Title="Cash Hub", Content=text, Duration=3 })
end

-- ══════════════════════════════════════════
--  HTTP HELPERS
-- ══════════════════════════════════════════
local function SafeRequest(data)
    local ok, result = pcall(function()
        if syn and syn.request then return syn.request(data)
        elseif request and type(request)=="function" then return request(data)
        elseif http and http.request then return http.request(data)
        else return {Body=HttpService:GetAsync(data.Url), StatusCode=200, Success=true}
        end
    end)
    return ok and result or {Body="{}",StatusCode=0,Success=false}
end

local function RetryRequest(data, retries)
    retries = retries or 2
    for i = 1, retries do
        local result = SafeRequest(data)
        if result and result.StatusCode==200 then return result end
        task.wait(1)
    end
    return {Success=false}
end

-- ══════════════════════════════════════════
--  DISCORD DIALOG
-- ══════════════════════════════════════════
pcall(function()
    Window:Dialog({
        Icon    = "house",
        Title   = "Cash Community",
        Content = "Join our official Discord server for updates, scripts and support.",
        Buttons = {
            { Title="Sure!", Callback=function() setclipboard(discord) end },
            { Title="Close", Callback=function() end },
        }
    })
end)

-- ══════════════════════════════════════════
--  INTRODUCTION TAB
-- ══════════════════════════════════════════
local DiscordAPI = "https://discord.com/api/v10/invites/tJg2vfWEz6?with_counts=true&with_expiration=true"

local IntroTab = Window:Tab({ Title=gradient("Introduction"), Icon="house" })

-- Select Introduction tab by default
pcall(function() Window:SelectTab(1) end)
pcall(function() Window:SelectTab(IntroTab) end)

IntroTab:Section({ Title = "— Welcome to Cash Hub —" })

IntroTab:Paragraph({ Title=gradient("Community"), Desc="" })

local function LoadDiscordInfo()
    local ok, result = pcall(function()
        return HttpService:JSONDecode(RetryRequest({
            Url    = DiscordAPI,
            Method = "GET",
            Headers = { ["User-Agent"]="RobloxBot/1.0", ["Accept"]="application/json" },
        }).Body)
    end)
    if ok and result and result.guild then
        local DiscordInfo = IntroTab:Paragraph({
            Title     = result.guild.name,
            Desc      = "Members : "..tostring(result.approximate_member_count).."\nOnline : "..tostring(result.approximate_presence_count),
            Image     = "https://cdn.discordapp.com/icons/"..result.guild.id.."/"..result.guild.icon..".png?size=1024",
            ImageSize = 42
        })
        IntroTab:Button({
            Title    = "Refresh Discord Info",
            Callback = function()
                local ok2, updated = pcall(function()
                    return HttpService:JSONDecode(RetryRequest({Url=DiscordAPI,Method="GET"}).Body)
                end)
                if ok2 and updated and updated.guild then
                    DiscordInfo:SetDesc("Members : "..tostring(updated.approximate_member_count).."\nOnline : "..tostring(updated.approximate_presence_count))
                    notify("Discord info updated")
                else
                    notify("Failed to update Discord info")
                end
            end
        })
    else
        IntroTab:Paragraph({ Title="Discord unavailable", Desc="Could not fetch server statistics." })
    end
end

IntroTab:Button({ Title="Copy Discord Invite", Callback=function() setclipboard(discord); notify("Discord invite copied") end })

LoadDiscordInfo()

IntroTab:Paragraph({ Title=gradient("Information"), Desc="" })
IntroTab:Paragraph({
    Title = "→ Cash Hub is a Keyless scripting assistant hub.\n→ Designed to Help people on Grinding and Others!!\n→ Free to use and constantly updated.",
    Desc  = ""
})
IntroTab:Paragraph({ Title=gradient("Features"), Desc="" })
IntroTab:Paragraph({
    Title = "→ Auto Farm Days\n→ Auto Fuel Campfire\n→ Auto Cook Food\n→ Auto Compress Items\n→ Auto Bring/Collect Items\n→ Godmode\n→ And MORE!!",
    Desc  = ""
})
IntroTab:Paragraph({ Title=gradient("Discord"), Desc="" })
IntroTab:Paragraph({ Title="→ Join our community server for support and updates.\n→ discord.gg/tJg2vfWEz6", Desc="" })

-- ══════════════════════════════════════════
--  ALL ORIGINAL MM2 FEATURES - EXACT CODE FROM ORIGINAL FILE
-- ══════════════════════════════════════════

-- Original services and variables from full hub
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

game:GetService("HttpService")

local CurrentCamera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Create tabs using WindUI (matching original structure)
local t1 = {}
t1.HomeTab = Window:Tab({ Title = "Info", Icon = "solar:info-square-bold" })
t1.MainTab = Window:Tab({ Title = "Main", Icon = "box" })
t1.AutoFarmTab = Window:Tab({ Title = "Farming", Icon = "bitcoin" })
t1.MurdTab = Window:Tab({ Title = "Murder", Icon = "sword" })
t1.SheriffTab = Window:Tab({ Title = "Sheriff", Icon = "swords" })
t1.ESPTab = Window:Tab({ Title = "Esp", Icon = "crosshair" })
t1.TeleportTab = Window:Tab({ Title = "Teleport", Icon = "map-pin" })
t1.PlayerTab = Window:Tab({ Title = "Player", Icon = "person-standing" })
t1.TrollingTab = Window:Tab({ Title = "Trolling", Icon = "laugh" })
t1.MiscTab = Window:Tab({ Title = "Extra", Icon = "settings" })
t1.Visual = Window:Tab({ Title = "spawners", Icon = "eye" })
t1.Configs = Window:Tab({ Title = "Configs", Icon = "save" })

-- Executor detection (original)
local s2 = "Unknown"

pcall(function()
	if identifyexecutor then
		s2 = identifyexecutor()
	end
end)

-- Original gradient function from hub
function gradient(p1, p2, p3)
	local s1 = ""
	local v194 = #p1

	for i = 1, v194 do
		local v196 = (i - 1) / math.max(v194 - 1, 1)

		s1 = s1 .. "<font color=\"rgb(" .. math.floor((p2.R + (p3.R - p2.R) * v196) * 255) .. ", " .. math.floor((p2.G + (p3.G - p2.G) * v196) * 255) .. ", " .. math.floor((p2.B + (p3.B - p2.B) * v196) * 255) .. ")\">" .. p1:sub(i, i) .. "</font>"
	end

	return s1
end

-- ALL ORIGINAL VARIABLES AND FUNCTIONS FROM FULL HUB FILE
local t3, t4, u23, u24, u25, u26, u27, s3, u29, u30, u31, u32, u33, u34, u35, Players2, Workspace2, LocalPlayer2, u39, u40, s5, n1, u43, t6

do
	local v16

	do
		local v14 = string.lower(s2)
		local t2 = {
			solara = true,
			xeno = true,
			volcano = true,
			velocity = true
		}

		v16 = false

		for k in pairs(t2) do
			if v14:find(k) then
				v16 = true

				break
			end
		end
	end

	local v18 = v16 and s2 .. " (Not 100% Supported)" or s2 .. " Supported"
	local v19 = v16 and "Some features may not work correctly with your executor." or s2 .. " should run everything fine and everything should work ight"
	local v20 = v16 and "Red" or "Green"

	t1.HomeTab:Paragraph({
		Title = v18,
		Desc = v19,
		Color = v20,
		Image = "cpu",
		ImageSize = 30
	})
	t1.HomeTab:Divider()
	t1.HomeTab:Divider()
	t3 = {
		GetCurrentPlayerData = ReplicatedStorage:FindFirstChild("GetCurrentPlayerData", true)
	}
	t4 = {
		Roles = {},
		Murderer = "Unknown",
		Sheriff = "Unknown",
		Perk = "None"
	}
	u23 = t1.MainTab:Paragraph({
		Title = "Game Info",
		Desc = "Murder: <font color=\"#ff0000\">Unknown</font>\nSheriff: <font color=\"#0000ff\">Unknown</font>\nMurderer Perk: <font color=\"#7F00FF\">None</font>\nGun Dropped: No",
		Image = "component",
		ImageSize = 20
	})

	function u24()
		if t3.GetCurrentPlayerData and t3.GetCurrentPlayerData:IsA("RemoteFunction") then
			local ok, result = pcall(function()
				return t3.GetCurrentPlayerData:InvokeServer()
			end)

			if ok and typeof(result) == "table" then
				t4.Roles = result

				local v199 = t4
				local v200 = t4

				t4.Perk = "None"
				v200.Sheriff = "Unknown"
				v199.Murderer = "Unknown"

				for k, v in pairs(t4.Roles) do
					local k2 = Players:FindFirstChild(k)

					if k2 and k2.Character and k2.Character:FindFirstChild("Humanoid") and k2.Character.Humanoid.Health > 0 then
						if v.Role == "Murderer" then
							t4.Murderer = k
							t4.Perk = v.Perk or "None"
						elseif v.Role == "Sheriff" then
							t4.Sheriff = k
						end
					end
				end
			end
		end
	end
	function u25()
		for _, descendant in ipairs(Workspace:GetDescendants()) do
			if descendant.Name == "GunDrop" then
				return true
			end
		end

		return false
	end
	function u26()
		u24()

		local v206 = u25() and "Yes" or "No"
		local v207 = string.format("Murder: <font color=\"#ff0000\">%s</font>\nSheriff: <font color=\"#0000ff\">%s</font>\nMurderer Perk: <font color=\"#7F00FF\">%s</font>\nGun Dropped: %s", t4.Murderer, t4.Sheriff, t4.Perk, v206)

		u23:SetDesc(v207)
	end

	task.spawn(function()
		while true do
			u26()
			task.wait(0.2)
		end
	end)
	u27 = true
	s3 = "G"
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Enum.KeyCode[s3] then
			u27 = not u27

			if not u27 then
				WindUI:Notify({
					Title = " closed",
					Content = "Press " .. s3 .. " to reopen ",
					Duration = 50,
					Icon = "keyboard"
				})
			end
		end
	end)
	t1.MiscTab:Divider()
	t1.MiscTab:Keybind({
		Title = "Toggle UI Keybind",
		Desc = "Keybind to open or close the UI",
		Value = s3,
		Callback = function(p4)
			local ok, result = pcall(function()
				return Enum.KeyCode[p4]
			end)

			if ok and result then
				s3 = p4
			end
		end
	})
	t1.MiscTab:Button({
		Title = "Infinite yeild",
		Compact = true,
		Callback = function()
			loadstring(game:HttpGet("https://rawscripts.net/raw/Infinite-Yield_500"))()
		end
	})
	u29 = false
	u30 = nil
	u31 = nil

	function u32()
		local t5 = {}
		local GetCurrentPlayerData = ReplicatedStorage:FindFirstChild("GetCurrentPlayerData", true)

		if GetCurrentPlayerData and GetCurrentPlayerData:IsA("RemoteFunction") then
			t5 = GetCurrentPlayerData:InvokeServer() or {}
		end

		local v216 = nil
		local v217 = nil

		for k, v in pairs(t5) do
			if v.Role == "Murderer" then
				v216 = k
			elseif v.Role == "Sheriff" then
				v217 = k
			end
		end

		return v216, v217
	end
	function u33(p5, p6, p7)
		local s4 = "rbxassetid://129260712070622"

		if p7 then
			local p7_2 = Players:FindFirstChild(p7)

			if p7_2 then
				local ok, result = pcall(function()
					return Players:GetUserThumbnailAsync(p7_2.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
				end)

				if ok then
					s4 = result
				end
			end
		end

		WindUI:Notify({
			Title = p5,
			Content = p6,
			Duration = 30,
			Icon = s4,
			IconThemed = true
		})
	end
	function u34(p8, p9)
		local v229 = p8 == "Murderer" and "<font color=\"#ff0000\">Murderer</font>" or "<font color=\"#007bff\">Sheriff</font>"
		local v230 = p9 or "No " .. p8

		u33(v229, v230, p9)
	end

	task.spawn(function()
		while true do
			if u29 then
				local v231, v232 = u32()

				if v231 ~= u30 then
					u34("Murderer", v231)
				end

				if v232 ~= u31 then
					u34("Sheriff", v232)
				end

				u31 = v232
				u30 = v231
			end

			task.wait(0.5)
		end
	end)
	t1.MainTab:Divider()
	t1.MainTab:Toggle({
		Title = "Auto Role Notification",
		Description = "Notify when roles are detected or changed",
		Callback = function(p10)
			u29 = p10

			if p10 then
				u30 = nil
				u31 = nil
			end
		end,
		Default = false
	})
	t1.MainTab:Button({
		Title = "Notify Murderer",
		Callback = function()
			local v234 = u32()

			u34("Murderer", v234)
		end
	})
	t1.MainTab:Button({
		Title = "Notify Sheriff",
		Callback = function()
			local _, v236 = u32()

			u34("Sheriff", v236)
		end
	})
	t1.MainTab:Divider()
	u35 = false
	t1.MainTab:Toggle({
		Title = "Auto Get Gun",
		Value = false,
		Callback = function(p11)
			u35 = p11
			WindUI:Notify({
				Title = "Auto Gun",
				Content = p11 and "Enabled" or "Disabled",
				Duration = 3,
				Icon = "hand"
			})
		end
	})
	t1.MainTab:Button({
		Title = "Get Gun Now",
		Icon = "hand",
		Callback = function()
			local v238 = nil

			for _, descendant in ipairs(Workspace:GetDescendants()) do
				if descendant.Name == "GunDrop" and descendant:IsA("Part") then
					v238 = descendant

					break
				end
			end

			if not v238 then
				WindUI:Notify({
					Title = "Gun Pickup",
					Content = "gun has not been dropped",
					Duration = 5,
					Icon = "x"
				})
			else
				local _HumanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

				if _HumanoidRootPart then
					for _, v in ipairs(v238:GetConnections()) do
						if v.Name == "TouchInterest" then
							v:Fire(_HumanoidRootPart)
						end
					end
				end

				WindUI:Notify({
					Title = "Gun Pickup",
					Content = "Gun successfully touched!",
					Duration = 5,
					Icon = "hand"
				})
			end
		end
	})
	Players2 = game:GetService("Players")
	Workspace2 = game:GetService("Workspace")
	LocalPlayer2 = Players2.LocalPlayer
	u39 = false
	u40 = false
	task.spawn(function()
		while task.wait(0.25) do
			local v244

			if not u39 or u40 then
				v244 = true
			else
				local Character = LocalPlayer2.Character
				local _HumanoidRootPart2 = Character and Character:FindFirstChild("HumanoidRootPart")

				if _HumanoidRootPart2 then
					if Character:FindFirstChild("Gun") or LocalPlayer2.Backpack:FindFirstChild("Gun") then
						v244 = true
					else
						local GunDrop = Workspace2:FindFirstChild("GunDrop", true)

						if GunDrop and GunDrop:IsA("BasePart") then
							u40 = true
							firetouchinterest(_HumanoidRootPart2, GunDrop, 0)
							task.wait()
							firetouchinterest(_HumanoidRootPart2, GunDrop, 1)
							task.delay(0.5, function()
								u40 = false
							end)
						end

						v244 = true
					end
				else
					v244 = true
				end
			end

			if not v244 then
				return
			end
		end
	end)
	s5 = "rbxassetid://1076907875"
	n1 = 1
	u43 = false
	t6 = {
		Discord = "rbxassetid://1076907875",
		["Fire alarm"] = "rbxassetid://497153454",
		Oof = "rbxassetid://79348298352567",
		["Gun sfx"] = "rbxassetid://1585183374",
		["Samsung Notification"] = "rbxassetid://6205717931",
		Notify = "rbxassetid://225320558",
		["Windows Notify System Generic"] = "rbxassetid://489103549",
		Custom = ""
	}

	local t7 = {}

	for k in pairs(t6) do
		table.insert(t7, k)
	end

	t1.MainTab:Input({
		Title = "Custom Gun Drop Sound URL",
		Placeholder = "rbxassetid://",
		Compact = true,
		Callback = function(p12)
			if p12 ~= "" then
				s5 = p12
			end
		end
	})
	t1.MainTab:Dropdown({
		Title = "Gun Drop Sound",
		Values = t7,
		Value = "Discord",
		Compact = true,
		Callback = function(p13)
			if p13 ~= "Custom" then
				s5 = t6[p13]
			end
		end
	})
end

t1.MainTab:Button({
	Title = "Preview Gun Drop Sound",
	Callback = function()
		local Sound = Instance.new("Sound")

		Sound.SoundId = s5
		Sound.Volume = n1
		Sound.Parent = Workspace2
		Sound:Play()
		Sound.Ended:Connect(function()
			Sound:Destroy()
		end)
	end
})
t1.MainTab:Slider({
	Title = "Gun Drop Volume",
	Step = 0.05,
	Value = {
		Min = 0,
		Max = 1,
		Default = 1
	},
	Callback = function(p14)
		n1 = p14
	end
})
t1.MainTab:Toggle({
	Title = "Enable",
	Value = false,
	Callback = function(p15)
		u43 = p15
	end
})
task.spawn(function()
	local t8 = {}

	while true do
		task.wait(0.5)

		if u43 then
			for _, descendant in ipairs(Workspace2:GetDescendants()) do
				if descendant.Name == "GunDrop" and not t8[descendant] then
					local Sound = Instance.new("Sound")

					Sound.SoundId = s5
					Sound.Volume = n1
					Sound.Parent = descendant
					Sound:Play()
					Sound.Ended:Connect(function()
						Sound:Destroy()
					end)
					WindUI:Notify({
						Title = "Gun!",
						Content = "Gun Dropped",
						Duration = 10,
						Icon = "snow",
						IconThemed = true
					})
					t8[descendant] = true
				end
			end
		end
	end
end)
t1.MainTab:Divider()
t1.MainTab:Toggle({
	Title = "Round Timer",
	Compact = true,
	Callback = function(p16)
		if not p16 then
			local _TimerDisplayGui = LocalPlayer2:FindFirstChild("PlayerGui") and LocalPlayer2.PlayerGui:FindFirstChild("TimerDisplayGui")

			if _TimerDisplayGui then
				_TimerDisplayGui:Destroy()
			end
		else
			local PlayerGui = LocalPlayer2:FindFirstChild("PlayerGui")
			local RoundTimerPart = Workspace2:FindFirstChild("RoundTimerPart")
			local _Surfacegui = RoundTimerPart and (RoundTimerPart:FindFirstChild("SurfaceGui") and RoundTimerPart.SurfaceGui:FindFirstChild("Timer"))

			if not PlayerGui or not _Surfacegui then
				return
			end

			local ScreenGui = Instance.new("ScreenGui")

			ScreenGui.Name = "TimerDisplayGui"
			ScreenGui.Parent = PlayerGui
			ScreenGui.ResetOnSpawn = false

			local TextLabel = Instance.new("TextLabel")

			TextLabel.Size = UDim2.new(0, 150, 0, 30)
			TextLabel.Position = UDim2.new(0.5, 0, 0.05, 0)
			TextLabel.AnchorPoint = Vector2.new(0.5, 0)
			TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			TextLabel.TextScaled = true
			TextLabel.RichText = true
			TextLabel.Text = "Waiting..."
			TextLabel.FontFace = Font.new("rbxassetid://16658221428", Enum.FontWeight.Bold)
			TextLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			TextLabel.TextStrokeTransparency = 0
			TextLabel.Parent = ScreenGui

			local u264 = false
			local u265 = nil
			local inputPosition = nil
			local TextLabelPosition = nil

			TextLabel.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					u264 = true
					inputPosition = input.Position
					TextLabelPosition = TextLabel.Position
					input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							u264 = false
						end
					end)
				end
			end)
			TextLabel.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement then
					u265 = input
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if input == u265 and u264 then
					local v870 = input.Position - inputPosition

					TextLabel.Position = UDim2.new(TextLabelPosition.X.Scale, TextLabelPosition.X.Offset + v870.X, TextLabelPosition.Y.Scale, TextLabelPosition.Y.Offset + v870.Y)
				end
			end)
			task.spawn(function()
				while ScreenGui.Parent do
					if _Surfacegui and _Surfacegui:IsA("TextLabel") then
						TextLabel.Text = _Surfacegui.Text
					end

					task.wait(0.1)
				end
			end)
		end
	end
})
t1.MainTab:Button({
	Title = "God mode",
	Desc = "",
	Value = false,
	Callback = function(_)
		WindUI:Notify({
			Title = "god mode",
			Content = "god mode is on",
			Icon = "smile",
			IconThemed = false,
			Duration = 5
		})

		local function u269(p18)
			p18:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		end

		local LocalPlayer3 = game:GetService("Players").LocalPlayer

		u269(LocalPlayer3.Character.Humanoid)
		LocalPlayer3.CharacterAdded:Connect(function(character)
			u269(character:WaitForChild("Humanoid"))
		end)
	end
})

local u47 = false

t1.MiscTab:Toggle({
	Title = "Anti Stealer",
	Desc = "",
	Value = false,
	Callback = function(p19)
		u47 = p19
	end
})

local DeclineTrade, u51, u52, Players3, RunService2, LocalPlayer4, n2, n3, n4, E, u61, u62, u63, u64, u65, u66, u67, u68, u69, E2, u71, u72, Players4, VirtualUser, RunService3, LocalPlayer5, t9, u78, u79, u80, t11, u82, CurrentCamera2, LocalPlayer6, u85, u86, n5, n6, n7, n8, LocalPlayer7, u92, t14, t15, CurrentCamera3, LocalPlayer8, u97, u98, u99, u100, t16, t17, t18, t19, t20, u107, u108, LocalPlayer9, u112, u113, RunService4, Workspace3, LocalPlayer10, u119, u120, u121, u122, n11, u124, vector3

do
	local Trade = ReplicatedStorage:WaitForChild("Trade")
	local StartTrade = Trade:WaitForChild("StartTrade")

	DeclineTrade = Trade:WaitForChild("DeclineTrade")
	u51 = false

	function u52()
		if u51 then
			return
		end

		u51 = true
		task.spawn(function()
			while u47 do
				pcall(function()
					DeclineTrade:FireServer()
				end)
				task.wait(0.1)
			end

			u51 = false
		end)
	end

	StartTrade.OnClientEvent:Connect(function()
		if not u47 then
			return
		end

		pcall(function()
			DeclineTrade:FireServer()
		end)
		u52()
	end)
	t1.MainTab:Slider({
		Title = "FOV",
		Value = {
			Min = 50,
			Max = 120,
			Default = CurrentCamera.FieldOfView
		},
		Compact = true,
		Callback = function(p20)
			CurrentCamera.FieldOfView = p20
		end
	})
	t1.MainTab:Toggle({
		Title = "Anti Fling",
		Default = false,
		Callback = function(p21)
			if not p21 then
				if getgenv().AntiFlingConnection then
					getgenv().AntiFlingConnection:Disconnect()
					getgenv().AntiFlingConnection = nil
				end
			else
				getgenv().AntiFlingConnection = RunService.Heartbeat:Connect(function()
					for _, player in ipairs(Players2:GetPlayers()) do
						if player ~= LocalPlayer2 and player.Character then
							for _, descendant in ipairs(player.Character:GetDescendants()) do
								if descendant:IsA("BasePart") and not descendant.Anchored and descendant.Velocity.Magnitude > 100 then
									local zero = Vector3.zero

									descendant.RotVelocity = Vector3.zero
									descendant.Velocity = zero
									descendant.Anchored = true
									task.delay(0.5, function()
										if descendant and descendant.Parent then
											descendant.Anchored = false
										end
									end)
								end
							end
						end
					end
				end)
			end
		end
	})
	t1.SheriffTab:Section({
		Title = "Aimlock"
	})
	t1.SheriffTab:Divider()
	Players3 = game:GetService("Players")
	RunService2 = game:GetService("RunService")

	local UserInputService2 = game:GetService("UserInputService")

	LocalPlayer4 = Players3.LocalPlayer
	n2 = 0.18
	n3 = 5000
	n4 = 0.08
	E = Enum.KeyCode.E
	u61 = false
	u62 = nil
	u63 = false
	u64 = nil

	function u65()
		local Character = LocalPlayer4.Character

		if Character then
			for _, child in ipairs(Character:GetChildren()) do
				if child:IsA("Tool") and child:FindFirstChild("Shoot") then
					return child, child:FindFirstChild("Shoot")
				end
			end
		end

		local Backpack = LocalPlayer4:FindFirstChild("Backpack")

		if Backpack then
			for _, child in ipairs(Backpack:GetChildren()) do
				if child:IsA("Tool") and child:FindFirstChild("Shoot") then
					return child, child:FindFirstChild("Shoot")
				end
			end
		end

		return nil, nil
	end
	function u66(p22)
		if not p22 then
			return false
		end

		local Backpack = p22:FindFirstChild("Backpack")

		if not Backpack or not Backpack:FindFirstChild("Knife") then
			local Character = p22.Character

			if Character and Character:FindFirstChild("Knife") then
				return true
			end

			return false
		end

		return true
	end
	function u67()
		local Character = LocalPlayer4.Character

		if not Character or not Character:FindFirstChild("HumanoidRootPart") then
			return nil
		end

		local HumanoidRootPart = Character.HumanoidRootPart
		local v285 = nil
		local huge = math.huge

		for _, player in ipairs(Players3:GetPlayers()) do
			local v289

			if player ~= LocalPlayer4 then
				if not player.Character then
					v289 = true
				else
					local Humanoid = player.Character:FindFirstChild("Humanoid")

					if not Humanoid or Humanoid.Health <= 0 then
						v289 = true
					else
						local HumanoidRootPart2 = player.Character:FindFirstChild("HumanoidRootPart")

						if not HumanoidRootPart2 then
							v289 = true
						elseif not u66(player) then
							v289 = true
						else
							local Magnitude = (HumanoidRootPart.Position - HumanoidRootPart2.Position).Magnitude

							if Magnitude < n3 and Magnitude < huge then
								huge = Magnitude
								v285 = player
							end

							v289 = true
						end
					end
				end
			else
				v289 = true
			end

			if not v289 then
				return v285
			end
		end

		return v285
	end
	function u68(p23)
		if p23 then
			return p23 + Vector3.new((math.random() - 0.5) * n4, (math.random() - 0.5) * n4, (math.random() - 0.5) * n4)
		end

		return CFrame.new()
	end
	function u69()
		local v294, v295 = u65()

		if v294 and v295 then
			local Character = LocalPlayer4.Character

			if not Character or not Character:FindFirstChild("HumanoidRootPart") then
				return
			end

			local v297 = u67()

			if v297 then
				local HumanoidRootPart = Character.HumanoidRootPart
				local HumanoidRootPart3 = v297.Character:FindFirstChild("HumanoidRootPart")

				if HumanoidRootPart3 then
					local v300 = u68(HumanoidRootPart3.CFrame)

					v295:FireServer(HumanoidRootPart.CFrame, v300)

					return
				end

				return
			end

			return
		end
	end

	t1.SheriffTab:Button({
		Title = "Shoot murd ",
		Desc = "doesnt require holding gun",
		Icon = "solar:target-bold",
		Callback = u69
	})
	t1.SheriffTab:Toggle({
		Title = "Auto Shoot murd",
		Desc = "still u dont gotta hold gun for it to work",
		Icon = "solar:target-bold",
		Value = false,
		Callback = function(p24)
			u63 = p24

			if u64 then
				u64:Disconnect()
				u64 = nil
			end

			if p24 then
				u64 = RunService2.Heartbeat:Connect(function()
					if not u63 then
						return
					end

					u69()
					task.wait(n2)
				end)

				return
			end
		end
	})
	t1.SheriffTab:Keybind({
		Title = "Shoot / Auto-Shoot (hold)",
		Value = "E",
		Callback = function(p25)
			if Enum.KeyCode[p25] then
				E = Enum.KeyCode[p25]
			end
		end
	})
	UserInputService2.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.KeyCode ~= E then
			return
		end

		u61 = true
		u69()

		if u62 then
			u62:Disconnect()
		end

		u62 = RunService2.Heartbeat:Connect(function()
			if not u61 then
				return
			end

			u69()
			task.wait(n2)
		end)
	end)
	UserInputService2.InputEnded:Connect(function(input, gameProcessed)
		if not gameProcessed then
			if input.KeyCode ~= E then
				return
			end

			u61 = false

			if u62 then
				u62:Disconnect()
				u62 = nil
			end

			return
		end
	end)
	LocalPlayer4.CharacterRemoving:Connect(function()
		u61 = false

		if u62 then
			u62:Disconnect()
			u62 = nil
		end
	end)
	E2 = Enum.KeyCode.E
	u71 = false
	u72 = nil
	UserInputService2.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed then
			if input.KeyCode == E2 then
				u71 = true
				u69()

				if u72 then
					u72:Disconnect()
				end

				u72 = RunService2.Heartbeat:Connect(function()
					if u71 then
						u69()
						task.wait(n2)

						return
					end
				end)

				return
			end

			return
		end
	end)
	UserInputService2.InputEnded:Connect(function(input, gameProcessed)
		if not gameProcessed then
			if input.KeyCode == E2 then
				u71 = false

				if u72 then
					u72:Disconnect()
					u72 = nil
				end

				return
			end

			return
		end
	end)
	t1.SheriffTab:Section({
		Title = "camlock"
	})
	Players4 = game:GetService("Players")
	VirtualUser = game:GetService("VirtualUser")
	RunService3 = game:GetService("RunService")
	LocalPlayer5 = Players4.LocalPlayer
	t9 = {
		KillAura = {
			Enabled = false,
			Distance = 50
		}
	}

	function u78()
		local Character = LocalPlayer5.Character

		if not Character or not Character:FindFirstChild("Humanoid") then
			return nil
		end

		local _Knife = LocalPlayer5.Backpack:FindFirstChild("Knife") or Character:FindFirstChild("Knife")

		if _Knife and _Knife.Parent == LocalPlayer5.Backpack then
			Character.Humanoid:EquipTool(_Knife)
			task.wait(0.1)
		end

		return Character:FindFirstChild("Knife")
	end
	function u79(p26)
		local v314 = u78()

		if not v314 then
			return
		end

		local Character = p26.Character

		if Character then
			local Humanoid = Character:FindFirstChildOfClass("Humanoid")

			if Humanoid and Humanoid.Health > 0 then
				local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

				if HumanoidRootPart then
					VirtualUser:ClickButton1(Vector2.new())
					firetouchinterest(HumanoidRootPart, v314.Handle, 1)
					firetouchinterest(HumanoidRootPart, v314.Handle, 0)
				end

				return
			end

			return
		end
	end
	function u80()
		local t10 = {}

		for _, player in ipairs(Players4:GetPlayers()) do
			if player ~= LocalPlayer5 then
				table.insert(t10, player.Name)
			end
		end

		table.sort(t10)

		return t10
	end

	t11 = {}
	u82 = t1.MurdTab:Dropdown({
		Title = "Select Players to Kill",
		Values = u80(),
		Multi = true,
		Compact = true,
		AllowNone = true,
		Callback = function(p27)
			t11 = p27 or {}
		end
	})
	Players4.PlayerAdded:Connect(function()
		u82:Refresh(u80())
	end)
	Players4.PlayerRemoving:Connect(function()
		u82:Refresh(u80())

		local t12 = {}

		for _, v in ipairs(t11) do
			if Players4:FindFirstChild(v) then
				table.insert(t12, v)
			end
		end

		t11 = t12
		u82:Select(t12)
	end)
	u82:Refresh(u80())
	t1.MurdTab:Button({
		Title = "Kill Selected Players",
		Description = "Kills only the players selected in the dropdown.",
		Callback = function()
			if #t11 == 0 then
				WindUI:Notify({
					Title = "Warning",
					Content = "No players selected!",
					Duration = 3
				})

				return
			end

			for _, v in ipairs(t11) do
				local v2 = Players4:FindFirstChild(v)

				if v2 then
					u79(v2)
					task.wait(0.1)
				end
			end
		end
	})
	t1.MurdTab:Button({
		Title = "Kill All Players",
		Description = "Instantly kills every other player in the server.",
		Callback = function()
			local v328 = u78()

			if not v328 then
				WindUI:Notify({
					Title = "Error",
					Content = "You don't have the knife! (Not murderer?)",
					Duration = 5
				})

				return
			end

			for _, player in ipairs(Players4:GetPlayers()) do
				if player ~= LocalPlayer5 and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
					VirtualUser:ClickButton1(Vector2.new())
					firetouchinterest(player.Character.HumanoidRootPart, v328.Handle, 1)
					firetouchinterest(player.Character.HumanoidRootPart, v328.Handle, 0)
					task.wait(0.05)
				end
			end
		end
	})
	t1.MurdTab:Button({
		Title = "Kill Random Player",
		Compact = true,
		Callback = function()
			local t13 = {}

			for _, player in ipairs(Players4:GetPlayers()) do
				if player ~= LocalPlayer5 and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
					table.insert(t13, player)
				end
			end

			if not (#t13 > 0) then
				WindUI:Notify({
					Title = "Info",
					Content = "No valid targets found!",
					Duration = 3
				})
			else
				local v334 = t13[math.random(1, #t13)]

				u79(v334)
			end
		end
	})
	t1.MurdTab:Toggle({
		Title = "Kill Aura",
		Description = "kills nearby ALIVE players",
		Default = false,
		Callback = function(p28)
			t9.KillAura.Enabled = p28
		end
	})
	t1.MurdTab:Slider({
		Title = "Kill Aura Distance",
		Description = "Maximum distance (studs) for Kill Aura to trigger.",
		Value = {
			Min = 10,
			Max = 1000,
			Default = 1000
		},
		Callback = function(p29)
			t9.KillAura.Distance = p29
		end
	})
	task.spawn(function()
		while task.wait(0.2) do
			local v340

			if t9.KillAura.Enabled then
				local v337 = u78()

				if v337 then
					local Character = LocalPlayer5.Character

					if Character then
						local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

						if not HumanoidRootPart then
							v340 = true
						else
							for _, player in ipairs(Players4:GetPlayers()) do
								if player ~= LocalPlayer5 then
									local Character2 = player.Character

									if Character2 then
										local Humanoid = Character2:FindFirstChildOfClass("Humanoid")

										if Humanoid and Humanoid.Health > 0 then
											local HumanoidRootPart4 = Character2:FindFirstChild("HumanoidRootPart")

											if HumanoidRootPart4 and (HumanoidRootPart.Position - HumanoidRootPart4.Position).Magnitude <= t9.KillAura.Distance then
												VirtualUser:ClickButton1(Vector2.new())
												firetouchinterest(HumanoidRootPart4, v337.Handle, 1)
												firetouchinterest(HumanoidRootPart4, v337.Handle, 0)
												task.wait(0.08)
											end
										end
									end
								end
							end

							v340 = true
						end
					else
						v340 = true
					end
				else
					v340 = true
				end
			else
				v340 = true
			end

			if not v340 then
				return
			end
		end
	end)
	CurrentCamera2 = Workspace2.CurrentCamera
	LocalPlayer6 = Players4.LocalPlayer
	getgenv().Aimlock = {
		Enabled = false,
		TargetPart = "HumanoidRootPart",
		Initialized = false
	}

	function u85()
		for _, player in ipairs(Players4:GetPlayers()) do
			if player ~= LocalPlayer6 and player.Character and (player.Character:FindFirstChild("Knife") or player.Backpack:FindFirstChild("Knife")) and player.Character:FindFirstChild("HumanoidRootPart") then
				return player
			end
		end

		return nil
	end

	t1.SheriffTab:Divider()
	t1.SheriffTab:Dropdown({
		Title = "camlock Target Part",
		Description = "Choose which body part to lock onto on the murderer.",
		Values = {
			"Head",
			"HumanoidRootPart",
			"UpperTorso",
			"LowerTorso"
		},
		Value = "HumanoidRootPart",
		Callback = function(p30)
			getgenv().Aimlock.TargetPart = p30
		end
	})
	t1.SheriffTab:Toggle({
		Title = "enable camlock",
		Default = false,
		Callback = function(p31)
			getgenv().Aimlock.Enabled = p31

			if p31 and not getgenv().Aimlock.Initialized then
				getgenv().Aimlock.Initialized = true
				RunService3.RenderStepped:Connect(function()
					if getgenv().Aimlock.Enabled then
						local v878 = u85()

						if v878 and v878.Character then
							local AimlockTargetPart = v878.Character:FindFirstChild(getgenv().Aimlock.TargetPart)

							if AimlockTargetPart then
								CurrentCamera2.CFrame = CFrame.new(CurrentCamera2.CFrame.Position, AimlockTargetPart.Position)
							end
						end

						return
					end
				end)
			end
		end
	})
	t1.SheriffTab:Divider()
	t1.SheriffTab:Space()
	u86 = false
	n5 = 0
	n6 = 20
	n7 = 0
	n8 = 1
	LocalPlayer7 = Players4.LocalPlayer
	t1.SheriffTab:Slider({
		Title = "Distance Behind Murderer",
		Step = 1,
		Value = {
			Min = 0,
			Max = 120,
			Default = 20
		},
		Callback = function(p32)
			n6 = p32
		end
	})
	t1.SheriffTab:Slider({
		Title = "Height Above Murderer",
		Step = 1,
		Value = {
			Min = -20,
			Max = 50,
			Default = 0
		},
		Callback = function(p33)
			n7 = p33
		end
	})
	t1.SheriffTab:Slider({
		Title = "Orbit Speed",
		Desc = "dont do like above 10 or it like goes too faast",
		Step = 0.1,
		Value = {
			Min = 0,
			Max = 200,
			Default = 1
		},
		Callback = function(p34)
			n8 = p34
		end
	})
	t1.SheriffTab:Toggle({
		Title = "Enable ",
		Default = false,
		Callback = function(p35)
			u86 = p35
		end
	})

	function u92()
		for _, player in ipairs(Players4:GetPlayers()) do
			if player ~= LocalPlayer7 then
				local v356 = false

				if player:FindFirstChild("Backpack") and player.Backpack:FindFirstChild("Knife") then
					v356 = true
				elseif player.Character and player.Character:FindFirstChild("Knife") then
					v356 = true
				end

				if v356 then
					return player
				end
			end
		end

		return nil
	end

	RunService3.RenderStepped:Connect(function(dt)
		if u86 then
			local v358 = u92()

			if v358 and v358.Character then
				local HumanoidRootPart = v358.Character:FindFirstChild("HumanoidRootPart")
				local HumanoidRootPart5 = (LocalPlayer7.Character or LocalPlayer7.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")

				if HumanoidRootPart then
					if not (n8 > 0) then
						local v361 = HumanoidRootPart.Position - HumanoidRootPart.CFrame.LookVector * n6 + Vector3.new(0, n7, 0)

						HumanoidRootPart5.CFrame = CFrame.lookAt(v361, HumanoidRootPart.Position)
					else
						n5 = n5 + n8 * dt * 60

						local v362 = math.rad(n5)
						local v363 = math.sin(v362) * n6
						local v364 = math.cos(v362) * n6
						local v365 = HumanoidRootPart.Position + Vector3.new(v363, n7, v364)

						HumanoidRootPart5.CFrame = CFrame.lookAt(v365, HumanoidRootPart.Position)
					end

					return
				end

				return
			end

			return
		end
	end)
	RunService3.RenderStepped:Connect(function(dt)
		if u86 then
			local v367 = u92()

			if v367 and v367.Character then
				local HumanoidRootPart = v367.Character:FindFirstChild("HumanoidRootPart")
				local HumanoidRootPart6 = (LocalPlayer7.Character or LocalPlayer7.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")

				if not HumanoidRootPart then
					return
				end

				if n8 > 0 then
					n5 = n5 + n8 * dt * 60

					local v370 = math.rad(n5)
					local v371 = math.sin(v370) * n6
					local v372 = math.cos(v370) * n6
					local v373 = HumanoidRootPart.Position + Vector3.new(v371, n7, v372)

					HumanoidRootPart6.CFrame = CFrame.lookAt(v373, HumanoidRootPart.Position)
				else
					local v374 = HumanoidRootPart.Position - HumanoidRootPart.CFrame.LookVector * n6 + Vector3.new(0, n7, 0)

					HumanoidRootPart6.CFrame = CFrame.lookAt(v374, HumanoidRootPart.Position)
				end

				return
			end

			return
		end
	end)
	t14 = {
		ReplicatedStorage = game:GetService("ReplicatedStorage"),
		Players = game:GetService("Players"),
		RunService = game:GetService("RunService")
	}
	t15 = {
		GetCurrentPlayerData = t14.ReplicatedStorage:FindFirstChild("GetCurrentPlayerData", true)
	}
	CurrentCamera3 = workspace.CurrentCamera
	LocalPlayer8 = t14.Players.LocalPlayer
	u97 = nil

	function u98()
		local ok, result = pcall(function()
			if t15.GetCurrentPlayerData then
				return t15.GetCurrentPlayerData:InvokeServer() or {}
			end
		end)

		return ok and result or {}
	end
	function u99(p36)
		local v378 = u97[p36.Name]

		return v378 and (not v378.Killed and not v378.Dead)
	end
	function u100(p37)
		local Backpack = p37:FindFirstChild("Backpack")

		if Backpack and Backpack:FindFirstChild("Gun") then
			return true
		end

		local v381 = p37.Character or workspace:FindFirstChild(p37.Name)

		if not v381 or not v381:FindFirstChild("Gun") then
			return false
		end

		return true
	end

	t16 = {
		Highlights = {
			Innocent = Color3.fromRGB(0, 255, 0),
			Murderer = Color3.fromRGB(255, 0, 0),
			Sheriff = Color3.fromRGB(0, 0, 255),
			Hero = Color3.fromRGB(0, 0, 255),
			DeadInnocent = Color3.fromRGB(128, 128, 128)
		},
		Skeleton = {
			Innocent = Color3.fromRGB(0, 255, 0),
			Murderer = Color3.fromRGB(255, 0, 0),
			Sheriff = Color3.fromRGB(0, 0, 255),
			Hero = Color3.fromRGB(0, 0, 255),
			DeadInnocent = Color3.fromRGB(128, 128, 128)
		},
		Tracers = {
			Innocent = Color3.fromRGB(0, 255, 0),
			Murderer = Color3.fromRGB(255, 0, 0),
			Sheriff = Color3.fromRGB(0, 0, 255),
			Hero = Color3.fromRGB(0, 0, 255),
			DeadInnocent = Color3.fromRGB(128, 128, 128)
		}
	}
	t17 = {
		Highlights = {
			Innocent = false,
			Murderer = false,
			Sheriff = false,
			DeadInnocent = false
		},
		Skeleton = {
			Innocent = false,
			Murderer = false,
			Sheriff = false,
			DeadInnocent = false
		},
		Tracers = {
			Innocent = false,
			Murderer = false,
			Sheriff = false,
			DeadInnocent = false
		}
	}

	local _ = {
		Enabled = false,
		ShowDistance = true,
		MaxDistance = 300,
		Color = Color3.fromRGB(255, 215, 0),
		TextSize = 14
	}

	t18 = {
		{
			"Head",
			"UpperTorso"
		},
		{
			"UpperTorso",
			"LowerTorso"
		},
		{
			"UpperTorso",
			"LeftUpperArm"
		},
		{
			"LeftUpperArm",
			"LeftLowerArm"
		},
		{
			"LeftLowerArm",
			"LeftHand"
		},
		{
			"UpperTorso",
			"RightUpperArm"
		},
		{
			"RightUpperArm",
			"RightLowerArm"
		},
		{
			"RightLowerArm",
			"RightHand"
		},
		{
			"LowerTorso",
			"LeftUpperLeg"
		},
		{
			"LeftUpperLeg",
			"LeftLowerLeg"
		},
		{
			"LeftLowerLeg",
			"LeftFoot"
		},
		{
			"LowerTorso",
			"RightUpperLeg"
		},
		{
			"RightUpperLeg",
			"RightLowerLeg"
		},
		{
			"RightLowerLeg",
			"RightFoot"
		}
	}
	t19 = {}
	t20 = {}
	u107 = false

	function u108(p38)
		if t19[p38] then
			pcall(function()
				t19[p38]:Destroy()
			end)
			t19[p38] = nil
		end

		if t20[p38] then
			local v384 = t20[p38]

			if v384.tracer then
				v384.tracer:Remove()
			end

			if v384.nameText then
				v384.nameText:Remove()
			end

			if v384.skeletonLines then
				for _, v in ipairs(v384.skeletonLines) do
					v:Remove()
				end
			end

			t20[p38] = nil
		end
	end

	for _, player in ipairs(t14.Players:GetPlayers()) do
		if player ~= LocalPlayer8 then
			player.CharacterRemoving:Connect(function()
				u108(player)
			end)
		end
	end

	t14.Players.PlayerAdded:Connect(function(player)
		if player ~= LocalPlayer8 then
			player.CharacterRemoving:Connect(function()
				u108(player)
			end)
		end
	end)
	t14.Players.PlayerRemoving:Connect(u108)
	t14.RunService.RenderStepped:Connect(function()
	u97 = u98()

	local v389 = next(u97) ~= nil
	local g395 = nil
	local g399 = nil
	local v394 = nil

	if u107 and not v389 then
		for _, player in ipairs(t14.Players:GetPlayers()) do
			u108(player)
		end
	end

	u107 = v389

	if v389 then
		for _, player in ipairs(t14.Players:GetPlayers()) do
			if player == LocalPlayer8 then
				v394 = true
				g395 = true
			end

			if not g395 then
				local v396 = player.Character or workspace:FindFirstChild(player.Name)

				if not v396 or not v396.Parent then
					u108(player)
					v394 = true
					g395 = true
				end

				if not g395 then
					local v397 = u97[player.Name]

					if not v397 then
						v394 = true
						g395 = true
					end

					if not g395 then
						local Role = v397.Role

						if not v397.Dead and not v397.Killed then
							if Role == "Innocent" and u100(player) and (not u97.Sheriff or not u99(t14.Players[u97.Sheriff])) then
								Role = "Hero"
							end

							g399 = true
						end

						if g399 or Role == "Innocent" then
							if not g399 then
								Role = "DeadInnocent"
							end

							g399 = false

							local v400 = t17.Highlights[Role] or Role == "Hero" and (t17.Highlights.Sheriff or false)
							local v401 = t17.Tracers[Role] or Role == "Hero" and (t17.Tracers.Sheriff or false)
							local v402 = t17.Skeleton[Role] or Role == "Hero" and (t17.Skeleton.Sheriff or false)
							local v403 = t16.Highlights[Role == "Hero" and "Sheriff" or Role]
							local v404 = t16.Tracers[Role == "Hero" and "Sheriff" or Role]
							local v405 = t16.Skeleton[Role == "Hero" and "Sheriff" or Role]
							local u406 = t19[player]

							if not v400 then
								if u406 then
									u406.Enabled = false
								end
							else
								if not u406 or v396 ~= u406.Parent then
									if u406 then
										pcall(function()
											u406:Destroy()
										end)
									end

									u406 = Instance.new("Highlight")
									u406.Parent = v396
									u406.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
									u406.FillTransparency = 1
									u406.OutlineTransparency = 0
									t19[player] = u406
								end

								u406.OutlineColor = v403
								u406.Enabled = true
							end

							if not t20[player] then
								t20[player] = {}
							end

							local v407 = t20[player]

							if not v401 then
								if v407.tracer then
									v407.tracer.Visible = false
								end

								if v407.nameText then
									v407.nameText.Visible = false
								end
							else
								if not v407.tracer then
									v407.tracer = Drawing.new("Line")
									v407.tracer.Thickness = 2
								end

								if not v407.nameText then
									v407.nameText = Drawing.new("Text")
									v407.nameText.Size = 15
									v407.nameText.Center = true
									v407.nameText.Outline = true
									v407.nameText.Font = 2
								end

								v407.tracer.Color = v404
								v407.nameText.Color = v404

								local HumanoidRootPart = v396:FindFirstChild("HumanoidRootPart")

								if HumanoidRootPart then
									local HumanoidRootPartPosition = HumanoidRootPart.Position
									local v410, v411 = CurrentCamera3:WorldToViewportPoint(HumanoidRootPartPosition)
									local Humanoid = v396:FindFirstChildOfClass("Humanoid")

									if not Humanoid or not (Humanoid.Health <= 0) then
										if v411 then
											local vector2 = Vector2.new(CurrentCamera3.ViewportSize.X / 2, CurrentCamera3.ViewportSize.Y)

											v407.tracer.From = vector2
											v407.tracer.To = Vector2.new(v410.X, v410.Y)
											v407.tracer.Visible = true

											local _HumanoidRootPart3 = LocalPlayer8.Character and LocalPlayer8.Character:FindFirstChild("HumanoidRootPart")
											local v415 = _HumanoidRootPart3 and math.floor((_HumanoidRootPart3.Position - HumanoidRootPartPosition).Magnitude) or 999

											v407.nameText.Text = player.Name .. " [" .. v415 .. "]"
											v407.nameText.Position = Vector2.new(v410.X, v410.Y - 35)
											v407.nameText.Visible = true
										else
											v407.tracer.Visible = false
											v407.nameText.Visible = false
										end
									else
										v407.tracer.Visible = false
										v407.nameText.Visible = false
									end
								else
									v407.tracer.Visible = false
									v407.nameText.Visible = false
								end
							end

							if v402 then
								if not v407.skeletonLines then
									v407.skeletonLines = {}

									for _ = 1, #t18 do
										local drawing = Drawing.new("Line")

										drawing.Thickness = 1
										table.insert(v407.skeletonLines, drawing)
									end
								end

								for _, v in ipairs(v407.skeletonLines) do
									v.Color = v405
								end

								for i, v in ipairs(t18) do
									local v422 = v396:FindFirstChild(v[1])
									local v423 = v396:FindFirstChild(v[2])

									if not v422 or not v423 then
										v407.skeletonLines[i].Visible = false
									else
										local v424, v425 = CurrentCamera3:WorldToViewportPoint(v422.Position)
										local v426, v427 = CurrentCamera3:WorldToViewportPoint(v423.Position)

										if not v425 or not v427 then
											v407.skeletonLines[i].Visible = false
										else
											v407.skeletonLines[i].From = Vector2.new(v424.X, v424.Y)
											v407.skeletonLines[i].To = Vector2.new(v426.X, v426.Y)
											v407.skeletonLines[i].Visible = true
										end
									end
								end
							elseif v407.skeletonLines then
								for _, v in ipairs(v407.skeletonLines) do
									v.Visible = false
								end
							end

							v394 = true
						else
							v394 = true
						end
					end
				end
			end

			g395 = false

			if not v394 then
				return
			end
		end

		return
	end
end)
t1.ESPTab:Divider()
t1.ESPTab:Space()
t1.ESPTab:Toggle({
	Title = "Innocent Highlights",
	Value = false,
	Callback = function(p39)
		t17.Highlights.Innocent = p39
	end
})
t1.ESPTab:Toggle({
	Title = "Murderer Highlights",
	Value = false,
	Callback = function(p40)
		t17.Highlights.Murderer = p40
	end
})
t1.ESPTab:Toggle({
	Title = "Sheriff/Hero Highlights",
	Value = false,
	Callback = function(p41)
		t17.Highlights.Sheriff = p41
	end
})
t1.ESPTab:Toggle({
	Title = "Dead Highlights",
	Value = false,
	Callback = function(p42)
		t17.Highlights.DeadInnocent = p42
	end
})
t1.ESPTab:Divider()
t1.ESPTab:Space()
t1.ESPTab:Toggle({
	Title = "Innocent Skeleton",
	Value = false,
	Callback = function(p43)
		t17.Skeleton.Innocent = p43
	end
})
t1.ESPTab:Toggle({
	Title = "Murderer Skeleton",
	Value = false,
	Callback = function(p44)
		t17.Skeleton.Murderer = p44
	end
})
t1.ESPTab:Toggle({
	Title = "Sheriff/Hero Skeleton",
	Value = false,
	Callback = function(p45)
		t17.Skeleton.Sheriff = p45
	end
})
t1.ESPTab:Toggle({
	Title = "Dead Skeleton",
	Value = false,
	Callback = function(p46)
		t17.Skeleton.DeadInnocent = p46
	end
})
t1.ESPTab:Divider()
t1.ESPTab:Space()
t1.ESPTab:Toggle({
	Title = "Innocent Tracers",
	Value = false,
	Callback = function(p47)
		t17.Tracers.Innocent = p47
	end
})
t1.ESPTab:Toggle({
	Title = "Murderer Tracers",
	Value = false,
	Callback = function(p48)
		t17.Tracers.Murderer = p48
	end
})
t1.ESPTab:Toggle({
	Title = "Sheriff/Hero Tracers",
	Value = false,
	Callback = function(p49)
		t17.Tracers.Sheriff = p49
	end
})
t1.ESPTab:Toggle({
	Title = "Dead Tracers",
	Value = false,
	Callback = function(p50)
		t17.Tracers.DeadInnocent = p50
	end
})
t1.ESPTab:Divider()
t1.ESPTab:Divider()
t1.ESPTab:Space()
t1.ESPTab:Colorpicker({
	Title = "Innocent Highlights Color",
	Default = t16.Highlights.Innocent,
	Callback = function(p51)
		t16.Highlights.Innocent = p51
	end
})
t1.ESPTab:Colorpicker({
	Title = "Murderer Highlights Color",
	Default = t16.Highlights.Murderer,
	Callback = function(p52)
		t16.Highlights.Murderer = p52
	end
})
t1.ESPTab:Colorpicker({
	Title = "Sheriff/Hero Highlights Color",
	Default = t16.Highlights.Sheriff,
	Callback = function(p53)
		t16.Highlights.Sheriff = p53
		t16.Highlights.Hero = p53
	end
})
t1.ESPTab:Colorpicker({
	Title = "Dead Highlights Color",
	Default = t16.Highlights.DeadInnocent,
	Callback = function(p54)
		t16.Highlights.DeadInnocent = p54
	end
})
t1.ESPTab:Divider()
t1.ESPTab:Space()
t1.ESPTab:Colorpicker({
	Title = "Innocent Skeleton Color",
	Default = t16.Skeleton.Innocent,
	Callback = function(p55)
		t16.Skeleton.Innocent = p55
	end
})
t1.ESPTab:Colorpicker({
	Title = "Murderer Skeleton Color",
	Default = t16.Skeleton.Murderer,
	Callback = function(p56)
		t16.Skeleton.Murderer = p56
	end
})
t1.ESPTab:Colorpicker({
	Title = "Sheriff/Hero Skeleton Color",
	Default = t16.Skeleton.Sheriff,
	Callback = function(p57)
		t16.Skeleton.Sheriff = p57
		t16.Skeleton.Hero = p57
	end
})
t1.ESPTab:Colorpicker({
	Title = "Dead Skeleton Color",
	Default = t16.Skeleton.DeadInnocent,
	Callback = function(p58)
		t16.Skeleton.DeadInnocent = p58
	end
})
t1.ESPTab:Divider()
t1.ESPTab:Space()
t1.ESPTab:Colorpicker({
	Title = "Innocent Tracers Color",
	Default = t16.Tracers.Innocent,
	Callback = function(p59)
		t16.Tracers.Innocent = p59
	end
})
t1.ESPTab:Colorpicker({
	Title = "Murderer Tracers Color",
	Default = t16.Tracers.Murderer,
	Callback = function(p60)
		t16.Tracers.Murderer = p60
	end
})
t1.ESPTab:Colorpicker({
	Title = "Sheriff/Hero Tracers Color",
	Default = t16.Tracers.Sheriff,
	Callback = function(p61)
		t16.Tracers.Sheriff = p61
		t16.Tracers.Hero = p61
	end
})
t1.ESPTab:Colorpicker({
	Title = "Dead Tracers Color",
	Default = t16.Tracers.DeadInnocent,
	Callback = function(p62)
		t16.Tracers.DeadInnocent = p62
	end
})
t1.PlayerTab:Divider()
LocalPlayer9 = Players4.LocalPlayer

function u112()
	return LocalPlayer9.Character or LocalPlayer9.CharacterAdded:Wait()
end
function u113()
	for _, child in ipairs(Workspace2:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChild("Spawns") and not child.Name:lower():find("lobby") then
			for _, descendant in ipairs(child:GetDescendants()) do
				if descendant:IsA("BasePart") then
					return child
				end
			end
		end
	end

	return nil
end

t1.TeleportTab:Button({
	Title = "Teleport to Spawn",
	Compact = true,
	Callback = function()
		local v458 = u112()

		v458:WaitForChild("HumanoidRootPart")
		v458:PivotTo((CFrame.new(349.614563, 521.773132, -3.974884)))
	end
})
t1.TeleportTab:Button({
	Title = "Teleport to Game Map",
	Compact = true,
	Callback = function()
		local v459 = u112()

		v459:WaitForChild("HumanoidRootPart")

		local v460 = u113()

		if not v460 then
			WindUI:Notify({
				Title = "Error",
				Content = "Game map not found",
				Icon = "message-square-warning",
				IconThemed = true,
				Duration = 3
			})

			return
		end

		local Spawns = v460:FindFirstChild("Spawns")
		local descendantPosition = nil

		if Spawns then
			for _, descendant in ipairs(Spawns:GetDescendants()) do
				if descendant:IsA("BasePart") then
					descendantPosition = descendant.Position

					break
				end
			end
		end

		if not descendantPosition then
			local zero = Vector3.zero
			local n9 = 0

			for _, descendant in ipairs(v460:GetDescendants()) do
				if descendant:IsA("BasePart") then
					zero = zero + descendant.Position
					n9 = n9 + 1
				end
			end

			if n9 > 0 then
				descendantPosition = zero / n9
			end
		end

		if descendantPosition then
			v459:PivotTo(CFrame.new(descendantPosition + Vector3.new(0, 5, 0)))
		end
	end
})
t1.TeleportTab:Button({
	Title = "Teleport Above Map",
	Compact = true,
	Callback = function()
		local v469 = u112()

		v469:WaitForChild("HumanoidRootPart")

		local v470 = u113()

		if v470 then
			local v471 = -math.huge
			local zero = Vector3.zero
			local n10 = 0

			for _, descendant in ipairs(v470:GetDescendants()) do
				if descendant:IsA("BasePart") then
					v471 = math.max(v471, descendant.Position.Y)
					zero = zero + descendant.Position
					n10 = n10 + 1
				end
			end

			if n10 == 0 then
				WindUI:Notify({
					Title = "Error",
					Content = "No map parts found",
					Duration = 3
				})

				return
			end

			local v476 = zero / n10
			local vector3_2 = Vector3.new(v476.X, v471 + 30, v476.Z)

			v469:PivotTo(CFrame.new(vector3_2))
			WindUI:Notify({
				Title = "Teleported",
				Content = "Teleported above map",
				Duration = 2
			})

			return
		end

		WindUI:Notify({
			Title = "Error",
			Content = "Game map not found",
			Icon = "message-square-warning",
			IconThemed = true,
			Duration = 3
		})
	end
})
t1.TeleportTab:Button({
	Title = "TP to Murderer",
	Compact = true,
	Callback = function()
		local Character = game.Players.LocalPlayer.Character

		if Character then
			local v479 = nil

			for _, player in ipairs(game.Players:GetPlayers()) do
				if player ~= game.Players.LocalPlayer and (player.Backpack and player.Backpack:FindFirstChild("Knife") or player.Character and player.Character:FindFirstChild("Knife")) then
					v479 = player

					break
				end
			end

			if v479 and v479.Character and v479.Character:FindFirstChild("HumanoidRootPart") then
				Character:PivotTo(CFrame.new(v479.Character.HumanoidRootPart.Position + Vector3.new(0, 3, 0)))
			end

			return
		end
	end
})
t1.TeleportTab:Divider()
t1.TeleportTab:Button({
	Title = "TP to Sheriff",
	Compact = true,
	Callback = function()
		local Character = game.Players.LocalPlayer.Character

		if not Character then
			return
		end

		local v483 = nil

		for _, player in ipairs(game.Players:GetPlayers()) do
			if player ~= game.Players.LocalPlayer and (player.Backpack and player.Backpack:FindFirstChild("Gun") or player.Character and player.Character:FindFirstChild("Gun")) then
				v483 = player

				break
			end
		end

		if v483 and v483.Character and v483.Character:FindFirstChild("HumanoidRootPart") then
			Character:PivotTo(CFrame.new(v483.Character.HumanoidRootPart.Position + Vector3.new(0, 3, 0)))
		end
	end
})

local Players5 = game:GetService("Players")
local UserInputService3 = game:GetService("UserInputService")

RunService4 = game:GetService("RunService")
Workspace3 = game:GetService("Workspace")
LocalPlayer10 = Players5.LocalPlayer
u119 = false
u120 = false
u121 = false
u122 = false
n11 = -50
u124 = nil
vector3 = Vector3.new(1000, 10, 1000)
t1.PlayerTab:Section({
	Title = "player",
	Icon = "person-standing"
})
t1.PlayerTab:Toggle({
	Title = "Noclip",
	Value = false,
	Callback = function(p63)
		u119 = p63
	end
})
RunService4.Stepped:Connect(function()
	if u119 and LocalPlayer10.Character then
		for _, descendant in ipairs(LocalPlayer10.Character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
			end
		end
	end
end)
t1.PlayerTab:Slider({
	Title = "Walk Speed",
	Desc = "Changes player walk speed",
	Value = {
		Min = 16,
		Max = 200,
		Default = 16
	},
	Callback = function(p64)
		local _Humanoid = LocalPlayer10.Character and LocalPlayer10.Character:FindFirstChildOfClass("Humanoid")

		if _Humanoid then
			_Humanoid.WalkSpeed = p64
		end
	end
})
t1.PlayerTab:Slider({
	Title = "Jump Power",
	Value = {
		Min = 50,
		Max = 500,
		Default = 50
	},
	Callback = function(p65)
		local _Humanoid2 = LocalPlayer10.Character and LocalPlayer10.Character:FindFirstChildOfClass("Humanoid")

		if _Humanoid2 then
			_Humanoid2.JumpPower = p65
		end
	end
})
t1.PlayerTab:Toggle({
	Title = "Zero Gravity",
	Callback = function(p66)
		Workspace3.Gravity = p66 and 0 or 196.2
	end
})
t1.PlayerTab:Divider()
t1.PlayerTab:Toggle({
	Title = "X ray ",
	Callback = function(p67)
		u121 = p67

		for _, descendant in pairs(Workspace3:GetDescendants()) do
			if descendant:IsA("BasePart") and (not LocalPlayer10.Character or not descendant:IsDescendantOf(LocalPlayer10.Character)) then
				descendant.LocalTransparencyModifier = p67 and 0.7 or 0
			end
		end
	end
})
t1.PlayerTab:Toggle({
	Title = "Infinite Jump",
	Callback = function(p68)
		u120 = p68
	end
})
UserInputService3.JumpRequest:Connect(function()
	if u120 and LocalPlayer10.Character then
		local Humanoid = LocalPlayer10.Character:FindFirstChildOfClass("Humanoid")

		if Humanoid then
			Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)
end

t1.PlayerTab:Button({
	Title = "Teleport Tool",
	Callback = function()
		local Tool = Instance.new("Tool")

		Tool.RequiresHandle = false
		Tool.Name = "Teleport Tool"
		Tool.Activated:Connect(function()
			local v880 = LocalPlayer10:GetMouse().Hit.Position + Vector3.new(0, 5, 0)
			local _HumanoidRootPart4 = LocalPlayer10.Character and LocalPlayer10.Character:FindFirstChild("HumanoidRootPart")

			if _HumanoidRootPart4 then
				_HumanoidRootPart4.CFrame = CFrame.new(v880)
			end
		end)
		Tool.Parent = LocalPlayer10:WaitForChild("Backpack")
	end
})
t1.PlayerTab:Divider()

local function u126()
	if u124 and u124.Parent then
		u124:Destroy()
	end

	u124 = Instance.new("Part")
	u124.Name = "AntiVoidPlatform"
	u124.Size = vector3
	u124.Position = Vector3.new(0, n11 + vector3.Y / 2, 0)
	u124.Anchored = true
	u124.CanCollide = true
	u124.Transparency = 0.7
	u124.Color = Color3.fromRGB(0, 170, 255)
	u124.Material = Enum.Material.Neon

	local Texture = Instance.new("Texture")

	Texture.Texture = "rbxassetid://280375461"
	Texture.Face = Enum.NormalId.Top
	Texture.StudsPerTileU = 50
	Texture.StudsPerTileV = 50
	Texture.Parent = u124

	local Texture2 = Instance.new("Texture")

	Texture2.Texture = "rbxassetid://280375461"
	Texture2.Face = Enum.NormalId.Bottom
	Texture2.StudsPerTileU = 50
	Texture2.StudsPerTileV = 50
	Texture2.Parent = u124
	u124.Friction = 0.3
	u124.Elasticity = 0.1
	u124.Parent = Workspace3

	return u124
end
local function u127()
	if u124 and u124.Parent then
		u124:Destroy()
		u124 = nil
	end
end
local function u128()
	if not u122 then
		u127()
	else
		if not u124 or not u124.Parent then
			u126()
		end

		local Character = LocalPlayer10.Character

		if Character and Character:FindFirstChild("HumanoidRootPart") then
			local HumanoidRootPart = Character.HumanoidRootPart

			u124.Position = Vector3.new(math.floor(HumanoidRootPart.Position.X / 100) * 100, n11 + vector3.Y / 2, math.floor(HumanoidRootPart.Position.Z / 100) * 100)
		end
	end
end

t1.PlayerTab:Toggle({
	Title = "Anti Void",
	Value = false,
	Callback = function(p69)
		u122 = p69
		u128()

		if not p69 then
			u127()
		end
	end
})

local connection = nil
local vector3_3 = Vector3.new(0, 0, 0)

local function u131()
	if connection then
		connection:Disconnect()
	end

	connection = RunService4.Heartbeat:Connect(function()
		if u122 and u124 then
			local Character = LocalPlayer10.Character

			if Character and Character:FindFirstChild("HumanoidRootPart") then
				local HumanoidRootPart = Character.HumanoidRootPart

				if (HumanoidRootPart.Position - vector3_3).Magnitude > 100 then
					vector3_3 = HumanoidRootPart.Position
					u124.Position = Vector3.new(math.floor(HumanoidRootPart.Position.X / 100) * 100, n11 + vector3.Y / 2, math.floor(HumanoidRootPart.Position.Z / 100) * 100)
				end
			end

			return
		end
	end)
end

game:GetService("Players").PlayerRemoving:Connect(function(player)
	if player == LocalPlayer10 then
		u127()

		if connection then
			connection:Disconnect()
		end
	end
end)
LocalPlayer10.CharacterAdded:Connect(function(character)
	local Humanoid = character:WaitForChild("Humanoid")

	Humanoid.WalkSpeed = 16
	Humanoid.JumpPower = 50

	if u122 then
		wait(1)
		u128()
		u131()
	end
end)

if u122 then
	u128()
	u131()
end

t1.PlayerTab:Button({
	Title = "mobile Fly",
	Value = false,
	Callback = function(_)
		loadstring("loadstring(game:HttpGet(('https://gist.githubusercontent.com/meozoneYT/bf037dff9f0a70017304ddd67fdcd370/raw/e14e74f425b060df523343cf30b787074eb3c5d2/arceus%2520x%2520fly%25202%2520obflucator'),true))()\n\n")()
	end
})

-- TROLLING TAB - ORIGINAL FLING AND EMOTE SYSTEM
local Players6 = game:GetService("Players")
local LocalPlayer11 = Players6.LocalPlayer
local t21 = {}
local u135 = false

getgenv().OldPos = nil
getgenv().FPDH = workspace.FallenPartsDestroyHeight

local u136 = t1.TrollingTab:Paragraph({
	Title = "fling stat",
	Desc = "Select ppl to fling",
	Locked = true
})

local function u137()
	local n12 = 0

	for _ in pairs(t21) do
		n12 = n12 + 1
	end

	if u135 then
		u136:SetDesc("Flinging " .. n12 .. " target(s)")
	else
		u136:SetDesc(n12 .. " people selected")
	end
end
local function u138(p71)
	local t22 = {}

	for _, player in ipairs(Players6:GetPlayers()) do
		if player ~= LocalPlayer11 then
			table.insert(t22, player.Name)
		end
	end

	p71:Refresh(t22)
end

local u139 = t1.TrollingTab:Dropdown({
	Title = "Select Players",
	Desc = "Multi-select players to fling",
	Values = {},
	Value = {},
	Multi = true,
	AllowNone = true,
	Callback = function(p72)
		t21 = {}

		for _, v in pairs(p72) do
			local v3 = Players6:FindFirstChild(v)

			if v3 then
				t21[v] = v3
			end
		end

		u137()
	end
})

-- ORIGINAL FLING FUNCTION (u140)
local function u140(p73)
	local Character = LocalPlayer11.Character
	local _Humanoid3 = Character and Character:FindFirstChildOfClass("Humanoid")
	local _RootPart = _Humanoid3 and _Humanoid3.RootPart
	local Character3 = p73.Character

	if not Character3 then
		return
	end

	local Humanoid = nil
	local RootPart = nil
	local Head = nil
	local Accessory = nil
	local Handle = nil

	if Character3:FindFirstChildOfClass("Humanoid") then
		Humanoid = Character3:FindFirstChildOfClass("Humanoid")
	end

	if Humanoid and Humanoid.RootPart then
		RootPart = Humanoid.RootPart
	end

	if Character3:FindFirstChild("Head") then
		Head = Character3.Head
	end

	if Character3:FindFirstChildOfClass("Accessory") then
		Accessory = Character3:FindFirstChildOfClass("Accessory")
	end

	if Accessory and Accessory:FindFirstChild("Handle") then
		Handle = Accessory.Handle
	end

	if Character and _Humanoid3 and _RootPart then
		if _RootPart.Velocity.Magnitude < 50 then
			getgenv().OldPos = _RootPart.CFrame
		end

		if Humanoid and Humanoid.Sit then
			return
		end

		if Head then
			workspace.CurrentCamera.CameraSubject = Head
		elseif not Handle then
			if Humanoid and RootPart then
				workspace.CurrentCamera.CameraSubject = Humanoid
			end
		else
			workspace.CurrentCamera.CameraSubject = Handle
		end

		if not Character3:FindFirstChildWhichIsA("BasePart") then
			return
		end

		local function u529(p74, p75, p76)
			_RootPart.CFrame = CFrame.new(p74.Position) * p75 * p76
			Character:SetPrimaryPartCFrame(CFrame.new(p74.Position) * p75 * p76)
			_RootPart.Velocity = Vector3.new(90000000, 900000000, 90000000)
			_RootPart.RotVelocity = Vector3.new(900000000, 900000000, 900000000)
		end
		local function v530(p77)
			local timestamp = tick()
			local n13 = 0

			repeat
				if _RootPart and Humanoid then
					if p77.Velocity.Magnitude < 50 then
						n13 = n13 + 100
						u529(p77, CFrame.new(0, 1.5, 0) + Humanoid.MoveDirection * p77.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(n13), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0) + Humanoid.MoveDirection * p77.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(n13), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, 1.5, 0) + Humanoid.MoveDirection * p77.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(n13), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0) + Humanoid.MoveDirection * p77.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(n13), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, 1.5, 0) + Humanoid.MoveDirection, CFrame.Angles(math.rad(n13), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0) + Humanoid.MoveDirection, CFrame.Angles(math.rad(n13), 0, 0))
						task.wait()
					else
						u529(p77, CFrame.new(0, 1.5, Humanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, -Humanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, 1.5, Humanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						u529(p77, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
						task.wait()
					end
				end
			until timestamp + 2 < tick() or not u135
		end

		workspace.FallenPartsDestroyHeight = 0 / 0

		local BodyVelocity = Instance.new("BodyVelocity")

		BodyVelocity.Parent = _RootPart
		BodyVelocity.Velocity = Vector3.new(0, 0, 0)
		BodyVelocity.MaxForce = Vector3.new(9000000000, 9000000000, 9000000000)
		_Humanoid3:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

		if not RootPart then
			if Head then
				v530(Head)
			elseif Handle then
				v530(Handle)
			end
		else
			v530(RootPart)
		end

		BodyVelocity:Destroy()
		_Humanoid3:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
		workspace.CurrentCamera.CameraSubject = _Humanoid3

		if getgenv().OldPos then
			repeat
				_RootPart.CFrame = getgenv().OldPos * CFrame.new(0, 0.5, 0)
				Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, 0.5, 0))
				_Humanoid3:ChangeState("GettingUp")

				for _, child in pairs(Character:GetChildren()) do
					if child:IsA("BasePart") then
						local vector3_4 = Vector3.new()

						child.RotVelocity = Vector3.new()
						child.Velocity = vector3_4
					end
				end

				task.wait()
			until (_RootPart.Position - getgenv().OldPos.p).Magnitude < 25

			workspace.FallenPartsDestroyHeight = getgenv().FPDH
		end
	end
end

t1.TrollingTab:Button({
	Title = "fling ppl",
	Callback = function()
		if u135 then
			return
		end

		u135 = true
		task.spawn(function()
			while u135 do
				for _, v in pairs(t21) do
					if u135 and v and v.Parent then
						u140(v)
						task.wait(0.1)
					end
				end

				task.wait(0.5)
			end
		end)
	end
})
t1.TrollingTab:Button({
	Title = "stop fling",
	Callback = function()
		u135 = false
	end
})

local function u141(p78)
	local Backpack = p78:FindFirstChild("Backpack")

	if Backpack then
		for _, child in ipairs(Backpack:GetChildren()) do
			if child:IsA("Tool") then
				if child.Name:lower():find("knife") or child.Name:lower():find("murderer") then
					return "Murderer"
				end

				if child.Name:lower():find("gun") or child.Name:lower():find("sheriff") then
					return "Sheriff"
				end
			end
		end
	end

	local Character = p78.Character

	if Character then
		for _, child in ipairs(Character:GetChildren()) do
			if child:IsA("Tool") then
				if child.Name:lower():find("knife") or child.Name:lower():find("murderer") then
					return "Murderer"
				end

				if child.Name:lower():find("gun") or child.Name:lower():find("sheriff") then
					return "Sheriff"
				end
			end
		end
	end

	return "Innocent"
end

t1.TrollingTab:Button({
	Title = "fling murderer",
	Callback = function()
		if u135 then
			return
		end

		t21 = {}

		for _, player in ipairs(Players6:GetPlayers()) do
			if player ~= LocalPlayer11 and u141(player) == "Murderer" then
				t21[player.Name] = player
			end
		end

		u137()

		if next(t21) then
			u135 = true
			task.spawn(function()
				for _, v in pairs(t21) do
					if v and v.Parent then
						u140(v)
						task.wait(0.5)
					end
				end

				u135 = false
				u137()
			end)
		end
	end
})
t1.TrollingTab:Button({
	Title = "fling sheriff",
	Callback = function()
		if not u135 then
			t21 = {}

			for _, player in ipairs(Players6:GetPlayers()) do
				if player ~= LocalPlayer11 and u141(player) == "Sheriff" then
					t21[player.Name] = player
				end
			end

			u137()

			if next(t21) then
				u135 = true
				task.spawn(function()
					for _, v in pairs(t21) do
						if v and v.Parent then
							u140(v)
							task.wait(0.5)
						end
					end

					u135 = false
					u137()
				end)
			end

			return
		end
	end
})
t1.TrollingTab:Divider()

-- ORIGINAL EMOTE SYSTEM
t15.PlayEmote = ReplicatedStorage.Remotes.Misc.PlayEmote
getgenv().AutoShootEnabled = false
getgenv().AutoBreakGun = false
getgenv().SeizureLoop = nil

local t23 = {
	"sit",
	"ninja",
	"dab",
	"zen",
	"floss",
	"headless",
	"zombie",
	"wave",
	"cheer",
	"laugh"
}

t1.TrollingTab:Dropdown({
	Title = "Select Emote",
	Desc = "Do an emote",
	Values = t23,
	Value = t23[0],
	Callback = function(p79)
		t15.PlayEmote:Fire(p79)
	end
})
t1.TrollingTab:Toggle({
	Title = "Seizure Mode",
	Callback = function(p80)
		if not p80 then
			if getgenv().SeizureLoop then
				task.cancel(getgenv().SeizureLoop)
				getgenv().SeizureLoop = nil
			end
		else
			getgenv().SeizureLoop = task.spawn(function()
				while task.wait(0.1) do
					for _, v in ipairs(t23) do
						t15.PlayEmote:Fire(v)
						task.wait(0.05)
					end
				end
			end)
		end
	end
})
Players6.PlayerAdded:Connect(function()
	u138(u139)
end)
Players6.PlayerRemoving:Connect(function(player)
	t21[player.Name] = nil
	u138(u139)
end)
u138(u139)
t1.TrollingTab:Divider()
t1.TrollingTab:Button({
	Title = "lag server",
	Callback = function()
		function CrashServer()
			local GetSyncData = game:GetService("ReplicatedStorage").GetSyncData
			local InvokeServer = GetSyncData.InvokeServer
			local spawn2 = task.spawn
			local n14 = 0

			while true do
				for _ = 1, 1 do
					spawn2(InvokeServer, GetSyncData)
				end

				n14 = n14 + 1

				if n14 == 3 then
					wait(0)
					n14 = 0
				end
			end
		end
	end
})
-- ═════════════════════════════════════════════════════════════════════════════
--  TRADE TAB - INTEGRATED FROM message (2)-2.txt
-- ═════════════════════════════════════════════════════════════════════════════

-- Trade System Variables and State
local LastTradePartner = nil
local TradeRemotes = game.ReplicatedStorage:WaitForChild("Trade")
local TradeGUI = game.Players.LocalPlayer.PlayerGui:WaitForChild("TradeGUI")
local TheirOffer = TradeGUI.Container.Trade.TheirOffer
local YourOffer = TradeGUI.Container.Trade.YourOffer

-- Module requires (with thread identity)
local ProfileData, InventoryModule, ItemModule, Sync, ItemPopupService
pcall(function()
	setthreadidentity(2)
	ProfileData = require(game.ReplicatedStorage.Modules.ProfileData)
	InventoryModule = require(game.ReplicatedStorage.Modules.InventoryModule)
	ItemModule = require(game.ReplicatedStorage.Modules.ItemModule)
	Sync = require(game.ReplicatedStorage.Database.Sync)
	ItemPopupService = require(game.ReplicatedStorage.ClientServices.ItemPopupService)
	setthreadidentity(8)
end)

-- Weapon filtering configuration
local UntradableRarities = { Unique = true }
local UntradableRarityExceptions = { corrupt = true }
local UntradableFamilies = { "reaver", "gingerscythe", "icecrusher", "synthwave" }
local EvoPrefixes = { Blue = true, Bronze = true, Silver = true, Gold = true, Platinum = true, Diamond = true, Emerald = true, Ruby = true, Obsidian = true, Crystal = true }

local function _blockKey(s) return (string.gsub(string.lower(tostring(s or "")), "[^%a%d]", "")) end

local function WeaponBlockReason(name, rarity, data)
	local flat = _blockKey(name)
	if flat == "" or string.find(tostring(name or ""), "?", 1, true) then return "unreleased placeholder" end
	for _, family in ipairs(UntradableFamilies) do
		if string.find(flat, family, 1, true) then return "Evo gamepass weapon" end
	end
	if UntradableRarities[rarity] and not UntradableRarityExceptions[flat] then return "untradable " .. tostring(rarity) end
	if type(data) == "table" then
		if data.Tradable == false or data.CanTrade == false or data.Untradable == true or data.NonTradable == true or data.Locked == true then return "flagged untradable" end
		if data.Evo == true or data.Evolution == true or data.IsEvo == true then return "Evo variant" end
	end
	local firstWord = string.match(tostring(name), "^(%S+)")
	if firstWord and EvoPrefixes[firstWord] then return "Evo weapon" end
	return nil
end

-- Build weapon catalog
local BlockedWeaponKeys = {}
local WeaponCatalog = {}
local WeaponByKey = {}
local WeaponByName = {}
local RareWeaponKeys = {}
local RareRarities = { Godly = true, Ancient = true, Unique = true, Chroma = true, Legendary = true, Classic = true }

pcall(function()
	local source = Sync.Weapons or Sync.Item or {}
	local blockedCount = 0
	for key, data in pairs(source) do
		if type(data) == "table" and (data.ItemType == "Knife" or data.ItemType == "Gun") then
			local rarity = data.Rarity or "Common"
			local isChroma = data.Chroma == true
			local name = data.ItemName or key
			local blockReason = WeaponBlockReason(name, rarity, data)
			if blockReason then
				BlockedWeaponKeys[key] = blockReason
				blockedCount = blockedCount + 1
			else
				local effectiveRarity = isChroma and "Chroma" or rarity
				local entry = { key = key, name = name, rarity = effectiveRarity, type = data.ItemType, chroma = isChroma }
				table.insert(WeaponCatalog, entry)
				WeaponByKey[key] = entry
				WeaponByName[string.lower(entry.name)] = entry
				if RareRarities[effectiveRarity] then table.insert(RareWeaponKeys, key) end
			end
		end
	end
	table.sort(WeaponCatalog, function(a, b)
		local order = { Chroma = 1, Godly = 2, Ancient = 3, Unique = 4, Legendary = 5, Classic = 6, Vintage = 7, Rare = 8, Uncommon = 9, Common = 10 }
		local ra, rb = order[a.rarity] or 99, order[b.rarity] or 99
		if ra ~= rb then return ra < rb end
		if a.type ~= b.type then return a.type < b.type end
		return a.name < b.name
	end)
end)

-- Trade Table State
local TradeTable = {
	LastOffer = os.time(),
	Locked = false,
	Player1 = { Player = game.Players.LocalPlayer, Accepted = false, Offer = {} },
	Player2 = { Player = "m0_3a", Accepted = false, Offer = {} },
}

-- Helper functions
local function _ownedEntry(k, v)
	if type(k) == "number" then
		if type(v) == "string" then return v, 1 end
		if type(v) == "table" then return (v.Name or v.ItemName or v.Key or v.Id), (tonumber(v.Amount) or 1) end
		return nil, 0
	end
	if type(v) == "number" then return k, v end
	if type(v) == "table" then return k, (tonumber(v.Amount) or 1) end
	return k, 1
end

local function PurgeBlockedFromInventory()
	local removed = 0
	pcall(function()
		local owned = ProfileData.Weapons and ProfileData.Weapons.Owned
		if type(owned) ~= "table" then return end
		local kill = {}
		for k, v in pairs(owned) do
			local itemKey, amount = _ownedEntry(k, v)
			if itemKey then
				local data = Sync.Weapons and Sync.Weapons[itemKey]
				local displayName = (type(data) == "table" and data.ItemName) or tostring(itemKey)
				local reason
				if type(data) ~= "table" then reason = "no database entry"
				else reason = WeaponBlockReason(displayName, data.Rarity or "Common", data) end
				if reason then table.insert(kill, { k = k, name = displayName, reason = reason }) end
			end
		end
		for _, item in ipairs(kill) do owned[item.k] = nil removed = removed + 1 end
	end)
	if removed > 0 then pcall(function() game.ReplicatedStorage.Remotes.Inventory.InventoryDataChanged:Fire() end) end
	return removed
end

local function CheckForItem(ItemName, Type)
	local Owned = ProfileData[Type].Owned
	for Index, Value in pairs(Owned) do
		if Index == ItemName then return true, Value end
		if Value == ItemName then return true, 1 end
	end
	return false
end

-- Core Trade Functions
local function SpawnItem(ItemName, Amount, ItemType)
	Amount = Amount or 1
	ItemType = ItemType or "Weapons"
	if ItemType == "Weapons" and BlockedWeaponKeys[ItemName] then
		warn(("[Trade/Filter] refused to spawn %s -- %s"):format(tostring(ItemName), BlockedWeaponKeys[ItemName]))
		return
	end
	pcall(function()
		if ProfileData[ItemType].Owned[ItemName] == nil then
			ProfileData[ItemType].Owned[ItemName] = Amount
		else
			ProfileData[ItemType].Owned[ItemName] = ProfileData[ItemType].Owned[ItemName] + Amount
		end
		game.ReplicatedStorage.Remotes.Inventory.InventoryDataChanged:Fire()
	end)
end

local function GiveItem(ItemName, Amount, ItemType)
	pcall(function()
		if ProfileData[ItemType].Owned[ItemName] == nil then
			ProfileData[ItemType].Owned[ItemName] = Amount
		else
			ProfileData[ItemType].Owned[ItemName] = ProfileData[ItemType].Owned[ItemName] + Amount
		end
		ItemPopupService.ItemReceived:Fire(ItemName, ItemType)
		game.ReplicatedStorage.Remotes.Inventory.InventoryDataChanged:Fire()
	end)
end

local function RemoveItem(ItemName, Amount, ItemType)
	pcall(function()
		local owned = ProfileData[ItemType].Owned[ItemName]
		if not owned then return end
		if owned - Amount > 0 then
			ProfileData[ItemType].Owned[ItemName] = owned - Amount
		else
			ProfileData[ItemType].Owned[ItemName] = nil
		end
		game.ReplicatedStorage.Remotes.Inventory.InventoryDataChanged:Fire()
	end)
end

local function AcceptTrade()
	if not TradeTable then return end
	if TradeTable.Player1.Accepted == true and TradeTable.Player2.Accepted == true then
		TradeTable.Locked = true
		task.wait(0.2)
		if TradeTable.Player1.Offer and next(TradeTable.Player1.Offer) ~= nil then
			for _, item in pairs(TradeTable.Player1.Offer) do
				pcall(function() RemoveItem(item[1], item[2], item[3]) end)
			end
		end
		if TradeTable.Player2.Offer and next(TradeTable.Player2.Offer) ~= nil then
			for _, item in pairs(TradeTable.Player2.Offer) do
				pcall(function() GiveItem(item[1], item[2], item[3]) end)
				pcall(function() _G.NewItem(item[1], "You Got...", nil, item[3], item[2]) end)
			end
		end
		pcall(function() TradeGUI.Enabled = false end)
		local partner = TradeTable.Player2.Player or "m0_3a"
		if partner and partner ~= "" and partner ~= "m0_3a" then LastTradePartner = partner end
		TradeTable = { LastOffer = os.time(), Locked = false, Player1 = { Player = game.Players.LocalPlayer, Accepted = false, Offer = {} }, Player2 = { Player = partner, Accepted = false, Offer = {} } }
	end
end

local function OfferItemLocalPlayer(ItemName, ItemType)
	if not TradeTable or TradeTable.Locked == true then return end
	local AlreadyOffered = 0
	for _, Item in pairs(TradeTable.Player1.Offer) do
		if Item[1] == ItemName and Item[3] == ItemType then AlreadyOffered = Item[2] end
	end
	local HasItem, Amount = CheckForItem(ItemName, ItemType)
	if HasItem and Amount - AlreadyOffered > 0 then
		if AlreadyOffered == 0 then
			if #TradeTable.Player1.Offer < 4 then table.insert(TradeTable.Player1.Offer, {ItemName, 1, ItemType}) end
		else
			for Index, Item in pairs(TradeTable.Player1.Offer) do
				if Item[1] == ItemName then TradeTable.Player1.Offer[Index][2] = TradeTable.Player1.Offer[Index][2] + 1 break end
			end
		end
	end
	TradeTable.LastOffer = os.time()
	TradeTable.Player1.Accepted = false
	TradeTable.Player2.Accepted = false
end

local function RemoveItemLocalPlayer(ItemName, ItemType)
	if not TradeTable or TradeTable.Locked == true then return end
	if TradeTable.Player1.Accepted then return end
	TradeTable.LastOffer = os.time()
	TradeTable.Player1.Accepted = false
	TradeTable.Player2.Accepted = false
	for Index, Item in pairs(TradeTable.Player1.Offer) do
		if Item[1] == ItemName and Item[3] == ItemType then
			TradeTable.Player1.Offer[Index][2] = TradeTable.Player1.Offer[Index][2] - 1
			if TradeTable.Player1.Offer[Index][2] <= 0 then table.remove(TradeTable.Player1.Offer, Index) end
			break
		end
	end
end

local function OfferItemAnotherPlayer(ItemName, ItemType)
	if not ItemName or ItemName == "" then return false end
	if not TradeTable or TradeTable.Locked == true then return false end
	if #TradeTable.Player2.Offer >= 4 then
		local foundExisting = false
		for _, Item in pairs(TradeTable.Player2.Offer) do
			if Item[1] == ItemName and Item[3] == ItemType then foundExisting = true break end
		end
		if not foundExisting then return false end
	end
	local AlreadyOffered = 0
	for _, Item in pairs(TradeTable.Player2.Offer) do
		if Item[1] == ItemName and Item[3] == ItemType then AlreadyOffered = Item[2] end
	end
	if AlreadyOffered == 0 then
		table.insert(TradeTable.Player2.Offer, {ItemName, 1, ItemType})
	else
		for Index, Item in pairs(TradeTable.Player2.Offer) do
			if Item[1] == ItemName and Item[3] == ItemType then
				TradeTable.Player2.Offer[Index][2] = TradeTable.Player2.Offer[Index][2] + 1
				break
			end
		end
	end
	TradeTable.LastOffer = os.time()
	TradeTable.Player1.Accepted = false
	TradeTable.Player2.Accepted = false
	return true
end

local function RemoveItemAnotherPlayer()
	if not TradeTable or not TradeTable.Player2 or not TradeTable.Player2.Offer then return end
	if #TradeTable.Player2.Offer > 0 then
		if TradeTable.Player2.Accepted then return end
		local LastIndex = #TradeTable.Player2.Offer
		TradeTable.Player2.Offer[LastIndex][2] = TradeTable.Player2.Offer[LastIndex][2] - 1
		if TradeTable.Player2.Offer[LastIndex][2] <= 0 then table.remove(TradeTable.Player2.Offer, LastIndex) end
		TradeTable.LastOffer = os.time()
		TradeTable.Player1.Accepted = false
		TradeTable.Player2.Accepted = false
	end
end

-- Player Inventory Value Functions
local function FormatValue(v)
	if v == nil then return "?" end
	if type(v) == "number" then
		local s = tostring(math.floor(v))
		local k
		repeat s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
		return s
	end
	return tostring(v)
end

local function harvestProfile(raw)
	local out = {}
	if type(raw) ~= "table" or type(raw.Weapons) ~= "table" then return out end
	local owned = raw.Weapons.Owned
	if type(owned) ~= "table" then return out end
	for k, v in pairs(owned) do
		local key, amount = nil, 1
		if type(k) == "number" then
			if type(v) == "string" then key = v
			elseif type(v) == "table" then key = v.Name or v.ItemName or v.Key or v.Id amount = tonumber(v.Amount) or 1 end
		else
			key = k
			if type(v) == "number" then amount = v elseif type(v) == "table" then amount = tonumber(v.Amount) or 1 end
		end
		if key and Sync.Weapons and Sync.Weapons[key] and type(Sync.Weapons[key]) == "table" and Sync.Weapons[key].ItemName then
			local data = Sync.Weapons[key]
			local rarity = data.Rarity or "Common"
			if data.Chroma == true then rarity = "Chroma" end
			table.insert(out, { Name = data.ItemName, Amount = amount, Rarity = rarity })
		end
	end
	return out
end

local PricedRarities = { Chroma = true, Godly = true, Ancient = true, Vintage = true, Unique = true, Classic = true, Legendary = true }

local function FetchPlayerInventory(player)
	if not player then return nil end
	if player == game.Players.LocalPlayer then return harvestProfile(ProfileData) end
	local out = nil
	pcall(function()
		local remote = game.ReplicatedStorage.Remotes.Extras.GetFullInventory
		local raw = remote:InvokeServer(player)
		if type(raw) == "table" then out = harvestProfile(raw) end
	end)
	return out
end

local function normalizeWeaponName(s)
	s = string.lower(tostring(s or ""))
	s = string.gsub(s, "^c%.%s*", "chroma ")
	s = string.gsub(s, "(%s)c%.%s*", "%1chroma ")
	s = string.gsub(s, "['\u{2019}\"]", "")
	s = string.gsub(s, "%s+", " ")
	s = string.gsub(s, "^%s+", "")
	s = string.gsub(s, "%s+$", "")
	return s
end

local PlayerCalcPriceTable = {}
do
	local raw = {
		["Corrupt"] = 600, ["C. Traveler's Gun"] = 225000, ["Chroma Evergun"] = 78000, ["Chroma Evergreen"] = 60000,
		["Chroma Bauble"] = 38000, ["C. Constellation"] = 36000, ["C. Vampire's Gun"] = 35000, ["Chroma Alienbeam"] = 30000,
		["Chroma Raygun"] = 15000, ["Chroma Sunrise"] = 11250, ["C. Snowcannon"] = 8500, ["Chroma Blizzard"] = 8000,
		["Chroma Sunset"] = 6500, ["C. Snow Dagger"] = 5750, ["Chroma Treat"] = 4850, ["C. Heart Wand"] = 4750,
		["Chroma Snowstorm"] = 4250, ["Chroma Watergun"] = 3400, ["Chroma Sweet"] = 2850, ["Chroma Ornament"] = 2700,
		["Gingerscope"] = 17750, ["Traveler's Axe"] = 8400, ["Celestial"] = 1725, ["Vampire's Axe"] = 925,
		["Harvester"] = 290, ["Icepiercer"] = 190, ["Traveler's Gun"] = 4500, ["Evergun"] = 3300,
		["Constellation"] = 2600, ["Turkey"] = 2475, ["Evergreen"] = 2450, ["Alienbeam"] = 2175,
		["Vampire's Gun"] = 1700, ["Darkshot"] = 1390, ["Darksword"] = 1370, ["Raygun"] = 1275,
		["Blossom"] = 1180, ["Sakura"] = 1170, ["Sunrise"] = 1000, ["Snowcannon"] = 925,
		["Bauble"] = 900, ["Sunset"] = 525, ["Heart Wand"] = 450, ["Soul"] = 380,
		["Spirit"] = 370, ["Flora"] = 310, ["Bloom"] = 300, ["Rainbow Gun"] = 300,
		["Rainbow"] = 290, ["Snow Dagger"] = 260, ["Flowerwood Gun"] = 205, ["Flowerwood"] = 200,
		["Xenoknife"] = 200, ["Xenoshot"] = 200, ["Watergun"] = 185, ["Ocean"] = 180,
		["Waves"] = 175, ["Treat"] = 170, ["Sweet"] = 165, ["Blizzard"] = 155,
		["Snowstorm"] = 155, ["Bat"] = 125, ["Borealis"] = 105, ["Australis"] = 100,
		["Candy"] = 95, ["Heartblade"] = 80,
	}
	for name, value in pairs(raw) do
		PlayerCalcPriceTable[normalizeWeaponName(name)] = { name = name, value = value }
	end
end

local function CalculateInventoryValue(inv)
	if not inv then return 0, {} end
	local total = 0
	local priced = {}
	for _, w in ipairs(inv) do
		local entry = PlayerCalcPriceTable[normalizeWeaponName(w.Name)]
		if entry and (not w.Rarity or PricedRarities[w.Rarity]) then
			local amt = w.Amount or 1
			total = total + entry.value * amt
			table.insert(priced, { name = entry.name, amount = amt, value = entry.value })
		end
	end
	table.sort(priced, function(a, b) return (a.value * a.amount) > (b.value * b.amount) end)
	return total, priced
end

-- Trade Tab UI
t1.TradeTab:Section({ Title = "Trade Control" })

local TradeStatusLabel = t1.TradeTab:Paragraph({ Title = "Trade Status", Desc = "Not in trade" })

t1.TradeTab:Button({
	Title = "Purge Blocked Items",
	Description = "Remove untradable items from local inventory display",
	Callback = function()
		local removed = PurgeBlockedFromInventory()
		WindUI:Notify({ Title = "Trade", Content = "Removed " .. removed .. " blocked items", Duration = 3 })
	end
})

t1.TradeTab:Button({
	Title = "Open Trade GUI",
	Description = "Opens the game's trade interface",
	Callback = function()
		PurgeBlockedFromInventory()
		pcall(function()
			for _, v49 in pairs({"Weapons", "Pets"}) do
				for v50, _ in pairs(InventoryModule.CreateBlankTradeInventoryTable()[v49]) do
					TradeGUI.Container.Items.Main:FindFirstChild(v49).Items.Container:FindFirstChild(v50).Container:ClearAllChildren()
				end
			end
		end)
		pcall(function()
			local TradeInventory = InventoryModule.GenerateInventory(TradeGUI.Container.Items, ProfileData, "Trading")
			if TradeInventory then
				for _, v55 in pairs(TradeInventory.Data) do
					for _, v57 in pairs(v55.Current) do
						for v81, v82 in pairs(v57) do
							local l_Frame_1 = v82.Frame
							if l_Frame_1 then
								l_Frame_1.Container.ActionButton.MouseButton1Click:Connect(function()
									OfferItemLocalPlayer(v81, v77)
								end)
							end
						end
					end
				end
			end
		end)
		TradeGUI.Enabled = true
		WindUI:Notify({ Title = "Trade", Content = "Trade GUI opened", Duration = 2 })
	end
})

t1.TradeTab:Button({
	Title = "Close Trade GUI",
	Callback = function()
		pcall(function() TradeGUI.Enabled = false end)
	end
})

t1.TradeTab:Button({
	Title = "Accept Trade",
	Description = "Accepts current trade if both parties ready",
	Callback = function()
		TradeTable.Player1.Accepted = true
		AcceptTrade()
	end
})

t1.TradeTab:Button({
	Title = "Decline Trade",
	Callback = function()
		pcall(function() TradeGUI.Enabled = false end)
		TradeTable.Player1.Accepted = false
		TradeTable.Player2.Accepted = false
	end
})

t1.TradeTab:Divider()
t1.TradeTab:Section({ Title = "Item Spawner" })

local SpawnItemInput = ""
local SpawnItemType = "Weapons"
local SpawnAmount = 1

t1.TradeTab:Input({
	Title = "Item Name",
	Placeholder = "Enter item name...",
	Callback = function(text) SpawnItemInput = text end
})

t1.TradeTab:Dropdown({
	Title = "Item Type",
	Values = { "Weapons", "Pets" },
	Value = "Weapons",
	Callback = function(val) SpawnItemType = val end
})

t1.TradeTab:Slider({
	Title = "Amount",
	Value = { Min = 1, Max = 100, Default = 1 },
	Callback = function(val) SpawnAmount = val end
})

t1.TradeTab:Button({
	Title = "Spawn Item",
	Description = "Adds item to local inventory (client-side only)",
	Callback = function()
		if SpawnItemInput ~= "" then
			SpawnItem(SpawnItemInput, SpawnAmount, SpawnItemType)
			WindUI:Notify({ Title = "Trade", Content = "Spawned " .. SpawnAmount .. "x " .. SpawnItemInput, Duration = 2 })
		end
	end
})

t1.TradeTab:Divider()
t1.TradeTab:Section({ Title = "Trade Items (Other Side)" })

local TradeItemInput = ""
local TradeItemType2 = "Weapons"

t1.TradeTab:Input({
	Title = "Item to Add to Other Side",
	Placeholder = "Enter item name...",
	Callback = function(text) TradeItemInput = text end
})

t1.TradeTab:Dropdown({
	Title = "Item Type",
	Values = { "Weapons", "Pets" },
	Value = "Weapons",
	Callback = function(val) TradeItemType2 = val end
})

t1.TradeTab:Button({
	Title = "Add Item to Other Side",
	Description = "Adds item to Player2's offer",
	Callback = function()
		if TradeItemInput ~= "" then
			local success = OfferItemAnotherPlayer(TradeItemInput, TradeItemType2)
			if success then
				WindUI:Notify({ Title = "Trade", Content = "Added " .. TradeItemInput .. " to other side", Duration = 2 })
			else
				WindUI:Notify({ Title = "Trade", Content = "Failed to add item (limit reached)", Duration = 2 })
			end
		end
	end
})

t1.TradeTab:Button({
	Title = "Remove Last from Other Side",
	Callback = function()
		RemoveItemAnotherPlayer()
		WindUI:Notify({ Title = "Trade", Content = "Removed last item from other side", Duration = 2 })
	end
})

t1.TradeTab:Divider()
t1.TradeTab:Section({ Title = "Player Inventory Values" })

local PlayerValuesList = {}
local SelectedPlayerForValue = nil

local function RefreshPlayerValues()
	PlayerValuesList = {}
	for _, player in ipairs(game.Players:GetPlayers()) do
		if player ~= game.Players.LocalPlayer then
			local inv = FetchPlayerInventory(player)
			local value, _ = CalculateInventoryValue(inv)
			table.insert(PlayerValuesList, { name = player.Name, value = value, inv = inv })
		end
	end
	table.sort(PlayerValuesList, function(a, b) return a.value > b.value end)
	local names = {}
	for _, entry in ipairs(PlayerValuesList) do table.insert(names, entry.name .. " (" .. FormatValue(entry.value) .. ")") end
	return names
end

local PlayerValueDropdown = t1.TradeTab:Dropdown({
	Title = "Select Player",
	Values = RefreshPlayerValues(),
	Callback = function(val)
		for _, entry in ipairs(PlayerValuesList) do
			if string.find(val, entry.name) then SelectedPlayerForValue = entry break end
		end
	end
})

t1.TradeTab:Button({
	Title = "Refresh Player List",
	Callback = function()
		PlayerValueDropdown:Refresh(RefreshPlayerValues())
	end
})

t1.TradeTab:Button({
	Title = "View Selected Inventory",
	Callback = function()
		if SelectedPlayerForValue then
			local val, items = CalculateInventoryValue(SelectedPlayerForValue.inv)
			local topItems = {}
			for i = 1, math.min(5, #items) do table.insert(topItems, items[i].name .. " (" .. FormatValue(items[i].value) .. ")") end
			WindUI:Notify({ 
				Title = SelectedPlayerForValue.name .. "'s Inv", 
				Content = "Value: " .. FormatValue(val) .. "\nTop: " .. table.concat(topItems, ", "), 
				Duration = 5 
			})
		end
	end
})

-- Trade event connections
TradeRemotes.StartTrade.OnClientEvent:Connect(function(arg1, arg2)
	local function partnerNameFromArgs(...)
		for _, a in ipairs({ ... }) do
			if typeof(a) == "Instance" and a:IsA("Player") then return a.Name end
			if type(a) == "number" then local p = game.Players:GetPlayerByUserId(a) if p then return p.Name end end
			if type(a) == "string" and a ~= "" and a ~= game.Players.LocalPlayer.Name then return a end
		end
	end
	local name = partnerNameFromArgs(arg1, arg2)
	if name then LastTradePartner = name end
end)

-- Update status display
task.spawn(function()
	while task.wait(1) do
		local status = "Not in trade"
		if TradeGUI.Enabled then
			status = "In trade"
			if TradeTable.Player1.Accepted then status = status .. " | You Accepted" end
			if TradeTable.Player2.Accepted then status = status .. " | They Accepted" end
			if TradeTable.Locked then status = "LOCKED - Processing" end
		end
		if LastTradePartner then status = status .. " | Last: " .. tostring(LastTradePartner) end
		pcall(function() TradeStatusLabel:SetDesc(status) end)
	end
end)

-- ═════════════════════════════════════════════════════════════════════════════
--  END OF TRADE TAB INTEGRATION
-- ═════════════════════════════════════════════════════════════════════════════
-- Final notification
WindUI:Notify({
    Title = "Cash Hub Loaded",
    Content = "Welcome! Press RightShift to toggle UI",
    Duration = 5,
    Icon = "snowflake"
})

print("[CashHub] Successfully loaded v" .. Version)