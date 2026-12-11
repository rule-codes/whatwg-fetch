extension WHATWG.Fetch {
    @frozen public enum XContentTypeOptions: Sendable, Hashable, CaseIterable {
        case nosniff
    }
}

extension WHATWG.Fetch.XContentTypeOptions {
    public static var name: String { "X-Content-Type-Options" }

    public var value: String {
        switch self {
        case .nosniff: "nosniff"
        }
    }

    public static func determineNosniff(values: some Swift.Sequence<some StringProtocol>) -> Bool {
        var combined: [UInt8] = []
        var isPresent = false
        for value in values {
            if isPresent { combined += [0x2C, 0x20] }
            combined += value.utf8
            isPresent = true
        }
        guard isPresent, let first = WHATWG.Fetch.split(combined).first else { return false }
        return WHATWG.Fetch.isASCIICaseInsensitiveMatch(first, Self.nosniff.value.utf8)
    }

    public static func determineNosniff(
        headers: some Swift.Sequence<(name: String, value: String)>
    ) -> Bool {
        determineNosniff(
            values: headers.lazy
                .filter { WHATWG.Fetch.isASCIICaseInsensitiveMatch($0.name.utf8, Self.name.utf8) }
                .map(\.value)
        )
    }
}

extension WHATWG.Fetch.XContentTypeOptions: CustomStringConvertible {
    public var description: String { value }
}
