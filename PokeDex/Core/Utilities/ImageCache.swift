import UIKit

/// Abstracción de una caché de imágenes remotas.
protocol ImageCaching: Sendable {
    func image(for url: URL) async throws -> UIImage
}

/// Caché de imágenes en dos niveles, implementada como `actor` para serializar el
/// acceso a su estado mutable sin locks manuales:
/// 1. Memoria: `NSCache` (rápida, se purga bajo presión de memoria).
/// 2. Disco: `URLCache` de la sesión (persiste entre lanzamientos).
///
/// Además deduplica descargas concurrentes de la misma URL.
actor ImageCache: ImageCaching {
    static let shared = ImageCache()

    private let memoryCache = NSCache<NSURL, UIImage>()
    private let session: URLSession
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    init(countLimit: Int = 200) {
        memoryCache.countLimit = countLimit

        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.urlCache = URLCache(
            memoryCapacity: 20 * 1024 * 1024,    // 20 MB
            diskCapacity: 200 * 1024 * 1024,     // 200 MB
            directory: nil
        )
        self.session = URLSession(configuration: configuration)
    }

    func image(for url: URL) async throws -> UIImage {
        if let cached = memoryCache.object(forKey: url as NSURL) {
            return cached
        }

        if let existing = inFlight[url] {
            return try await existing.value
        }

        let task = Task<UIImage, Error> { [session] in
            let (data, _) = try await session.data(from: url)
            guard let image = UIImage(data: data) else {
                throw APIError.decoding("Los datos descargados no son una imagen válida.")
            }
            return image
        }
        inFlight[url] = task

        do {
            let image = try await task.value
            memoryCache.setObject(image, forKey: url as NSURL)
            inFlight[url] = nil
            return image
        } catch {
            inFlight[url] = nil
            throw error
        }
    }
}
