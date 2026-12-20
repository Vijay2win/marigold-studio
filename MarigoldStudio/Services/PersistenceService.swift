import Foundation
import UIKit

struct StudioProgress: Codable, Equatable {
    var stars: Int = 0
    var completedCrosswords: Set<String> = []
    var completedPatterns: Set<String> = []
    var savedSentences: [SavedSentence] = []
    var savedArtworks: [SavedArtwork] = []
}

final class PersistenceService {
    let baseDirectory: URL
    private let progressURL: URL
    private let artworksDirectory: URL
    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(baseDirectory: URL? = nil) {
        if let baseDirectory {
            self.baseDirectory = baseDirectory
        } else {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            // Folder name kept from the app's earlier name so saved
            // paintings and sentences carry over after the rename.
            self.baseDirectory = docs.appendingPathComponent("ShanviStudioData", isDirectory: true)
        }
        self.progressURL = self.baseDirectory.appendingPathComponent("progress.json")
        self.artworksDirectory = self.baseDirectory.appendingPathComponent("Artworks", isDirectory: true)

        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec

        ensureDirectoriesExist()
    }

    private func ensureDirectoriesExist() {
        try? fileManager.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: artworksDirectory, withIntermediateDirectories: true)
    }

    func loadProgress() -> StudioProgress {
        ensureDirectoriesExist()
        guard let data = try? Data(contentsOf: progressURL),
              let progress = try? decoder.decode(StudioProgress.self, from: data) else {
            return StudioProgress()
        }
        return progress
    }

    @discardableResult
    func saveProgress(_ progress: StudioProgress) -> Bool {
        ensureDirectoriesExist()
        guard let data = try? encoder.encode(progress) else { return false }
        do {
            try data.write(to: progressURL, options: [.atomic])
            return true
        } catch {
            return false
        }
    }

    func saveArtworkImage(_ image: UIImage, id: UUID) -> String? {
        ensureDirectoriesExist()
        let filename = "\(id.uuidString).png"
        let url = artworksDirectory.appendingPathComponent(filename)
        guard let data = image.pngData() else { return nil }
        do {
            try data.write(to: url, options: [.atomic])
            return filename
        } catch {
            return nil
        }
    }

    func loadArtworkImage(filename: String) -> UIImage? {
        let url = artworksDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func deleteArtworkImage(filename: String) {
        let url = artworksDirectory.appendingPathComponent(filename)
        try? fileManager.removeItem(at: url)
    }
}
