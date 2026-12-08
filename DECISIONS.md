# Xkala — Decisiones y estado

Registro de decisiones específicas de Xkala. Las decisiones generales de metodología viven en `IA/AI_DECISIONS.md` (prefijo `D-`) y prevalecen sobre este archivo; aquí se usa el prefijo `X-` para no colisionar.

Uso:

- Añadir decisiones al final. No reescribir las antiguas: si una cambia, marcarla `SUSTITUIDA por X-NNN`.
- Una decisión = qué se decide + por qué + estado. Máximo ~6 líneas.
- `Estado actual` sí se reescribe: es lo único vivo del archivo.
- Este archivo no lo carga Cursor por defecto. Referenciarlo solo cuando una tarea toque una decisión registrada.

---

## Estado actual

Actualizado: 2026-12-08

- Versión: 1.0 (build 4) subido a TestFlight el 2026-12-08, incluye Vías en rocódromo (X-008). Caduca el 2027-03-08 (90 días): renovar con un build nuevo antes.
- Deuda documental pendiente (no bloqueante), fuera del repo en `IA/`:
  - `IA/XKALA_CURSOR_USAGE.md` cita `.cursor/rules/_shared/`; la ruta real es `.cursor/_shared/`.
  - `21-lightweight-ios.mdc` existe pero no está en `IA/XKALA_CURSOR_USAGE.md`.
- Deuda cerrada el 2026-12-08: rutas `_shared` en `ARCHITECTURE.md`, sección "Récords" en `02-domain-rules.md` (sigue en uso por `latestStrictPersonalRecord`), "Flujo IA" de `CURSOR.md` (X-007), "Feedback" duplicado en `README.md`.
- Pendiente de confirmar: motivo de X-004.

---

## Decisiones

### X-001 — Stack

SwiftUI + SwiftData local con `ModelContainer` manual. Sin CloudKit.

Estado: ACTIVA (retroactiva, según `ARCHITECTURE.md`)

### X-002 — Métricas siempre derivadas

Estadísticas, récords, agregados e insights se calculan desde el histórico (`StatsCalculator`, `InsightsCalculator`, `ExerciseProgressCalculator`). Nunca se persisten.

Estado: ACTIVA (retroactiva)

### X-003 — Bloque y Travesía como ejercicios plantilla

Un único `Exercise` por tipo. 1 `WorkoutEntry` = 1 bloque/travesía real; intentos en un único `SetRecord.reps`; completado en `WorkoutEntry.isDone`. Detalle en `_shared/02-domain-rules.md`.

Estado: ACTIVA (retroactiva)

### X-004 — Récords recientes fuera de Estadísticas

Eliminados del panel de Estadísticas (commit `d047bc5`, 2026-07-22). Motivo: pendiente de confirmar.

Estado: ACTIVA (retroactiva)

### X-005 — Verificación por prueba manual en iPhone

No se ejecuta `xcodebuild` desde agentes. Todo cambio cierra con una prueba manual en dispositivo real (excepción recogida en D-012).

Estado: ACTIVA

### X-006 — Fuente de verdad en el repo

El contexto de Xkala vive en el repo (`CURSOR.md`, `.cursor/_shared/*`, `DECISIONS.md`). El Claude Project solo guarda referencias externas (p. ej. manual de entrenamiento) y no duplica reglas del repo.

Estado: ACTIVA (confirmada 2026-12-08)

### X-007 — Reparto de roles IA

Claude planifica, decide arquitectura y revisa; Cursor implementa. Sustituye a ChatGPT en el rol de arquitectura/producto/validación descrito en `CURSOR.md`, en línea con D-019 y `CURSOR_WORKFLOW.md`.

Estado: ACTIVA (confirmada 2026-12-08)

### X-008 — Vías como tercera plantilla de rocódromo

`Vía` es un ejercicio plantilla único (como Bloque/Travesía, X-003). 1 `WorkoutEntry` = 1 vía; grado francés en `climbIdentifier`, intentos en `SetRecord.reps`, éxito en `climbSuccess`. Sin cambios de modelo. Métricas (totales, tasa, mejor grado encadenado) siempre derivadas. Sin progreso por vía. Si se necesita nombre + grado: añadir `climbGrade` opcional (migración ligera).

Estado: ACTIVA (2026-12-08, probada en iPhone)
