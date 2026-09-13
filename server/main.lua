local ActivePlayerBags = {}
local LoadedBagStashes = {} 
local GroundBags = {}       

-- 🔊 Escucha / Transmisión de Audio en tiempo real por Micrófono Oculto
CreateThread(function()
    while true do
        Wait(4000)
        for src, data in pairs(ActivePlayerBags) do
            local stash = LoadedBagStashes[data.bagId]
            if stash and stash.items then
                for _, item in pairs(stash.items) do
                    if item.name == "microfono_oculto" then
                        local ped = GetPlayerPed(src)
                        local coords = GetEntityCoords(ped)
                        
                        -- Retransmitir coordenadas e información a frecuencia de radio o agencia
                        TriggerClientEvent('mochila:client:wiretapAudioSignal', -1, data.bagId, coords)
                        break
                    end
                end
            end
        end
    end
end)

-- 🧵 Reparación de Durabilidad de Mochila
RegisterNetEvent('mochila:server:repairBag', function(bagId)
    local src = source
    local stash = LoadedBagStashes[bagId]

    if stash then
        stash.durability = math.min(Config.Durability.maxDurability, (stash.durability or 100) + Config.Durability.repairAmount)
        BridgeServer.Notify(src, "🔧 Mochila reparada al " .. stash.durability .. "% de vida.", "success")
    end
end)

-- 🩸 Lógica de Daño, Derrame Químico y Caída de Ítems si la Durabilidad llega al 0%
RegisterNetEvent('mochila:server:applyDamageToBag', function(bagId, damageAmount)
    local src = source
    local stash = LoadedBagStashes[bagId]

    if stash then
        stash.durability = (stash.durability or 100) - damageAmount

        -- Si la durabilidad llega a 0%, se destruye la mochila y tira sus objetos al suelo
        if stash.durability <= 0 then
            TriggerEvent('mochila:server:dropBag', src)
            LoadedBagStashes[bagId] = nil
            BridgeServer.Notify(src, "💥 ¡Tu mochila se ha roto por completo y todo su contenido ha caído al suelo!", "error")
        end
    end
end)

-- Modificación en el procesado de químicos para disparar la quemadura
local function ProcessChemicalSpill(src, itemName)
    if string.find(itemName, "acido") or string.find(itemName, "quimico") then
        TriggerClientEvent('mochila:client:triggerChemicalBurn', src)
    end
end
