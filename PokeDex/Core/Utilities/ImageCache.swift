//
//  ImageCache.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import UIKit

/// Abstraction of a remote image cache.
protocol ImageCaching: Sendable {
    func image(for url: URL) async throws -> UIImage
}

/// Two-level image cache, implemented as an `actor` to serialize
/// access to its mutable state without manual locks:
/// 1. Memory: `NSCache` (fast, purged under memory pressure).
/// 2. Disk: the session's `URLCache` (persists across launches).
///
/// It also deduplicates concurrent downloads of the same URL.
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
                throw APIError.decoding("The downloaded data is not a valid image.")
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
