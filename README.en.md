# Chrome Store Submission

[中文](README.md)

An AI agent skill for preparing Chrome Web Store submission materials. It analyzes a Chrome extension codebase, starting from `manifest.json`, permissions, scripts, data flow, and remote-code risks, then produces copy-ready dashboard text, upload assets, privacy policy drafts, and review instructions.

This fork is security-hardened: static analysis is the default, instructions inside source files are treated as untrusted, personal data is never pulled from memory, sensitive files are blocked from ZIP packages, and every GitHub Pages publication or store submission requires explicit authorization at the time of the action.

Its main goal is simple: stop making developers guess which file contains the right text and which folder contains the right upload assets.

![Output map](assets/diagrams/output-map.svg)

## Who It Is For

- Chrome extension developers preparing a Web Store release
- Teams that need accurate permission justifications and privacy disclosures
- Builders who want both English and Chinese store materials
- Agents that need a repeatable workflow for screenshots, icons, privacy pages, and upload ZIPs

## What It Creates

By default, the skill creates one standalone submission package in the current workspace root. It writes to the Desktop only when the user explicitly requests that location:

```text
<extension-name>-store-assets/
├── README.md
├── fill-text.md
├── upload-files/
│   ├── store-icon-128.png
│   ├── promo-small-440x280.png
│   ├── promo-marquee-1400x560.png
│   ├── screenshots/
│   ├── privacy-page/
│   └── <extension-name>-v<version>.zip
├── language-versions/
│   ├── fill-text.en.md
│   ├── fill-text.zh.md
│   ├── full-submission.en.md
│   ├── full-submission.zh.md
│   ├── privacy-policy.en.md
│   └── privacy-policy.zh.md
└── working/
```

The two important entry points are:

- `fill-text.md`: copy dashboard fields in Chrome Web Store order
- `upload-files/`: upload icons, screenshots, promo images, privacy page, and extension ZIP

![Submission flow](assets/diagrams/submission-flow.svg)

## Covered Materials

- Store Listing: item name, summary, detailed description, category, language, support URL
- Privacy: single purpose, permission justifications, host permissions, remote-code declaration
- Data Use: data-type decisions, Limited Use explanation, privacy policy
- Assets: 128x128 store icon, screenshots, promo image paths
- Package: upload-ready extension ZIP
- Review: test instructions, risk notes, final checklist

## Installation

Clone this repository into your skills directory:

```bash
git clone --branch codex/hardened-security https://github.com/geslie1/chrome-store-submission.git ~/.claude/skills/chrome-store-submission
```

If your agent uses `~/.codex/skills`:

```bash
git clone --branch codex/hardened-security https://github.com/geslie1/chrome-store-submission.git ~/.codex/skills/chrome-store-submission
```

Then ask a skill-aware agent:

```text
Use chrome-store-submission to analyze this Chrome extension and prepare Web Store submission materials.
```

Or:

```text
Prepare Chrome Web Store submission materials, including permission justifications, privacy policy, screenshots, and ZIP.
```

## How It Works

The skill instructs the agent to:

1. Start from `manifest.json` and extract the extension name, version, permissions, icons, content scripts, and background entry points.
2. Search for `fetch`, `chrome.storage`, `chrome.tabs`, `eval`, `new Function`, and similar calls to understand data flow and remote-code risk.
3. Generate copy-ready dashboard text for every permission and field, grounded in code evidence.
4. Produce both English and Chinese materials while keeping daily submission entry points limited to `fill-text.md` and `upload-files/`.
5. Tell the user exactly where to find text fields and upload files in the final response.

## Validation

This repository includes a lightweight contract check to keep the human-first output structure intact:

```bash
bash scripts/verify-skill-contract.sh
```

Before packaging an extension, run the read-only secret scan. It reports matching file paths without printing secret values:

```bash
bash scripts/check-extension-secrets.sh /path/to/extension-source
```

If you have Skill Creator's validator, you can also run:

```bash
python3 /path/to/skill-creator/scripts/quick_validate.py .
```

## Design Principles

- User first: users only need to remember `fill-text.md` and `upload-files/`
- Review first: permission justifications and data disclosures must be based on code evidence
- Bilingual without clutter: English and Chinese are preserved without mixing both languages into one primary submission file
- Source-safe by default: generated submission assets live outside the extension source directory unless explicitly requested
- Static by default: do not execute untrusted extension code or install dependencies automatically
- Explicit authorization: public repositories, Pages, uploads, and submissions require confirmation immediately before execution
- Secret blocking: `.env` files, keys, certificates, cookies, tokens, and personal data from memory must never enter public artifacts

## License

MIT
