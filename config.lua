Config = {}
Config.TargetSystem = "interact" -- أو "interact" حسب رغبتك

-- بوت يبيع الموارد 
Config.ResourceShop = {
    Model = "s_m_m_highsec_01",
    Location = vector4(-332.44, -1061.19, 29.38, 110.41), -- مكانه 
    PaymentItem = "moneyroll",--الايتم الي تبي ينشرى فيه
    Blip = { enabled = true, label = "Resource Shop", sprite = 52, color = 2 }, 

    Items = {
        {item = "refined_steel", price = 850},--السعر بحبات من الايتم
        {item = "refined_rubber", price = 850},
        {item = "refined_copper", price = 850},
        {item = "refined_plastic", price = 850},
        {item = "refined_aluminium", price = 850},
        {item = "refined_scrap", price = 850},
        {item = "refined_glass", price = 850},
    }
}
--بوت تحويل كاش رول لمني رول و مني  رول لكاش رول  
Config.ExchangeBot = {-- طبعا بس تحول يجي اشعار الى الشطة       
    Model = "s_m_m_highsec_02",
    Locations = {
       vector4(-1877.55, -316.86, 49.36, 54.47), --يتغير مكانه بين اربع اماكن تقدر تحذف بعضها
        vector4(728.52, 132.6, 80.96, 61.77),
       vector4(733.2, -741.56, 26.29, 1.25),
       vector4(-1061.46, -1062.98, 6.41, 19.49),
    },
    ChangeInterval = 600,--الوقت الي يتغير فيه البوت
    ExchangeRate = {cash = 150, moneyroll = 100},--نسبة تحويل
    PriceFluctuation = 0.15,-- زي الاسهم يتغير سعر
    Blip = { enabled = true, label = "Currency Exchange", sprite = 605, color = 5 } 

}
-- بوت بيع اغراض مسروفات 
Config.HeistShop = {
    Model = "s_m_m_armoured_01",
    Location = vector4(-97.38, -962.91, 21.28, 162.11), 
    Blip = { enabled = true, label = "Heist Equipment", sprite = 106, color = 1 },

    Items = {
        {item = "hacking_device", price = 150},
        {item = "drill", price = 300},
        {item = "breaker", price = 150}
    }
}

-- بوت المسروقات هنا تحط احداثياته و اشياء
Config.StolenShop = {
    Model = "s_m_m_fiboffice_02", 
    Location = vector4(-553.35, -441.52, 34.37, 126.31),-- مكان البوت
    Blip = { enabled = false, label = "Black Market", sprite = 108, color = 1 }, 

    Items = {
        {item = "rolex", price = 50},
        {item = "gold_watch", price = 125},
        {item = "watch", price = 25},
        {item = "gold_bracelet", price = 50},
        {item = "earings", price = 25},
        {item = "bracelet", price = 50},
        {item = "fan", price = 150},
        {item = "flat_television", price = 100},
        {item = "television", price = 47},
        {item = "painting", price = 48},
        {item = "luxurious_watch", price = 45},
        {item = "diamond_ring", price = 100},
        {item = "tv", price = 100},
        {item = "goldchain", price = 20},
        {item = "microwave", price = 100},
    }
}


-- بوت بيع موارد
Config.ResourceSellShop = {
    Model = "a_m_m_soucent_01",
    Location = vector4(1074.57, -1988.19, 30.89, 237.68),  --الحرق 
    Blip = { enabled = true, label = "Resource Buyer", sprite = 478, color = 2 },

    Items = {
        {item = "steel", price = 10},
        {item = "rubber", price = 10},
        {item = "copper", price = 10},
        {item = "plastic", price = 10},
        {item = "aluminum", price = 10},
        {item = "metalscrap", price = 30},
        {item = "glass", price = 25},
        {item = "iron", price = 25},
    }
}