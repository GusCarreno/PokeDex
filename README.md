# PokeDex

App iOS nativa que consume la [PokéAPI](https://pokeapi.co/): listado de Pokémon con
scroll infinito, buscador, filtro por tipo, detalle enriquecido (gráfico de stats +
cadena evolutiva), favoritos persistidos y caché de imágenes.

### Funcionalidades
- **Listado** con scroll infinito y thumbnails cacheados.
- **Búsqueda** por cualquier elemento (nombre, número o tipo).
- **Filtro por tipo** con chips multi-selección (combina con la búsqueda).
- **Favoritos** con corazón reactivo por fila y pestaña dedicada (SwiftData).
- **Detalle**: artwork, tipos, medidas, habilidades, gráfico de estadísticas
  (Swift Charts) y cadena evolutiva navegable.
- **Red robusta**: reintentos con backoff exponencial y manejo de offline.

## Stack

- **Swift 6**, Xcode 26+, **iOS 17+**
- **SwiftUI** para las vistas
- **MVVM** con view models aislados al `@MainActor` (`@Observable`, iOS 17+)
- **Coordinator ligero**: enum `Route` + `NavigationStack` gestionados por `AppCoordinator`
- **URLSession + async/await** (sin terceros): `APIClient` con
  `request<T: Decodable & Sendable>(_:) async throws -> T` genérico
- **Repository pattern** con protocolos: `PokemonRepository` → `PokemonRepositoryImpl(apiClient:)`
- **DI manual por singleton**: `AppContainer` expone repositorios y caché
- **SwiftData** para favoritos (`FavoritePokemon { id, name, addedAt }`)
- **Concurrency**: `@MainActor` en view models, `ImageCache` como `actor`, `Sendable` donde corresponde
- **Tests** (Swift Testing): repository con mock del `APIClient` y view model (loading→loaded / loading→error)

## Cómo ejecutar

```bash
open PokeDex.xcodeproj   # scheme PokeDex, simulador iOS 17+, ⌘R
```

Tests: ⌘U, o por terminal:

```bash
xcodebuild test -project PokeDex.xcodeproj -scheme PokeDex \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Arquitectura

Clean Architecture: las dependencias apuntan siempre hacia el dominio. La capa de UI
y la de datos dependen de protocolos definidos en `Domain`; `AppContainer` es el único
punto que conoce las implementaciones concretas.

```
App ──► Features ──► Domain ◄── Core (Networking / Persistence / Utilities)
```

- **App** — entrada (`PokeDexApp`), `RootTabView`, `AppCoordinator` (routing) y `AppContainer` (DI).
- **Features** — una carpeta por pantalla (View + ViewModel): `PokemonList`, `PokemonDetail`, `Favorites`.
- **Domain** — `Models` (sin JSON keys) y `Repositories` (protocolo + implementación).
- **Core** — `Networking` (`APIClient`, `Endpoint`, `APIError`, DTOs + mapper),
  `Persistence` (SwiftData), `Utilities` (`ImageCache` actor, `CachedAsyncImage`, etc.).

## Decisiones clave

- **Listado + detalle**: `/pokemon` solo trae nombre + URL, así que por cada elemento se
  pide su detalle (`/pokemon/{id}`) **en paralelo** con un `TaskGroup`, preservando el orden,
  para obtener tipos e imagen. El detalle completo se re-consulta al abrir la pantalla
  (servido al instante desde el `URLCache`).
- **Scroll infinito**: se carga la siguiente página al renderizar el último elemento.
- **Buscador**: filtra localmente los Pokémon ya cargados por **cualquier elemento**
  (nombre, número de Pokédex o tipo). La lógica es estática y pura → testeable.
- **Caché de imágenes**: `ImageCache` (`actor`) combina `NSCache` (memoria) y `URLCache`
  (disco) y deduplica descargas concurrentes de la misma URL.
- **Favoritos**: SwiftData vía `FavoritesStore`, que encapsula el `ModelContext` para que
  los view models no dependan directamente de SwiftData. El listado espeja los ids en
  memoria (`favoriteIDs`) y se re-sincroniza al aparecer.
- **Cadena evolutiva**: se consulta `/pokemon-species` → `/evolution-chain` y se aplana
  la estructura recursiva; el artwork de cada etapa se deriva del id (sin peticiones extra).
- **Robustez de red**: `DefaultAPIClient` reintenta fallos transitorios (offline,
  transporte, 5xx) con backoff exponencial; no reintenta 4xx ni errores de decodificación.

## Estructura de carpetas

```
PokeDex/
  App/
    PokeDexApp.swift       // @main
    RootTabView.swift           // TabView + NavigationStacks
    AppContainer.swift          // DI singleton
    AppCoordinator.swift        // enum Route + routing
  Core/
    Networking/
      APIClient.swift
      APIError.swift
      Endpoint.swift
      DTOs/                     // DTOs (JSON keys) + PokemonMapper
    Persistence/
      FavoritePokemon.swift     // @Model SwiftData
      FavoritesStore.swift
    Utilities/
      ImageCache.swift          // actor
      CachedAsyncImage.swift
      ImageCacheEnvironment.swift
      PokemonType+Color.swift
  Features/
    PokemonList/   (View, ViewModel, State, Components)
    PokemonDetail/ (View, ViewModel)
    Favorites/     (View, ViewModel)
  Domain/
    Models/        (Pokemon, PokemonDetail, PokemonType, PokemonPage)
    Repositories/  (PokemonRepository, PokemonRepositoryImpl)
PokeDexTests/
  PokemonRepositoryTests.swift
  PokemonListViewModelTests.swift
  Mocks/           (MockAPIClient, MockPokemonRepository, TestJSON)
```
