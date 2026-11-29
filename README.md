## CI/CD Pipeline

The platform uses GitHub Actions to automate application testing, infrastructure validation, Lambda packaging and controlled AWS deployments.

### Workflows

| Workflow | Responsibility |
|---|---|
| `python-ci.yml` | Python formatting, linting and unit testing |
| `terraform-ci.yml` | Infrastructure validation, Lambda packaging, Terraform planning and deployment |

### Continuous Integration

- Python formatting and linting using Ruff.
- Automated unit testing using Pytest.
- Terraform formatting and configuration validation.
- Automated Lambda dependency installation and packaging.
- Automatic Terraform planning on pushes to the `dev` branch.

### Continuous Deployment

Deployments are manually initiated through GitHub Actions using the `workflow_dispatch` trigger.

Terraform Apply executes only when explicitly enabled for the `dev` branch. The pipeline applies the saved Terraform plan generated within the same workflow execution.

### Security

- AWS authentication through GitHub OIDC.
- Temporary AWS credentials instead of long-lived access keys.
- Resource-scoped deployment IAM permissions.
- Lambda execution role permissions boundaries.
- Restricted IAM role assumption.
- Remote Terraform state stored in S3 with state locking.

### Lambda Packaging

Lambda deployment packages are generated dynamically during workflow execution.

Content-based package identification ensures that application changes trigger deployments while unchanged application code avoids unnecessary Lambda updates.

Generated packages and Terraform build artifacts are excluded from Git version control.

### Deployment Procedure

1. Commit and push changes to the `dev` branch.
2. Review Python CI and Terraform Plan results.
3. Navigate to GitHub Actions and select Terraform CI/CD.
4. Manually run the workflow on the `dev` branch.
5. Enable Terraform Apply.
6. Verify deployment results.
7. Perform application smoke testing and infrastructure drift verification.

### Deployment Validation

The pipeline has been successfully validated through:

- GitHub OIDC authentication.
- Controlled infrastructure deployment.
- Application code change detection.
- Automated Lambda package generation.
- Successful Lambda deployment.
- End-to-end asynchronous order processing.
- SNS event publication reported by the application.
- Terraform idempotency verification.

### Future Improvements

- Enforced Python CI checks before deployment.
- Production environment approval gates.
- Fully pinned transitive Python dependencies.
- Third-party Terraform module dependency maintenance.