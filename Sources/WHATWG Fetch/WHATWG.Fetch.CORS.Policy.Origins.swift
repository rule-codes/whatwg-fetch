public import IETF_RFC_6454

extension WHATWG.Fetch.CORS.Policy {
    @frozen public enum Origins: Hashable {
        case any
        case reflected
        case listed(Swift.Set<IETF.RFC.`6454`.Origin>)
    }
}
