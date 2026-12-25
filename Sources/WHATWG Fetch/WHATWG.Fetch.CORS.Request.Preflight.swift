public import IETF_RFC_9110

extension WHATWG.Fetch.CORS.Request {
    @frozen public struct Preflight: Hashable {
        public var method: IETF.RFC.`9110`.Method

        public var headers: [IETF.RFC.`9110`.Field.Name]

        public init(method: IETF.RFC.`9110`.Method, headers: [IETF.RFC.`9110`.Field.Name] = []) {
            self.method = method
            self.headers = headers
        }
    }
}
