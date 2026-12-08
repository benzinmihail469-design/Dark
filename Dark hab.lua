local Players = game:GetService("Players") 
local LocalPlayer = Players.LocalPlayer 

local function playersScan() 
    local myChar = LocalPlayer.Character 
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") 
    if not myRoot then 
        print("перс не готов") 
        return
    end

    for i, playeer in ipairs(Players:GetPlayers()) do 
        if playeer ~= LocalPlayer and playeer.Character then
            local enemyRoot = playeer.Character:FindFirstChild("HumanoidRootPart")  
            if enemyRoot then 
                local dist = (myRoot.Position - enemyRoot.Position).Magnitude
                print(playeer.Name .. " | дистанция: " .. math.floor(dist)) 
            end
        end
    end
end

local soso, result = pcall(playersScan) 
print(soso)
