import ASCII
import Byte
import IETF_RFC_4648

extension WHATWG.Fetch {
    // SOURCE: Infra Standard, "forgiving-base64 decode"
    static func decode(forgivingBase64 input: [UInt8]) -> [Byte]? {
        var codes = input.filter { !isASCIIWhitespace($0) }
        if codes.count % 4 == 0 {
            for _ in 0..<2 where codes.last == UInt8(ascii: "=") { codes.removeLast() }
        }
        guard codes.count % 4 != 1, !codes.contains(UInt8(ascii: "=")) else { return nil }
        return IETF.RFC.`4648`.Base64.decode(Swift.String(decoding: codes, as: UTF8.self), padding: .omitted)
    }

    static func isASCIIWhitespace(_ byte: UInt8) -> Bool {
        byte == 0x09 || byte == 0x0A || byte == 0x0C || byte == 0x0D || byte == 0x20
    }

    static func trimmed(_ text: Swift.Substring.UTF8View) -> Swift.Substring.UTF8View {
        var text = text
        while let first = text.first, isASCIIWhitespace(first) { text = text.dropFirst() }
        while let last = text.last, isASCIIWhitespace(last) { text = text.dropLast() }
        return text
    }
}
