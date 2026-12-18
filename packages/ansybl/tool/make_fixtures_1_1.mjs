#!/usr/bin/env node
// Makes the Ansybl 1.1 test feeds in test/fixtures/1.1/ and their expected
// results in expected.json, with the spec's own reference code.
//
//   cd packages/ansybl
//   node tool/make_fixtures_1_1.mjs <path to a deshittify checkout>
//
// The checkout must be at the spec FTL implements (D41): PR #6, revision 2,
// commit e14d6d7, with `npm install` run in its schema/ folder. Nothing here
// runs in CI: the files it writes are committed, and the Dart tests read them.
//
// Why the reference code and not a Dart port: these feeds are signed and
// chained by software FTL didn't write, so they show where FTL's reading of
// the rules differs from the spec's (fixtures/README.md, "What these can't
// prove").
//
// Every feed but `spec` is the spec's example feed with one thing changed.
// `spec` is a byte-for-byte copy of examples/1.1/. Each fixture's expected
// result is what FTL must see, declared by hand below. `reference` records
// what the reference checker (check.js) says of each feed root on its own;
// FTL must agree when it checks that root on its own (a first fetch), except
// where `differsFromReference` says why not. Problems that only a reader
// holding an earlier copy can see (a rollback, a rewrite without a record)
// show only in the steps that follow one.
//
// Fixtures are kept for good (FTL decision D7): this tool adds new ones but
// refuses to change an existing fixture or its expected result.
//
// The key is RFC 8032's TEST 1 key, whose private half is public. Anything it
// signs proves nothing outside these tests.

import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const SPEC_COMMIT = 'e14d6d7b235d0bd1a42e6287d363ca26bdbfd4cc';

const specRepo = process.argv[2];
if (!specRepo) {
  console.error('usage: node tool/make_fixtures_1_1.mjs <path to a deshittify checkout>');
  process.exit(64);
}
if (!existsSync('pubspec.yaml') || !existsSync('lib/ansybl.dart')) {
  console.error('Run this from packages/ansybl.');
  process.exit(2);
}
const head = execFileSync('git', ['-C', specRepo, 'rev-parse', 'HEAD']).toString().trim();
if (head !== SPEC_COMMIT) {
  console.error(`The checkout is at ${head}; FTL implements ${SPEC_COMMIT} (D41).`);
  process.exit(2);
}

const lib = (path) => import(pathToFileURL(resolve(specRepo, path)).href);
const A = await lib('schema/v1.1/ansybl11.js');
const { buildExample, exampleUlid, SEED_HEX } = await lib('schema/v1.1/make-example.js');
const { schemaValidator } = await lib('schema/v1.1/check.js');
const { blake3 } = await import(
  pathToFileURL(resolve(specRepo, 'schema/node_modules/@noble/hashes/blake3.js')).href
);
const validate = schemaValidator();

const OUT = 'test/fixtures/1.1';
const EXAMPLE = resolve(specRepo, 'examples/1.1');
const AT = '2026-08-14T10:00:00Z'; // when the example's files were written
const LATER = '2026-09-01T12:00:00Z';

// ------------------------------------------------------------------ builders

const post = (slug, iso, fields) => ({
  guid: exampleUlid(iso, slug),
  id: `https://example.com/posts/${slug}`,
  url: `https://example.com/posts/${slug}`,
  date_published: iso,
  ...fields,
});
const guidOf = (slug, iso) => exampleUlid(iso, slug);

/** The example feed's history, step by step, as make-example.js builds it. */
const HISTORY = [
  (p) => p.createFeed('posts', '2026-08-01T00:00:00Z'),
  (p) => p.append('posts', post('hello', '2026-08-02T09:00:00Z', {
    title: 'Hello',
    content_text: 'First post. No server required.',
    tags: ['ansybl', 'meta'],
  }), '2026-08-02T09:00:00Z'),
  (p, o) => p.append('posts', o.redactChunks
    ? { guid: guidOf('chunks', '2026-08-05T14:30:00Z'), type: 'redacted', created_at: LATER }
    : post('chunks', '2026-08-05T14:30:00Z', {
      title: 'How chunks work',
      content_markdown: 'Entries are appended **oldest first**; sealed chunks never change.',
      content_html: '<p>Entries are appended <strong>oldest first</strong>; sealed chunks never change.</p>',
    }), '2026-08-05T14:30:00Z'),
  (p) => p.append('posts', post('photo', '2026-08-09T18:45:00Z', {
    content_text: 'A photo from the walk.',
    attachments: [{
      url: 'https://example.com/media/walk.jpg',
      mime_type: 'image/jpeg',
      width: 1600,
      height: 1200,
      size_in_bytes: 248113,
      alt_text: 'A path through tall grass at dusk',
    }],
  }), '2026-08-09T18:45:00Z'),
  (p) => p.seal('posts', '2026-08-10T00:00:00Z'),
  (p) => p.append('posts', post('typo', '2026-08-12T08:00:00Z', {
    content_text: 'This post has a tpyo and will be withdrawn.',
  }), '2026-08-12T08:00:00Z'),
  (p) => p.append('posts', {
    guid: exampleUlid('2026-08-12T08:05:00Z', 'redact-typo'),
    type: 'redaction',
    target: exampleUlid('2026-08-12T08:00:00Z', 'typo'),
    reason: 'Replaced by a corrected post',
    created_at: '2026-08-12T08:05:00Z',
  }, '2026-08-12T08:05:00Z'),
  (p) => p.append('posts', post('reply', '2026-08-14T10:00:00Z', {
    content_text: 'Replying to a post on another site.',
    in_reply_to: 'https://other.example/posts/42',
    _client: 'make-example.js',
  }), '2026-08-14T10:00:00Z'),
];

/**
 * A publisher holding the example's first [steps] steps of history (all of
 * it by default), with its follow list. Built from a fresh buildExample() so
 * the manifest fields and lists are the example's own.
 */
function publisher({ steps = HISTORY.length, redactChunks = false, seed } = {}) {
  const { pub: example } = buildExample();
  const pub = new A.Publisher({
    seed: seed ?? Buffer.from(SEED_HEX, 'hex'),
    manifest: example.manifestFields,
  });
  for (const step of HISTORY.slice(0, steps)) step(pub, { redactChunks });
  for (const [name, list] of example.lists) pub.lists.set(name, list);
  return pub;
}

const hex = (pub) => pub.identity.fingerprint.slice(3);

// ------------------------------------------------------- editing a feed root

/** The files of one feed root, as path -> Buffer, with helpers to change them. */
class Root {
  constructor(pub, files) {
    this.pub = pub;
    this.files = new Map(files);
  }

  static of(pub, at = AT) {
    return new Root(pub, pub.files(at));
  }

  json(path) {
    return JSON.parse(this.files.get(path).toString('utf8'));
  }

  setJson(path, object) {
    this.files.set(path, Buffer.from(JSON.stringify(object, null, 2) + '\n'));
  }

  /** Changes a document and signs it again with the publisher's key. */
  resign(path, change) {
    const { signature: _, ...doc } = this.json(path);
    this.setJson(path, A.signObject(change(doc) ?? doc, this.pub.identity));
  }

  lines(path) {
    return this.files.get(path).toString('utf8').split('\n').slice(0, -1).map((l) => JSON.parse(l));
  }

  setLines(path, lines) {
    this.files.set(path, Buffer.from(lines.map((l) => A.canonicalize(l) + '\n').join('')));
  }

  /** The head as an honest publisher would write it for the open chunk as it is now. */
  rehead(type = 'posts') {
    const h = this.json(`${type}/head.ansybl`);
    const path = A.chunkPath(type, h.seq);
    const lines = this.lines(path);
    let total = 0;
    for (let s = 0; s < h.seq; s++) total += this.lines(A.chunkPath(type, s)).length - 2;
    const entries = lines.slice(1);
    this.resign(`${type}/head.ansybl`, (d) => ({
      ...d,
      open_bytes: this.files.get(path).length,
      open_count: entries.length,
      total_count: total + entries.length,
      tip: entries.length ? A.objectHash(entries.at(-1)) : lines[0].prev_chunk_tip,
    }));
  }
}

// ----------------------------------------------------------------- fixtures

/**
 * A fixture is one or more feed roots, checked in order, each with the state
 * the one before left (a reader polling the same feed). Each step says what
 * FTL must see:
 *
 * - `problems`: the kinds of integrity problem found, sorted (see
 *   lib/src/v1_1/check.dart, `ProblemKind`); empty when the feed checks out;
 * - `stale`: whether the open chunk was older than its head (CHUNK §8.1);
 * - `entries`: every posts entry, oldest first: guid, kind, signature status;
 * - `items`: the ids of the content items shown, oldest first;
 * - `move`: a move or rotation, and whether FTL follows it (CORE §9).
 */
const fixtures = [];
const fixture = (name, description, steps, extra = {}) =>
  fixtures.push({ name, description, steps, ...extra });

const step = (root, expect, { at, base } = {}) => ({ root, expect, at, base });

// guids and ids of the example, for the expectations
const G = {
  hello: guidOf('hello', '2026-08-02T09:00:00Z'),
  chunks: guidOf('chunks', '2026-08-05T14:30:00Z'),
  photo: guidOf('photo', '2026-08-09T18:45:00Z'),
  typo: guidOf('typo', '2026-08-12T08:00:00Z'),
  redactTypo: exampleUlid('2026-08-12T08:05:00Z', 'redact-typo'),
  reply: guidOf('reply', '2026-08-14T10:00:00Z'),
};
const ID = (slug) => `https://example.com/posts/${slug}`;
const ok = (guid, kind = 'item') => ({ guid, kind, status: 'valid' });
const EXAMPLE_ENTRIES = [
  ok(G.hello), ok(G.chunks), ok(G.photo), ok(G.typo), ok(G.redactTypo, 'redaction'), ok(G.reply),
];
// The typo is withdrawn by the tombstone, so it is not shown (CHUNK §9.1).
const EXAMPLE_ITEMS = [ID('hello'), ID('chunks'), ID('photo'), ID('reply')];
const clean = (over = {}) => ({
  problems: [], stale: false, entries: EXAMPLE_ENTRIES, items: EXAMPLE_ITEMS, move: null, ...over,
});

// 1. The spec's example, copied as it is.
fixture('spec', "The spec's example feed, copied from examples/1.1/ unchanged", [
  step('spec/feeds/' + hex(publisher()), clean()),
], { copiedFrom: 'examples/1.1' });

// 2. One entry changed in transit: its signature no longer matches, and its
// line hash is no longer the head's tip.
{
  const r = Root.of(publisher());
  const lines = r.lines('posts/chunk/000001.ansybl');
  lines[3].content_text = 'Changed in transit.';
  r.setLines('posts/chunk/000001.ansybl', lines);
  fixture('changed-entry', "The last entry's text changed after signing (D10)", [
    step(r, clean({
      problems: ['signature', 'tip'],
      entries: [...EXAMPLE_ENTRIES.slice(0, 5), { guid: G.reply, kind: 'item', status: 'mismatch' }],
    })),
  ]);
}

// 3. One entry dropped from a sealed chunk by the host.
{
  const r = Root.of(publisher());
  const lines = r.lines('posts/chunk/000000.ansybl');
  lines.splice(2, 1); // the "chunks" post
  r.setLines('posts/chunk/000000.ansybl', lines);
  fixture('dropped-entry', 'An entry removed from a sealed chunk: the chain and the seal show it', [
    step(r, clean({
      problems: ['chain', 'counts', 'seal'],
      entries: EXAMPLE_ENTRIES.filter((e) => e.guid !== G.chunks),
      items: EXAMPLE_ITEMS.filter((i) => i !== ID('chunks')),
    })),
  ]);
}

// 4. A publisher signs an entry whose prev is wrong.
{
  const r = Root.of(publisher());
  const lines = r.lines('posts/chunk/000001.ansybl');
  const { signature: _, ...reply } = lines[3];
  lines[3] = A.signObject({ ...reply, prev: A.ZERO_HASH }, r.pub.identity);
  r.setLines('posts/chunk/000001.ansybl', lines);
  r.rehead();
  fixture('broken-chain', "A correctly signed entry whose prev isn't the entry before it", [
    step(r, clean({ problems: ['chain'] })),
  ]);
}

// 5. seq and total_count going down: an older snapshot served after a newer one.
fixture('rollback-seq', 'The head goes back to an earlier chunk: seq and total_count go down (CHUNK §4)', [
  step('rollback-seq/1/' + hex(publisher()), clean(), { base: Root.of(publisher()) }),
  step(Root.of(publisher({ steps: 4 }), '2026-08-09T18:45:00Z'), {
    problems: ['regression'],
    stale: false,
    entries: EXAMPLE_ENTRIES.slice(0, 3),
    items: EXAMPLE_ITEMS.slice(0, 3),
    move: null,
  }),
]);
fixture('rollback-total', 'Same chunk, fewer entries than before: total_count goes down (CHUNK §4)', [
  step('rollback-total/1/' + hex(publisher()), clean(), { base: Root.of(publisher()) }),
  step(Root.of(publisher({ steps: 7 }), '2026-08-12T08:05:00Z'), {
    problems: ['regression'],
    stale: false,
    entries: EXAMPLE_ENTRIES.slice(0, 5),
    items: EXAMPLE_ITEMS.slice(0, 3),
    move: null,
  }),
]);

// 5b. The feed grows between polls, as a reader sees it (CHUNK §10.2).
fixture('grows-in-open-chunk', 'A new entry appended to the open chunk between two polls', [
  step(Root.of(publisher({ steps: 7 }), '2026-08-12T08:05:00Z'), {
    problems: [], stale: false,
    entries: EXAMPLE_ENTRIES.slice(0, 5),
    items: EXAMPLE_ITEMS.slice(0, 3),
    move: null,
  }),
  step('grows-in-open-chunk/2/' + hex(publisher()), clean(), { base: Root.of(publisher()) }),
]);
fixture('grows-past-a-seal', 'Between two polls the open chunk is sealed and a new one opened', [
  step(Root.of(publisher({ steps: 4 }), '2026-08-09T18:45:00Z'), {
    problems: [], stale: false,
    entries: EXAMPLE_ENTRIES.slice(0, 3),
    items: EXAMPLE_ITEMS.slice(0, 3),
    move: null,
  }),
  step('grows-past-a-seal/2/' + hex(publisher()), clean(), { base: Root.of(publisher()) }),
]);

// 6. The head's tip isn't the last entry's hash.
{
  const r = Root.of(publisher());
  r.resign('posts/head.ansybl', (d) => ({ ...d, tip: A.objectHash({ not: 'the last entry' }) }));
  fixture('tip-mismatch', "A signed head whose tip isn't the hash of the last entry (CHUNK §6)", [
    step(r, clean({ problems: ['tip'] })),
  ]);
}

// 7. Malformed base64: reported as malformed, never as a mismatch (CORE §3.1).
{
  const r = Root.of(publisher());
  const lines = r.lines('posts/chunk/000001.ansybl');
  lines[3].signature = lines[3].signature.replace(/=+$/, '');
  r.setLines('posts/chunk/000001.ansybl', lines);
  r.rehead();
  fixture('malformed-base64', "An entry signature without its = padding: malformed, not changed (CORE §3.1)", [
    step(r, clean({
      problems: ['malformed'],
      entries: [...EXAMPLE_ENTRIES.slice(0, 5), { guid: G.reply, kind: 'item', status: 'malformed' }],
    })),
  ]);
}

// 8. Served under another identity's fingerprint (CORE §5).
{
  const other = A.identityFromSeed(Buffer.from(blake3(Buffer.from('ansybl example source: other'))));
  fixture('wrong-fingerprint', "The example served at a feed root named for another identity's fingerprint (CORE §5)", [
    step(`wrong-fingerprint/${other.fingerprint.slice(3)}`, clean({ problems: ['fingerprint'] }), {
      base: Root.of(publisher()),
      at: `https://example.com/feeds/${other.fingerprint.slice(3)}`,
    }),
  ]);
}

// 9. Hard redaction, with and without its rewrite record (CHUNK §9.2).
for (const withRecord of [true, false]) {
  const pub = publisher({ redactChunks: true });
  if (withRecord) pub.feeds.get('posts').rewrites.push({ from_seq: 0, guids: [G.chunks], rewritten_at: LATER });
  const name = withRecord ? 'hard-redaction' : 'hard-redaction-no-record';
  const entries = EXAMPLE_ENTRIES.map((e) => (e.guid === G.chunks ? ok(G.chunks, 'redacted') : e));
  fixture(name, withRecord
    ? 'A post removed by a chunk rewrite, with its signed rewrite record: shown as removed, never as tampering'
    : 'The same rewrite without a rewrite record: a reader that held the old chain must call it an integrity failure', [
    step(`${name}/1/${hex(pub)}`, clean(), { base: Root.of(publisher()) }),
    step(Root.of(pub, LATER), clean({
      problems: withRecord ? [] : ['rewrite'],
      entries,
      items: EXAMPLE_ITEMS.filter((i) => i !== ID('chunks')),
    })),
  ]);
}

// 10. A move to a new host, same key (CORE §9).
{
  const pub = publisher();
  const oldRoot = pub.feedRoot;
  const newRoot = `https://new.example/feeds/${hex(pub)}`;
  const moved = { guid: exampleUlid(LATER, 'moved'), type: 'moved', moved_to: `${newRoot}/feed.ansybl`, created_at: LATER };
  pub.append('posts', moved, LATER);
  const old = Root.of(pub, LATER);
  old.resign('feed.ansybl', (d) => ({ ...d, moved_to: `${newRoot}/feed.ansybl` }));
  pub.feedRoot = newRoot;
  const moving = Root.of(pub, LATER);
  const entries = [...EXAMPLE_ENTRIES, ok(moved.guid, 'moved')];
  fixture('move', 'The feed moves to a new host with the same key: FTL follows (CORE §9)', [
    step(old, clean({ entries, move: { kind: 'move', to: `${newRoot}/feed.ansybl`, follow: true } }), { at: oldRoot }),
    step(moving, clean({ entries }), { at: newRoot }),
  ]);
}

// 11. Identity rotation (CORE §9, PM §2.6).
{
  const pub = publisher();
  const next = new A.Publisher({
    seed: Buffer.from(blake3(Buffer.from('ftl fixture: rotated identity'))),
    feedRoot: undefined,
    manifest: { title: 'Field Notes', author: { name: 'A. Publisher' } },
  });
  next.createFeed('posts', LATER);
  next.append('posts', post('new-key', LATER, { content_text: 'Posting under my new key.' }), LATER);
  const to = `${next.feedRoot}/feed.ansybl`;
  const moved = { guid: exampleUlid(LATER, 'rotated'), type: 'moved', moved_to: to, created_at: LATER };
  pub.append('posts', moved, LATER);
  const old = Root.of(pub, LATER);
  old.resign('feed.ansybl', (d) => ({ ...d, moved_to: to }));
  old.resign('keys.ansybl', (d) => ({ ...d, superseded_by: next.identity.fingerprint }));
  const fresh = Root.of(next, LATER);
  fresh.resign('keys.ansybl', (d) => ({ ...d, rotated_from: pub.identity.fingerprint }));
  fixture('rotation', 'The publisher rotates to a new identity key: FTL follows and says so (PM §2.6)', [
    step(old, clean({
      entries: [...EXAMPLE_ENTRIES, ok(moved.guid, 'moved')],
      move: { kind: 'rotation', to, follow: true },
    })),
    step(fresh, {
      problems: [], stale: false,
      entries: [ok(guidOf('new-key', LATER))],
      items: [ID('new-key')],
      move: null,
    }),
  ]);
}

// 12. A move to someone else's feed, without superseded_by: never followed.
{
  const pub = publisher();
  const stranger = new A.Publisher({
    seed: Buffer.from(blake3(Buffer.from('ftl fixture: stranger'))),
    manifest: { title: 'Not Field Notes' },
  });
  stranger.createFeed('posts', LATER);
  const to = `${stranger.feedRoot}/feed.ansybl`;
  const moved = { guid: exampleUlid(LATER, 'moved-away'), type: 'moved', moved_to: to, created_at: LATER };
  pub.append('posts', moved, LATER);
  const old = Root.of(pub, LATER);
  old.resign('feed.ansybl', (d) => ({ ...d, moved_to: to }));
  fixture('move-to-stranger', "A move to another identity's feed that the key bundle doesn't name: not followed (CORE §9)", [
    step(old, clean({
      entries: [...EXAMPLE_ENTRIES, ok(moved.guid, 'moved')],
      move: { kind: 'rotation', to, follow: false },
    })),
    step(Root.of(stranger, LATER), { problems: [], stale: false, entries: [], items: [], move: null }),
  ]);
}

// 13. An entry type this version doesn't know: checked, chained, skipped.
{
  const pub = publisher();
  const poll = { guid: exampleUlid(LATER, 'poll'), type: 'poll', question: 'Tea or coffee?', created_at: LATER };
  pub.append('posts', poll, LATER);
  fixture('unknown-entry-type', 'An entry of a type FTL does not know: its signature and chain are checked, then it is skipped (CORE §6.1)', [
    step(Root.of(pub, LATER), clean({ entries: [...EXAMPLE_ENTRIES, ok(poll.guid, 'unknown')] })),
  ], {
    differsFromReference: 'The reference checker checks publishers, who must not use unspecified types; a reader must skip them (CORE §6.1)',
  });
}

// 14. A stale cache: the open chunk served is older than the head.
{
  const r = Root.of(publisher());
  const lines = r.lines('posts/chunk/000001.ansybl');
  r.setLines('posts/chunk/000001.ansybl', lines.slice(0, 3)); // header, typo, tombstone
  fixture('stale-open-chunk', 'The open chunk served is shorter than the head says and every line verifies: a stale cache, not a failure (CHUNK §8.1)', [
    step(r, clean({
      stale: true,
      entries: EXAMPLE_ENTRIES.slice(0, 5),
      items: EXAMPLE_ITEMS.slice(0, 3),
    })),
  ], {
    differsFromReference: 'The reference checker checks a publisher\'s files, which must agree; a reader must treat a short open chunk as a stale cache (CHUNK §8.1)',
  });
}

// ----------------------------------------------------------- feed lists

/**
 * A feed list checked against its publisher's key bundle (ANSYBL-LIST §5
 * step 1). `problems` as above; `sources`, the fingerprints of the sources
 * FTL keeps, in order; `sourceChecks`, a source's feed root checked against
 * the fingerprint the list gives (§5 step 2).
 */
const lists = [];
const listFixture = (name, description, list, expect, extra = {}) =>
  lists.push({ name, description, list, expect, ...extra });

const exampleHex = hex(publisher());
const spec = (path) => `spec/feeds/${exampleHex}/${path}`;
const unlisted = JSON.parse(readFileSync(join(EXAMPLE, 'unlisted-list.ansybl'), 'utf8'));
const otherHex = unlisted.sources[0].fingerprint.slice(3);
const resignList = (list, change) => {
  const { signature: _, ...doc } = structuredClone(list);
  return A.signObject(change(doc) ?? doc, publisher().identity);
};
const fps = (list) => list.sources.map((s) => s.fingerprint);

listFixture('list-spec-unlisted', "The spec's unlisted list: one reader's timeline (ANSYBL-LIST §3.2)",
  'spec/unlisted-list.ansybl',
  {
    problems: [], unlisted: true, sources: fps(unlisted),
    sourceChecks: [
      { fingerprint: unlisted.sources[2].fingerprint, root: spec('').slice(0, -1), url: unlisted.sources[2].feed_root, matches: true },
      // The host at the first source's feed root serves someone else's feed.
      { fingerprint: unlisted.sources[0].fingerprint, root: `wrong-fingerprint/${otherHex}`, url: unlisted.sources[0].feed_root, matches: false },
    ],
  });
{
  const changed = structuredClone(unlisted);
  changed.title = 'Changed in transit';
  listFixture('list-changed', "A list changed after signing: it must not be used", changed,
    { problems: ['signature'], unlisted: true, sources: fps(unlisted), sourceChecks: [] });
}
listFixture('list-not-publishers', "A list claiming another identity's fingerprint, signed by the example key",
  resignList(unlisted, (d) => ({ ...d, fingerprint: unlisted.sources[0].fingerprint })),
  { problems: ['fingerprint'], unlisted: true, sources: fps(unlisted), sourceChecks: [] });
listFixture('list-source-root-mismatch', "A source whose feed_root doesn't end with its fingerprint: skipped",
  resignList(unlisted, (d) => {
    d.sources[1].feed_root = `https://games.example/feeds/${otherHex}`;
  }),
  { problems: ['fingerprint'], unlisted: true, sources: [unlisted.sources[0].fingerprint, unlisted.sources[2].fingerprint], sourceChecks: [] });
listFixture('list-duplicate-source', 'A list naming the same fingerprint twice (ANSYBL-LIST §2.1)',
  resignList(unlisted, (d) => {
    d.sources.push(structuredClone(d.sources[0]));
  }),
  { problems: ['structure'], unlisted: true, sources: fps(unlisted), sourceChecks: [] });

// ------------------------------------------------------------------- output

/** Every file under a directory, as path -> Buffer. */
function readTree(dir) {
  const out = new Map();
  const walk = (d) => {
    for (const name of readdirSync(d)) {
      const p = join(d, name);
      if (statSync(p).isDirectory()) walk(p);
      else out.set(relative(dir, p), readFileSync(p));
    }
  };
  walk(dir);
  return out;
}

// The copy of the spec's example must be what its generator makes.
const { files: made, unlistedList } = buildExample();
const exampleRoot = join(EXAMPLE, 'feeds', hex(publisher()));
for (const [path, bytes] of made) {
  if (!readFileSync(join(exampleRoot, path)).equals(bytes)) {
    console.error(`examples/1.1 differs from make-example.js at ${path}`);
    process.exit(2);
  }
}
for (const [path, bytes] of Root.of(publisher()).files) {
  if (!made.get(path)?.equals(bytes)) {
    console.error(`This tool's rebuild of the example differs at ${path}`);
    process.exit(2);
  }
}

const planned = new Map(); // path under OUT -> Buffer
const expected = {};

for (const f of fixtures) {
  const steps = [];
  for (const [i, s] of f.steps.entries()) {
    let dir;
    let files;
    if (typeof s.root === 'string') {
      dir = s.root;
      files = s.base ? s.base.files : readTree(join(EXAMPLE, 'feeds', hex(publisher())));
    } else {
      dir = `${f.name}/${f.steps.length > 1 ? `${i + 1}/` : ''}${hex(s.root.pub)}`;
      files = s.root.files;
    }
    for (const [path, bytes] of files) planned.set(`${dir}/${path}`, bytes);
    const fpHex = dir.split('/').at(-1);
    const getFile = async (path) => files.get(path) ?? null;
    const reference = await A.checkFeedRoot(getFile, { expectedFingerprintHex: fpHex, validate });
    steps.push({
      root: dir,
      url: s.at ?? JSON.parse(files.get('feed.ansybl')).feed_root,
      ...s.expect,
      reference: { ok: reference.ok, errors: reference.errors },
    });
  }
  expected[f.name] = {
    description: f.description,
    ...(f.copiedFrom ? { copiedFrom: `${f.copiedFrom} at deshittify ${SPEC_COMMIT.slice(0, 7)}` } : {}),
    ...(f.differsFromReference ? { differsFromReference: f.differsFromReference } : {}),
    steps,
  };
}

const keysPath = spec('keys.ansybl');
const bundle = JSON.parse(readFileSync(join(EXAMPLE, 'feeds', exampleHex, 'keys.ansybl'), 'utf8'));
for (const l of lists) {
  let path = l.list;
  let list;
  if (typeof path === 'string') {
    list = JSON.parse(readFileSync(join(EXAMPLE, 'unlisted-list.ansybl'), 'utf8'));
  } else {
    list = path;
    path = `feed-lists/${l.name}.ansybl`;
    planned.set(path, Buffer.from(JSON.stringify(list, null, 2) + '\n'));
  }
  const errors = A.checkFeedList(list, bundle, { validate });
  expected[l.name] = {
    description: l.description,
    list: path,
    keys: keysPath,
    ...l.expect,
    reference: { ok: errors.length === 0, errors },
  };
}

// The spec's lists and test vectors, copied too.
planned.set('spec/unlisted-list.ansybl', readFileSync(join(EXAMPLE, 'unlisted-list.ansybl')));
planned.set('spec/test-vectors.json', readFileSync(join(EXAMPLE, 'test-vectors.json')));
if (!planned.get('spec/unlisted-list.ansybl').equals(Buffer.from(JSON.stringify(unlistedList, null, 2) + '\n'))) {
  console.error('examples/1.1/unlisted-list.ansybl differs from make-example.js');
  process.exit(2);
}

// Kept for good (D7): add, never change.
let problems = 0;
let added = 0;
for (const [path, bytes] of planned) {
  const target = join(OUT, path);
  if (existsSync(target)) {
    if (!readFileSync(target).equals(bytes)) {
      console.error(`${path} exists and would change. Fixtures are kept for good (D7): add a new one.`);
      problems++;
    }
    continue;
  }
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, bytes);
  added++;
}
const expectedPath = join(OUT, 'expected.json');
const existing = existsSync(expectedPath) ? JSON.parse(readFileSync(expectedPath, 'utf8')) : {};
for (const [name, entry] of Object.entries(existing)) {
  if (name in expected && JSON.stringify(expected[name]) !== JSON.stringify(entry)) {
    console.error(`The expected result of ${name} would change. Fixtures are kept for good (D7).`);
    problems++;
  }
}
if (problems) process.exit(1);
const merged = { ...existing, ...expected };
const sorted = Object.fromEntries(Object.keys(merged).sort().map((k) => [k, merged[k]]));
writeFileSync(expectedPath, JSON.stringify(sorted, null, 2) + '\n');
console.log(`${added} files added, ${Object.keys(sorted).length} fixtures in total.`);
