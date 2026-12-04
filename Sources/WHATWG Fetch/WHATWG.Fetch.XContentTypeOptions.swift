extension WHATWG.Fetch {
    /// The `X-Content-Type-Options` response header field.
    ///
    /// Fetch defines one value, `nosniff`. It tells the client not to guess
    /// the type of a response from its content.
    public enum XContentTypeOptions: Sendable, Hashable, CaseIterable {
        /// `nosniff`.
        case nosniff
    }
}

extension WHATWG.Fetch.XContentTypeOptions {
    /// The field name, `X-Content-Type-Options`.
    public static var name: String { "X-Content-Type-Options" }

    /// The serialized field value.
    public var value: String {
        switch self {
        case .nosniff: "nosniff"
        }
    }

    /// Fetch's "determine nosniff" over the values of this field.
    ///
    /// Pass each `X-Content-Type-Options` field line's value in header-list
    /// order. The values are combined, split on commas outside quoted
    /// strings and stripped of spaces and tabs. The result is `true` only
    /// when the first value is `nosniff`, compared ASCII case-insensitively.
    /// No values, as for a missing field, gives `false`.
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

    /// Fetch's "determine nosniff" over a header list.
    ///
    /// Field names are matched ASCII case-insensitively. Fields with
    /// other names are ignored.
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
