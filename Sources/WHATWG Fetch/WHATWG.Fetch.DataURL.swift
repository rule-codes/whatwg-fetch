import ASCII
public import Byte
import IETF_RFC_3986
import IETF_RFC_4648
public import IETF_RFC_6838
import WHATWG_Infra
public import WHATWG_URL

extension WHATWG.Fetch {
    // SOURCE: Fetch Standard, "data: URLs" (the data: URL struct)
    public struct DataURL: Hashable, Sendable {
        public var mimeType: IETF.RFC.`6838`.MediaType

        public var body: [Byte]

        public init(mimeType: IETF.RFC.`6838`.MediaType, body: [Byte]) {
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
        let type = (["\(mimeType.type)/\(mimeType.subtype)"] + mimeType.parameters.map(\.description))
            .joined(separator: ";")
        let writable = type.utf8.allSatisfy { byte in
            (0x20...0x7E).contains(byte) && !",#?".utf8.contains(byte)
        }
        guard writable else { throw .unwritableType }
        var escaped: [UInt8] = []
        escaped.reserveCapacity(body.count)
        let digits = [UInt8]("0123456789ABCDEF".utf8)
        for byte in body.lazy.map(\.bitPattern) {
            if (0x21...0x7E).contains(byte), byte != UInt8(ascii: "%"), byte != UInt8(ascii: "#") {
                escaped.append(byte)
            } else {
                escaped.append(UInt8(ascii: "%"))
                escaped.append(digits[Int(byte >> 4)])
                escaped.append(digits[Int(byte & 0x0F)])
            }
        }
        let plain = "," + Swift.String(decoding: escaped, as: UTF8.self)
        let encoded = IETF.RFC.`4648`.Base64.encode(body).map(\.underlying)
        let base64 = ";base64," + Swift.String(decoding: encoded, as: UTF8.self)
        return "data:" + type + (base64.utf8.count < plain.utf8.count ? base64 : plain)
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

    private static func mimeType(of text: Swift.String) -> IETF.RFC.`6838`.MediaType {
        if let whole = parsed(text) { return whole }
        let parts = text.split(separator: ";", omittingEmptySubsequences: false)
        guard let essence = parts.first, var result = parsed(Swift.String(essence)) else {
            return IETF.RFC.`6838`.MediaType(
                type: .text,
                subtype: .init(__unchecked: (), rawValue: "plain"),
                parameters: [.init(name: .init(__unchecked: (), rawValue: "charset"), value: "US-ASCII")]
            )
        }
        result.parameters = parts.dropFirst().flatMap { part in
            parsed("\(essence);\(part)")?.parameters ?? []
        }
        return result
    }

    private static func parsed(_ text: Swift.String) -> IETF.RFC.`6838`.MediaType? {
        do throws(IETF.RFC.`6838`.MediaType.Error) {
            return try IETF.RFC.`6838`.MediaType(text)
        } catch {
            return nil
        }
    }
}
