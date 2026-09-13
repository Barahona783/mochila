BridgeServer = {}

-- Puente Abierto para Lógica de Inventarios Genericos
function BridgeServer.RegisterUsableItem(itemName, cb)
    if GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.CreateUseableItem(itemName, function(source, item)
            cb(source, item)
        end)
    elseif GetResourceState('es_extended') == 'started' then
        local ESX = exports['es_extended']:getSharedObject()
        ESX.RegisterUsableItem(itemName, function(source, item)
            cb(source, item)
        end)
    else
        -- Respaldo Standalone mediante comandos
        RegisterCommand('equipar_' .. itemName, function(source)
            cb(source, { name = itemName, info = { bagId = "mochila_demo_1" } })
        end, false)
    end
end

function BridgeServer.HasItem(source, itemName, amount)
    amount = amount or 1
    -- Adaptable según el inventario del usuario
    return true
end

function BridgeServer.RemovePlayerItem(source, itemName, amount)
    -- Adaptable según el inventario del usuario
    return true
end

function BridgeServer.AddPlayerItem(source, itemName, amount, info)
    -- Adaptable según el inventario del usuario
    return true
end

function BridgeServer.Notify(source, msg, type)
    TriggerClientEvent('mochila:client:notify', source, msg, type)
end
