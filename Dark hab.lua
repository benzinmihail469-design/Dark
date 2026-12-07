local Players = game:GetService("Players") 
local LocalPlayer = Players.LocalPlayer

local function boots(speed, jump) 
    local char = LocalPlayer.Character
    if not char then 
        print("перс не загружен")
        return
    end

    local hum = char:FindFirstChildOfClass("Humanoid") 
    if hum and hum.Health > 0 then 
        hum.WalkSpeed = speed
        hum.UseJumpPower = true 
        hum.JumpPower = jump
        print("круто " .. hum.WalkSpeed) 
    end
end

local soso, result = pcall(boots, 50, 100) 
print(soso)

local function checkbot() 
    for i, playeer in ipairs(Players:GetPlayers()) do 
        if playeer ~= LocalPlayer then
            local char = playeer.Character
            if char then 
                local hum = char:FindFirstChildOfClass("Humanoid") 
                if hum then
                    print(playeer.Name .. " | HP: " .. hum.Health) 
                end
            end
        end
    end
end

local cat, result = pcall(checkbot) 
print(cat)
