if getgenv().AtlasBetaLoaded then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title="Atlas",Text="Already running - not loading twice",Duration=6}) end) return end
getgenv().AtlasBetaLoaded = true
local function N(t,m) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title=t,Text=tostring(m):sub(1,180),Duration=10}) end) end
N("Atlas","Loading")
local RanAny=false
local function Fail(t2,m) if not RanAny then getgenv().AtlasBetaLoaded=nil end N(t2,m) end
for _,Name in ipairs({"main.lua","panel.lua","value.lua"}) do
 local ok,src=pcall(function() return game:HttpGet("https://raw.githubusercontent.com/mental8239/Atlas/9b002c19ff5a98df27266679be9f0bb58d1b2f2a/"..Name) end)
 if not ok then Fail("Atlas fetch error",Name.." "..tostring(src)) return end
 local fn,err=loadstring(src)
 if not fn then Fail("Atlas compile error",Name.." "..tostring(err)) return end
 RanAny=true
 local ok2,err2=pcall(fn)
 if not ok2 then N("Atlas run error",Name.." "..tostring(err2)) return end
end
N("Atlas","Loaded")
