import Byte
import IETF_RFC_8259
import Testing
import WHATWG_Fetch
import WHATWG_URL

@Suite
struct `WHATWG.Fetch.DataURL.Base64 Tests` {
    private static let cases = #"""
        [
          ["", []],
          ["abcd", [105, 183, 29]],
          [" abcd", [105, 183, 29]],
          ["abcd ", [105, 183, 29]],
          [" abcd===", null],
          ["abcd=== ", null],
          ["abcd ===", null],
          ["a", null],
          ["ab", [105]],
          ["abc", [105, 183]],
          ["abcde", null],
          ["𐀀", null],
          ["=", null],
          ["==", null],
          ["===", null],
          ["====", null],
          ["=====", null],
          ["a=", null],
          ["a==", null],
          ["a===", null],
          ["a====", null],
          ["a=====", null],
          ["ab=", null],
          ["ab==", [105]],
          ["ab===", null],
          ["ab====", null],
          ["ab=====", null],
          ["abc=", [105, 183]],
          ["abc==", null],
          ["abc===", null],
          ["abc====", null],
          ["abc=====", null],
          ["abcd=", null],
          ["abcd==", null],
          ["abcd===", null],
          ["abcd====", null],
          ["abcd=====", null],
          ["abcde=", null],
          ["abcde==", null],
          ["abcde===", null],
          ["abcde====", null],
          ["abcde=====", null],
          ["=a", null],
          ["=a=", null],
          ["a=b", null],
          ["a=b=", null],
          ["ab=c", null],
          ["ab=c=", null],
          ["abc=d", null],
          ["abc=d=", null],
          ["ab\u000Bcd", null],
          ["ab\u3000cd", null],
          ["ab\u3001cd", null],
          ["ab\tcd", [105, 183, 29]],
          ["ab\ncd", [105, 183, 29]],
          ["ab\fcd", [105, 183, 29]],
          ["ab\rcd", [105, 183, 29]],
          ["ab cd", [105, 183, 29]],
          ["ab\u00a0cd", null],
          ["ab\t\n\f\r cd", [105, 183, 29]],
          [" \t\n\f\r ab\t\n\f\r cd\t\n\f\r ", [105, 183, 29]],
          ["ab\t\n\f\r =\t\n\f\r =\t\n\f\r ", [105]],
          ["A", null],
          ["/A", [252]],
          ["//A", [255, 240]],
          ["///A", [255, 255, 192]],
          ["////A", null],
          ["/", null],
          ["A/", [3]],
          ["AA/", [0, 15]],
          ["AAAA/", null],
          ["AAA/", [0, 0, 63]],
          ["\u0000nonsense", null],
          ["abcd\u0000nonsense", null],
          ["YQ", [97]],
          ["YR", [97]],
          ["~~", null],
          ["..", null],
          ["--", null],
          ["__", null]
        ]
        """#

    @Test
    func `reads every base64 case of the web platform tests`() throws {
        let document = try IETF.RFC.`8259`.Decode.parse([Byte](utf8: Self.cases))
        let cases = try #require(document.array)
        #expect(cases.count == 80)
        for element in cases {
            let pair = try #require(element.array)
            let input = try #require(pair[0].string)
            let url = try WHATWG.URL(ascii: [Byte](utf8: "data:;base64," + input), in: .init())
            let body: Swift.String
            do throws(WHATWG.Fetch.DataURL.Error) {
                let bytes = try WHATWG.Fetch.DataURL(url).body.map { "\($0.underlying)" }
                body = "[" + bytes.joined(separator: ", ") + "]"
            } catch {
                body = "null"
            }
            #expect(body == pair[1].description, "\(input)")
        }
    }
}
