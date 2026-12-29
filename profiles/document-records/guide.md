# File History for Documents and Records
*A simple guide to keeping your family documents and financial files clean, current, and safely backed up, while your Grok bots handle all the version history behind the scenes.*

This is the guide for the **document-records** profile. It builds on the shared principles in [`core/PRINCIPLES.md`](../../core/PRINCIPLES.md). Templates for the folder layout, the change log, and the bot rules are in [`templates/`](templates/).

---

## How This Setup Works

When you revise budgets, tax sheets, and account summaries over and over, it is easy to end up with confusing copies like `Budget_v3_final_REAL.xlsx`. This setup solves that by splitting your files into two places:

1. **One clean shared folder for you and your family** (in **iCloud Drive** or **Dropbox**, your choice). It holds **only the current version** of each file, never "v2" or "final" copies.
2. **A hidden history vault on your host computer (an always-on machine, or your laptop)** (run by a free tool called **Forgejo**). Only your Grok bots touch it. Every time a bot updates a file, it saves a permanent record of what changed and why, then copies the fresh file into your shared family folder.

You never have to manage versions yourself. You just ask your Grok bot in plain English to explain changes, show an older date, or undo a mistake.

### Four Terms in Plain English
- **Git:** A free system that tracks every change ever made to a folder of files so nothing is ever lost.
- **Repository (repo):** The private folder where Git stores your files and their complete change history.
- **Commit:** One saved snapshot in Git history, paired with a short plain-English note explaining what changed and why.
- **Tailscale:** A free, private encrypted network that lets your cloud Grok bots reach your home computer safely without opening it to the public internet.

---

## The Design

1. **One Shared Family Folder (iCloud Drive or Dropbox):** Pick whichever you prefer. Both work the same way.
   - **iCloud Drive:** Share one folder with per-person permissions (*View Only* for family; *Can Make Changes* for you and optionally one backup person).
   - **Dropbox:** Share one folder with *Can view* for family and *Can edit* for you (and an optional backup person). Bonus: Dropbox has a built-in **Grok Bot connector**, so your bot can read and update the shared folder directly.
2. **History Stays Out of Sight in Forgejo:** Forgejo is a free, open-source, self-hosted Git server running on your host computer (an always-on machine, or your laptop). Your family never sees it and never needs an account. When a bot changes a file, it commits the update with a plain-English message (date, file, what changed, why, and the source; for example, *"Updated December brokerage balances from the brokerage statement"*), then copies the current file into your shared folder. **The repository is the real record; the shared folder is a live mirror.**
3. **Ask Your Bot Instead of Hunting for Old Files:** You never dig through archives. Ask things like *"What changed in the budget since November?"*, *"Show me the tax file as it was on March 1"*, or *"Undo yesterday's change."* Your bot reads history, answers in plain English, or restores the file and updates the shared folder.
4. **Drafts First for Big Changes:** For significant updates, your bot puts the proposed file in a private **Drafts for Review** folder first. Once you approve, the bot commits the change and mirrors it to the family folder. Small routine updates can follow rules you set up front, with only unclear items sent to you.
5. **Best File Formats:** Keep frequently changing numbers in CSV or simple spreadsheets when possible so line-by-line changes show up automatically. Excel (`.xlsx`) and PDF files are completely fine to store and restore. Git just cannot show line-by-line differences inside them, so your bot compares versions by opening both files.
6. **Accounting Apps Stay the Source of Truth:** Apps like QuickBooks or Xero already keep their own audit trail. Your bots update the accounting app itself and save only exports and reports in the repository, never a second copy of the books.
7. **Month-End and Quarter-End Closes:** At each close, the bot labels the repository with a permanent marker called a **tag** (for example, `close-2026-12`) and saves a PDF snapshot of your key reports.
8. **Sensitive Data & Security:** Keep full account numbers, Social Security numbers, and passwords out of your files. Give bots access only to the repos and apps they need, and turn on two-step sign-in on your Apple ID, Dropbox (if used), and financial accounts.

---

## View 1: What You and Your Family See

This is the only folder you or your family ever need to open. It works the same whether you host it in **iCloud Drive** or **Dropbox**, and every file inside is the latest version. *(All file names below are examples.)*

```text
Family Records/                          ← Shared (You + optional backup: Edit; Family: View only)
├── Budget/
│   └── 2026 Budget.xlsx                 (example)
├── Taxes/
│   └── 2026/
│       ├── 2026 Tax Prep Checklist.pdf  (example)
│       └── 2026 Estimated Payments.csv  (example)
├── Accounts/
│   └── Balances.xlsx                    (example)
├── Insurance/
│   └── Home & Auto Policies Summary.pdf (example)
└── Reports/
    └── Monthly/
        └── 2026-12 Summary.pdf          (example)

Drafts for Review/                       ← Private (Only YOU can view & edit; not shared with family)
└── 2026 Budget (proposed Q4 update).xlsx (example)
```

| Folder | Who Can View | Who Can Edit | iCloud Drive Setting | Dropbox Setting |
| :--- | :--- | :--- | :--- | :--- |
| **Family Records/** | You, optional backup, family members | You (+ optional backup) | *Can Make Changes* (you) / *View Only* (family) | *Can edit* (you) / *Can view* (family) |
| **Drafts for Review/** | Only you | Only you | Keep outside shared folder (private) | Keep outside shared folder (private) |

A fill-in version of this layout is in [`templates/folder-tree.template.md`](templates/folder-tree.template.md).

---

## View 2: Behind the Scenes — What the Bots Do in Forgejo

Your bots work inside a private Forgejo repository on your host computer (an always-on machine, or your laptop). Your family never sees this folder.

### Repository Layout *(example structure)*
```text
family-records/                          ← Private Git repository in Forgejo (bots + you only)
├── budget/
│   └── 2026-budget.xlsx                 (example)
├── taxes/
│   └── 2026/
│       ├── 2026-tax-prep-checklist.pdf  (example)
│       └── 2026-estimated-payments.csv  (example)
├── accounts/
│   └── balances.csv                     (example)
├── insurance/
│   └── home-auto-policies-summary.pdf   (example)
├── reports/
│   └── monthly/
│       └── 2026-12-summary.pdf          (example)
├── drafts/
│   └── 2026-budget-q4-proposal.xlsx     (example)
├── CHANGELOG.md                         ← Running plain-English log appended on every change
└── README.md                            ← Short index kept up to date by the bot
```

### Example Commit History *(sample entries)*
- `2026-12-28 | accounts/balances.csv | Updated December brokerage balances from the brokerage statement (+4,120 net deposit and dividend reinvestment).` *(example)*
- `2026-12-20 | budget/2026-budget.xlsx | Adjusted Q4 utility and property tax lines after reviewing November actuals; approved by owner from drafts/.` *(example)*
- `2026-12-15 | taxes/2026/2026-estimated-payments.csv | Logged Q4 estimated tax payment confirmation from the payment receipt.` *(example)*
- `2026-12-02 | reports/monthly/2026-11-summary.pdf | Saved November close PDF report exported from the accounting app.` *(example)*

**Example Close Tag:** `close-2026-12` marks the exact commit when December's books were closed, alongside the saved PDF snapshot `reports/monthly/2026-12-summary.pdf`. *(example)*

### How an Update Flows
```mermaid
flowchart LR
    A[Source or Accounting App] --> B[Bot updates file in repo or drafts/]
    B --> C{Significant change?}
    C -- Yes --> D[You review and approve in Drafts for Review]
    C -- No, routine --> E[Bot commits with plain-English message]
    D --> E
    E --> F[Bot mirrors current file to iCloud Drive or Dropbox]
    F --> G[Nightly single-file git bundle backup]
```

1. **Gather:** A bot pulls numbers from an accounting app export or statement.
2. **Draft or Update:** For significant changes, the bot saves a draft in `drafts/` (and your private *Drafts for Review* folder) and asks for your okay. Small routine updates follow your standing rules.
3. **Commit:** Once approved (or routine), the bot saves a commit in Forgejo with a plain-English message and adds a line to `CHANGELOG.md`.
4. **Mirror:** The bot copies only the current file into your shared iCloud Drive or Dropbox folder.
5. **Back Up:** Every night, a scheduled job packs the entire repository history into one backup file and saves it offsite.

### How Your Questions Map to Bot Actions
- **"What changed in the budget since November?"** → The bot reads the commit history and `CHANGELOG.md` since November, checks line-by-line differences (or opens both Excel versions to compare), and gives you a plain-English summary.
- **"Show me the tax file as it was on March 1."** → The bot pulls the exact March 1 snapshot from Git history and shows it to you (or places a temporary copy in *Drafts for Review*) without touching today's live file.
- **"Undo yesterday's change."** → The bot restores the previous version from Git history, saves a new commit explaining why it was restored, and re-mirrors the restored file to your shared folder.

---

## If You'd Rather Not Run a Server

You do not have to host Forgejo yourself. A **private GitHub repository** works the same way for your Grok bots and removes the need to keep a computer running or update server software. The tradeoff is simple: your file history lives on GitHub's servers instead of only in your house.

---

## Laptop variant

If your host is one laptop that sleeps, the same records setup works with these differences:

- The laptop is the only writer.
- Use local repositories, and a framework clone pinned to a release tag.
- Live documents may sync through iCloud Drive or Dropbox, but never put a live repository in iCloud Drive or Dropbox.
- The offsite copy is a private GitHub remote, or git bundles copied to the cloud drive, made while the laptop is awake, plus Time Machine or the operating system's backup.
- Scheduled jobs and the weekly check run while the laptop is awake; a missed run happens once after wake and never piles up.
- Nothing happens while it is asleep.
- Moving up: push all branches and tags, or `git bundle create … --all`, clone on the new host, verify `git log`, then move jobs and update the writer in the team file.

---

## Technical Appendix: Always-On Computer and Forgejo Setup
*Hand this section to your Grok bot (or whoever helps you install it) to set up the backend step by step. The steps below use a Mac; on Linux, use your package manager or a container instead of Homebrew, and a scheduled backup tool instead of Time Machine.*

1. **Install Forgejo**
   - On a Mac, install via Homebrew (`brew install forgejo`) or run it in a container (Docker / OrbStack).
   - Store Forgejo's database and Git repositories on the computer's **internal drive** in a normal local folder (for example, `~/forgejo-data/`).
   - **Critical rule: never put live Git repositories or Forgejo's database inside iCloud Drive or Dropbox.** Cloud sync tools sync one file at a time, can offload files to save disk space, and create conflicted copies, which can corrupt Git repositories and databases. Only the current-file mirror and single-file nightly bundle backups belong in iCloud Drive or Dropbox.
2. **Make the Computer Always-On**
   - On a Mac, in **System Settings → Energy** (or **Battery / Lock Screen**), turn off automatic sleep.
   - Enable **Start up automatically after a power failure**.
   - Configure Forgejo to start automatically at boot or login (for example, `brew services start forgejo` or a `launchd` service).
   - Plug the computer into a small **UPS (uninterruptible power supply / battery backup)** if possible to protect against brief outages and surges.
3. **Set Up Secure Remote Access (Tailscale)**
   - Install **Tailscale** (free plan) on the computer and join it to your private Tailscale network.
   - Cloud Grok bots and your own devices connect to Forgejo over Tailscale's encrypted private address. **Do not** open ports on your home router or expose Forgejo to the public internet.
4. **Create Forgejo Accounts & Bot Token**
   - Create one **admin account** for yourself.
   - Create a separate **bot user account** and generate a personal access token scoped **only** to the repositories the bot needs (for example, `family-records`).
   - Store the token in your **Grok Bot secret vault**. Never paste tokens or passwords into chat or commit them to a file.
5. **Initialize the Repository**
   - Create one private repository (for example, `family-records`) with the folders from your folder layout, plus `drafts/`, `CHANGELOG.md`, and `README.md`.
6. **Set Up Local + Offsite Backups**
   - **Local:** On a Mac, enable **Time Machine** to an external USB drive for fast local restores. On Linux, use a local backup tool or scheduled snapshots.
   - **Offsite:** A drive sitting next to the computer can be lost in the same event (fire, theft, power surge, water). Add an offsite copy using either:
     - **Option A (Nightly Git Bundle):** A nightly scheduled job runs `git bundle create <repo>-YYYY-MM-DD.bundle --all` (which packs the entire repository and all history into a single file) and copies that single file into a private backup folder in iCloud Drive or Dropbox. Single files sync safely.
     - **Option B (Cloud Backup):** Run an automatic offsite backup service such as **Backblaze**.
   - **Test a restore once** right after setup (clone from a `.bundle` file into a temporary folder) to confirm your backups actually work.
7. **Monthly Maintenance**
   - Check for Forgejo updates once a month (`brew upgrade forgejo` or pull the latest container image). Always verify you have a fresh backup before updating.
