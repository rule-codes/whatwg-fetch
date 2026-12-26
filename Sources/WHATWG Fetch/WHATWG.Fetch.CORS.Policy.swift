public import IETF_RFC_9110

extension WHATWG.Fetch.CORS {
    @frozen public struct Policy: Hashable {
        public var origins: Origins

        public var credentials: Credentials

        public var methods: Allowance<IETF.RFC.`9110`.Method>

        public var requestHeaders: Allowance<IETF.RFC.`9110`.Field.Name>

        public var exposedHeaders: Allowance<IETF.RFC.`9110`.Field.Name>

        public var maxAge: Swift.Duration?

        public init(
            origins: Origins,
            credentials: Credentials = .omit,
            methods: Allowance<IETF.RFC.`9110`.Method> = .listed([]),
            requestHeaders: Allowance<IETF.RFC.`9110`.Field.Name> = .listed([]),
            exposedHeaders: Allowance<IETF.RFC.`9110`.Field.Name> = .listed([]),
            maxAge: Swift.Duration? = nil
        ) {
            self.origins = origins
            self.credentials = credentials
            self.methods = methods
            self.requestHeaders = requestHeaders
            self.exposedHeaders = exposedHeaders
            self.maxAge = maxAge
        }
    }
}

extension WHATWG.Fetch.CORS.Policy {
    public func response(to request: WHATWG.Fetch.CORS.Request) -> WHATWG.Fetch.CORS.Response? {
        guard let allowOrigin = allowOrigin(for: request) else { return nil }
        var response = WHATWG.Fetch.CORS.Response(allowOrigin: allowOrigin, credentials: credentials)
        guard let preflight = request.preflight else {
            response.exposeHeaders =
                switch exposedHeaders {
                case .any: credentials == .omit ? .any : nil
                case .listed(let names): names.isEmpty ? nil : .listed(names)
                }
            return response
        }
        guard permits(preflight) else { return nil }
        response.allowMethods =
            switch methods {
            case .any: credentials == .omit ? .any : .listed([preflight.method])
            case .listed(let listed): .listed(listed)
            }
        if !preflight.headers.isEmpty {
            response.allowHeaders =
                switch requestHeaders {
                case .any: credentials == .omit ? .any : .listed(preflight.headers)
                case .listed(let listed): .listed(listed)
                }
        }
        response.maxAge = maxAge
        return response
    }

    public func fields(answering request: WHATWG.Fetch.CORS.Request?) -> [IETF.RFC.`9110`.Field] {
        var fields = request.flatMap { response(to: $0) }?.fields ?? []
        if origins != .any {
            fields.append(IETF.RFC.`9110`.Field(name: .vary, value: IETF.RFC.`9110`.Field.Value(unchecked: "Origin")))
        }
        return fields
    }

    private func allowOrigin(for request: WHATWG.Fetch.CORS.Request) -> WHATWG.Fetch.CORS.Origin? {
        switch origins {
        case .any: credentials == .omit ? .any : nil
        case .reflected: .serialized(request.serializedOrigin)
        case .listed(let listed): listed.contains(request.origin) ? .serialized(request.serializedOrigin) : nil
        }
    }

    private func permits(_ preflight: WHATWG.Fetch.CORS.Request.Preflight) -> Swift.Bool {
        let methodPermitted =
            switch methods {
            case .any: true

            case .listed(let listed):
                WHATWG.Fetch.CORS.isSafelisted(preflight.method) || listed.contains(preflight.method)
            }
        guard methodPermitted else { return false }
        return switch requestHeaders {
        case .any: !preflight.headers.contains(.authorization)
        case .listed(let listed): preflight.headers.allSatisfy(listed.contains)
        }
    }
}

extension WHATWG.Fetch.CORS.Policy: Swift.Sendable {}
