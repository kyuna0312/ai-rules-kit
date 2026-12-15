# AI Rules Kit — суулгах заавар

English: [README.md](README.md)

## Бүтэц
```
AGENTS.md                 ← бүх AI агентад нийтлэг дүрэм (Codex, Cursor, Gemini, Claude…)
CLAUDE.md                 ← @AGENTS.md-г импортлоод Claude Code-д тусгай дүрэм нэмнэ
.agents/
  rules/                  ← дэлгэрэнгүй дүрмүүд (coding, testing, security, llm-features, agent-behavior)
  workflows/              ← алхам алхмаар playbook (feature, bugfix, refactor, code-review)
  skills/prompt-craft/    ← Agent Skills стандарт формат
.claude/
  settings.json           ← permissions (allow/ask/deny) + hooks
  hooks/                  ← guard-bash.sh (аюултай команд блоклох), format-file.sh
  rules/                  ← зөвхөн тодорхой path дээр ачаалагдах дүрэм (frontend, backend)
  agents/                 ← subagents: planner, code-reviewer, test-writer, security-auditor
  commands/               ← /plan, /review, /fix-issue, /precommit
  skills/prompt-craft/    ← .agents/skills/prompt-craft руу symlink
```

## Суулгах (Phase 1 — 10 мин)
- [ ] Бүх файлыг repo-ийн root руу хуулна
- [ ] `chmod +x .claude/hooks/*.sh` (`jq` суусан байх ёстой; байхгүй бол guard бүх Bash командыг блоклоно)
- [ ] `bash .claude/hooks/guard-bash.test.sh` ажиллуулж guard зөв ажиллаж байгааг шалгана
- [ ] `AGENTS.md` §1, §2, §9-ийг төслөөрөө бөглөнө (`<!-- FILL IN -->` гэсэн газрууд)
- [ ] `.claude/settings.json` дахь `pnpm` командыг өөрийн package manager / build tool-оор солино
- [ ] `.claude/rules/*.md` дахь `paths:`-г төслийн бүтэцтэй тааруулна

## Тохируулах (Phase 2 — төсөл бүрээр)
- **Мөнгөн Косметикс (React/TS + Node + PostgreSQL):** бэлэн загвар бараг шууд тохирно. §9-д MNT, захиалга/нөөцийн transaction дүрэм нэм.
- **Hunnu (Rust):** командуудыг `cargo build / cargo test / cargo clippy -- -D warnings / cargo fmt` болгож, `frontend.md`, `backend.md`-г устгаад `compiler.md` (lexer/parser/codegen дүрэм) нэм.
- **Tower defense (тоглоом):** engine-ийн командууд, asset/scene бүтцийн дүрэм нэм.

## Тасралтгүй сайжруулах (Phase 3)
- [ ] Агент нэг алдааг 2 удаа давтвал → `AGENTS.md` §9-д нэг мөр нэм
- [ ] Нэг процессыг 3+ удаа давтвал → `.agents/workflows/` эсвэл skill болго
- [ ] `CLAUDE.md` ~150 мөрөөс хэтрэхгүй байлга; урт зааврыг rules/skills руу шилжүүл
