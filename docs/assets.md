# Asset provenance

Every raster image used by the site and the brochure, with how it was made. Prompts are visual briefs only: no source code, business analysis or brand material was sent to the image service.

## Generated images (OpenRouter image endpoint)

| File | Used by | Model | Aspect / size | Cost reported | Status |
|---|---|---|---|---|---|
| `site/public/images/hero-calibration-bench.png` | Site hero | `black-forest-labs/flux-3-image` | 16:9, 1K (1360×768) | $0.048 | Accepted |
| `site/public/images/brochure-cover.webp` | Brochure cover | `sourceful/riverflow-v2.7-pro` | 3:4, 2K (1728×2304) | $0.07426 | Accepted |
| `site/public/images/traceability-chain.webp` | Site feature area, brochure page 2 | `sourceful/riverflow-v2.7-pro` | 4:3, 1K (1152×864) | $0.076276 | Accepted |

Four calls to `sourceful/riverflow-v2.7-pro` timed out and returned no image: the 16:9 hero at 2K (twice, one retry) and at 1K, and the first attempt at the 4:3 traceability image. The 16:9 hero was then generated with `black-forest-labs/flux-3-image`; the traceability image succeeded on its second attempt. Whether the timed-out calls were billed is not shown in the returned output; it is not included in the total above.

Visual briefs (the text sent to the image model):

- **Hero**: an original editorial scene of a precision brass-and-glass pressure gauge in the foreground, with a thin warm amber line through a row of reference standards receding into the distance, on a deep navy background with a faint measurement grid. No text, no people, no logos.
- **Brochure cover**: a vertical poster composition of one measuring dial with concentric tolerance rings (green inner, amber guard band, muted red outer), on an ink-blue hairline grid, with empty space in the upper third for a title. No text, no people, no logos.
- **Traceability chain**: an isometric flat illustration of five nested hexagonal reference standards linked by amber lines, from a primary reference to a working instrument, on warm paper, in navy, teal and one amber accent. No text, no people, no logos.

## Captured images

| File | Source | Kind |
|---|---|---|
| `docs/evidence/runtime-workbench-first-window.png` (copied to `site/public/images/runtime-workbench.png`) | 4D 21.3 LTS, runtime capture of the first window after a fresh seed (`dialog_screenshot` chain from the `4dcli` skill) | Runtime |
| `docs/evidence/preview-workbench-form.png` | tool4d static template render of the form (`project_form_to_image`) | Static preview. Shows placeholder column expressions, so it is not a runtime capture. |

## Rights and use

- The generated images are original outputs of the named models for this repository. The prompts name no living person, brand or product.
- No stock imagery, third-party photographs or icons are used.
- The image service received only the visual briefs above. No credential is stored in this repository; the key was supplied through the session's connector and is not written to any file.
