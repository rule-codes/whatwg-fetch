import Testing
import WHATWG_Fetch

enum `WHATWG.Fetch.XContentTypeOptions Tests` {}

extension `WHATWG.Fetch.XContentTypeOptions Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    typealias Options = WHATWG.Fetch.XContentTypeOptions
}

extension `WHATWG.Fetch.XContentTypeOptions Tests`.Test.Unit {
    typealias Options = `WHATWG.Fetch.XContentTypeOptions Tests`.Options

    @Test
    func `the field serializes as X-Content-Type-Options: nosniff`() {
        #expect(Options.name == "X-Content-Type-Options")
        #expect(Options.nosniff.value == "nosniff")
        #expect("\(Options.nosniff)" == "nosniff")
        #expect(Options.allCases == [.nosniff])
    }

    @Test(arguments: ["nosniff", "NOSNIFF", "NoSniff", "nOsNiFf"])
    func `nosniff matches in any case`(value: String) {
        #expect(Options.determineNosniff(values: [value]))
    }

    @Test
    func `only the first value of a list counts`() {
        #expect(Options.determineNosniff(values: ["nosniff, foo"]))
        #expect(Options.determineNosniff(values: ["nosniff", "foo"]))
        #expect(!Options.determineNosniff(values: ["foo, nosniff"]))
        #expect(!Options.determineNosniff(values: ["foo", "nosniff"]))
    }

    @Test
    func `a missing field is not nosniff`() {
        #expect(!Options.determineNosniff(values: [String]()))
        #expect(!Options.determineNosniff(headers: []))
        #expect(!Options.determineNosniff(headers: [(name: "Content-Type", value: "nosniff")]))
    }

    @Test
    func `a header list is read by field name, in any case`() {
        let headers: [(name: String, value: String)] = [
            (name: "Content-Type", value: "text/html"),
            (name: "x-content-type-options", value: "nosniff"),
            (name: "X-Content-Type-Options", value: "foo"),
        ]
        #expect(Options.determineNosniff(headers: headers))
        #expect(!Options.determineNosniff(headers: Array(headers.reversed())))
    }
}

extension `WHATWG.Fetch.XContentTypeOptions Tests`.Test.`Edge Case` {
    typealias Options = `WHATWG.Fetch.XContentTypeOptions Tests`.Options

    @Test
    func `spaces and tabs around the first value are ignored`() {
        #expect(Options.determineNosniff(values: [" \tnosniff\t , foo"]))
    }

    @Test(arguments: ["", ",nosniff", " , nosniff", "nosniff2", "no sniff", "\"nosniff\"", "\"a,nosniff\""])
    func `other first values are not nosniff`(value: String) {
        #expect(!Options.determineNosniff(values: [value]))
    }

    @Test
    func `an empty first field line counts as an empty first value`() {
        #expect(!Options.determineNosniff(values: ["", "nosniff"]))
    }

    @Test
    func `a comma inside a quoted string does not split`() {
        #expect(!Options.determineNosniff(values: ["\"a, \\\"b\", nosniff"]))
        #expect(!Options.determineNosniff(values: ["\"unclosed, nosniff"]))
    }

    @Test
    func `a non-ASCII value never matches`() {
        #expect(!Options.determineNosniff(values: ["nosnıff"]))
    }
}
