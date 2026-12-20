# Demo feeds

Ansybl 1.1 feeds to try in FTL before real ones exist. They're served straight from this repository on GitHub, so paste an address below into **Add feed** on a phone.

Every post in them links to this page: there are no post pages.

| What to try | Address to add | What FTL should do |
|---|---|---|
| **Load older** | `https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1/feeds/dc9af616203f4d3505ab4f518b2ae7b9ce2a6b6be92c0e6d5396705d8bb3468b` | 1,200 posts in 12 chunks. Following reads the newest chunks; at the end of the feed, **Load older** reads the next chunk back. One post is withdrawn by its publisher and never shows. |
| **See who they follow** | the same feed: its **Feed details** | Opens its follows list (two demo feeds), to follow one by one or subscribe. |
| **A move** | `https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1/old-host/feeds/d5a6ea240dbe60e678ee0925edc537ee17f0b7b3ae0deef02048ef26b3d5ee79` | The feed moved to a new address with the same identity. FTL follows it there quietly: the post "We moved" appears, and Feed details shows the new address. |
| **A key rotation** | `https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1/feeds/b4a910296dc5f1fc7ff39ea8ac185c56ac416cbfa49fe606eb3344da8db96830` | The feed's identity key was replaced, and both key bundles confirm it. FTL follows and says "Its identity key changed" until you tap **OK** in Feed details. |
| **A move FTL refuses** | `https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1/feeds/d793df3c9fec7c0e63432e74df39629169ea91378ba4796d2806398a2c2166a6` | The feed says it moved to someone else's feed. FTL won't follow, says why, and keeps reading it where it is. |
| **Subscribe to a list** | `https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1/lists/33cb3a536dfb21e5.ansybl` | An unlisted list of four demo feeds. **Subscribe** adds one row to Feeds that reads as a single feed, with the posts of all four mixed together, newest first (or oldest first, under **More**). Or follow them one by one. |

A move or rotation is checked as soon as you follow the feed, and again with the daily manifest fetch.

## How they're made

`packages/ansybl/tool/make_demo_1_1.mjs` writes `demo/1.1` with the Ansybl spec's own reference publisher (deshittify PR #6, revision 2, D41). It needs a checkout of the spec at that commit; see the tool's header. `packages/ansybl/test/demo_test.dart` checks every feed and list as served from these addresses, so CI notices if one stops checking out.

**Test-only keys.** The keys are derived from published labels in the tool: anyone can sign as these feeds, so they prove nothing outside this demo. Unlike the test fixtures, the demo may be remade at any time.
