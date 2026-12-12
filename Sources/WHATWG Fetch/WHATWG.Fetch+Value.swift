extension WHATWG.Fetch {
    @inlinable
    static func firstValue<Bytes: Swift.Collection<UInt8>>(of line: Bytes) -> Bytes.SubSequence? {
        var position = line.startIndex
        while position < line.endIndex, isWhitespace(line[position]) { line.formIndex(after: &position) }
        let start = position
        var end = position
        while position < line.endIndex, line[position] != 0x2C {
            let byte = line[position]
            if byte == 0x22 { return nil }
            line.formIndex(after: &position)
            if !isWhitespace(byte) { end = position }
        }
        return line[start..<end]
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
