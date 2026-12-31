# Database contract and offline landing-page preview

The 2017 PHP application is a historical project, not safe for production. The supplied database script is independently authored from the names referenced by the existing code. It contains **no records**, users, credentials, exam attempts or external datasets.

## Proposed schema (issue #3)

[db/schema.sql](../db/schema.sql) creates three InnoDB tables in an already-created empty database:

| Table | Columns referenced by the original source |
| --- | --- |
| signup | id, name, email, pass, img |
| category | id, cat_name |
| questions | id, cat_id, ques, ans1, ans2, ans3, ans4, ans |

The table relationships come from the original category and question reads. The answer convention is inferred from the four radio buttons in `ques_show.php`: values 0–3 represent options 1–4, while 4 is an unanswered submission sentinel and is **not** a valid database answer index. The reconstructed schema adds unique email/name keys and a category foreign key. The `pass` field has room for a modern password hash, but the historical application would need a secure authentication migration; the schema does not enforce that hashing procedure.

Run the database-only regression with Docker and Bash:

```bash
bash tests/check-schema.sh
```

This creates one temporary MariaDB 10.11 container with a randomly generated throwaway credential, no published database port and no persistent database volume. It checks all three tables are initially empty, the column contract, a fictional quiz question, and rejection of an unknown category or invalid answer index. It does not import historical material or run the old signup, login, quiz or upload handlers. The container is removed at completion.

## Screenshot (issue #2)

The repository has old screenshot files under `screens/`. Their contents and rights are not verified here. A fresh, narrowly scoped screenshot can be generated without running the application backend:

```bash
bash tests/capture-landing-preview.sh
```

Requirements: PHP CLI, Python 3, Chromium-compatible Google Chrome, curl and an available loopback port 8765. The script copies only the unchanged landing-page markup and two stylesheets into a temporary directory, renders static HTML locally and captures the blank forms at 1365×960. No old images or backend handlers are served; no data is entered or submitted and no public server is deployed. The output is `artifacts/oet-landing-page.png` (ignored by Git).

In [Actions → Independent schema and landing preview](https://github.com/Akshat4112/online-examination-tool/actions/workflows/independent-fixture.yml), download the short-lived `offline-landing-preview` artifact for a passing run. This is a landing-page-only screenshot, not a fully functional application demo or a replacement for verified screenshots of authenticated workflows.

## Remaining work before application execution

Authentication, parameterized data access, authorization, session management, form validation, escaping, upload restrictions and supported runtime migration need independent tests. Do not start the old app with real account details or upload files. An original database, migration plan, supported production stack or fully functional preview is **not** supplied or implied.
