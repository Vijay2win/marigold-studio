import Foundation
import SwiftUI
import UIKit

@MainActor
final class AppState: ObservableObject {
    @Published private(set) var stars: Int
    @Published private(set) var completedCrosswords: Set<String>
    @Published private(set) var completedPatterns: Set<String>
    @Published private(set) var savedSentences: [SavedSentence]
    @Published private(set) var savedArtworks: [SavedArtwork]

    /// Set by the home screen's "Paint it" button so Art Studio opens
    /// on today's idea instead of a random one. Not persisted.
    @Published var pendingArtIdeaIndex: Int? = nil

    let persistence: PersistenceService

    init(persistence: PersistenceService = PersistenceService()) {
        self.persistence = persistence
        let progress = persistence.loadProgress()
        self.stars = progress.stars
        self.completedCrosswords = progress.completedCrosswords
        self.completedPatterns = progress.completedPatterns
        self.savedSentences = progress.savedSentences.sorted { $0.createdAt > $1.createdAt }
        self.savedArtworks = progress.savedArtworks.sorted { $0.createdAt > $1.createdAt }
    }

    func addStars(_ count: Int) {
        guard count > 0 else { return }
        stars += count
        persist()
    }

    func markCrosswordComplete(_ id: String) {
        completedCrosswords.insert(id)
        persist()
    }

    func markPatternComplete(_ id: String) {
        completedPatterns.insert(id)
        persist()
    }

    func addSentence(_ sentence: SavedSentence) {
        let trimmed = sentence.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let cleaned = SavedSentence(
            id: sentence.id,
            text: trimmed,
            emoji: sentence.emoji,
            sceneTitle: sentence.sceneTitle,
            createdAt: sentence.createdAt
        )
        savedSentences.insert(cleaned, at: 0)
        persist()
    }

    func deleteSentence(id: UUID) {
        savedSentences.removeAll { $0.id == id }
        persist()
    }

    @discardableResult
    func addArtwork(title: String, sentence: String, templateName: String, image: UIImage) -> SavedArtwork? {
        let id = UUID()
        guard let filename = persistence.saveArtworkImage(image, id: id) else { return nil }
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let artwork = SavedArtwork(
            id: id,
            title: cleanTitle.isEmpty ? "My Painting" : cleanTitle,
            captionSentence: sentence.trimmingCharacters(in: .whitespacesAndNewlines),
            templateName: templateName,
            imageFilename: filename,
            createdAt: Date()
        )
        savedArtworks.insert(artwork, at: 0)
        persist()
        return artwork
    }

    func deleteArtwork(id: UUID) {
        if let artwork = savedArtworks.first(where: { $0.id == id }) {
            persistence.deleteArtworkImage(filename: artwork.imageFilename)
        }
        savedArtworks.removeAll { $0.id == id }
        persist()
    }

    func loadArtworkImage(for artwork: SavedArtwork) -> UIImage? {
        persistence.loadArtworkImage(filename: artwork.imageFilename)
    }

    private func persist() {
        let progress = StudioProgress(
            stars: stars,
            completedCrosswords: completedCrosswords,
            completedPatterns: completedPatterns,
            savedSentences: savedSentences,
            savedArtworks: savedArtworks
        )
        persistence.saveProgress(progress)
    }
}
