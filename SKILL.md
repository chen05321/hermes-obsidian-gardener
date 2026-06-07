---
name: hermes-obsidian-gardener
description: "Enforce MOC-first knowledge structure in Obsidian. Every note must belong to a MOC. Prevents orphan notes and maintains the knowledge garden."
version: 1.0.0
author: chen05321
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [obsidian, knowledge-management, MOC, zettelkasten, structure]
    category: productivity
---

# Obsidian Gardener — 知识园丁

Force Hermes to maintain a structured, MOC-first Obsidian vault. No more orphan notes.

## When to Use

- Before creating any new note in Obsidian
- When organizing scattered notes into a knowledge network
- When reviewing the vault for orphan notes

## How to Run

```bash
/hermes-obsidian-gardener
```

Or run checks manually:
```bash
bash ~/.hermes/skills/hermes-obsidian-gardener/scripts/gardener-check.sh
```

## Core Rules

### Rule 1: No MOC, No Note
Before creating any note, Hermes MUST:
1. Ask "这个知识点属于哪个主题？"
2. Check if the MOC page exists in `00-MOC索引/`
3. If not, create the MOC first
4. Then create the note and link it to the MOC

### Rule 2: Every Note Has a Parent
Every note must include:
- `parent_moc: [[MOC Name]]` in YAML frontmatter
- `## 相关` section with 2-3 wikilinks
- Proper folder placement (not root directory)

### Rule 3: Weekly Tidy
Every Friday, scan for:
- Orphan notes (no backlinks)
- Notes in wrong folders
- Duplicate concepts that should be merged

## Folder Structure

```
Obsidian Vault/
├── 00-MOC索引/           # 所有知识地图入口
│   ├── 主页.md
│   ├── AI Agent技术栈.md
│   ├── 商业模式与变现.md
│   ├── 项目与产品.md
│   ├── 学习与知识管理.md
│   └── 工具与自动化.md
├── 01-AI Agent技术栈/
├── 02-商业模式与变现/
├── 03-项目与产品/
├── 04-学习与知识管理/
├── 05-工具与自动化/
└── 99-碎片收集箱/        # 临时存放，每周清理
```

## Note Template

```markdown
---
title: "{{title}}"
parent_moc: "[[MOC Name]]"
date: {{date}}
tags: []
---

# {{title}}

> 一句话定义

## 内容

...

## 相关
- [[Related Note 1]]
- [[Related Note 2]]
- [[Related Note 3]]

## 上级
- [[MOC Name]]
```

## Pitfalls

1. **Don't create notes in root** — always use a numbered folder
2. **Don't skip the MOC** — even for "quick notes", attach to a MOC or put in 碎片收集箱
3. **Don't over-engineer** — MOCs should be stable; don't create new MOCs for every minor topic
4. **Merge, don't split** — if two notes say the same thing, merge them and update backlinks

## Verification

After running the gardener, check:
```bash
# Count orphan notes (no backlinks)
bash scripts/gardener-check.sh --orphans

# List notes without MOC parent
bash scripts/gardener-check.sh --no-moc
```
