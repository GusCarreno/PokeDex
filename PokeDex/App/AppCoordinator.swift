import SwiftUI

/// Destinos de navegación. Al ser `Hashable` se apilan en el `NavigationPath`.
/// Lleva solo `id` y `name`: el detalle completo lo carga su ViewModel.
enum Route: Hashable {
    case pokemonDetail(id: Int, name: String)
}

/// Coordinator ligero: centraliza el estado de navegación (tab seleccionado y un
/// `NavigationPath` por pestaña). Las vistas usan `NavigationLink(value:)`, así que
/// el coordinator solo posee el estado; no hay coordinators anidados.
@MainActor
@Observable
final class AppCoordinator {
    enum Tab: Hashable {
        case list
        case favorites
    }

    var selectedTab: Tab = .list
    var listPath = NavigationPath()
    var favoritesPath = NavigationPath()

    func openDetail(id: Int, name: String) {
        listPath.append(Route.pokemonDetail(id: id, name: name))
    }

    func popToRoot() {
        listPath = NavigationPath()
        favoritesPath = NavigationPath()
    }
}
