#!/usr/bin/env node
// Makes the Ansybl 1.1 demo feeds in demo/1.1/ at the top of the repository,
// with the spec's own reference publisher.
//
//   cd packages/ansybl
//   node tool/make_demo_1_1.mjs <path to a deshittify checkout>
//
// The demo feeds are not test fixtures. They are served from GitHub, at their
// raw.githubusercontent.com addresses on main, so every 1.1 feature can be
// tried in FTL on a phone before real 1.1 feeds exist: Load older, a move, a
// rotation, a move FTL refuses, "See who they follow", and subscribing to a
// list. Each feed root's `feed_root` is that real address.
//
// Unlike the fixtures they may be remade at will: the tool rewrites demo/1.1
// whole. test/demo_test.dart checks every root and list as served from
// there, so CI catches a demo that no longer checks out.
//
// The keys come from published labels: anyone can derive them, so nothing
// they sign proves anything outside this demo.

import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const SPEC_COMMIT = 'e14d6d7b235d0bd1a42e6287d363ca26bdbfd4cc';
const BASE = 'https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1';
const OUT = '../../demo/1.1';

const specRepo = process.argv[2];
if (!specRepo) {
  console.error('usage: node tool/make_demo_1_1.mjs <path to a deshittify checkout>');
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
const { exampleUlid } = await lib('schema/v1.1/make-example.js');
const { schemaValidator } = await lib('schema/v1.1/check.js');
const { blake3 } = await import(
  pathToFileURL(resolve(specRepo, 'schema/node_modules/@noble/hashes/blake3.js')).href
);
const validate = schemaValidator();

/** A test-only key, from a published label. */
const seed = (label) => Buffer.from(blake3(Buffer.from(`ftl demo key: ${label}`)));
const hexOf = (pub) => pub.identity.fingerprint.slice(3);
const AT = '2026-12-18T12:00:00Z'; // when the files were written

const author = { name: 'FTL demo', url: 'https://github.com/Nixon-Joseph/ftl' };
const newPublisher = (label, title, description, { root } = {}) => {
  const pub = new A.Publisher({
    seed: seed(label),
    manifest: {
      title,
      description,
      home_page_url: 'https://github.com/Nixon-Joseph/ftl',
      language: 'en',
      author,
    },
  });
  pub.feedRoot = `${BASE}/${root ?? 'feeds'}/${hexOf(pub)}`;
  return pub;
};

/** An ISO time `minutes` after a start. */
const at = (start, minutes) => new Date(Date.parse(start) + minutes * 60000).toISOString().replace('.000Z', 'Z');

const post = (pub, slug, iso, fields) => ({
  guid: exampleUlid(iso, `${hexOf(pub)}/${slug}`),
  id: `${BASE}/posts/${hexOf(pub)}/${slug}`,
  // Where a reader can find out what the demo is: there are no post pages.
  url: 'https://github.com/Nixon-Joseph/ftl/blob/main/demo/README.md',
  date_published: iso,
  ...fields,
});

/** A small feed with [n] posts from [start], one a day. */
function smallFeed(pub, n, start, words) {
  pub.createFeed('posts', start);
  for (let i = 1; i <= n; i++) {
    const iso = at(start, i * 24 * 60);
    pub.append('posts', post(pub, `p${i}`, iso, {
      title: `${words} ${i}`,
      content_text: `Post ${i} of ${pub.manifestFields.title}. ${words}.`,
    }), iso);
  }
}

const roots = new Map(); // path under OUT -> Publisher (files written at AT)
const extraFiles = new Map(); // path under OUT -> Buffer
const json = (o) => Buffer.from(JSON.stringify(o, null, 2) + '\n');

// 1. Many posts: several sealed chunks, for Load older (F5).
const many = newPublisher(
  'many posts',
  'FTL demo: many posts',
  'An Ansybl 1.1 demo feed with 1,200 posts in several chunks: scroll to the end and use Load older.',
);
{
  const start = '2026-01-01T08:00:00Z';
  many.createFeed('posts', start);
  for (let i = 1; i <= 1200; i++) {
    const iso = at(start, i * 6 * 60);
    const fields = { title: `Demo post ${i}` };
    if (i % 5 === 0) {
      fields.content_markdown = `Post **${i}**, written in *Markdown*. Every fifth post is.`;
    } else if (i % 7 === 0) {
      fields.content_html = `<p>Post <strong>${i}</strong>, written in HTML. Every seventh post is.</p>`;
    } else {
      fields.content_text = `Post ${i} of 1,200. Its chunk is sealed once it holds 64 KB or 500 entries.`;
    }
    if (i % 3 === 0) fields.tags = ['demo', `group-${i % 4}`];
    many.append('posts', post(many, `p${i}`, iso, fields), iso);
    if (i === 1190) {
      // A post withdrawn a moment later: hidden, "removed by the publisher".
      const wIso = at(iso, 1);
      many.append('posts', post(many, 'withdrawn', wIso, {
        title: 'This post is withdrawn',
        content_text: 'Its tombstone follows; FTL never shows it.',
      }), wIso);
      const rIso = at(iso, 2);
      many.append('posts', {
        guid: exampleUlid(rIso, `${hexOf(many)}/redact`),
        type: 'redaction',
        target: exampleUlid(wIso, `${hexOf(many)}/withdrawn`),
        reason: 'Posted by mistake',
        created_at: rIso,
      }, rIso);
    }
  }
}
roots.set(`feeds/${hexOf(many)}`, many);

// 2. A move to a new address, same identity (CORE §9): followed quietly.
const movedOld = newPublisher(
  'moved',
  'FTL demo: moved',
  'An Ansybl 1.1 demo feed that moved to a new address. FTL follows it there.',
  { root: 'old-host/feeds' },
);
smallFeed(movedOld, 5, '2026-11-01T09:00:00Z', 'Before the move');
const movedNew = newPublisher('moved', 'FTL demo: moved', 'An Ansybl 1.1 demo feed at its new address.');
smallFeed(movedNew, 5, '2026-11-01T09:00:00Z', 'Before the move');
movedNew.append('posts', post(movedNew, 'arrived', '2026-12-10T09:00:00Z', {
  title: 'We moved',
  content_text: 'This post is only at the new address: if you see it, FTL followed the move.',
}), '2026-12-10T09:00:00Z');
movedOld.manifestFields.moved_to = `${movedNew.feedRoot}/feed.ansybl`;
movedOld.append('posts', {
  guid: exampleUlid('2026-12-10T08:00:00Z', `${hexOf(movedOld)}/moved`),
  type: 'moved',
  moved_to: `${movedNew.feedRoot}/feed.ansybl`,
  created_at: '2026-12-10T08:00:00Z',
}, '2026-12-10T08:00:00Z');
roots.set(`old-host/feeds/${hexOf(movedOld)}`, movedOld);
roots.set(`feeds/${hexOf(movedNew)}`, movedNew);

// 3. An identity rotation both key bundles confirm (CORE §9, PM §2.6).
const rotOld = newPublisher('rotated, old key', 'FTL demo: rotated', 'An Ansybl 1.1 demo feed whose identity key is rotated. FTL follows and tells you.');
smallFeed(rotOld, 5, '2026-11-05T09:00:00Z', 'With the old key');
const rotNew = newPublisher('rotated, new key', 'FTL demo: rotated', 'An Ansybl 1.1 demo feed with its new identity key.');
smallFeed(rotNew, 2, '2026-12-11T09:00:00Z', 'With the new key');
rotOld.manifestFields.moved_to = `${rotNew.feedRoot}/feed.ansybl`;
rotOld.append('posts', {
  guid: exampleUlid('2026-12-11T08:00:00Z', `${hexOf(rotOld)}/rotated`),
  type: 'moved',
  moved_to: `${rotNew.feedRoot}/feed.ansybl`,
  created_at: '2026-12-11T08:00:00Z',
}, '2026-12-11T08:00:00Z');
roots.set(`feeds/${hexOf(rotOld)}`, rotOld);
roots.set(`feeds/${hexOf(rotNew)}`, rotNew);
const bundleChanges = new Map([
  [rotOld, { superseded_by: rotNew.identity.fingerprint }],
  [rotNew, { rotated_from: rotOld.identity.fingerprint }],
]);

// 4. A move to another identity that neither bundle confirms: refused.
const strangerOld = newPublisher('stranger, old', 'FTL demo: says it moved', 'An Ansybl 1.1 demo feed that says it moved to someone else\'s feed. FTL won\'t follow.');
smallFeed(strangerOld, 3, '2026-11-08T09:00:00Z', 'Still here');
const stranger = newPublisher('stranger, new', 'FTL demo: a stranger', 'Not the same publisher: FTL must not follow a move here.');
smallFeed(stranger, 2, '2026-12-12T09:00:00Z', 'Someone else');
strangerOld.manifestFields.moved_to = `${stranger.feedRoot}/feed.ansybl`;
strangerOld.append('posts', {
  guid: exampleUlid('2026-12-12T08:00:00Z', `${hexOf(strangerOld)}/moved`),
  type: 'moved',
  moved_to: `${stranger.feedRoot}/feed.ansybl`,
  created_at: '2026-12-12T08:00:00Z',
}, '2026-12-12T08:00:00Z');
roots.set(`feeds/${hexOf(strangerOld)}`, strangerOld);
roots.set(`feeds/${hexOf(stranger)}`, stranger);

// 5. Lists (D42): "See who they follow" on the many-posts feed, and an
// unlisted list to subscribe to.
const source = (pub, title) => ({ fingerprint: pub.identity.fingerprint, feed_root: pub.feedRoot, title });
many.lists.set('follows', {
  title: 'Who the demo follows',
  description: 'The other FTL demo feeds.',
  sources: [source(movedNew, 'FTL demo: moved'), source(rotNew, 'FTL demo: rotated')],
});
const unlistedName = `lists/${Buffer.from(blake3(Buffer.from('ftl demo unlisted list'))).toString('hex').slice(0, 16)}.ansybl`;
extraFiles.set(unlistedName, json(many.signList({
  title: 'Every FTL demo feed',
  description: 'Subscribe to follow them all, kept in step with this list.',
  sources: [
    source(many, 'FTL demo: many posts'),
    source(movedNew, 'FTL demo: moved'),
    source(rotNew, 'FTL demo: rotated'),
    source(strangerOld, 'FTL demo: says it moved'),
  ],
}, AT, { unlisted: true })));

// ------------------------------------------------------------- write it out

rmSync(OUT, { recursive: true, force: true });
const written = [];
const write = (path, bytes) => {
  const full = join(OUT, path);
  mkdirSync(dirname(full), { recursive: true });
  writeFileSync(full, bytes);
  written.push(path);
};
for (const [dir, pub] of roots) {
  const files = pub.files(AT);
  if (bundleChanges.has(pub)) {
    const { signature: _s, ...bundle } = JSON.parse(files.get('keys.ansybl'));
    files.set('keys.ansybl', json(A.signObject({ ...bundle, ...bundleChanges.get(pub) }, pub.identity)));
  }
  for (const [path, bytes] of files) write(`${dir}/${path}`, bytes);
}
for (const [path, bytes] of extraFiles) write(path, bytes);

// Every root must pass the reference checker, as served from its address.
for (const [dir, pub] of roots) {
  const report = await A.checkFeedRoot(
    async (path) => {
      const full = join(OUT, dir, path);
      return existsSync(full) ? (await import('node:fs')).readFileSync(full) : null;
    },
    { expectedFingerprintHex: hexOf(pub), validate, now: Date.parse(AT) },
  );
  const errors = report.errors ?? [];
  if (errors.length) {
    console.error(`${dir}: ${errors.slice(0, 3).join('; ')}`);
    process.exit(1);
  }
}

const addresses = {
  many: `${many.feedRoot}`,
  moved: `${movedOld.feedRoot}`,
  rotated: `${rotOld.feedRoot}`,
  stranger: `${strangerOld.feedRoot}`,
  list: `${BASE}/${unlistedName}`,
};
writeFileSync(join(OUT, 'addresses.json'), JSON.stringify(addresses, null, 2) + '\n');
console.log(`Wrote ${written.length} files to demo/1.1.`);
for (const [name, url] of Object.entries(addresses)) console.log(`  ${name}: ${url}`);
