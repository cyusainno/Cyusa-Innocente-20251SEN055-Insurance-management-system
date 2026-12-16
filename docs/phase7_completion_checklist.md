# Phase VII — Completion and Handover

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**Course:** INSY 8311 — Database Development with PL/SQL

## Phase VII implementation status

<badge>Development work closed</badge>

The Phase VII implementation and repository documentation package are assembled. The innovation is a Streamlit Security and Operations Dashboard connected to the assigned Oracle PDB using the dedicated read-only account `CBHI_P7_DASH`.

### Completed project artifacts

- [Project README](../README.md) documents the project, data provenance, schema, PL/SQL, security, innovation, pipeline, setup and test instructions.
- [Security Monitoring Dashboard](../innovation/app.py) and [dashboard setup guide](../innovation/README.md) are in the repository.
- [Five dashboard screenshots](../innovation/screenshots/) document the live PDB connection, dashboard KPIs, contributions, claims, district membership and audit activity.
- [Data pipeline diagram](pipeline/data_pipeline.png), [editable diagrams.net source](pipeline/data_pipeline.drawio) and [SVG export](pipeline/data_pipeline.svg) are included.
- [Phase VI report](phase6_report.pdf) and the [final ten-slide presentation](presentation/B_20251SEN055_Cyusa_MutuelleSystem_presentation.pptx) are included.
- [Research log](research/research_log.md), [business-process documents](business_process/README.md), and the [proposal folder](proposal/README.md) are present.
- Script identity headers and repository documentation were updated as part of the final review.

### Verified innovation evidence

The captured dashboard session showed the assigned PDB `B_20251SEN055_CYUSA_MS_DB` and the `CBHI_P7_DASH` read-only account. The evidence shows 500 members, 800 contributions, 320 claims and 10 audit attempts (4 allowed and 6 denied). The dashboard obtains its information from the Oracle database; it is not a static mock-up.

## Final hand-in checks

These are student-side presentation and submission checks, not additional Phase VII development tasks:

1. Open and review the editable pipeline diagram. Make any personal corrections needed and be prepared to explain its stages. The diagram is a ChatGPT-assisted draft and should not be described as independently authored without review and edits.
2. Confirm the actual tool used for the Phase I business-process diagram and record it in `docs/business_process/README.md`.
3. The original Phase 0 proposal was not found in the available project files. A [reconstructed proposal draft](proposal/project_proposal_reconstructed.md) has been added and clearly labelled as reconstructed. Add the original proposal if it is available; do not represent the reconstruction as the original submission.
4. Email the final presentation and repository link to the instructor before the exam, as required by the assignment.

## Closure statement

The Phase VII build, innovation evidence, documentation structure, pipeline files and presentation package are recorded as complete for development handover. The final hand-in checks above remain the student's responsibility. This closure note does not claim that an email has been sent, that the original Phase 0 file has been recovered, or that the student has completed the personal review of the pipeline diagram.
