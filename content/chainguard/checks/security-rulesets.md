---
title: "Write your own security review rules"
linktitle: "Security review rules"
description: "Add your organization's own rules to the Chainguard Checks security review, leave out some of Chainguard's, and try a change before it comments on pull requests."
type: "article"
date: 2026-12-28T00:00:00+00:00
lastmod: 2026-12-29T00:00:00+00:00
draft: true
preview: true
tags: ["Chainguard Checks", "GitHub", "Security", "Configuration"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 46
---

The Chainguard Checks [security review](/chainguard/checks/security-review/) uses Chainguard's rules by default. With a *ruleset*, a folder in one of your GitHub repositories, you can add rules of your own, leave out some of Chainguard's, or use only yours. This page is for security teams that already have a [security policy](/chainguard/checks/security-policies/).

{{< alert context="warning" >}}
**Rulesets aren't available yet.** You name a ruleset in a security policy, and you can't create policies until Chainguard releases them. To ask about access, contact your Chainguard account team.
{{< /alert >}}

## Create a ruleset {#create-a-ruleset}

Keep your rules in a repository that your security team controls. It must belong to a GitHub account that's linked to your Chainguard organization, with the Chainguard App installed. A ruleset in `acme/security-rules` could have these files:

```
.claude/skills/our-auth-library/SKILL.md
.claude/skills/known-safe-here/SKILL.md
.claude/skills/known-safe-here/references/false-positives.md
base/ruleset.yaml
```

Each rule is a *skill*: a folder with a `SKILL.md` file that tells the review, in plain language, what to look for. Skills go in `.claude/skills` at the root of the repository. For example:

```markdown {title=".claude/skills/our-auth-library/SKILL.md"}
---
name: our-auth-library
description: Check that services use the shared auth library.
---

Every HTTP handler must call `auth.Require` before it reads the request body.
Report a handler that does not as high.
```

The `ruleset.yaml` file lists the skills and the files that each one applies to:

```yaml {title="base/ruleset.yaml"}
version: 1
extends: chainguard/default
off: [chainguard/rust-security-review]
rules:
  - skill: chainguard/go-security-review
    paths: ["services/**"]
  - skill: our-auth-library
    paths: ["**/*.go"]
    except: ["**/testdata/**"]
  - skill: known-safe-here
    paths: ["**"]
    references: [references/false-positives.md]
```

This ruleset keeps Chainguard's rules, except that it leaves out the Rust skill and uses the Go skill only under `services/`. It then adds two skills of its own.

### Ruleset fields {#ruleset-fields}

| Field | Description |
| ----- | ----------- |
| `version` | Always `1`. |
| `extends` | `chainguard/default`, to build on Chainguard's rules. Leave it out to review with only the rules in this file. |
| `off` | Chainguard skills to leave out, each as `chainguard/` and the skill's name. Needs `extends`. |
| `rules` | The skills to use. Each entry has the fields in the next four rows. |
| `skill` | The name of one of your skills, or `chainguard/` and the name of one of Chainguard's. Your skill can't have the same name as one of Chainguard's. |
| `paths` | The files that the skill applies to. `*` matches within a folder, and `**` matches any number of folders. For a Chainguard skill, `paths` can only narrow the files that it already applies to, and you can leave it out. |
| `except` | Optional. Files to leave out of `paths`. |
| `references` | Optional. Other files in your skill's folder that the review must read. |

You can name these Chainguard skills in `off` and `rules`:

| Skill | What it covers |
| ----- | -------------- |
| `chainguard/go-security-review` | Go code |
| `chainguard/rust-security-review` | Rust code and Cargo files |
| `chainguard/security-invariants` | Code in several languages, CI workflows, dependencies, container and Kubernetes files, and Terraform |

To see which skills a review used, open the output of the **Chainguard Security Policy** check on a pull request.

If you leave out `extends`, the review looks only for what your rules describe, and skips a change that none of your rules apply to.

### Say what not to report {#say-what-not-to-report}

To stop the review from reporting something that's safe in your code, describe it in a skill's `references/false-positives.md` file, and list the file under `references`:

```markdown {title=".claude/skills/known-safe-here/references/false-positives.md"}
# Do not report

- Formula injection in CSV exports. Only staff can open them.
```

The review is an AI model that reads these instructions, so it can still report something that you told it not to. The same is true of a Chainguard skill that you turn off or narrow: you remove its detailed rules, but the general review can still find that kind of problem.

### Protect your rules {#protect-your-rules}

- Add a `CODEOWNERS` file to the repository and require code owner review. Your rules can stop the review from reporting real problems, so choose carefully who can change them.
- Don't put secrets in your rules, or weaknesses that you don't want known. A finding can quote a rule, so anyone who can read a pull request that the review covers might see it.

## Try rules in shadow {#try-rules-in-shadow}

In `shadow` mode, a ruleset reviews pull requests into the default branch, alongside the ruleset that comments or blocks, and posts nothing. Add your ruleset to a policy, as the repository, two slashes, and the folder:

```yaml {title="company.yaml"}
name: company
repos: [acme/*]
exclude: [acme/sandbox]
block_at: high
rulesets:
  chainguard/default: comment
  acme/security-rules//base: shadow
```

Apply the file with [`chainctl harness policies apply`](/chainguard/checks/security-policies/#create-a-policy). After some pull requests have been reviewed, list what only your ruleset found:

```shell
chainctl harness findings list --outcome shadow --unmatched
```

Then list what only the other ruleset found, which includes anything that your rules silence:

```shell
chainctl harness findings list --ruleset chainguard/default --unmatched
```

A few differences don't tell you much, so compare the rulesets over many pull requests. Each command shows the 50 newest findings unless you set `--limit`.

To try a change before you merge it, add `@` and a branch name, such as `acme/security-rules//base@stricter-auth`. A ruleset on a branch works only in shadow.

Shadow reviews count toward your organization's [limit on security passes](/chainguard/checks/security-policies/#limits). They stop when the organization reaches 80% of it, so that the rest is left for reviews that post.

## Use your rules on pull requests {#use-your-rules}

When you're satisfied with the results, name your ruleset in place of `chainguard/default`, in `comment` mode:

```yaml {title="company.yaml"}
name: company
repos: [acme/*]
exclude: [acme/sandbox]
block_at: high
rulesets:
  acme/security-rules//base: comment
```

After you apply the file, the review runs again on open pull requests with your rules. To block, [change the mode to `block`](/chainguard/checks/security-policies/#change-to-block) later.

The review reads your rules from the default branch of their repository, never from the pull request that it's reviewing. When you merge a change to your rules, it applies to each pull request from its next review.

A policy's review uses only the skills in its ruleset. It ignores skills in the repository that it's reviewing.

## When a ruleset doesn't load {#when-a-ruleset-doesnt-load}

A ruleset doesn't load if, for example, the file has a mistake, a skill or reference is missing, the skills are too long for a review to read, or its repository was renamed or moved.

The review then doesn't run on any pull request that uses the ruleset. It never falls back to an earlier version or to Chainguard's rules. In `block` mode, those pull requests are blocked until the ruleset loads or someone adds an [override label](/chainguard/checks/security-review/#override-a-result). The check gives the reason. After you fix the ruleset, the review [tries again](/chainguard/checks/security-review/#when-the-review-cant-run).

### Require the Chainguard Security Ruleset check {#require-the-ruleset-check}

To catch a mistake before you merge it, require the **Chainguard Security Ruleset** check in your rules repository. It appears on pull requests into the default branch once a policy names a ruleset there, and tests whether each of those rulesets loads with the pull request's changes.

| Result | Title | What it means |
| ------ | ----- | ------------- |
| Successful | A number of rulesets that load, such as **1 ruleset loads** | Every ruleset loads. The output says what each one uses, turns off, and limits. |
| Failed | A number of rulesets that don't, such as **1 ruleset does not load** | Merging the change would stop the review wherever the ruleset is used. The output gives the reason. |
| In progress | **Waiting to read the ruleset** | Chainguard couldn't read the files yet, and tries again. |

Require it the same way as the [**Chainguard Security Policy** check](/chainguard/checks/security-policies/#require-the-check).

## Next steps

- [Security policies for pull requests](/chainguard/checks/security-policies/) explains how to choose repositories, modes, and severities.
- [Security review of pull requests](/chainguard/checks/security-review/) explains what engineers see on a pull request.
