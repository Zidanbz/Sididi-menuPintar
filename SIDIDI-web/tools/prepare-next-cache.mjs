import { execFileSync } from "node:child_process";
import {
  existsSync,
  lstatSync,
  mkdirSync,
  readlinkSync,
  realpathSync,
  symlinkSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolsDirectory = dirname(fileURLToPath(import.meta.url));
const projectDirectory = resolve(toolsDirectory, "..");
const nextDirectory = join(projectDirectory, ".next");
const cacheDirectory =
  process.env.SIDIDI_NEXT_CACHE_DIR || "/private/tmp/sididi-next-cache";

function isExFatProject() {
  if (process.platform !== "darwin") return false;

  try {
    const fileSystemOutput = execFileSync(
      "/bin/df",
      ["-P", projectDirectory],
      { encoding: "utf8" },
    );
    const fileSystemLine = fileSystemOutput.trim().split("\n").at(-1);
    const device = fileSystemLine?.trim().split(/\s+/)[0];
    if (!device) return false;

    const output = execFileSync(
      "/usr/sbin/diskutil",
      ["info", device],
      { encoding: "utf8" },
    );
    return /Type \(Bundle\):\s+exfat/i.test(output);
  } catch {
    return false;
  }
}

function cleanAppleDoubleSources() {
  const sourceDirectories = ["app", "components", "services", "types"];

  for (const directory of sourceDirectories) {
    const sourcePath = join(projectDirectory, directory);
    if (!existsSync(sourcePath)) continue;

    execFileSync("/usr/sbin/dot_clean", ["-m", sourcePath], {
      stdio: "inherit",
    });
  }
}

function backupExistingNextDirectory() {
  const timestamp = new Date().toISOString().replaceAll(/[:.]/g, "-");
  const backupDirectory = `/private/tmp/sididi-next-cache-backup-${timestamp}`;

  execFileSync("/bin/mv", [nextDirectory, backupDirectory], {
    stdio: "inherit",
  });
  console.log(`Cache .next lama dipindahkan ke ${backupDirectory}`);
}

function ensureNextCacheLink() {
  mkdirSync(cacheDirectory, { recursive: true });

  if (existsSync(nextDirectory) || lstatExists(nextDirectory)) {
    const stat = lstatSync(nextDirectory);

    if (stat.isSymbolicLink()) {
      const currentTarget = resolve(projectDirectory, readlinkSync(nextDirectory));
      const expectedTarget = realpathSync(cacheDirectory);

      if (currentTarget !== expectedTarget) {
        throw new Error(
          `.next sudah menjadi symlink ke ${currentTarget}, bukan ${expectedTarget}.`,
        );
      }
      return;
    }

    backupExistingNextDirectory();
  }

  symlinkSync(cacheDirectory, nextDirectory, "dir");
  console.log(`Cache .next diarahkan ke ${cacheDirectory}`);
}

function lstatExists(path) {
  try {
    lstatSync(path);
    return true;
  } catch {
    return false;
  }
}

if (!isExFatProject()) {
  console.log("Filesystem bukan ExFAT; cache Next.js tetap memakai lokasi default.");
  process.exit(0);
}

cleanAppleDoubleSources();
ensureNextCacheLink();
