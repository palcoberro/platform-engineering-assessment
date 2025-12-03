# Allianz Policy Management System - Infrastructure & Deployment

## 1. Infrastructure as Code (IaC) Tool Choice

### Reasoning for Choosing Terraform
- **Multi-Cloud and Provider Support:** Terraform supports a wide range of cloud providers, including AWS.
- **Declarative Syntax:** Define the desired state rather than imperatively coding steps.
- **Versioning and Collaboration:** Store configurations in Git repositories for audit and collaboration.
- **State Management:** Tracks deployed resources to ensure incremental updates and avoid drift.
- **Modularization & Reusability:** Supports reusable modules for multiple environments.
- **Integration with CI/CD:** Seamlessly integrates with AWS CodePipeline and CodeBuild.
- **Community & Support:** Large community and extensive documentation reduce troubleshooting time.

**Conclusion:** Terraform enables repeatable, auditable, and scalable infrastructure deployments.


## 2. Deployment Instructions

These instructions guide you through deploying the infrastructure and application using Terraform and AWS CI/CD pipelines.

### Prerequisites
- **IAM**:  
  - An **Admin IAM user** and **Terraform IAM user** must already exist with sufficient permissions to deploy resources (ALB, ECS, db, ElastiCache, ALB, CloudWatch, IAM, etc.).  
  - The deployment should be executed using this IAM user or a role with equivalent privileges.

- **AWS CLI**:  
  - The AWS CLI must be installed to configure your credentials and region.  
  - Configure it with the IAM user credentials using:  
    ```bash
    aws configure
    ```

- **Terraform CLI**:  
  - Terraform version `>= 1.2.0` must be installed locally.  
  - Verify installation with:  
    ```bash
    terraform -version


### Run Terraform Scripts

1. Clone repository from GitHub and navigate to the Terraform directory.
    ```bash
    git clone <repo-url>
    cd terraform
   
2. Initialize the Terraform working directory:
    ```bash
    terraform init

3. Setting Terraform Workspace:
    ```bash
    terraform workspace new production.eu-central-1
    terraform workspace select production.eu-central-1
   
4. Preview the plan:
    ```bash
    terraform plan -out=tfplan
   
5. Apply the configuration:
    ```bash
    terraform apply "tfplan"

