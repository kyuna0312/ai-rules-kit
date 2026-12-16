# AI Rules Kit — суулгах заавар

English: [README.md](README.md)

## Бүтэц
```
AGENTS.md                 ← бүх AI агентад нийтлэг дүрэм (Codex, Cursor, Gemini, Claude…)
CLAUDE.md                 ← @AGENTS.md-г импортлоод Claude Code-д тусгай дүрэм нэмнэ
.agents/
  rules/                  ← дэлгэрэнгүй дүрмүүд (coding, testing, security, llm-features, llm-evals, agent-behavior, docs-and-knowledge, ui-design-system)
  workflows/              ← алхам алхмаар playbook (feature, bugfix, refactor, code-review, llm-feature)
  skills/prompt-craft/    ← Agent Skills стандарт формат
.claude/
  settings.json           ← permissions (allow/ask/deny) + hooks
  hooks/                  ← guard-bash.sh (аюултай команд блоклох), format-file.sh, тус бүрийн .test.sh
  rules/                  ← зөвхөн тодорхой path дээр ачаалагдах дүрэм (frontend, backend)
  agents/                 ← subagents: planner, code-reviewer, test-writer, security-auditor, ui-reviewer
  commands/               ← /plan, /review, /fix-issue, /precommit
  skills/prompt-craft/    ← .agents/skills/prompt-craft руу symlink
```

## Суулгах (Phase 1 — 10 мин)
```sh
git clone https://github.com/kyuna0312/ai-rules-kit
./ai-rules-kit/install.sh /path/to/your/project
```

Installer нь `AGENTS.md`, `CLAUDE.md`, `.agents/`, `.claude/`-г төсөл рүү хуулж, hook-уудыг ажиллах эрхтэй болгоод guard-ийн шалгалтыг ажиллуулна. `jq` суусан байх ёстой; байхгүй бол guard бүх Bash командыг блоклоно.

Төсөлд аль хэдийн байгаа файлыг дарж бичихгүй, алгасаад жагсаана. Kit-ийн хувилбараар солих бол замын өмнө `--force` өгнө.

Installer төслийн root-оос stack-ийг таниад (`package.json` + lockfile → pnpm / yarn / bun / npm, `Cargo.toml` → cargo, `go.mod` → go, `pubspec.yaml` → flutter / dart, `pyproject.toml` эсвэл `requirements.txt` → uv / poetry / python) `AGENTS.md` §2-ийн хүснэгт болон `.claude/settings.json`-ийн permission-ийг тэр toolchain-ий командаар бөглөнө. Эдгээр нь тухайн toolchain-ий ердийн командууд бөгөөд төслийн script-ээс уншаагүй тул шалгах хэрэгтэй. Дэлгэрэнгүй хүснэгт: [README.md](README.md#stack-detection).

Дараа нь төсөл дотроо:
- [ ] `AGENTS.md` §1, §9-ийг төслөөрөө бөглөнө (`<!-- FILL IN -->` гэсэн газрууд)
- [ ] `AGENTS.md` §2 болон `.claude/settings.json`-ийн командууд төсөлтэй таарч байгааг шалгана
- [ ] `.claude/rules/*.md` дахь `paths:`-г төслийн бүтэцтэй тааруулна
- [ ] `.claude/settings.local.json`-г `.gitignore`-д нэмнэ

Kit-ийг өөрчилсний дараа `bash test.sh` ажиллуулна: hook-ууд, installer болон баримт бичиг дэх замууд бүгд шалгагдана.

## Тохируулах (Phase 2 — төсөл бүрээр)
- **Мөнгөн Косметикс (React/TS + Node + PostgreSQL):** бэлэн загвар бараг шууд тохирно. §9-д MNT, захиалга/нөөцийн transaction дүрэм нэм.
- **Hunnu (Rust):** командуудыг `cargo build / cargo test / cargo clippy -- -D warnings / cargo fmt` болгож, `frontend.md`, `backend.md`-г устгаад `compiler.md` (lexer/parser/codegen дүрэм) нэм.
- **Tower defense (тоглоом):** engine-ийн командууд, asset/scene бүтцийн дүрэм нэм.

## Тасралтгүй сайжруулах (Phase 3)
- [ ] Агент нэг алдааг 2 удаа давтвал → `AGENTS.md` §9-д нэг мөр нэм
- [ ] LLM feature production дээр алдвал → тэр тохиолдлыг eval set-д нэм (`.agents/rules/llm-evals.md`)
- [ ] Нэг процессыг 3+ удаа давтвал → `.agents/workflows/` эсвэл skill болго
- [ ] `CLAUDE.md` ~150 мөрөөс хэтрэхгүй байлга; урт зааврыг rules/skills руу шилжүүл
