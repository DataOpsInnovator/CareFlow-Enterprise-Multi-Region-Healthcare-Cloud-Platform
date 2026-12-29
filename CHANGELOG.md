# Changelog

All notable changes to CareFlow are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Public repository governance and release-readiness documentation.
- Repository ownership configuration for the personal GitHub account.
- Expanded Terraform, Python, and secrets-related ignore rules.

### Security
- Exclude Terraform plan files and additional local infrastructure artifacts.
- Document secure AWS authentication using GitHub Actions OIDC.
- Maintain synthetic-only healthcare data and explicit compliance boundaries.

## [1.0.0] - TBD

Planned initial public portfolio release. This section is a release draft;
replace TBD with the publication date only when v1.0.0 is actually published.

### Added
- Multi-region AWS healthcare platform reference architecture.
- Terraform infrastructure modules and regional deployment structure.
- Amazon EKS and Karpenter Kubernetes platform components.
- Argo CD GitOps deployment model.
- GitHub Actions CI/CD workflows using OIDC.
- Trivy and Checkov security scanning.
- Container supply-chain security design, including SBOM and signing workflows.
- Kyverno policy enforcement and Kubernetes security controls.
- Observability, SLO, and reliability engineering documentation.
- Disaster recovery architecture, runbooks, and readiness checks.
- FinOps guidance, architecture decision records, and operational documentation.

### Documentation
- Architecture, security, deployment, and operational guidance.
- Portfolio walkthrough and engineering decision documentation.

### Limitations
- Synthetic data only; no real patient information.
- No claim of HIPAA or HITRUST certification.
- Regional failover and recovery objectives remain subject to actual infrastructure testing.
- Production deployment requires environment-specific configuration and operational validation.
