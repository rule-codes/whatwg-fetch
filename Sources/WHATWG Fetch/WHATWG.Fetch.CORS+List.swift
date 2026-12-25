import IETF_RFC_9110

extension WHATWG.Fetch.CORS {
    static func members(of values: [IETF.RFC.`9110`.Field.Value]) -> [Swift.String] {
        values.flatMap { value in
            value.text.utf8.split(separator: UInt8(ascii: ",")).compactMap { piece in
                let trimmed = piece.drop(while: WHATWG.Fetch.isWhitespace).reversed().drop(while: WHATWG.Fetch.isWhitespace)
                return trimmed.isEmpty ? nil : Swift.String(decoding: trimmed.reversed(), as: UTF8.self)
            }
        }
    }

    static func methods(in values: [IETF.RFC.`9110`.Field.Value]) -> [IETF.RFC.`9110`.Method]? {
        let members = members(of: values)
        let methods = members.compactMap { IETF.RFC.`9110`.Method($0) }
        return methods.count == members.count ? methods : nil
    }

    static func names(in values: [IETF.RFC.`9110`.Field.Value]) -> [IETF.RFC.`9110`.Field.Name]? {
        let members = members(of: values)
        var names: [IETF.RFC.`9110`.Field.Name] = []
        names.reserveCapacity(members.count)
        for member in members {
            do throws(IETF.RFC.`9110`.Field.Name.Error) {
                names.append(try IETF.RFC.`9110`.Field.Name(member))
            } catch {
                return nil
            }
        }
        return names
    }
}
