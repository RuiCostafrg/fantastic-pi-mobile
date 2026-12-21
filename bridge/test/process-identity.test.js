import test from 'node:test';
import assert from 'node:assert/strict';
import { nodeProcessExecutable } from '../src/process-identity.js';

const node = '/data/data/com.termux/files/usr/bin/node';
const linker = '/apex/com.android.runtime/bin/linker64';
const mapping = '1000-2000 r-xp 00001000 fc:0f 223206 /data/data/com.termux/files/usr/bin/node';
const original = {
  executable: linker,
  node,
  argv: [node, node, '--env-file=.env', 'src/server.js'],
  maps: mapping,
  nodeStat: { dev: 0xfc0fn, ino: 223206n },
};

test('native direct Node ownership remains supported without linker evidence', () => {
  assert.equal(nodeProcessExecutable({ executable: node, node }), true);
});
test('Termux linker-backed Node requires matching executable map, device, inode and argv', () => {
  assert.equal(nodeProcessExecutable(original), true);
  assert.equal(nodeProcessExecutable({ ...original, argv: [linker, node, 'src/server.js'] }), true);
});
test('an arbitrary executable cannot borrow matching Node maps or arguments', () => {
  assert.equal(nodeProcessExecutable({ ...original, executable: '/tmp/linker64' }), false);
  assert.equal(nodeProcessExecutable({ ...original, executable: '/usr/bin/python' }), false);
});
test('linker-backed process with missing, foreign or ambiguous executable arguments is rejected', () => {
  for (const argv of [[], [node], ['/tmp/node', node], [node, '/tmp/node'], [linker, '/tmp/node']])
    assert.equal(nodeProcessExecutable({ ...original, argv }), false);
});
test('path text in a map is insufficient without executable permission and exact identity', () => {
  for (const maps of [
    '',
    mapping.replace('r-xp', 'r--p'),
    mapping.replace('223206', '223207'),
    mapping.replace('fc:0f', 'fc:10'),
    mapping + ' (deleted)',
    mapping.replace('/bin/node', '/bin/node-other'),
  ])
    assert.equal(nodeProcessExecutable({ ...original, maps }), false);
});
test('missing stat/mapping evidence rejects linker-backed ownership', () => {
  assert.equal(nodeProcessExecutable({ ...original, nodeStat: undefined }), false);
  assert.equal(nodeProcessExecutable({ ...original, maps: undefined }), false);
});
test('Linux device IDs with large major/minor components are compared without truncation', () => {
  const major = 0xabcden,
    minor = 0x12345n;
  const dev = ((major & 0xfffn) << 8n) | ((major & ~0xfffn) << 32n) | (minor & 0xffn) | ((minor & ~0xffn) << 12n);
  const maps = mapping.replace('fc:0f', major.toString(16) + ':' + minor.toString(16));
  assert.equal(nodeProcessExecutable({ ...original, maps, nodeStat: { dev, ino: 223206n } }), true);
});
