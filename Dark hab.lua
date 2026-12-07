local Players = game:GetService("Players") 
local LocalPlayer = Players.LocalPlayer

local function boots(speed, jump) 
    local char = LocalPlayer.Character
    if not char then 
        print("перс не загружен")
        return -- Сначала пишем в консоль, потом выходим!
    end

    local hum = char:FindFirstChildOfClass("Humanoid") 
    if hum and hum.Health > 0 then 
        hum.WalkSpeed = speed
        hum.UseJumpPower = true 
        hum.JumpPower = jump
        print("круто " .. hum.WalkSpeed) 
    end
end -- Только здесь закрываем саму функцию boots

local soso, result = pcall(boots, 50, 100) 
print(soso)
