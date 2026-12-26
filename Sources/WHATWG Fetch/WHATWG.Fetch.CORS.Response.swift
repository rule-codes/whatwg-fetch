public import IETF_RFC_9110

extension WHATWG.Fetch.CORS {
    @frozen public struct Response: Hashable {
        public var allowOrigin: Origin

        public var credentials: Credentials

        public var allowMethods: Allowance<IETF.RFC.`9110`.Method>?

        public var allowHeaders: Allowance<IETF.RFC.`9110`.Field.Name>?

        public var maxAge: Swift.Duration?

        public var exposeHeaders: Allowance<IETF.RFC.`9110`.Field.Name>?

        public init(
            allowOrigin: Origin,
            credentials: Credentials = .omit,
            allowMethods: Allowance<IETF.RFC.`9110`.Method>? = nil,
            allowHeaders: Allowance<IETF.RFC.`9110`.Field.Name>? = nil,
            maxAge: Swift.Duration? = nil,
            exposeHeaders: Allowance<IETF.RFC.`9110`.Field.Name>? = nil
        ) {
            self.allowOrigin = allowOrigin
            self.credentials = credentials
            self.allowMethods = allowMethods
            self.allowHeaders = allowHeaders
            self.maxAge = maxAge
            self.exposeHeaders = exposeHeaders
        }
    }
}

extension WHATWG.Fetch.CORS.Response {
    public init?(headers: IETF.RFC.`9110`.Message.Headers) {
        let origins = headers[.accessControlAllowOrigin]
        guard origins.count == 1 else { return nil }
        let included = headers[.accessControlAllowCredentials].map(\.text) == ["true"]
        self.init(
            allowOrigin: origins[0].text == "*" ? .any : .serialized(origins[0]),
            credentials: included ? .include : .omit
        )
        let methods = headers[.accessControlAllowMethods]
        if !methods.isEmpty {
            guard let listed = WHATWG.Fetch.CORS.methods(in: methods) else { return nil }
            allowMethods = listed.map(\.description) == ["*"] ? .any : .listed(listed)
        }
        let allowed = headers[.accessControlAllowHeaders]
        if !allowed.isEmpty {
            guard let listed = WHATWG.Fetch.CORS.names(in: allowed) else { return nil }
            allowHeaders = listed.map(\.description) == ["*"] ? .any : .listed(listed)
        }
        let exposed = headers[.accessControlExposeHeaders]
        if !exposed.isEmpty {
            guard let listed = WHATWG.Fetch.CORS.names(in: exposed) else { return nil }
            exposeHeaders = listed.map(\.description) == ["*"] ? .any : .listed(listed)
        }
        let ages = headers[.accessControlMaxAge]
        if ages.count == 1, ages[0].text.utf8.allSatisfy({ (0x30...0x39).contains($0) }) {
            maxAge = Swift.Int64(ages[0].text).map { .seconds($0) }
        }
    }

    public var fields: [IETF.RFC.`9110`.Field] {
        var fields: [IETF.RFC.`9110`.Field] = []
        fields.reserveCapacity(6)
        switch allowOrigin {
        case .any: fields.append(Self.field(.accessControlAllowOrigin, "*"))
        case .serialized(let value): fields.append(IETF.RFC.`9110`.Field(name: .accessControlAllowOrigin, value: value))
        }
        if credentials == .include { fields.append(Self.field(.accessControlAllowCredentials, "true")) }
        if let allowMethods { fields.append(Self.field(.accessControlAllowMethods, Self.text(of: allowMethods))) }
        if let allowHeaders { fields.append(Self.field(.accessControlAllowHeaders, Self.text(of: allowHeaders))) }
        if let maxAge {
            fields.append(Self.field(.accessControlMaxAge, Swift.String(Swift.max(0, maxAge.components.seconds))))
        }
        if let exposeHeaders {
            fields.append(Self.field(.accessControlExposeHeaders, Self.text(of: exposeHeaders)))
        }
        return fields
    }

    public func permits(
        origin: IETF.RFC.`9110`.Field.Value,
        credentials mode: WHATWG.Fetch.CORS.Credentials
    ) -> Swift.Bool {
        switch allowOrigin {
        case .any: mode == .omit
        case .serialized(let value): value == origin && (mode == .omit || credentials == .include)
        }
    }

    public func permits(
        method: IETF.RFC.`9110`.Method,
        headers names: [IETF.RFC.`9110`.Field.Name],
        credentials mode: WHATWG.Fetch.CORS.Credentials
    ) -> Swift.Bool {
        let anyMethod: IETF.RFC.`9110`.Method? = mode == .omit ? "*" : nil
        guard
            WHATWG.Fetch.CORS.isSafelisted(method)
                || Self.covers(allowMethods, method, wildcard: anyMethod)
        else { return false }
        let anyName = mode == .omit ? IETF.RFC.`9110`.Field.Name(unchecked: "*") : nil
        return names.allSatisfy { name in
            Self.covers(allowHeaders, name, wildcard: name == .authorization ? nil : anyName)
        }
    }

    private static func covers<Element: Hashable>(
        _ allowance: WHATWG.Fetch.CORS.Allowance<Element>?,
        _ element: Element,
        wildcard: Element?
    ) -> Swift.Bool {
        switch allowance {
        case nil: false
        case .any: wildcard != nil
        case .listed(let listed): listed.contains { $0 == element || $0 == wildcard }
        }
    }

    private static func field(
        _ name: IETF.RFC.`9110`.Field.Name,
        _ text: Swift.String
    ) -> IETF.RFC.`9110`.Field {
        IETF.RFC.`9110`.Field(name: name, value: IETF.RFC.`9110`.Field.Value(unchecked: text))
    }

    private static func text<Element: CustomStringConvertible>(
        of allowance: WHATWG.Fetch.CORS.Allowance<Element>
    ) -> Swift.String {
        switch allowance {
        case .any: "*"
        case .listed(let listed): listed.map { $0.description }.joined(separator: ", ")
        }
    }
}

extension WHATWG.Fetch.CORS.Response: Swift.Sendable {}
