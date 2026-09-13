Config = {}

Config.InteractKey = 38 
Config.InteractDistance = 2.0 

-- Tecla para Acceso Rápido de la Mochila (ALT)
Config.QuickSlotKey = 57 

-- 💧 Configuración de Agua y Humedad
Config.WaterDamage = {
    checkInterval = 3000,
    ruinChance = 70,
    sensitivePatterns = {
        "dinero", "papel", "licencia", "documento", 
        "telefono", "radio", "laptop", "tarjeta", "contrato"
    }
}

-- ⚖️ Configuración de Peso y Penalización Física
Config.WeightPenalties = {
    enableStaminaPenalty = true,
    heavyThreshold = 0.80,
    maxStaminaDrain = 2.0
}

-- 🔓 Configuración de Lockpick / Ganzúa
Config.Lockpick = {
    item = "ganzua_mochila",
    breakOnFail = true,
    alertPoliceOnFail = true
}

-- 🩸 Derrame de Químicos y Daño por Quemadura/Ácido
Config.ChemicalBurn = {
    damagePerSecond = 3,       -- Daño progresivo que recibe el jugador por ácido
    flammablePatterns = {"alcohol_", "gasolina_", "combustible_"}
}

-- 🧵 Reparación y Durabilidad
Config.Durability = {
    maxDurability = 100,
    repairItem = "kit_costura",
    repairAmount = 35,
    damagePerShot = 15          -- Pérdida de vida de la mochila al recibir disparo en la espalda
}

-- 🧪 Patrones Frágiles y Detonación por Combo
Config.FragilePatterns = { "botella_", "frasco_", "vidrio_", "quimico_", "med_jarabe" }
Config.FragileBreakChance = 65 

Config.ExplosiveCombo = {
    triggerItem = "detonador",
    patterns = { "c4_", "dinamita_", "granada_", "explosivo_" }
}

-- 🎒 Definición de Mochilas Ampliada (Incluye Kevlar/Blindaje y Colores)
Config.Bags = {
    ['mochila_pequena'] = {
        label = "Mochila Pequeña",
        extraSlots = 5,
        extraWeight = 10.0,
        waterproof = false,
        quickSlots = 1,
        armored = false,         -- No tiene protección antibalas
        armorValue = 0,
        groundModel = `prop_cs_rub_binbag_01`,
        prop = { drawable = 40, texture = 0, isClothing = true }
    },
    ['mochila_tactica'] = {
        label = "Mochila Táctica Kevlar",
        extraSlots = 10,
        extraWeight = 20.0,
        waterproof = true,
        quickSlots = 2,
        armored = true,          -- Otorgará blindajebalístico extra
        armorValue = 50,         -- Da hasta +50 de chaleco al equiparla
        groundModel = `p_dir_coolbox_01_s`,
        prop = { drawable = 45, texture = 0, isClothing = true }
    },
    ['maletin'] = {
        label = "Maletín Rígido",
        extraSlots = 8,
        extraWeight = 15.0,
        waterproof = true,
        quickSlots = 0,
        armored = false,
        armorValue = 0,
        groundModel = `prop_ld_case_01`,
        prop = {
            model = `prop_ld_case_01`,
            bone = 28422,
            pos = vector3(0.05, 0.0, 0.0),
            rot = vector3(0.0, 0.0, 0.0),
            isClothing = false
        }
    }
}

Config.DefaultMaxWeight = 30.0
