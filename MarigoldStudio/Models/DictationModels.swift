import Foundation

/// Listen-and-type dictation sentences, generated combinatorially:
/// thousands of sentences across five complexity levels, from
/// three-word starters to compound sentences with richer vocabulary.
/// Deterministic by index, so progress is stable.
enum DictationLibrary {
    static let levelTitles = ["Starter", "Growing", "Confident",
                              "Storyteller", "Superstar"]

    private static let subjects = [
        "The cat", "My dog", "The bird", "A frog", "The elephant",
        "My sister", "The teacher", "A butterfly", "The turtle",
        "My friend", "The peacock", "A rabbit", "The monkey",
        "My grandmother", "The artist", "A dolphin", "The farmer",
        "My brother", "The owl", "A giraffe"
    ]
    private static let simpleVerbs = [
        "runs", "jumps", "sings", "sleeps", "plays", "dances",
        "smiles", "swims", "reads", "paints", "laughs", "hops"
    ]
    private static let places = [
        "in the garden", "near the river", "under the tree",
        "at the beach", "in the park", "beside the lake",
        "on the hill", "in the forest", "near the flowers",
        "under the rainbow", "at school", "in the meadow"
    ]
    private static let adjectives = [
        "happy", "gentle", "bright", "curious", "brave", "kind",
        "playful", "beautiful", "clever", "cheerful", "graceful",
        "wonderful"
    ]
    private static let objects = [
        "a colorful kite", "a shiny shell", "a sweet mango",
        "a picture book", "a red balloon", "a soft pillow",
        "a wooden boat", "a golden key", "a fresh flower",
        "a round stone", "a paper plane", "a tiny seed"
    ]
    private static let actions = [
        "carries", "finds", "draws", "holds", "watches", "plants",
        "collects", "builds", "shares", "discovers"
    ]
    private static let timePhrases = [
        "every morning", "after lunch", "before sunset",
        "on sunny days", "every evening", "after school",
        "in the spring", "on weekends"
    ]
    private static let reasons = [
        "because it makes everyone smile",
        "so the garden grows tall and green",
        "while the birds sing sweetly",
        "because sharing feels wonderful",
        "so friends can play together",
        "while the sun shines brightly",
        "because learning is an adventure",
        "so the whole family feels proud"
    ]
    private static let connectors = [
        "and then", "and later", "and after that", "and soon"
    ]
    private static let secondActions = [
        "tells a story to everyone", "sings a happy song",
        "paints a beautiful picture", "shares a sweet treat",
        "dances under the stars", "reads a wonderful book",
        "plants a tiny seed", "waves at the moon"
    ]

    /// Total distinct sentences across all levels.
    static var totalCount: Int {
        (1...5).reduce(0) { $0 + count(level: $1) }
    }

    static func count(level: Int) -> Int {
        switch level {
        case 1: return subjects.count * simpleVerbs.count
        case 2: return subjects.count * simpleVerbs.count * places.count
        case 3: return subjects.count * adjectives.count * actions.count * objects.count
        case 4: return subjects.count * actions.count * objects.count * places.count * timePhrases.count
        default: return subjects.count * actions.count * objects.count * connectors.count * secondActions.count * reasons.count
        }
    }

    static func sentence(level: Int, index: Int) -> String {
        var n = abs(index)
        func pick<T>(_ items: [T]) -> T {
            defer { n /= items.count }
            return items[n % items.count]
        }
        switch level {
        case 1:
            let subject = pick(subjects)
            let verb = pick(simpleVerbs)
            return "\(subject) \(verb)."
        case 2:
            let subject = pick(subjects)
            let verb = pick(simpleVerbs)
            let place = pick(places)
            return "\(subject) \(verb) \(place)."
        case 3:
            let subject = pick(subjects)
            let adjective = pick(adjectives)
            let action = pick(actions)
            let object = pick(objects)
            let noun = subject.split(separator: " ").last.map(String.init) ?? subject
            return "The \(adjective) \(noun.lowercased()) \(action) \(object)."
        case 4:
            let subject = pick(subjects)
            let action = pick(actions)
            let object = pick(objects)
            let place = pick(places)
            let time = pick(timePhrases)
            return "\(subject) \(action) \(object) \(place) \(time)."
        default:
            let subject = pick(subjects)
            let action = pick(actions)
            let object = pick(objects)
            let connector = pick(connectors)
            let second = pick(secondActions)
            let reason = pick(reasons)
            return "\(subject) \(action) \(object), \(connector) \(second) \(reason)."
        }
    }
}

/// Word splitting for spelling help: break a word into syllable-like
/// chunks she can sound out, e.g. butterfly -> but-ter-fly.
enum WordSplitter {
    static func split(_ word: String) -> [String] {
        let letters = Array(word.lowercased())
        guard letters.count > 3 else { return [word.lowercased()] }
        let vowels: Set<Character> = ["a", "e", "i", "o", "u", "y"]
        var chunks: [String] = []
        var start = 0
        var i = 1
        while i < letters.count - 1 {
            // Split before a consonant that follows a vowel and
            // precedes another vowel: but-ter, gar-den.
            if vowels.contains(letters[i - 1]),
               !vowels.contains(letters[i]),
               vowels.contains(letters[i + 1]),
               i - start >= 2 {
                chunks.append(String(letters[start..<i]))
                start = i
            }
            i += 1
        }
        chunks.append(String(letters[start...]))
        return chunks.filter { !$0.isEmpty }
    }

    static func splitDisplay(_ word: String) -> String {
        split(word).joined(separator: "-")
    }
}

/// Small edit distance for typo detection: is her word close?
enum TypoChecker {
    static func distance(_ a: String, _ b: String) -> Int {
        let a = Array(a.lowercased()), b = Array(b.lowercased())
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var previous = Array(0...b.count)
        for i in 1...a.count {
            var current = [i] + Array(repeating: 0, count: b.count)
            for j in 1...b.count {
                current[j] = min(
                    previous[j] + 1,
                    current[j - 1] + 1,
                    previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1))
            }
            previous = current
        }
        return previous[b.count]
    }

    static func isClose(_ typed: String, to target: String) -> Bool {
        let d = distance(typed, target)
        return d > 0 && d <= max(1, target.count / 3)
    }

    /// Friendly, specific fix-it help for a close typo.
    static func help(typed: String, target: String) -> String {
        let t = Array(typed.lowercased()), g = Array(target.lowercased())
        if t.count < g.count {
            return "You are missing a letter. Sound it out: \(WordSplitter.splitDisplay(target))."
        }
        if t.count > g.count {
            return "One letter too many. Sound it out: \(WordSplitter.splitDisplay(target))."
        }
        for i in t.indices where t[i] != g[i] {
            return "Almost! Letter \(i + 1) should be \(String(g[i]).uppercased()), not \(String(t[i]).uppercased()). Split it: \(WordSplitter.splitDisplay(target))."
        }
        return "Sound it out slowly: \(WordSplitter.splitDisplay(target))."
    }
}
