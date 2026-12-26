extension WHATWG.Fetch.CORS {
    @frozen public enum Credentials: Hashable {
        case omit
        case include
    }
}
