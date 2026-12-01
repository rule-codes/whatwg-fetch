# whatwg-fetch

Use this package when you send or read the `X-Content-Type-Options` response header of the WHATWG Fetch Living Standard. Write the field with `WHATWG.Fetch.XContentTypeOptions.name` and `WHATWG.Fetch.XContentTypeOptions.nosniff.value`, and read it with `WHATWG.Fetch.XContentTypeOptions.determineNosniff(values:)` or `determineNosniff(headers:)`, Fetch's "determine nosniff". Other parts of Fetch can join this package later.

## Laws

- The field name is `X-Content-Type-Options`, and its one value is `nosniff`.
- "Determine nosniff" combines the field's values in header-list order, splits them on commas, and is `true` only when the first value is `nosniff`, compared ASCII case-insensitively. `nosniff, foo` is `true` and `foo, nosniff` is `false`.
- A missing field is `false`, and so is an empty first value, as in `""` or `,nosniff`.
- Spaces and tabs around a value are ignored. A comma inside a quoted string does not split, and a quoted `"nosniff"` keeps its quotes, so it is `false`.
- `determineNosniff(headers:)` matches field names ASCII case-insensitively and ignores fields with other names.
