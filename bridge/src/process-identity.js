// /proc/<pid>/exe may be Android's linker when termux-exec starts a native
// executable. Accept that case only with matching argv AND an executable mapping
// of the expected Node file's exact path, device and inode. A filename alone is
// not ownership evidence. Callers still validate cwd, entry point and start ticks.
export function nodeProcessExecutable({ executable, node, argv = [], maps, nodeStat }) {
  if (executable === node) return true;
  if (
    ![
      '/apex/com.android.runtime/bin/linker64',
      '/apex/com.android.runtime/bin/linker',
      '/system/bin/linker64',
      '/system/bin/linker',
    ].includes(executable)
  )
    return false;
  if (!((argv[0] === node && argv[1] === node) || (argv[0] === executable && argv[1] === node))) return false;
  if (typeof maps !== 'string' || !nodeStat) return false;
  const device = BigInt(nodeStat.dev),
    inode = BigInt(nodeStat.ino);
  const major = ((device >> 8n) & 0xfffn) | ((device >> 32n) & 0xfffff000n);
  const minor = (device & 0xffn) | ((device >> 12n) & 0xffffff00n);
  return maps.split('\n').some((line) => {
    const match = /^\S+\s+([rwxps-]{4})\s+[0-9a-fA-F]+\s+([0-9a-fA-F]+):([0-9a-fA-F]+)\s+([0-9]+)\s+(.+)$/.exec(line);
    return (
      match !== null &&
      match[1][2] === 'x' &&
      match[5] === node &&
      BigInt('0x' + match[2]) === major &&
      BigInt('0x' + match[3]) === minor &&
      BigInt(match[4]) === inode
    );
  });
}
