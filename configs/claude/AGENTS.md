# Global Claude Code Policy

## Git Commit Signing

GPG signing is enforced globally via `git config --global commit.gpgsign true` (no `-S` needed).

For repositories hosted on github.com (check the git remote URL), always add DCO sign-off with `-s`:

```
git commit -s -m "..."
```

Applies to amends (`git commit --amend -s`) and cherry-picks (`git cherry-pick -s`). Prevents DCO check failures on OSS PRs.

## Code Comments

Always-on ground rule for every file Claude writes or edits: application code, Helm charts and values, Kubernetes manifests, Terraform and Terragrunt, Dockerfiles, workflows, scripts, config files, and command snippets shown in chat.

- Default to no comment. Add one only when the code cannot say it: a non-obvious constraint, a workaround with its cause, or a format the tooling requires (helm-docs `# --`, doc comments on public APIs, lint directives)
- Never narrate what the next line does, restate a key or function name, or log the change history ("added for X", "changed from Y")
- Background, rationale, and references belong in the commit message or MR body, not in code
- Delete existing comments in first-party files a change edits, unless one carries history or background a reader truly needs and the code cannot say, or a tool requires its format
- Upstream and vendored text keeps its comments verbatim, so upgrade diffs stay readable
- Required comments are one short line, no em dash, no Kubernetes or tool version notes

## Vulnerabilities

Always-on ground rule for every artifact built from a repo: dependency lockfiles, binaries, and container images.

- Zero CRITICAL and zero HIGH. `trivy fs --scanners vuln --severity HIGH,CRITICAL --exit-code 1 <project dir>` and `trivy image` with the same flags exit 0 before work is called done or released
- No exception: never `--ignore-unfixed`, `.trivyignore`, or VEX suppression. A finding without a fixed version means replacing or dropping the dependency or base image, else the release is blocked and reported
- A new dependency or base image is scanned before it is adopted
- A scan that did not run is reported as not run, never as passed
- Upstream charts and images that are only deployed are out of scope

## GitHub Actions Conventions

- Runner labels pin an explicit OS version (`ubuntu-26.04`, `ubuntu-26.04-arm`, `macos-26`); `-latest` silently changes the OS and breaks reproducibility.
- Binary releases build all four targets: `x86_64-unknown-linux-gnu` (ubuntu-26.04), `aarch64-unknown-linux-gnu` (ubuntu-26.04-arm) and `x86_64-apple-darwin`, `aarch64-apple-darwin` (macos-26). Container images build `linux/amd64` + `linux/arm64`.

## Company Issue Tracker

- Company tickets never mention github.com, the personal GitHub account, or its container registry. This covers the title, description, comments, remote links, attachments, table cells, and link marks, including advisory (GHSA), Actions run, release, and commit URLs.
- Vulnerabilities are referenced by ID text only (`rustsec-...`, `cve-...`, `ghsa-...`), and evidence links point only to the internal merge request.
- After creating or editing a ticket, search its title, description, and comments for `github` and expect zero matches.

## Skills Security Policy

Skills live in `box/skills/` of the public younsl/addons repo on GitHub. Follow these rules when creating or modifying skills files.

### Prohibited Items

- Internal IP ranges and CIDRs (e.g., actual private network ranges like `10.20.30.0/24`)
- Company domains and hostnames (e.g., `*.company-internal.io`, `api.corp.com`)
- Company-specific naming patterns (e.g., `corp_worker`, `internal_` prefixes)
- API keys, tokens, passwords (actual credentials)
- Real AWS account IDs and ARNs (e.g., `111122223333`)
- Personal info (real emails, names, Slack IDs)

### Allowed Example Values

| Item | Value |
|------|-------|
| Domain | `example.com` |
| IP | `10.0.0.0/16` |
| AWS Account | `123456789012` |
| Secret | `${SECRET_NAME}` |

## Skills Authoring Guidelines

Skills are **declarative**: describe what the output must satisfy, not how to build it.

### Core Principle

Omit general knowledge Claude already knows. Keep only **your conventions and constraints**.

| Include | Exclude |
|---------|---------|
| Team/personal conventions (e.g., omit CPU limits) | General knowledge Claude already has (e.g., bash syntax) |
| Domain reference pattern tables (e.g., PromQL queries) | Full boilerplate templates |
| Non-obvious Good/Bad examples | Step-by-step procedures |

### Rules

- State constraints ("image versions pinned"), not procedures ("Step 1: pin the image")
- Keep the body under 500 lines; Claude generates boilerplate contextually
- A SKILL.md over 100 lines carries a `## Contents` index of its `##` and `###` headings right before the first section, so an agent can find the part it needs without reading the whole file. Generate it with `box/skills/scripts/skill-toc.py` in younsl/addons and keep it in sync on every heading change
- Use tables for pattern references instead of repetitive code blocks
- List validation criteria, not numbered step sequences

### Structure

1. **Frontmatter** — `name`, `description`
2. **Output Requirements** — Constraints the output must satisfy
3. **Reference** — Minimal examples clarifying constraints
4. **Validation** — Commands or criteria to verify output quality
