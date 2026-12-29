# Folder Layout — [Name of your records]

**Framework version:** [version]
**Profile:** document-records

Fill in the bracketed parts. Keep folder names short and stable, because the bots match the shared folder to the repository by name.

## Shared folder (what you and your family see)

Location: [iCloud Drive | Dropbox] / [shared folder name]

```text
[Shared folder name]/                 ← Shared (You + optional backup: Edit; Family: View only)
├── [Folder 1, e.g. Budget]/
├── [Folder 2, e.g. Taxes]/
│   └── [Year, e.g. 2026]/
├── [Folder 3, e.g. Accounts]/
├── [Folder 4, e.g. Insurance]/
└── Reports/
    └── Monthly/

Drafts for Review/                    ← Private (only you; not shared with family)
```

| Folder | Who can view | Who can edit |
| :--- | :--- | :--- |
| [Shared folder name]/ | You, optional backup, [family members] | You (+ optional backup) |
| Drafts for Review/ | Only you | Only you |

Only current files go here. Never "v2", "final", or dated duplicate copies.

## Private repository (what the bots use)

Location: Forgejo on [host computer: an always-on machine, or your laptop], repository `<org>/[records-repo]` (private)

```text
[records-repo]/
├── [folder-1]/
├── [folder-2]/
├── [folder-3]/
├── [folder-4]/
├── reports/
│   └── monthly/
├── drafts/
├── CHANGELOG.md
├── FRAMEWORK_OVERRIDES.md
└── README.md
```

Never put this repository, or Forgejo's data, inside iCloud Drive or Dropbox.
