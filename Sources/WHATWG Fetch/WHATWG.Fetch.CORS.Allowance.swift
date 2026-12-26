extension WHATWG.Fetch.CORS {
    @frozen public enum Allowance<Element: Hashable>: Hashable {
        case any
        case listed([Element])
    }
}

extension WHATWG.Fetch.CORS.Allowance: Swift.Sendable where Element: Swift.Sendable {}
