## Unreleased

- Ansybl 1.1 (deshittify PR #6, revision 2, D41), read and checked: key bundle and fingerprint, manifest, head, index, chunks, every signature by the one signing rule, the hash chain across chunks, seals, rollbacks, stale caches, soft and hard redaction, moves and identity rotation, and feed lists.
- `FeedReader11`: a first fetch and polls that fetch only what's new, with byte ranges for the open chunk.
- `readFeed11`: 1.1 items as the same `Feed` and `Item` a 1.0 feed gives; `Item.guid`.
- `FeedClient.fetchBytes`, with ranges.
- `dart run ansybl:check` checks 1.1 feed roots (a directory or a URL) and feed lists (`--list`).
- A 1.1 manifest is now recognised by `"type": "feed_manifest"`.

## 0.0.1

- Package skeleton; no Ansybl versions read yet.
