# docker-ci-aws-templates

Tested templates to containerize an application, automate its CI/CD pipeline and deploy it to AWS.
Everything here is built from generic example apps and verified end to end before it is documented.

## Modules

| Module | What it covers |
|--------|----------------|
| `docker/` | Production-ready Dockerfile and docker-compose for one service (Python and Node.js) |
| `ci/` | CI pipeline with lint, test, build and image publishing (GitHub Actions and Jenkins) |
| `aws-deploy/` | Automated deploy to an existing AWS ECS service or EC2 instance, using GitHub OIDC (no long-lived keys) |
| `ops/` | Intake, delivery and scope material for client work |

## Quick start

_Coming soon, one section per module._

## Hire me

These templates are the base of my Fiverr gig: _link added at publish time_.

## About

Personal project, independent of any employer. No employer code, clients or documentation are used here.
Released under the MIT license.
