import SwiftUI

/// Permite inyectar la caché de imágenes a través del entorno de SwiftUI,
/// con `ImageCache.shared` como valor por defecto.
private struct ImageCacheKey: EnvironmentKey {
    static let defaultValue: ImageCaching = ImageCache.shared
}

extension EnvironmentValues {
    var imageCache: ImageCaching {
        get { self[ImageCacheKey.self] }
        set { self[ImageCacheKey.self] = newValue }
    }
}
