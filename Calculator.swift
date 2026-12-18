import SwiftUI

enum CalcError: Error { case invalid, divideByZero }

/// Recursive-descent parser: + − × ÷ % ( ) and unary minus.
struct Parser {
    private let chars: [Character]
    private var i = 0

    init(_ s: String) { chars = Array(s) }

    mutating func parse() throws -> Double {
        let v = try expr()
        guard i == chars.count else { throw CalcError.invalid }
        return v
    }

    private func peek() -> Character? { i < chars.count ? chars[i] : nil }

    private mutating func expr() throws -> Double {
        var v = try term()
        while let c = peek(), c == "+" || c == "−" {
            i += 1
            let r = try term()
            v = (c == "+") ? v + r : v - r
        }
        return v
    }

    private mutating func term() throws -> Double {
        var v = try unary()
        while let c = peek(), c == "×" || c == "÷" {
            i += 1
            let r = try unary()
            if c == "÷" {
                if r == 0 { throw CalcError.divideByZero }
                v /= r
            } else {
                v *= r
            }
        }
        return v
    }

    private mutating func unary() throws -> Double {
        if peek() == "−" { i += 1; return -(try unary()) }
        if peek() == "+" { i += 1; return try unary() }
        return try postfix()
    }

    private mutating func postfix() throws -> Double {
        var v = try primary()
        while peek() == "%" { i += 1; v /= 100 }
        return v
    }

    private mutating func primary() throws -> Double {
        if peek() == "(" {
            i += 1
            let v = try expr()
            guard peek() == ")" else { throw CalcError.invalid }
            i += 1
            return v
        }
        var s = ""
        while let c = peek(), c.isNumber || c == "." { s.append(c); i += 1 }
        if !s.isEmpty, peek() == "e" {
            s.append("e"); i += 1
            if let c = peek(), c == "+" || c == "−" {
                s.append(c == "−" ? "-" : "+"); i += 1
            }
            while let c = peek(), c.isNumber { s.append(c); i += 1 }
        }
        guard let v = Double(s) else { throw CalcError.invalid }
        return v
    }
}

struct HistoryItem: Identifiable {
    let id = UUID()
    let expression: String
    let result: String
}

@MainActor
final class CalculatorViewModel: ObservableObject {
    @Published private(set) var expression = ""
    @Published private(set) var result = ""
    @Published private(set) var evaluated = false
    @Published private(set) var errorText: String?
    @Published private(set) var history: [HistoryItem] = []
    private var lastValue: Double = 0

    private static let operators: Set<Character> = ["+", "−", "×", "÷"]

    // MARK: Display

    var primaryText: String {
        evaluated ? result : (expression.isEmpty ? "0" : expression)
    }

    var secondaryText: String {
        if let e = errorText { return e }
        if evaluated { return expression + " =" }
        return preview
    }

    private var preview: String {
        let n = Self.normalized(expression)
        guard n.contains(where: { "+−×÷%()".contains($0) }) else { return "" }
        var p = Parser(n)
        guard let v = try? p.parse(), v.isFinite else { return "" }
        let s = Self.format(v)
        return s == expression ? "" : s
    }

    // MARK: Helpers

    private var lastChar: Character? { expression.last }

    private var currentNumber: String {
        String(expression.reversed().prefix(while: { $0.isNumber || $0 == "." }).reversed())
    }

    private func endsWithValue() -> Bool {
        guard let l = lastChar else { return false }
        return l.isNumber || l == ")" || l == "%"
    }

    private func startFresh() {
        if evaluated { expression = ""; result = ""; evaluated = false }
        errorText = nil
    }

    private func continueFromResult() {
        if evaluated {
            expression = Self.format(lastValue)
            result = ""
            evaluated = false
        }
        errorText = nil
    }

    static func normalized(_ s: String) -> String {
        var t = s
        while let l = t.last, operators.contains(l) || l == "(" || l == "." { t.removeLast() }
        let open = t.filter { $0 == "(" }.count
        let close = t.filter { $0 == ")" }.count
        if open > close { t += String(repeating: ")", count: open - close) }
        return t
    }

    static func format(_ v: Double) -> String {
        if v == 0 { return "0" }
        if v == v.rounded(), abs(v) < 1e15 { return String(Int64(v)).replacingOccurrences(of: "-", with: "−") }
        return String(format: "%.10g", v).replacingOccurrences(of: "-", with: "−")
    }

    // MARK: Actions

    func digit(_ d: String) {
        startFresh()
        if let l = lastChar, l == ")" || l == "%" { expression += "×" }
        if currentNumber == "0" { expression.removeLast() }
        expression += d
    }

    func dot() {
        startFresh()
        if currentNumber.contains(".") { return }
        if currentNumber.isEmpty {
            if endsWithValue() { expression += "×" }
            expression += "0"
        }
        expression += "."
    }

    func op(_ o: Character) {
        continueFromResult()
        if lastChar == "." { expression.removeLast() }
        guard let l = lastChar else {
            if o == "−" { expression = "−" }
            return
        }
        if l == "(" {
            if o == "−" { expression += "−" }
            return
        }
        if Self.operators.contains(l) {
            if o == "−", l == "×" || l == "÷" { expression += "−"; return }
            while let t = lastChar, Self.operators.contains(t) { expression.removeLast() }
            if expression.isEmpty && o != "−" { return }
            if lastChar == "(" && o != "−" { return }
        }
        expression.append(o)
    }

    func percent() {
        continueFromResult()
        guard endsWithValue() else { return }
        expression += "%"
    }

    func parenthesis() {
        startFresh()
        let open = expression.filter { $0 == "(" }.count
        let close = expression.filter { $0 == ")" }.count
        if open > close, endsWithValue() {
            expression += ")"
        } else {
            if endsWithValue() || lastChar == "." { expression += "×" }
            expression += "("
        }
    }

    func backspace() {
        errorText = nil
        if evaluated { clear(); return }
        if !expression.isEmpty { expression.removeLast() }
    }

    func clear() {
        expression = ""
        result = ""
        evaluated = false
        errorText = nil
    }

    func equals() {
        guard !evaluated, !expression.isEmpty else { return }
        let n = Self.normalized(expression)
        do {
            var p = Parser(n)
            let v = try p.parse()
            guard v.isFinite else { throw CalcError.invalid }
            lastValue = v
            let r = Self.format(v)
            if n != r { history.insert(HistoryItem(expression: n, result: r), at: 0) }
            expression = n
            result = r
            evaluated = true
        } catch CalcError.divideByZero {
            errorText = "Нельзя делить на ноль"
        } catch {
            errorText = "Некорректное выражение"
        }
    }

    func use(_ item: HistoryItem) {
        expression = item.result
        result = ""
        evaluated = false
        errorText = nil
    }

    func clearHistory() { history.removeAll() }
}
