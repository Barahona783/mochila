local EquippedBag = nil
local CurrentBagPropObject = nil
local BagStashData = {}
local GroundBags = {}
local IsChemicalBurning = false

RegisterNetEvent('mochila:client:notify', function(msg, type)
    BridgeClient.Notify(msg, type)
end)

-- 🩸 Efecto visual y daño continuo si se derraman químicos peligrosos
RegisterNetEvent('mochila:client:triggerChemicalBurn', function()
    if IsChemicalBurning then return end
    IsChemicalBurning = true

    CreateThread(function()
        local ped = PlayerPedId()
        BridgeClient.Notify("⚠️ ¡Un ácido o químico peligroso se derramó en tu espalda! Te estás quemando.", "error")
        
        local timer = 10
        while timer > 0 and EquippedBag do
            Wait(1000)
            timer = timer - 1
            local health = GetEntityHealth(ped)
            SetEntityHealth(ped, health - Config.ChemicalBurn.damagePerSecond)
            
            -- Humo verde/ácido saliendo de la mochila
            local coords = GetEntityCoords(ped)
            UseParticleFxAssetNextCall("core")
            StartParticleFxNonLoopedAtCoord("exp_grd_grenade_lod", coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.5, false, false, false)
        end
        IsChemicalBurning = false
    end)
end)

-- 🔍 Registro / Cacheo Policial Directo a la Mochila de otro Jugador
RegisterNetEvent('mochila:client:searchTargetBag', function(targetPedNetId)
    local ped = PlayerPedId()
    local targetPed = NetworkGetEntityFromNetworkId(targetPedNetId)

    if DoesEntityExist(targetPed) then
        TaskStartScenarioInPlace(ped, "PROP_HUMAN_BUM_BIN", 0, true)
        
        -- Progreso de 4 segundos registrando
        Wait(4000)
        ClearPedTasks(ped)
        
        TriggerServerEvent('mochila:server:requestTargetBagContent', targetPedNetId)
    end
end)

-- 🦺 Aplicación de blindaje Kevlar y Textura/Color de Prop
RegisterNetEvent('mochila:client:syncBag', function(bagName, bagId, items, isLocked, textureVariant)
    if CurrentBagPropObject and DoesEntityExist(CurrentBagPropObject) then
        DeleteEntity(CurrentBagPropObject)
        CurrentBagPropObject = nil
    end

    if bagName and Config.Bags[bagName] then
        local bagConfig = Config.Bags[bagName]
        EquippedBag = { name = bagName, id = bagId, config = bagConfig }
        BagStashData = items or {}

        -- Aplicar Prop con variante de color/textura personalizable
        local propData = vector4(bagConfig.prop.drawable or 0, textureVariant or 0, 0, 0)
        CurrentBagPropObject = BridgeClient.ApplyBagProp(bagConfig.prop)

        -- Si la mochila es blindada (Kevlar), aplica el bonus de chaleco
        if bagConfig.armored then
            local ped = PlayerPedId()
            local currentArmor = GetPedArmour(ped)
            if currentArmor < bagConfig.armorValue then
                SetPedArmour(ped, bagConfig.armorValue)
            end
        end

        SendNUIMessage({
            action = "updateBagSlots",
            active = true,
            bagId = bagId,
            extraSlots = bagConfig.extraSlots,
            items = BagStashData,
            isLocked = isLocked
        })
    else
        EquippedBag = nil
        BagStashData = {}
        BridgeClient.ApplyBagProp(nil)
        SendNUIMessage({ action = "updateBagSlots", active = false })
    end
end)
