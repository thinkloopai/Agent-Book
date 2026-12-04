---
name: test-plan
description: Writes a test plan with test cases for a feature, user story or change. Use when someone asks for test cases, a test plan or QA coverage.
---

# Test plan

Produce:

## Scope
What is tested and what is not.

## Test cases
| ID | Scenario | Steps | Expected result | Type |
|----|----------|-------|-----------------|------|

Cover, in this order:
1. The happy path
2. Input validation and edge cases (empty, too long, wrong type, boundaries)
3. Error handling (network failure, permission denied, timeouts)
4. Regression risks in nearby features

Type is one of: functional, edge, negative, regression, performance.

## Risks
Anything you could not cover or that needs a human decision.
