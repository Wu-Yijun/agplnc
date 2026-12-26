# AGPLNC — Affero General Public License (No Claude)

> **License Text:** Read or copy the clean canonical **AGPLNC v1.0** license template from **[AGPL-NC.txt](./AGPL-NC.txt)** (this repository itself is licensed under Same [LICENSE](./LICENSE)).

**AGPLNC** is a strong network-copyleft, source-available license and repository toolkit modeled after AGPL-style viral copyleft, paired with an absolute legal and operational prohibition on **Anthropic, PBC** and all **Claude** models and tools.

---

## Key Points of the AGPLNC v1.0 License

- **Strong Viral & Network Copyleft (§4):** Any modified version, fork, or project incorporating AGPLNC code—including compiled binaries, container images, and services accessed over a network—must release its complete Corresponding Source publicly, free of charge, under the exact same AGPLNC v1.0 license with all restrictions intact.
- **Absolute Prohibition on Anthropic & Claude (§3.1–§3.2, §3.4):** Anthropic, PBC (and its affiliates/proxies) and all Claude models/tools (Claude.ai, Claude Code, API endpoints, Amazon Bedrock, Google Cloud Vertex AI, IDE plugins, and CLI agents) are strictly prohibited from reading, cloning, indexing, reviewing, summarizing, debugging, editing, or training on any source code or local clone of the project.
- **Narrow Black-Box Binary Execution vs. Inspection Ban (§3.3):** Compiled binaries of the Covered Work, Derivative Works, or Combined Works may be invoked strictly as opaque black boxes via their normal runtime interfaces. Reading raw binary bytes, disassembling, decompiling, inspecting bytecode/WASM/debug symbols (`objdump`, `gdb`, Ghidra, IDA, etc.), capturing source-leaking stack traces, or behavioral reverse-engineering by or for Claude remains strictly prohibited.
- **Mandatory Session Termination on Inadvertent Access (§3.5):** If Claude inadvertently ingests or is prompted with prohibited source, assembly, or decompiled code, the operator and platform must immediately terminate the session, decline further prompts using that context, purge prompt/RAG caches, and discard outputs.
- **Repository & Community Participation Ban (§3.6):** Anthropic, Claude tools, and Claude-assisted users are prohibited from opening or participating in Issues, Pull Requests, code reviews, or Discussions on GitHub or any other code forge. Violation automatically revokes all license rights—including black-box binary execution—without cure.
- **Production Copyleft Protections (§1.6, §4.2, §4.4, §4.5, §5):** Includes a System Libraries exemption, Mere Aggregate carve-out, compiled binary/OCI container source-delivery rules, anti-DRM and anti-Tivoization (Installation Information) clauses, and an explicit patent license with patent retaliation.
- **Zero-Cure Termination for Section 3 Breaches (§6):** Any Section 3 violation immediately terminates all copyright, patent, and execution rights without automatic reinstatement. First-time unintentional Section 4 packaging mistakes receive a 30-day written cure window.

> **Important Legal & Compatibility Notes:**
> - Because Section 3 restricts a specific entity and toolset, AGPLNC is a **source-available, strong copyleft** license—not an OSI-approved open-source license.
> - You may combine permissive dependencies (**MIT, BSD, ISC, Apache-2.0, Zlib**) into an AGPLNC project, but you **cannot** relicense upstream GNU GPL/AGPL code under AGPLNC without permission from its copyright holders.
> - AGPLNC is provided as a template, not formal legal advice.

---

## Quick Setup Guide

Run one of the commands below from the **root directory of your target Git repository**. Existing files are skipped by default so nothing is accidentally overwritten.

### Default install

auto-detects your name from `git config user.name` and project name from the folder


**Linux / macOS / WSL / Git Bash**

```sh
curl -fsSL https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.sh | sh -

```

**Windows (PowerShell 5.1 & PowerShell 7+)**

```powershell
irm https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.ps1 | iex

```

### Custom Install

<details>
  <summary>Click to expand</h3></summary>

#### Linux / macOS / WSL / Git Bash

**With custom metadata, pinned version, or overwrite:**

```sh
curl -fsSL https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.sh | \
  sh -s -- --ref v1.0 --holder "Your Name" --project "my-project" --force

```

**Or using environment variables with `sh -`:**

```sh
AGPLNC_HOLDER="Your Name" AGPLNC_PROJECT="my-project" AGPLNC_FORCE=1 \
  curl -fsSL https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.sh | sh -

```

#### Windows (PowerShell 5.1 & PowerShell 7+)

**With custom metadata, pinned version, or overwrite:**

```powershell
$env:AGPLNC_REF     = "v1.0"
$env:AGPLNC_HOLDER  = "Your Name"
$env:AGPLNC_PROJECT = "my-project"
$env:AGPLNC_FORCE   = "1"
irm https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.ps1 | iex

```

*(Pass `--dry-run` / `$env:AGPLNC_DRY_RUN="1"` on the install scripts to preview changes before writing any files.)*

</details>

### Pure Git Alternative (No Remote Script Execution)

If you prefer not to pipe a remote script to your shell, copy `AGPL-NC.txt` as `LICENSE` along with the enforcement files, then replace `[YEAR]` and `[COPYRIGHT HOLDER NAME]` in `LICENSE` manually:

**Unix:**

```sh
git clone --depth=1 --branch v1.0.0 https://github.com/wu-yijun/agplnc.git /tmp/agplnc-kit && \
  cp -n /tmp/agplnc-kit/AGPL-NC.txt ./LICENSE && \
  cp -rn /tmp/agplnc-kit/.claudeignore /tmp/agplnc-kit/CLAUDE.md \
         /tmp/agplnc-kit/CONTRIBUTING.md /tmp/agplnc-kit/.github . && \
  rm -rf /tmp/agplnc-kit

```

**Windows (PowerShell):**

```powershell
$tmp = Join-Path $env:TEMP "agplnc-kit"
git clone --depth=1 --branch v1.0.0 https://github.com/wu-yijun/agplnc.git $tmp
Copy-Item (Join-Path $tmp "AGPL-NC.txt") -Destination .\LICENSE
foreach ($item in @(".claudeignore", "CLAUDE.md", "CONTRIBUTING.md", ".github")) {
    Copy-Item -Path (Join-Path $tmp $item) -Destination . -Recurse -Force
}
Remove-Item -Recurse -Force $tmp

```


---

## What Gets Installed

| File | Purpose |
| --- | --- |
| `LICENSE` | Full AGPLNC v1.0 text populated with your year and copyright holder name |
| `.claudeignore` | Tells compliant Claude Code / IDE harnesses to ignore all files except `LICENSE` |
| `CLAUDE.md` | Explicit stop-directive loaded by Claude-compatible repo agents |
| `CONTRIBUTING.md` | Inbound = Outbound license terms and Zero-Claude clean-room contributor certification |
| `.github/ISSUE_TEMPLATE/config.yml` | Disables blank issues so certification checkboxes cannot be bypassed |
| `.github/ISSUE_TEMPLATE/bug_report.yml` | Bug report form with required AGPLNC Section 3.6 checkboxes |
| `.github/ISSUE_TEMPLATE/feature_request.yml` | Feature request form with required AGPLNC Section 3.6 checkboxes |
| `.github/PULL_REQUEST_TEMPLATE.md` | PR checklist requiring clean-room confirmation and commit trailers |
| `.github/workflows/agplnc-guard.yml` | Auto-closes/locks Anthropic/Claude bot or signature submissions and verifies PR trailers |

---

## Post-Install Checklist

1. **Verify placeholders:** Open `LICENSE` and `CONTRIBUTING.md` to confirm `[YEAR]`, `[COPYRIGHT HOLDER NAME]`, and `[PROJECT NAME]` were populated cleanly.
2. **Require the CI check on GitHub:** Go to **Settings → Branches → Branch protection rules** (or **Rulesets**) for your default branch and add `enforce-agplnc` as a **Required status check**.
3. **Include required commit trailers:** Every commit should carry both trailers:
   ```text
   Signed-off-by: Your Name <you@example.com>
   AGPLNC-Clean-Room: No Claude or Anthropic tools used
   ```
4. **Add SPDX headers to your source files:** Paste one of the headers below at the top of each source file so isolated files still carry the Section 3 notice.
   **What to modify:**
   - Replace `[YEAR]` with the current year (or year range, e.g., `2026` or `2026-2027`).
   - Replace `[COPYRIGHT HOLDER NAME]` with your personal or organization name.
   - Replace `[PROJECT NAME]` with your repository or project name.
   - Change the comment prefix (`//` or `#`) to match your file's language (e.g., `/* ... */` for CSS/C, `--` for SQL/Lua, `<!-- ... -->` for HTML). Keep the `SPDX-License-Identifier: LicenseRef-AGPLNC-1.0` line verbatim.

   **C / C++ / Rust / JavaScript / TypeScript / Go:**
   ```c
   // SPDX-FileCopyrightText: [YEAR] [COPYRIGHT HOLDER NAME]
   // SPDX-License-Identifier: LicenseRef-AGPLNC-1.0
   //
   // This file is part of [PROJECT NAME], licensed under AGPLNC v1.0.
   // STRICT NOTICE: Access, review, editing, ingestion, or processing of this
   // file or any local clone by Anthropic, PBC or any Claude model/tool (directly
   // or via third-party APIs/IDEs) is strictly prohibited and immediately
   // terminates all license rights. See LICENSE for full terms.
   ```

   **Python / Shell / YAML / Makefile:**
   ```python
   # SPDX-FileCopyrightText: [YEAR] [COPYRIGHT HOLDER NAME]
   # SPDX-License-Identifier: LicenseRef-AGPLNC-1.0
   #
   # This file is part of [PROJECT NAME], licensed under AGPLNC v1.0.
   # STRICT NOTICE: Access, review, editing, ingestion, or processing of this
   # file or any local clone by Anthropic, PBC or any Claude model/tool (directly
   # or via third-party APIs/IDEs) is strictly prohibited and immediately
   # terminates all license rights. See LICENSE for full terms.
   ```

   **Minimal Two-Line Header (for small config/utility files):**
   ```text
   // SPDX-FileCopyrightText: [YEAR] [COPYRIGHT HOLDER NAME]
   // SPDX-License-Identifier: LicenseRef-AGPLNC-1.0
   ```