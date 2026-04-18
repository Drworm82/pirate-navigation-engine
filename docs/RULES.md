# RULES.md - PirateWorld

## 1. Integridad del Proyecto
- **Prohibición de Ruptura:** No modificar lógica funcional existente sin asegurar compatibilidad regresiva.
- **Persistencia de Archivos:** No eliminar archivos, escenas o recursos (.gd, .tscn, .tres) sin instrucción humana explícita.
- **Archivos Completos:** Entregar siempre el contenido total del script modificado para evitar errores de pegado parcial.

## 2. Estándares de Programación
- **Stack Tecnológico:** Uso exclusivo de Godot 4.x y GDScript.
- **Simplicidad:** Priorizar soluciones directas sobre abstracciones complejas o patrones de diseño innecesarios.
- **Modularidad:** Separar la lógica de estado (Backend/Cálculos) de la presentación visual (Nodos/Sprites).
- **Tipado Fuerte:** Usar tipado estático en variables y retornos de función (ej. `var hp: int = 100`).
- **Null-Safety:** Validar siempre la existencia de referencias y datos JSON antes de su procesamiento.

## 3. Arquitectura del Juego
- **FSM como Verdad Única:** Todas las transiciones de estado deben fluir a través de la Máquina de Estados Finita central (`GameState`).
- **Escalas de Juego:** Respetar la distinción entre escala Macro (Navegación GPS) y escala Micro (Dungeons e interiores).
- **UI Observer-only:** Los elementos de interfaz deben limitarse a observar y representar el estado, nunca mutar variables globales directamente.

## 4. Lógica de Navegación y Barcos
- **Componentes Persistentes:** El daño debe registrarse en las cuatro variables canónicas: `hull_hp`, `sails_hp`, `structure_hp`, `weapons_hp`.
- **Jerarquía de Velocidad:** Ninguna mejora o sinergia puede permitir que un barco supere la velocidad máxima de la categoría superior (Pequeño > Mediano > Grande > Lancha).
- **Eventos por Distancia:** Implementar disparadores de eventos basados en kilómetros recorridos (t = 0.0 a 1.0), no por temporizadores.

## 5. Economía y Seguridad
- **Paridad Estricta:** 1 Anuncio verificado = 1 Doblón acreditado.
- **Localización de Recursos:** Los costos de viaje y reparaciones se descuentan de los doblones cargados físicamente en el barco (`dobloons_onboard`), no de la base.
- **Validación de Retiro:** Mantener el umbral mínimo de retiro en $10 USD y aplicar el prorrateo diario del 95% de ingresos reales.

## 6. Sistema de Combate
- **Auto-battler Táctico:** La resolución de batallas debe ser automática basada en estadísticas, permitiendo solo 4 inputs de jugador: Atacar, Defender, Huir, Ítem.
- **Cálculo de Daño:** Utilizar la fórmula determinista basada en la integridad de los componentes del barco y sinergias de tripulación.