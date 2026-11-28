import Foundation

/// What the app understood from one sentence.
struct Parsed: Equatable {
    var what = ""
    var who: String?
    var due: Date?
    var place: String?
}

/// Reads "Remind me to ___ by/at/when I get to ___" on the phone. No AI, no network.
enum Parser {
    static func parse(_ input: String, places: [String] = [], people: [String] = [], now: Date = .now) -> Parsed {
        var result = Parsed()
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        text = text.replacingOccurrences(of: #"^(?:please\s+)?remind me\s+(?:to\s+)?"#, with: "", options: [.regularExpression, .caseInsensitive])

        // Where: only places the user saved, so "at 5" is never mistaken for a place.
        let trigger = #"(?:(?:when|once|as soon as|next time)\s+i(?:'m|’m|\s+am|\s+get|\s+arrive|\s+reach)?(?:\s+back)?(?:\s+(?:to|at|in))?|at)"#
        for name in places.sorted(by: { $0.count > $1.count }) {
            let pattern = #"\s*,?\s*\b"# + trigger + #"\s+(?:the\s+|my\s+)?"# + NSRegularExpression.escapedPattern(for: name) + #"\b"#
            if let r = text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) {
                result.place = name
                text.replaceSubrange(r, with: " ")
                break
            }
        }

        // When: Apple's built-in date reader ("by 4pm", "tomorrow", "on Friday").
        if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue),
           let match = detector.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
           var date = match.date, let r = Range(match.range, in: text) {
            // "4pm" said at 5pm means tomorrow at 4pm.
            if date < now, now.timeIntervalSince(date) < 86_400 {
                date = Calendar.current.date(byAdding: .day, value: 1, to: date) ?? date
            }
            result.due = date
            let before = String(text[..<r.lowerBound]).replacingOccurrences(of: #"\s*\b(?:by|at|on|before|until|around)\s*$"#, with: "", options: [.regularExpression, .caseInsensitive])
            text = before + " " + text[r.upperBound...]
        }

        // Who: a name the user has used before, or a capitalized name after "ask", "call", "with"…
        let placeNames = Set(places.map { $0.lowercased() })
        if let known = people.first(where: { text.range(of: #"\b"# + NSRegularExpression.escapedPattern(for: $0) + #"\b"#, options: [.regularExpression, .caseInsensitive]) != nil }) {
            result.who = known
        } else if let regex = try? NSRegularExpression(pattern: #"(?:\b(?i:ask|call|text|tell|email|ping|message|thank|pay|meet|see|with|for|from|to)\s+|@)(\p{Lu}[\p{L}'’-]+)"#) {
            let skip: Set<String> = ["the", "my", "me", "him", "her", "them", "an"]
            for m in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                guard let r = Range(m.range(at: 1), in: text) else { continue }
                let name = String(text[r]).replacingOccurrences(of: #"['’]s$"#, with: "", options: .regularExpression)
                if !skip.contains(name.lowercased()), !placeNames.contains(name.lowercased()) {
                    result.who = name
                    break
                }
            }
        }
        text = text.replacingOccurrences(of: "@", with: "")

        // What: whatever is left, tidied up.
        text = text.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: " ,.;:-"))
        text = text.replacingOccurrences(of: #"^to\s+"#, with: "", options: [.regularExpression, .caseInsensitive])
        result.what = text.prefix(1).uppercased() + text.dropFirst()
        return result
    }
}
