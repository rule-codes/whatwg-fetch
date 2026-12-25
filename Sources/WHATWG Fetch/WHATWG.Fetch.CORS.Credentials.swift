extension WHATWG.Fetch.CORS {
    @frozen public enum Credentials: Hashable, Sendable {
        case omit
        case include
    }
}
