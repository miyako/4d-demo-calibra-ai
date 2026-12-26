# Calibra · traceable calibration for a scientific laboratory

Calibra is a native 4D desktop demonstration for an accredited calibration laboratory. It manages instruments, reference standards, revision-controlled procedures and measurement uncertainty, and it issues a numbered certificate only when every rule is satisfied.

- **Site:** https://miyako.github.io/4d-demo-calibra-ai/ (published from `site/` with Astro by [`.github/workflows/pages.yml`](.github/workflows/pages.yml))
- **Brochure (PDF):** https://miyako.github.io/4d-demo-calibra-ai/downloads/calibra-brochure.pdf
- **Brief:** [BRIEF.md](BRIEF.md) · **Assignment rules:** [INSTRUCTIONS.md](INSTRUCTIONS.md)
- **Architecture, domain model and schema:** [docs/architecture.md](docs/architecture.md)
- **Asset provenance (images, prompts, cost):** [docs/assets.md](docs/assets.md)

Everything is synthetic. Calibra is a demonstration, not a certified laboratory information system.

## Screenshots

![The Calibra workbench on first launch, captured inside the running 4D application](docs/evidence/runtime-workbench-first-window.png)

*Runtime capture from 4D 21.3 LTS: the job list after the first launch seeded a fresh data file. Outcomes come from the entity rules.*

![The guided tutorial, step 1](docs/evidence/runtime-tutorial-step1.png)

![A generated calibration certificate](docs/certificates/CAL-2026-0004.pdf)

*Certificate `CAL-2026-0004`, printed to PDF from the certificate's stored snapshot (a generated file; open it directly).*

## What it does

| Area | What is implemented |
|---|---|
| **Calibration workbench** | Job list with instrument, status, readings and live outcome (`pass`, `fail`, `review`, `incomplete`, `certified`, `void`). Select a job to see its points; enter a reading and it is validated and saved on the spot. |
| **Instrument history** | Jobs, certificates and next due dates stay linked to each serial number. A voided job is kept for the record. |
| **Measurement and uncertainty** | Combined standard uncertainty from the reference standard and the display resolution, expanded with coverage factor k = 2, and a conservative pass / fail / guard-band decision per point. |
| **Controlled certificates** | Certification checks status, completeness, reference validity and the guard band first. It then writes the certificate, the status change and the next due date in one transaction. A duplicate is rejected, and a failure rolls back. |
| **Certificate PDF** | Printed from the certificate's stored snapshot through a 4D printer form, using an explicit printing job. |
| **Guided tutorial** | Five steps through the sample jobs, with Back, Next, Start over and Close. Progress is kept in the user's preferences, so the tutorial resumes where you left it and never changes a record. |
| **Demonstration data** | Deterministic English seed: 3 customers, 3 technicians, 6 reference standards (two expired on purpose), 4 procedures (one superseded), 6 instruments, 8 jobs and 40 measurement points. Three historical jobs are certified through the production path. Seeding runs only on an empty database, and a second start changes nothing. |
| **Publication** | A static Astro site and a three-page brochure, built from the same evidence files as the README. |

## Walkthrough: the acceptance scenario

The brief's acceptance scenario is a technician certifying a job that is ready. The seeded data shows the four outcomes a reviewer should see on first launch:

1. **JOB-2026-0412**: all five readings in, every point `pass`. Select it and press **Certify job**. The result is certificate `CAL-2026-0004`, the job becomes read-only and the instrument's next due date moves forward 12 months.
2. **JOB-2026-0410**: points 4 and 5 have no reading. Certification is refused and names both points.
3. **JOB-2026-0411**: all readings in, but its reference calibrator certificate expired on 2026-11-30. Certification is refused and names `STD-T-02`. Its outcome is `fail` because some points lie outside the tolerance.
4. **JOB-2026-0401** (certified) and **JOB-2026-0399** (void): certified jobs cannot be edited, and a void job is kept for the record.

Press **Tutorial** to be guided through the same steps.

## Install and run

Requirements: 4D 21.3 LTS (build 21.100719) on macOS. The project was compiled and run with `tool4d` and the 4D application on macOS arm64. Other platforms and older builds are not tested.

1. Open `Project/Calibra.4DProject` in 4D 21.3 LTS.
2. On first launch the On Startup method seeds an empty data file and opens the workbench. Later launches change no data.

The data file lives in the 4D data folder, which is ignored by Git. A fresh clone starts from the same seed.

## Reproduce the verification

From the repository root, with 4D 21.3 LTS installed at its default path:

```bash
scripts/verify.sh
```

The script works in a scratch copy and writes only into `docs/evidence/` and `docs/certificates/`. It runs three checks:

1. compiles the whole project headlessly and reads the compile result;
2. runs the acceptance suite on a fresh scratch data file;
3. restarts on the same data file and checks that the business data is unchanged and the seed is not applied twice.

To use another tool4d build, pass its path:

```bash
scripts/verify.sh "/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"
```

The acceptance suite is `Project/Sources/Classes/CalibraTests.4dm`. Its results are in [`docs/evidence/acceptance-results.json`](docs/evidence/acceptance-results.json).

To build the site locally:

```bash
cd site
npm ci
npm run build
```

## Status, by gate

| Gate | Result | Evidence |
|---|---|---|
| Whole project compiles headlessly (tool4d 21.3, 0 errors) | **Passed** | `verify.sh` output |
| Acceptance suite on a fresh database | **46 of 46 passed** | [`acceptance-results.json`](docs/evidence/acceptance-results.json) |
| Data persists across a process restart; seed not repeated | **Passed** | [`persistence-results.json`](docs/evidence/persistence-results.json) |
| Certificate PDF written for each issued certificate (4 of 4 written; 2 of 4 inspected by eye) | **Passed** | [`docs/certificates/`](docs/certificates/) |
| First window renders with seeded data (runtime capture from the 4D application) | **Passed**, captured and inspected | [`runtime-workbench-first-window.png`](docs/evidence/runtime-workbench-first-window.png) |
| Tutorial window renders | **Passed**, captured and inspected | [`runtime-tutorial-step1.png`](docs/evidence/runtime-tutorial-step1.png) |
| Tutorial progress resumes, clamps and resets | **Passed** (acceptance suite) | `testTutorialProgress` |
| Clicking through the interface (select, type a reading, press Certify) | **Not automated.** The rules behind each button are tested directly; the buttons themselves were not clicked. | — |
| `4dlsp` syntax check | **Not run** (not provisioned in this environment) | — |
| Site builds with Astro | **Passed** (`npm run build`, 2 pages) | `site/dist` after build |
| Site is published | **Pending push.** The Pages workflow deploys `site/` on every push to `main` that touches `site/`, `docs/evidence/` or the workflow. | [pages.yml](.github/workflows/pages.yml) |

## Limitations and deferred work

- **Interface clicks are not automated.** The 4D application was launched, and a runtime capture was taken from inside it. The buttons were not driven with synthetic clicks. Each button calls methods that are tested directly.
- **Open-Meteo ambient conditions are not fetched.** The `ambientTemp` field exists, and the seed sets it to 21 °C. No HTTP request is made, so the external-integration requirement is not met.
- **NIST reference data is not used.** Traceability is recorded as text on each standard.
- **Localisation is not done.** All strings are English literals. They are not yet externalised to XLIFF.
- **Certificate numbering is `count + 1`.** This is correct for one writer. Two simultaneous writers are caught by the unique key, but that is not a locked sequence; a multi-user deployment needs a dedicated sequence.
- **Numeric comparisons in 4D.** Real comparisons treat magnitudes below about 1e-6 as zero (see [architecture.md §8](docs/architecture.md#8-findings-about-4d-numerics)). The electrical instruments are therefore modelled in millivolts. Any new quantity near that scale needs the same care.
- **Uncertainty budget is minimal.** Only the reference standard and the display resolution are combined. Repeatability, drift and temperature are not included.
- **No authentication or roles.** The demonstration has one operator.
- **Not tested on Windows or Linux.**

## Repository layout

```
Project/                         4D project (Calibra.4DProject, catalog, classes, forms, methods)
  Sources/Classes/               domain rules, entities, seed, view model, tests, PDF printing, tutorial
  Sources/Forms/                 Workbench, Certificate (printer form), Tutorial
  Sources/DatabaseMethods/       onStartup (interactive)
  Sources/Methods/               testAcceptance, persistenceCheck (headless)
docs/                            architecture, asset provenance, evidence, certificates
scripts/verify.sh                reproducible compile, acceptance and persistence checks
site/                            Astro site and brochure (built to site/dist)
.github/workflows/pages.yml      publishes site/ to GitHub Pages
```

## How this was built, and what it cost

Measured for this iteration (the brief, the assignment and the site were the starting point; the first iteration recorded only the empty project):

| Measure | Value | How it was measured |
|---|---|---|
| Work time | about 36 minutes (08:15 to 08:51, local time) | Wall-clock time from the first command of this turn to the commit, read from `date`. Includes tool waits and image generation. |
| Tokens used | about 315,000 (budget counter 15,000,000 at the start of this turn, 14,685,180 at commit) | Difference between the session token budget at the start of this turn (15,000,000) and the budget remaining at commit. This counts every model input and output in the turn, including tool results. It is a budget reading, not an invoice. |
| Image generation | $0.198 for three images, plus four timed-out calls | The cost reported by the image endpoint for each successful call. Whether the timed-out calls were billed is not shown. See [docs/assets.md](docs/assets.md). |

Tooling: 4D 21.3 LTS with `tool4d`; the `miyako/skills` 4D skill set (catalog validation, `4dcli` capture methods, `4dform` printing guidance); Astro 7 for the site; Google Chrome for the brochure PDF export.
