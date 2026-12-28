if getgenv().AtlasBetaLoaded then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title="Atlas",Text="Already running - not loading twice",Duration=6}) end) return end
getgenv().AtlasBetaLoaded = true
local function N(t,m) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title=t,Text=tostring(m):sub(1,180),Duration=10}) end) end
N("Atlas","Loading")
for _,Name in ipairs({"main.lua","panel.lua","value.lua"}) do
 local ok,src=pcall(function() return game:HttpGet("https://raw.githubusercontent.com/mental8239/Atlas/0cc46d4d129010b65f950a19f69698a262f4cf08/"..Name) end)
 if not ok then N("Atlas fetch error",Name.." "..tostring(src)) return end
 local fn,err=loadstring(src)
 if not fn then N("Atlas compile error",Name.." "..tostring(err)) return end
 local ok2,err2=pcall(fn)
 if not ok2 then N("Atlas run error",Name.." "..tostring(err2)) return end
end
N("Atlas","Loaded")
