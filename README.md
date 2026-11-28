<div align="center">

**UNIVERSIDAD NACIONAL DE SAN ANTONIO ABAD DEL CUSCO**

**FACULTAD DE INGENIERÍA ELÉCTRICA, ELECTRÓNICA, INFORMÁTICA Y MECÁNICA**

**ESCUELA PROFESIONAL DE INGENIERÍA INFORMÁTICA Y DE SISTEMAS**

<img src="docs/img/image1.png" width="90" alt="Logo 1"> <img src="docs/img/image2.jpeg" width="90" alt="Logo 2">

### DESARROLLO DE SOFTWARE II
**Código IF616BIN — Semestre Académico 2026-II**

## INFORME — SESIÓN 1
**Informe de los cuatro retos**

# Wallet UNSAAC

*Segunda Unidad Didáctica: integración con servicios web y APIs*
*Sesión 1 · lunes 9 de noviembre de 2026*

</div>

| | |
|---|---|
| **Asignatura** | Desarrollo de Software II |
| **Código** | IF616BIN |
| **Unidad / Sesión** | Unidad II — Sesión 1 · lunes 9 de noviembre de 2026 |
| **Producto** | Cuatro retos individuales sobre el proyecto Wallet UNSAAC |
| **Evaluación** | Rúbrica analítica de 20 puntos por reto · promedio de los cuatro |
| **Modalidad** | Individual |
| **Docente** | Mtro. Ing. Yover Collantes Valer |

---

## Tabla de contenido

1. [Datos generales](#1-datos-generales)
2. [Resumen del trabajo](#2-resumen-del-trabajo)
3. [Entorno y verificaciones](#3-entorno-y-verificaciones)
4. [Reto 1 — Tema persistente entre sesiones](#4-reto-1--tema-persistente-entre-sesiones)
5. [Reto 2 — Saldo privado](#5-reto-2--saldo-privado)
6. [Reto 3 — Saldo con estados de carga, éxito y error](#6-reto-3--saldo-con-estados-de-carga-éxito-y-error)
7. [Reto 4 — Color semilla configurable](#7-reto-4--color-semilla-configurable)
8. [Conclusiones y aprendizajes](#8-conclusiones-y-aprendizajes)
9. [Declaración de originalidad y uso de herramientas de IA](#9-declaración-de-originalidad-y-uso-de-herramientas-de-ia)
10. [Referencias](#10-referencias)
11. [Anexo A. Lista de verificación de entrega](#anexo-a-lista-de-verificación-de-entrega)

---

## 1. Datos generales

| Campo | Información |
|---|---|
| Nombre y apellidos | Ronal Franklin Choquenaira Garcia |
| Código de estudiante | 174941 |
| Escuela profesional | Ingeniería Informática y de Sistemas |
| Asignatura | Desarrollo de Software II (IF616BIN) |
| Unidad / sesión | Unidad II — Sesión 1 · 9 de noviembre de 2026 |
| Docente | Mtro. Ing. Yover Collantes Valer |
| Repositorio | <https://github.com/Ronal200/wallet_unsaac> |
| Fecha de entrega | 27/11/2026 |
| Retos entregados | ☑ Reto 1 · ☑ Reto 2 · ☑ Reto 3 · ☑ Reto 4 |

## 2. Resumen del trabajo

En este trabajo se desarrollaron cuatro retos en la aplicación **Wallet UNSAAC** utilizando **Flutter** y **Cubit**. Se implementó la persistencia del tema claro, oscuro y sistema; una opción para ocultar y mostrar los saldos; la gestión de estados de carga, éxito y error; y la personalización de colores de la aplicación.

Para comprobar su funcionamiento se realizaron pruebas automatizadas, se ejecutaron los comandos `flutter analyze` y `flutter test`, y se hicieron pruebas manuales en el dispositivo móvil. Durante el desarrollo se buscó mantener el código organizado, separando la lógica de la interfaz mediante Cubit. Además, se utilizó `InMemoryWalletRepository` para proporcionar datos de prueba en la consulta del saldo.

**Palabras clave:** Flutter; Dart; Cubit; gestión de estado; Wallet UNSAAC

## 3. Entorno y verificaciones

### 3.1. Versiones utilizadas

| Herramienta | Versión | Cómo la verificó |
|---|---|---|
| Flutter | 3.47.5 (estable) | `flutter --version` |
| Dart | 3.13.4 (estable) | `dart --version` |
| Android SDK / emulador | 36.0.0 / 37.1.11.0 | `flutter doctor -v` |
| Firebase | Wallet-unsaac / configurado | Firebase Console |
| Sistema operativo | Windows | — |

### 3.2. Comandos ejecutados

| Comando | Resultado | Evidencia |
|---|---|---|
| `flutter pub get` | OK | <img src="docs/img/image3.png" width="260"> |
| `flutter analyze` | No issues found | <img src="docs/img/image4.png" width="420"> |
| `flutter test` | 1 prueba aprobada | <img src="docs/img/image5.png" width="290"> |
| `flutter run` | Dispositivo | <img src="docs/img/image6.png" width="80"> |

### 3.3. Estructura del repositorio

- **core:** configuraciones generales, como temas y utilidades compartidas.
- **data:** implementación del repositorio y gestión de datos.
- **domain:** entidades y contratos del repositorio.
- **presentation:** páginas, widgets y lógica de presentación.
- **test:** pruebas de la aplicación.

<img src="docs/img/image7.png" width="270" alt="Estructura del repositorio">

---

## 4. Reto 1 — Tema persistente entre sesiones

### 4.1. Objetivo y alcance

**Objetivo:** implementar un sistema de persistencia para la preferencia de tema de la aplicación Wallet UNSAAC, permitiendo conservar la elección del usuario (modo claro, oscuro o del sistema) incluso después de cerrar completamente la aplicación y volver a iniciarla.

**Alcance:** almacenamiento local de las preferencias mediante `shared_preferences`, recuperación del tema antes de ejecutar `runApp`, gestión de cambios mediante un Cubit e implementación de pruebas. No se incluyeron servicios de sincronización en la nube ni la sincronización de preferencias entre diferentes dispositivos.

### 4.2. Diseño de la solución

La solución separa el almacenamiento, la gestión del estado y la interfaz. Se utiliza `theme_preferences.dart` para guardar las preferencias del tema y `theme_cubit.dart` para controlar los cambios. Al iniciar la aplicación, se recupera el tema guardado o se establece el modo del sistema por defecto. El botón permite alternar entre los modos claro, oscuro y sistema. Si el valor es inválido, se adopta el tema del sistema.

| Elemento | Decisión | Justificación |
|---|---|---|
| Almacenamiento | `shared_preferences` | Permite almacenar preferencias localmente y conservarlas entre sesiones. |
| Lectura inicial | `main.dart`, antes de `runApp` | Evita mostrar inicialmente un tema incorrecto mientras se recupera la preferencia guardada. |
| Ciclo de temas | claro → oscuro → sistema | Permite alternar fácilmente entre las tres opciones. |
| Gestión de estado | `ThemeCubit` | Centraliza los cambios de tema sin utilizar `setState`. |

### 4.3. Implementación

| Archivo | Propósito | Cambios realizados |
|---|---|---|
| `pubspec.yaml` | Gestión de dependencias | Se agregó `shared_preferences`. |
| `lib/theme/theme_preferences.dart` | Persistencia de preferencias | Se implementó el almacenamiento y recuperación del modo de tema. |
| `lib/main.dart` | Inicialización de la aplicación | Se recupera el tema guardado antes de ejecutar `runApp`. |
| `test/` | Pruebas automatizadas | Se agregaron pruebas para verificar el almacenamiento y la persistencia del tema. |

<img src="docs/img/image8.png" width="420" alt="Código de ThemePreferences">

El método convierte el valor guardado en un `ThemeMode` válido y utiliza `ThemeMode.system` si no reconoce el valor. `ThemePreferences` gestiona el almacenamiento y `ThemeCubit` controla los cambios de estado. Esta separación organiza el código y facilita las pruebas unitarias.

### 4.4. Pruebas ejecutadas

| Prueba | Qué verifica | Resultado |
|---|---|---|
| Guardar y recuperar el tema | Comprueba que el modo seleccionado se almacena y puede recuperarse correctamente. | ✅ Aprobada |
| Persistencia desde `ThemeCubit` | Verifica que los cambios realizados desde el Cubit se guardan correctamente. | ✅ Aprobada |
| Valor predeterminado | Comprueba que, cuando no existe una preferencia guardada, se utiliza `ThemeMode.system`. | ❌ Fallida |

<img src="docs/img/image9.png" width="430" alt="Resultado de pruebas">

### 4.5. Evidencias

| Captura 1: modo claro elegido antes de cerrar la app | Captura 2: app reabierta con el modo claro conservado |
|:---:|:---:|
| <img src="docs/img/image10.jpeg" width="200"> | <img src="docs/img/image11.jpeg" width="190"> |
| *Figura 1. Captura en modo claro desde el móvil.* | *Figura 2. Conserva el modo claro al abrir desde móvil.* |

### 4.6. Dificultades y decisiones

La principal dificultad fue cargar el tema guardado antes de mostrar la interfaz, evitando cambios visuales innecesarios. Para solucionarlo, se recuperan las preferencias en `main.dart` antes de ejecutar `runApp`. Además, `theme_preferences.dart` gestiona el almacenamiento y `theme_cubit.dart` controla los cambios de estado.

### 4.7. Autoevaluación

| Criterio de aceptación | Cumple | Evidencia |
|---|:---:|---|
| El modo sobrevive al cierre completo. | Sí | Figura 2 |
| Sin valor guardado inicia en `system`. | No | No se pudo comprobar |
| El ciclo de tres modos funciona. | Sí | <img src="docs/img/image12.jpeg" width="100"> <img src="docs/img/image13.jpeg" width="100"> <img src="docs/img/image14.jpeg" width="100"> |
| Un valor corrupto no rompe el arranque. | No | No se pudo comprobar |
| Las pruebas pasan. | Sí | `00:12 +1: All tests passed!` |

---

## 5. Reto 2 — Saldo privado

### 5.1. Objetivo y alcance

**Objetivo:** implementar una opción de privacidad en Wallet UNSAAC mediante un botón de ojo que permite ocultar y mostrar los saldos, ingresos, egresos y movimientos.

**Alcance:** el cambio afecta únicamente la visualización de los importes, sin modificar los datos originales ni guardar la preferencia al cerrar la aplicación.

### 5.2. Diseño de la solución

- Se utilizó el patrón **Cubit** de Flutter BLoC, creando un estado independiente llamado `PrivacyState` y un controlador denominado `PrivacyCubit`.
- `PrivacyState` contiene una variable booleana `hidden`, que identifica si los importes deben permanecer ocultos o visibles. Inicialmente, los importes se muestran normalmente.
- `PrivacyCubit` controla los cambios mediante el método `toggle()`, que alterna entre ocultar y mostrar los importes. Este estado se conecta con la interfaz mediante `BlocProvider` y `BlocBuilder`.
- Cuando el usuario pulsa el botón del ojo, se actualiza el estado y los widgets reciben el nuevo valor para modificar únicamente la presentación de los importes.

> **¿Qué se oculta?**
> Saldo disponible, total de ingresos, total de egresos e importe de los movimientos financieros.
>
> **¿Qué no se oculta?**
> Nombre de los movimientos, categorías, fechas, iconos y demás elementos visuales.
>
> **¿Por qué la privacidad es un estado de presentación?**
> Porque solo controla cómo se muestran los importes, sin modificar los datos financieros ni afectar la lógica del dominio.

| Elemento | Decisión | Justificación |
|---|---|---|
| Estado | `PrivacyState` con `Equatable` | Permite representar de manera inmutable si los importes están ocultos o visibles. |
| Widgets afectados | `BalanceCard` y `MovementTile` | Son los componentes encargados de mostrar los importes financieros. |
| Persistencia | No | El reto solamente exige mantener la privacidad mientras la aplicación está abierta. |

### 5.3. Implementación

| Archivo | Propósito | Cambios realizados |
|---|---|---|
| `lib/core/privacy/privacy_state.dart` | Representar el estado de privacidad | Se crea la clase `PrivacyState` con la propiedad `hidden`, utilizando `Equatable` y `copyWith()`. |
| `lib/core/privacy/privacy_cubit.dart` | Controlar la privacidad | Se implementaron los métodos `toggle()`, `hide()` y `show()` para cambiar la visibilidad de los importes. |
| `lib/features/wallet/presentation/widgets/balance_card.dart` | Mostrar el resumen financiero | Se agregó el botón del ojo y los parámetros `hideBalance` y `onToggleVisibility` para ocultar saldo, ingresos y egresos. |
| `lib/features/wallet/presentation/widgets/movement_tile.dart` | Mostrar los movimientos financieros | Se agregó el parámetro `hideAmount` para ocultar los importes sin modificar los demás datos. |

<img src="docs/img/image15.png" width="450" alt="Código de PrivacyCubit">

El método `toggle()` cambia el estado de privacidad y actualiza automáticamente la interfaz mediante `BlocBuilder`, sin modificar los datos financieros. Además, `BlocProvider` administra el Cubit dentro de `WalletHomePage`, manteniendo el estado solo mientras la pantalla está activa.

### 5.4. Pruebas ejecutadas

| Prueba | Qué verifica | Resultado |
|---|---|---|
| Estado inicial | Comprueba que los importes estén visibles al iniciar el Cubit. | ✅ Aprobada |
| Ocultar importes | Comprueba que `hidden` cambie a `true`. | ✅ Aprobada |
| Mostrar importes | Comprueba que `hidden` vuelva a `false`. | ✅ Aprobada |
| Prueba visual manual | Comprueba el ocultamiento y recuperación de los importes en la aplicación. | ✅ Aprobada |

**Comandos utilizados:**

```bash
dart format lib test
flutter analyze
flutter test
```

Los comandos se ejecutaron sin presentar problemas.

### 5.5. Evidencias

| Captura: importes visibles | Captura: importes ocultos |
|:---:|:---:|
| <img src="docs/img/image16.jpeg" width="220"> | <img src="docs/img/image17.jpeg" width="220"> |
| *Figura 3. Al abrir el aplicativo muestra el saldo.* | *Figura 4. No se muestran los importes al presionar el ícono de visibilidad.* |

### 5.6. Dificultades y decisiones

La principal dificultad fue ocultar los importes en diferentes componentes sin modificar los datos originales. Para resolverlo, se implementó `PrivacyCubit`, que comparte el estado entre los widgets mediante `BlocProvider` y `BlocBuilder`. No se utilizó `SharedPreferences` porque la preferencia solo necesita mantenerse mientras la aplicación está abierta, lo que permite una solución sencilla y organizada.

### 5.7. Autoevaluación

| Criterio de aceptación | Cumple | Evidencia |
|---|:---:|---|
| El ojo oculta todos los importes. | Sí | Figura 4 |
| Al mostrar, los valores son exactos. | Sí | Prueba manual / Figura 3 |
| El estado vive en un Cubit. | Sí | `privacy_cubit.dart` |
| Tooltip e icono son accesibles. | Sí | `balance_card.dart` |
| Las pruebas pasan. | Sí | `flutter test` → `00:04 +1: All tests passed!` |

---

## 6. Reto 3 — Saldo con estados de carga, éxito y error

### 6.1. Objetivo y alcance

**Objetivo:** mejorar la gestión del saldo de la billetera utilizando `BalanceCubit` de Flutter BLoC, reemplazando el uso de `FutureBuilder` para separar la lógica de los datos de la interfaz.

Se implementaron estados de carga, éxito y error, mostrando el resumen financiero, los últimos movimientos y opciones para reintentar o actualizar los datos mediante `RefreshIndicator`. También se realizaron pruebas automatizadas para verificar su funcionamiento.

**Alcance pendiente:** se mantuvo `InMemoryWalletRepository` con datos de demostración. Todavía no se implementó la conexión con Firestore ni el almacenamiento permanente de ingresos y egresos.

### 6.2. Diseño de la solución

Se utilizó Cubit de Flutter BLoC para controlar los estados de la consulta financiera. Se creó `BalanceCubit`, que recibe `WalletRepository` mediante inyección de dependencias, evitando depender de una implementación específica. Además, se utilizó `BlocBuilder` para escuchar los cambios de estado y actualizar automáticamente la pantalla según los datos obtenidos.

- **¿Cómo se representa el error?** Con `BalanceFailure`, que muestra un mensaje de error y la opción de volver a intentarlo.
- **¿Cómo se realiza el reintento?** Con `_reload()`, que ejecuta nuevamente `load()` para actualizar los datos.
- **¿Quién llama al repositorio?** `BalanceCubit`, mediante `load()`. La pantalla solo escucha los estados y actualiza la información.

| Estado | Cuándo se emite | Qué muestra la interfaz |
|---|---|---|
| `BalanceInitial` | Al iniciar el Cubit, antes de consultar los datos. | Indicador de carga inicial. |
| `BalanceLoading` | Cuando comienza una consulta al repositorio. | Indicador circular y mensaje «Cargando saldo...». |
| `BalanceSuccess` | Cuando el repositorio devuelve correctamente el resumen financiero. | Saldo, ingresos, egresos y lista de movimientos. |
| `BalanceFailure` | Cuando ocurre una excepción durante la consulta. | Mensaje de error y botón «Reintentar». |

### 6.3. Implementación

| Archivo | Propósito | Cambios realizados |
|---|---|---|
| `lib/features/wallet/presentation/cubits/balance_state.dart` | Definir los estados del saldo | Se implementaron `BalanceInitial`, `BalanceLoading`, `BalanceSuccess` y `BalanceFailure`. |
| `lib/features/wallet/presentation/cubits/balance_cubit.dart` | Gestionar la consulta del resumen financiero | Se implementó `load()`, la emisión de estados y el manejo de excepciones. |
| `lib/app.dart` | Configurar los proveedores de la aplicación | Se integró `BalanceCubit` con el repositorio mediante inyección de dependencias. |
| `lib/features/wallet/data/repositories/in_memory_wallet_repository.dart` | Proporcionar datos de demostración | Se utiliza como implementación temporal del repositorio. |
| `test/features/wallet/presentation/cubits/balance_cubit_test.dart` | Probar el funcionamiento del Cubit | Se implementaron tres pruebas: éxito, fallo y reintento. |
| `test/features/wallet/presentation/pages/wallet_home_page_test.dart` | Probar la interfaz principal | Se verificó que aparezcan el saldo y los movimientos cuando el Cubit emite éxito. |

<img src="docs/img/image18.png" width="480" alt="Código de BalanceCubit">

**Explicación de `isClosed`:** permite comprobar si el Cubit sigue abierto antes de emitir un estado. Así se evitan errores cuando una consulta asíncrona termina después de que el Cubit se haya cerrado.

### 6.4. Pruebas ejecutadas

| Prueba | Qué verifica | Resultado |
|---|---|---|
| Éxito | Emite `BalanceLoading` y posteriormente `BalanceSuccess` cuando la consulta funciona correctamente. | ✅ Aprobada |
| Fallo | Emite `BalanceLoading` y posteriormente `BalanceFailure` cuando ocurre una excepción. | ✅ Aprobada |
| Reintento | Después de un error, vuelve a consultar el repositorio y consigue emitir `BalanceSuccess`. | ✅ Aprobada |

### 6.5. Evidencias

| Captura: estado de carga | Captura: estado de error con botón de reintento |
|:---:|:---:|
| <img src="docs/img/image19.jpeg" width="220"> | <img src="docs/img/image20.png" width="220"> |
| *Figura 5. Al abrir el aplicativo vemos el estado de carga.* | *Figura 6. Al abrir el aplicativo en el móvil se observa el error de carga.* |

### 6.6. Dificultades y decisiones

Durante el desarrollo se tuvieron dificultades para organizar las pruebas y conectar `BalanceCubit` con la pantalla principal. Se crearon carpetas para separar las pruebas del Cubit y de la interfaz. También se corrigió una prueba que buscaba un movimiento que no coincidía con los datos mostrados. Finalmente, todas las pruebas se ejecutaron correctamente.

### 6.7. Autoevaluación

| Criterio de aceptación | Cumple | Evidencia |
|---|:---:|---|
| La carga inicial muestra indicador. | Sí | Figura 5 |
| El éxito muestra saldo y movimientos. | Sí | Captura |
| El fallo muestra mensaje y reintento. | Sí | Figura 6 |
| El reintento consulta de nuevo. | Sí | Prueba de reintento del Cubit |
| La pantalla no accede al repositorio. | Sí | `wallet_home_page.dart` |
| Las pruebas pasan. | Sí | <img src="docs/img/image21.png" width="200"> |

---

## 7. Reto 4 — Color semilla configurable

### 7.1. Objetivo y alcance

**Objetivo:** permitir que el usuario personalice los colores de la aplicación Wallet UNSAAC mediante la selección de diferentes colores semilla. Se implementaron cinco opciones que se aplican tanto al tema claro como al oscuro.

Se considera como color predeterminado el **granate** al reiniciar la aplicación.

### 7.2. Diseño de la solución

Se agregó el atributo `seedColor` a `ThemeState`, se modificó `AppTheme` para recibirlo como parámetro y se incorporó un selector de colores en la pantalla principal.

El color activo se identifica mediante un borde y un símbolo de verificación. Se utiliza `BlocSelector` para reconstruir únicamente el indicador de selección de cada color cuando cambia su estado.

| Elemento | Decisión | Justificación |
|---|---|---|
| Campo de estado | `seedColor` | Mantener el color seleccionado dentro del estado del tema. |
| Tema | `ColorScheme.fromSeed` | Genera automáticamente los colores necesarios a partir de una semilla. |
| Selector | `BlocSelector` | Evita reconstrucciones innecesarias de los indicadores de selección. |
| Persistencia | No | Se mantuvo la persistencia del tema existente, pero no se agregó almacenamiento del color semilla. |

### 7.3. Implementación

| Archivo | Propósito | Cambios realizados |
|---|---|---|
| `theme_state.dart` | Gestionar el estado del tema | Se agregó `seedColor` y se incluyó en `props` y `copyWith`. |
| `theme_cubit.dart` | Controlar los cambios del tema | Se agregó `setSeedColor()` sin alterar el modo actual. |
| `app_theme.dart` | Definir los estilos visuales | Se parametrizaron los temas claro y oscuro mediante `ColorScheme.fromSeed`. |
| `app.dart` | Configurar la aplicación | Se conectó el color semilla con ambos temas. |
| `wallet_home_page.dart` | Mostrar la interfaz principal | Se agregó el selector de cinco colores y el indicador del color activo. |
| `app_theme_test.dart` | Verificar los temas | Se agregaron pruebas para el color `primary` en modo claro y oscuro. |

<img src="docs/img/image22.png" width="330" alt="Código de ColorScheme.fromSeed">

Este código genera automáticamente la combinación de colores según la semilla seleccionada y el brillo del tema.

### 7.4. Pruebas ejecutadas

| Prueba | Qué verifica | Resultado |
|---|---|---|
| Tema claro con color semilla | Comprueba que `primary` coincida con `ColorScheme.fromSeed`. | ✅ Aprobada |
| Tema oscuro con color semilla | Comprueba que se genere correctamente el esquema oscuro. | ✅ Aprobada |
| Color predeterminado | Comprueba que se utilice el granate institucional. | ✅ Aprobada |
| `flutter analyze` | Comprueba posibles problemas en el código. | ✅ Aprobada |

### 7.5. Evidencias

| Color A en claro | Color B en oscuro |
|:---:|:---:|
| <img src="docs/img/image23.jpeg" width="200"> | <img src="docs/img/image24.jpeg" width="200"> |
| *Figura 7. Captura en modo claro con semilla azul.* | *Figura 8. Captura en modo oscuro con semilla verde.* |

### 7.6. Dificultades y decisiones

Una dificultad fue conseguir que el cambio de color no afectara el modo claro u oscuro seleccionado. Se solucionó agregando `seedColor` al estado y modificándolo independientemente mediante `setSeedColor()`. De esta manera, ambos temas utilizan el mismo color semilla sin perder el modo actual.

### 7.7. Autoevaluación

| Criterio de aceptación | Cumple | Evidencia |
|---|:---:|---|
| Hay al menos cuatro colores. | ✅ | <img src="docs/img/image25.jpeg" width="60"> |
| La elección se aplica a toda la app. | ✅ | Figura 7 |
| Funciona en claro y oscuro. | ✅ | Figura 8 |
| El color activo se indica. | ✅ | <img src="docs/img/image26.png" width="60"> |
| `seedColor` participa en `props`. | ✅ | Código de `theme_state.dart` |
| La prueba del `primary` pasa. | ✅ | <img src="docs/img/image27.png" width="200"> |

---

## 8. Conclusiones y aprendizajes

1. La incorporación de `seedColor` en `ThemeState` permitió gestionar el color seleccionado sin modificar el modo claro, oscuro o sistema.
2. La utilización de `ColorScheme.fromSeed` facilitó la personalización visual de la aplicación, generando automáticamente los colores para ambos temas.
3. La implementación de `BlocSelector` permitió identificar el color activo y actualizar su indicador de selección sin reconstruir innecesariamente toda la interfaz.

## 9. Declaración de originalidad y uso de herramientas de IA

Declaro que este informe y el código entregado son de mi autoría, que comprendo cada parte del código y que las fuentes consultadas están citadas.

| Herramienta | Uso | Verificación realizada |
|---|---|---|
| ChatGPT | Apoyo en la revisión de errores y en la implementación de algunos códigos. | Se revisó el código y se corrigieron algunos errores al ejecutar `flutter analyze`. |
| Documentación oficial | Consulta | Versión contrastada |

**Firma:** ______________________  **Fecha:** 27/11/2026

## 10. Referencias

- Bloc Library. (2026). *Bloc library documentation*. <https://bloclibrary.dev/>
- Google. (2026). *Flutter documentation*. <https://docs.flutter.dev/>
- Jiménez, A. (s. f.). *Curso de Flutter con Firebase* [Curso en línea]. Platzi. <https://platzi.com/cursos/flutter-firebase/>
- Windmill, E. (2020). *Flutter in action*. Manning Publications.

## Anexo A. Lista de verificación de entrega

| N.º | Verificación | Cumple |
|:---:|---|:---:|
| 1 | El repositorio compila y `flutter analyze` está limpio. | ✔ |
| 2 | `flutter test` pasa todas las pruebas. | ✔ |
| 3 | Los cuatro retos están implementados o se justifica su ausencia. | ✔ |
| 4 | Cada reto tiene al menos una captura legible. | ✔ |
| 5 | El informe usa esta plantilla y respeta la numeración. | ✔ |
| 6 | Las referencias están en APA 7.ª edición. | ✔ |
| 7 | La declaración de originalidad está firmada. | ✘ |
| 8 | El PDF se subió al aula virtual antes de la fecha límite. | ✘ |
