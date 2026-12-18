# ansybl

Reads and checks [Ansybl](https://github.com/pnixon/deshittify) feeds: signed feeds, an alternative to RSS. Part of [FTL](../../README.md).

Plain Dart, with no Flutter and no I/O besides an injected `http.Client`, so it can be reused by other Ansybl apps and its tests run in seconds.

**Status:** early development. Reads and checks Ansybl 1.0 feeds, and Ansybl 1.1 feed roots and feed lists as deshittify PR #6, revision 2, specifies them. Every version once supported stays supported.

```bash
dart run ansybl:check https://example.com/feed.ansybl          # a 1.0 feed
dart run ansybl:check https://example.com/feeds/<fingerprint>  # a 1.1 feed root
dart run ansybl:check --list <file or URL> [--keys <file or URL>]
```
