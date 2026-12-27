import IETF_RFC_6454
import IETF_RFC_9110
import Testing
import WHATWG_Fetch

@Suite struct `WHATWG.Fetch.CORS Tests` {
    @Test
    func `a preflight request is read from its fields`() throws {
        let request = try #require(Self.preflight("PUT", headers: "content-type, x-token"))
        #expect(request.preflight?.method == .put)
        #expect(request.preflight?.headers.map(\.description) == ["content-type", "x-token"])
        #expect(request.serializedOrigin.text == "https://a.example")
    }

    @Test
    func `only OPTIONS with a requested method is a preflight`() throws {
        let headers = Self.headers([("Origin", "https://a.example"), ("Access-Control-Request-Method", "PUT")])
        let get = try #require(WHATWG.Fetch.CORS.Request(method: .get, headers: headers))
        #expect(get.preflight == nil)
        let bare = Self.headers([("Origin", "https://a.example")])
        let options = try #require(WHATWG.Fetch.CORS.Request(method: .options, headers: bare))
        #expect(options.preflight == nil)
    }

    @Test
    func `a listed origin gets the preflight fields`() throws {
        let policy = WHATWG.Fetch.CORS.Policy(
            origins: Self.listed("https://a.example"),
            methods: .listed([.put]),
            requestHeaders: .listed([.contentType]),
            maxAge: .seconds(600)
        )
        let request = try #require(Self.preflight("PUT", headers: "content-type"))
        #expect(
            Self.lines(policy.fields(answering: request)) == [
                "Access-Control-Allow-Origin: https://a.example",
                "Access-Control-Allow-Methods: PUT",
                "Access-Control-Allow-Headers: Content-Type",
                "Access-Control-Max-Age: 600",
                "Vary: Origin",
            ]
        )
    }

    @Test
    func `an actual request gets origin, credentials and exposed fields`() throws {
        let policy = WHATWG.Fetch.CORS.Policy(
            origins: Self.listed("https://a.example"),
            credentials: .include,
            exposedHeaders: .listed([.init(unchecked: "ETag")])
        )
        let headers = Self.headers([("Origin", "https://a.example")])
        let request = try #require(WHATWG.Fetch.CORS.Request(method: .get, headers: headers))
        #expect(
            Self.lines(policy.fields(answering: request)) == [
                "Access-Control-Allow-Origin: https://a.example",
                "Access-Control-Allow-Credentials: true",
                "Access-Control-Expose-Headers: ETag",
                "Vary: Origin",
            ]
        )
    }

    @Test(arguments: [WHATWG.Fetch.CORS.Credentials.omit, .include])
    func `the browser check accepts what the policy answers`(credentials: WHATWG.Fetch.CORS.Credentials) throws {
        let policy = WHATWG.Fetch.CORS.Policy(
            origins: .reflected,
            credentials: credentials,
            methods: .any,
            requestHeaders: .any
        )
        let request = try #require(Self.preflight("DELETE", headers: "x-token"))
        let answered = IETF.RFC.`9110`.Message.Headers(policy.fields(answering: request))
        let response = try #require(WHATWG.Fetch.CORS.Response(headers: answered))
        #expect(response.permits(origin: request.serializedOrigin, credentials: credentials))
        #expect(response.permits(method: .delete, headers: [.init(unchecked: "X-Token")], credentials: credentials))
    }

    @Test
    func `an origin not listed gets only Vary`() throws {
        let policy = WHATWG.Fetch.CORS.Policy(origins: Self.listed("https://a.example"))
        let request = try #require(Self.preflight("GET", origin: "https://b.example"))
        #expect(policy.response(to: request) == nil)
        #expect(Self.lines(policy.fields(answering: request)) == ["Vary: Origin"])
        #expect(Self.lines(policy.fields(answering: nil)) == ["Vary: Origin"])
    }

    @Test
    func `any origin with credentials is refused`() throws {
        let request = try #require(Self.preflight("GET"))
        let policy = WHATWG.Fetch.CORS.Policy(origins: .any, credentials: .include)
        #expect(policy.response(to: request) == nil)
        #expect(policy.fields(answering: request).isEmpty)
        #expect(WHATWG.Fetch.CORS.Policy(origins: .any).response(to: request)?.allowOrigin == .any)
    }

    @Test
    func `the null origin is allowed only where it is listed`() throws {
        let request = try #require(Self.preflight("GET", origin: "null"))
        #expect(WHATWG.Fetch.CORS.Policy(origins: Self.listed("https://a.example")).response(to: request) == nil)
        #expect(WHATWG.Fetch.CORS.Policy(origins: .listed([.unique])).response(to: request) != nil)
    }

    @Test
    func `an unlisted method or field is refused, a safelisted method is not`() throws {
        let policy = WHATWG.Fetch.CORS.Policy(origins: .any)
        let put = try #require(Self.preflight("PUT"))
        let token = try #require(Self.preflight("POST", headers: "x-token"))
        let post = try #require(Self.preflight("POST"))
        #expect(policy.response(to: put) == nil)
        #expect(policy.response(to: token) == nil)
        #expect(policy.response(to: post) != nil)
    }

    @Test
    func `Authorization needs to be listed, a wildcard does not cover it`() throws {
        let request = try #require(Self.preflight("GET", headers: "authorization"))
        let open = WHATWG.Fetch.CORS.Policy(origins: .any, requestHeaders: .any)
        #expect(open.response(to: request) == nil)
        let named = WHATWG.Fetch.CORS.Policy(origins: .any, requestHeaders: .listed([.authorization]))
        #expect(named.response(to: request) != nil)
        let wildcard = WHATWG.Fetch.CORS.Response(allowOrigin: .any, allowHeaders: .any)
        #expect(!wildcard.permits(method: .get, headers: [.authorization], credentials: .omit))
    }

    @Test
    func `a wildcard is a literal name where credentials are sent`() {
        let response = WHATWG.Fetch.CORS.Response(allowOrigin: .any, allowMethods: .any, allowHeaders: .any)
        #expect(!response.permits(method: .put, headers: [], credentials: .include))
        #expect(response.permits(method: .put, headers: [], credentials: .omit))
        let origin = IETF.RFC.`9110`.Field.Value(unchecked: "https://a.example")
        #expect(!response.permits(origin: origin, credentials: .include))
    }

    @Test
    func `credentials need the exact value true`() throws {
        let headers = Self.headers([
            ("Access-Control-Allow-Origin", "https://a.example"), ("Access-Control-Allow-Credentials", "True"),
        ])
        let response = try #require(WHATWG.Fetch.CORS.Response(headers: headers))
        #expect(response.credentials == .omit)
    }

    @Test
    func `a response's exposed fields and maximum age are read`() throws {
        let headers = Self.headers([
            ("Access-Control-Allow-Origin", "*"), ("Access-Control-Expose-Headers", "ETag"), ("Access-Control-Max-Age", "600"),
        ])
        let response = try #require(WHATWG.Fetch.CORS.Response(headers: headers))
        #expect(response.exposeHeaders == .listed([.init(unchecked: "ETag")]))
        #expect(response.maxAge == .seconds(600))
    }

    @Test(arguments: ["P UT", "PUT, GET", ""])
    func `a malformed requested method is no request`(method: Swift.String) {
        #expect(Self.preflight(method) == nil)
    }

    @Test
    func `a malformed or repeated origin is no request`() {
        #expect(Self.preflight("GET", origin: "https://a.example/path") == nil)
        let twice = Self.headers([("Origin", "https://a.example"), ("Origin", "https://a.example")])
        #expect(WHATWG.Fetch.CORS.Request(method: .get, headers: twice) == nil)
    }
}

extension `WHATWG.Fetch.CORS Tests` {
    static func headers(_ pairs: [(Swift.String, Swift.String)]) -> IETF.RFC.`9110`.Message.Headers {
        IETF.RFC.`9110`.Message.Headers(
            pairs.map {
                IETF.RFC.`9110`.Field(
                    name: IETF.RFC.`9110`.Field.Name(unchecked: $0.0),
                    value: IETF.RFC.`9110`.Field.Value(unchecked: $0.1)
                )
            }
        )
    }

    static func preflight(
        _ method: Swift.String,
        headers names: Swift.String? = nil,
        origin: Swift.String = "https://a.example"
    ) -> WHATWG.Fetch.CORS.Request? {
        var pairs = [("Origin", origin), ("Access-Control-Request-Method", method)]
        if let names { pairs.append(("Access-Control-Request-Headers", names)) }
        return WHATWG.Fetch.CORS.Request(method: .options, headers: headers(pairs))
    }

    static func listed(_ text: Swift.String) -> WHATWG.Fetch.CORS.Policy.Origins {
        guard let origin = IETF.RFC.`6454`.Origin(serialized: text) else { return .listed([]) }
        return .listed([origin])
    }

    static func lines(_ fields: [IETF.RFC.`9110`.Field]) -> [Swift.String] {
        fields.map(\.description)
    }
}
