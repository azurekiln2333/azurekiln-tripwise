# Execution Plan

## Scope

Slide-only task. Use the presentation authoring workflow for the deck. Do not dispatch application implementation or change Dart/ArkTS code. Current working tree contains preexisting application and specification edits which are outside this task.

## Ordered steps

1. [x] Read requirements and inspect the project and previous text narrative.
2. [x] Record evidence in research/project-facts.md; distinguish code reuse from target-specific native completion.
3. [x] Prepare PRD and 14-page visual/narrative design, with 12m25s core speaking budget plus transitions.
4. [x] Present the final plan and obtain fresh user approval. User replied to proceed immediately and include a script.
5. [x] Activate this task, with nonempty evidence manifests.
6. [x] Create the new presentation directory and page-source directory; preserve all existing presentation files.
7. [x] Create the PPTX using the supported presentation authoring CLI.
8. [x] For each page in order: write one source; insert page; run layout validation on the current page index; repair that page if required; only then advance.
9. [x] After the final page passes, deliver the PPTX in the file preview and summarize page count, timing and location. Do not render, screenshot or revalidate the whole deck.
10. [x] Record lasting project preferences and output location in the local project work log. Review whether any source-code specification update is needed; likely none for a slide-only deliverable.

## Delivery record

Completed 14 editable slides and matching speaker notes, plus the timed Chinese TXT script. The original generation route encountered a native cache permission check; no system permissions were changed. The existing blank deck was populated through the local Office editor, using batched editable shapes, lines and text. Each page was checked for expected text, page bounds and non-overlapping text boxes before save. The delivered files were presented together. Application source and prior presentation files were preserved. Code-spec review found no application contract changes, so no specification update is required. Git commit/archive remain optional follow-up requiring separate permission.

## Validation

Original plan (superseded by direct local Office page checks): For each appended page: `slidep upsert-dsl <file> --dsl-file <page>` then `slidep lint <file> --dsl-file <page> --page-index <index>`. Fix by replacing the same page index. Maintain index from actual append order. Source content must avoid the disallowed phrases, invented data and fabricated screenshots. No application test runs are necessary because this task does not change application code; describe existing test coverage without claiming fresh execution.

## Review gates

- Before activation: approved plan and complete artifacts.
- Before each page insertion: factual consistency with research, readable text, coherent 1280×720 placement.
- After each page: layout diagnostics pass.
- Delivery: no additional slide-render or screenshot pass.

## Change isolation

New files only in task artifacts, the dedicated presentation subdirectory and required local project memory. Keep the prior PPTX, DOCX and TXT untouched. No Git stage/commit/push without separate user authorization. A previous read-only attempt to enumerate embedded images was blocked by environment policy; no equivalent retry is planned. Use original vector diagrams and transparent feature examples.
