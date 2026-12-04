extension WHATWG.Fetch {
    /// The splitting half of Fetch's "get, decode, and split", over the bytes
    /// of a combined field value.
    ///
    /// Commas inside a quoted string do not split. Each value keeps its
    /// quotes and backslashes and loses leading and trailing spaces and tabs.
    /// Working on bytes gives the same values as isomorphic decoding, because
    /// the algorithm only looks at ASCII code points.
    static func split(_ input: [UInt8]) -> [ArraySlice<UInt8>] {
        var values: [ArraySlice<UInt8>] = []
        var position = input.startIndex
        var start = position
        while true {
            while position < input.endIndex, input[position] != 0x22, input[position] != 0x2C {
                position += 1
            }
            if position < input.endIndex, input[position] == 0x22 {
                skipQuotedString(input, &position)
                if position < input.endIndex { continue }
            }
            values.append(trimmed(input[start..<position]))
            if position == input.endIndex { return values }
            position += 1
            start = position
        }
    }

    /// Collect an HTTP quoted string, keeping it as written: moves past the
    /// opening quote, its content and the closing quote, if there is one.
    private static func skipQuotedString(_ input: [UInt8], _ position: inout Int) {
        position += 1
        while position < input.endIndex {
            let byte = input[position]
            position += 1
            if byte == 0x22 { return }
            if byte == 0x5C, position < input.endIndex { position += 1 }
        }
    }

    private static func trimmed(_ value: ArraySlice<UInt8>) -> ArraySlice<UInt8> {
        var value = value
        while let first = value.first, first == 0x20 || first == 0x09 { value.removeFirst() }
        while let last = value.last, last == 0x20 || last == 0x09 { value.removeLast() }
        return value
    }

    static func isASCIICaseInsensitiveMatch(_ a: some Swift.Collection<UInt8>, _ b: some Swift.Collection<UInt8>) -> Bool {
        a.count == b.count && zip(a, b).allSatisfy { lowercased($0) == lowercased($1) }
    }

    private static func lowercased(_ byte: UInt8) -> UInt8 {
        (0x41...0x5A).contains(byte) ? byte | 0x20 : byte
    }
}
