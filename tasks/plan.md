# Production deployment recovery plan

## Overview
Make every production deploy select the shipped Horology theme, disable customer theme switching, and catch the previous Razor compilation failure during post-deploy verification.

## Task list
1. Update production `Setting` rows using the existing SQL connection secret; require both expected rows and verify values.
2. Strengthen the deployment probe to confirm the Horology theme is rendered and fail visibly on HTTP errors.
3. Validate workflow syntax, build, commit, push, and inspect resulting GitHub Actions publish/deploy run and production response.

## Risks
- The workflow writes two production settings. Update only exact setting names and fail unless each already exists.
- Production can remain unhealthy if the host deploy fails after settings update; preserve the deployment logs and report exact failing step.

## Acceptance
- Main push runs publish/deploy job.
- Production settings select Horology and disallow theme switching.
- CI deployment probe verifies HTTP 200 and Horology output; run logs show deployment completion.
