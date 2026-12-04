import Testing
import WHATWG_Fetch

enum `WHATWG.Fetch.XContentTypeOptions Tests` {}

extension `WHATWG.Fetch.XContentTypeOptions Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `WHATWG.Fetch.XContentTypeOptions Tests`.Test.Unit {
    @Test
    func `the field serializes as X-Content-Type-Options: nosniff`() {
        #expect(WHATWG.Fetch.XContentTypeOptions.name == "X-Content-Type-Options")
        #expect(WHATWG.Fetch.XContentTypeOptions.nosniff.value == "nosniff")
        #expect("\(WHATWG.Fetch.XContentTypeOptions.nosniff)" == "nosniff")
        #expect(WHATWG.Fetch.XContentTypeOptions.allCases == [.nosniff])
    }

    @Test(arguments: ["nosniff", "NOSNIFF", "NoSniff", "nOsNiFf"])
    func `nosniff matches in any case`(value: String) {
        #expect(WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: [value]))
    }

    @Test
    func `only the first value of a list counts`() {
        #expect(WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["nosniff, foo"]))
        #expect(WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["nosniff", "foo"]))
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["foo, nosniff"]))
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["foo", "nosniff"]))
    }

    @Test
    func `a missing field is not nosniff`() {
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: [String]()))
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(headers: []))
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(headers: [(name: "Content-Type", value: "nosniff")]))
    }

    @Test
    func `a header list is read by field name, in any case`() {
        let headers: [(name: String, value: String)] = [
            (name: "Content-Type", value: "text/html"),
            (name: "x-content-type-options", value: "nosniff"),
            (name: "X-Content-Type-Options", value: "foo"),
        ]
        #expect(WHATWG.Fetch.XContentTypeOptions.determineNosniff(headers: headers))
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(headers: Array(headers.reversed())))
    }
}

extension `WHATWG.Fetch.XContentTypeOptions Tests`.Test.`Edge Case` {
    @Test
    func `spaces and tabs around the first value are ignored`() {
        #expect(WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: [" \tnosniff\t , foo"]))
    }

    @Test(arguments: ["", ",nosniff", " , nosniff", "nosniff2", "no sniff", "\"nosniff\"", "\"a,nosniff\""])
    func `other first values are not nosniff`(value: String) {
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: [value]))
    }

    @Test
    func `an empty first field line counts as an empty first value`() {
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["", "nosniff"]))
    }

    @Test
    func `a comma inside a quoted string does not split`() {
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["\"a, \\\"b\", nosniff"]))
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["\"unclosed, nosniff"]))
    }

    @Test
    func `a non-ASCII value never matches`() {
        #expect(!WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: ["nosnıff"]))
    }
}
