BridgeClient = {}

-- Notificación Standalone
function BridgeClient.Notify(msg, type)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg)
    DrawNotification(false, false)
end

-- Asignación o Remoción de Componentes de Ropa / Props
function BridgeClient.ApplyBagProp(propData)
    local ped = PlayerPedId()

    if not propData then
        -- Quitar mochila visual (Ropa por defecto 0 en torso/bolso)
        SetPedComponentVariation(ped, 5, 0, 0, 0)
        return nil
    end

    if propData.isClothing then
        -- Aplicar como Ropa de GTA
        SetPedComponentVariation(ped, 5, propData.drawable, propData.texture, 0)
        return nil
    else
        -- Crear Prop Adjunto al Ped
        local model = propData.model
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end

        local coords = GetEntityCoords(ped)
        local propObj = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
        AttachEntityToEntity(propObj, ped, GetPedBoneIndex(ped, propData.bone), 
            propData.pos.x, propData.pos.y, propData.pos.z, 
            propData.rot.x, propData.rot.y, propData.rot.z, 
            true, true, false, true, 1, true)
            
        SetModelAsNoLongerNeeded(model)
        return propObj
    end
end
