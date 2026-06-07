# hermes-obsidian-gardener

**Obsidian 知识园丁** — 强制 Hermes 以 MOC 优先的方式维护 Obsidian 知识库，拒绝孤儿笔记。

## 问题

用 Hermes + Obsidian 时，它只会机械地 `write_file` 创建新笔记。结果是：
- 仓库根目录堆满孤立文件
- 笔记之间没有链接
- 想找时根本找不到
- 知识库变成了 markdown 垃圾场

## 解决

这个 skill 给 Hermes 注入"知识园丁纪律"：

1. **无 MOC，不建笔记** — 每个新笔记必须挂在某个知识地图（MOC）下
2. **自动检查结构** — 扫描孤儿笔记、无上级笔记、根目录文件
3. **一键整理** — 把散落的碎片自动移入收集箱

## 安装

```bash
hermes skills install https://github.com/chen05321/hermes-obsidian-gardener
```

## 用法

### 运行检查

```bash
/hermes-obsidian-gardener
```

### 查看孤儿笔记

```bash
bash ~/.hermes/skills/hermes-obsidian-gardener/scripts/gardener-check.sh --orphans
```

### 自动整理根目录文件

```bash
bash scripts/gardener-check.sh --tidy
```

### 完整报告

```bash
bash scripts/gardener-check.sh --report
```

## 文件夹结构

```
Obsidian Vault/
├── 00-MOC索引/          # 知识地图入口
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

## 核心规则

| 规则 | 说明 |
|------|------|
| 规则1 | 每个笔记必须有 `parent_moc` |
| 规则2 | 禁止在根目录创建笔记 |
| 规则3 | 每个笔记必须有 `## 相关` 章节 |
| 规则4 | 碎片先放收集箱，定期归类 |

## 依赖

- bash
- find
- grep

## License

MIT
