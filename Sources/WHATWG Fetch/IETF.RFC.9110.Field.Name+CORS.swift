public import IETF_RFC_9110

extension IETF.RFC.`9110`.Field.Name {
    public static var accessControlRequestMethod: Self { Self(unchecked: "Access-Control-Request-Method") }

    public static var accessControlRequestHeaders: Self { Self(unchecked: "Access-Control-Request-Headers") }

    public static var accessControlAllowOrigin: Self { Self(unchecked: "Access-Control-Allow-Origin") }

    public static var accessControlAllowCredentials: Self { Self(unchecked: "Access-Control-Allow-Credentials") }

    public static var accessControlAllowMethods: Self { Self(unchecked: "Access-Control-Allow-Methods") }

    public static var accessControlAllowHeaders: Self { Self(unchecked: "Access-Control-Allow-Headers") }

    public static var accessControlMaxAge: Self { Self(unchecked: "Access-Control-Max-Age") }

    public static var accessControlExposeHeaders: Self { Self(unchecked: "Access-Control-Expose-Headers") }
}
