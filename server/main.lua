local QBCore = exports['qb-core']:GetCoreObject()

local function GetTotalItemAmount(Player, itemName)
    local total = 0
    local items = Player.PlayerData.items
    if items then
        for _, v in pairs(items) do
            if v and v.name == itemName then
                total = total + v.amount
            end
        end
    end
    return total
end

local function RemoveItemsFromInventory(Player, itemName, count)
    local items = Player.PlayerData.items
    local remaining = count
    if items then
        for slot, v in pairs(items) do
            if v and v.name == itemName and remaining > 0 then
                if v.amount <= remaining then
                    remaining = remaining - v.amount
                    Player.Functions.RemoveItem(itemName, v.amount, slot)
                else
                    Player.Functions.RemoveItem(itemName, remaining, slot)
                    remaining = 0
                end
            end
        end
    end
    return remaining == 0
end

RegisterNetEvent("am:resourceShop:server:buyItem", function(shopType, item, price)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    if shopType == "resource" then
        local paymentItem = Config.ResourceShop.PaymentItem
        if GetTotalItemAmount(Player, paymentItem) >= price then
            if RemoveItemsFromInventory(Player, paymentItem, price) then
                Player.Functions.AddItem(item, 1)
                TriggerClientEvent('QBCore:Notify', src, "Bought "..item, "success")
            end
        else
            TriggerClientEvent('QBCore:Notify', src, "Need "..price.."x "..paymentItem, "error")
        end
    elseif shopType == "heist" then
        if Player.Functions.RemoveMoney("cash", price) then
            Player.Functions.AddItem(item, 1)
            TriggerClientEvent('QBCore:Notify', src, "Bought "..item, "success")
        else
            TriggerClientEvent('QBCore:Notify', src, "Not enough cash", "error")
        end
    end
end)

RegisterNetEvent("am:resourceShop:server:sellItem", function(shopType, item, pricePerItem, amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or not amount then return end

    if GetTotalItemAmount(Player, item) >= amount then
        if RemoveItemsFromInventory(Player, item, amount) then
            local total = pricePerItem * amount
            Player.Functions.AddMoney("cash", total)
            TriggerClientEvent('QBCore:Notify', src, "Sold "..amount.."x "..item.." for $"..total, "success")
        end
    else
        TriggerClientEvent('QBCore:Notify', src, "You don't have enough!", "error")
    end
end)

local CurrentExchangeLocation = Config.ExchangeBot.Locations[1]
local LastChange = os.time()

CreateThread(function()
    while true do
        Wait(5000)
        if os.time() - LastChange >= Config.ExchangeBot.ChangeInterval then
            CurrentExchangeLocation = Config.ExchangeBot.Locations[math.random(#Config.ExchangeBot.Locations)]
            LastChange = os.time()
            TriggerClientEvent("am:exchangeBot:updateLocation", -1, CurrentExchangeLocation)
        end
    end
end)

local function GetDynamicRate()
    local baseCash = Config.ExchangeBot.ExchangeRate.cash
    local baseMoneyroll = Config.ExchangeBot.ExchangeRate.moneyroll
    local fluctuation = 1 + (math.random(-Config.ExchangeBot.PriceFluctuation*100, Config.ExchangeBot.PriceFluctuation*100) / 100)
    return math.floor(baseCash * fluctuation), math.floor(baseMoneyroll * fluctuation)
end

RegisterNetEvent("am:exchangeBot:server:cashToMoneyroll", function(amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or not amount or amount <= 0 then return end

    local needCash, giveMoneyroll = GetDynamicRate()
    local totalMoneyroll = math.floor(amount * (giveMoneyroll / needCash))

    if Player.Functions.RemoveMoney("cash", amount) then
        Player.Functions.AddItem("moneyroll", totalMoneyroll)
        TriggerClientEvent('QBCore:Notify', src, "Exchanged successfully", "success")
        TriggerEvent("am:exchangeBot:triggerDispatch", src, amount, totalMoneyroll, "Cash to Moneyroll")
    end
end)

RegisterNetEvent("am:exchangeBot:server:moneyrollToCash", function(amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or not amount or amount <= 0 then return end

    local needCash, giveMoneyroll = GetDynamicRate()
    local totalCash = math.floor(amount * (needCash / giveMoneyroll))

    if Player.Functions.RemoveItem("moneyroll", amount) then
        Player.Functions.AddMoney("cash", totalCash)
        TriggerClientEvent('QBCore:Notify', src, "Exchanged successfully", "success")
        TriggerEvent("am:exchangeBot:triggerDispatch", src, totalCash, amount, "Moneyroll to Cash")
    end
end)

RegisterNetEvent("am:exchangeBot:triggerDispatch", function(src, cash, moneyroll, type)
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    local coords = GetEntityCoords(GetPlayerPed(src))
    local name = Player.PlayerData.charinfo.firstname.." "..Player.PlayerData.charinfo.lastname

    TriggerEvent('cd_dispatch:AddMessage', {
        job_table = {'police'}, 
        coords = coords,
        title = 'Suspicious Exchange',
        message = name.." performed: "..type,
        flash = 0,
        unique_id = tostring(src).."-"..os.time(),
        sound = 1,
        blip = { sprite = 500, scale = 1.0, colour = 1, flashes = false, text = "Exchange", time = 5000, radius = 0 }
    })
end)

QBCore.Functions.CreateCallback("am:exchangeBot:getLocation", function(source, cb)
    cb(CurrentExchangeLocation)
end)