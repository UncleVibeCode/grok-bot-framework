# Contributing

Anyone using the framework can suggest a change. Open a [GitHub issue](https://github.com/UncleVibeCode/grok-bot-framework/issues/new/choose) and use one of the templates, or open a pull request on [GitHub](https://github.com/UncleVibeCode/grok-bot-framework). Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Where good ideas come from

The best ideas come from a local tweak that worked. Try the change in your project's overrides file, `FRAMEWORK_OVERRIDES.md` (start from `core/templates/OVERRIDES.md.template`). If it keeps proving useful, propose it for everyone and turn it into general wording.

## Making a suggestion

- Keep each suggestion to **one idea**. Open separate issues or pull requests for separate ideas.
- Explain why it helped.
- Say which profile it touches: **core**, `software-project`, `document-records`, **both profiles**, or **setup**.
- For a pull request, add a line under the upcoming version in `CHANGELOG.md` and fill in the checklist.

## Keep private information out

GitHub issues and pull requests are public. Never include private information: no names, contact details, addresses, domains, machine names, private file paths, business or household records, passwords, or tokens.

For security problems, send only a private report, as described in [SECURITY.md](SECURITY.md).

Every change must pass `scripts/scan-personal-info.sh`. Before opening a pull request, run:

```bash
scripts/scan-personal-info.sh
scripts/scan-personal-info.sh --history
```

The second command also checks commit messages.

Each person keeps their own personal-info denylist local and never commits it. Copy `scripts/personal-info-denylist.example.txt` to the gitignored `scripts/personal-info-denylist.local.txt`, or set `PERSONAL_INFO_DENYLIST` to a private list outside the repository. The scanner warns if it has to fall back to the example list. The copyright holder's name is allowed only on the `Copyright (c) <year> <holder>` line in `LICENSE`; `PERSONAL_INFO_ALLOW_HOLDER` can override that allowed name locally.

## How changes land

The GitHub repository is a **read-only publish mirror**. Maintainers review issues and pull requests on GitHub. They do not merge pull requests directly on GitHub.

1. Maintainers review the suggestion on GitHub and may ask questions there.
2. They apply accepted changes to the upstream repository, crediting the contributor with a `Co-authored-by:` trailer.
3. They publish the change back to GitHub and close the pull request with a link to the landed commit. Issues are closed with the same kind of link.
4. Merged changes are recorded in [CHANGELOG.md](CHANGELOG.md) and published in a tagged release.

## Review timing

Maintainers aim to acknowledge new issues and pull requests within about a week. Not every suggestion will be accepted; some are useful but specific to one setup, and those are best kept in your overrides file.

## Releases

Every tagged version ships with release notes on GitHub and on the upstream host in the same landing. The release notes match the corresponding entry in CHANGELOG.md.
