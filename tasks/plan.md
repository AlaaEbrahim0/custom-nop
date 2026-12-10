# Production deployment recovery plan

## Overview
Keep both Horology and nopCommerce's DefaultClean theme in the production package, and catch stale/incompatible theme rendering during post-deploy verification. Production theme choice stays manual.

## Task list
1. Require both themes in publish output; do not change production DB settings.
2. Strengthen the deployment probe to confirm Horology renders when selected and fail visibly on HTTP errors.
3. Validate workflow syntax, build, commit, push, and inspect resulting GitHub Actions publish/deploy run and production response.

## Risks
- Stale `ModernStore` content may remain on host; it must not be selected because its views target removed 5.00 APIs.
- Production verification expects the operator to select Horology before deploy verification succeeds.

## Acceptance
- Main push runs publish/deploy job.
- Both themes exist in publish output, with no production DB writes by workflow.
- CI deployment probe verifies HTTP 200 and Horology output; run logs show deployment completion.
