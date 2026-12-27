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

    @Test(arguments: [
        (Swift.Duration.zero, "0"), (.milliseconds(1_999), "1"), (.seconds(-5), "0"),
        (.seconds(Swift.Int64.max), "9223372036854775807"),
        (.seconds(Swift.Int64.max) + .seconds(1), "9223372036854775808"),
        (Swift.Duration(attoseconds: .max), "170141183460469231731"),
        (Swift.Duration(attoseconds: .min), "0"),
    ])
    func `a maximum age of any length is written in whole seconds, from zero`(age: Swift.Duration, text: Swift.String) {
        let response = WHATWG.Fetch.CORS.Response(allowOrigin: .any, maxAge: age)
        #expect(Self.lines(response.fields) == ["Access-Control-Allow-Origin: *", "Access-Control-Max-Age: \(text)"])
    }

    @Test
    func `every field of a response is written, and read back equal`() throws {
        let response = WHATWG.Fetch.CORS.Response(
            allowOrigin: .serialized(.init(unchecked: "https://a.example")),
            credentials: .include,
            allowMethods: .listed([.put, .delete]),
            allowHeaders: .listed([.contentType, .authorization]),
            maxAge: .seconds(600),
            exposeHeaders: .listed([.etag, .vary])
        )
        #expect(
            Self.lines(response.fields) == [
                "Access-Control-Allow-Origin: https://a.example",
                "Access-Control-Allow-Credentials: true",
                "Access-Control-Allow-Methods: PUT, DELETE",
                "Access-Control-Allow-Headers: Content-Type, Authorization",
                "Access-Control-Max-Age: 600",
                "Access-Control-Expose-Headers: ETag, Vary",
            ]
        )
        #expect(WHATWG.Fetch.CORS.Response(headers: .init(response.fields)) == response)
    }

    @Test
    func `a response of wildcards is written, and read back equal`() throws {
        let response = WHATWG.Fetch.CORS.Response(
            allowOrigin: .any,
            allowMethods: .any,
            allowHeaders: .any,
            exposeHeaders: .any
        )
        #expect(
            Self.lines(response.fields) == [
                "Access-Control-Allow-Origin: *",
                "Access-Control-Allow-Methods: *",
                "Access-Control-Allow-Headers: *",
                "Access-Control-Expose-Headers: *",
            ]
        )
        #expect(WHATWG.Fetch.CORS.Response(headers: .init(response.fields)) == response)
    }

    @Test(arguments: [
        ("Access-Control-Allow-Origin", "https://b.example"),
        ("Access-Control-Allow-Methods", "P UT"),
        ("Access-Control-Allow-Headers", "x token"),
        ("Access-Control-Expose-Headers", "x token"),
    ])
    func `a repeated origin or a malformed list is no response`(name: Swift.String, value: Swift.String) {
        let origin = ("Access-Control-Allow-Origin", "https://a.example")
        #expect(WHATWG.Fetch.CORS.Response(headers: Self.headers([origin])) != nil)
        #expect(WHATWG.Fetch.CORS.Response(headers: Self.headers([origin, (name, value)])) == nil)
    }

    @Test(arguments: [["-5"], ["1.5"], ["9223372036854775808"], ["600", "600"]])
    func `a maximum age that is not one whole number is left out`(ages: [Swift.String]) throws {
        let headers = Self.headers([("Access-Control-Allow-Origin", "*")] + ages.map { ("Access-Control-Max-Age", $0) })
        let response = try #require(WHATWG.Fetch.CORS.Response(headers: headers))
        #expect(response.maxAge == nil)
    }

    @Test
    func `any exposed field is a wildcard, which credentials take away`() throws {
        let headers = Self.headers([("Origin", "https://a.example")])
        let request = try #require(WHATWG.Fetch.CORS.Request(method: .get, headers: headers))
        let open = WHATWG.Fetch.CORS.Policy(origins: .any, exposedHeaders: .any)
        #expect(
            Self.lines(open.fields(answering: request)) == [
                "Access-Control-Allow-Origin: *", "Access-Control-Expose-Headers: *",
            ]
        )
        let secret = WHATWG.Fetch.CORS.Policy(origins: .reflected, credentials: .include, exposedHeaders: .any)
        #expect(
            Self.lines(secret.fields(answering: request)) == [
                "Access-Control-Allow-Origin: https://a.example", "Access-Control-Allow-Credentials: true", "Vary: Origin",
            ]
        )
    }

    @Test
    func `a policy that exposes no field writes none`() throws {
        let headers = Self.headers([("Origin", "https://a.example")])
        let request = try #require(WHATWG.Fetch.CORS.Request(method: .get, headers: headers))
        let policy = WHATWG.Fetch.CORS.Policy(origins: .any)
        #expect(Self.lines(policy.fields(answering: request)) == ["Access-Control-Allow-Origin: *"])
    }

    @Test
    func `a policy of wildcards names what was asked where credentials are sent`() throws {
        let request = try #require(Self.preflight("PUT", headers: "x-token"))
        let open = WHATWG.Fetch.CORS.Policy(origins: .any, methods: .any, requestHeaders: .any)
        #expect(
            Self.lines(open.fields(answering: request)) == [
                "Access-Control-Allow-Origin: *", "Access-Control-Allow-Methods: *", "Access-Control-Allow-Headers: *",
            ]
        )
        let secret = WHATWG.Fetch.CORS.Policy(
            origins: .reflected,
            credentials: .include,
            methods: .any,
            requestHeaders: .any
        )
        #expect(
            Self.lines(secret.fields(answering: request)) == [
                "Access-Control-Allow-Origin: https://a.example",
                "Access-Control-Allow-Credentials: true",
                "Access-Control-Allow-Methods: PUT",
                "Access-Control-Allow-Headers: x-token",
                "Vary: Origin",
            ]
        )
    }

    @Test
    func `a response permits the methods and fields it lists, and a listed wildcard without credentials`() {
        let silent = WHATWG.Fetch.CORS.Response(allowOrigin: .any)
        #expect(silent.permits(method: .post, headers: [], credentials: .omit))
        #expect(!silent.permits(method: .put, headers: [], credentials: .omit))
        #expect(!silent.permits(method: .get, headers: [.contentType], credentials: .omit))
        let listed = WHATWG.Fetch.CORS.Response(
            allowOrigin: .any,
            allowMethods: .listed([.put, "*"]),
            allowHeaders: .listed([.contentType, .init(unchecked: "*")])
        )
        #expect(listed.permits(method: .put, headers: [.contentType], credentials: .include))
        #expect(!listed.permits(method: .delete, headers: [], credentials: .include))
        #expect(!listed.permits(method: .put, headers: [.etag], credentials: .include))
        #expect(listed.permits(method: .delete, headers: [.etag], credentials: .omit))
        #expect(!listed.permits(method: .put, headers: [.authorization], credentials: .omit))
    }

    @Test
    func `a response with an origin permits that origin, and credentials only where it includes them`() {
        let origin = IETF.RFC.`9110`.Field.Value(unchecked: "https://a.example")
        let other = IETF.RFC.`9110`.Field.Value(unchecked: "https://b.example")
        let plain = WHATWG.Fetch.CORS.Response(allowOrigin: .serialized(origin))
        #expect(plain.permits(origin: origin, credentials: .omit))
        #expect(!plain.permits(origin: origin, credentials: .include))
        #expect(!plain.permits(origin: other, credentials: .omit))
        let including = WHATWG.Fetch.CORS.Response(allowOrigin: .serialized(origin), credentials: .include)
        #expect(including.permits(origin: origin, credentials: .include))
        #expect(!including.permits(origin: other, credentials: .include))
    }

    @Test
    func `the requested fields are read without the empty places between commas`() throws {
        let request = try #require(Self.preflight("PUT", headers: "x-a,\t, x-b ,"))
        #expect(request.preflight?.headers.map(\.description) == ["x-a", "x-b"])
        #expect(Self.preflight("PUT", headers: "x token") == nil)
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
