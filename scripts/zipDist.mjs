import { readFile, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { zipSync } from "fflate";
import { glob } from "glob";

const files = await glob("**/*", {
  cwd: "dist",
  dot: true,
  nodir: true,
  posix: true,
});

if (files.length === 0) {
  throw new Error("Cannot create dist.zip: dist is empty");
}

const entries = Object.fromEntries(
  await Promise.all(
    files.map(async (file) => [file, await readFile(join("dist", file))])
  )
);

await writeFile("dist.zip", zipSync(entries, { level: 9 }));
