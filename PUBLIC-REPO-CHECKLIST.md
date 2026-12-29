# CareFlow — Public Repository and Release Checklist

This checklist tracks repository hygiene, security, CI/CD, infrastructure
validation, and publication readiness. Mark a task complete only when evidence
is available.

## 1. Repository hygiene

- [ ] Confirm `main` is synchronized with `origin/main`.
- [ ] Resolve outstanding local Git merge or rebase conflicts.
- [x] Confirm `.github/CODEOWNERS` identifies the actual repository owner (`@DataOpsInnovator`).
- [x] Remove obsolete or duplicate CODEOWNERS files; `.github/CODEOWNERS` is canonical.
- [x] Select and add the root `LICENSE` using Apache-2.0.
- [ ] Review `CHANGELOG.md` and set the release date only when publishing.
- [ ] Replace remaining repository placeholders.
- [ ] Review README links, badges, and repository paths.
- [ ] Verify `.gitignore` covers Terraform plans, state, secrets,
      local credentials, and build artifacts.
- [ ] Confirm no unintended files are tracked.

## 2. Security and sensitive data

- [ ] Review current repository files for credentials and secrets.
- [ ] Review Git history for previously committed secrets.
- [ ] Confirm no private keys, certificates, Terraform state, Terraform plans,
      or real environment files are exposed.
- [ ] Confirm all healthcare data is synthetic.
- [ ] Confirm no PHI or proprietary third-party material is included.
- [ ] Run Trivy filesystem scanning.
- [ ] Run Checkov Terraform scanning.
- [ ] Review findings and document accepted exceptions.
- [ ] Review third-party GitHub Actions and pin mutable references
      to reviewed versions or commit SHAs.
- [ ] Enable GitHub secret scanning and push protection where available.
- [ ] Enable Dependabot security updates and alerts.

## 3. CI/CD validation

- [ ] Run `make validate`.
- [ ] Run `make test`.
- [ ] Verify Terraform formatting, initialization, and validation.
- [ ] Verify Helm linting and Kubernetes manifest validation.
- [ ] Verify Python tests.
- [ ] Verify security-gates workflow on the release commit.
- [ ] Verify all required workflows pass on the release commit.
- [ ] Investigate container build/sign/attest workflow failures or
      action-required states.
- [ ] Confirm container publishing is either intentionally disabled
      or correctly configured and tested.

## 4. AWS identity and infrastructure

- [ ] Review GitHub Actions OIDC trust policies.
- [ ] Confirm repository and branch/environment restrictions.
- [ ] Keep DR readiness and container publishing IAM roles separate.
- [ ] Verify least-privilege permissions.
- [ ] Confirm AWS credentials are short-lived.
- [ ] Configure and review GitHub Environments.
- [ ] Verify regional infrastructure configuration.
- [ ] Confirm Terraform remote state and locking configuration.
- [ ] Keep production credentials out of repository files.

## 5. Disaster recovery and reliability

- [ ] Run the DR readiness workflow against the final release commit.
- [ ] Verify AWS identity and regional EKS API access.
- [ ] Review backup and restore procedures.
- [ ] Review regional failover and failback runbooks.
- [ ] Distinguish readiness checks from actual recovery exercises.
- [ ] Do not claim successful regional failover without test evidence.
- [ ] Document RTO/RPO objectives as targets until experimentally validated.

## 6. GitHub repository governance

- [ ] Configure branch protection or repository rulesets for `main`.
- [ ] Require pull requests where appropriate.
- [ ] Require relevant CI status checks.
- [ ] Configure code-owner review requirements if practical.
- [ ] Enable Dependabot alerts and security updates.
- [ ] Enable vulnerability reporting through private advisories.
- [ ] Review repository Actions permissions.
- [ ] Restrict workflow token permissions to least privilege.

## 7. Release publication

- [ ] Confirm all previous checklist sections are reviewed.
- [ ] Confirm working tree is clean.
- [ ] Confirm local `main` matches `origin/main`.
- [ ] Run final validation and security workflows.
- [ ] Run final DR readiness check.
- [ ] Review the final README and architecture documentation.
- [ ] Update CHANGELOG.md with the actual release date.
- [ ] Create annotated Git tag `v1.0.0`.
- [ ] Push the tag.
- [ ] Publish GitHub Release notes.
- [ ] Verify the release page and tag are publicly accessible.

## Release claim boundaries

CareFlow is a production-oriented portfolio reference implementation.

It is not a claim of:
- HIPAA or HITRUST certification;
- operation of a real healthcare production system;
- completed regional failover or failback testing;
- validated production RTO/RPO;
- completed deployment into a regulated customer environment.

All public claims must reflect verifiable repository and test evidence.
