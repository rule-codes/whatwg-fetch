public import IETF_RFC_9110

extension WHATWG.Fetch.CORS {
    @frozen public enum Origin: Hashable {
        case any
        case serialized(IETF.RFC.`9110`.Field.Value)
    }
}
