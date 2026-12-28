#!/usr/bin/env node
/**
 * Minimal Markdown lint for the terraform-libraries template pack.
 * Node >= 20, standard library only. Exits non-zero when a rule fails.
 *
 * Rules:
 *   MD-TAB   no tab characters anywhere
 *   MD-TRAIL no trailing whitespace
 *   MD-BLANK no more than one consecutive blank line outside code fences
 *   MD-FENCE every fenced code block opens with a language tag
 *   MD-EOL   file ends with exactly one newline
 *
 * Usage: node tools/lint-markdown.mjs
 */
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const SKIP_DIRS = new Set([".git", ".terraform", "node_modules", ".qoder", "site"]);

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

const files = walk(ROOT).sort();
const findings = [];

function report(file, lineNo, rule, message) {
  findings.push(`${relative(ROOT, file).split(sep).join("/")}:${lineNo}: ${rule} ${message}`);
}

for (const file of files) {
  const text = readFileSync(file, "utf8");
  if (!text.endsWith("\n")) report(file, text.split("\n").length, "MD-EOL", "missing trailing newline");
  if (/\n\n$/.test(text)) report(file, text.split("\n").length - 1, "MD-EOL", "file ends with a blank line");

  const lines = text.split("\n");
  if (lines.length && lines[lines.length - 1] === "") lines.pop();

  let inFence = false;
  let fenceLine = 0;
  let blankRun = 0;

  lines.forEach((line, idx) => {
    const n = idx + 1;
    if (/\t/.test(line)) report(file, n, "MD-TAB", "tab character found; use spaces");
    if (/[ ]+$/.test(line)) report(file, n, "MD-TRAIL", "trailing whitespace");

    const fence = /^\s{0,3}(```+|~~~+)(.*)$/.exec(line);
    if (fence && !inFence) {
      inFence = true;
      fenceLine = n;
      if (!fence[2].trim()) report(file, n, "MD-FENCE", "fenced code block has no language tag (use text, bash, hcl, ...)");
      blankRun = 0;
      return;
    }
    if (fence && inFence) {
      inFence = false;
      blankRun = 0;
      return;
    }
    if (inFence) return;

    if (line.trim() === "") {
      blankRun++;
      if (blankRun > 1) report(file, n, "MD-BLANK", "more than one consecutive blank line");
    } else {
      blankRun = 0;
    }
    void fenceLine;
  });

  if (inFence) report(file, lines.length, "MD-FENCE", "fenced code block is not closed");
}

console.log(`Checked ${files.length} Markdown files.`);
if (findings.length) {
  console.log(`FINDINGS (${findings.length}):`);
  for (const f of findings) console.log(`  - ${f}`);
  process.exit(1);
}
console.log("Markdown lint passed.");
