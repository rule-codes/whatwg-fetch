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

    @inlinable
    public static func determineNosniff(values: some Swift.Sequence<some StringProtocol>) -> Bool {
        var lines = values.makeIterator()
        guard let line = lines.next(), let first = WHATWG.Fetch.firstValue(of: line.utf8) else { return false }
        return WHATWG.Fetch.isASCIICaseInsensitiveMatch(first, Self.nosniff.value.utf8)
    }

    @inlinable
    public static func determineNosniff(
        headers: some Swift.Sequence<(name: String, value: String)>
    ) -> Bool {
        determineNosniff(
            values: headers.lazy
                .filter { WHATWG.Fetch.isASCIICaseInsensitiveMatch($0.name.utf8, Self.name.utf8) }
                .map { $0.value }
        )
    }
}

extension WHATWG.Fetch.XContentTypeOptions: CustomStringConvertible {
    public var description: String { value }
}
