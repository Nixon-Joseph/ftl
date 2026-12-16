# ansybl

Reads and checks [Ansybl](https://github.com/pnixon/deshittify) feeds: signed feeds, an alternative to RSS. Part of [FTL](../../README.md).

Plain Dart, with no Flutter and no I/O besides an injected `http.Client`, so it can be reused by other Ansybl apps and its tests run in seconds.

**Status:** early development. Ansybl 1.0 support comes first, then 1.1. Every version once supported stays supported.
