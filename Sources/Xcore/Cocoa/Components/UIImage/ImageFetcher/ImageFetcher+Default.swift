//
// Xcore
// Copyright © 2018 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UIKit)
import UIKit

final class DefaultImageFetcher: ImageFetcher {

    func canHandle(_ image: ImageRepresentable) -> Bool {
        image.imageSource.isValid
    }

    func fetch(_ image: ImageRepresentable, in _: UIImageView?) async throws -> Output {
        switch image.imageSource {
            case let .uiImage(image):
                return (image, .memory)
            case let .url(value):
                // Bundle image
                if let image = UIImage(named: value, in: image.bundle, compatibleWith: nil) {
                    return (image, .memory)
                }

                // If cached then return it from the cache.
                if let cacheKey = image.cacheKey, let image = ImageMemoryCache.shared[cacheKey] {
                    return (image, .memory)
                }

                guard let url = URL(string: value) else {
                    throw ImageFetcherError.notFound
                }

                // File url
                if url.isFileURL {
                    let data = try Data(contentsOf: url)

                    guard let image = UIImage(data: data) else {
                        throw ImageFetcherError.notFound
                    }

                    if let cacheKey = image.cacheKey {
                        ImageMemoryCache.shared[cacheKey] = image
                    }

                    return (image, .disk)
                } else if image.imageSource.isRemoteUrl {
                    // Remote url
                    return try await ImageDownloader.load(url: url)
                }

                throw ImageFetcherError.notFound
        }
    }

    func removeCache() {
        ImageDownloader.removeCache()
        ImageMemoryCache.shared.removeAll()
    }
}

// MARK: - ImageMemoryCache

/// Colocated `NSCache` for bundle/file `UIImage` hits (not the shared `Cache` component — **T-654**).
private final class ImageMemoryCache {
    nonisolated(unsafe) static let shared = ImageMemoryCache()

    private let storage = NSCache<ReferenceBox<String>, ReferenceBox<UIImage>>()

    subscript(key: String) -> UIImage? {
        get { storage.object(forKey: ReferenceBox(key))?.value }
        set {
            let keyBox = ReferenceBox(key)
            if let newValue {
                storage.setObject(ReferenceBox(newValue), forKey: keyBox)
            } else {
                storage.removeObject(forKey: keyBox)
            }
        }
    }

    func removeAll() {
        storage.removeAllObjects()
    }
}
#endif
