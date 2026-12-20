import SwiftUI

/// Animal Names: a big animal picture, choose its name.
/// Levels get trickier (similar-looking animals as choices) and
/// every correct answer teaches a fun fact, spoken aloud.
struct AnimalQuizView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    struct Animal: Identifiable, Equatable {
        let emoji: String
        let name: String
        let fact: String
        let level: Int
        var id: String { name }
    }

    static let animals: [Animal] = [
        // Level 1: familiar animals, 3 choices
        Animal(emoji: "🐶", name: "Dog", fact: "Dogs can smell 40 times better than people!", level: 1),
        Animal(emoji: "🐱", name: "Cat", fact: "Cats sleep for about 13 hours every day.", level: 1),
        Animal(emoji: "🐘", name: "Elephant", fact: "Elephants are the biggest land animals on Earth.", level: 1),
        Animal(emoji: "🦁", name: "Lion", fact: "A lion's roar can be heard 8 kilometers away!", level: 1),
        Animal(emoji: "🐢", name: "Turtle", fact: "Some turtles can live for more than 100 years.", level: 1),
        Animal(emoji: "🦋", name: "Butterfly", fact: "Butterflies taste with their feet!", level: 1),
        Animal(emoji: "🐠", name: "Fish", fact: "Fish breathe underwater using their gills.", level: 1),
        Animal(emoji: "🦉", name: "Owl", fact: "Owls can turn their heads almost all the way around.", level: 1),
        Animal(emoji: "🐰", name: "Rabbit", fact: "A rabbit's teeth never stop growing.", level: 1),
        Animal(emoji: "🦒", name: "Giraffe", fact: "Giraffes have the longest necks of any animal.", level: 1),
        Animal(emoji: "🐧", name: "Penguin", fact: "Penguins are birds, but they swim instead of fly.", level: 1),
        Animal(emoji: "🦊", name: "Fox", fact: "Foxes use Earth's magnetic field to hunt under snow!", level: 1),
        // Level 2: less common, 4 choices
        Animal(emoji: "🦩", name: "Flamingo", fact: "Flamingos are pink because of the shrimp they eat.", level: 2),
        Animal(emoji: "🦚", name: "Peacock", fact: "Only male peacocks have the beautiful tail feathers.", level: 2),
        Animal(emoji: "🦔", name: "Hedgehog", fact: "A hedgehog has about 5,000 spines on its back.", level: 2),
        Animal(emoji: "🦦", name: "Otter", fact: "Otters hold hands while sleeping so they don't float away.", level: 2),
        Animal(emoji: "🦥", name: "Sloth", fact: "Sloths move so slowly that algae grows on their fur.", level: 2),
        Animal(emoji: "🦘", name: "Kangaroo", fact: "Baby kangaroos are called joeys and live in a pouch.", level: 2),
        Animal(emoji: "🦓", name: "Zebra", fact: "Every zebra has its own unique stripe pattern.", level: 2),
        Animal(emoji: "🦛", name: "Hippopotamus", fact: "Hippos can hold their breath for 5 minutes underwater.", level: 2),
        Animal(emoji: "🦏", name: "Rhinoceros", fact: "A rhino's horn is made of the same stuff as your fingernails.", level: 2),
        Animal(emoji: "🐊", name: "Crocodile", fact: "Crocodiles cannot stick out their tongues.", level: 2),
        Animal(emoji: "🦂", name: "Scorpion", fact: "Scorpions glow under ultraviolet light!", level: 2),
        Animal(emoji: "🦑", name: "Squid", fact: "Squids have three hearts!", level: 2),
        Animal(emoji: "🐙", name: "Octopus", fact: "An octopus has three hearts and blue blood.", level: 2),
        Animal(emoji: "🦜", name: "Parrot", fact: "Some parrots can learn hundreds of words.", level: 2),
        Animal(emoji: "🦢", name: "Swan", fact: "Swans mate for life and stay together for years.", level: 2),
        Animal(emoji: "🦝", name: "Raccoon", fact: "Raccoons wash their food before eating it.", level: 2),
        // Level 3: tricky look-alikes and expert animals, 4 choices
        Animal(emoji: "🦙", name: "Llama", fact: "Llamas hum to talk to each other.", level: 3),
        Animal(emoji: "🦌", name: "Deer", fact: "Only male deer grow antlers, and they shed them every year.", level: 3),
        Animal(emoji: "🐆", name: "Leopard", fact: "Leopards can carry prey twice their weight up a tree.", level: 3),
        Animal(emoji: "🐅", name: "Tiger", fact: "No two tigers have the same stripes.", level: 3),
        Animal(emoji: "🦍", name: "Gorilla", fact: "Gorillas can learn sign language to talk with people.", level: 3),
        Animal(emoji: "🦧", name: "Orangutan", fact: "Orangutan means person of the forest.", level: 3),
        Animal(emoji: "🦬", name: "Bison", fact: "Bison can run faster than horses, up to 55 kilometers per hour.", level: 3),
        Animal(emoji: "🐃", name: "Water Buffalo", fact: "Water buffalo love to cool off in muddy water.", level: 3),
        Animal(emoji: "🦡", name: "Badger", fact: "Honey badgers are some of the bravest animals in the world.", level: 3),
        Animal(emoji: "🦨", name: "Skunk", fact: "A skunk's spray can be smelled a kilometer away!", level: 3),
        Animal(emoji: "🦫", name: "Beaver", fact: "Beaver teeth are orange because they contain iron.", level: 3),
        Animal(emoji: "🦤", name: "Dodo", fact: "The dodo is extinct. It lived on the island of Mauritius.", level: 3),
        Animal(emoji: "🦣", name: "Mammoth", fact: "Mammoths were giant furry relatives of elephants.", level: 3),
        Animal(emoji: "🦕", name: "Sauropod", fact: "Sauropods were the longest dinosaurs, with very long necks.", level: 3),
        Animal(emoji: "🦖", name: "Tyrannosaurus", fact: "T. rex had teeth as big as bananas!", level: 3),
        Animal(emoji: "🐡", name: "Pufferfish", fact: "Pufferfish blow up like a balloon to scare predators.", level: 3),
        Animal(emoji: "🦐", name: "Shrimp", fact: "A shrimp's heart is in its head!", level: 3),
        Animal(emoji: "🦞", name: "Lobster", fact: "Lobsters can live for more than 100 years.", level: 3),
        Animal(emoji: "🦀", name: "Crab", fact: "Crabs walk sideways because of how their legs bend.", level: 3),
        Animal(emoji: "🐌", name: "Snail", fact: "Snails can sleep for up to three years!", level: 3)
    ]

    @State private var level = 2
    @State private var queue: [Animal] = []
    @State private var choices: [String] = []
    @State private var correctCount = 0
    @State private var finishedAtLevel = 0
    @State private var praise: String? = nil
    @State private var wrongName: String? = nil
    static let correctPerLevelUp = 8

    private var current: Animal? { queue.first }
    private var choiceCount: Int { level == 1 ? 3 : 4 }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                ForEach(1...3, id: \.self) { item in
                    ChoiceChip(text: "Level \(item)",
                               emoji: item == 1 ? "🌱" : (item == 2 ? "🌿" : "🌳"),
                               accent: StudioTheme.brainIndigo,
                               isSelected: level == item) {
                        level = item
                        finishedAtLevel = 0
                        newRound()
                    }
                }
                Spacer()
                Text("⭐ \(correctCount) correct")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.brainIndigo)
            }

            if let current {
                VStack(spacing: 16) {
                    Text("What animal is this?")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.inkSecondary)
                    Text(current.emoji)
                        .font(.system(size: 150))
                        .padding(28)
                        .background(RoundedRectangle(cornerRadius: 32)
                            .fill(StudioTheme.brainIndigoSoft))
                }
                .frame(maxWidth: .infinity)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                          spacing: 16) {
                    ForEach(choices, id: \.self) { name in
                        Button {
                            choose(name)
                        } label: {
                            HStack {
                                Text(name)
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                                Spacer()
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundStyle(StudioTheme.brainIndigo)
                            }
                            .padding(22)
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 24)
                                .fill(wrongName == name ? StudioTheme.artCoralSoft : Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(StudioTheme.brainIndigo.opacity(0.45), lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Text("Tap the speaker word to hear it. Take your time!")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(24)
        .studioCard(accent: StudioTheme.brainIndigo)
        .onAppear {
            if queue.isEmpty { newRound() }
        }
        .overlay(alignment: .top) {
            if let praise {
                Text(praise)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(
                        LinearGradient(colors: [StudioTheme.brainIndigo,
                                                StudioTheme.artCoral],
                                       startPoint: .leading,
                                       endPoint: .trailing)))
                    .shadow(radius: 12, y: 5)
                    .padding(.top, 8)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.6), value: praise)
    }

    private func newRound() {
        queue = Self.animals.filter { $0.level == level }.shuffled()
        makeChoices()
    }

    private func makeChoices() {
        guard let current else { choices = []; return }
        var pool = Self.animals.filter { $0.level == level && $0.name != current.name }
            .map { $0.name }.shuffled()
        var options = [current.name]
        while options.count < choiceCount, let next = pool.popLast() {
            options.append(next)
        }
        choices = options.shuffled()
        wrongName = nil
    }

    private func choose(_ name: String) {
        guard let current else { return }
        if name != current.name {
            wrongName = name
            speech.speak("\(name). Good try! Look at the picture again. What animal is this?")
            return
        }
        correctCount += 1
        finishedAtLevel += 1
        appState.addStars(1)
        praise = "🎉 Yes! \(current.name)!"
        speech.speak("Yes! \(current.name)! \(current.fact)")
        queue.removeFirst()
        if queue.isEmpty {
            queue = Self.animals.filter { $0.level == level }.shuffled()
        }
        let levelingUp = finishedAtLevel >= Self.correctPerLevelUp && level < 3
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.6))
            praise = nil
            if levelingUp {
                level += 1
                finishedAtLevel = 0
                speech.speak("LEVEL UP! Level \(level) animals are trickier. You are an animal expert, Shanvi!")
                newRound()
            } else {
                makeChoices()
            }
        }
    }
}
