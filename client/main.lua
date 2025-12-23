local QBCore = exports['qb-core']:GetCoreObject()
local ExchangePed = nil
local ExchangeBlip = nil
local ExchangeID = "am_exchange_bot"

local function CreateShopBlip(coords, data)
    if not data or not data.enabled then return nil end
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, data.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.8)
    SetBlipColour(blip, data.color)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(data.label)
    EndTextCommandSetBlipName(blip)
    return blip
end

local function SetupInteraction(entity, interactionId, options)
    if Config.TargetSystem == 'interact' then

        exports.interact:AddLocalEntityInteraction({
            entity = entity,
            id = interactionId,
            name = interactionId,
            distance = 5.0,
            interactDst = 2.0,
            options = options
        })
    else
 
        local qbOptions = {}
        for _, v in ipairs(options) do
            table.insert(qbOptions, {
                icon = v.icon or "fas fa-circle",
                label = v.label,
                action = v.action
            })
        end
        exports['qb-target']:AddTargetEntity(entity, {
            options = qbOptions,
            distance = 2.0
        })
    end
end

local function SpawnNPC(coords, model, shopType, blipData)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    local npc = CreatePed(0, model, coords.x, coords.y, coords.z - 1, coords.w, false, true)
    FreezeEntityPosition(npc, true)
    SetEntityInvincible(npc, true)
    SetBlockingOfNonTemporaryEvents(npc, true)
    TaskStartScenarioInPlace(npc, "WORLD_HUMAN_CLIPBOARD", 0, true)

    local shopLabels = {
        ["resource"] = "Buy Resources",
        ["heist"] = "Buy Heist Items",
        ["sell_stolen"] = "Sell Stolen Items",
        ["sell_resources"] = "Sell Resources",
    }
    
    local options = {
        {
            label = shopLabels[shopType] or "Open Shop",
            icon = "fas fa-shopping-cart",
            action = function()
                if shopType == "sell_stolen" or shopType == "sell_resources" then
                    TriggerEvent("am:resourceShop:openSellMenu", shopType)
                else
                    TriggerEvent("am:resourceShop:openMenu", shopType)
                end
            end
        }
    }

    SetupInteraction(npc, "am_shop_"..shopType, options)
    CreateShopBlip(coords, blipData)
end


CreateThread(function()
    SpawnNPC(Config.ResourceShop.Location, GetHashKey(Config.ResourceShop.Model), "resource", Config.ResourceShop.Blip)
    SpawnNPC(Config.HeistShop.Location, GetHashKey(Config.HeistShop.Model), "heist", Config.HeistShop.Blip)
    SpawnNPC(Config.StolenShop.Location, GetHashKey(Config.StolenShop.Model), "sell_stolen", Config.StolenShop.Blip)
    SpawnNPC(Config.ResourceSellShop.Location, GetHashKey(Config.ResourceSellShop.Model), "sell_resources", Config.ResourceSellShop.Blip)
end)


RegisterNetEvent("am:resourceShop:openMenu", function(shopType)
    local menu = {}
    local shop = shopType == "resource" and Config.ResourceShop or Config.HeistShop
    local currency = shopType == "resource" and Config.ResourceShop.PaymentItem or "$"
    
    for _, v in pairs(shop.Items) do
        menu[#menu+1] = {
            header = "<img src=nui://qb-inventory/html/images/"..v.item..".png width=35 height=35> " .. v.item .. " - Price: " .. v.price .. " " .. currency,
            txt = "Purchase " .. v.item,
            params = {
                event = "am:resourceShop:buyItem",
                args = {shopType = shopType, item = v.item, price = v.price}
            }
        }
    end
    exports['qb-menu']:openMenu(menu)
end)


RegisterNetEvent("am:resourceShop:openSellMenu", function(shopType)
    local menu = {}
    local shop = shopType == "sell_stolen" and Config.StolenShop or Config.ResourceSellShop
    
    for _, v in pairs(shop.Items) do
        menu[#menu+1] = {
            header = "<img src=nui://qb-inventory/html/images/"..v.item..".png width=35 height=35> " .. v.item .. " - Sell Price: $" .. v.price,
            txt = "Sell " .. v.item .. " for $" .. v.price,
            params = {
                event = "am:resourceShop:openInputMenu",
                args = {shopType = shopType, item = v.item, price = v.price}
            }
        }
    end
    exports['qb-menu']:openMenu(menu)
end)

RegisterNetEvent("am:resourceShop:openInputMenu", function(data)
    local dialog = exports['qb-input']:ShowInput({
        header = "Sell "..data.item,
        submitText = "Sell",
        inputs = {
            {text = "Quantity", name = "amount", type = "number", isRequired = true}
        }
    })
    if dialog and dialog.amount then
        local amount = tonumber(dialog.amount)
        if amount and amount > 0 then
            TriggerEvent("am:resourceShop:sellItem", {
                shopType = data.shopType,
                item = data.item,
                price = data.price,
                amount = amount
            })
        end
    end
end)


RegisterNetEvent("am:resourceShop:buyItem", function(data)
    TriggerServerEvent("am:resourceShop:server:buyItem", data.shopType, data.item, data.price)
end)

RegisterNetEvent("am:resourceShop:sellItem", function(data)
    TriggerServerEvent("am:resourceShop:server:sellItem", data.shopType, data.item, data.price, data.amount or 1)
end)


RegisterNetEvent("am:exchangeBot:updateLocation", function(coords)
    if ExchangePed then 
        if Config.TargetSystem == 'interact' then 
            exports.interact:RemoveLocalEntityInteraction(ExchangePed, ExchangeID) 
        end
        DeleteEntity(ExchangePed) 
    end
    if ExchangeBlip then RemoveBlip(ExchangeBlip) end

    local model = GetHashKey(Config.ExchangeBot.Model) 
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    ExchangePed = CreatePed(0, model, coords.x, coords.y, coords.z - 1, coords.w, false, true)
    FreezeEntityPosition(ExchangePed, true)
    SetEntityInvincible(ExchangePed, true)
    SetBlockingOfNonTemporaryEvents(ExchangePed, true)



    ExchangeBlip = CreateShopBlip(coords, Config.ExchangeBot.Blip)

    local options = {
        {
            label = "Exchange Cash to Moneyroll",
            icon = "fas fa-arrow-right",
            action = function()
                local dialog = exports['qb-input']:ShowInput({
                    header = "Cash to Moneyroll",
                    submitText = "Exchange",
                    inputs = {{type = 'number', isRequired = true, name = 'amount', text = 'Amount of Cash'}}
                })
                if dialog and dialog.amount then
                    TriggerServerEvent("am:exchangeBot:server:cashToMoneyroll", tonumber(dialog.amount))
                end
            end
        },
        {
            label = "Exchange Moneyroll to Cash",
            icon = "fas fa-arrow-left",
            action = function()
                local dialog = exports['qb-input']:ShowInput({
                    header = "Moneyroll to Cash",
                    submitText = "Exchange",
                    inputs = {{type = 'number', isRequired = true, name = 'amount', text = 'Amount of Moneyroll'}}
                })
                if dialog and dialog.amount then
                    TriggerServerEvent("am:exchangeBot:server:moneyrollToCash", tonumber(dialog.amount))
                end
            end
        }
    }

    SetupInteraction(ExchangePed, ExchangeID, options)
end)


RegisterNetEvent("am:exchangeBot:openMenu", function()
    QBCore.Functions.TriggerCallback("am:exchangeBot:getLocation", function(coords)
        if coords then TriggerEvent("am:exchangeBot:updateLocation", coords) end
    end)
end)

CreateThread(function()
    Wait(2000)
    QBCore.Functions.TriggerCallback("am:exchangeBot:getLocation", function(coords)
        if coords then TriggerEvent("am:exchangeBot:updateLocation", coords) end
    end)
end)