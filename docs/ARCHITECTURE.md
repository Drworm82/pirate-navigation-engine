# ARCHITECTURE.md - PirateWorld

## Sistemas Principales

### 1. Player System
*   **Boat Platform:** Entidad base que actúa como contenedor de componentes.
*   **Componentes Persistentes:** Cuatro barras de estado (0-100): Casco, Velas, Estructura, Armas.
*   **Crew & Modules:** Cartas vivas que inyectan estadísticas (Attack, Defense, Speed, HP) al barco.
*   **State Tracking:** Almacenamiento de posición lógica, posición GPS y estado de "Corriente Rápida".

### 2. Enemy System (NPC)
*   **Generación:** Basada en eventos estocásticos durante la navegación (cada 1 km).
*   **Modelos:** Versiones simplificadas de barcos (Lancha, Pequeño, Mediano, Grande) con estadísticas predefinidas.
*   **AI Behavioral:** Selección automática de la mejor jugada en combate según estadísticas relativas.

### 3. Combat System
*   **Auto-battler Táctico:** Resolución por turnos inspirada en Magic: The Gathering.
*   **Input Manager:** Captura decisiones del jugador (Atacar, Defender, Huir, Ítem) con timeout de 5 segundos.
*   **Resolution Engine:** Cálculo determinista de daño y efectos basado en sinergias y equipo.

## Estructura de Archivos

| Script | Responsabilidad |
| :--- | :--- |
| `GameState.gd` | FSM Central: Controla transiciones entre GPS, PUERTO, VIAJE y DUNGEON. |
| `Ship.gd` | Contenedor de datos: Gestiona HP de componentes, Doblones a bordo y stats finales. |
| `CombatManager.gd` | Lógica de batalla: Ejecuta el ciclo de turnos y aplica la fórmula de daño. |
| `NavigationController.gd` | Motor de Autonav: Calcula ETA, distancias y disparadores de eventos por km. |
| `CrewMember.gd` | Definición de Roles: Aplica modificadores porcentuales y sinergias (Vigía, Artillero, etc.). |
| `EnemyShip.gd` | Clase NPC: Hereda de Ship con lógica de agresión automática. |
| `SupaApi.gd` | Capa de Persistencia: Comunicación asíncrona con Supabase para inventario y economía. |

## Flujo del Juego

### Interacción Player-Enemy
1.  **Trigger:** El `NavigationController` detecta un umbral de 1 km y genera un evento tipo `npc_attack`.
2.  **Transición:** La FSM cambia el estado de `TRAVEL` a `COMBAT`.
3.  **Iniciativa:** Se determina el orden de actuación basado en la velocidad efectiva de los barcos.

### Aplicación de Daño
1.  **Fórmula Base:** `Daño = (Ataque - Defensa * 0.5) * multiplicador_daño`.
2.  **Efecto de Armas:** El daño realizado se escala según la integridad de `armas_hp` del barco atacante.
3.  **Impacto:** El daño recibido se resta de los componentes específicos (Casco, Velas, etc.) según el tipo de ataque.
4.  **Hundimiento:** Si `casco_hp <= 0`, el sistema activa el procedimiento `ship_sink`, generando loot flotante persistente.

## Reglas de Diseño

*   **Simplicidad:** Máximo 4 opciones por turno de combate; resolución en menos de 20 segundos.
*   **Separación de Responsabilidades:** La UI es estrictamente un observador (Observer-only); no muta el estado del juego directamente.
*   **FSM como Única Verdad:** Todas las transiciones de vista y lógica deben fluir a través de la Máquina de Estados central.
*   **Null-Safety:** Validación obligatoria de datos provenientes del JSON y Supabase antes de actualizar el estado visual.
*   **Persistencia de Daño:** El estado de los componentes no se resetea entre viajes; requiere reparación activa en puertos.