# PirateWorld

## Descripción
**PirateWorld** es un **RPG naval híbrido geo-asincrónico** en 2D que combina exploración persistente, navegación basada en riesgos y un sistema de combate táctico automatizado. El juego utiliza la ubicación real del jugador para generar un mapa persistente donde se descubren islas, se gestionan tripulaciones y se arriesga botín real en un entorno inspirado en la piratería clásica y la narrativa emergente.

## Objetivo del Proyecto
Construir un ecosistema de juego sostenible donde la exploración y el éxito dependen de decisiones estratégicas y la gestión de **Doblones** (moneda obtenida mediante anuncios) para financiar expediciones y mantener infraestructuras navales. El sistema busca premiar el conocimiento del jugador y la cooperación social sobre el poder bruto o el gasto de dinero real (No Pay-to-Win).

## Stack Tecnológico
*   **Motor:** Godot 4.x [CLAUDE.md section].
*   **Lenguaje:** GDScript [CLAUDE.md section].
*   **Arquitectura:** Basada en Estados (FSM) para la lógica central [CLAUDE.md section, 1883].
*   **Backend / Persistencia:** Supabase (PostgreSQL + RPC) para la gestión de economía, estados de barcos y datos de usuario [CLAUDE.md section, 318, 1707].

## Alcance Actual (MVP)
*   **Navegación de Doble Escala:** Implementación de una escala **Macro** (GPS 1:1) para viajes estratégicos y una escala **Micro** (RPG top-down) para la exploración de islas, bases y el interior del barco.
*   **Jerarquía de Barcos:** Modelos definidos con velocidades y capacidades de tripulación específicas: **Lancha** (emergencia/local), **Pequeño** (Catamarán veloz), **Mediano** (Velero balanceado) y **Grande** (Galeón tanque).
*   **Sistema de Daño Persistente:** Desgaste y daño distribuido en cuatro componentes críticos: **Casco** (hundimiento), **Velas** (velocidad), **Estructura** (frecuencia de eventos) y **Armas** (daño en combate).
*   **Combate Táctico Automatizado:** Sistema de resolución automática inspirado en juegos de cartas (TCG) donde las estadísticas de la tripulación y módulos del barco determinan la victoria por márgenes decimales.
*   **Economía de Doblones:** Flujo de obtención de moneda mediante anuncios ("Trabajar") y su uso físico obligatorio en el inventario del barco para costear el zarpe y la navegación.
*   **Sistema de Eventos del Mar:** Generación de eventos híbridos (arcade/realistas) durante el viaje, con frecuencia basada en la distancia recorrida.

## El proyecto NO incluye
*   **Combate de acción en tiempo real:** No se basa en reflejos ni control manual de disparos.
*   **Ganancias pasivas infinitas:** Las parcelas de tierra no generan doblones por el simple hecho de poseerlas.
*   **Simulación naval técnica extrema:** Se prioriza la toma de decisiones sobre el realismo de la física o microgestión engorrosa.
*   **Pérdida total de cuenta:** Aunque el botín y el estado del barco son vulnerables (Full-loot), el progreso estructural y la cuenta del jugador no se borran.