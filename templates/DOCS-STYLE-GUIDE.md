[← Dashboard](../dashboard/index.md) | [📝 Templates Index](README.md)

# 📘 GitHub Documentation Style Guide (`offsec-begin`)

> **Applies to:** All study notes in `phase-a-foundations/` through `phase-h-internship/`  
> **Target Platform:** **GitHub Flavored Markdown (GFM)** — optimized for reading in GitHub's web UI (Desktop & Mobile)  
> **Starter Template:** [`template-study-note.md`](template-study-note.md)

---

## 🎯 Why This Standard Exists

Long monolithic notes (500–1,000+ lines) with deeply nested bullets are hard to scan inside GitHub's narrow reading column. This guide keeps every note **readable, scannable, link-safe, and complete** without sacrificing technical depth.

---

## 📏 The 7 Core Rules

### 1. Hub-and-Spoke Architecture (Threshold: `~350 lines`)
- Keep single-file notes **under `~350 lines`**.
- Once a topic exceeds `~350 lines` or contains multiple substantial modules, convert it to **Hub-and-Spoke**:

```text
phase-x-name/notes/
├── <topic>.md                  ← Hub (Overview + Module Table + Quick Reference)
└── <topic>/
    ├── 01-<module-slug>.md     ← Spoke (1 module ≈ 100–300 lines)
    ├── 02-<module-slug>.md
    └── 03-<module-slug>.md
```

- **Keep the original `notes/<topic>.md` path intact** as the Hub so external links (`dashboard/`, `scripts/`, roadmaps) never break.

### 2. Bullet Depth Cap (Maximum 2 Levels)
- Allowed: Level 1 (`- item`) and Level 2 (`  - sub-item`).
- **Forbidden:** Level 3+ (`    - deep-item`).
- When a bullet accumulates 3+ layers of detail:
  - Promote the outer bullet into a `####` subheading so children shift up to Level 1 & Level 2.
  - Or convert structured comparisons/mappings into a **Markdown Table**.

### 3. Tables for Structured Data
Use Markdown tables whenever comparing or enumerating structured attributes:
- IP / Subnet layouts (`.0`, `.1`, `.2–.254`, `.255`)
- Protocol headers, TCP flags, exit codes, and `kill` signals
- Command flag cheat sheets and tool comparisons
- OS default values (e.g., TTL `64 / 128 / 255`)

> [!IMPORTANT]
> Always place Markdown tables and fenced code blocks at **column 0** with a **blank line before and after**. Do not indent tables or code fences inside nested bullets — GitHub breaks or mis-renders them.

### 4. GitHub Alerts (GFM Only)
Use GitHub's 4 standard alert types to break visual monotony:

| Alert | Purpose | Example Use |
| :--- | :--- | :--- |
| `> [!NOTE]` | Core concept, definition, scope summary | Module `Core Concept` block, Hub scope note |
| `> [!TIP]` | Mental models, best practices, shortcuts | `Feynman Takeaway — Core Mental Models` |
| `> [!WARNING]` | Gotchas, common mistakes, subtle edge cases | `Gotchas & Pitfalls` |
| `> [!CAUTION]` | Destructive commands, lab/legal boundaries | `rm -rf`, `dd`, active scanning reminders |

> [!WARNING]
> Do **not** use unsupported Obsidian-only callouts (`[!info]`, `[!abstract]`, `[!example]`, `[!question]`, `[!danger]`) or foldable callout syntax (`[!note]+` / `[!note]-`).

### 5. Pure GitHub Markdown & Navigation Bars
- Use **relative Markdown links** only: `[text](relative/path.md)` or `[label](#github-heading-slug)`.
- Never use Obsidian `[[wikilinks]]` or `![[embeds]]`.
- Every fenced code block **must** specify a language tag (`bash`, `text`, `python`, `powershell`, `yaml`, `json`, etc.).
- Every Hub and Spoke must include a clean navigation bar:
  - **Hub top bar:** `[← Dashboard](../../dashboard/index.md) | [📂 Phase X](../)` *(+ `[🛠️ Scripts](../scripts/)` when applicable)*
  - **Spoke top & bottom bars:** `[← Previous](01-prev.md) | [📚 Topic Hub](../<topic>.md) | [Next →](03-next.md)`

### 6. Zero Content Loss & Feynman Depth
- Refactoring changes **layout, never substance**.
- Preserve every command, flag explanation, ASCII diagram, table, edge case, and **Feynman Takeaway** (Mental Models + Gotchas).

### 7. OPSEC Hygiene
- Never include creator names, video IDs, YouTube URLs, or the Thai word `"คลิป"` (when referring to videos; technical terms like `"คลิปบอร์ด"` for clipboard are allowed).
- Never commit lab credentials, real target IPs outside authorized lab ranges (`10.x.x.x`, `192.168.x.x`, `172.16.x.x`, `127.0.0.1`, RFC 5737 `203.0.113.x`), or private tokens.

### 8. Public Portfolio & Repo Hygiene
- Keep **`.gitattributes`** enforcing LF line endings (`eol=lf`) for `.sh`, `.md`, `.py`, `.yml`, `.yaml`, and `.json`.
- Never commit local editor/vault folders (`.obsidian/`, workspace caches). Keep them in `.gitignore`.
- Never leave local Windows drive paths (`A:\...`) or private internal vault paths (`drop/templates/...`, internal codenames) in public docs or templates.
- Keep a `README.md` index in every shared resource folder (`templates/`, `scripts/`).

---

## ✅ Quick Pre-Push Checklist

- [ ] File length `<= ~350 lines` (or split into Hub-and-Spoke)
- [ ] No bullets indented 3+ levels (`^    +- ` outside code blocks)
- [ ] Tables & code fences sit at column 0 with blank lines around them
- [ ] Every code fence has a language tag
- [ ] Only GFM alerts (`NOTE`, `TIP`, `WARNING`, `CAUTION`)
- [ ] Zero `[[wikilinks]]`, zero broken relative links, zero broken `#anchors`
- [ ] Zero mojibake, zero tracked `.obsidian/` files, zero local/private paths
- [ ] OPSEC check passed (no creator names, video IDs, or YouTube URLs)
