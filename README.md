# Upwind CLI SAST demo

A small, forkable repo that shows **SAST from the Upwind CLI**. The sample app is intentionally vulnerable and safe to publish. Placeholders are fake. Do not deploy the sample, and do not commit scan output.

Official behavior and flags:

- [Scanning source code for vulnerabilities](https://docs.upwind.io/code/cli/scanning-files#scanning-source-code-for-vulnerabilities)
- [Scanning from the CLI](https://docs.upwind.io/code/sast/overview#scanning-from-the-cli)

## What this demonstrates

`shiftleft file --scan-sast` scans a directory on the machine that runs the command, using the SAST rules enabled for the organization. The terminal report lists findings with severity. A pull request scan is compared with the latest CLI scan of the main branch.

When a SAST enforcement rule applies to a complete scan of the whole repository, the report ends with the rule verdict. With `--pr-id` and `--enforce-block-policy`, a block verdict fails the build.

Likely false positives, such as findings in test code, are marked in a **Note** column. `--output-sast-json` writes those findings to their own file.

The scan stays local. Upwind receives the findings plus a short snippet of the matching code, with secrets masked. `--no-console` sends nothing for the SAST scan.

## Prerequisites

1. macOS or Linux, amd64 or arm64. The [CLI overview](https://docs.upwind.io/code/cli/overview) lists those platforms. A Windows CLI build is coming next.
2. A Sensor client ID and client secret from the Upwind Console: **Access management → Credentials**. See [Credentials](https://docs.upwind.io/settings/credentials). The CLI overview calls these sensor credentials.
3. Network access to `releases.upwind.io`, `auth.upwind.io`, and `shiftleft.upwind.io` (regional hosts if the account is not in the US).
4. For a gate demo: a **SAST** enforcement rule. SAST has no default enforcement rule, so until one exists the scan reports findings and does not block. See [Rules & PR Blocking](https://docs.upwind.io/code/enforcement/overview).

Auth flags, as documented:

```bash
export UPWIND_CLIENT_ID="..."
export UPWIND_CLIENT_SECRET="..."
# Optional, required outside the US:
# export UPWIND_URI=eu.upwind.io
```

Pass them to the CLI as `--upwind-client-id="$UPWIND_CLIENT_ID"` and `--upwind-client-secret="$UPWIND_CLIENT_SECRET"`. The scripts in this repo do that. Do not commit credentials.

## 10-minute path

```bash
git clone https://github.com/<you>/upwind-cli-sast-demo.git
cd upwind-cli-sast-demo

export UPWIND_CLIENT_ID="..."
export UPWIND_CLIENT_SECRET="..."

make install-cli
make scan
make scan-json
```

![make scan findings and SAST verdict](docs/screenshots/make-scan.png)

*`make scan`: 13 findings, including the Note on `src/hash_password_test.py`, and a SAST verdict.*

![make scan-json findings and JSON path](docs/screenshots/make-scan-json.png)

*`make scan-json` writes `scan-output/sast-results.json`. Do not commit that file.*

Then open the console: switch to the **Code** focus, go to **Code scans & builds**, and open the scan. The same list is **Findings → Scans**. Scan details has a **SAST** tab. The product also shows the CLI command on that scan later; look in scan details after the scan is recorded.

![Findings to Scans on Andre's Lab](docs/screenshots/console-scans.png)

*Findings → Scans on Andre's Lab. CLI scans of this repo are triggered by the CLI.*

![Console SAST tab, first findings](docs/screenshots/console-sast.png)

*Scan details, SAST tab: 13 rows.*

![Console SAST tab, remaining findings](docs/screenshots/console-sast-lower.png)

*The same SAST tab, scrolled to the remaining findings.*

To see the gate, create a SAST enforcement rule, push `main` once so a baseline CLI scan exists, open a pull request that keeps the sample findings, and run the workflow in `.github/workflows/sast-cli.yml` after adding repository secrets `UPWIND_CLIENT_ID` and `UPWIND_CLIENT_SECRET`.

## Capability map

| Capability | Command |
| --- | --- |
| Install the CLI | `make install-cli` |
| Local SAST scan of the repo | `make scan` |
| JSON file / CI artifact | `make scan-json` |
| Send no SAST findings | `make scan-no-console` |
| Full repo vs subdirectory vs exclusions | `make scan-scope` |
| PR gate flags | `PR_ID=1 make scan-pr-gate` |
| GitHub Actions gate | `.github/workflows/sast-cli.yml` |

![make scan-no-console](docs/screenshots/make-scan-no-console.png)

*`make scan-no-console`: findings stay local, and the SAST scan has no verdict.*

![make scan-scope full repository](docs/screenshots/make-scan-scope-full.png)

*`make scan-scope`, full repository: SAST verdict `DEPLOY WITH CAUTION`.*

![make scan-scope subdirectory](docs/screenshots/make-scan-scope-subdir.png)

*`make scan-scope`, `--filename=./src`: findings, and no SAST verdict.*

![make scan-scope exclude paths](docs/screenshots/make-scan-scope-exclude.png)

*`make scan-scope`, `--exclude-paths=tests`: findings, and no SAST verdict.*

Documented local command, with the build-context flags:

```bash
./.tools/shiftleft file --filename=. \
  --scan-sast \
  --output-sast-json=scan-output/sast-results.json \
  --repository=https://github.com/<you>/upwind-cli-sast-demo \
  --branch=$(git rev-parse --abbrev-ref HEAD) \
  --commit-sha=$(git rev-parse HEAD) \
  --initiator="$(git config user.email)" \
  --upwind-client-id="$UPWIND_CLIENT_ID" \
  --upwind-client-secret="$UPWIND_CLIENT_SECRET"
```

Always pass `--filename`. If it is omitted, the CLI scans the current working directory and still reports a normal scan.

## What to look for in the report

The **SAST Scan** section lists each finding's location, rule, and CWE. Severity is Critical, High, Medium, or Low. The **Note** column marks likely false positives.

SAST uses the rules enabled for the organization. Injection, path, XSS, SSRF, and template rules look for request data from Flask, Django, or FastAPI. A function argument alone is not a request source, so those findings do not appear.

On Andre's Lab, a full scan of this sample reported these application findings:

| Severity | Rule title | Where |
| --- | --- | --- |
| Critical | SQL query built from request data | `src/app.py` |
| Critical | OS command built from request data | `src/app.py` |
| Critical | Code evaluated from request data | `src/app.py` |
| Critical | Deserializer reads untrusted request data | `src/app.py` |
| Critical | Template source built from request data | `src/app.py` |
| High | File path built from request data | `src/app.py` |
| High | Outbound request URL set by request data | `src/app.py` |
| High | TLS certificate verification disabled | `src/app.py` |
| High | XML parser allows external entities | `src/app.py` |
| Medium | HTML output includes unescaped request data | `src/app.py` |
| Medium | Password hashed with a fast digest | `src/app.py` |
| Medium | Data encrypted with a broken cipher or ECB | `src/app.py` |

Another org can have a different rule set. Re-scan after a fork and treat the terminal table as the source of truth.

This repo puts two kinds of test code in place:

- `src/hash_password_test.py` sits next to application code. The name matches `*_test.py`, and the finding is a weak password hash (CWE-916). That combination is what the Note column marks as `Likely false positive (test_code)`. A SQL string in a test file is not marked, and a name such as `lookup.test.py` does not match the test-file patterns.
- `tests/test_app.py` is inside `tests/`. Docs say SAST does not scan `test/` or `tests/`, so that weak hash should be absent.

A fabricated JSON example is in [`fixtures/sample-sast-results.json`](fixtures/sample-sast-results.json). Live output goes to `scan-output/`, which is gitignored.

## Pipeline gates

On a pull request, the workflow runs a full-repo scan with:

- `--main-branch` set to the PR base branch, so SAST findings are compared with the latest CLI scan of that branch
- `--pr-id` set to the pull request number
- `--enforce-block-policy`, so a block verdict fails the job
- `--output-sast-json`, uploaded as the `upwind-sast-json` artifact

The job log prints the CLI SAST table. The next step reprints the findings from that JSON and writes the same table to the workflow run summary. Download `upwind-sast-json` from the run page for the JSON file.

![Actions job log SAST findings](docs/screenshots/actions-job-findings.png)

*Job log, baseline scan: SAST Scan section and the start of the findings table.*

![Actions job log findings, Note, and verdict](docs/screenshots/actions-job-report.png)

*Same job log: remaining findings, the test-file Note, the SAST verdict, and the printed report.*

![Actions run summary and artifact](docs/screenshots/actions-summary.png)

*Run summary: 13 findings, the Note, and the `upwind-sast-json` artifact.*

![Actions artifact and Note row](docs/screenshots/actions-artifact.png)

*Closer view of the summary Note and the `upwind-sast-json` artifact.*

`--enforce-block-policy` applies only with `--pr-id`. `--no-console` cannot be combined with `--enforce-block-policy`.

Follow the official docs for gate behavior. On CLI v3.50.2, `shiftleft file --help` still describes `--scan-sast` as report-only. The scanning-files and SAST overview pages say a block verdict fails the command when `--pr-id` and `--enforce-block-policy` are set. Use those pages, and confirm the verdict line on a real full-repo scan.

A default-branch scan has to exist first. Until then, docs say there is no baseline and findings are reported as new.

Forks do not inherit secrets. After a fork, add `UPWIND_CLIENT_ID` and `UPWIND_CLIENT_SECRET` in the fork's GitHub Actions secrets.

## Verdicts need a full scan

Only a complete scan of the whole repository gets a SAST verdict. These get **no** verdict, so SAST cannot fail the command:

- a scan of a subdirectory (`--filename=./src`)
- a scan with `--exclude-paths`
- a partial scan (some files could not be scanned, or the scan reached 1,000 findings)

`make scan-scope` runs the full-repo, subdirectory, and exclusion cases back to back.

## Limits

- `--scan-sast` needs a directory. An archive skips SAST.
- Files larger than 5 MB are skipped.
- The scan stops after 25 minutes and uses about 200 MB of temporary disk while it runs.
- `--no-console` is available from CLI version v3.33.0.

## Console and Findings → SAST

CLI scans show in the console as triggered by the CLI, with their SAST findings. They do **not** update **Findings → SAST**. That page changes only when a connected repository is scanned.

Where to click: **Code** focus → **Code scans & builds** → select the scan → scan details → **SAST**. Docs also describe this path as **Findings → Scans**.

## What SAs should say

- The code stays on the machine. The CLI scans the directory locally. Upwind receives the findings and a short snippet of the matching code. Secret values in those findings are masked.
- `--no-console` keeps the SAST result off the console and sends nothing for that SAST scan. There is no verdict in that mode.
- Limits: directory only, files over 5 MB skipped, 25-minute stop, full-repo scan required for a verdict.
- Show results in the console under Code scans & builds, then the scan's SAST tab. Findings → SAST stays unchanged after a CLI scan.
- Pipeline blocking needs a SAST enforcement rule, a full-repo scan, `--pr-id`, and `--enforce-block-policy`.
- Windows: current CLI docs list Linux and macOS. A Windows CLI build is coming next.

## Sample layout

```
src/app.py                 request-taint and crypto patterns the enabled rules report
src/hash_password_test.py  colocated *_test.py weak hash, for the Note column
tests/test_app.py          lives in tests/, which SAST docs say is not scanned
scripts/                   one script per demo path
.github/workflows/         CI example with gate flags and secret placeholders
```

## License and safety

This is demo source with deliberate insecure patterns. Keep it private to the people running the demo, or publish it only as a labeled training sample. Never paste real customer code or live secrets into it.
