extension WHATWG.Fetch.DataURL {
    // UNFROZEN: a new way to fail joins as the package grows.
    public enum Error: Swift.Error, Equatable {
        case notData
        case missingComma
        case invalidBase64
        case unwritableType
    }
}
