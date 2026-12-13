# Moon Suite internationalization

`vectie/moonlib/i18n` defines the suite locale and preference contracts. Each
product owns `locales/en-US.json` and `locales/zh-Hans.json`, then generates a
self-contained adapter for its frontend/runtime. This keeps product releases
independent while giving every adapter the same fallback behavior.

Catalog keys are semantic and stable. English text is never used as an id.
Arguments use named `{placeholders}` and must match in every locale. Validate
catalogs from the `scripts` directory with `moon run tool -- check`.

Interface language, assistant response language, and document language are
separate preferences. Protocol values, routes, enum keys, storage paths, and
diagnostic details are not translated; presentation adapters translate typed
states at the UI boundary.

Web surfaces should migrate from compatibility text matching to semantic
attributes:

```html
<button data-i18n="common.refresh">Refresh</button>
<span data-i18n="status.updated"
      data-i18n-params='{"time":"10:30"}'>Updated 10:30</span>
```

Use `data-i18n-placeholder`, `data-i18n-title`, and `data-i18n-aria-label` for
localized attributes. Mark authored material with
`data-i18n-scope="content"` and raw identifiers, logs, evidence, or protocol
values with `data-i18n-scope="technical"`. These scopes are never translated.

For dynamic strings, call
`window.MoonSuiteI18n.message(key, parameters)` at the presentation boundary.
The generated adapter also observes later text and accessibility-attribute
updates so asynchronous UI state cannot revert to English.

## Build and verify the browser adapter

Run from the MoonLib root. Supply absolute paths for the product catalog,
artifact and a fresh directory for the optional Chrome smoke test.

```sh
cd scripts
moon test --target native
moon test --target js
moon run tool -- check "$LOCALES"
moon build web --target js --release
moon run tool -- generate "$LOCALES" "$OUTPUT_JS"
moon run verify-web.mbtx -- "$CHROME" "$FRESH_DIRECTORY"
```

The checker accepts multiple directories. It validates semantic keys,
locale parity, placeholder multiplicity and consistent translations for
unkeyed English text. The generator accepts existing product keys during
migration. Always run the checker separately before release.

The browser package builds an immediately invoked function from MoonBit.
The native tool replaces exactly one data slot with an escaped JSON string.
It needs the browser build from the same checkout. The product ships only
the generated asset. The browser-level test builds the package and a
MoonBit driver, then checks both locales, dynamic updates, numeric templates,
attribute translation and the exclusions above.
