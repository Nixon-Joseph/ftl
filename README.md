# FTL

**Follow anyone's Ansybl feed, check that it's really theirs, and read it on your phone.**

FTL is an open-source reader for [Ansybl](https://github.com/pnixon/deshittify) feeds: signed `*.ansybl` feeds, an alternative to RSS. Add a feed from any site that publishes one, and FTL fetches it, checks every item's signature and shows you the result, so you can browse and read it on your phone. FTL has no server and no account: feeds are fetched straight from their sites and everything stays on the phone.

It's built with Flutter, for Android first and iOS later.

> **Status:** early development. Nothing usable has been released yet. **0.1.0** will read Ansybl 1.0 feeds, **0.2.0** will add Ansybl 1.1, and **1.0.0** will be the first stable release.

## The name
FTL means *faster than light*. It extends the pun in Ansybl's own name, after the ansible: in sci-fi, an ansible is any hypothetical or fictional apparatus that transmits and receives messages instantaneously (or superluminally) across vast cosmic distances with no delay.

## Installing
FTL isn't in any app store. Each release is published on [GitHub Releases](https://github.com/nixon-joseph/ftl/releases) as a signed APK with its SHA-256 checksum.

1. Download `ftl-X.Y.Z.apk` and `ftl-X.Y.Z.apk.sha256` from the latest release.
2. Optionally, check the download: `sha256sum -c ftl-X.Y.Z.apk.sha256`.
3. Open the APK on your phone and allow installing from that source when Android asks.

Updates install over the previous version and keep your feeds and stars.

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence
[MIT](LICENSE)
