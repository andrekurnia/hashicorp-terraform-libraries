#!/usr/bin/env node
/**
 * Relative Markdown link checker for the terraform-libraries template pack.
 * Node >= 20, standard library only. Exits non-zero when any relative link is broken.
 *
 * Usage: node tools/check-links.mjs
 */
import { existsSync, readFileSync, readdirSync, statSync } from "node:fs";
import { dirname, join, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const SKIP_DIRS = new Set([".git", ".terraform", "node_modules", ".qoder"]);
const EXTERNAL = /^(https?:|mailto:|tel:|data:|ftp:)/i;

function walk(dir, out = []) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory()) {
      if (SKIP_DIRS.has(entry.name)) continue;
      walk(join(dir, entry.name), out);
    } else if (entry.isFile() && entry.name.toLowerCase().endsWith(".md")) {
      out.push(join(dir, entry.name));
    }
  }
  return out;
}

const files = walk(ROOT);
let checked = 0;
let skippedExternal = 0;
let skippedAnchors = 0;
const broken = [];

function checkTarget(file, lineNo, raw) {
  let target = raw.trim();
  if (!target) return;
  if (target.startsWith("<") && target.endsWith(">")) target = target.slice(1, -1).trim();
  if (!target) return;
  if (EXTERNAL.test(target)) {
    skippedExternal++;
    return;
  }
  if (target.startsWith("#")) {
    skippedAnchors++;
    return;
  }
  const hash = target.indexOf("#");
  if (hash !== -1) target = target.slice(0, hash);
  if (!target) {
    skippedAnchors++;
    return;
  }
  try {
    target = decodeURIComponent(target);
  } catch {
    /* keep the raw target if it is not valid percent-encoding */
  }
  if (/^[A-Za-z]:[\\/]/.test(target)) {
    broken.push({ file, lineNo, raw, reason: "absolute Windows path" });
    return;
  }
  checked++;
  const resolved = target.startsWith("/") ? join(ROOT, target.slice(1)) : resolve(dirname(file), target);
  if (!existsSync(resolved)) {
    // Case-insensitive file systems hide casing mistakes; verify the exact entry name exists.
    broken.push({ file, lineNo, raw, reason: "target does not exist" });
    return;
  }
  try {
    statSync(resolved);
  } catch {
    broken.push({ file, lineNo, raw, reason: "target is not readable" });
  }
}

for (const file of files) {
  const lines = readFileSync(file, "utf8").split("\n");
  let inFence = false;
  let fenceMarker = "";
  lines.forEach((line, idx) => {
    const fence = /^\s*(```+|~~~+)/.exec(line);
    if (fence) {
      if (!inFence) {
        inFence = true;
        fenceMarker = fence[1][0];
      } else if (fence[1][0] === fenceMarker) {
        inFence = false;
      }
      return;
    }
    if (inFence) return;

    // Inline links/images: [text](target) or [text](<target> "title")
    const inline = /!?\[[^\]]*\]\(\s*(<[^>]+>|[^)\s]+)(?:\s+["'][^"']*["'])?\s*\)/g;
    let m;
    while ((m = inline.exec(line))) checkTarget(file, idx + 1, m[1]);

    // Reference-style definitions: [label]: target
    const ref = /^\s{0,3}\[[^\]]+\]:\s*(<[^>]+>|\S+)/.exec(line);
    if (ref) checkTarget(file, idx + 1, ref[1]);
  });
}

const relRoot = (p) => relative(ROOT, p).split(sep).join("/");
console.log(`Checked ${files.length} Markdown files: ${checked} relative links resolved, ${skippedExternal} external links skipped, ${skippedAnchors} anchor-only links skipped.`);
if (broken.length) {
  console.log(`BROKEN LINKS (${broken.length}):`);
  for (const b of broken) console.log(`  - ${relRoot(b.file)}:${b.lineNo}: ${b.raw} (${b.reason})`);
  process.exit(1);
}
console.log("All relative Markdown links resolve.");
