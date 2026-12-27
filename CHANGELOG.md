# Changelog

All notable changes to this project are documented here. Format loosely
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions
follow `shard.yml`'s own `version:` field (synced via `make version`, then
tagged via `make tag`).

## [Unreleased]

## [0.1.9] - 2026-12-27

- Fixed an `IndexError` when tags are nested more than 32 levels deep.
- Fixed `pre` and `textarea` content: it was indented and wrapped in line
  breaks like any other tag, but whitespace is significant there, so e.g. a
  form field gained extra spaces with every edit. The content is now written
  verbatim.

## [0.1.8] - 2026-12-23

- Security: attribute values are now HTML-escaped (`&quot;`, `&amp;`, `&lt;`,
  `&gt;`, `&#39;`) instead of Crystal-`inspect`ed. A `"` in a value used to
  end the attribute early (`\"` is no escape in HTML), allowing attribute
  injection from user data; backslashes were also doubled and `#{` became
  `\#{`. `style` keys and values are escaped too.

## [0.1.5] - 2026-10-11

- Upgraded to ameba 1.7.0 and standardized the CI pipeline (split lint/test
  jobs, pinned Crystal version, shards cache).
- Fixed `make lint`/`make fix` for ameba 1.7.0, which dropped the
  `postinstall` script that used to build `lib/ameba/bin/ameba`
  automatically; the Makefile and CI now compile it explicitly with
  `crystal build lib/ameba/bin/ameba.cr -o lib/ameba/bin/ameba`.
- Fixed 209 new `Style/PercentLiteralDelimiters` violations (ameba 1.7.0)
  by switching `%i(...)` literals to `%i[...]` in `src/builder/attributes.cr`
  and `src/builder/tags.cr`.
