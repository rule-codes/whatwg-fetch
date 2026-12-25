public import IETF_RFC_9110

extension WHATWG.Fetch.CORS {
    public static func isSafelisted(_ method: IETF.RFC.`9110`.Method) -> Swift.Bool {
        method == .get || method == .head || method == .post
    }
}
