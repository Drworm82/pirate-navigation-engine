# TASKS.md - PirateWorld

## Phase 1: Player Ship Foundation [COMPLETADO]
- [x] Add persistent component variables to `Ship.gd`: `hull_hp`, `sails_hp`, `structure_hp`, `weapons_hp`.
- [x] Define ship type HP constants: Lancha (80), Small (140), Medium (200), Large (350).
- [x] Implement `apply_travel_wear(distance_km)`: Desgaste real por viaje.
- [x] Implement `calculate_speed()`: Velocidad vinculada al estado de las velas.
- [x] Implement `ship_sink()`: Lógica de hundimiento y reset crítico.

## Phase 2: Enemy System (NPC) [COMPLETADO]
- [x] Create `EnemyShip.gd` inheriting from `Ship.gd`.
- [x] Implement NPC templates for `lancha` and `mediano` with stats.
- [x] Add detection and spawn logic in Macro Map.
- [x] Implement basic AI behavior in combat (Atacar/Defender).

## Phase 3: Combat System Logic [COMPLETADO]
- [x] Create `CombatManager.gd` to handle the `COMBAT` state.
- [x] Implement `initiate_battle(player, enemy)`: Iniciativa por velocidad.
- [x] Implement `process_turn(choice)`: Soporte para ATTACK, DEFEND, FLEE, ITEM.
- [x] Implement Damage Formula: Escalado por componentes y RNG.
- [x] Implement `flee_logic()`: Probabilidad dinámica por velocidad relativa.

## Phase 4: Integration & Events [COMPLETADO]
- [x] Update `NavigationController.gd` with 1km event checks.
- [x] Implement `trigger_combat_event()`: 5% de probabilidad de encuentro.
- [x] Connect `ShipComponents` to combat (Damage scaling).
- [x] Implement automatic loot transfer: Dobloons transfer on victory.

---

## Phase 5: Próximos Sprints (H en adelante)
### Sprint H — Expansión de Mundo y Biomas
- [ ] Implementar niebla de guerra en el mapa Macro.
- [ ] Añadir biomas (Ártico, Volcánico) con efectos de desgaste únicos.
- [ ] Sistema de viento y corrientes marinas que afecten la velocidad.

### Sprint I — Mejoras y Crafting
- [ ] Interfaz de personalización estética del barco (Banderas, Velas).
- [ ] Sistema de "Upgrades" permanentes (Casco reforzado, Cañones dobles).
- [ ] Recolección de materiales en islas (Madera, Tela, Metal).

### Sprint J — Social y PvP
- [ ] Tabla de clasificación global (Leaderboard) con Supabase.
- [ ] Sistema de clanes/flotas piratas.
- [ ] Encuentros PvP asíncronos (enfrentar barcos de otros jugadores).

### Sprint K — Pulido Visual y Sonoro
- [ ] Partículas de disparos y explosiones en combate.
- [ ] Sonido de ambiente marino y música dinámica de tensión.
- [ ] Transiciones de cámara fluidas entre Macro y Micro.