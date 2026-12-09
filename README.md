# Redmine Automation

[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](https://github.com/Arean82/redmine_automation)
[![Redmine](https://img.shields.io/badge/redmine-%3E%3D6.0-blue?logo=redmine&logoColor=%23B32024&labelColor=f0f0f0)](https://www.redmine.org)
[![Ruby](https://img.shields.io/badge/ruby-%3E%3D3.2-red?logo=ruby&logoColor=white)](https://www.ruby-lang.org)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

*Developed and maintained by **Arean Narrayan** (<arean@synorastudio.in>)*

---

## Overview

**Redmine Automation (`v1.0.0`)** is an enterprise-grade, no-code workflow automation engine for **Redmine 6.0+ & 7.0+**. Build deterministic, auditable automation rules using **Triggers → Conditions → Branches → Actions**, complete with **RQL (Redmine Query Language)** expressions, **Smart Values**, scheduled jobs, and incoming/outgoing webhooks.

---

## Architecture & Capabilities

### 1. Triggers (Event, Schedule & Webhook)
- **Issue Lifecycle:** Issue created, updated, deleted, assigned, moved, or transitioned.
- **Comments & Relations:** Comment created/edited/deleted; issue relation created/deleted; field value changed.
- **Time Tracking:** Spent time logged, edited, or deleted.
- **Manual & External:** Manual trigger from the issue menu, recurring **Scheduled** rules, and **Incoming Webhooks** (external HTTP calls).

### 2. Conditions & RQL
- **Native Filters:** Standard Redmine issue filter conditions and scope conditions.
- **RQL Conditions:** Expression-based evaluation (`AND` / `OR` logic).
- **Related Items:** Gate rules on parent, sub-tasks, or linked issues by presence, count, or RQL.

### 3. Branches
Execute downstream actions against:
- Current issue, Parent issue, Sub-tasks, Linked issues, or Newly created issue.

### 4. Actions (17 Built-In)
- **Issues & Comments:** Create issue / sub-task, Clone, Edit issue / comment, Comment, Assign, Delete issue.
- **Attachments & Links:** Add attachment, Delete attachments, Link issues, Delete issue links.
- **Tracking & Collaboration:** Log work, Manage watchers, Send notifications / webhooks.

---

## Installation

```bash
cd /path/to/redmine   # your Redmine home directory (or cd $REDMINE_HOME)
```

Requires Redmine 6.0 or newer. No Node.js/npm is needed — the compiled frontend bundles ship with the plugin.

1. Copy the plugin into your Redmine installation:
   ```bash
   git clone https://github.com/Arean82/redmine_automation.git plugins/redmine_automation
   ```
   (or unpack the release archive into `plugins/redmine_automation`)

2. Install the plugin's gem dependencies (`httparty`):
   ```bash
   bundle install
   ```

3. Run the plugin migrations:
   ```bash
   bundle exec rake redmine:plugins:migrate RAILS_ENV=production
   ```

4. Restart Redmine:
   ```bash
   sudo systemctl restart redmine
   ```

5. Configure the plugin under **Administration → Plugins → Redmine Automation plugin → Configure** (see below).

6. Enable the **Automation** module per project (**Project → Settings → Modules**) and grant roles the permissions `view_automation_rules` and `manage_automation_rules`.

7. Schedule the background jobs — there is no internal thread, so recurring work needs cron (or a systemd timer):
   ```cron
   # Run scheduled automation rules (match the scheduler interval setting)
   */5 * * * * cd /path/to/redmine && RAILS_ENV=production bundle exec rake redmine_automation:run_scheduled_triggers

   # Prune audit logs older than the configured retention
   30 2 * * * cd /path/to/redmine && RAILS_ENV=production bundle exec rake redmine_automation:purge_logs
   ```

### Uninstall

```bash
cd /path/to/redmine   # your Redmine home directory (or cd $REDMINE_HOME)
bundle exec rake redmine:plugins:migrate NAME=redmine_automation VERSION=0 RAILS_ENV=production
rm -rf plugins/redmine_automation
```
Then restart Redmine.

---

## Configuration

Configure global engine behavior under **Administration → Plugins → Redmine Automation plugin → Configure**:

| Setting | Default | Description |
| :--- | :--- | :--- |
| **Scheduler Enabled** | `1` | Enables or disables recurring scheduled automation rules. |
| **Scheduler Interval / Unit** | `5 minutes` | Polling frequency for scheduled rules. |
| **Log Retention (Days)** | `30` | Number of days to retain automation execution audit logs. |
| **Webhook Timeout (s)** | `10` | HTTP timeout for outgoing webhook actions. |
| **Webhook Allowed Hosts** | *(empty)* | Optional allowlist of permitted webhook target hosts. |
| **Debug Mode** | `0` | Enables verbose diagnostic logging for rule troubleshooting. |

---

## Changelog

### 1.0.1

**Fixed**

- **Comment deletion trigger** — `IssueCommentDeleted` never fired on Redmine 6.0, where the journal is destroyed; works on 6.0 and 6.1.
- **Editor bundles** — registered at boot when the asset manifest lacks them, so the editor loads after a plugin copy.

- **Editor authentication** — the editor's `.json` endpoints (`automation_nodes`, `update_nodes`) were treated as REST API calls, so Redmine skipped the session and answered `401` with a `WWW-Authenticate` challenge. Browsers showed a repeated username/password prompt and saving a rule failed with `403`. They now use session authentication; the endpoints keep working for API-key clients where an API is intended.
- **`IssueCommentDeleted` trigger** — never fired. Core Redmine keeps the journal record when its notes are cleared, so the previous `persisted?` guard returned early on every update. The trigger now fires when a journal that had notes is saved with blank notes.
- **Rule show page** — the rule payload is rendered escaped, and the page provides the contextual actions menu (open, pipelines, edit, copy, enable/disable, delete).
- **Rule list pagination** — the index action computed the page slice and discarded it; the query is now limited and offset.
- **List partial** — renders the `entries` local it is given instead of reading the controller ivar.
- **Payload contract** — `project_id` is sent as the numeric project id, matching the declared `number | null` frontend type.

**Testing**

- RSpec: 222 examples, 0 failures (plugin loaded in isolation).
- Cypress: 15 examples, 0 failures (editor and rule CRUD suites).
- Added request specs for the nodes endpoint (session auth, no auth challenge) and the rule show page (mount point, escaped payload, actions menu).

**Documentation**

- Installation documents `bundle install`, the project module and role permissions, and the cron entries required for scheduled rules and log pruning; added an uninstall section.
- Removed a hardcoded path from the user manual and clarified who can use the editor.
- Corrected a stale Redmine version comment in the CI workflow.

---

## Author & Maintainer

- **Arean Narrayan** — [arean@synorastudio.in](mailto:arean@synorastudio.in)  
  GitHub: [@Arean82](https://github.com/Arean82/redmine_automation)

---

## License

Distributed under the **GNU General Public License v3.0 (GPLv3)**.
