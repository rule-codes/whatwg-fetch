import Byte
import Testing
import WHATWG_Fetch
import WHATWG_Mimesniff
import WHATWG_URL

@Suite
struct `WHATWG.Fetch.DataURL Tests` {
    private static func read(_ text: String) throws -> WHATWG.Fetch.DataURL {
        try WHATWG.Fetch.DataURL(try WHATWG.URL(ascii: [Byte](utf8: text), in: .init()))
    }

    private static func body(_ text: String) -> [Byte] { [Byte](utf8: text) }

    @Test(arguments: [
        ("data:,A%20brief%20note", "text/plain;charset=US-ASCII", "A brief note"),
        ("data:,", "text/plain;charset=US-ASCII", ""),
        ("data:;charset=UTF-8,é", "text/plain;charset=UTF-8", "é"),
        ("data:text/html,%3Cp%3E#fragment", "text/html", "<p>"),
        ("data:,a?b#c", "text/plain;charset=US-ASCII", "a?b"),
        ("data:,100%,%zz%2", "text/plain;charset=US-ASCII", "100%,%zz%2"),
        ("data: text/css ,x", "text/css", "x"),
        ("data:nonsense,x", "text/plain;charset=US-ASCII", "x"),
        ("data:text/plain;flag;charset=utf-8,x", "text/plain;charset=utf-8", "x"),
        ("data:;base64,WA==", "text/plain;charset=US-ASCII", "X"),
        ("data:;base64,WA", "text/plain;charset=US-ASCII", "X"),
        ("data:text/plain; BASE64 ,W\nG E%20", "text/plain", "Xa"),
        ("data:;base64,W%47%45", "text/plain;charset=US-ASCII", "Xa"),
        ("data:;base64x,WA", "text/plain", "WA"),
    ])
    func `reads by the standard's steps`(url: String, type: String, body: String) throws {
        let value = try Self.read(url)
        #expect(value.mimeType.description == type)
        #expect(value.body == Self.body(body))
    }

    @Test(arguments: [
        ("https://example.com/,x", WHATWG.Fetch.DataURL.Error.notData),
        ("data:text/plain", .missingComma),
        ("data:;base64,W", .invalidBase64),
        ("data:;base64,WA=", .invalidBase64),
        ("data:;base64,W===", .invalidBase64),
        ("data:;base64,W!Fh", .invalidBase64),
        ("data:;base64,W%0BGF", .invalidBase64),
    ])
    func `names what the standard calls failure`(url: String, error: WHATWG.Fetch.DataURL.Error) {
        #expect(throws: error) { try Self.read(url) }
    }

    @Test
    func `writes the shorter form and reads it back`() throws {
        let type = try WHATWG.MIMESniff.MIMEType("text/plain;charset=utf-8")
        let text = WHATWG.Fetch.DataURL(mimeType: type, body: Self.body("a b#c%"))
        let bytes = WHATWG.Fetch.DataURL(mimeType: type, body: (0...255).map { Byte(bitPattern: $0) })
        #expect(try text.serialized() == "data:text/plain;charset=utf-8,a%20b%23c%25")
        #expect(try bytes.serialized().hasPrefix("data:text/plain;charset=utf-8;base64,AAEC"))
        #expect(try Self.read(text.serialized()) == text)
        #expect(try Self.read(bytes.serialized()) == bytes)
    }

    @Test
    func `refuses to write a type a URL cannot hold`() throws {
        let type = try WHATWG.MIMESniff.MIMEType("text/plain;title=\"a,b\"")
        let value = WHATWG.Fetch.DataURL(mimeType: type, body: [])
        #expect(throws: WHATWG.Fetch.DataURL.Error.unwritableType) { try value.serialized() }
    }

    @Test(
        arguments: [
            ([0x0A, 0xBC, 0xDE, 0xF1, 0x7F], "data:text/plain,%0A%BC%DE%F1%7F"),
            ([0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF], "data:text/plain;base64,////////"),
            ([0x20, 0x21, 0x7E, 0x7F], "data:text/plain,%20!~%7F"),
            ([], "data:text/plain,"),
        ] as [([UInt8], String)]
    )
    func `escapes with two capital digits until base64 is shorter`(bytes: [UInt8], text: String) throws {
        let type = try WHATWG.MIMESniff.MIMEType("text/plain")
        let value = WHATWG.Fetch.DataURL(mimeType: type, body: bytes.map { Byte(bitPattern: $0) })
        #expect(try value.serialized() == text)
        #expect(try Self.read(text) == value)
    }
}
