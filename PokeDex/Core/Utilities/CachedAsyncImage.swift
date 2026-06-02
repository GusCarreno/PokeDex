//
//  CachedAsyncImage.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import SwiftUI

/// Remote image with two-level cache (memory + disk) via `ImageCaching`.
///
/// Replaces `AsyncImage` to reuse the app's cache and deduplicate
/// downloads. Shows a placeholder while loading and an icon if it fails.
struct CachedAsyncImage: View {
    private enum Phase: Equatable {
        case loading
        case success(UIImage)
        case failure
    }

    let url: URL?
    @Environment(\.imageCache) private var imageCache
    @State private var phase: Phase = .loading

    var body: some View {
        Group {
            switch phase {
            case .loading:
                ZStack {
                    Color(.secondarySystemBackground)
                    ProgressView()
                }
            case .success(let image):
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            case .failure:
                ZStack {
                    Color(.secondarySystemBackground)
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .task(id: url) {
            await load()
        }
    }

    private func load() async {
        guard let url else {
            phase = .failure
            return
        }
        phase = .loading
        do {
            let image = try await imageCache.image(for: url)
            phase = .success(image)
        } catch {
            guard !Task.isCancelled else { return }
            phase = .failure
        }
    }
}
