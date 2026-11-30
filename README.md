## Multi-Environment Architecture

The platform supports three independently deployed environments: development, staging and production.

| Environment | Git Branch | Terraform Directory | Terraform State |
|---|---|---|---|
| Development | `dev` | `terraform/environments/dev` | `dev/terraform.tfstate` |
| Staging | `staging` | `terraform/environments/staging` | `staging/terraform.tfstate` |
| Production | `main` | `terraform/environments/prod` | `prod/terraform.tfstate` |

### Environment Isolation

Each environment maintains dedicated AWS resources, including:

- API Gateway
- API Lambda function
- Worker Lambda function
- DynamoDB table
- SQS queue and dead-letter queue
- SNS event and monitoring topics
- KMS encryption key
- IAM roles and permissions policies
- CloudWatch logs, alarms and dashboards

All environments use reusable Terraform modules to maintain architectural consistency while allowing independent infrastructure deployments.

### Terraform State Management

Terraform state is stored in a shared S3 backend with independent state files for each environment.

- Environment-specific state keys.
- Independent Terraform state locking.
- Encrypted remote state storage.
- Environment-scoped state object access permissions.
- Centralized backend management.

This approach reduces infrastructure duplication while maintaining independent Terraform state management.

### Branching Strategy

The platform follows a controlled branch promotion strategy:

```text
dev
 │
 │ Pull Request
 ▼
staging
 │
 │ Pull Request
 ▼
main
```

- `dev`: Active development and initial integration testing.
- `staging`: Pre-production integration and deployment validation.
- `main`: Production-ready application and infrastructure configuration.

The `dev` branch remains the default repository branch.

Changes are promoted through pull requests after successful validation.

## CI/CD Pipeline

The platform uses GitHub Actions to automate application testing, infrastructure validation, Lambda packaging and controlled AWS deployments across all three environments.

### Workflows

| Workflow | Responsibility |
|---|---|
| `python-ci.yml` | Python formatting, linting and unit testing |
| `terraform-ci.yml` | Infrastructure validation, Lambda packaging, Terraform planning and deployment |

A shared Terraform workflow dynamically selects the target environment based on the Git branch.

### Continuous Integration

- Python formatting and linting using Ruff.
- Automated unit testing using Pytest.
- Terraform formatting and configuration validation.
- Automated Lambda dependency installation and packaging.
- Terraform validation during pull requests.
- Automatic Terraform planning on pushes to `dev`, `staging` and `main`.
- Environment-specific AWS authentication and infrastructure planning.

### Continuous Deployment

Deployments are manually initiated through GitHub Actions using the `workflow_dispatch` trigger.

Terraform Apply executes only when explicitly enabled for the selected branch.

The pipeline applies the saved Terraform plan generated within the same workflow execution.

| Branch | GitHub Environment | Deployment Target |
|---|---|---|
| `dev` | `dev` | Development |
| `staging` | `staging` | Staging |
| `main` | `prod` | Production |

Automatic Terraform Apply on branch pushes is disabled.

### Security

- AWS authentication through GitHub OIDC.
- Temporary AWS credentials instead of long-lived access keys.
- Environment-specific IAM deployment roles.
- Environment-specific OIDC trust policies.
- Resource-scoped deployment IAM permissions.
- Lambda execution role permissions boundaries.
- Restricted IAM role assumption.
- Environment-specific GitHub secrets.
- Encrypted remote Terraform state with state locking.
- KMS encryption for supported application resources.
- Controlled manual infrastructure deployments.

Each GitHub environment uses a dedicated `AWS_ROLE_ARN` secret, allowing the shared workflow to authenticate using the corresponding AWS deployment role without hardcoding IAM role ARNs.

### Lambda Packaging

Lambda deployment packages are generated dynamically during workflow execution.

Content-based package identification ensures that application package changes trigger deployments while unchanged packages avoid unnecessary Lambda updates.

Generated packages and Terraform build artifacts are excluded from Git version control.

Lambda packaging consistency has been validated across independent CI/CD executions.

### Deployment Governance

The platform implements a controlled deployment model through:

- Dedicated development, staging and production branches.
- Environment-specific GitHub deployment environments.
- Branch protection rules.
- Pull request-based change promotion.
- Infrastructure plan review before manual deployment.
- Explicit Terraform Apply execution.
- Post-deployment application validation.

### Deployment Procedure

1. Commit and push changes to the `dev` branch.
2. Review Python CI and Terraform Plan results.
3. Navigate to GitHub Actions and select Terraform CI/CD.
4. Manually run the workflow on the `dev` branch.
5. Enable Terraform Apply.
6. Verify deployment results and perform development smoke testing.
7. Promote validated changes from `dev` to `staging` through a pull request.
8. Review the staging Terraform plan and manually deploy when required.
9. Perform staging integration and smoke testing.
10. Promote validated changes from `staging` to `main` through a pull request.
11. Review the production Terraform plan.
12. Manually initiate the production deployment.
13. Perform production smoke testing and infrastructure drift verification.

### Deployment Validation

The CI/CD pipeline has been successfully validated across all three environments.

| Validation | Development | Staging | Production |
|---|---|---|---|
| Infrastructure deployment | Passed | Passed | Passed |
| GitHub OIDC authentication | Passed | Passed | Passed |
| Automated Lambda packaging | Passed | Passed | Passed |
| Controlled CI/CD deployment | Passed | Passed | Passed |
| End-to-end order processing | Passed | Passed | Passed |
| Application-reported SNS publication | Passed | Passed | Passed |
| Application-level environment isolation | Passed | Passed | Passed |
| Terraform idempotency | Passed | Passed | Passed |

Production validation confirmed successful asynchronous order processing with an order status of `COMPLETED` and an event status of `published`.

Independent Terraform planning after deployment confirmed that the deployed infrastructure matched the Terraform configuration without requiring additional changes.

### Known Limitations

- All environments currently operate within a shared AWS account.
- The shared Terraform backend is managed by the development configuration.
- Environment isolation does not provide the same security boundary as separate AWS accounts.
- API authentication and authorization are not yet implemented.
- SNS subscriber delivery has not been independently verified.
- Manual deployment generates a new Terraform plan rather than reusing the previously reviewed plan.
- Python CI and Terraform deployment workflows operate independently.
- Branch protection alone does not enforce the source branch of every promotion.
- Workflow path filters may prevent required checks from running on documentation-only pull requests.

### Future Improvements

- Separate AWS accounts for development, staging and production.
- Independent Terraform backend bootstrap configuration.
- API authentication and authorization.
- Enforced Python CI checks before deployment.
- Dedicated post-plan production approval gates.
- Automated branch promotion policy enforcement.
- Immutable deployment artifacts promoted across environments.
- Fully pinned transitive Python dependencies.
- Third-party Terraform module dependency maintenance.
- Automated post-deployment smoke testing.
- Automated rollback and recovery procedures.