import Foundation

public enum AttrVal: Sendable, Equatable, ExpressibleByStringLiteral, ExpressibleByBooleanLiteral,
    ExpressibleByIntegerLiteral, ExpressibleByFloatLiteral, ExpressibleByNilLiteral,
    ExpressibleByArrayLiteral, ExpressibleByDictionaryLiteral {
    case str(String), bool(Bool), none

    public init(_ s: String?) { self = s.map(Self.str) ?? .none }
    public init(_ b: Bool) { self = .bool(b) }
    public init(_ n: Int?) { self = n.map { .str("\($0)") } ?? .none }
    public init(_ d: Double?) { self = d.map { .str("\($0)") } ?? .none }
    public init(stringLiteral value: String) { self = .str(value) }
    public init(booleanLiteral value: Bool) { self = .bool(value) }
    public init(integerLiteral value: Int) { self = .str("\(value)") }
    public init(floatLiteral value: Double) { self = .str("\(value)") }
    public init(nilLiteral: ()) { self = .none }
    public init(arrayLiteral elements: String...) {
        let joined = elements.filter { !$0.isEmpty }.joined(separator: " ")
        self = joined.isEmpty ? .none : .str(joined)
    }
    public init(dictionaryLiteral elements: (String, String)...) {
        let joined = elements.compactMap { $1.isEmpty ? nil : "\($0): \($1)" }.joined(separator: "; ")
        self = joined.isEmpty ? .none : .str(joined)
    }

    public var stringValue: String? {
        switch self {
        case .str(let s): s
        case .bool(true): ""
        case .bool(false), .none: nil
        }
    }
    public var isPresent: Bool {
        switch self {
        case .str, .bool(true): true
        case .bool(false), .none: false
        }
    }
}

private let attrSpecials = Set("@.-!~:[](){}$%^&*+=|/?<>,`")
private let attrAliases: [String: String] = [
    "cls": "class", "klass": "class", "_class": "class", "htmlClass": "class",
    "fr": "for", "_for": "for", "htmlFor": "for",
]

public func normalizeAttrKey(_ raw: String) -> String {
    if raw == "_" || raw.contains(where: attrSpecials.contains) { return raw }
    if let mapped = attrAliases[raw] { return mapped }
    return String(raw.drop(while: { $0 == "_" })).replacingOccurrences(of: "_", with: "-")
}

public struct Attrs: Sendable, Equatable, ExpressibleByDictionaryLiteral, Sequence {
    public var items: [(String, AttrVal)] = []

    public init(_ items: [(String, AttrVal)] = []) { for (k, v) in items { self[k] = v } }
    public init(dictionaryLiteral elements: (String, AttrVal)...) { for (k, v) in elements { self[k] = v } }

    public static func == (lhs: Attrs, rhs: Attrs) -> Bool {
        lhs.items.count == rhs.items.count && zip(lhs.items, rhs.items).allSatisfy { $0.0 == $1.0 && $0.1 == $1.1 }
    }
    public func makeIterator() -> IndexingIterator<[(String, AttrVal)]> { items.makeIterator() }
    public var isEmpty: Bool { items.isEmpty }

    public subscript(_ rawKey: String) -> AttrVal? {
        get {
            let k = normalizeAttrKey(rawKey)
            return items.first { $0.0 == k }?.1
        }
        set {
            let k = normalizeAttrKey(rawKey)
            let idx = items.firstIndex { $0.0 == k }
            guard let v = newValue, v != .none else {
                if let idx { items.remove(at: idx) }
                return
            }
            if let idx { items[idx] = (k, v) } else { items.append((k, v)) }
        }
    }

    public func string(_ key: String) -> String? { self[key]?.stringValue }

    public mutating func addClass(_ names: String?...) { addClasses(names) }
    public mutating func addClasses(_ names: [String?]) {
        let add = names.compactMap { $0?.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !add.isEmpty else { return }
        let cur = string("class") ?? ""
        self["class"] = .str(cur.isEmpty ? add.joined(separator: " ") : "\(cur) \(add.joined(separator: " "))")
    }

    public mutating func addStyle(_ decl: String?, prepend: Bool = false) {
        guard let d = decl?.trimmingCharacters(in: .whitespacesAndNewlines), !d.isEmpty else { return }
        let cur = (string("style") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if cur.isEmpty { self["style"] = .str(d); return }
        let (first, second) = prepend ? (d, cur) : (cur, d)
        self["style"] = .str(first.hasSuffix(";") ? "\(first) \(second)" : "\(first); \(second)")
    }

    public mutating func setVar(_ name: String, _ value: String?) {
        guard let value, !value.isEmpty else { return }
        addStyle("\(name.hasPrefix("--") ? name : "--\(name)"): \(value);", prepend: true)
    }

    public mutating func apply(id: String? = nil, cls: String? = nil, style: String? = nil, title: String? = nil) {
        if let id { self["id"] = .str(id) }
        if let cls { addClass(cls) }
        if let style { addStyle(style) }
        if let title { self["title"] = .str(title) }
    }

    public mutating func merge(_ other: Attrs) {
        for (k, v) in other.items {
            if k == "class", let s = v.stringValue { addClass(s) }
            else if k == "style", let s = v.stringValue { addStyle(s) }
            else { self[k] = v }
        }
    }
}

public struct RawHTML: Sendable, Equatable, ExpressibleByStringLiteral, HTMLConvertible {
    public let raw: String
    public init(_ raw: String) { self.raw = raw }
    public init(stringLiteral value: String) { self.raw = value }
    public func toNodes() -> [HTMLNode] { raw.isEmpty ? [] : [.raw(raw)] }
}

public protocol HTMLConvertible: Sendable {
    func toNodes() -> [HTMLNode]
}

public enum HTMLNode: Sendable, Equatable, HTMLConvertible {
    case element(FT), text(String), raw(String)
    public func toNodes() -> [HTMLNode] { [self] }
}

extension String: HTMLConvertible { public func toNodes() -> [HTMLNode] { isEmpty ? [] : [.text(self)] } }
extension Substring: HTMLConvertible { public func toNodes() -> [HTMLNode] { isEmpty ? [] : [.text(String(self))] } }
extension Int: HTMLConvertible { public func toNodes() -> [HTMLNode] { [.text("\(self)")] } }
extension Double: HTMLConvertible { public func toNodes() -> [HTMLNode] { [.text("\(self)")] } }
extension Array: HTMLConvertible where Element: HTMLConvertible { public func toNodes() -> [HTMLNode] { flatMap { $0.toNodes() } } }
extension Optional: HTMLConvertible where Wrapped: HTMLConvertible { public func toNodes() -> [HTMLNode] { self?.toNodes() ?? [] } }

@resultBuilder public enum HTMLBuilder {
    public static func buildBlock(_ parts: [HTMLNode]...) -> [HTMLNode] { parts.flatMap { $0 } }
    public static func buildExpression<T: HTMLConvertible>(_ expr: T) -> [HTMLNode] { expr.toNodes() }
    public static func buildOptional(_ part: [HTMLNode]?) -> [HTMLNode] { part ?? [] }
    public static func buildEither(first: [HTMLNode]) -> [HTMLNode] { first }
    public static func buildEither(second: [HTMLNode]) -> [HTMLNode] { second }
    public static func buildArray(_ parts: [[HTMLNode]]) -> [HTMLNode] { parts.flatMap { $0 } }
    public static func buildLimitedAvailability(_ part: [HTMLNode]) -> [HTMLNode] { part }
}

public struct FT: Sendable, Equatable, CustomStringConvertible, HTMLConvertible {
    public var tag: String
    public var attrs: Attrs
    public var children: [HTMLNode]
    public var isVoid: Bool

    public init(_ tag: String, _ attrs: Attrs = [:], _ children: [HTMLNode] = [], void: Bool? = nil) {
        let lower = tag.lowercased()
        self.tag = lower
        self.attrs = attrs
        self.children = children
        self.isVoid = void ?? Tag.voidTags.contains(lower)
    }

    public var id: String? {
        get { attrs.string("id") }
        set { attrs["id"] = AttrVal(newValue) }
    }

    public func toNodes() -> [HTMLNode] { [.element(self)] }
    public var description: String { render() }

    private func mutating(_ body: (inout FT) -> Void) -> FT { var c = self; body(&c); return c }

    public func callAsFunction(_ extra: Attrs = [:], @HTMLBuilder _ more: () -> [HTMLNode] = { [] }) -> FT {
        mutating { $0.attrs.merge(extra); $0.children.append(contentsOf: more()) }
    }
    public func callAsFunction(_ text: String, _ extra: Attrs = [:]) -> FT {
        mutating { $0.attrs.merge(extra); if !text.isEmpty { $0.children.append(.text(text)) } }
    }

    public func id(_ value: String?) -> FT { mutating { $0.id = value } }
    public func cls(_ names: String?...) -> FT { mutating { $0.attrs.addClasses(names) } }
    public func style(_ decl: String?) -> FT { mutating { $0.attrs.addStyle(decl) } }
    public func cssVar(_ name: String, _ value: String?) -> FT { mutating { $0.attrs.setVar(name, value) } }
    public func vars(_ pairs: (String, String?)...) -> FT { mutating { for (k, v) in pairs.reversed() { $0.attrs.setVar(k, v) } } }
    public func attr(_ key: String, _ value: AttrVal) -> FT { mutating { $0.attrs[key] = value } }
    public func attr(_ key: String, _ value: String?) -> FT { mutating { if let value { $0.attrs[key] = .str(value) } } }
    public func flag(_ key: String, _ on: Bool = true) -> FT { mutating { $0.attrs[key] = on ? .bool(true) : AttrVal.none } }
    public func data(_ key: String, _ value: String?) -> FT { attr("data-\(key)", value) }
    public func aria(_ key: String, _ value: String?) -> FT { attr("aria-\(key)", value) }
    public func hidden(_ on: Bool = true) -> FT { flag("hidden", on) }

    public func find(where pred: (FT) -> Bool) -> [FT] {
        var out = pred(self) ? [self] : []
        for child in children { if case .element(let el) = child { out.append(contentsOf: el.find(where: pred)) } }
        return out
    }
    public func find(tags: Set<String>) -> [FT] { find { tags.contains($0.tag) } }

    public func transform(_ fn: (FT) -> FT) -> FT {
        fn(mutating { $0.children = children.map { if case .element(let el) = $0 { .element(el.transform(fn)) } else { $0 } } })
    }
}

public func escapeHTML(_ s: String, attr: Bool = false) -> String {
    guard s.contains(where: { $0 == "&" || $0 == "<" || $0 == ">" || (attr && $0 == "\"") }) else { return s }
    var out = ""; out.reserveCapacity(s.count + 8)
    for ch in s {
        switch ch {
        case "&": out += "&amp;"
        case "<": out += "&lt;"
        case ">": out += "&gt;"
        case "\"" where attr: out += "&quot;"
        default: out.append(ch)
        }
    }
    return out
}

private let blockTags: Set<String> = [
    "div", "p", "ul", "ol", "li", "dl", "dt", "dd", "table", "thead", "tbody", "tfoot", "tr", "th", "td",
    "html", "head", "body", "meta", "title", "script", "link", "style", "section", "article", "nav", "aside",
    "header", "footer", "main", "form", "fieldset", "details", "summary", "dialog", "h1", "h2", "h3", "h4", "h5", "h6", "blockquote",
]
private let wsSignificant: Set<String> = ["pre", "code", "textarea", "script", "style"]

private func renderNode(_ node: HTMLNode, lvl: Int, indent: Bool, out: inout String) {
    switch node {
    case .text(let s): out += escapeHTML(s)
    case .raw(let s): out += s
    case .element(let el):
        let useIndent = indent && !wsSignificant.contains(el.tag) && el.attrs.string("contenteditable") != "true"
        let isBlock = blockTags.contains(el.tag)
        let sp = useIndent && isBlock ? String(repeating: " ", count: lvl) : ""
        let nl = useIndent && isBlock ? "\n" : ""
        out += "\(sp)<\(el.tag)"
        for (k, v) in el.attrs.items {
            switch v {
            case .bool(true): out += " \(k)"
            case .str(let s): out += " \(k)=\"\(escapeHTML(s, attr: true))\""
            case .bool(false), .none: break
            }
        }
        out += ">"
        if el.isVoid { out += nl; return }
        if el.children.isEmpty { out += "</\(el.tag)>\(nl)"; return }
        if el.children.count == 1, case .text(let t) = el.children[0] { out += "\(escapeHTML(t))</\(el.tag)>\(nl)"; return }
        if el.children.count == 1, case .raw(let r) = el.children[0] { out += "\(r)</\(el.tag)>\(nl)"; return }
        out += nl
        let nextLvl = useIndent ? lvl + 2 : 0
        for c in el.children { renderNode(c, lvl: nextLvl, indent: useIndent, out: &out) }
        out += "\(sp)</\(el.tag)>\(nl)"
    }
}

public extension HTMLConvertible {
    func render(indent: Bool = false) -> String {
        var out = ""
        for n in toNodes() { renderNode(n, lvl: 0, indent: indent, out: &out) }
        return out
    }
}

public struct Tag: Sendable, Equatable {
    public static let voidTags: Set<String> = [
        "area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr", "!doctype",
    ]

    public let name: String
    public let isVoid: Bool
    public init(_ name: String, void: Bool? = nil) {
        let lower = name.lowercased()
        self.name = lower
        self.isVoid = void ?? Self.voidTags.contains(lower)
    }

    public func callAsFunction(
        id: String? = nil, cls: String? = nil, style: String? = nil, title: String? = nil,
        _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode] = { [] }
    ) -> FT {
        var a = Attrs(); a.apply(id: id, cls: cls, style: style, title: title); a.merge(attrs)
        return FT(name, a, isVoid ? [] : children(), void: isVoid)
    }

    public func callAsFunction(
        _ text: String, id: String? = nil, cls: String? = nil, style: String? = nil, title: String? = nil,
        _ attrs: Attrs = [:]
    ) -> FT {
        var a = Attrs(); a.apply(id: id, cls: cls, style: style, title: title); a.merge(attrs)
        return FT(name, a, isVoid || text.isEmpty ? [] : [.text(text)], void: isVoid)
    }

    public static let div = Tag("div"), span = Tag("span"), section = Tag("section"), article = Tag("article")
    public static let header = Tag("header"), footer = Tag("footer"), main = Tag("main"), nav = Tag("nav"), aside = Tag("aside")
    public static let form = Tag("form"), ul = Tag("ul"), ol = Tag("ol"), li = Tag("li"), dl = Tag("dl")
    public static let a = Tag("a"), button = Tag("button"), input = Tag("input"), textarea = Tag("textarea")
    public static let select = Tag("select"), fieldset = Tag("fieldset"), progress = Tag("progress"), dialog = Tag("dialog")
}

public let Head = Tag("head"), Title = Tag("title"), Meta = Tag("meta"), Link = Tag("link"), Body = Tag("body")
public let Div = Tag.div, Span = Tag.span, P = Tag("p"), Pre = Tag("pre"), Code = Tag("code")
public let H1 = Tag("h1"), H2 = Tag("h2"), H3 = Tag("h3"), H4 = Tag("h4"), H5 = Tag("h5"), H6 = Tag("h6")
public let Strong = Tag("strong"), Em = Tag("em"), Small = Tag("small"), Mark = Tag("mark"), Kbd = Tag("kbd")
public let Hr = Tag("hr"), Br = Tag("br"), Img = Tag("img"), Nav = Tag.nav, Header = Tag.header, Footer = Tag.footer
public let Main = Tag.main, Section = Tag.section, Article = Tag.article, Aside = Tag.aside
public let Ul = Tag.ul, Ol = Tag.ol, Li = Tag.li, Dl = Tag.dl, Dt = Tag("dt"), Dd = Tag("dd")
public let Table = Tag("table"), Thead = Tag("thead"), Tbody = Tag("tbody"), Tfoot = Tag("tfoot")
public let Tr = Tag("tr"), Th = Tag("th"), Td = Tag("td"), Caption = Tag("caption")
public let Form = Tag.form, Button = Tag.button, Option = Tag("option"), Label = Tag("label"), Legend = Tag("legend")
public let Details = Tag("details"), Summary = Tag("summary"), Output = Tag("output")
public let Template = Tag("template"), Slot = Tag("slot"), Svg = Tag("svg"), Use = Tag("use"), Defs = Tag("defs"), Symbol = Tag("symbol")

public func A(href: String, id: String? = nil, cls: String? = nil, target: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    Tag.a(id: id, cls: cls, ["href": .str(href), "target": AttrVal(target)]) { children() }(attrs)
}
public func A(_ text: String, href: String, id: String? = nil, cls: String? = nil, target: String? = nil, _ attrs: Attrs = [:]) -> FT {
    A(href: href, id: id, cls: cls, target: target, attrs) { text }
}

public func Html(lang: String? = "en", doctype: Bool = true, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> [HTMLNode] {
    let root = FT("html", ["lang": AttrVal(lang)], children())(attrs)
    return doctype ? [.raw("<!doctype html>\n"), .element(root)] : [.element(root)]
}

public func Style(_ css: String, _ attrs: Attrs = [:]) -> FT {
    FT("style", attrs, css.isEmpty ? [] : [.raw(css.replacingOccurrences(of: "</style", with: "<\\/style", options: .caseInsensitive))])
}

public func Script(_ js: String, type: String? = nil, _ attrs: Attrs = [:]) -> FT {
    FT("script", ["type": AttrVal(type)], js.isEmpty ? [] : [.raw(js.replacingOccurrences(of: "</script", with: "<\\/script", options: .caseInsensitive))])(attrs)
}

public func Script(src: String, type: String? = nil, defer isDefer: Bool = false, _ attrs: Attrs = [:]) -> FT {
    FT("script", ["src": .str(src), "type": AttrVal(type), "defer": isDefer ? true : nil])(attrs)
}

public func Stylesheet(_ href: String, _ attrs: Attrs = [:]) -> FT {
    FT("link", ["rel": "stylesheet", "href": .str(href)], void: true)(attrs)
}
