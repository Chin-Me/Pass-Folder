import Foundation
import UIKit

enum ImageStorageServiceError: LocalizedError {
    case imageEncodingFailed
    case applicationSupportUnavailable

    var errorDescription: String? {
        switch self {
        case .imageEncodingFailed:
            "The ticket image could not be saved."
        case .applicationSupportUnavailable:
            "Application Support storage is unavailable."
        }
    }
}

struct ImageStorageService {
    static let shared = ImageStorageService()

    private let originalsDirectoryName = "OriginalTicketImages"
    private let artworkDirectoryName = "ArtworkImages"

    func saveOriginalImageData(_ data: Data) throws -> String {
        try save(data: data, directoryName: originalsDirectoryName, fileExtension: "image")
    }

    func saveOriginalImage(_ image: UIImage) throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.94) else {
            throw ImageStorageServiceError.imageEncodingFailed
        }
        return try save(data: data, directoryName: originalsDirectoryName, fileExtension: "jpg")
    }

    func saveArtworkImage(_ image: UIImage) throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.88) else {
            throw ImageStorageServiceError.imageEncodingFailed
        }
        return try save(data: data, directoryName: artworkDirectoryName, fileExtension: "jpg")
    }

    func loadImage(filename: String?) -> UIImage? {
        guard let filename else { return nil }
        let url = storageRootURL().appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    private func save(data: Data, directoryName: String, fileExtension: String) throws -> String {
        let directoryURL = try directoryURL(named: directoryName)
        let fileName = "\(UUID().uuidString).\(fileExtension)"
        let relativePath = "\(directoryName)/\(fileName)"
        try data.write(to: directoryURL.appendingPathComponent(fileName), options: [.atomic])
        return relativePath
    }

    private func directoryURL(named directoryName: String) throws -> URL {
        let directoryURL = storageRootURL().appendingPathComponent(directoryName, isDirectory: true)
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        return directoryURL
    }

    private func storageRootURL() -> URL {
        guard let applicationSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return FileManager.default.temporaryDirectory
        }

        let bundleIdentifier = Bundle.main.bundleIdentifier ?? "PassFolder"
        return applicationSupport.appendingPathComponent(bundleIdentifier, isDirectory: true)
    }
}
