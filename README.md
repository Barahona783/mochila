# 🎒 mochila | Sistema de Mochilas y Slots Inferiores Standalone

![FiveM](https://img.shields.io/badge/Plataforma-FiveM-orange?style=for-the-badge)
![Lua](https://img.shields.io/badge/Lenguaje-CfxLua_5.4-blue?style=for-the-badge)
![Framework](https://img.shields.io/badge/Framework-Standalone-green?style=for-the-badge)

**mochila** es un sistema dinámico, ligero e independiente para servidores de FiveM que expande el almacenamiento del personaje mediante slots inferiores visibles en pantalla al llevar un bolso o maletín equipado.

---

## 🌟 Características

- 🎒 **Slots Unificados en Pantalla:** Despliega una cuadrícula adicional directamente en la interfaz del jugador al equipar la mochila.
- 🔒 **Contenedor Independiente por Ítem (`bagId`):** El contenido pertenece a la mochila, no al jugador. Si se regala o desequipa, los ítems permanecen adentro.
- 👕 **Props y Ropa Automatizados:** Aplica la mochila visual en la espalda o el objeto en la mano automáticamente según la configuración.
- 🛡️ **Seguridad Anti-Exploits:** Validación estricta del lado del servidor para evitar duplicaciones.
- 🔌 **100% Standalone:** Funciona en cualquier servidor de FiveM.

---

## 🛠️ Instalación

1. Pon la carpeta `mochila` en el directorio `resources` de tu servidor.
2. Añade la siguiente línea en tu archivo `server.cfg`:
   ```cfg
   ensure mochila

⚙️ Configuración (config.lua)

Config.Bags = {
    ['mochila_pequena'] = {
        label = "Mochila Pequeña",
        extraSlots = 5,
        extraWeight = 10.0,
        prop = { drawable = 40, texture = 0, isClothing = true }
    }
}
