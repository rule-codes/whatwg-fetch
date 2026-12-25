public import IETF_RFC_6454
public import IETF_RFC_9110

extension WHATWG.Fetch.CORS {
    @frozen public struct Request: Hashable {
        public var origin: IETF.RFC.`6454`.Origin

        public var serializedOrigin: IETF.RFC.`9110`.Field.Value

        public var preflight: Preflight?

        public init(
            origin: IETF.RFC.`6454`.Origin,
            serializedOrigin: IETF.RFC.`9110`.Field.Value,
            preflight: Preflight? = nil
        ) {
            self.origin = origin
            self.serializedOrigin = serializedOrigin
            self.preflight = preflight
        }
    }
}

extension WHATWG.Fetch.CORS.Request {
    public init?(method: IETF.RFC.`9110`.Method, headers: IETF.RFC.`9110`.Message.Headers) {
        let origins = headers[.origin]
        guard origins.count == 1, let origin = IETF.RFC.`6454`.Origin(field: origins[0]) else { return nil }
        self.init(origin: origin, serializedOrigin: origins[0])
        let requested = headers[.accessControlRequestMethod]
        guard method == .options, !requested.isEmpty else { return }
        guard
            let methods = WHATWG.Fetch.CORS.methods(in: requested), methods.count == 1,
            let names = WHATWG.Fetch.CORS.names(in: headers[.accessControlRequestHeaders])
        else { return nil }
        preflight = Preflight(method: methods[0], headers: names)
    }
}
