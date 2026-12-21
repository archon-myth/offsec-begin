[← Dashboard](../dashboard/index.md) | [📝 Templates Index](README.md)

# 📝 Study Note Templates (Hub-and-Spoke Standard)

> **Standard:** Follows [`DOCS-STYLE-GUIDE.md`](DOCS-STYLE-GUIDE.md)  
> Copy **Template A** for a Topic Hub (`notes/<topic>.md`) and **Template B** for each Module Spoke (`notes/<topic>/01-<slug>.md`).

---

## Template A — Topic Hub (`phase-x-name/notes/<topic>.md`)

```markdown
[← Dashboard](../../dashboard/index.md) | [📂 Phase X](../) | [📘 Style Guide](../../templates/DOCS-STYLE-GUIDE.md)

# <Emoji> <Topic Title>

> **Phase:** [Phase X — <Phase Name>](../) | **Tags:** `#tag1` `#tag2`  
> **Status:** ⏳ Upcoming | **Focus:** <One-line scope summary>

> [!NOTE]
> <Short overview of what this topic covers and how the modules build on each other.>

---

## 📑 Modules

| # | Module | Core Focus | Status |
| :---: | :--- | :--- | :---: |
| **01** | [Module 01: <Title>](<topic>/01-<slug>.md) | <Key concepts & skills> | ⏳ |
| **02** | [Module 02: <Title>](<topic>/02-<slug>.md) | <Key concepts & skills> | ⏳ |

---

## ⚡ Quick Reference / Next Step

- **Lab / Scripts:** *(Link to `../scripts/` or `../writeups/` once created)*
- **Target Standard:** Split new modules into `<topic>/NN-<slug>.md` once total length exceeds `~350 lines`.
```

---

## Template B — Module Spoke (`phase-x-name/notes/<topic>/01-<slug>.md`)

````markdown
[📚 Topic Hub](../<topic>.md) | [Next →](02-<next-slug>.md)

# Module 01: <Module Title>

> **Topic:** [<Topic Title>](../<topic>.md) · **Phase:** [Phase X — <Phase Name>](../../) · **Status:** 🔄 In Progress

> [!NOTE]
> **Core Concept:** <1–2 sentence core mechanism in your own words>

---

## <Section Title>

<Concise explanation or table. Max 2 levels of bullets.>

### <Sub-section Title>

| Option / Field | Meaning | Example / Note |
| :--- | :--- | :--- |
| `flag` | <What it does> | <Practical usage> |

```bash
# Always include a language tag and keep fences at column 0
command --flag <target>
```

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **<Model 1>:** <Short, intuitive explanation>
> 2. **<Model 2>:** <Short, intuitive explanation>

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **<Pitfall 1>:** <What breaks and how to avoid it>
> 2. **<Pitfall 2>:** <Common misconception>

---

[📚 Topic Hub](../<topic>.md) | [Next →](02-<next-slug>.md)
````
