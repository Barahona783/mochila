# Reporte de revisión del proyecto

**Proyecto:** `mochila`
**Fecha:** 2026-12-16
**Alcance:** revisión estática de todos los archivos presentes en el repositorio.
**Resultado general:** el recurso es un prototipo incompleto; varias funciones anunciadas no están implementadas y algunos flujos existentes fallan o carecen de validaciones importantes.

## Resumen por prioridad

| Prioridad | Cantidad | Resumen |
|---|---:|---|
| Crítica | 5 | La interfaz falla; falta la lógica principal; el puente de inventario no realiza operaciones; no hay identidad/persistencia real de mochila; la destrucción de mochilas pierde contenido. |
| Alta | 7 | Exports inexistentes, eventos sensibles sin autorización suficiente, búsqueda sin servidor, daño químico desconectado, límites de peso/slots no aplicados, armadura/ropa no restauradas y callbacks NUI inexistentes. |
| Media | 4 | Posible inyección en la NUI, transmisión de señal sin autorización y con funcionalidad ausente, carga de modelos sin límite y documentación que promete capacidades no disponibles. |

Las prioridades expresan el impacto potencial si se instala el recurso tal como está, no una confirmación de explotación en un servidor en producción.

## Hallazgos

### R-01 — La NUI busca un elemento que no existe

**Prioridad:** Crítica
**Evidencia:** `ui/script.js:5-6, 10` busca `#bag-slots`; `ui/index.html:17-21` define `#quick-slots-container` y `#main-slots-container`, pero no `#bag-slots`.

**Problema e impacto:** al recibir `updateBagSlots` con una mochila activa, `slotsGrid` es `null`. El acceso a `slotsGrid.innerHTML` genera una excepción y no se renderizan las ranuras. El resto de esa actualización también queda interrumpido.

**Corrección sugerida:** usar `main-slots-container` para las ranuras principales y renderizar por separado `quick-slots-container` si se mantiene la función de acceso rápido. Comprobar la existencia de los nodos antes de actualizarlos.

### R-02 — La lógica principal de mochilas no está implementada

**Prioridad:** Crítica
**Evidencia:** `server/main.lua` declara `ActivePlayerBags`, `LoadedBagStashes` y `GroundBags`, pero no los inicializa con operaciones de juego ni implementa el ciclo de vida principal. En el repositorio no hay handlers para equipar/desequipar, almacenar/sacar objetos, abrir mochila, crear stashes, bloquear/desbloquear, ni guardar/cargar datos.

**Problema e impacto:** el flujo necesario para usar el recurso no existe de extremo a extremo. El cliente tiene un evento de sincronización, pero ningún flujo de servidor del proyecto lo activa.

**Corrección sugerida:** implementar primero el flujo mínimo completo (usar mochila, validar en servidor, sincronizar, mover objetos y guardar estado) antes de activar las funciones adicionales.

### R-03 — El puente de inventario simula operaciones exitosas

**Prioridad:** Crítica
**Evidencia:** `bridge/server.lua:23-36`.

**Problema e impacto:** `HasItem`, `RemovePlayerItem` y `AddPlayerItem` siempre devuelven `true` sin consultar o modificar inventario alguno. Si se conectan a operaciones de mochila, el resultado reportado no representa el estado real y puede dejar inventarios inconsistentes.

**Corrección sugerida:** implementar cada operación con la API real del inventario soportado (por ejemplo, QBCore, ESX u otro que se documente) y verificar el resultado antes de confirmar el movimiento. No devolver éxito si la integración no está configurada.

### R-04 — El identificador de mochila standalone es fijo y no hay persistencia

**Prioridad:** Crítica
**Evidencia:** `bridge/server.lua:17-19` usa siempre `mochila_demo_1`. No hay almacenamiento persistente en los archivos del proyecto.

**Problema e impacto:** distintos usos del comando de prueba reciben el mismo ID. El contenido no se asocia a un objeto único y no existe mecanismo para conservarlo entre reinicios o reconexiones.

**Corrección sugerida:** generar un identificador único por objeto, asociarlo a su tipo/propietario según las reglas del servidor y persistir contenido, estado de bloqueo y durabilidad. El modo de demostración debe estar aislado y no presentarse como una integración de inventario real.

### R-05 — La rotura de mochila elimina datos sin soltarlos

**Prioridad:** Crítica
**Evidencia:** `server/main.lua:46-50` llama `mochila:server:dropBag` y luego elimina `LoadedBagStashes[bagId]`. No hay handler registrado para `mochila:server:dropBag` en el proyecto.

**Problema e impacto:** no se crea una mochila en el suelo ni se transfiere su contenido antes de borrar el stash. Cuando esta rama se alcanza con un stash existente, los datos pueden perderse.

**Corrección sugerida:** implementar una operación de caída validada que cree el contenedor terrestre y transfiera el stash correctamente; retirar el estado original solo tras confirmar que la transferencia tuvo éxito.

### R-06 — Reparación y daño de durabilidad no validan jugador ni parámetros

**Prioridad:** Alta
**Evidencia:** `server/main.lua:28-53`.

**Problema e impacto:** los eventos aceptan `bagId` y `damageAmount` desde el cliente sin comprobar que el jugador posea/equipe esa mochila, que el daño sea numérico y razonable o que tenga el objeto de reparación. También se modifica estado en memoria sin persistencia.

**Corrección sugerida:** validar en servidor la identidad y propiedad/equipamiento de la mochila, los tipos y límites de parámetros, los requisitos del objeto de reparación y la autorización de la acción. El servidor debe determinar el daño a partir de acciones legítimas, no confiar en cantidades libres del cliente.

### R-07 — Los exports declarados no tienen implementación

**Prioridad:** Alta
**Evidencia:** `fxmanifest.lua:32-38` declara `GetEquippedBag`, `GetBagContents` y `GetPlayerBagData`. No hay funciones ni registros de export con esos nombres en los archivos Lua.

**Problema e impacto:** otros recursos que consuman esos exports no podrán obtener los datos esperados.

**Corrección sugerida:** implementar y registrar los exports con contratos de retorno documentados, o quitar del manifest los exports que no vayan a ofrecerse.

### R-08 — La búsqueda de mochila no tiene handler servidor

**Prioridad:** Alta
**Evidencia:** `client/main.lua:37-49` envía `mochila:server:requestTargetBagContent`; no existe un receptor con ese nombre en `server/main.lua`.

**Problema e impacto:** al completar la animación, la petición no tiene lógica de servidor que la procese ni respuesta de contenido.

**Corrección sugerida:** añadir un handler que compruebe permisos, objetivo válido, distancia y condiciones del registro; enviar únicamente la información autorizada.

### R-09 — La función de derrame químico no se invoca

**Prioridad:** Alta
**Evidencia:** `server/main.lua:55-60` define `ProcessChemicalSpill`, pero no hay ninguna llamada a esa función en el repositorio.

**Problema e impacto:** el evento de quemadura del cliente no se activa por los flujos existentes de manipulación de objetos.

**Corrección sugerida:** integrar la comprobación en una operación de inventario implementada y validada, después de confirmar el movimiento del objeto.

### R-10 — No se validan peso, capacidad ni slots rápidos

**Prioridad:** Alta
**Evidencia:** `config.lua:58-99` define `extraSlots`, `extraWeight`, `quickSlots` y `DefaultMaxWeight`; `client/main.lua:77-84` solo envía `extraSlots` e ítems a la NUI. No hay cálculos ni validaciones equivalentes en servidor.

**Problema e impacto:** los valores de configuración no limitan los objetos que se pueden almacenar; la interfaz tampoco actualiza peso o slots rápidos.

**Corrección sugerida:** calcular y validar capacidad en servidor para cada operación. La UI debe mostrar el estado recibido del servidor, sin actuar como autoridad de los límites.

### R-11 — Armadura y ropa del jugador no se restauran

**Prioridad:** Alta
**Evidencia:** `client/main.lua:69-74` puede subir armadura al equipar; `client/main.lua:85-89` al desactivar la mochila no restaura el valor previo. `bridge/client.lua:14-17, 20-23` reemplaza la variación de ropa y, al quitarla, establece el componente 5 a drawable 0 sin guardar el atuendo original.

**Problema e impacto:** el blindaje puede mantenerse tras desequipar y la ropa del jugador puede cambiar permanentemente al retirar la mochila.

**Corrección sugerida:** conservar el estado anterior del jugador y restaurarlo de forma segura al desequipar, teniendo en cuenta cambios legítimos de armadura/atuendo ocurridos mientras la mochila estaba equipada.

### R-12 — La NUI envía un callback sin receptor y sin identificar el objeto movido

**Prioridad:** Alta
**Evidencia:** `ui/script.js:26-36` envía un `fetch` a `moveItemToBag`; no hay `RegisterNUICallback('moveItemToBag', ...)` en los archivos cliente. El cuerpo solo incluye `toBagSlot` e `isStoring`, no el identificador/cantidad del objeto.

**Problema e impacto:** soltar un objeto no puede completar una operación: falta el callback Lua y la información necesaria para determinar qué mover. Tampoco hay respuesta de éxito/error para la interfaz.

**Corrección sugerida:** implementar callback NUI y un protocolo completo de movimiento con identificadores de origen/cantidad; validar y realizar la operación en servidor y responder a la NUI con el resultado.

### R-13 — Valores dinámicos insertados en HTML

**Prioridad:** Media
**Evidencia:** `ui/script.js:20-23` inserta `item.name` en `innerHTML`.

**Problema e impacto:** si el nombre proviene de datos manipulables o no confiables, se interpreta como HTML en la NUI. El riesgo depende del origen y validación de los nombres.

**Corrección sugerida:** crear los elementos y asignar nombres/cantidades con `textContent`, evitando concatenar datos externos en `innerHTML`.

### R-14 — Señal del micrófono oculto no implementada y difusión amplia

**Prioridad:** Media
**Evidencia:** `server/main.lua:5-24` difunde `mochila:client:wiretapAudioSignal` a `-1` con ID y coordenadas. No existe handler cliente para ese evento. El código transmite coordenadas, no audio.

**Problema e impacto:** la función anunciada no produce audio ni tiene receptores implementados. Si se conecta como está previsto, la difusión a todos los clientes revelaría coordenadas a receptores no autorizados.

**Corrección sugerida:** definir el comportamiento esperado, implementar receptores autorizados y limitar destinatarios. No difundir posiciones a todos los clientes.

### R-15 — La carga de modelo de prop puede esperar indefinidamente

**Prioridad:** Media
**Evidencia:** `bridge/client.lua:26-30`.

**Problema e impacto:** se espera en un bucle hasta que el modelo cargue, sin validar que sea válido ni imponer un tiempo máximo.

**Corrección sugerida:** validar el modelo y terminar la espera con límite de tiempo y manejo explícito del fallo.

### R-16 — README anuncia capacidades no disponibles

**Prioridad:** Media
**Evidencia:** `README.md` anuncia contenido independiente por `bagId`, anti-exploits, slots y funcionamiento standalone, mientras el código carece de persistencia, operaciones reales de inventario y lógica principal. El bloque de instalación tampoco tiene cierre de bloque de código y no documenta dependencias.

**Problema e impacto:** quien instale el recurso puede asumir que esas funciones están disponibles y protegidas, cuando no lo están.

**Corrección sugerida:** actualizar la documentación para describir solo funciones funcionales, las dependencias e integraciones soportadas, el estado experimental y los pasos reales de instalación.

## Comprobaciones realizadas

- Se revisaron todos los archivos del repositorio: manifest, configuración, código cliente/servidor, puentes, NUI y README.
- `node --check ui/script.js` terminó correctamente; esto solo comprueba sintaxis JavaScript y no detecta el selector inexistente ni los callbacks que faltan.
- No se encontró configuración de pruebas automatizadas, linter o CI en el repositorio. No se ejecutó una suite de pruebas del recurso.

## Orden recomendado para corregir

1. Implementar operaciones de inventario reales y estado de mochila único/persistente.
2. Construir el flujo servidor seguro para equipar, mover objetos, validar capacidad y sincronizar.
3. Corregir la NUI y añadir el callback de movimiento con respuesta de resultado.
4. Completar caída/reparación/búsqueda y validar sus eventos en servidor.
5. Restaurar armadura/ropa y completar o retirar las funciones adicionales anunciadas.
6. Alinear README, configuración y pruebas con las capacidades efectivamente implementadas.
