//
//  ImageCacheEnvironment.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// Allows injecting the image cache through the SwiftUI environment,
/// with `ImageCache.shared` as the default value.
private struct ImageCacheKey: EnvironmentKey {
    static let defaultValue: ImageCaching = ImageCache.shared
}

extension EnvironmentValues {
    var imageCache: ImageCaching {
        get { self[ImageCacheKey.self] }
        set { self[ImageCacheKey.self] = newValue }
    }
}
