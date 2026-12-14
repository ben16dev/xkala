# Xkala — Decisiones y estado

Registro de decisiones específicas de Xkala. Las decisiones generales de metodología viven en `IA/AI_DECISIONS.md` (prefijo `D-`) y prevalecen sobre este archivo; aquí se usa el prefijo `X-` para no colisionar.

Uso:

- Añadir decisiones al final. No reescribir las antiguas: si una cambia, marcarla `SUSTITUIDA por X-NNN`.
- Una decisión = qué se decide + por qué + estado. Máximo ~6 líneas.
- `Estado actual` sí se reescribe: es lo único vivo del archivo.
- Este archivo no lo carga Cursor por defecto. Referenciarlo solo cuando una tarea toque una decisión registrada.

---

## Estado actual

Actualizado: 2026-12-14

- Rumbo (X-009): app de uso personal. Instalación solo por Xcode. Sin nuevos builds de TestFlight.
- Hecho: mascota única Dyno (sets retirados, copia en ~/Desktop/backup_xkala) e histórico por capacidad de tests (X-011).
- Siguiente: por decidir (ideas pendientes: insights V4).
- Congelado: Gamificación V2, radar/diagnóstico/recomendaciones (V6-V8), HealthKit, estética MEMO, generador de ejercicios.
- Deuda cerrada el 2026-12-08: rutas `_shared` en `ARCHITECTURE.md`, sección "Récords" en `02-domain-rules.md` (sigue en uso por `latestStrictPersonalRecord`), "Flujo IA" de `CURSOR.md` (X-007), "Feedback" duplicado en `README.md`, y `IA/XKALA_CURSOR_USAGE.md` (rutas `_shared` y regla `21-lightweight-ios.mdc`). Sin deuda documental abierta.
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

### X-009 — App de uso personal
Xkala pasa a uso personal (un único usuario). Motivo: poco uso y ninguna valoración de testers externos en TestFlight. No se descarta distribuir en el futuro. Instalación desde Xcode (cuenta de pago: firma de 1 año). Baja de prioridad: onboarding, feedback de testers, ampliar chapas y mascota. Sin cambios: prioridades de datos, backup JSON (sube de prioridad: exportar antes de cada instalación con cambio de modelo), tests de calculadores, `ExerciseCatalog.renameMap`, `AvatarMoodResolver` (lo usa Estadísticas) y `EarnedBadge`.
Estado: ACTIVA (2026-12-14)

### X-010 — Desplome opcional
`WorkoutEntry.climbOverhangDegrees: Int?`. Se mide desde la vertical: 0° = vertical, positivo = desplome hacia el escalador, negativo = placa, 90° = techo horizontal. Rango -15…90 en pasos de 5, definido en `OverhangScale` (ampliable). nil = sin indicar. Migración ligera; backup V2 con campo opcional. Aplica a bloque, travesía, vía de rocódromo y vía de sesión de cuerda. En vías de sesión de cuerda se guarda en `ClimbingRouteRecord.overhangDegrees: Int?` (mismo criterio, misma escala).
Referencia de dominio (sin lógica en código): placa <0, vertical 0, ligero 5-20, pronunciado 25-45 (MoonBoard 40°), gran desplome 50-80, techo 90.
Estado: ACTIVA (2026-12-14, probada en iPhone)

### X-011 — Histórico por capacidad de tests
Pantalla accesible desde Estadísticas → Estado actual → capacidad. Todo derivado de WorkoutDay/WorkoutEntry/SetRecord con TestResultCalculator; sin cambios de SwiftData. Lista cronológica de todos los tests de la capacidad y un gráfico por test (solo si hay ≥2 sesiones homogéneas). No se fusionan protocolos distintos en un mismo eje.
Estado: ACTIVA (2026-12-14, probada en iPhone)
