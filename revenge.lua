-- Revenge Tool v4 FINAL — dark anime, profiles, optimized
-- built by olivia — https://discord.gg/ojailbreaks
-- universal Roblox R15/R6: Da Hood, Brutal PVP, etc.

print("[Revenge] script starting load...")

-- ================= KEY SYSTEM =================
-- keys.json on GitHub stores SHA256 HASHES only. Public viewers see noise.
local KEYS_URL = "https://raw.githubusercontent.com/drenchedinmolly-svg/revenge/main/keys.json"

-- SHA256 (pure Luau)
local function sha256(msg)
    local k = {0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}
    local h = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
    local origBits = #msg * 8
    msg = msg .. string.char(0x80)
    while (#msg % 64) ~= 56 do msg = msg .. string.char(0) end
    msg = msg .. string.pack(">I8", origBits)
    for i = 1, #msg, 64 do
        local w = {}
        for j = 0, 15 do w[j+1] = string.unpack(">I4", msg, i + j*4) end
        for j = 17, 64 do
            local x = w[j-15]
            local s0 = bit32.bxor(bit32.rrotate(x,7), bit32.rrotate(x,18), bit32.rshift(x,3))
            local y = w[j-2]
            local s1 = bit32.bxor(bit32.rrotate(y,17), bit32.rrotate(y,19), bit32.rshift(y,10))
            w[j] = (w[j-16] + s0 + w[j-7] + s1) % 0x100000000
        end
        local a,b,c,d,e,f,g,hh = h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8]
        for j = 1, 64 do
            local S1 = bit32.bxor(bit32.rrotate(e,6), bit32.rrotate(e,11), bit32.rrotate(e,25))
            local ch = bit32.bxor(bit32.band(e,f), bit32.band(bit32.bnot(e),g))
            local t1 = (hh + S1 + ch + k[j] + w[j]) % 0x100000000
            local S0 = bit32.bxor(bit32.rrotate(a,2), bit32.rrotate(a,13), bit32.rrotate(a,22))
            local mj = bit32.bxor(bit32.band(a,b), bit32.band(a,c), bit32.band(b,c))
            local t2 = (S0 + mj) % 0x100000000
            hh=g; g=f; f=e; e=(d+t1)%0x100000000
            d=c; c=b; b=a; a=(t1+t2)%0x100000000
        end
        h[1]=(h[1]+a)%0x100000000; h[2]=(h[2]+b)%0x100000000
        h[3]=(h[3]+c)%0x100000000; h[4]=(h[4]+d)%0x100000000
        h[5]=(h[5]+e)%0x100000000; h[6]=(h[6]+f)%0x100000000
        h[7]=(h[7]+g)%0x100000000; h[8]=(h[8]+hh)%0x100000000
    end
    return string.format("%08x%08x%08x%08x%08x%08x%08x%08x", h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8])
end

local VALID_HASHES = {}
pcall(function()
    local raw = game:HttpGet(KEYS_URL)
    local data = game:GetService("HttpService"):JSONDecode(raw)
    if data and data.hashes then
        for _,h in ipairs(data.hashes) do VALID_HASHES[h:lower()] = true end
    end
end)

local AUTH_FILE = "RevengeTool/auth.txt"
local function tryStoredKey()
    if not (readfile and isfile) then return false end
    if not isfile(AUTH_FILE) then return false end
    local ok, saved = pcall(readfile, AUTH_FILE)
    if not ok or not saved or saved == "" then return false end
    local h = sha256(saved):lower()
    return VALID_HASHES[h] == true
end
local function saveKey(k)
    if not writefile then return end
    if makefolder and not isfolder("RevengeTool") then pcall(makefolder, "RevengeTool") end
    pcall(writefile, AUTH_FILE, k)
end

local function keyPrompt()
    if getgenv().RevengeToolAuth then return true end
    if tryStoredKey() then
        getgenv().RevengeToolAuth = true
        return true
    end
    local ok=false; local done=false
    local sg=Instance.new("ScreenGui")
    sg.Name="RevengeKeyGate"; sg.IgnoreGuiInset=true; sg.ResetOnSpawn=false
    pcall(function() sg.Parent=game:GetService("CoreGui") end)
    if not sg.Parent then sg.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui") end
    local bg=Instance.new("Frame",sg); bg.Size=UDim2.new(1,0,1,0)
    bg.BackgroundColor3=Color3.fromRGB(8,6,12); bg.BackgroundTransparency=0.15; bg.BorderSizePixel=0
    local card=Instance.new("Frame",sg)
    card.Size=UDim2.new(0,340,0,180); card.Position=UDim2.new(0.5,-170,0.5,-90)
    card.BackgroundColor3=Color3.fromRGB(16,13,22); card.BorderSizePixel=0
    local c=Instance.new("UICorner",card); c.CornerRadius=UDim.new(0,10)
    local s=Instance.new("UIStroke",card); s.Color=Color3.fromRGB(190,20,60); s.Thickness=1
    local t=Instance.new("TextLabel",card)
    t.Size=UDim2.new(1,-20,0,28); t.Position=UDim2.new(0,10,0,12)
    t.BackgroundTransparency=1; t.Text="REVENGE  //  enter key"
    t.TextColor3=Color3.fromRGB(235,230,240); t.Font=Enum.Font.Code; t.TextSize=14
    t.TextXAlignment=Enum.TextXAlignment.Left
    local sub=Instance.new("TextLabel",card)
    sub.Size=UDim2.new(1,-20,0,16); sub.Position=UDim2.new(0,10,0,40)
    sub.BackgroundTransparency=1; sub.Text="built by olivia · .gg/ojailbreaks"
    sub.TextColor3=Color3.fromRGB(130,130,140); sub.Font=Enum.Font.Code; sub.TextSize=10
    sub.TextXAlignment=Enum.TextXAlignment.Left
    local tb=Instance.new("TextBox",card)
    tb.Size=UDim2.new(1,-20,0,32); tb.Position=UDim2.new(0,10,0,68)
    tb.BackgroundColor3=Color3.fromRGB(28,22,38); tb.TextColor3=Color3.fromRGB(235,230,240)
    tb.PlaceholderText="paste key here"; tb.Text=""
    tb.Font=Enum.Font.Code; tb.TextSize=12; tb.BorderSizePixel=0; tb.ClearTextOnFocus=false
    local tc=Instance.new("UICorner",tb); tc.CornerRadius=UDim.new(0,5)
    local err=Instance.new("TextLabel",card)
    err.Size=UDim2.new(1,-20,0,14); err.Position=UDim2.new(0,10,0,106)
    err.BackgroundTransparency=1; err.Text=""
    err.TextColor3=Color3.fromRGB(230,60,80); err.Font=Enum.Font.Code; err.TextSize=10
    err.TextXAlignment=Enum.TextXAlignment.Left
    local btn=Instance.new("TextButton",card)
    btn.Size=UDim2.new(1,-20,0,32); btn.Position=UDim2.new(0,10,0,128)
    btn.BackgroundColor3=Color3.fromRGB(190,20,60); btn.TextColor3=Color3.fromRGB(255,255,255)
    btn.Text="UNLOCK"; btn.Font=Enum.Font.Code; btn.TextSize=12
    btn.BorderSizePixel=0; btn.AutoButtonColor=true
    local bc=Instance.new("UICorner",btn); bc.CornerRadius=UDim.new(0,5)
    local function check()
        local k=tb.Text
        if k ~= "" then
            local h = sha256(k):lower()
            if VALID_HASHES[h] then
                saveKey(k)
                ok=true; done=true; sg:Destroy(); return
            end
        end
        err.Text="// invalid key — join discord for one"
        tb.Text=""
    end
    btn.MouseButton1Click:Connect(check)
    tb.FocusLost:Connect(function(enter) if enter then check() end end)
    while not done do task.wait() end
    getgenv().RevengeToolAuth = ok
    return ok
end

if not keyPrompt() then return end
-- ================= END KEY SYSTEM =================

if getgenv().RevengeTool then
    pcall(function() getgenv().RevengeTool.Destroy() end)
end
getgenv().RevengeTool = { conns = {}, drawings = {}, hookInstalled = false }

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local CoreGui          = game:GetService("CoreGui")
local HttpService      = game:GetService("HttpService")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end)

-- forward declarations
local applySkyPreset
local triggerHeld=false
local themeTargets = {}  -- { {obj=Instance, prop="BackgroundColor3" or "Color" or "ImageColor3" or "TextColor3"} }
local function registerTheme(obj, prop) table.insert(themeTargets, {obj=obj, prop=prop}) end
local function applyGuiAccent()
    local c = Color3.fromRGB(Config.GuiAccentR, Config.GuiAccentG, Config.GuiAccentB)
    for _,t in ipairs(themeTargets) do
        pcall(function() t.obj[t.prop] = c end)
    end
end

------------------------------------------------------------
-- THEME
------------------------------------------------------------
local Theme = {
    BG=Color3.fromRGB(10,8,14), Panel=Color3.fromRGB(16,13,22), PanelAlt=Color3.fromRGB(22,18,30),
    Border=Color3.fromRGB(80,20,55), Accent=Color3.fromRGB(190,20,60), Accent2=Color3.fromRGB(120,30,160),
    Text=Color3.fromRGB(235,230,240), TextDim=Color3.fromRGB(150,140,160), TextMuted=Color3.fromRGB(95,85,110),
    Good=Color3.fromRGB(80,220,160), Bad=Color3.fromRGB(230,60,80),
}

------------------------------------------------------------
-- DEFAULT CONFIG
------------------------------------------------------------
local function defaultConfig()
    return {
        AimEnabled=true, AimMode="Hold", AimKeyName="MB2",
        AimKeyKind="MB2",  -- "MB1"|"MB2"|"MB3"|"KEY"
        AimKeyCode="MouseButton2",
        AimPart="Head", FOV=120, Smooth=0.22, WallCheck=true, TeamCheck=false,
        Prediction=0.165, ShowFOV=true,
        SilentEnabled=false, SilentFOV=80, SilentPart="Head",
        ESPEnabled=true, ESPBox=true, ESPName=true, ESPDistance=true, ESPHealth=true,
        ESPTracer=false, ESPSkeleton=false, TracerOrigin="Bottom", MaxDistance=2000,
        ESPRefresh=1,  -- update every N frames
        ColorVisibleR=190, ColorVisibleG=20, ColorVisibleB=60,
        ColorHiddenR=255,  ColorHiddenG=200, ColorHiddenB=40,
        ColorFOVR=190, ColorFOVG=20, ColorFOVB=60,
        MenuKeyCode="RightShift", MenuKeyName="RightShift",
        ProfileName="default",
        TriggerEnabled=false, TriggerFOV=8, TriggerDelay=0.08, TriggerIgnoreFF=true,
        TriggerHoldOnly=true, TriggerKey="T", TriggerKeyName="T",
        TriggerJitter=0.03,
        InfJump=false, NoClip=false, JumpReset=false, JumpResetKey="N", JumpResetKeyName="N",
        AntiSpectate=false, HumanizeAim=true,
        SpeedEnabled=false, SpeedValue=32,
        FlyEnabled=false, FlySpeed=60, FlyKey="F", FlyKeyName="F",
        SkyPreset="Default",
        AntiAimEnabled=false, AntiAimMode="Spin",
        PurpleTint=false, TintIntensity=1, Saturation=0, TimeOfDay=14,
        TintR=180, TintG=100, TintB=255, SkyTint=false,
        HardLock=false,
        SkinMode="Off", SkinInvisible=false, SkinScale=1,
        GuiAccentR=190, GuiAccentG=20, GuiAccentB=60,
        BGImageID="", BGDim=0.55, PanelTrans=0.35,
        SpinbotEnabled=false, SpinbotSpeed=30,
        HitboxEnabled=false, HitboxSize=10, HitboxTrans=0.7,
        FullBright=false, NoFog=false, LowGfx=false,
    }
end

local Config = defaultConfig()

local function cfgColor(prefix) return Color3.fromRGB(Config[prefix.."R"], Config[prefix.."G"], Config[prefix.."B"]) end
local function setCfgColor(prefix, c) Config[prefix.."R"]=math.floor(c.R*255); Config[prefix.."G"]=math.floor(c.G*255); Config[prefix.."B"]=math.floor(c.B*255) end

local function resolveKey(kind, name)
    if kind=="MB1" then return Enum.UserInputType.MouseButton1 end
    if kind=="MB2" then return Enum.UserInputType.MouseButton2 end
    if kind=="MB3" then return Enum.UserInputType.MouseButton3 end
    return Enum.KeyCode[name] or Enum.KeyCode.Unknown
end
local function resolveMenuKey() return Enum.KeyCode[Config.MenuKeyCode] or Enum.KeyCode.RightShift end

local State = { Aiming=false, ToggleAim=false, CurrentTarget=nil, SilentTarget=nil, Rebinding=nil }

------------------------------------------------------------
-- FILE SYSTEM — profiles
------------------------------------------------------------
local FS_OK = (writefile and readfile and isfile and listfiles and makefolder) ~= nil
local FOLDER = "RevengeTool"

local function ensureFolder()
    if FS_OK and not isfolder(FOLDER) then pcall(makefolder, FOLDER) end
end
local function profilePath(name) return FOLDER .. "/" .. name .. ".json" end

local function saveProfile(name)
    if not FS_OK then return false, "executor lacks file API" end
    ensureFolder()
    local ok, data = pcall(HttpService.JSONEncode, HttpService, Config)
    if not ok then return false, "encode fail" end
    local w = pcall(writefile, profilePath(name), data)
    return w, w and "saved" or "write fail"
end

local function loadProfile(name)
    if not FS_OK then return false, "executor lacks file API" end
    if not isfile(profilePath(name)) then return false, "profile not found" end
    local data = readfile(profilePath(name))
    local ok, parsed = pcall(HttpService.JSONDecode, HttpService, data)
    if not ok then return false, "parse fail" end
    local d = defaultConfig()
    for k,v in pairs(parsed) do d[k] = v end
    Config = d
    return true, "loaded"
end

local function listProfiles()
    if not FS_OK then return {} end
    ensureFolder()
    local out = {}
    for _, p in ipairs(listfiles(FOLDER)) do
        local n = p:match("[\\/]([^\\/]+)%.json$")
        if n then table.insert(out, n) end
    end
    return out
end

local function deleteProfile(name)
    if not FS_OK then return end
    if isfile(profilePath(name)) then pcall(delfile, profilePath(name)) end
end

-- auto-load last profile
pcall(function()
    if FS_OK and isfile(profilePath("default")) then loadProfile("default") end
end)

------------------------------------------------------------
-- HELPERS
------------------------------------------------------------
local function trackDraw(d) table.insert(getgenv().RevengeTool.drawings, d); return d end
local function newDraw(class, props)
    local d = Drawing.new(class); for k,v in pairs(props) do d[k]=v end; return trackDraw(d)
end

local function getChar(plr)
    local c = plr.Character; if not c then return nil end
    local hum = c:FindFirstChildOfClass("Humanoid")
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return nil end
    return c, hum, hrp
end
local function getPart(char,n) return char:FindFirstChild(n) or char:FindFirstChild("HumanoidRootPart") end

local function worldToViewport(pos)
    local v, on = Camera:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), on
end

-- reusable raycast params
local RP = RaycastParams.new()
RP.FilterType = Enum.RaycastFilterType.Exclude

local function isVisible(targetPart)
    RP.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
    local origin = Camera.CFrame.Position
    local hit = Workspace:Raycast(origin, targetPart.Position - origin, RP)
    if not hit then return true end
    return hit.Instance:IsDescendantOf(targetPart.Parent)
end

local function sameTeam(plr)
    if not Config.TeamCheck then return false end
    if plr.Team and LocalPlayer.Team then return plr.Team == LocalPlayer.Team end
    return false
end

------------------------------------------------------------
-- TARGET PICK
------------------------------------------------------------
local function pickTarget(partName, fov)
    local best, bestDist = nil, fov
    local mousePos = UserInputService:GetMouseLocation()
    local plrs = Players:GetPlayers()
    for i = 1, #plrs do
        local plr = plrs[i]
        if plr ~= LocalPlayer and not sameTeam(plr) then
            local char = getChar(plr)
            if char then
                local part = getPart(char, partName)
                local screen, on = worldToViewport(part.Position)
                if on then
                    local dist = (screen - mousePos).Magnitude
                    if dist < bestDist then
                        if not Config.WallCheck or isVisible(part) then
                            best, bestDist = part, dist
                        end
                    end
                end
            end
        end
    end
    return best
end

------------------------------------------------------------
-- FOV CIRCLE
------------------------------------------------------------
local FOVCircle = newDraw("Circle", {
    Thickness=1, NumSides=96, Radius=120, Filled=false, Visible=false,
    Color=Color3.new(1,1,1), Transparency=0.85,
})
local function updateFOV()
    local on = Config.ShowFOV and (Config.AimEnabled or Config.SilentEnabled)
    FOVCircle.Visible=on; FOVCircle.Radius=Config.FOV
    FOVCircle.Color=cfgColor("ColorFOV")
    FOVCircle.Position=UserInputService:GetMouseLocation()
end

------------------------------------------------------------
-- AIM
------------------------------------------------------------
local function aimActive()
    if not Config.AimEnabled then return false end
    if Config.AimMode=="Always" then return true end
    if Config.AimMode=="Toggle" then return State.ToggleAim end
    return State.Aiming
end

local function targetStillValid(part)
    if not part or not part.Parent then return false end
    local plr = Players:GetPlayerFromCharacter(part.Parent)
    if not plr then return false end
    local char,hum = getChar(plr)
    if not char or not hum or hum.Health<=0 then return false end
    return true
end

local function aimStep()
    if not aimActive() then State.CurrentTarget=nil; return end
    local tgt
    if Config.HardLock and targetStillValid(State.CurrentTarget) then
        tgt = State.CurrentTarget
    else
        tgt = pickTarget(Config.AimPart, Config.FOV)
    end
    State.CurrentTarget = tgt
    if not tgt then return end
    local vel = tgt.AssemblyLinearVelocity or Vector3.zero
    local worldAim = tgt.Position + vel * Config.Prediction
    local screen, on = worldToViewport(worldAim); if not on then return end
    local mousePos = UserInputService:GetMouseLocation()
    local delta = screen - mousePos
    local step = delta * (1 - Config.Smooth)
    if Config.HumanizeAim then
        step = step + Vector2.new((math.random()-0.5)*0.6, (math.random()-0.5)*0.6)
    end
    if mousemoverel then mousemoverel(step.X, step.Y) end
end

------------------------------------------------------------
-- SILENT AIM (one-shot hook)
------------------------------------------------------------
local function silentUpdate()
    if not Config.SilentEnabled then State.SilentTarget=nil; return end
    State.SilentTarget = pickTarget(Config.SilentPart, Config.SilentFOV)
end

if hookmetamethod and not getgenv().RevengeTool.hookInstalled then
    local oldNC; oldNC = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod and getnamecallmethod() or ""
        if Config.SilentEnabled and State.SilentTarget and m == "Raycast" and self == Workspace then
            local args = {...}
            local origin = args[1]
            if typeof(origin) == "Vector3" then
                return oldNC(self, origin, State.SilentTarget.Position - origin, args[3])
            end
        end
        return oldNC(self, ...)
    end)
    getgenv().RevengeTool.hookInstalled = true
end

------------------------------------------------------------
-- ESP (throttled)
------------------------------------------------------------
local Skel = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local ESPCache = {}

local function buildESP(plr)
    local p = {
        BoxOut=newDraw("Square",{Thickness=3,Filled=false,Visible=false,Color=Color3.new(),Transparency=1}),
        Box   =newDraw("Square",{Thickness=1,Filled=false,Visible=false,Color=Color3.new(1,1,1),Transparency=1}),
        Name  =newDraw("Text",  {Size=14,Center=true,Outline=true,Visible=false,Color=Color3.new(1,1,1),Font=2}),
        Dist  =newDraw("Text",  {Size=12,Center=true,Outline=true,Visible=false,Color=Theme.TextDim,Font=2}),
        HPBack=newDraw("Square",{Thickness=1,Filled=true, Visible=false,Color=Color3.new(),Transparency=1}),
        HPBar =newDraw("Square",{Thickness=1,Filled=true, Visible=false,Color=Theme.Good,Transparency=1}),
        Tracer=newDraw("Line",  {Thickness=1,Visible=false,Color=Color3.new(1,1,1),Transparency=1}),
        Skel={},
    }
    for _=1,#Skel do
        table.insert(p.Skel, newDraw("Line",{Thickness=1,Visible=false,Color=Color3.new(1,1,1),Transparency=1}))
    end
    ESPCache[plr]=p
end

local function hideESP(p)
    p.Box.Visible=false; p.BoxOut.Visible=false
    p.Name.Visible=false; p.Dist.Visible=false
    p.HPBack.Visible=false; p.HPBar.Visible=false
    p.Tracer.Visible=false
    for _,l in ipairs(p.Skel) do l.Visible=false end
end
local function killESP(plr)
    local p=ESPCache[plr]; if not p then return end
    for _,d in pairs({p.Box,p.BoxOut,p.Name,p.Dist,p.HPBack,p.HPBar,p.Tracer}) do d:Remove() end
    for _,l in ipairs(p.Skel) do l:Remove() end
    ESPCache[plr]=nil
end
local function tracerOrigin()
    local vs=Camera.ViewportSize
    if Config.TracerOrigin=="Top" then return Vector2.new(vs.X/2,0) end
    if Config.TracerOrigin=="Middle" then return Vector2.new(vs.X/2,vs.Y/2) end
    if Config.TracerOrigin=="Mouse" then return UserInputService:GetMouseLocation() end
    return Vector2.new(vs.X/2,vs.Y)
end

local function updateESP()
    local colVis = cfgColor("ColorVisible")
    local colHid = cfgColor("ColorHidden")
    local plrs = Players:GetPlayers()
    for i = 1, #plrs do
        local plr = plrs[i]
        if plr ~= LocalPlayer then
            if not ESPCache[plr] then buildESP(plr) end
            local p = ESPCache[plr]
            if not Config.ESPEnabled then hideESP(p); continue end
            local char, hum, hrp = getChar(plr)
            if not char then hideESP(p); continue end
            local head = char:FindFirstChild("Head") or hrp

            local topPos,onTop = worldToViewport(head.Position + Vector3.new(0,0.5,0))
            local botPos,onBot = worldToViewport(hrp.Position - Vector3.new(0,3,0))
            if not (onTop and onBot) then hideESP(p); continue end

            local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
            if dist > Config.MaxDistance then hideESP(p); continue end

            local col = isVisible(head) and colVis or colHid
            local h = math.abs(botPos.Y - topPos.Y); local w = h * 0.55
            local o = Vector2.new(topPos.X - w/2, topPos.Y)

            p.Box.Visible=Config.ESPBox; p.BoxOut.Visible=Config.ESPBox
            if Config.ESPBox then
                p.Box.Size=Vector2.new(w,h); p.Box.Position=o; p.Box.Color=col
                p.BoxOut.Size=p.Box.Size; p.BoxOut.Position=p.Box.Position
            end
            p.Name.Visible=Config.ESPName
            if Config.ESPName then
                p.Name.Text=plr.DisplayName~="" and plr.DisplayName or plr.Name
                p.Name.Position=Vector2.new(topPos.X,topPos.Y-16); p.Name.Color=col
            end
            p.Dist.Visible=Config.ESPDistance
            if Config.ESPDistance then
                p.Dist.Text=string.format("[%dm]",math.floor(dist))
                p.Dist.Position=Vector2.new(topPos.X,botPos.Y+2)
            end
            if Config.ESPHealth and hum.MaxHealth>0 then
                local hp=math.clamp(hum.Health/hum.MaxHealth,0,1)
                p.HPBack.Visible=true; p.HPBack.Size=Vector2.new(3,h); p.HPBack.Position=Vector2.new(o.X-6,o.Y)
                p.HPBar.Visible=true; p.HPBar.Size=Vector2.new(3,h*hp); p.HPBar.Position=Vector2.new(o.X-6,o.Y+h*(1-hp))
                p.HPBar.Color=Color3.fromRGB(math.floor(255*(1-hp)),math.floor(255*hp),40)
            else p.HPBack.Visible=false; p.HPBar.Visible=false end
            if Config.ESPTracer then
                p.Tracer.Visible=true; p.Tracer.From=tracerOrigin()
                p.Tracer.To=Vector2.new(botPos.X,botPos.Y); p.Tracer.Color=col
            else p.Tracer.Visible=false end
            if Config.ESPSkeleton then
                for i,pr in ipairs(Skel) do
                    local a=char:FindFirstChild(pr[1]); local b=char:FindFirstChild(pr[2])
                    local line=p.Skel[i]
                    if a and b then
                        local pa,oa=worldToViewport(a.Position); local pb,ob=worldToViewport(b.Position)
                        if oa and ob then line.Visible=true; line.From=pa; line.To=pb; line.Color=col
                        else line.Visible=false end
                    else line.Visible=false end
                end
            else for _,l in ipairs(p.Skel) do l.Visible=false end end
        end
    end
end
Players.PlayerRemoving:Connect(killESP)

------------------------------------------------------------
-- GUI
------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name="RevengeTool"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent=CoreGui end)
if not gui.Parent then gui.Parent=LocalPlayer:WaitForChild("PlayerGui") end

getgenv().RevengeTool.Destroy = function()
    gui:Destroy()
    for _,d in ipairs(getgenv().RevengeTool.drawings) do pcall(function() d:Remove() end) end
    getgenv().RevengeTool.drawings={}
end

local function corner(p,r) local c=Instance.new("UICorner",p); c.CornerRadius=UDim.new(0,r or 6); return c end
local function stroke(p,col,th,tr)
    local s=Instance.new("UIStroke",p); s.Color=col or Theme.Border; s.Thickness=th or 1
    s.Transparency=tr or 0; s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; return s
end

local root=Instance.new("Frame",gui)
root.Size=UDim2.new(0,420,0,470); root.Position=UDim2.new(0,50,0.5,-235)
root.BackgroundColor3=Theme.BG; root.BorderSizePixel=0
root.Active=true; root.Draggable=true
corner(root,12)
local rootStroke=stroke(root,Theme.Border,1,0.3)
registerTheme(rootStroke,"Color")

local grad=Instance.new("UIGradient",root)
local bgImg=Instance.new("ImageLabel",root)
bgImg.ZIndex=0; bgImg.Size=UDim2.new(1,0,1,0); bgImg.BackgroundTransparency=1
bgImg.ImageTransparency=1; bgImg.ScaleType=Enum.ScaleType.Crop; bgImg.BorderSizePixel=0
corner(bgImg,12)
local bgDim=Instance.new("Frame",root)
bgDim.ZIndex=0; bgDim.Size=UDim2.new(1,0,1,0); bgDim.BackgroundColor3=Color3.new()
bgDim.BackgroundTransparency=1; bgDim.BorderSizePixel=0; corner(bgDim,12)
local bgTargets = {}  -- sidebar + page frames registered later to fade
local function refreshBG()
    local active = Config.BGImageID ~= ""
    if active then
        bgImg.Image="rbxassetid://"..Config.BGImageID
        bgImg.ImageTransparency=0
        bgDim.BackgroundTransparency=1-Config.BGDim
    else
        bgImg.ImageTransparency=1; bgDim.BackgroundTransparency=1
    end
    for _,f in ipairs(bgTargets) do
        pcall(function() f.BackgroundTransparency = active and Config.PanelTrans or 0 end)
    end
end
refreshBG()

local grad=Instance.new("UIGradient",root)
grad.Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,Color3.fromRGB(14,10,20)),
    ColorSequenceKeypoint.new(0.5,Color3.fromRGB(10,8,14)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(20,8,22)),
}; grad.Rotation=135

local glow=Instance.new("Frame",root)
glow.ZIndex=0; glow.Size=UDim2.new(1,20,1,20); glow.Position=UDim2.new(0,-10,0,-10)
glow.BackgroundTransparency=1
local glowS=stroke(glow,Theme.Accent,2,0.85); corner(glow,16)

local tb=Instance.new("Frame",root)
tb.Size=UDim2.new(1,0,0,44); tb.BackgroundColor3=Theme.Panel; tb.BorderSizePixel=0
corner(tb,12)
local tbMask=Instance.new("Frame",tb)
tbMask.Size=UDim2.new(1,0,0,12); tbMask.Position=UDim2.new(0,0,1,-12)
tbMask.BackgroundColor3=Theme.Panel; tbMask.BorderSizePixel=0; tbMask.ZIndex=1
local tbGrad=Instance.new("UIGradient",tb)
tbGrad.Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,Color3.fromRGB(32,10,22)),
    ColorSequenceKeypoint.new(0.5,Color3.fromRGB(22,14,30)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(42,10,50)),
}; tbGrad.Rotation=90

local strp=Instance.new("Frame",tb)
strp.Size=UDim2.new(0,3,1,-16); strp.Position=UDim2.new(0,14,0,8)
strp.BackgroundColor3=Theme.Accent; strp.BorderSizePixel=0; corner(strp,2)
registerTheme(strp,"BackgroundColor3")

local tt=Instance.new("TextLabel",tb)
tt.Size=UDim2.new(1,-40,0,20); tt.Position=UDim2.new(0,26,0,6)
tt.BackgroundTransparency=1; tt.Text="REVENGE"; tt.TextColor3=Theme.Text
tt.TextXAlignment=Enum.TextXAlignment.Left; tt.Font=Enum.Font.Code; tt.TextSize=16

local tsub=Instance.new("TextLabel",tb)
tsub.Size=UDim2.new(1,-40,0,14); tsub.Position=UDim2.new(0,26,0,24)
tsub.BackgroundTransparency=1; tsub.Text="// built by olivia  ·  .gg/ojailbreaks"
tsub.TextColor3=Theme.TextMuted; tsub.TextXAlignment=Enum.TextXAlignment.Left
tsub.Font=Enum.Font.Code; tsub.TextSize=10

local sp=Instance.new("Frame",tb)
sp.Size=UDim2.new(0,80,0,20); sp.Position=UDim2.new(1,-92,0,12)
sp.BackgroundColor3=Theme.PanelAlt; sp.BorderSizePixel=0
corner(sp,10); stroke(sp,Theme.Accent,1,0.5)
local spDot=Instance.new("Frame",sp)
spDot.Size=UDim2.new(0,6,0,6); spDot.Position=UDim2.new(0,8,0.5,-3)
spDot.BackgroundColor3=Theme.Accent; spDot.BorderSizePixel=0; corner(spDot,3)
registerTheme(spDot,"BackgroundColor3")
local spTxt=Instance.new("TextLabel",sp)
spTxt.Size=UDim2.new(1,-20,1,0); spTxt.Position=UDim2.new(0,18,0,0)
spTxt.BackgroundTransparency=1; spTxt.Text="ACTIVE"; spTxt.TextColor3=Theme.Text
spTxt.TextXAlignment=Enum.TextXAlignment.Left; spTxt.Font=Enum.Font.Code; spTxt.TextSize=10

-- sidebar
local sb=Instance.new("Frame",root)
sb.Size=UDim2.new(0,90,1,-60); sb.Position=UDim2.new(0,10,0,54)
sb.BackgroundColor3=Theme.Panel; sb.BorderSizePixel=0; corner(sb,8)
table.insert(bgTargets, sb)
local sbL=Instance.new("UIListLayout",sb)
sbL.Padding=UDim.new(0,4); sbL.SortOrder=Enum.SortOrder.LayoutOrder
sbL.HorizontalAlignment=Enum.HorizontalAlignment.Center
local sbP=Instance.new("UIPadding",sb); sbP.PaddingTop=UDim.new(0,8)

local pages,tabs={},{}
local function switchTab(name)
    for n,p in pairs(pages) do p.Visible=(n==name) end
    for n,b in pairs(tabs) do
        local on=(n==name)
        TweenService:Create(b,TweenInfo.new(0.15),
            {BackgroundColor3=on and Theme.Accent or Theme.PanelAlt}):Play()
        b.TextColor3=on and Color3.fromRGB(255,255,255) or Theme.TextDim
    end
end
local function makeTab(name)
    local b=Instance.new("TextButton",sb)
    b.Size=UDim2.new(1,-16,0,30); b.BackgroundColor3=Theme.PanelAlt
    b.BorderSizePixel=0; b.Text=name; b.Font=Enum.Font.Code; b.TextSize=11
    b.TextColor3=Theme.TextDim; b.AutoButtonColor=false; corner(b,5)
    b.MouseButton1Click:Connect(function() switchTab(name) end)
    tabs[name]=b
    local page=Instance.new("Frame",root)
    page.Size=UDim2.new(1,-120,1,-70); page.Position=UDim2.new(0,108,0,54)
    page.BackgroundColor3=Theme.Panel; page.BorderSizePixel=0; page.Visible=false
    corner(page,8)
    table.insert(bgTargets, page)
    local sc=Instance.new("ScrollingFrame",page)
    sc.Size=UDim2.new(1,-12,1,-12); sc.Position=UDim2.new(0,6,0,6)
    sc.BackgroundTransparency=1; sc.BorderSizePixel=0
    sc.ScrollBarThickness=2; sc.ScrollBarImageColor3=Theme.Accent
    sc.CanvasSize=UDim2.new(0,0,0,0); sc.AutomaticCanvasSize=Enum.AutomaticSize.Y
    local l=Instance.new("UIListLayout",sc); l.Padding=UDim.new(0,5); l.SortOrder=Enum.SortOrder.LayoutOrder
    pages[name]=page; return sc
end

-- widgets
local function cell(p,h)
    local f=Instance.new("Frame",p); f.Size=UDim2.new(1,-4,0,h or 30)
    f.BackgroundColor3=Theme.PanelAlt; f.BorderSizePixel=0
    corner(f,5); stroke(f,Color3.fromRGB(40,25,55),1,0.4); return f
end

local function makeToggle(parent,text,get,set)
    local f=cell(parent)
    local lbl=Instance.new("TextLabel",f)
    lbl.Size=UDim2.new(1,-56,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Theme.Text
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Font=Enum.Font.Code; lbl.TextSize=12
    local pill=Instance.new("Frame",f)
    pill.Size=UDim2.new(0,34,0,16); pill.Position=UDim2.new(1,-44,0.5,-8)
    pill.BackgroundColor3=Color3.fromRGB(45,30,60); pill.BorderSizePixel=0; corner(pill,8)
    local knob=Instance.new("Frame",pill)
    knob.Size=UDim2.new(0,12,0,12); knob.Position=UDim2.new(0,2,0.5,-6)
    knob.BackgroundColor3=Color3.fromRGB(200,200,210); knob.BorderSizePixel=0; corner(knob,6)
    local btn=Instance.new("TextButton",f)
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""; btn.AutoButtonColor=false
    local function r()
        local on=get()
        TweenService:Create(pill,TweenInfo.new(0.15),
            {BackgroundColor3=on and Theme.Accent or Color3.fromRGB(45,30,60)}):Play()
        TweenService:Create(knob,TweenInfo.new(0.15),
            {Position=on and UDim2.new(0,20,0.5,-6) or UDim2.new(0,2,0.5,-6)}):Play()
    end
    btn.MouseButton1Click:Connect(function() set(not get()); r() end)
    r()
end

local function makeSlider(parent,text,min,max,get,set,step)
    step=step or 1
    local f=cell(parent,46)
    local lbl=Instance.new("TextLabel",f)
    lbl.Size=UDim2.new(1,-10,0,18); lbl.Position=UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency=1; lbl.TextColor3=Theme.Text
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Font=Enum.Font.Code; lbl.TextSize=11
    local val=Instance.new("TextLabel",f)
    val.Size=UDim2.new(0,60,0,18); val.Position=UDim2.new(1,-70,0,4)
    val.BackgroundTransparency=1; val.TextColor3=Theme.Accent
    val.TextXAlignment=Enum.TextXAlignment.Right; val.Font=Enum.Font.Code; val.TextSize=11
    local bar=Instance.new("Frame",f)
    bar.Size=UDim2.new(1,-20,0,4); bar.Position=UDim2.new(0,10,1,-14)
    bar.BackgroundColor3=Color3.fromRGB(40,25,55); bar.BorderSizePixel=0; corner(bar,2)
    local fill=Instance.new("Frame",bar)
    fill.BackgroundColor3=Theme.Accent; fill.BorderSizePixel=0; corner(fill,2)
    registerTheme(fill,"BackgroundColor3")
    local fg=Instance.new("UIGradient",fill)
    fg.Color=ColorSequence.new{
        ColorSequenceKeypoint.new(0,Theme.Accent2),
        ColorSequenceKeypoint.new(1,Theme.Accent),
    }
    local function r()
        local v=get()
        local shown=(step<1) and string.format("%.2f",v) or tostring(math.floor(v))
        lbl.Text=text; val.Text=shown
        fill.Size=UDim2.new((v-min)/(max-min),0,1,0)
    end
    r()
    local drag=false
    local function doSet(x)
        local rel=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        local v=min+(max-min)*rel; v=math.floor(v/step+0.5)*step
        set(v); r()
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            drag=true; doSet(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            doSet(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end
    end)
end

local function makeDropdown(parent,text,options,get,set)
    local f=cell(parent)
    local lbl=Instance.new("TextLabel",f)
    lbl.Size=UDim2.new(0.55,0,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Theme.Text
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Font=Enum.Font.Code; lbl.TextSize=12
    local val=Instance.new("TextLabel",f)
    val.Size=UDim2.new(0.45,-16,1,0); val.Position=UDim2.new(0.55,0,0,0)
    val.BackgroundTransparency=1; val.Text=get(); val.TextColor3=Theme.Accent
    val.TextXAlignment=Enum.TextXAlignment.Right; val.Font=Enum.Font.Code; val.TextSize=12
    local btn=Instance.new("TextButton",f)
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""; btn.AutoButtonColor=false
    btn.MouseButton1Click:Connect(function()
        local cur=get(); local idx=1
        for i,o in ipairs(options) do if o==cur then idx=i; break end end
        idx=(idx%#options)+1; set(options[idx]); val.Text=options[idx]
    end)
end

local PALETTE = {
    {255,255,255},{200,200,200},{140,140,140},{70,70,70},{20,20,20},
    {255,60,60},{255,120,40},{255,200,40},{180,255,40},{60,255,100},
    {40,230,180},{40,180,255},{40,100,255},{120,60,255},{190,60,255},
    {255,60,200},{255,100,160},{120,30,55},{80,20,120},{20,60,120},
    {20,120,80},{120,100,30},{160,80,30},{100,0,0},{0,100,0},
}

local function makeColour(parent,text,prefix)
    local header=Instance.new("Frame",parent)
    header.Size=UDim2.new(1,-4,0,22); header.BackgroundTransparency=1
    local lbl=Instance.new("TextLabel",header)
    lbl.Size=UDim2.new(1,-30,1,0); lbl.Position=UDim2.new(0,2,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Theme.Text
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Font=Enum.Font.Code; lbl.TextSize=12
    local sw=Instance.new("Frame",header)
    sw.Size=UDim2.new(0,22,0,22); sw.Position=UDim2.new(1,-24,0,0)
    sw.BackgroundColor3=cfgColor(prefix); sw.BorderSizePixel=0; corner(sw,4); stroke(sw,Theme.Border,1,0.3)

    local grid=Instance.new("Frame",parent)
    grid.Size=UDim2.new(1,-4,0,100); grid.BackgroundColor3=Theme.PanelAlt; grid.BorderSizePixel=0
    corner(grid,5)
    local gl=Instance.new("UIGridLayout",grid)
    gl.CellSize=UDim2.new(0,22,0,22); gl.CellPadding=UDim2.new(0,3,0,3)
    gl.SortOrder=Enum.SortOrder.LayoutOrder
    local gp=Instance.new("UIPadding",grid)
    gp.PaddingLeft=UDim.new(0,6); gp.PaddingTop=UDim.new(0,6)

    for _,c in ipairs(PALETTE) do
        local b=Instance.new("TextButton",grid)
        b.BackgroundColor3=Color3.fromRGB(c[1],c[2],c[3])
        b.Text=""; b.AutoButtonColor=true; b.BorderSizePixel=0
        corner(b,3); stroke(b,Color3.fromRGB(10,10,10),1,0.4)
        b.MouseButton1Click:Connect(function()
            Config[prefix.."R"]=c[1]; Config[prefix.."G"]=c[2]; Config[prefix.."B"]=c[3]
            sw.BackgroundColor3=Color3.fromRGB(c[1],c[2],c[3])
            if prefix=="GuiAccent" then applyGuiAccent() end
        end)
    end
end

local function makeKeybind(parent,text,slot,getName,setKey)
    local f=cell(parent)
    local lbl=Instance.new("TextLabel",f)
    lbl.Size=UDim2.new(0.5,0,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Theme.Text
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Font=Enum.Font.Code; lbl.TextSize=12
    local btn=Instance.new("TextButton",f)
    btn.Size=UDim2.new(0,120,0,22); btn.Position=UDim2.new(1,-130,0.5,-11)
    btn.BackgroundColor3=Color3.fromRGB(30,20,40); btn.TextColor3=Theme.Accent
    btn.Text="[ "..getName().." ]"; btn.Font=Enum.Font.Code; btn.TextSize=11
    btn.AutoButtonColor=false; btn.BorderSizePixel=0; corner(btn,3); stroke(btn,Theme.Border,1,0.5)
    btn.MouseButton1Click:Connect(function()
        State.Rebinding=slot; btn.Text="[ press key... ]"; btn.TextColor3=Theme.Bad
        task.spawn(function()
            local inp=UserInputService.InputBegan:Wait()
            if State.Rebinding~=slot then return end
            if inp.KeyCode and inp.KeyCode~=Enum.KeyCode.Unknown then
                setKey("KEY", inp.KeyCode.Name, inp.KeyCode.Name)
                btn.Text="[ "..getName().." ]"
            elseif inp.UserInputType==Enum.UserInputType.MouseButton1
                or inp.UserInputType==Enum.UserInputType.MouseButton2
                or inp.UserInputType==Enum.UserInputType.MouseButton3 then
                local n=inp.UserInputType==Enum.UserInputType.MouseButton1 and "MB1"
                    or inp.UserInputType==Enum.UserInputType.MouseButton2 and "MB2" or "MB3"
                setKey(n, n, n); btn.Text="[ "..getName().." ]"
            end
            btn.TextColor3=Theme.Accent; State.Rebinding=nil
        end)
    end)
end

local function makeButton(parent,text,fn)
    local b=Instance.new("TextButton",parent)
    b.Size=UDim2.new(1,-4,0,28)
    b.BackgroundColor3=Theme.Accent; b.BorderSizePixel=0
    b.Text=text; b.TextColor3=Color3.fromRGB(255,255,255)
    b.Font=Enum.Font.Code; b.TextSize=12; b.AutoButtonColor=true
    corner(b,5)
    b.MouseButton1Click:Connect(fn)
    return b
end

------------------------------------------------------------
-- PAGES
------------------------------------------------------------
local aim=makeTab("AIM")
makeToggle(aim,"Aim Assist",function() return Config.AimEnabled end,function(v) Config.AimEnabled=v end)
makeDropdown(aim,"Mode",{"Hold","Toggle","Always"},
    function() return Config.AimMode end, function(v) Config.AimMode=v; State.ToggleAim=false end)
makeKeybind(aim,"Aim Key","Aim",
    function() return Config.AimKeyName end,
    function(kind,code,name) Config.AimKeyKind=kind; Config.AimKeyCode=code; Config.AimKeyName=name end)
makeDropdown(aim,"Target Part",{"Head","HumanoidRootPart","UpperTorso","LowerTorso"},
    function() return Config.AimPart end, function(v) Config.AimPart=v end)
makeSlider(aim,"FOV",20,400,function() return Config.FOV end,function(v) Config.FOV=v end,1)
makeSlider(aim,"Smooth",0,0.95,function() return Config.Smooth end,function(v) Config.Smooth=v end,0.01)
makeSlider(aim,"Prediction",0,0.5,function() return Config.Prediction end,function(v) Config.Prediction=v end,0.005)
makeToggle(aim,"Wall Check",function() return Config.WallCheck end,function(v) Config.WallCheck=v end)
makeToggle(aim,"Team Check",function() return Config.TeamCheck end,function(v) Config.TeamCheck=v end)
makeToggle(aim,"Show FOV",function() return Config.ShowFOV end,function(v) Config.ShowFOV=v end)
makeToggle(aim,"Hard Lock",function() return Config.HardLock end,function(v) Config.HardLock=v end)
makeToggle(aim,"Humanize Aim",function() return Config.HumanizeAim end,function(v) Config.HumanizeAim=v end)
makeToggle(aim,"Anti-Spectate",function() return Config.AntiSpectate end,function(v) Config.AntiSpectate=v end)

local silent=makeTab("SILENT")
makeToggle(silent,"Silent Aim",function() return Config.SilentEnabled end,function(v) Config.SilentEnabled=v end)
makeSlider(silent,"Silent FOV",20,400,function() return Config.SilentFOV end,function(v) Config.SilentFOV=v end,1)
makeDropdown(silent,"Silent Target",{"Head","HumanoidRootPart","UpperTorso"},
    function() return Config.SilentPart end, function(v) Config.SilentPart=v end)
local info=Instance.new("TextLabel",silent)
info.Size=UDim2.new(1,-4,0,54); info.BackgroundTransparency=1
info.Text="Silent aim hijacks the game's own\nRaycast calls. Works in most R15 PvP.\nIf it misses, game uses a different\nshoot method."
info.TextColor3=Theme.TextMuted; info.Font=Enum.Font.Code; info.TextSize=10
info.TextWrapped=true; info.TextXAlignment=Enum.TextXAlignment.Left

local esp=makeTab("ESP")
makeToggle(esp,"ESP Enabled",function() return Config.ESPEnabled end,function(v) Config.ESPEnabled=v end)
makeToggle(esp,"Box",function() return Config.ESPBox end,function(v) Config.ESPBox=v end)
makeToggle(esp,"Name",function() return Config.ESPName end,function(v) Config.ESPName=v end)
makeToggle(esp,"Distance",function() return Config.ESPDistance end,function(v) Config.ESPDistance=v end)
makeToggle(esp,"Health Bar",function() return Config.ESPHealth end,function(v) Config.ESPHealth=v end)
makeToggle(esp,"Tracer",function() return Config.ESPTracer end,function(v) Config.ESPTracer=v end)
makeToggle(esp,"Skeleton",function() return Config.ESPSkeleton end,function(v) Config.ESPSkeleton=v end)
makeDropdown(esp,"Tracer Origin",{"Top","Middle","Bottom","Mouse"},
    function() return Config.TracerOrigin end, function(v) Config.TracerOrigin=v end)
makeSlider(esp,"Max Distance",100,5000,function() return Config.MaxDistance end,function(v) Config.MaxDistance=v end,50)

local misc=makeTab("MISC")
makeToggle(misc,"Trigger Bot",function() return Config.TriggerEnabled end,function(v) Config.TriggerEnabled=v end)
makeSlider(misc,"Trigger FOV",2,40,function() return Config.TriggerFOV end,function(v) Config.TriggerFOV=v end,1)
makeSlider(misc,"Trigger Delay",0,0.5,function() return Config.TriggerDelay end,function(v) Config.TriggerDelay=v end,0.01)
makeToggle(misc,"Skip Spawn Protected",function() return Config.TriggerIgnoreFF end,function(v) Config.TriggerIgnoreFF=v end)
makeToggle(misc,"Trigger Hold Only",function() return Config.TriggerHoldOnly end,function(v) Config.TriggerHoldOnly=v end)
makeKeybind(misc,"Trigger Key","Trigger",
    function() return Config.TriggerKeyName end,
    function(kind,code,name) Config.TriggerKey=code; Config.TriggerKeyName=name end)
makeSlider(misc,"Trigger Jitter",0,0.1,function() return Config.TriggerJitter end,function(v) Config.TriggerJitter=v end,0.005)

local bgCell=cell(misc)
local bgLbl=Instance.new("TextLabel",bgCell)
bgLbl.Size=UDim2.new(0,90,1,0); bgLbl.Position=UDim2.new(0,10,0,0)
bgLbl.BackgroundTransparency=1; bgLbl.Text="BG Image ID"
bgLbl.TextColor3=Theme.Text; bgLbl.TextXAlignment=Enum.TextXAlignment.Left
bgLbl.Font=Enum.Font.Code; bgLbl.TextSize=12
local bgTB=Instance.new("TextBox",bgCell)
bgTB.Size=UDim2.new(1,-110,0,20); bgTB.Position=UDim2.new(0,100,0.5,-10)
bgTB.BackgroundColor3=Color3.fromRGB(30,20,40); bgTB.TextColor3=Theme.Text
bgTB.Text=Config.BGImageID; bgTB.PlaceholderText="paste decal id (just numbers)"
bgTB.Font=Enum.Font.Code; bgTB.TextSize=11; bgTB.ClearTextOnFocus=false
bgTB.BorderSizePixel=0; corner(bgTB,3)
bgTB.FocusLost:Connect(function() Config.BGImageID=bgTB.Text; refreshBG() end)
makeSlider(misc,"BG Dim",0,1,function() return Config.BGDim end,function(v) Config.BGDim=v; refreshBG() end,0.05)
makeSlider(misc,"Panel Transparency",0,0.9,function() return Config.PanelTrans end,function(v) Config.PanelTrans=v; refreshBG() end,0.05)

makeToggle(misc,"World Tint",function() return Config.PurpleTint end,function(v) Config.PurpleTint=v end)
makeToggle(misc,"Tint Sky Too",function() return Config.SkyTint end,function(v) Config.SkyTint=v end)
makeSlider(misc,"Tint Intensity",0,1,function() return Config.TintIntensity end,function(v) Config.TintIntensity=v end,0.05)
makeColour(misc,"Tint Color","Tint")
local fsInfo=Instance.new("TextLabel",misc)
fsInfo.Size=UDim2.new(1,-4,0,54); fsInfo.BackgroundTransparency=1
fsInfo.Text="Trigger Bot auto-clicks when a\nplayer head enters the small FOV.\nDelay = seconds between shots.\nUse with aim assist for best results."
fsInfo.TextColor3=Theme.TextMuted; fsInfo.Font=Enum.Font.Code; fsInfo.TextSize=10
fsInfo.TextWrapped=true; fsInfo.TextXAlignment=Enum.TextXAlignment.Left

local vis=makeTab("VISUAL")
makeToggle(vis,"Full Bright",function() return Config.FullBright end,function(v) Config.FullBright=v end)
makeToggle(vis,"No Fog",function() return Config.NoFog end,function(v) Config.NoFog=v end)
makeSlider(vis,"Saturation",-1,1,function() return Config.Saturation end,function(v) Config.Saturation=v end,0.05)
makeSlider(vis,"Time of Day",0,24,function() return Config.TimeOfDay end,function(v) Config.TimeOfDay=v end,0.5)
makeDropdown(vis,"Sky Preset",{"Default","Galaxy","Black","Sunset","Blood","Cyber"},
    function() return Config.SkyPreset end,
    function(v) Config.SkyPreset=v; applySkyPreset() end)

local risky=makeTab("RISKY")
local warnLbl=Instance.new("TextLabel",risky)
warnLbl.Size=UDim2.new(1,-4,0,30); warnLbl.BackgroundTransparency=1
warnLbl.Text="// RISKY — may trigger anticheat ban"
warnLbl.TextColor3=Theme.Bad; warnLbl.Font=Enum.Font.Code; warnLbl.TextSize=11
warnLbl.TextXAlignment=Enum.TextXAlignment.Left
makeToggle(risky,"Hitbox Expander [RISKY]",function() return Config.HitboxEnabled end,function(v) Config.HitboxEnabled=v end)
makeSlider(risky,"Hitbox Size",2,30,function() return Config.HitboxSize end,function(v) Config.HitboxSize=v end,1)
makeSlider(risky,"Hitbox Transparency",0,1,function() return Config.HitboxTrans end,function(v) Config.HitboxTrans=v end,0.05)
makeToggle(risky,"Walk Speed [RISKY]",function() return Config.SpeedEnabled end,function(v) Config.SpeedEnabled=v end)
makeSlider(risky,"Speed Value",16,200,function() return Config.SpeedValue end,function(v) Config.SpeedValue=v end,1)
makeToggle(risky,"Fly [RISKY]",function() return Config.FlyEnabled end,function(v) Config.FlyEnabled=v end)
makeSlider(risky,"Fly Speed",10,300,function() return Config.FlySpeed end,function(v) Config.FlySpeed=v end,1)
makeKeybind(risky,"Fly Toggle Key","Fly",
    function() return Config.FlyKeyName end,
    function(kind,code,name) Config.FlyKey=code; Config.FlyKeyName=name end)
makeToggle(risky,"Anti-Aim [RISKY]",function() return Config.AntiAimEnabled end,function(v) Config.AntiAimEnabled=v end)
makeDropdown(risky,"Anti-Aim Mode",{"Spin","Backward","Jitter","LegitYaw","Desync","Pitch"},
    function() return Config.AntiAimMode end, function(v) Config.AntiAimMode=v end)
makeToggle(risky,"Infinite Jump [RISKY]",function() return Config.InfJump end,function(v) Config.InfJump=v end)
makeToggle(risky,"No Clip [RISKY]",function() return Config.NoClip end,function(v) Config.NoClip=v end)
makeToggle(risky,"Jump Reset [RISKY]",function() return Config.JumpReset end,function(v) Config.JumpReset=v end)
makeKeybind(risky,"Jump Reset Key","JumpReset",
    function() return Config.JumpResetKeyName end,
    function(kind,code,name) Config.JumpResetKey=code; Config.JumpResetKeyName=name end)

local skin=makeTab("SKIN")
makeDropdown(skin,"Skin Mode",{"Off","Blackout","TungTung","Neon","Chrome"},
    function() return Config.SkinMode end, function(v) Config.SkinMode=v end)
makeToggle(skin,"Invisible",function() return Config.SkinInvisible end,function(v) Config.SkinInvisible=v end)
local skinInfo=Instance.new("TextLabel",skin)
skinInfo.Size=UDim2.new(1,-4,0,60); skinInfo.BackgroundTransparency=1
skinInfo.Text="Client-side only. Other players\nsee your real avatar. Blackout +\nInvisible = you fully gone on your\nown screen (keeps aim/esp working)."
skinInfo.TextColor3=Theme.TextMuted; skinInfo.Font=Enum.Font.Code; skinInfo.TextSize=10
skinInfo.TextWrapped=true; skinInfo.TextXAlignment=Enum.TextXAlignment.Left

local col=makeTab("COLORS")
makeColour(col,"Visible","ColorVisible")
makeColour(col,"Hidden","ColorHidden")
makeColour(col,"FOV","ColorFOV")
makeColour(col,"GUI Accent","GuiAccent")

local keys=makeTab("KEYS")
makeKeybind(keys,"Aim Key","Aim",
    function() return Config.AimKeyName end,
    function(kind,code,name) Config.AimKeyKind=kind; Config.AimKeyCode=code; Config.AimKeyName=name end)
makeKeybind(keys,"Menu Toggle","Menu",
    function() return Config.MenuKeyName end,
    function(kind,code,name) Config.MenuKeyCode=code; Config.MenuKeyName=name end)

local prof=makeTab("PROFILE")
local nameCell=cell(prof)
local nameLbl=Instance.new("TextLabel",nameCell)
nameLbl.Size=UDim2.new(0,80,1,0); nameLbl.Position=UDim2.new(0,10,0,0)
nameLbl.BackgroundTransparency=1; nameLbl.Text="Name"
nameLbl.TextColor3=Theme.Text; nameLbl.TextXAlignment=Enum.TextXAlignment.Left
nameLbl.Font=Enum.Font.Code; nameLbl.TextSize=12
local nameTB=Instance.new("TextBox",nameCell)
nameTB.Size=UDim2.new(1,-100,0,20); nameTB.Position=UDim2.new(0,90,0.5,-10)
nameTB.BackgroundColor3=Color3.fromRGB(30,20,40); nameTB.TextColor3=Theme.Text
nameTB.Text=Config.ProfileName; nameTB.PlaceholderText="profile name"
nameTB.Font=Enum.Font.Code; nameTB.TextSize=11; nameTB.ClearTextOnFocus=false
nameTB.BorderSizePixel=0; corner(nameTB,3)

local statusLbl=Instance.new("TextLabel",prof)
statusLbl.Size=UDim2.new(1,-4,0,18); statusLbl.BackgroundTransparency=1
statusLbl.Text=FS_OK and "" or "// executor lacks file API — profiles disabled"
statusLbl.TextColor3=FS_OK and Theme.TextDim or Theme.Bad
statusLbl.Font=Enum.Font.Code; statusLbl.TextSize=10
statusLbl.TextXAlignment=Enum.TextXAlignment.Left

makeButton(prof,"SAVE PROFILE",function()
    Config.ProfileName=nameTB.Text~="" and nameTB.Text or "default"
    local ok,msg=saveProfile(Config.ProfileName)
    statusLbl.Text=(ok and "✓ saved: " or "✗ ")..tostring(msg).." ("..Config.ProfileName..")"
    statusLbl.TextColor3=ok and Theme.Good or Theme.Bad
    pcall(function() refreshList() end)
end)
makeButton(prof,"LOAD PROFILE",function()
    local n=nameTB.Text~="" and nameTB.Text or "default"
    local ok,msg=loadProfile(n)
    if ok then
        statusLbl.Text="✓ loaded: "..n.." — press REBUILD to apply GUI"
        statusLbl.TextColor3=Theme.Good
    else
        statusLbl.Text="✗ "..tostring(msg)
        statusLbl.TextColor3=Theme.Bad
    end
end)
makeButton(prof,"DELETE PROFILE",function()
    local n=nameTB.Text~="" and nameTB.Text or "default"
    deleteProfile(n)
    statusLbl.Text="✓ deleted: "..n
    statusLbl.TextColor3=Theme.Good
end)
makeButton(prof,"REBUILD GUI",function()
    pcall(function() getgenv().RevengeTool.Destroy() end)
    loadstring(game.HttpGet and game:HttpGet("http://localhost/doesnt-matter") or "")()
    -- simpler: user just re-executes the script. Show a hint.
    statusLbl.Text="re-execute the script to rebuild"
    statusLbl.TextColor3=Theme.TextDim
end)

local profList=Instance.new("TextLabel",prof)
profList.Size=UDim2.new(1,-4,0,60); profList.BackgroundTransparency=1
profList.TextColor3=Theme.TextDim; profList.Font=Enum.Font.Code; profList.TextSize=10
profList.TextXAlignment=Enum.TextXAlignment.Left; profList.TextYAlignment=Enum.TextYAlignment.Top
profList.TextWrapped=true
local listContainer=Instance.new("Frame",prof)
listContainer.Size=UDim2.new(1,-4,0,0)
listContainer.BackgroundTransparency=1; listContainer.AutomaticSize=Enum.AutomaticSize.Y
local ll=Instance.new("UIListLayout",listContainer)
ll.Padding=UDim.new(0,3)

local function refreshList()
    for _,c in ipairs(listContainer:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local ps=listProfiles()
    if #ps==0 then
        local empty=Instance.new("TextLabel",listContainer)
        empty.Size=UDim2.new(1,0,0,20); empty.BackgroundTransparency=1
        empty.Text="// no saved profiles"; empty.TextColor3=Theme.TextDim
        empty.Font=Enum.Font.Code; empty.TextSize=10; empty.TextXAlignment=Enum.TextXAlignment.Left
        return
    end
    for _,n in ipairs(ps) do
        local b=Instance.new("TextButton",listContainer)
        b.Size=UDim2.new(1,0,0,24); b.BackgroundColor3=Theme.PanelAlt
        b.Text="  "..n.."    [click to load]"; b.TextColor3=Theme.Text
        b.Font=Enum.Font.Code; b.TextSize=11; b.BorderSizePixel=0
        b.TextXAlignment=Enum.TextXAlignment.Left; b.AutoButtonColor=true
        corner(b,4)
        b.MouseButton1Click:Connect(function()
            local ok,msg=loadProfile(n)
            if ok then
                statusLbl.Text="✓ loaded: "..n.." — re-execute to refresh menu"
                statusLbl.TextColor3=Theme.Good
                nameTB.Text=n; Config.ProfileName=n
            else
                statusLbl.Text="✗ "..tostring(msg); statusLbl.TextColor3=Theme.Bad
            end
        end)
    end
end
refreshList()

switchTab("AIM")
refreshBG()

------------------------------------------------------------
-- WATERMARK
------------------------------------------------------------
local wm=Instance.new("Frame",gui)
wm.Size=UDim2.new(0,180,0,26); wm.Position=UDim2.new(0.5,-90,0,10)
wm.BackgroundColor3=Theme.Panel; wm.BorderSizePixel=0
corner(wm,6); stroke(wm,Theme.Border,1,0.3)
local wmS=Instance.new("Frame",wm)
wmS.Size=UDim2.new(0,3,1,-8); wmS.Position=UDim2.new(0,6,0,4)
wmS.BackgroundColor3=Theme.Accent; wmS.BorderSizePixel=0; corner(wmS,2)
registerTheme(wmS,"BackgroundColor3")
local wmT=Instance.new("TextLabel",wm)
wmT.Size=UDim2.new(1,-16,1,0); wmT.Position=UDim2.new(0,14,0,0)
wmT.BackgroundTransparency=1; wmT.Text="REVENGE  //  0 fps"
wmT.TextColor3=Theme.Text; wmT.TextXAlignment=Enum.TextXAlignment.Left
wmT.Font=Enum.Font.Code; wmT.TextSize=11

------------------------------------------------------------
-- INPUT
------------------------------------------------------------
local function matchesAim(input)
    if Config.AimKeyKind=="MB1" then return input.UserInputType==Enum.UserInputType.MouseButton1 end
    if Config.AimKeyKind=="MB2" then return input.UserInputType==Enum.UserInputType.MouseButton2 end
    if Config.AimKeyKind=="MB3" then return input.UserInputType==Enum.UserInputType.MouseButton3 end
    return input.KeyCode and input.KeyCode.Name==Config.AimKeyCode
end

table.insert(getgenv().RevengeTool.conns, UserInputService.InputBegan:Connect(function(input,gp)
    if State.Rebinding then return end
    if gp then return end
    if matchesAim(input) then
        if Config.AimMode=="Hold" then State.Aiming=true
        elseif Config.AimMode=="Toggle" then State.ToggleAim=not State.ToggleAim end
    end
    if input.KeyCode and input.KeyCode.Name==Config.MenuKeyCode then gui.Enabled=not gui.Enabled end
    if input.KeyCode and input.KeyCode.Name==Config.FlyKey then Config.FlyEnabled = not Config.FlyEnabled end
    if input.KeyCode and input.KeyCode.Name==Config.TriggerKey then triggerHeld=true end
    if Config.InfJump and input.KeyCode==Enum.KeyCode.Space then
        local c=LocalPlayer.Character
        local hrp=c and c:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 50, hrp.AssemblyLinearVelocity.Z)
        end
    end
    if Config.JumpReset and input.KeyCode and input.KeyCode.Name==Config.JumpResetKey then
        local c=LocalPlayer.Character
        local hrp=c and c:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 50, hrp.AssemblyLinearVelocity.Z)
        end
    end
end))
table.insert(getgenv().RevengeTool.conns, UserInputService.InputEnded:Connect(function(input)
    if Config.AimMode=="Hold" and matchesAim(input) then State.Aiming=false end
    if input.KeyCode and input.KeyCode.Name==Config.TriggerKey then triggerHeld=false end
end))

------------------------------------------------------------
-- RUN
------------------------------------------------------------
local t0=tick(); local fc,fa,fps=0,0,0
local espTick=0
local Lighting = game:GetService("Lighting")
local savedLight

local cc = Lighting:FindFirstChild("RevengeCC") or Instance.new("ColorCorrectionEffect")
cc.Name="RevengeCC"; cc.Parent=Lighting; cc.Enabled=false

-- Screen-space tint overlay (guaranteed visible, independent of game's lighting)
local tintGui = Instance.new("ScreenGui")
tintGui.Name = "RevengeTintOverlay"
tintGui.IgnoreGuiInset = true
tintGui.ResetOnSpawn = false
tintGui.DisplayOrder = -10
pcall(function() tintGui.Parent = CoreGui end)
if not tintGui.Parent then tintGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
local tintFrame = Instance.new("Frame", tintGui)
tintFrame.Size = UDim2.new(1,0,1,0)
tintFrame.BackgroundColor3 = Color3.new(1,1,1)
tintFrame.BackgroundTransparency = 1
tintFrame.BorderSizePixel = 0
tintFrame.Active = false

local function applyVisuals()
    if Config.FullBright or Config.NoFog then
        if not savedLight then
            savedLight = {
                B=Lighting.Brightness, A=Lighting.Ambient, OA=Lighting.OutdoorAmbient,
                CS=Lighting.ClockTime, GS=Lighting.GlobalShadows,
                FS=Lighting.FogStart, FE=Lighting.FogEnd,
            }
        end
        if Config.FullBright then
            Lighting.Brightness=3; Lighting.Ambient=Color3.new(1,1,1)
            Lighting.OutdoorAmbient=Color3.new(1,1,1); Lighting.GlobalShadows=false
            Lighting.FogStart=1e5; Lighting.FogEnd=1e9
            for _,v in ipairs(Lighting:GetChildren()) do
                if v:IsA("Atmosphere") and v.Name~="RevengeAtm" then
                    v.Density=0; v.Haze=0; v.Glare=0
                end
                if v:IsA("Sky") and v.Name~="RevengeSky" then v.StarCount=0 end
                if v:IsA("ColorCorrectionEffect") and v.Name~="RevengeCC" then v.Enabled=false end
            end
        end
        if Config.NoFog then
            Lighting.FogStart=1e5; Lighting.FogEnd=1e9
            for _,v in ipairs(Lighting:GetChildren()) do
                if v:IsA("Atmosphere") and v.Name~="RevengeAtm" then v.Density=0; v.Haze=0 end
            end
        end
        Lighting.ClockTime = Config.TimeOfDay
    elseif savedLight then
        Lighting.Brightness=savedLight.B; Lighting.Ambient=savedLight.A
        Lighting.OutdoorAmbient=savedLight.OA; Lighting.ClockTime=savedLight.CS
        Lighting.GlobalShadows=savedLight.GS; Lighting.FogStart=savedLight.FS; Lighting.FogEnd=savedLight.FE
        savedLight=nil
    end
    -- Screen overlay tint (always visible, independent of game)
    if Config.PurpleTint then
        tintFrame.BackgroundColor3 = Color3.fromRGB(Config.TintR, Config.TintG, Config.TintB)
        tintFrame.BackgroundTransparency = 1 - (Config.TintIntensity * 0.6)
    else
        tintFrame.BackgroundTransparency = 1
    end
    cc.Enabled = false  -- using overlay instead
    local tatm = Lighting:FindFirstChild("RevengeTintAtm")
    if Config.SkyTint and Config.PurpleTint then
        if not tatm then tatm = Instance.new("Atmosphere", Lighting); tatm.Name="RevengeTintAtm" end
        tatm.Color = Color3.fromRGB(Config.TintR, Config.TintG, Config.TintB)
        tatm.Decay = Color3.fromRGB(Config.TintR, Config.TintG, Config.TintB)
        tatm.Density = 0.4
    elseif tatm then tatm:Destroy() end
end

local function spinbotStep(dt)
    if not Config.SpinbotEnabled then return end
    local c=LocalPlayer.Character; if not c then return end
    local hrp=c:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Config.SpinbotSpeed), 0)
end

local hitboxOrig = {}
local function hitboxStep()
    if not Config.HitboxEnabled then
        for part, data in pairs(hitboxOrig) do
            if part.Parent then part.Size=data.s; part.Transparency=data.t; part.CanCollide=data.c end
        end
        hitboxOrig = {}
        return
    end
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local c=plr.Character; if c then
                local h=c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
                if h then
                    if not hitboxOrig[h] then
                        hitboxOrig[h]={s=h.Size, t=h.Transparency, c=h.CanCollide}
                    end
                    h.Size=Vector3.new(Config.HitboxSize,Config.HitboxSize,Config.HitboxSize)
                    h.Transparency=Config.HitboxTrans
                    h.CanCollide=false
                end
            end
        end
    end
end

local function nukeGameSky()
    for _,v in ipairs(Lighting:GetChildren()) do
        if (v:IsA("Sky") or v:IsA("Atmosphere")) and v.Name~="RevengeSky" and v.Name~="RevengeAtm" then
            v:Destroy()
        end
    end
end

applySkyPreset = function()
    local p=Config.SkyPreset
    if p=="Default" then
        local s=Lighting:FindFirstChild("RevengeSky"); if s then s:Destroy() end
        local a=Lighting:FindFirstChild("RevengeAtm"); if a then a:Destroy() end
        return
    end
    nukeGameSky()
    local sky=Lighting:FindFirstChild("RevengeSky") or Instance.new("Sky",Lighting)
    sky.Name="RevengeSky"
    local atm=Lighting:FindFirstChild("RevengeAtm") or Instance.new("Atmosphere",Lighting)
    atm.Name="RevengeAtm"
    if p=="Galaxy" then
        sky.StarCount=5000; sky.SunAngularSize=5; sky.MoonAngularSize=25
        Lighting.ClockTime=0; atm.Color=Color3.fromRGB(80,30,160); atm.Decay=Color3.fromRGB(120,40,200); atm.Density=0.5; atm.Haze=3; atm.Glare=2
    elseif p=="Black" then
        sky.StarCount=0; Lighting.ClockTime=0; atm.Color=Color3.new(); atm.Decay=Color3.new(); atm.Density=0.8; atm.Haze=5; atm.Glare=0
    elseif p=="Sunset" then
        sky.StarCount=0; Lighting.ClockTime=18; atm.Color=Color3.fromRGB(255,140,60); atm.Decay=Color3.fromRGB(200,80,120); atm.Density=0.35; atm.Haze=2; atm.Glare=2
    elseif p=="Blood" then
        sky.StarCount=0; Lighting.ClockTime=20; atm.Color=Color3.fromRGB(200,20,20); atm.Decay=Color3.fromRGB(100,0,0); atm.Density=0.45; atm.Haze=2.5; atm.Glare=3
    elseif p=="Cyber" then
        sky.StarCount=2000; Lighting.ClockTime=22; atm.Color=Color3.fromRGB(40,180,255); atm.Decay=Color3.fromRGB(200,40,200); atm.Density=0.4; atm.Haze=2; atm.Glare=2.5
    end
end

local skyRefreshTick=0
local function skyGuard()
    if Config.SkyPreset=="Default" then return end
    skyRefreshTick=skyRefreshTick+1
    if skyRefreshTick<30 then return end
    skyRefreshTick=0
    applySkyPreset()  -- re-apply every ~0.5s to override game's lighting overwrites
end

local function noclipStep()
    if not Config.NoClip then return end
    local char=LocalPlayer.Character; if not char then return end
    for _,p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            p.CanCollide = false
        end
    end
end

local function antiSpectateStep()
    if not Config.AntiSpectate then return end
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local cam = plr.Character and plr.Character:FindFirstChild("Head")
            if plr:GetAttribute("Spectating")==LocalPlayer.Name then
                gui.Enabled=false; return
            end
        end
    end
end

local function antiAimStep()
    if not Config.AntiAimEnabled then return end
    local char=LocalPlayer.Character; if not char then return end
    local hrp=char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    if Config.AntiAimMode=="Spin" then
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(45), 0)
    elseif Config.AntiAimMode=="Backward" then
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(180), 0)
    elseif Config.AntiAimMode=="Jitter" then
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(math.random(0,360)), 0)
    elseif Config.AntiAimMode=="LegitYaw" then
        -- subtle 45deg offset from camera; doesn't look like spinbot
        local look = Camera.CFrame.LookVector
        local yaw = math.atan2(-look.X, -look.Z) + math.rad(45)
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, yaw, 0)
    elseif Config.AntiAimMode=="Desync" then
        -- alternate per frame between -30 and +30 so aimbots targeting avg miss
        local off = (tick()%0.1 < 0.05) and math.rad(30) or math.rad(-30)
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, off, 0)
    elseif Config.AntiAimMode=="Pitch" then
        -- aim head up; aimbots locking head height miss
        hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(60), 0, 0)
    end
end

local skinOrig={}
local function skinStep()
    local c=LocalPlayer.Character; if not c then return end
    if Config.SkinMode=="Off" and not Config.SkinInvisible and Config.SkinScale==1 then
        -- restore
        for part,data in pairs(skinOrig) do
            if part.Parent then
                part.Color=data.c; part.Material=data.m
                part.Transparency=data.t; part.Size=data.s
            end
        end
        skinOrig={}
        for _,a in ipairs(c:GetChildren()) do
            if a:IsA("Accessory") then a.Handle.Transparency=0 end
            if a:IsA("Shirt") or a:IsA("Pants") or a:IsA("ShirtGraphic") then a.Enabled=true end
        end
        return
    end
    for _,p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if not skinOrig[p] then skinOrig[p]={c=p.Color,m=p.Material,t=p.Transparency,s=p.Size} end
            if Config.SkinMode=="Blackout" then
                p.Color=Color3.new(); p.Material=Enum.Material.SmoothPlastic
            elseif Config.SkinMode=="TungTung" then
                p.Color=Color3.fromRGB(139,90,43); p.Material=Enum.Material.Wood
            elseif Config.SkinMode=="Neon" then
                p.Color=Color3.fromRGB(190,20,60); p.Material=Enum.Material.Neon
            elseif Config.SkinMode=="Chrome" then
                p.Color=Color3.fromRGB(230,230,230); p.Material=Enum.Material.Metal
            end
            if Config.SkinInvisible then p.Transparency=1 else p.Transparency=skinOrig[p].t end
        end
    end
    -- hide accessories + clothing for clean look modes
    for _,a in ipairs(c:GetChildren()) do
        if a:IsA("Accessory") then a.Handle.Transparency = (Config.SkinInvisible or Config.SkinMode~="Off") and 1 or 0 end
        if a:IsA("Shirt") or a:IsA("Pants") or a:IsA("ShirtGraphic") then
            a.Enabled = (Config.SkinMode=="Off")
        end
    end
end

local function hasSpawnProt(part)
    if not part or not part.Parent then return false end
    local char = part.Parent
    if char:FindFirstChildOfClass("ForceField") then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum:GetAttribute("SpawnProtected") then return true end
    if char:GetAttribute("SpawnProtected") or char:GetAttribute("Godmode") then return true end
    return false
end

local lastTrigger=0
local function triggerStep()
    if not Config.TriggerEnabled then return end
    if Config.TriggerHoldOnly and not triggerHeld then return end
    local jitter = (math.random()-0.5)*2*Config.TriggerJitter
    if tick()-lastTrigger < math.max(0,Config.TriggerDelay+jitter) then return end
    local tgt = pickTarget("Head", Config.TriggerFOV)
    if not tgt then return end
    if Config.TriggerIgnoreFF and hasSpawnProt(tgt) then return end
    lastTrigger = tick()
    pcall(function()
        if mouse1click then mouse1click()
        elseif mouse1press and mouse1release then mouse1press(); task.wait(0.01); mouse1release() end
    end)
end

local function speedStep()
    local char=LocalPlayer.Character; if not char then return end
    local hum=char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    if Config.SpeedEnabled then hum.WalkSpeed = Config.SpeedValue end
end

local flyBV, flyBG
local function flyCleanup()
    if flyBV then flyBV:Destroy(); flyBV=nil end
    if flyBG then flyBG:Destroy(); flyBG=nil end
end
local function flyStep()
    if not Config.FlyEnabled then flyCleanup(); return end
    local char=LocalPlayer.Character; if not char then flyCleanup(); return end
    local hrp=char:FindFirstChild("HumanoidRootPart"); if not hrp then flyCleanup(); return end
    if not flyBV or flyBV.Parent~=hrp then
        flyCleanup()
        flyBV=Instance.new("BodyVelocity",hrp); flyBV.MaxForce=Vector3.new(1e9,1e9,1e9); flyBV.Velocity=Vector3.zero
        flyBG=Instance.new("BodyGyro",hrp); flyBG.MaxTorque=Vector3.new(1e9,1e9,1e9); flyBG.P=1e4
    end
    local cf = Camera.CFrame
    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
    if dir.Magnitude > 0 then dir = dir.Unit * Config.FlySpeed end
    flyBV.Velocity = dir
    flyBG.CFrame = cf
end

table.insert(getgenv().RevengeTool.conns, RunService.RenderStepped:Connect(function(dt)
    local function run(name, fn)
        local ok,err = pcall(fn)
        if not ok then warn("[revenge:"..name.."] "..tostring(err)) end
    end
    run("fov",updateFOV); run("aim",aimStep); run("silent",silentUpdate); run("trigger",triggerStep)
    run("speed",speedStep); run("fly",flyStep); run("antiaim",antiAimStep)
    run("skyguard",skyGuard); run("noclip",noclipStep); run("antispec",antiSpectateStep)
    run("skin",skinStep); run("hitbox",hitboxStep); run("visuals",applyVisuals)
    espTick=espTick+1
    if espTick >= Config.ESPRefresh then espTick=0; run("esp",updateESP) end
    fa=fa+dt; fc=fc+1
    if fa>=0.5 then fps=math.floor(fc/fa); fc=0; fa=0; wmT.Text=string.format("REVENGE  //  %d fps",fps) end
end))

print("[Revenge v4] loaded - "..Config.MenuKeyName.." = menu - profile: "..Config.ProfileName)
print("[Revenge] built by olivia - .gg/ojailbreaks")
