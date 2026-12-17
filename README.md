# FTL

**Follow anyone's Ansybl feed, check that it's really theirs, and read it on your phone.**

FTL is an open-source reader for [Ansybl](https://github.com/pnixon/deshittify) feeds: signed `*.ansybl` feeds, an alternative to RSS. Add a feed from any site that publishes one, and FTL fetches it, checks every item's signature and shows you the result, so you can browse and read it on your phone. FTL has no server and no account: feeds are fetched straight from their sites and everything stays on the phone.

It's built with Flutter, for Android first and iOS later.

> **Status:** early development, published as 0.x pre-releases. FTL reads Ansybl 1.0 feeds; Ansybl 1.1 comes next, and **1.0.0** will be the first stable release.

## The name
FTL means *faster than light*. It extends the pun in Ansybl's own name, after the ansible: in sci-fi, an ansible is any hypothetical or fictional apparatus that transmits and receives messages instantaneously (or superluminally) across vast cosmic distances with no delay.

## Installing
FTL isn't in any app store. Every change is published on [GitHub Releases](https://github.com/Nixon-Joseph/ftl/releases) as a signed APK with its SHA-256 checksum. Until 1.0.0, every release is marked **pre-release**.

### With Obtainium or ObtainX (recommended)
[Obtainium](https://github.com/ImranR98/Obtainium) and its fork [ObtainX](https://f-droid.org/packages/dev.bikram.obtainx/) install apps straight from their GitHub releases and tell you when there's an update.

1. Install Obtainium or ObtainX (both are on F-Droid).
2. Add an app with the source `https://github.com/Nixon-Joseph/ftl`.
3. Turn on **Include prereleases**: until 1.0.0 every FTL release is a pre-release, so without it nothing is found.

### By hand
1. Download `ftl-X.Y.Z.apk` and `ftl-X.Y.Z.apk.sha256` from the newest release.
2. Optionally, check the download: `sha256sum -c ftl-X.Y.Z.apk.sha256`.
3. Open the APK on your phone and allow installing from that source when Android asks.

Updates install over the previous version and keep your feeds and stars.

### Version numbers
A release that adds something new raises the middle number (0.2.0 → 0.3.0); a fix raises the last one (0.3.0 → 0.3.1).

### Checking it's really FTL
Every release is signed with the same key. An APK signed with any other key isn't from this project, and Android won't install it as an update over FTL.

The signing certificate's SHA-256 fingerprint:

```
eed7f6671551eb25cfe092297dbdca2616da02826f138b5e70b820a9ccadca5c
```

- **On a computer**, with the Android SDK's build tools: `apksigner verify --print-certs ftl-X.Y.Z.apk` prints it as `Signer #1 certificate SHA-256 digest`.
- **On the phone**, with [AppVerifier](https://github.com/soupslurpr/AppVerifier): copy the two lines below and choose **Verify from clipboard**.
  ```
  com.devpirates.ftl
  EE:D7:F6:67:15:51:EB:25:CF:E0:92:29:7D:BD:CA:26:16:DA:02:82:6F:13:8B:5E:70:B8:20:A9:CC:AD:CA:5C
  ```
- **With Obtainium or ObtainX**, nothing to do: Android itself refuses an update signed with a different key.

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence
[MIT](LICENSE)
