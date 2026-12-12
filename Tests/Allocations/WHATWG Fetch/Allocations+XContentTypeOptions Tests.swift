#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import WHATWG_Fetch

    extension Allocations {
        static let nosniffValues: [String] = ["nosniff", "text/html"]
        static let nosniffHeaders: [(name: String, value: String)] = [
            (name: "Content-Type", value: "text/html"),
            (name: "X-Content-Type-Options", value: "nosniff"),
        ]

        @Test
        func `XContentTypeOptions determineNosniff values`() {
            Self.record("WHATWG.Fetch.XContentTypeOptions.determineNosniff(values:)", expected: 0) {
                Benchmark.consume(WHATWG.Fetch.XContentTypeOptions.determineNosniff(values: Self.nosniffValues))
            }
        }

        @Test
        func `XContentTypeOptions determineNosniff headers`() {
            Self.record("WHATWG.Fetch.XContentTypeOptions.determineNosniff(headers:)", expected: 0) {
                Benchmark.consume(WHATWG.Fetch.XContentTypeOptions.determineNosniff(headers: Self.nosniffHeaders))
            }
        }
    }
#endif
