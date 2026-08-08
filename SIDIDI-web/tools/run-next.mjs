import { spawn } from "node:child_process";
import { delimiter, dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolsDirectory = dirname(fileURLToPath(import.meta.url));
const projectDirectory = resolve(toolsDirectory, "..");
const nodeModules = join(projectDirectory, "node_modules");
const nextBinary = join(nodeModules, "next", "dist", "bin", "next");
const nextArguments = process.argv.slice(2);

if (nextArguments.length === 0) {
  console.error("Penggunaan: node tools/run-next.mjs <dev|build|start>");
  process.exit(64);
}

const nodePath = [nodeModules, process.env.NODE_PATH]
  .filter(Boolean)
  .join(delimiter);

const child = spawn(process.execPath, [nextBinary, ...nextArguments], {
  cwd: projectDirectory,
  env: {
    ...process.env,
    NODE_PATH: nodePath,
  },
  stdio: "inherit",
});

child.on("error", (error) => {
  console.error("Gagal menjalankan Next.js:", error);
  process.exit(1);
});

child.on("exit", (code) => {
  process.exit(code ?? 1);
});
