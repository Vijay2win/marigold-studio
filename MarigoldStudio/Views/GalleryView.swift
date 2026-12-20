import SwiftUI

struct GalleryView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    enum Tab: String, CaseIterable, Identifiable {
        case paintings = "My Paintings"
        case sentences = "My Sentences"
        var id: String { rawValue }
        var emoji: String { self == .paintings ? "🖼️" : "💬" }
    }

    @State private var tab: Tab = .paintings
    @State private var selectedArtwork: SavedArtwork? = nil
    @State private var artworkToDelete: SavedArtwork? = nil
    @State private var sentenceToDelete: SavedSentence? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RoomHeader(emoji: "🖼️", title: "My Gallery & Book",
                           subtitle: "Everything you made, saved on this iPad",
                           accent: StudioTheme.galleryRose)

                HStack(spacing: 12) {
                    ForEach(Tab.allCases) { item in
                        ChoiceChip(text: item.rawValue, emoji: item.emoji,
                                   accent: StudioTheme.galleryRose,
                                   isSelected: tab == item) {
                            tab = item
                        }
                    }
                    Spacer()
                    StarBadge(stars: appState.stars)
                }

                switch tab {
                case .paintings:
                    paintingsGrid
                case .sentences:
                    sentencesList
                }
            }
            .padding(16)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .studioPage()
        .navigationTitle("My Gallery & Book")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .sheet(item: $selectedArtwork) { artwork in
            ArtworkDetailView(artwork: artwork)
                .environmentObject(appState)
                .environmentObject(speech)
        }
        .confirmationDialog("Delete this painting?",
                            isPresented: Binding(
                                get: { artworkToDelete != nil },
                                set: { if !$0 { artworkToDelete = nil } }
                            ),
                            titleVisibility: .visible) {
            Button("Delete Painting", role: .destructive) {
                if let artworkToDelete {
                    appState.deleteArtwork(id: artworkToDelete.id)
                }
                artworkToDelete = nil
            }
            Button("Keep It", role: .cancel) { artworkToDelete = nil }
        }
        .confirmationDialog("Delete this sentence?",
                            isPresented: Binding(
                                get: { sentenceToDelete != nil },
                                set: { if !$0 { sentenceToDelete = nil } }
                            ),
                            titleVisibility: .visible) {
            Button("Delete Sentence", role: .destructive) {
                if let sentenceToDelete {
                    appState.deleteSentence(id: sentenceToDelete.id)
                }
                sentenceToDelete = nil
            }
            Button("Keep It", role: .cancel) { sentenceToDelete = nil }
        }
    }

    @ViewBuilder
    private var paintingsGrid: some View {
        if appState.savedArtworks.isEmpty {
            emptyState(emoji: "🎨",
                       title: "No paintings yet",
                       message: "Go to the Art Studio, paint something you love, and tap Save to Gallery.")
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 22)], spacing: 22) {
                ForEach(appState.savedArtworks) { artwork in
                    VStack(alignment: .leading, spacing: 12) {
                        if let image = appState.loadArtworkImage(for: artwork) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 220)
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        } else {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(StudioTheme.surfaceMuted)
                                .frame(height: 220)
                                .overlay(Text("🎨").font(.system(size: 56)))
                        }
                        Text(artwork.title)
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(StudioTheme.inkPrimary)
                        if !artwork.captionSentence.isEmpty {
                            Text(artwork.captionSentence)
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(StudioTheme.inkSecondary)
                        }
                        HStack(spacing: 10) {
                            Text(artwork.createdAt, style: .date)
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(StudioTheme.inkSecondary)
                            Spacer()
                            if !artwork.captionSentence.isEmpty {
                                SpeakButton(text: artwork.captionSentence,
                                            tint: StudioTheme.galleryRose)
                            }
                            Button {
                                artworkToDelete = artwork
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
                            .accessibilityLabel("Delete \(artwork.title)")
                        }
                    }
                    .padding(18)
                    .studioCard(accent: StudioTheme.galleryRose)
                    .contentShape(Rectangle())
                    .onTapGesture { selectedArtwork = artwork }
                }
            }
        }
    }

    @ViewBuilder
    private var sentencesList: some View {
        if appState.savedSentences.isEmpty {
            emptyState(emoji: "💬",
                       title: "No sentences yet",
                       message: "Go to the Word Studio, build a sentence, and tap Save Sentence.")
        } else {
            VStack(spacing: 16) {
                ForEach(appState.savedSentences) { sentence in
                    HStack(spacing: 16) {
                        Text(sentence.emoji)
                            .font(.system(size: 38))
                            .frame(width: 68, height: 68)
                            .background(RoundedRectangle(cornerRadius: 20)
                                .fill(StudioTheme.wordLavenderSoft))
                        VStack(alignment: .leading, spacing: 5) {
                            Text(sentence.text)
                                .font(.system(.title2, design: .rounded).weight(.semibold))
                                .foregroundStyle(StudioTheme.inkPrimary)
                            Text("\(sentence.sceneTitle) · \(sentence.createdAt.formatted(date: .abbreviated, time: .omitted))")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(StudioTheme.inkSecondary)
                        }
                        Spacer()
                        Button {
                            speech.speak(sentence.text)
                        } label: {
                            Label("Listen", systemImage: "speaker.wave.2.fill")
                        }
                        .buttonStyle(StudioPillButtonStyle(background: StudioTheme.wordLavender))
                        Button {
                            speech.speak(sentence.text, slower: true)
                        } label: {
                            Label("Slowly", systemImage: "tortoise.fill")
                        }
                        .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.wordLavender))
                        Button {
                            sentenceToDelete = sentence
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
                        .accessibilityLabel("Delete sentence")
                    }
                    .padding(18)
                    .studioCard(accent: StudioTheme.wordLavender)
                }
            }
        }
    }

    private func emptyState(emoji: String, title: String, message: String) -> some View {
        VStack(spacing: 14) {
            Text(emoji).font(.system(size: 72))
            Text(title)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
            Text(message)
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(44)
        .frame(maxWidth: .infinity)
        .studioCard(accent: StudioTheme.galleryRose, background: StudioTheme.galleryRoseSoft)
    }
}

struct ArtworkDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService
    let artwork: SavedArtwork

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    if let image = appState.loadArtworkImage(for: artwork) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(StudioTheme.galleryRose.opacity(0.35), lineWidth: 2))
                    }
                    Text(artwork.title)
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.inkPrimary)
                    if !artwork.captionSentence.isEmpty {
                        Text(artwork.captionSentence)
                            .font(.system(.title2, design: .rounded))
                            .foregroundStyle(StudioTheme.inkSecondary)
                            .multilineTextAlignment(.center)
                        HStack(spacing: 12) {
                            Button {
                                speech.speak(artwork.captionSentence)
                            } label: {
                                Label("Listen", systemImage: "speaker.wave.2.fill")
                            }
                            .buttonStyle(StudioPillButtonStyle(background: StudioTheme.galleryRose))
                            Button {
                                speech.speak(artwork.captionSentence, slower: true)
                            } label: {
                                Label("Slowly", systemImage: "tortoise.fill")
                            }
                            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.galleryRose))
                        }
                    }
                    Text("\(artwork.templateName) · \(artwork.createdAt.formatted(date: .long, time: .omitted))")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(StudioTheme.inkSecondary)
                }
                .padding(32)
            }
            .studioPage()
            .navigationTitle(artwork.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.headline, design: .rounded).weight(.bold))
                }
            }
        }
    }
}
