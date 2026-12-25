extension WHATWG.Fetch.CORS {
    @frozen public enum Allowance<Element: Hashable>: Hashable {
        case any
        case listed([Element])
    }
}
