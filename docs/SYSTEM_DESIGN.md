# SYSTEM_DESIGN.md — PirateWorld

## 1. Sistema de Movimiento
El movimiento opera bajo una arquitectura de **Escala Dual** (Macro y Micro) gestionada por una Máquina de Estados Finita (FSM).

### 1.1 Navegación Macro (Overworld GPS)
*   **Mecánica:** Autonavegación determinista entre nodos (geohashes).
*   **Implementación:** Interpolación lineal (Lerp) de la posición lógica del barco basada en la distancia euclidiana y la `speed_kmh` del modelo de barco.
*   **Sincronización:** El "Modo Corriente Viva" (nómada) añade un bonus de velocidad al progreso del viaje basado en el desplazamiento GPS real del capitán.
*   **Restricción:** El movimiento manual mediante joystick está prohibido en esta escala; el jugador solo elige destinos o cambia el rumbo hacia eventos detectados.

### 1.2 Navegación Micro (Isla/Dungeon/Interior)
*   **Mecánica:** Movimiento top-down en 8 direcciones estilo RPG clásico (Zelda SNES).
*   **Implementación:** Uso de `CharacterBody2D` para el jugador y NPCs dentro de instancias cerradas.
*   **Anclaje:** El jugador se vincula jerárquicamente al barco (`reparent`) durante el viaje para permitir la exploración del interior mientras el barco se desplaza en el mapa macro.

## 2. Sistema de Ataque
El combate es un **Auto-battler Táctico** asincrónico inspirado en mecánicas de TCG (Magic/Star Wars CCG).

### 2.1 Resolución de Batalla
*   **Estructura:** El barco actúa como "carta puente" o plataforma; la tripulación y módulos inyectan las estadísticas de ataque.
*   **Flujo de Turnos:** Resolución automática por turnos rápidos (5-20 seg) basada en iniciativa (velocidad relativa).
*   **Agencia del Jugador:** Selección de una de cuatro directrices tácticas por turno: **Atacar, Defender, Huir, Ítem**.
*   **IA de Combate:** El sistema ejecuta la "mejor jugada posible" calculando el daño esperado frente a la supervivencia según los stats actuales.

## 3. Detección de Colisiones
Se divide según la escala de interacción para optimizar el rendimiento del servidor.

### 3.1 Colisiones Macro (Event Triggers)
*   **Detección:** Basada en umbrales de distancia acumulada en lugar de colisiones físicas de Godot.
*   **Frecuencia:** Un chequeo stocástico cada 1 km de viaje real.
*   **Intercepción:** Si dos barcos entran en un radio de proximidad definido, se bloquean en una "zona de combate" instanciada.

### 3.2 Colisiones Micro (Físicas)
*   **Entorno:** Colisiones estáticas en `TileMapLayer` para obstáculos en islas y dungeons.
*   **Interacción:** `Area2D` para disparadores de eventos (recoger botín, entrar a cabina, activar puzzles).

## 4. Lógica de Daño
El daño es **persistente** y afecta directamente la eficiencia operativa del barco y el jugador.

### 4.1 Componentes del Barco (0.0 a 100.0)
*   **Casco (Hull):** Si llega a 0, el barco pasa a estado `sunk` (hundido).
*   **Velas (Sails):** El daño reduce la velocidad efectiva: `velocidad_final = base_speed * (velas_hp / 100)`.
*   **Estructura:** El daño aumenta la probabilidad y severidad de eventos negativos.
*   **Armas:** Afecta el daño realizado en combate: `daño_real = daño_base * (armas_hp / 100)`.

### 4.2 Fórmulas de Aplicación
*   **Desgaste por Viaje:** Aplicación automática de 0.5% de daño base por inicio de viaje + 0.05% por km recorrido.
*   **Cálculo de Combate:** `Daño = (Ataque_Atacante - Defensa_Defensor * 0.5) * Variación_RNG(0.9 a 1.1)`.
*   **Hundimiento:** Al llegar a 0 HP, el barco reaparece en la base con integridad crítica (10%-20%) y pérdida total del botín no asegurado.

## 5. Integración con Persistencia
*   **Fuente de Verdad:** Todas las variables de estado (HP, posición, doblones a bordo) deben persistir en Supabase al finalizar cada tick de navegación o resolución de evento.
*   **Validación:** Las reparaciones solo se permiten en "Zonas Seguras" o mediante el uso de recursos específicos (Carpintero/Martillo) con penalización de costo fuera de puerto.