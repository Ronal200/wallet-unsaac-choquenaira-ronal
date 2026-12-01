# Wallet UNSAAC — Sesión 2: Flujo BLoC y pruebas unitarias

**Estudiante:** Ronal Franklin Choquenaira Garcia
**Curso:** Desarrollo de Software II (IF616BIN) — UNSAAC
**Semestre:** 2026-II
**Docente:** Mtro. Ing. Yover Collantes Valer

App Flutter que muestra el saldo y los movimientos (ingresos y egresos) de una billetera. Usa **BLoC** para manejar el estado y tiene **pruebas unitarias**.

Este README tiene dos partes:

- **Parte 1:** Guía desarrollada (cómo ejecutar el proyecto y qué se hizo).
- **Parte 2:** Los cuatro retos (cada uno en su propia rama).

---

# PARTE 1 — Guía desarrollada

## 1. Requisitos

- Flutter 3.41.1 y Dart 3.11.0
- Git
- Un emulador o un celular conectado

## 2. Cómo ejecutar el proyecto

```bash
# 1. Descargar el proyecto
git clone https://github.com/Ronal200/wallet-unsaac-choquenaira-ronal.git
cd wallet-unsaac-choquenaira-ronal

# 2. Instalar dependencias
flutter pub get

# 3. Revisar el código
flutter analyze

# 4. Ejecutar las pruebas
flutter test

# 5. Abrir la app
flutter run
```

Resultado esperado:

- `flutter analyze` → sin observaciones.
- `flutter test` → `All tests passed!` (todas las pruebas en verde).
- `flutter run` → la app muestra el saldo y la lista de movimientos.

## 3. Firebase (opcional)

La app **funciona sin Firebase**. Si ves el mensaje **«Firebase: no configurado»**, es normal: es el modo local.

Si quieres conectar tu propio Firebase:

1. Crea un proyecto en https://console.firebase.google.com/
2. Instala las herramientas:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
3. Inicia sesión: `firebase login`
4. Desde la raíz del proyecto ejecuta: `flutterfire configure`
5. Vuelve a ejecutar `flutter run`.

> **Importante:** estos archivos **no se suben** a GitHub (están en `.gitignore`):
> `google-services.json`, `key.properties`, `*.jks`, `*.keystore`, `serviceAccountKey.json`.
> El archivo `firebase_options.dart` queda como plantilla, sin claves reales.

## 4. Dependencias

| Paquete | Versión | Para qué sirve |
|---|---|---|
| `flutter_bloc` | 9.1.1 | Manejo de estado con BLoC |
| `equatable` | 3.0.0 | Comparar objetos por su valor |
| `bloc_test` | 10.0.0 | Probar el bloc (solo desarrollo) |

## 5. Estructura del proyecto

```text
lib/
├── main.dart
├── app.dart                        # Providers (repositorio y bloc)
└── features/wallet/
    ├── domain/                     # Movement, WalletSummary, WalletRepository
    ├── data/                       # InMemoryWalletRepository
    └── presentation/
        ├── blocs/movements/        # Eventos, estados y bloc
        ├── pages/                  # wallet_home_page.dart
        └── widgets/                # movement_tile.dart

test/
├── movements_bloc_test.dart        # Pruebas del bloc
└── movements_state_test.dart       # Pruebas de igualdad
```

**Regla simple:** la pantalla no tiene lógica de negocio. Solo muestra el estado y envía eventos.

## 6. Cómo funciona el flujo BLoC

```text
Pantalla ──(evento)──► MovementsBloc ──(usa)──► WalletRepository
   ▲                         │
   └──────(estado)───────────┘
```

**Eventos** (lo que el usuario quiere hacer):

| Evento | Qué hace |
|---|---|
| `MovementsStarted` | Carga los movimientos |
| `MovementAdded` | Agrega un movimiento |
| `MovementRemoved` | Elimina un movimiento |
| `MovementsCleared` | Vacía el historial |

**Estados** (lo que muestra la pantalla):

| Estado | Qué muestra |
|---|---|
| `MovementsInitial` | Aún no empezó la carga |
| `MovementsLoading` | Indicador de carga |
| `MovementsReady` | Saldo y lista de movimientos |
| `MovementsFailure` | Mensaje de error con botón de reintento |

**Decisiones principales:**

- Eventos y estados son clases `sealed`, así la pantalla usa un `switch` que cubre todos los casos.
- `Movement` y `WalletSummary` usan `Equatable` para comparar por valor.
- El bloc recibe el repositorio por inyección (`RepositoryProvider`), no lo crea él mismo.
- Solo la carga inicial muestra `Loading`; al agregar o eliminar, la lista sigue visible.
- El repositorio devuelve listas inmutables para que nadie las modifique desde afuera.

## 7. Pruebas

```bash
flutter test                                # todas
flutter test test/features/wallet/presentation/blocs/movements/movements_state_test.dart  # solo el bloc
```

| Archivo | Qué prueba |
|---|---|
| `movements_bloc_test.dart` | Estado inicial, alta, baja, eliminar id inexistente, limpieza y errores |
| `movements_state_test.dart` | Igualdad de estados y entidades |
| Pruebas de la Sesión 1 | Cálculo de saldo y repositorio en memoria |

Las tres pruebas obligatorias son: **estado inicial, alta y baja**.

## 8. Errores comunes

| Problema | Solución |
|---|---|
| `ProviderNotFoundException` | El `RepositoryProvider` debe estar por encima del `BlocProvider` en `app.dart` |
| La pantalla no se actualiza | Usar `BlocBuilder`, no `context.read`, para pintar datos |
| Una prueba espera `Loading` y falla | En alta y baja no se emite `Loading` |
| La prueba se queda colgada | Usar `Duration.zero` en el repositorio de pruebas |
| «Firebase: no configurado» | Es normal, es el modo local |

---

# PARTE 2 — Los cuatro retos

Cada reto está en su propia rama y tiene su commit. Para ver cada uno:

```bash
git switch reto-1   # o reto-2, reto-3, reto-4
flutter pub get
flutter test
flutter run
```

## Resumen

| Reto | Nivel | Rama | Estado |
|---|---|---|---|
| 1. Edición de un movimiento | Básico | `reto-1` |  ☑|
| 2. Guardado visible con `copyWith` | Intermedio | `reto-2` | ☑ |
| 3. Error visible y reintento | Intermedio | `reto-3` | ☑ |
| 4. Filtro por tipo con `BlocSelector` | Avanzado | `reto-4` | ☑  |

---

## Reto 1 — Edición de un movimiento

- **Qué se hizo:** `copyWith` en `Movement`, evento `MovementUpdated`, `updateMovement` en el contrato y en el repositorio en memoria, manejador en el bloc y diálogo de edición (título y monto).
- **Archivos modificados:** `movement.dart`, `wallet_repository.dart`, los tres repositorios, `movements_event.dart`, `movements_bloc.dart`, `movement_tile.dart`, `wallet_home_page.dart`, nuevo `edit_movement_dialog.dart`.
- **Prueba:** `R1: edita el movimiento conservando id y posición, y recalcula el saldo` (+ id inexistente y error).
- **Decisión de diseño:** `copyWith` no recibe `id` (cambiarlo crearía otro movimiento y rompería la eliminación). El repositorio reemplaza por índice para conservar la posición y no duplica si el id no existe. El saldo se recalcula en `WalletSummary`; el diálogo solo arma el movimiento.


---



## Reto 2 — Guardado visible con `copyWith`

- **Qué se hizo:** `isSaving` y `copyWith` en `MovementsReady`; el alta emite `Ready(isSaving: true)` y luego `Ready(isSaving: false)`; indicador «Guardando…» en la pantalla.
- **Archivos modificados:** `movements_state.dart`, `movements_bloc.dart`, `wallet_home_page.dart`, pruebas.
- **Prueba:** `R2: emite [guardando, listo] al agregar desde Ready`.
- **Decisión de diseño:** si el alta falla, `MovementsFailure` lleva `lastReady` para conservar la lista; `isSaving` está en `props`, por eso dos emisiones con el mismo valor no se repiten.


---

## Reto 3 — Error visible y reintento

- **Qué se hizo:** `BlocListener` con `listenWhen` + SnackBar con acción «Reintentar» (envía `MovementsStarted`); `WalletApp` acepta un repositorio inyectado; la vista de error completa solo se usa en la carga inicial.
- **Archivos modificados:** `app.dart`, `wallet_home_page.dart`, pruebas (`wallet_failure_snackbar_test.dart` nuevo).
- **Prueba:** de widget: aparece el SnackBar una sola vez, la lista no se pierde en un fallo de alta y «Reintentar» vuelve a leer el resumen.
- **Decisión de diseño:** el estado de fallo conserva `lastReady`, así la pantalla decide con datos del estado (no con banderas en la UI).

---

## Reto 4 — Filtro por tipo con `BlocSelector`

- **Qué se hizo:** `enum MovementFilter`, `filter` y `visibleMovements` en `MovementsReady`, evento `MovementsFilterChanged`, `SegmentedButton` y `BlocSelector` para la lista.
- **Archivos modificados:** `movements_state.dart`, `movements_event.dart`, `movements_bloc.dart`, `wallet_home_page.dart`, pruebas.
- **Pruebas:** ingresos, egresos y «todos» (saldo sin cambios), filtro conservado al agregar, evento ignorado sin resumen.
- **Decisión de diseño:** el filtro no está en `WalletSummary` (el dominio no sabe qué mira el usuario). `buildWhen` evita reconstruir el contenido principal (tarjeta de saldo) cuando solo cambia el filtro, y los `BlocSelector` repintan solo la barra y la lista. El selector de la lista descarta `isSaving` para no repintarla al parpadear el guardado.

---

# Verificacion final
```bash
flutter analyze
flutter test
```
Commits sugeridos: `feat(wallet): reto 1 edición de movimientos`, `feat(wallet): reto 2 guardado visible con isSaving`, `feat(wallet): reto 3 error visible con SnackBar y reintento`, `feat(wallet): reto 4 filtro por tipo con BlocSelector`.
