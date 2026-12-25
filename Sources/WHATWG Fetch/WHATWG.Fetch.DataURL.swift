import ASCII
public import Byte
import IETF_RFC_3986
import IETF_RFC_4648
import IETF_RFC_9110
import WHATWG_Infra
public import WHATWG_MIMESniff
public import WHATWG_URL

extension WHATWG.Fetch {
    // SOURCE: Fetch Standard, "data: URLs" (the data: URL struct)
    public struct DataURL: Hashable, Sendable {
        public var mimeType: WHATWG.MIMESniff.MIMEType

        public var body: [Byte]

        public init(mimeType: WHATWG.MIMESniff.MIMEType, body: [Byte]) {
            self.mimeType = mimeType
            self.body = body
        }
    }
}

extension WHATWG.Fetch.DataURL {

    public init(_ url: WHATWG.URL) throws(Error) {
        guard url.scheme.value == "data" else { throw .notData }
        var url = url
        url.fragment = nil
        let input = url.description.utf8.dropFirst("data:".utf8.count)
        guard let comma = input.firstIndex(of: UInt8(ascii: ",")) else { throw .missingComma }
        var type = WHATWG.Infra.Whitespace.stripped(input[..<comma])
        var body = IETF.RFC.`3986`.percentDecode(input[input.index(after: comma)...])
        if let shortened = Self.withoutBase64(type) {
            guard let decoded = WHATWG.Infra.ForgivingBase64.decode(body) else { throw .invalidBase64 }
            body = decoded.map(\.bitPattern)
            type = shortened
        }
        var text = Swift.String(decoding: type, as: UTF8.self)
        if text.utf8.first == UInt8(ascii: ";") { text = "text/plain" + text }
        self.init(mimeType: Self.mimeType(of: text), body: body.map { Byte(bitPattern: $0) })
    }

    public func serialized() throws(Error) -> Swift.String {
        let type = mimeType.description
        let writable = type.utf8.allSatisfy { byte in
            (0x20...0x7E).contains(byte) && !",#?".utf8.contains(byte)
        }
        guard writable else { throw .unwritableType }
        let escapedLength = body.reduce(into: 0) { $0 += Self.isWrittenAsIs($1.bitPattern) ? 1 : 3 }
        let plainLength = ",".utf8.count + escapedLength
        let base64Length = ";base64,".utf8.count + (body.count + 2) / 3 * 4
        var url = "data:"
        url.reserveCapacity(url.utf8.count + type.utf8.count + Swift.min(plainLength, base64Length))
        url += type
        if base64Length < plainLength {
            url += ";base64,"
            IETF.RFC.`4648`.Base64.encode(body, into: &url)
        } else {
            url += ","
            let digits = "0123456789ABCDEF".utf8
            for byte in body.lazy.map(\.bitPattern) {
                if Self.isWrittenAsIs(byte) {
                    url.unicodeScalars.append(Unicode.Scalar(byte))
                } else {
                    url += "%"
                    url.unicodeScalars.append(Unicode.Scalar(digits[digits.index(digits.startIndex, offsetBy: Int(byte >> 4))]))
                    url.unicodeScalars.append(Unicode.Scalar(digits[digits.index(digits.startIndex, offsetBy: Int(byte & 0x0F))]))
                }
            }
        }
        return url
    }

    private static func isWrittenAsIs(_ byte: UInt8) -> Bool {
        (0x21...0x7E).contains(byte) && byte != UInt8(ascii: "%") && byte != UInt8(ascii: "#")
    }

    private static func withoutBase64(_ type: Swift.Substring.UTF8View) -> Swift.Substring.UTF8View? {
        let marker = "base64".utf8
        guard type.count >= marker.count,
            WHATWG.Fetch.isASCIICaseInsensitiveMatch(type.suffix(marker.count), marker)
        else { return nil }
        var rest = type.dropLast(marker.count)
        while rest.last == UInt8(ascii: " ") { rest = rest.dropLast() }
        guard rest.last == UInt8(ascii: ";") else { return nil }
        return rest.dropLast()
    }

    private static func mimeType(of text: Swift.String) -> WHATWG.MIMESniff.MIMEType {
        do throws(WHATWG.MIMESniff.MIMEType.Error) {
            return try WHATWG.MIMESniff.MIMEType(text)
        } catch {
            return usASCIIText
        }
    }

    private static var usASCIIText: WHATWG.MIMESniff.MIMEType {
        let plain = WHATWG.MIMESniff.MIMEType(
            type: .init(unchecked: "text"),
            subtype: .init(unchecked: "plain")
        )
        do throws(WHATWG.MIMESniff.MIMEType.Parameter.Error) {
            let charset = try WHATWG.MIMESniff.MIMEType.Parameter(
                name: .init(unchecked: "charset"),
                value: "US-ASCII"
            )
            return .init(type: plain.type, subtype: plain.subtype, parameters: [charset])
        } catch {
            return plain
        }
    }
}
