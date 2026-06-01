# PokeDex

Native iOS app that consumes the [PokéAPI](https://pokeapi.co/): a Pokémon list with
infinite scroll, search, type filter, an enriched detail screen (stats chart +
evolution chain), persisted favorites and image caching.

### Features
- **List** with infinite scroll and cached thumbnails.
- **Search** by any element (name, number or type).
- **Type filter** with multi-select chips (combines with the search).
- **Favorites** with a reactive heart per row and a dedicated tab (SwiftData).
- **Detail**: artwork, types, measurements, abilities, a stats chart
  (Swift Charts) and a navigable evolution chain.
- **Resilient networking**: retries with exponential backoff and offline handling.

## Stack

- **Swift 6**, Xcode 26+, **iOS 17+**
- **SwiftUI** for the views
- **MVVM** with view models isolated to the `@MainActor` (`@Observable`, iOS 17+)
- **Lightweight Coordinator**: `Route` enum + `NavigationStack` managed by `AppCoordinator`
- **URLSession + async/await** (no third parties): generic `APIClient` with
  `request<T: Decodable & Sendable>(_:) async throws -> T`
- **Repository pattern** with protocols: `PokemonRepository` → `PokemonRepositoryImpl(apiClient:)`
- **Manual DI via singleton**: `AppContainer` exposes repositories and cache
- **SwiftData** for favorites (`FavoritePokemon { id, name, addedAt }`)
- **Concurrency**: `@MainActor` on view models, `ImageCache` as an `actor`, `Sendable` where it belongs
- **Tests** (Swift Testing): repository with a mock `APIClient` and view model (loading→loaded / loading→error)

## How to run

```bash
open PokeDex.xcodeproj   # scheme PokeDex, iOS 17+ simulator, ⌘R
```

Tests: ⌘U, or from the terminal:

```bash
xcodebuild test -project PokeDex.xcodeproj -scheme PokeDex \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Architecture

Clean Architecture: dependencies always point toward the domain. The UI and data
layers depend on protocols defined in `Domain`; `AppContainer` is the only place
that knows the concrete implementations.

```
App ──► Features ──► Domain ◄── Core (Networking / Persistence / Utilities)
```

- **App** — entry point (`PokeDexApp`), `RootTabView`, `AppCoordinator` (routing) and `AppContainer` (DI).
- **Features** — one folder per screen (View + ViewModel): `PokemonList`, `PokemonDetail`, `Favorites`.
- **Domain** — `Models` (no JSON keys) and `Repositories` (protocol + implementation).
- **Core** — `Networking` (`APIClient`, `Endpoint`, `APIError`, DTOs + mapper),
  `Persistence` (SwiftData), `Utilities` (`ImageCache` actor, `CachedAsyncImage`, etc.).

## Key decisions

- **List + detail**: `/pokemon` only returns name + URL, so for each item its detail
  (`/pokemon/{id}`) is fetched **in parallel** with a `TaskGroup`, preserving order,
  to obtain types and image. The full detail is re-fetched when opening the screen
  (served instantly from the `URLCache`).
- **Infinite scroll**: the next page loads when the last item is rendered.
- **Search**: filters the already-loaded Pokémon locally by **any element**
  (name, Pokédex number or type). The logic is static and pure → testable.
- **Image cache**: `ImageCache` (`actor`) combines `NSCache` (memory) and `URLCache`
  (disk) and deduplicates concurrent downloads of the same URL.
- **Favorites**: SwiftData via `FavoritesStore`, which encapsulates the `ModelContext` so
  the view models don't depend on SwiftData directly. The list mirrors the ids in
  memory (`favoriteIDs`) and re-syncs on appear.
- **Evolution chain**: `/pokemon-species` → `/evolution-chain` is queried and the
  recursive structure is flattened; each stage's artwork is derived from the id (no extra requests).
- **Networking resilience**: `DefaultAPIClient` retries transient failures (offline,
  transport, 5xx) with exponential backoff; it does not retry 4xx or decoding errors.

## Folder structure

```
PokeDex/
  App/
    PokeDexApp.swift            // @main
    RootTabView.swift           // TabView + NavigationStacks
    AppContainer.swift          // DI singleton
    AppCoordinator.swift        // Route enum + routing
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
    Models/        (Pokemon, PokemonDetail, PokemonType, PokemonPage, EvolutionStage)
    Repositories/  (PokemonRepository, PokemonRepositoryImpl)
PokeDexTests/
  PokemonRepositoryTests.swift
  PokemonListViewModelTests.swift
  PokemonDetailViewModelTests.swift
  FavoritesTests.swift
  APIClientTests.swift
  Mocks/    (MockAPIClient, MockPokemonRepository, TestJSON, StubURLProtocol)
  Support/  (SwiftDataTestSupport)
```
