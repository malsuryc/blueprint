---
name: verify-app
description: "Project-local verification workflow for {{PROJECT_NAME}}. Customize with concrete end-to-end smoke checks, browser viewports, or numerical invariants."
---

# Verify {{PROJECT_NAME}}

Run after implementing a slice that affects user-visible behavior, runtime boundaries, or core invariants.

## 1. Mechanical Tier Gate

```bash
./scripts/verify-tier.sh
```

## 2. Targeted Runtime / Visual Check

Replace these placeholders with the smallest high-signal verification steps for this repo:
- Start local server or run CLI binary against a deterministic fixture.
- Verify critical assertions (HTTP status, numerical error tolerance, or desktop + compact browser viewport check with zero console errors).

## 3. Evidence Stop Rule

If two focused attempts fail due to host/environment mechanics rather than product behavior, stop looping and report the exact blocker + nearest passing check.
