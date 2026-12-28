#!/usr/bin/env node
/**
 * Validator for the terraform-libraries template pack.
 * Node >= 20, standard library only.
 *
 * Usage:
 *   node tools/validate.mjs                # static checks + terraform fmt/validate when the binary exists
 *   node tools/validate.mjs --static-only  # static checks only
 *
 * Environment:
 *   TERRAFORM_BIN  optional explicit path to a terraform binary
 */
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { spawnSync } from "node:child_process";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const ARGS = new Set(process.argv.slice(2));
const STATIC_ONLY = ARGS.has("--static-only");

const PROVIDERS = ["terraform-core", "aws", "azure", "gcp", "kubernetes", "helm", "docker", "cloudflare", "github", "grafana"];
const SKIP_DIRS = new Set([".git", ".terraform", "node_modules", ".qoder"]);
const MODULE_FILES = ["main.tf", "variables.tf", "outputs.tf", "versions.tf", "README.md"];
const EXAMPLE_FILES = ["main.tf", "variables.tf", "outputs.tf", "versions.tf", "terraform.tfvars.example", "README.md"];
const USE_CASE_SECTIONS = [
  "Goal",
  "Architecture",
  "Modules used",
  "Code / files",
  "Run it",
  "Verify",
  "Destroy / cost",
  "Read it",
  "Pitfalls & production hardening",
];
const TIER_MINIMUMS = { common: [15, "C"], mid: [15, "M"], heavy: [10, "H"] };

const errors = [];
const warnings = [];
const err = (msg) => errors.push(msg);
const warn = (msg) => warnings.push(msg);
const rel = (p) => relative(ROOT, p).split(sep).join("/");
const read = (p) => readFileSync(p, "utf8");
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();
const isFile = (p) => existsSync(p) && statSync(p).isFile();

/* ------------------------------------------------------------------ */
/* Minimal HCL scanner: balance check + code-only text for analysis    */
/* ------------------------------------------------------------------ */

function analyzeHcl(src) {
  const issues = [];
  const out = [];
  const brackets = [];
  const modeStack = [];
  let mode = "code";
  let i = 0;
  let line = 1;
  let strLine = 1;
  const n = src.length;
  const push = (s) => out.push(s);

  while (i < n) {
    const c = src[i];
    if (mode === "string") {
      if (c === "\\") {
        i += 2;
        continue;
      }
      if (c === "\n") {
        line++;
        push("\n");
        i++;
        continue;
      }
      if (c === '"') {
        mode = modeStack.pop() || "code";
        i++;
        continue;
      }
      if ((c === "$" || c === "%") && src[i + 1] === "{") {
        modeStack.push("string");
        mode = "code";
        brackets.push({ kind: "interp", line });
        push(" ");
        i += 2;
        continue;
      }
      i++;
      continue;
    }

    if (c === "#" || (c === "/" && src[i + 1] === "/")) {
      while (i < n && src[i] !== "\n") i++;
      continue;
    }
    if (c === "/" && src[i + 1] === "*") {
      const start = line;
      i += 2;
      let closed = false;
      while (i < n) {
        if (src[i] === "\n") {
          line++;
          push("\n");
        }
        if (src[i] === "*" && src[i + 1] === "/") {
          i += 2;
          closed = true;
          break;
        }
        i++;
      }
      if (!closed) issues.push(`unterminated block comment opened on line ${start}`);
      continue;
    }
    if (c === '"') {
      mode = "string";
      modeStack.push("code");
      strLine = line;
      push('""');
      i++;
      continue;
    }
    if (c === "<" && src[i + 1] === "<") {
      const m = /^<<(-?)([A-Za-z_][A-Za-z0-9_]*)/.exec(src.slice(i));
      if (m) {
        const dash = m[1];
        const marker = m[2];
        const start = line;
        i += m[0].length;
        let closed = false;
        while (i < n) {
          let j = src.indexOf("\n", i);
          if (j === -1) j = n;
          const seg = src.slice(i, j);
          line++;
          push("\n");
          i = j + 1;
          if ((dash ? seg.trim() : seg) === marker) {
            closed = true;
            break;
          }
        }
        if (!closed) issues.push(`unterminated heredoc <<${marker} opened on line ${start}`);
        continue;
      }
    }
    if (c === "\n") {
      line++;
      push("\n");
      i++;
      continue;
    }
    if (c === "{" || c === "[" || c === "(") {
      brackets.push({ kind: c, line });
      push(c);
      i++;
      continue;
    }
    if (c === "}" || c === "]" || c === ")") {
      const open = brackets.pop();
      if (!open) {
        issues.push(`unmatched '${c}' on line ${line}`);
        i++;
        continue;
      }
      if (open.kind === "interp") {
        if (c !== "}") issues.push(`expected '}' for interpolation opened on line ${open.line}, found '${c}' on line ${line}`);
        mode = modeStack.pop() || "code";
      } else {
        const expected = { "{": "}", "[": "]", "(": ")" }[open.kind];
        if (c !== expected) issues.push(`mismatched '${open.kind}' (line ${open.line}) closed by '${c}' (line ${line})`);
      }
      push(" ");
      i++;
      continue;
    }
    push(c);
    i++;
  }
  if (mode !== "code") issues.push(`unterminated string starting on line ${strLine}`);
  for (const b of brackets) issues.push(`unclosed '${b.kind}' opened on line ${b.line}`);
  return { code: out.join(""), issues };
}

function findMatchingBrace(src, openIdx) {
  let i = openIdx;
  let depth = 0;
  const n = src.length;
  let inString = false;
  while (i < n) {
    const c = src[i];
    if (inString) {
      if (c === "\\") {
        i += 2;
        continue;
      }
      if (c === '"') inString = false;
      i++;
      continue;
    }
    if (c === "#" || (c === "/" && src[i + 1] === "/")) {
      while (i < n && src[i] !== "\n") i++;
      continue;
    }
    if (c === "/" && src[i + 1] === "*") {
      const e = src.indexOf("*/", i + 2);
      if (e === -1) return -1;
      i = e + 2;
      continue;
    }
    if (c === '"') {
      inString = true;
      i++;
      continue;
    }
    if (c === "{") depth++;
    else if (c === "}") {
      depth--;
      if (depth === 0) return i;
    }
    i++;
  }
  return -1;
}

function findBlocks(src, keyword) {
  const blocks = [];
  const re = new RegExp(`^[ \\t]*${keyword}\\s+"([^"]+)"\\s*\\{`, "gm");
  let m;
  while ((m = re.exec(src))) {
    const openIdx = src.indexOf("{", m.index + m[0].length - 1);
    const line = src.slice(0, m.index).split("\n").length;
    const end = findMatchingBrace(src, openIdx);
    if (end === -1) {
      blocks.push({ name: m[1], line, body: "", broken: true });
      continue;
    }
    blocks.push({ name: m[1], line, body: src.slice(openIdx + 1, end) });
    re.lastIndex = end + 1;
  }
  return blocks;
}

function findAttrStrings(src, attr) {
  const re = new RegExp(`^[ \\t]*${attr}\\s*=\\s*"([^"]*)"`, "gm");
  const out = [];
  let m;
  while ((m = re.exec(src))) out.push(m[1]);
  return out;
}

/* ------------------------------------------------------------------ */
/* Secret + hygiene scanning                                           */
/* ------------------------------------------------------------------ */

const SECRET_PATTERNS = [
  [/AKIA[0-9A-Z]{16}/, "AWS access key id"],
  [/ASIA[0-9A-Z]{16}/, "AWS temporary access key id"],
  [/-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----/, "private key block"],
  [/\bgh[pousr]_[A-Za-z0-9]{20,}/, "GitHub token"],
  [/\bgithub_pat_[A-Za-z0-9_]{20,}/, "GitHub fine-grained token"],
  [/\bxox[abprs]-[A-Za-z0-9-]{10,}/, "Slack token"],
  [/\bAIza[0-9A-Za-z_-]{35}\b/, "Google API key"],
  [/\bsk-[A-Za-z0-9]{20,}/, "API secret key"],
];
const SENSITIVE_WORD = /^(password|passwd|pwd|secret|secret_key|token|api_key|apikey|api_token|access_key|private_key|client_secret)$/i;
const PLACEHOLDER = /^(changeme|change-me|change_me|replace-me|replace_me|placeholder|example|dummy|not-a-real-value|<[^>]+>|x{4,})$/i;
const TODO_RE = /\b(TODO|FIXME|TBD)\b/;

function scanSecrets(label, text) {
  text.split("\n").forEach((ln, idx) => {
    const at = `${label}:${idx + 1}`;
    for (const [re, what] of SECRET_PATTERNS) {
      if (re.test(ln)) err(`${at}: possible ${what} literal`);
    }
    const am = /^\s*([A-Za-z0-9_]+)\s*=\s*"([^"]+)"/.exec(ln);
    if (am && SENSITIVE_WORD.test(am[1])) {
      const val = am[2];
      const dynamic = val.includes("${") || val.includes("%{");
      if (!dynamic && !PLACEHOLDER.test(val)) {
        err(`${at}: literal value for sensitive attribute "${am[1]}" (use a variable or a placeholder such as "changeme")`);
      }
    }
    const bm = /"([A-Za-z0-9+/]{40,}={0,2})"/.exec(ln);
    if (bm && !bm[1].includes("${")) err(`${at}: possible base64 blob literal`);
  });
}

function scanCommon(label, text) {
  if (/\t/.test(text)) err(`${label}: contains tab characters`);
  text.split("\n").forEach((ln, idx) => {
    const m = TODO_RE.exec(ln);
    if (m) err(`${label}:${idx + 1}: placeholder marker "${m[1]}" found`);
  });
}

/* ------------------------------------------------------------------ */
/* Discovery                                                           */
/* ------------------------------------------------------------------ */

const providerDirs = [];
for (const p of PROVIDERS) {
  const dir = join(ROOT, p);
  if (!isDir(dir)) {
    err(`${p}/: provider folder is missing`);
    continue;
  }
  providerDirs.push(dir);
  if (!isFile(join(dir, "README.md"))) err(`${p}/README.md: missing provider README`);
  if (!isDir(join(dir, "modules"))) err(`${p}/modules/: missing`);
  if (!isDir(join(dir, "examples"))) err(`${p}/examples/: missing`);
  if (!isFile(join(dir, "backend.tf.example"))) err(`${p}/backend.tf.example: missing remote state example`);
}

const moduleDirs = [];
const exampleDirs = [];
const tierCounts = {};

for (const pdir of providerDirs) {
  const provider = rel(pdir);
  const modsDir = join(pdir, "modules");
  const exsDir = join(pdir, "examples");
  let moduleCount = 0;
  if (isDir(modsDir)) {
    for (const entry of readdirSync(modsDir, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      moduleCount++;
      const mdir = join(modsDir, entry.name);
      moduleDirs.push({ provider, name: entry.name, dir: mdir });
      const mex = join(mdir, "examples");
      if (!isDir(mex)) {
        err(`${rel(mdir)}: missing examples/ directory`);
        continue;
      }
      const subdirs = readdirSync(mex, { withFileTypes: true }).filter((e) => e.isDirectory());
      if (!subdirs.length) err(`${rel(mdir)}: examples/ has no runnable example`);
      if (!subdirs.some((e) => e.name === "basic")) err(`${rel(mdir)}: missing examples/basic/`);
      for (const sd of subdirs) {
        exampleDirs.push({ provider, module: entry.name, name: sd.name, dir: join(mex, sd.name) });
      }
    }
    if (!moduleCount) err(`${provider}/modules/: no modules found`);
  }
  if (isDir(exsDir)) {
    const subdirs = readdirSync(exsDir, { withFileTypes: true }).filter((e) => e.isDirectory());
    if (!subdirs.length) err(`${provider}/examples/: no examples found`);
    for (const sd of subdirs) {
      exampleDirs.push({ provider, module: null, name: sd.name, dir: join(exsDir, sd.name) });
    }
  }
}

/* ------------------------------------------------------------------ */
/* Per-root checks (module root or example root)                       */
/* ------------------------------------------------------------------ */

function analyzeRoot(dir) {
  const files = readdirSync(dir, { withFileTypes: true })
    .filter((e) => e.isFile())
    .map((e) => e.name);
  const tfNames = files.filter((f) => f.endsWith(".tf")).sort();
  const info = {
    tfNames,
    declarations: [],
    refs: new Set(),
    outputs: [],
    modules: [],
    codeByFile: {},
    rawByFile: {},
  };
  for (const f of tfNames) {
    const full = join(dir, f);
    const label = rel(full);
    const text = read(full);
    info.rawByFile[f] = text;
    scanCommon(label, text);
    const { code, issues } = analyzeHcl(text);
    for (const iss of issues) err(`${label}: ${iss}`);
    info.codeByFile[f] = code;
    const re = /\bvar\.([A-Za-z_][A-Za-z0-9_-]*)/g;
    let m;
    while ((m = re.exec(code))) info.refs.add(m[1]);
    if (f === "variables.tf") info.declarations.push(...findBlocks(text, "variable"));
    if (f === "outputs.tf") info.outputs.push(...findBlocks(text, "output"));
    for (const mb of findBlocks(text, "module")) {
      const src = findAttrStrings(mb.body, "source")[0];
      info.modules.push({ name: mb.name, source: src });
    }
  }
  return info;
}

function checkRoot(dir) {
  const label = rel(dir);
  const info = analyzeRoot(dir);

  const declared = new Map(info.declarations.map((v) => [v.name, v]));
  for (const v of info.declarations) {
    if (v.broken) {
      err(`${label}/variables.tf: variable "${v.name}" block does not close`);
      continue;
    }
    if (!/\btype\s*=/.test(v.body)) err(`${label}/variables.tf: variable "${v.name}" has no explicit type`);
    const dm = /\bdescription\s*=\s*(?:"([^"]*)"|<<-?[A-Za-z_][A-Za-z0-9_]*)/.exec(v.body);
    if (!dm) err(`${label}/variables.tf: variable "${v.name}" has no description`);
    else if (dm[1] !== undefined && dm[1].trim() === "") err(`${label}/variables.tf: variable "${v.name}" has an empty description`);
  }
  for (const ref of info.refs) {
    if (!declared.has(ref)) err(`${label}: var.${ref} is used but not declared in variables.tf`);
  }
  for (const name of declared.keys()) {
    if (!info.refs.has(name)) warn(`${label}: variable "${name}" is declared but never referenced`);
  }

  for (const o of info.outputs) {
    if (o.broken) {
      err(`${label}/outputs.tf: output "${o.name}" block does not close`);
      continue;
    }
    if (!/\bvalue\s*=\s*\S/.test(o.body)) err(`${label}/outputs.tf: output "${o.name}" has no value expression`);
    const dm = /\bdescription\s*=\s*(?:"([^"]*)"|<<-?[A-Za-z_][A-Za-z0-9_]*)/.exec(o.body);
    if (!dm) warn(`${label}/outputs.tf: output "${o.name}" has no description`);
  }

  for (const mb of info.modules) {
    if (!mb.source) {
      err(`${label}: module "${mb.name}" has no source`);
      continue;
    }
    if (mb.source.startsWith("./") || mb.source.startsWith("../")) {
      const target = resolve(dir, mb.source);
      if (!isDir(target)) err(`${label}: module "${mb.name}" source "${mb.source}" does not resolve to a directory`);
    }
  }

  const versionsPath = join(dir, "versions.tf");
  if (isFile(versionsPath)) {
    const vt = read(versionsPath);
    if (!/required_version\s*=\s*"[^"]*>=\s*1\.5/.test(vt)) err(`${label}/versions.tf: required_version must be ">= 1.5" or stricter`);
    const allCode = Object.values(info.codeByFile).join("\n");
    // analyzeHcl replaces string literals with "", so provider detection needs raw text.
    const rawNoComments = Object.values(info.rawByFile)
      .map((t) => t.replace(/^\s*(?:#|\/\/).*$/gm, ""))
      .join("\n");
    const usesProvider =
      /^\s*provider\s+"/m.test(rawNoComments) ||
      /^\s*data\s+"/m.test(rawNoComments) ||
      /^\s*resource\s+"(?!terraform_data")/m.test(rawNoComments) ||
      (isFile(join(dir, "main.tf")) && /\b(kubernetes|helm|docker|grafana|cloudflare|github)_[a-z]/.test(allCode));
    if (usesProvider) {
      if (!/required_providers\s*\{/.test(vt)) err(`${label}/versions.tf: required_providers block is missing`);
      if (!/~>/.test(vt)) err(`${label}/versions.tf: provider version constraints must be pinned with "~>"`);
    }
  }

  for (const f of Object.keys(info.rawByFile)) scanSecrets(`${label}/${f}`, info.rawByFile[f]);
  const testsDir = join(dir, "tests");
  if (isDir(testsDir)) {
    for (const f of readdirSync(testsDir).filter((x) => x.endsWith(".tftest.hcl")).sort()) {
      const t = read(join(testsDir, f));
      scanCommon(`${label}/tests/${f}`, t);
      scanSecrets(`${label}/tests/${f}`, t);
    }
  }
  return info;
}

/* ---- modules ---- */

const rootInfos = new Map();

for (const mod of moduleDirs) {
  const label = rel(mod.dir);
  for (const f of MODULE_FILES) {
    if (!isFile(join(mod.dir, f))) err(`${label}: missing ${f}`);
  }
  if (!isFile(join(mod.dir, "variables.tf")) || !isFile(join(mod.dir, "outputs.tf"))) continue;
  const info = checkRoot(mod.dir);
  rootInfos.set(mod.dir, { kind: "module", info, mod });

  const readmePath = join(mod.dir, "README.md");
  if (isFile(readmePath)) {
    const rd = read(readmePath);
    scanCommon(`${label}/README.md`, rd);
    if (!/##\s+What it creates/i.test(rd)) err(`${label}/README.md: missing "## What it creates" section`);
    if (!/##\s+Inputs/i.test(rd)) err(`${label}/README.md: missing "## Inputs" section`);
    if (!/##\s+Outputs/i.test(rd)) err(`${label}/README.md: missing "## Outputs" section`);
    if (!/cost/i.test(rd)) err(`${label}/README.md: missing cost/cleanup note`);
    if (!/examples\/basic/.test(rd)) err(`${label}/README.md: missing link to examples/basic`);
    for (const v of info.declarations) {
      if (!rd.includes(v.name)) err(`${label}/README.md: input "${v.name}" is not documented in the Inputs table`);
    }
    for (const o of info.outputs) {
      if (!rd.includes(o.name)) err(`${label}/README.md: output "${o.name}" is not documented in the Outputs table`);
    }
  }
}

/* ---- examples ---- */

for (const ex of exampleDirs) {
  const label = rel(ex.dir);
  for (const f of EXAMPLE_FILES) {
    if (!isFile(join(ex.dir, f))) err(`${label}: missing ${f}`);
  }
  if (!isFile(join(ex.dir, "main.tf")) || !isFile(join(ex.dir, "versions.tf"))) continue;
  const info = checkRoot(ex.dir);
  rootInfos.set(ex.dir, { kind: "example", info, ex });

  const readmePath = join(ex.dir, "README.md");
  if (isFile(readmePath)) {
    const rd = read(readmePath);
    scanCommon(`${label}/README.md`, rd);
    for (const step of ["terraform init", "terraform plan", "terraform apply", "terraform destroy"]) {
      if (!rd.includes(step)) err(`${label}/README.md: missing "${step}" step`);
    }
    for (const o of info.outputs) {
      if (!new RegExp(`\\b${o.name}\\b`).test(rd)) err(`${label}/README.md: output "${o.name}" is not listed among expected outputs`);
    }
  }

  const tfvarsPath = join(ex.dir, "terraform.tfvars.example");
  if (isFile(tfvarsPath)) {
    const tv = read(tfvarsPath);
    scanCommon(`${label}/terraform.tfvars.example`, tv);
    scanSecrets(`${label}/terraform.tfvars.example`, tv);
    const declared = new Set(info.declarations.map((v) => v.name));
    const assigned = tv
      .split("\n")
      .map((l) => /^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=/.exec(l))
      .filter(Boolean)
      .map((m) => m[1]);
    if (!assigned.length) warn(`${label}/terraform.tfvars.example: no sample assignments`);
    for (const key of assigned) {
      if (!declared.has(key)) err(`${label}/terraform.tfvars.example: "${key}" is not a declared variable`);
    }
    for (const name of declared) {
      if (!assigned.includes(name)) warn(`${label}/terraform.tfvars.example: variable "${name}" has no sample value`);
    }
  }
}

/* ---- module outputs must be consumed by the module's basic example ---- */

for (const mod of moduleDirs) {
  const basicDir = join(mod.dir, "examples", "basic");
  const info = rootInfos.get(mod.dir);
  if (!info || !isDir(basicDir)) continue;
  const basicTf = readdirSync(basicDir)
    .filter((f) => f.endsWith(".tf"))
    .map((f) => read(join(basicDir, f)))
    .join("\n");
  for (const o of info.info.outputs) {
    if (o.broken) continue;
    const re = new RegExp(`\\.${o.name}\\b`);
    if (!re.test(basicTf)) err(`${rel(mod.dir)}: output "${o.name}" is never referenced by examples/basic`);
  }
}

/* ------------------------------------------------------------------ */
/* Use cases                                                           */
/* ------------------------------------------------------------------ */

const ucRoot = join(ROOT, "use-cases");
let ucCount = 0;
if (!isFile(join(ucRoot, "README.md"))) {
  err("use-cases/README.md: missing index");
} else {
  scanCommon("use-cases/README.md", read(join(ucRoot, "README.md")));
}
const ucIndex = isFile(join(ucRoot, "README.md")) ? read(join(ucRoot, "README.md")) : "";

const escapeRe = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

for (const [tier, [min, letter]] of Object.entries(TIER_MINIMUMS)) {
  const tdir = join(ucRoot, tier);
  if (!isDir(tdir)) {
    err(`use-cases/${tier}/: missing`);
    continue;
  }
  const files = readdirSync(tdir)
    .filter((f) => f.endsWith(".md") && f.toLowerCase() !== "readme.md")
    .sort();
  tierCounts[tier] = files.length;
  ucCount += files.length;
  if (files.length < min) err(`use-cases/${tier}/: expected at least ${min} use cases, found ${files.length}`);

  for (const f of files) {
    const label = `use-cases/${tier}/${f}`;
    if (!new RegExp(`^${letter}\\d+\\.\\d+-[a-z0-9-]+\\.md$`).test(f)) {
      err(`${label}: file name must look like ${letter}1.1-kebab-case.md`);
    }
    if (!ucIndex.includes(`${tier}/${f}`)) err(`${label}: not indexed in use-cases/README.md`);
    const text = read(join(tdir, f));
    scanCommon(label, text);

    const heads = [...text.matchAll(/^##\s+(.+?)\s*$/gm)].map((m) => ({ title: m[1], start: m.index, bodyStart: m.index + m[0].length }));
    const titles = heads.map((h) => h.title);
    let lastPos = -1;
    let orderOk = true;
    for (const section of USE_CASE_SECTIONS) {
      const pos = titles.indexOf(section);
      if (pos === -1) {
        err(`${label}: missing "## ${section}" section`);
        orderOk = false;
        continue;
      }
      if (pos < lastPos) orderOk = false;
      lastPos = pos;
      const h = heads[pos];
      const end = pos + 1 < heads.length ? heads[pos + 1].start : text.length;
      const body = text.slice(h.bodyStart, end).trim();
      if (body.length < 20) err(`${label}: section "## ${section}" is empty or a stub`);
    }
    if (!orderOk) err(`${label}: sections are not in the documented order (${USE_CASE_SECTIONS.join(" -> ")})`);
  }
}

/* ------------------------------------------------------------------ */
/* Root repository files                                               */
/* ------------------------------------------------------------------ */

for (const f of ["LICENSE", ".gitignore", "README.md", ".github/workflows/terraform.yml", "Makefile"]) {
  if (!isFile(join(ROOT, f))) err(`${f}: missing at repository root`);
}

/* ------------------------------------------------------------------ */
/* Static summary                                                      */
/* ------------------------------------------------------------------ */

console.log("== Static checks ==");
if (warnings.length) {
  console.log(`WARNINGS (${warnings.length}):`);
  for (const w of warnings) console.log(`  - ${w}`);
}
if (errors.length) {
  console.log(`ERRORS (${errors.length}):`);
  for (const e of errors) console.log(`  - ${e}`);
}
console.log(
  `Inventory: ${providerDirs.length} provider folders, ${moduleDirs.length} modules, ${exampleDirs.length} example roots, ` +
    `${ucCount} use cases (common ${tierCounts.common ?? 0}, mid ${tierCounts.mid ?? 0}, heavy ${tierCounts.heavy ?? 0})`
);
console.log(`Static checks: ${errors.length ? "FAILED" : "passed"} (${errors.length} errors, ${warnings.length} warnings)`);

/* ------------------------------------------------------------------ */
/* terraform fmt + validate (only when the binary exists)              */
/* ------------------------------------------------------------------ */

function tail(text, lines) {
  return text.trim().split("\n").slice(-lines).join("\n");
}

function findTerraform() {
  const candidates = [process.env.TERRAFORM_BIN, "terraform", process.platform === "win32" ? "terraform.exe" : null].filter(Boolean);
  for (const bin of candidates) {
    const r = spawnSync(bin, ["version"], { encoding: "utf8" });
    if (r.status === 0) return bin;
  }
  return null;
}

console.log("");
console.log("== Terraform checks ==");
if (STATIC_ONLY) {
  console.log("SKIPPED: --static-only was passed, so `terraform fmt` and `terraform validate` did NOT run.");
} else {
  const tf = findTerraform();
  if (!tf) {
    console.log("SKIPPED: terraform binary was not found (PATH or TERRAFORM_BIN). `terraform fmt` and `terraform validate` did NOT run.");
  } else {
    const version = spawnSync(tf, ["version"], { encoding: "utf8" }).stdout.split("\n")[0];
    console.log(`Using ${tf} (${version})`);
    const fmt = spawnSync(tf, ["fmt", "-check", "-recursive", "-diff", "-no-color"], { cwd: ROOT, encoding: "utf8" });
    if (fmt.status !== 0) {
      err(`terraform fmt -check failed:\n${tail((fmt.stdout || "") + (fmt.stderr || ""), 40)}`);
      console.log("fmt -check -recursive: FAILED");
    } else {
      console.log("fmt -check -recursive: OK");
    }

    const tmp = mkdtempSync(join(tmpdir(), "tf-validate-"));
    const roots = [...moduleDirs.map((m) => m.dir), ...exampleDirs.map((e) => e.dir)];
    const suites = roots.filter((dir) => isDir(join(dir, "tests")) && readdirSync(join(dir, "tests")).some((f) => f.endsWith(".tftest.hcl")));
    let okCount = 0;
    let testOk = 0;
    let testRuns = 0;
    try {
      for (const dir of roots) {
        const label = rel(dir);
        const dataDir = join(tmp, label.replace(/[^A-Za-z0-9._-]/g, "_"));
        mkdirSync(dataDir, { recursive: true });
        const lockPath = join(dir, ".terraform.lock.hcl");
        const lockExisted = existsSync(lockPath);
        const env = {
          ...process.env,
          TF_DATA_DIR: dataDir,
          TF_IN_AUTOMATION: "1",
          TF_INPUT: "0",
          CHECKPOINT_DISABLE: "1",
        };
        const init = spawnSync(tf, ["init", "-backend=false", "-input=false", "-no-color"], { cwd: dir, env, encoding: "utf8" });
        let failed = false;
        if (init.status !== 0) {
          err(`${label}: terraform init -backend=false failed:\n${tail((init.stdout || "") + (init.stderr || ""), 12)}`);
          failed = true;
        } else {
          const val = spawnSync(tf, ["validate", "-no-color"], { cwd: dir, env, encoding: "utf8" });
          if (val.status !== 0) {
            err(`${label}: terraform validate failed:\n${tail((val.stdout || "") + (val.stderr || ""), 12)}`);
            failed = true;
          } else if (suites.includes(dir)) {
            const tst = spawnSync(tf, ["test", "-no-color"], { cwd: dir, env, encoding: "utf8" });
            const out = (tst.stdout || "") + (tst.stderr || "");
            const tailLines = tail(out, 20);
            if (tst.status !== 0) {
              err(`${label}: terraform test failed:\n${tailLines}`);
              failed = true;
            } else {
              testOk++;
              testRuns += (out.match(/^\s+run ".*"\.\.\. pass$/gm) || []).length;
            }
          }
        }
        if (!lockExisted && existsSync(lockPath)) rmSync(lockPath, { force: true });
        if (!failed) okCount++;
        console.log(`[tf] ${failed ? "FAIL" : "ok  "} ${label}`);
      }
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
    console.log(`terraform validate: ${okCount}/${roots.length} roots passed`);
    if (suites.length) console.log(`terraform test: ${testOk}/${suites.length} suites passed (${testRuns} run blocks)`);
  }
}

/* ------------------------------------------------------------------ */
/* Final verdict                                                       */
/* ------------------------------------------------------------------ */

console.log("");
if (errors.length) {
  console.log(`FAILED with ${errors.length} error(s):`);
  for (const e of errors) console.log(`  - ${e}`);
  process.exit(1);
}
console.log(`PASSED (${warnings.length} warning(s))`);
