#!/usr/bin/env node
/**
 * Static documentation site generator for the terraform-libraries template pack.
 * Node >= 20, standard library only. No external assets, no network access.
 *
 * - Walks every Markdown file in the repository (excluding .git, node_modules, site, .github).
 * - Writes HTML under site/: README.md becomes index.html, other files keep their name with .html.
 * - Rewrites relative .md links to .html and relative non-Markdown links to GitHub blob URLs.
 * - Generates a listing index.html for directories that have Markdown files but no README.md.
 * - Verifies that every internal href in the generated site resolves to a generated file.
 *
 * Usage: node tools/build-site.mjs [--out <dir>]
 */
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, join, posix, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const SKIP_DIRS = new Set([".git", ".terraform", "node_modules", ".qoder", "site", ".github"]);
const REPO_URL = "https://github.com/andrekurnia/hashicorp-terraform-libraries";
const REPO_BRANCH = "main";

const argv = process.argv.slice(2);
let outDir = join(ROOT, "site");
const outIdx = argv.indexOf("--out");
if (outIdx !== -1 && argv[outIdx + 1]) outDir = resolve(argv[outIdx + 1]);

const toPosix = (p) => p.split(sep).join("/");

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

const mdFiles = walk(ROOT).sort();

/** Map a repo-relative Markdown path to its site-relative HTML path. */
function sitePathFor(relPath) {
  if (/readme\.md$/i.test(relPath)) return relPath.replace(/readme\.md$/i, "index.html");
  return relPath.replace(/\.md$/i, ".html");
}

const sitePathBySource = new Map();
for (const file of mdFiles) {
  const relPath = toPosix(relative(ROOT, file));
  sitePathBySource.set(relPath, sitePathFor(relPath));
}

/** Directories (repo-relative posix, "" for root) that contain Markdown files directly. */
const dirsWithMd = new Set();
for (const relPath of sitePathBySource.keys()) {
  dirsWithMd.add(posix.dirname(relPath) === "." ? "" : posix.dirname(relPath));
}

/** Directories without a README.md need a generated listing page. */
function hasReadme(dirRel) {
  const prefix = dirRel ? `${dirRel}/` : "";
  for (const relPath of sitePathBySource.keys()) {
    if (relPath.startsWith(prefix) && !relPath.slice(prefix.length).includes("/") && /readme\.md$/i.test(relPath)) return true;
  }
  return false;
}

const listingDirs = [...dirsWithMd].filter((d) => !hasReadme(d));
/** Every directory that will have an index.html in the site. */
const indexDirs = new Set();
for (const relPath of sitePathBySource.values()) {
  if (relPath === "index.html") indexDirs.add("");
  else if (relPath.endsWith("/index.html")) indexDirs.add(relPath.slice(0, -"/index.html".length));
}
for (const d of listingDirs) indexDirs.add(d);

/* ------------------------------------------------------------------ */
/* Markdown to HTML                                                    */
/* ------------------------------------------------------------------ */

function escapeHtml(s) {
  return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function slugify(text) {
  return text
    .toLowerCase()
    .replace(/`/g, "")
    .replace(/\[([^\]]+)\]\([^)]*\)/g, "$1")
    .replace(/[^a-z0-9\s-]/g, "")
    .trim()
    .replace(/\s+/g, "-");
}

function resolveRepoPath(srcRel, target) {
  let t = target.trim();
  try {
    t = decodeURIComponent(t);
  } catch {
    /* keep raw */
  }
  if (t.startsWith("/")) return posix.normalize(t.slice(1));
  const dir = posix.dirname(srcRel);
  return posix.normalize(dir === "." ? t : posix.join(dir, t));
}

/** Rewrite one href from a source Markdown file to a URL valid in the generated site. */
function rewriteHref(rawHref, srcRel, outRel) {
  const href = rawHref.trim().replace(/^<|>$/g, "");
  if (/^(https?:|mailto:|tel:|data:|ftp:)/i.test(href)) return href;
  if (href.startsWith("#") || href === "") return href;
  const hashIdx = href.indexOf("#");
  const fragment = hashIdx === -1 ? "" : href.slice(hashIdx);
  const pathPart = hashIdx === -1 ? href : href.slice(0, hashIdx);
  if (!pathPart) return fragment;

  const repoPath = resolveRepoPath(srcRel, pathPart);
  const fsPath = join(ROOT, repoPath);
  const fromDir = posix.dirname(outRel);
  const relUrl = (targetSitePath) => {
    let r = posix.relative(fromDir === "." ? "" : fromDir, targetSitePath);
    if (!r.startsWith(".")) r = `./${r}`;
    return r + fragment;
  };

  if (existsSync(fsPath) && statSync(fsPath).isDirectory()) {
    const dirRel = repoPath === "." ? "" : repoPath;
    const indexRel = dirRel ? `${dirRel}/index.html` : "index.html";
    if (indexDirs.has(dirRel)) return relUrl(indexRel);
    return `${REPO_URL}/tree/${REPO_BRANCH}/${repoPath}${fragment}`;
  }
  if (/\.md$/i.test(repoPath) && sitePathBySource.has(repoPath)) {
    return relUrl(sitePathBySource.get(repoPath));
  }
  return `${REPO_URL}/blob/${REPO_BRANCH}/${repoPath}${fragment}`;
}

function renderInline(text, ctx) {
  const codes = [];
  let s = text.replace(/`([^`]+)`/g, (_, code) => {
    const token = `\u0000C${codes.length}\u0000`;
    codes.push(`<code>${escapeHtml(code)}</code>`);
    return token;
  });

  // Links and images: [text](href "title") or ![alt](src)
  s = s.replace(/!?\[([^\]]*)\]\(\s*(<[^>]+>|[^)\s]+)(?:\s+["'][^"']*["'])?\s*\)/g, (_, label, href) => {
    const raw = href.trim().replace(/^<|>$/g, "");
    const url = rewriteHref(raw, ctx.srcRel, ctx.outRel);
    const inner = label === "" ? escapeHtml(raw) : renderEmphasis(escapeHtml(label));
    return `<a href="${escapeHtml(url)}">${inner}</a>`;
  });

  s = renderEmphasis(s);
  s = s.replace(/\u0000C(\d+)\u0000/g, (_, i) => codes[Number(i)]);
  return s;
}

function renderEmphasis(escaped) {
  return escaped
    .replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")
    .replace(/(^|[^*])\*([^*\n]+)\*/g, "$1<em>$2</em>");
}

const LIST_RE = /^(\s*)([-*+]|\d+\.)\s+(.*)$/;
const TABLE_SEP_RE = /^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/;

function splitTableRow(line) {
  let s = line.trim();
  if (s.startsWith("|")) s = s.slice(1);
  if (s.endsWith("|")) s = s.slice(0, -1);
  return s.split(/(?<!\\)\|/).map((c) => c.replace(/\\\|/g, "|").trim());
}

function renderMarkdown(srcText, ctx) {
  const lines = srcText.replace(/\r\n?/g, "\n").split("\n");
  const out = [];
  const usedIds = new Map();
  let i = 0;

  const uniqueId = (slug) => {
    const count = usedIds.get(slug) || 0;
    usedIds.set(slug, count + 1);
    return count === 0 ? slug : `${slug}-${count}`;
  };

  let paragraph = [];
  const flushParagraph = () => {
    if (paragraph.length) {
      out.push(`<p>${renderInline(paragraph.join(" "), ctx)}</p>`);
      paragraph = [];
    }
  };

  while (i < lines.length) {
    const line = lines[i];

    const fence = /^(\s{0,3})(```+|~~~+)\s*([A-Za-z0-9_+-]*)\s*$/.exec(line);
    if (fence) {
      flushParagraph();
      const marker = fence[2][0];
      const lang = fence[3] || "text";
      const buf = [];
      i++;
      while (i < lines.length && !new RegExp(`^\\s{0,3}${marker}{3,}\\s*$`).test(lines[i])) {
        buf.push(lines[i]);
        i++;
      }
      i++;
      out.push(`<pre><code class="language-${escapeHtml(lang)}">${escapeHtml(buf.join("\n"))}</code></pre>`);
      continue;
    }

    const heading = /^(#{1,6})\s+(.*?)\s*#*\s*$/.exec(line);
    if (heading) {
      flushParagraph();
      const level = heading[1].length;
      const id = uniqueId(slugify(heading[2]));
      out.push(`<h${level} id="${id}">${renderInline(heading[2], ctx)}</h${level}>`);
      i++;
      continue;
    }

    if (/^\s{0,3}([-*_])(\s*\1){2,}\s*$/.test(line)) {
      flushParagraph();
      out.push("<hr>");
      i++;
      continue;
    }

    if (/^\s{0,3}>/.test(line)) {
      flushParagraph();
      const buf = [];
      while (i < lines.length && /^\s{0,3}>/.test(lines[i])) {
        buf.push(lines[i].replace(/^\s{0,3}>\s?/, ""));
        i++;
      }
      out.push(`<blockquote>${renderMarkdown(buf.join("\n"), ctx)}</blockquote>`);
      continue;
    }

    if (line.includes("|") && i + 1 < lines.length && TABLE_SEP_RE.test(lines[i + 1])) {
      flushParagraph();
      const header = splitTableRow(line);
      const aligns = splitTableRow(lines[i + 1]).map((c) => (c.endsWith(":") ? "right" : c.startsWith(":") ? "left" : ""));
      i += 2;
      const rows = [];
      while (i < lines.length && lines[i].includes("|") && lines[i].trim() !== "") {
        rows.push(splitTableRow(lines[i]));
        i++;
      }
      const th = header.map((c, idx) => `<th${aligns[idx] ? ` style="text-align:${aligns[idx]}"` : ""}>${renderInline(c, ctx)}</th>`).join("");
      const trs = rows
        .map((r) => `<tr>${header.map((_, idx) => `<td${aligns[idx] ? ` style="text-align:${aligns[idx]}"` : ""}>${renderInline(r[idx] ?? "", ctx)}</td>`).join("")}</tr>`)
        .join("\n");
      out.push(`<div class="table-wrap"><table><thead><tr>${th}</tr></thead><tbody>\n${trs}\n</tbody></table></div>`);
      continue;
    }

    if (LIST_RE.test(line)) {
      flushParagraph();
      const stack = [];
      const openList = (indent, ordered) => {
        stack.push({ indent, ordered });
        out.push(ordered ? "<ol>" : "<ul>");
      };
      const closeTo = (indent) => {
        while (stack.length && indent < stack[stack.length - 1].indent) {
          out.push(stack.pop().ordered ? "</ol>" : "</ul>");
        }
      };
      openList(LIST_RE.exec(line)[1].length, /^\d+\./.test(LIST_RE.exec(line)[2]));
      while (i < lines.length) {
        const m = LIST_RE.exec(lines[i]);
        if (!m) break;
        const indent = m[1].length;
        const ordered = /^\d+\./.test(m[2]);
        if (indent > stack[stack.length - 1].indent) {
          openList(indent, ordered);
        } else {
          closeTo(indent);
          if (stack.length === 0) {
            openList(indent, ordered);
          } else if (stack[stack.length - 1].ordered !== ordered || stack[stack.length - 1].indent !== indent) {
            out.push(stack.pop().ordered ? "</ol>" : "</ul>");
            openList(indent, ordered);
          }
        }
        let content = m[3];
        i++;
        while (i < lines.length && lines[i].trim() !== "" && !LIST_RE.test(lines[i]) && /^\s{2,}\S/.test(lines[i])) {
          content += ` ${lines[i].trim()}`;
          i++;
        }
        out.push(`<li>${renderInline(content, ctx)}</li>`);
      }
      while (stack.length) out.push(stack.pop().ordered ? "</ol>" : "</ul>");
      continue;
    }

    if (line.trim() === "") {
      flushParagraph();
      i++;
      continue;
    }

    paragraph.push(line.trim());
    i++;
  }
  flushParagraph();
  return out.join("\n");
}

/* ------------------------------------------------------------------ */
/* Page shell                                                          */
/* ------------------------------------------------------------------ */

const CSS = `
:root { color-scheme: light dark; --fg: #1f2328; --muted: #59636e; --bg: #ffffff; --code-bg: #f6f8fa; --border: #d1d9e0; --link: #0969da; }
@media (prefers-color-scheme: dark) { :root { --fg: #e6edf3; --muted: #9198a1; --bg: #0d1117; --code-bg: #161b22; --border: #30363d; --link: #4493f8; } }
* { box-sizing: border-box; }
body { margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; color: var(--fg); background: var(--bg); line-height: 1.55; }
header.site { border-bottom: 1px solid var(--border); padding: 0.7rem 1.25rem; display: flex; gap: 1rem; align-items: center; flex-wrap: wrap; }
header.site a { color: var(--fg); text-decoration: none; font-weight: 600; }
header.site nav { margin-left: auto; display: flex; gap: 1rem; font-weight: 400; font-size: 0.9rem; }
header.site nav a { color: var(--link); }
main { max-width: 960px; margin: 0 auto; padding: 1.5rem 1.25rem 4rem; }
a { color: var(--link); }
h1, h2 { border-bottom: 1px solid var(--border); padding-bottom: 0.3rem; }
h1 { font-size: 1.9rem; } h2 { font-size: 1.4rem; margin-top: 2rem; } h3 { font-size: 1.15rem; margin-top: 1.6rem; }
code { background: var(--code-bg); border-radius: 4px; padding: 0.1em 0.35em; font-family: ui-monospace, SFMono-Regular, Consolas, "Liberation Mono", monospace; font-size: 0.9em; }
pre { background: var(--code-bg); border: 1px solid var(--border); border-radius: 6px; padding: 0.85rem 1rem; overflow-x: auto; }
pre code { background: none; padding: 0; border-radius: 0; font-size: 0.85rem; line-height: 1.45; }
blockquote { border-left: 4px solid var(--border); margin: 1rem 0; padding: 0.1rem 1rem; color: var(--muted); }
.table-wrap { overflow-x: auto; }
table { border-collapse: collapse; margin: 1rem 0; width: 100%; font-size: 0.92rem; }
th, td { border: 1px solid var(--border); padding: 0.4rem 0.6rem; text-align: left; vertical-align: top; }
th { background: var(--code-bg); }
hr { border: 0; border-top: 1px solid var(--border); margin: 2rem 0; }
ul, ol { padding-left: 1.4rem; } li { margin: 0.2rem 0; }
footer.site { border-top: 1px solid var(--border); color: var(--muted); font-size: 0.85rem; padding: 1rem 1.25rem; text-align: center; }
`.trim();

function relUrlFrom(pageOutRel, targetSiteRel) {
  const fromDir = posix.dirname(pageOutRel);
  let r = posix.relative(fromDir === "." ? "" : fromDir, targetSiteRel);
  if (!r.startsWith(".")) r = `./${r}`;
  return r;
}

function pageShell({ title, outRel, body, sourceRel }) {
  const home = relUrlFrom(outRel, "index.html");
  const sourcePath = sourceRel === undefined ? outRel.replace(/index\.html$/, "README.md") : sourceRel;
  const footer = sourcePath
    ? `Static documentation generated from the repository Markdown. Source: <a href="${REPO_URL}/blob/${REPO_BRANCH}/${escapeHtml(sourcePath)}">${escapeHtml(sourcePath)}</a>`
    : `Static documentation generated from the repository Markdown. Directory: ${escapeHtml(outRel.replace(/index\.html$/, ""))}`;
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escapeHtml(title)} - terraform-libraries</title>
<style>${CSS}</style>
</head>
<body>
<header class="site">
<a href="${escapeHtml(home)}">terraform-libraries</a>
<nav>
<a href="${escapeHtml(relUrlFrom(outRel, "index.html"))}">Home</a>
<a href="${escapeHtml(relUrlFrom(outRel, "use-cases/index.html"))}">Use cases</a>
<a href="${REPO_URL}">GitHub</a>
</nav>
</header>
<main>
${body}
</main>
<footer class="site">${footer}</footer>
</body>
</html>
`;
}

/* ------------------------------------------------------------------ */
/* Build                                                               */
/* ------------------------------------------------------------------ */

if (existsSync(outDir)) rmSync(outDir, { recursive: true, force: true });
mkdirSync(outDir, { recursive: true });

let pageCount = 0;
for (const file of mdFiles) {
  const srcRel = toPosix(relative(ROOT, file));
  const outRel = sitePathBySource.get(srcRel);
  const text = readFileSync(file, "utf8");
  const h1 = /^#\s+(.+?)\s*$/m.exec(text);
  const title = h1 ? h1[1].replace(/`/g, "") : srcRel;
  const body = renderMarkdown(text, { srcRel, outRel });
  const outFile = join(outDir, outRel);
  mkdirSync(dirname(outFile), { recursive: true });
  writeFileSync(outFile, pageShell({ title, outRel, body }));
  pageCount++;
}

for (const dirRel of listingDirs) {
  const outRel = dirRel ? `${dirRel}/index.html` : "index.html";
  const prefix = dirRel ? `${dirRel}/` : "";
  const entries = [];
  const seenDirs = new Set();
  const directFiles = [];
  for (const srcRel of [...sitePathBySource.keys()].sort()) {
    if (!srcRel.startsWith(prefix)) continue;
    const rest = srcRel.slice(prefix.length);
    if (rest.includes("/")) {
      const sub = rest.split("/")[0];
      if (!seenDirs.has(sub)) {
        seenDirs.add(sub);
        entries.push({ kind: "dir", name: sub, href: relUrlFrom(outRel, `${prefix}${sub}/index.html`) });
      }
    } else {
      directFiles.push({ kind: "file", name: srcRel, href: relUrlFrom(outRel, sitePathBySource.get(srcRel)) });
    }
  }
  const rows = [...entries.sort((a, b) => a.name.localeCompare(b.name)), ...directFiles]
    .map((e) => `<li><a href="${escapeHtml(e.href)}">${escapeHtml(e.name)}${e.kind === "dir" ? "/" : ""}</a></li>`)
    .join("\n");
  const title = dirRel ? `${dirRel}/` : "terraform-libraries";
  const body = `<h1>${escapeHtml(title)}</h1>\n<p>Pages in this directory:</p>\n<ul>\n${rows}\n</ul>`;
  const outFile = join(outDir, outRel);
  mkdirSync(dirname(outFile), { recursive: true });
  writeFileSync(outFile, pageShell({ title, outRel, body, sourceRel: null }));
  pageCount++;
}

/* ------------------------------------------------------------------ */
/* Verify internal links in generated HTML                             */
/* ------------------------------------------------------------------ */

function walkSite(dir, out = []) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory()) walkSite(join(dir, entry.name), out);
    else if (entry.isFile() && entry.name.endsWith(".html")) out.push(join(dir, entry.name));
  }
  return out;
}

const htmlFiles = walkSite(outDir);
const broken = [];
let internalLinks = 0;
for (const file of htmlFiles) {
  const html = readFileSync(file, "utf8");
  const re = /href="([^"]+)"/g;
  let m;
  while ((m = re.exec(html))) {
    const href = m[1].replace(/&amp;/g, "&");
    if (/^(https?:|mailto:|#)/i.test(href)) continue;
    internalLinks++;
    const clean = href.split("#")[0];
    if (!clean) continue;
    const target = resolve(dirname(file), clean);
    if (!existsSync(target)) {
      broken.push(`${toPosix(relative(outDir, file))} -> ${href}`);
    }
  }
}

console.log(`Generated ${htmlFiles.length} HTML pages (${pageCount} built) in ${toPosix(relative(ROOT, outDir))}/`);
console.log(`Internal links checked: ${internalLinks}`);
if (broken.length) {
  console.log(`BROKEN SITE LINKS (${broken.length}):`);
  for (const b of broken) console.log(`  - ${b}`);
  process.exit(1);
}
console.log("All internal site links resolve.");
