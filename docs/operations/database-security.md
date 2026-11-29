# Database security and backup controls

This change enables IAM database authentication, required TLS, encrypted Performance Insights, enhanced monitoring and a daily AWS Backup selection with a 35-day retention policy. It does not provision database application users, grant application IAM access or prove restore success.

The parameter group selects the approved PostgreSQL major version family; the latest regional engine release in that family is resolved during planning. Review version changes and compatibility before applying.

DDL and slow-query diagnostics can expose sensitive SQL literals even when bind-parameter logging is disabled. Use only synthetic data until privacy review approves the logging configuration, parameterized SQL is enforced, and protected log access and retention are verified.

Daily backups are regional. Test restoration and cross-region recovery separately. This is not proof of Aurora Global Database replication or HIPAA compliance.
