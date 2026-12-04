<p align="center">
  <img src="assets/banner.svg" alt="smart-workflow banner" width="100%" />
</p>

<p align="center">
  <strong><a href="README.md">English</a> | <a href="README.ru.md">Русский</a> | <a href="examples/tier-l-sample-plan.md">Пример плана Tier L</a></strong>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License: MIT" /></a>
  <a href="#парадокс-оркестрации"><img src="https://img.shields.io/badge/Always--On_Trigger-771_bytes-brightgreen" alt="Trigger Tax" /></a>
  <a href="#6-ключевых-механизмов-экономии-и-качества"><img src="https://img.shields.io/badge/SKILL.md-%3C10_KB-blue" alt="Skill Size" /></a>
  <a href="#установка-в-1-команду"><img src="https://img.shields.io/badge/Works_With-Antigravity_%7C_Claude_Code_%7C_Cursor_%7C_Codex-purple" alt="Agents" /></a>
</p>

**Хватит сжигать по 30 000 токенов топовой модели на планирование правки в 2 файла.**

`smart-workflow` — лёгкий протокол и плагин оркестрации задач для **Google Antigravity**, **Claude Code**, **Cursor**, **Codex** и любых агентов с поддержкой `AGENTS.md` / `SKILL.md`. Отсекает мелкие задачи **до** загрузки скилла, выносит механику в детерминированные скрипты (`0 токенов LLM`), распределяет рутину на дешёвые модели (`flash` / `haiku`) и жёстко защищает принятые решения от тихого пересмотра воркерами.

---

## Парадокс оркестрации

Типичные мультиагентные фреймворки (`swarm`, тяжёлые spec-комбайны, многораундовые советы) страдают тремя болезнями:

1. **Фоновый налог на каждый запрос:** 2–15 КБ правил висят в контексте постоянно — даже когда нужно поправить 2 строчки.
2. **Переинжиниринг средних задач:** генерация одноразовых скриптов, 5 персон и 3 раунда дебатов ради обычной фичи на 6 файлов.
3. **Тихая потеря решений и формальный self-review:** дешёвые воркеры перезаписывают общие файлы и молча «оптимизируют» требования автора при багфиксах.

`smart-workflow` решает это жёсткими бюджетами размера и архитектурными инвариантами:

| Сценарий | Обычный сильный агент | Тяжёлый мультиагентный комбайн | `smart-workflow` |
|---|---|---|---|
| **Фоновый расход в каждом сообщении** | 0 Б | 2 КБ – 15 КБ | **495 Б (EN) / 771 Б (RU)** |
| **Tier S (`<=3` файлов, локальная правка)** | Прямой код | Грузит весь фреймворк и план | **0 Б чтения скилла** (выход на Size Gate) |
| **Сложный баг (`Debug / Audit`)** | Хаотичные правки наугад | Тянет в волны В0–В3 | **Воспроизведение -> Причина -> Фикс + регресс-тест** |
| **Tier M (`4–15` файлов, 1 модуль)** | Жжёт квоту сильной модели | Полная бюрократия | **План 3–5 шагов + тесты + условное ревью diff** |
| **Tier L (`>15` файлов, архитектура)** | Потеря контекста и регрессы | Многораундовые переписки | **Скрипты до LLM + Disjoint Write Sets + каскад моделей** |

---

## 6 ключевых механизмов экономии и качества

1. **Size Gate до чтения скилла:** Tier S (`<=3` файлов без сквозных инвариантов) отсекается прямо в `AGENTS.md`. При этом правка даже 1–3 файлов, затрагивающая **права доступа, БД или контракты**, принудительно поднимается минимум до Tier M.
2. **ROI-фильтр детерминизма (`0 токенов LLM`):** сначала используются штатные тесты, линтеры и схемы. Новые скрипты-гейты (валидатор графа, сборщик дайджеста, статический `Hotspot / Load Audit`) пишутся **только при `узлов >= 8` или `проверок >= 3`**.
3. **Каскад моделей + Контекст-файрвол:** сильная модель (`inherit` / `pro` / `opus`) строит каркас В0 и закрывает арбитраж; воркеры `flash` / `haiku` работают по узкому дайджесту (`<=200 строк`) с привязкой не более 2 скиллов.
4. **Disjoint Write Sets:** параллельные воркеры пишут строго в непересекающиеся файлы. Общие схемы, роуты и конфиги меняет только Координатор в В0/В2 по `delta`-запросам.
5. **`1 сверщик = 1 класс дефектов` + 1 раунд оппонентов до кода:** оппоненты запускаются только до кода на реальных развилках (1 ход в строгом JSON), а после кода узкие `flash`-сверщики проверяют каждый свой класс ошибок.
6. **Decision Lock и 4-пунктовая самопроверка:** воркер не имеет права тихо менять решения автора (`status: "escalate"` при конфликте) и до `verify` проходит 4 гейта: **Decision Check**, **Evidence Gate** (свежий вывод тестов), **Blast Radius** (`git diff --stat`) и **Adversarial Edge-Case** с лимитом **макс. 2 цикла на `flash`**.

---

## Установка в 1 команду (без ручного клонирования)

### Windows (PowerShell)
```powershell
# Русская версия в Google Antigravity
$env:SW_LANG="ru"; irm https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.ps1 | iex

# Claude Code или Cursor / Codex (.agents)
$env:SW_TARGET="claude"; $env:SW_LANG="ru"; irm https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.ps1 | iex
$env:SW_TARGET="agents"; $env:SW_LANG="ru"; irm https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.ps1 | iex
```

### macOS / Linux
```bash
curl -fsSL https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.sh | bash -s -- antigravity ru
curl -fsSL https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.sh | bash -s -- claude ru
curl -fsSL https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.sh | bash -s -- agents ru
```

---

## Самопроверка репозитория

Сам `smart-workflow` прошёл мета-аудит чистым субагентом по собственному протоколу и защищён скриптом проверки бюджетов:

```bash
python scripts/validate.py
```

## Лицензия

[MIT](LICENSE)
