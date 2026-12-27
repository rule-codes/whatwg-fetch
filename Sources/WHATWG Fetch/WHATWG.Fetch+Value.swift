extension WHATWG.Fetch {
    @inlinable
    static func isFirstValue(_ value: some Swift.Collection<UInt8>, of line: some Swift.Collection<UInt8>) -> Bool {
        var bytes = line.drop(while: isWhitespace).prefix { $0 != 0x2C }.makeIterator()
        for expected in value {
            guard let byte = bytes.next(), lowercased(byte) == lowercased(expected) else { return false }
        }
        while let byte = bytes.next() {
            guard isWhitespace(byte) else { return false }
        }
        return true
    }

    @usableFromInline
    static func isWhitespace(_ byte: UInt8) -> Bool {
        byte == 0x20 || byte == 0x09
    }

    @inlinable
    static func isASCIICaseInsensitiveMatch(_ a: some Swift.Collection<UInt8>, _ b: some Swift.Collection<UInt8>) -> Bool {
        a.count == b.count && zip(a, b).allSatisfy { lowercased($0) == lowercased($1) }
    }

    @usableFromInline
    static func lowercased(_ byte: UInt8) -> UInt8 {
        (0x41...0x5A).contains(byte) ? byte | 0x20 : byte
    }
}
