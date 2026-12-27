# whatwg-fetch

An independent implementation of WHATWG Fetch. Not affiliated with, endorsed by or certified by the WHATWG.

Use this package when you send or read the X-Content-Type-Options response header of the WHATWG Fetch Living Standard.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/whatwg-fetch", branch: "main")`
- `.product(name: "WHATWG Fetch", package: "whatwg-fetch")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `WHATWG Fetch` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### WHATWG_Fetch

- `WHATWG.Fetch` (enum)
- `WHATWG.Fetch.CORS` (enum)
- `WHATWG.Fetch.CORS.Allowance` (enum)
- `WHATWG.Fetch.CORS.Credentials` (enum)
- `WHATWG.Fetch.CORS.Origin` (enum)
- `WHATWG.Fetch.CORS.Policy` (struct)
- `WHATWG.Fetch.CORS.Policy.Origins` (enum)
- `WHATWG.Fetch.CORS.Request` (struct)
- `WHATWG.Fetch.CORS.Request.Preflight` (struct)
- `WHATWG.Fetch.CORS.Response` (struct)
- `WHATWG.Fetch.DataURL` (struct)
- `WHATWG.Fetch.DataURL.Error` (enum)
- `WHATWG.Fetch.XContentTypeOptions` (enum)
