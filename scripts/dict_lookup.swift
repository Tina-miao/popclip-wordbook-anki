import Foundation
import CoreServices

func trimmed(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines)
}

func collapseWhitespace(_ value: String) -> String {
    value.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
}

func firstChinesePhrase(in value: String) -> String? {
    let pattern = #"[一-龥][一-龥，、；：（）《》“”‘’·\s]*"#
    guard let regex = try? NSRegularExpression(pattern: pattern) else {
        return nil
    }
    let nsValue = value as NSString
    let range = NSRange(location: 0, length: nsValue.length)
    guard let match = regex.firstMatch(in: value, options: [], range: range) else {
        return nil
    }
    return trimmed(nsValue.substring(with: match.range))
}

func firstGloss(in value: String) -> String {
    let stopTokens = ["▸", ";", "；", "①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩"]
    var result = value
    for token in stopTokens {
        if let range = result.range(of: token) {
            result = String(result[..<range.lowerBound])
            break
        }
    }
    return trimmed(result)
}

func mappedPartOfSpeech(_ value: String) -> String {
    switch value.lowercased() {
    case "noun": return "n."
    case "verb", "phrasal verb", "auxiliary verb", "modal verb": return "v."
    case "adjective": return "adj."
    case "adverb": return "adv."
    case "pronoun": return "pron."
    case "preposition": return "prep."
    case "conjunction": return "conj."
    case "interjection": return "interj."
    case "article": return "art."
    case "determiner": return "det."
    default: return value
    }
}

guard CommandLine.arguments.count > 1 else {
    fputs("\t\n", stderr)
    exit(1)
}

let word = CommandLine.arguments[1]
let nsWord = word as NSString
let range = CFRange(location: 0, length: nsWord.length)

guard let definitionRef = DCSCopyTextDefinition(nil, word as CFString, range) else {
    print("\t")
    exit(0)
}

let raw = collapseWhitespace(trimmed(definitionRef.takeRetainedValue() as String))
let pieces = raw.split(separator: "|", maxSplits: 2, omittingEmptySubsequences: false)
let meaningPart = pieces.count >= 3 ? trimmed(String(pieces[2])) : raw

let posMatch = meaningPart.range(
    of: #"^(noun|verb|adjective|adverb|pronoun|preposition|conjunction|interjection|article|determiner|auxiliary verb|modal verb|phrasal verb)\b"#,
    options: [.regularExpression, .caseInsensitive]
)

let partOfSpeech: String
let explanation: String

if let posMatch {
    partOfSpeech = mappedPartOfSpeech(trimmed(String(meaningPart[posMatch])))
    let remainder = trimmed(String(meaningPart[posMatch.upperBound...]))
    let cleaned = remainder.replacingOccurrences(
        of: #"^[①②③④⑤⑥⑦⑧⑨⑩0-9\.\)\( ]+"#,
        with: "",
        options: .regularExpression
    )
    explanation = collapseWhitespace(trimmed(cleaned))
} else {
    partOfSpeech = ""
    explanation = meaningPart
}

let chineseExplanation = firstChinesePhrase(in: explanation) ?? firstChinesePhrase(in: raw) ?? firstGloss(in: explanation)
print("\(partOfSpeech)\t\(collapseWhitespace(chineseExplanation))")
