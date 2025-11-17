# Welcome to the Platform Engineering Technical Assessment 👋

This evaluation is designed to assess your skills in infrastructure design, Infrastructure as Code, CI/CD, Kubernetes, and development best practices.

**Important**: This assessment does not require access to an AWS account or assume cost on the actual resource deployment. The design, theoretical implementation, and applied best practices will be evaluated.

## Use Case: Policy Management System 📄

You must design and implement the infrastructure for a Policy Management System that allows insurance company clients to:

- Query their active policies
- Create and manage claims
- Receive notifications about the status of their requests

The system must be scalable, secure, and follow cloud-native architecture best practices.

## Delivery Structure 🚀

Deliver your solution in the `submission/` directory of this repository, organizing your work as you see fit. 
The quality of organization and documentation is part of the evaluation.

## Exercises 🏋️

### 1. Architecture Design 🏗️ Estimated time: 1h - 1.5h

Design a **simple application architecture overview** for the Policy Management System showing how users interact with the system and how data flows between components.

**System Requirements:**
- Web-based application for insurance clients
- Support for 1000+ concurrent users
- Container-based deployment with high availability
- Multi-AZ setup for resilience
- API endpoints for policies, claims, notifications, and authentication

**Technology Stack to Consider:**
- **Frontend**: Web application framework
- **Akamai**: Content delivery and caching
- **Load Balancing**: Traffic distribution
- **Container Platform**: Application hosting (focus on AWS ECS)
- **Database**: Data persistence (MongoDB)
- **Message Streaming**: Event-driven communication (Kafka)
- **API Management**: Security and gateway (Apigee)
- **Monitoring**: Observability platform (Dynatrace)
- **Network**: VPC with proper subnet segmentation

**Note:** Focus on the **running application architecture**, not CI/CD pipelines or deployment processes.

## Deliverables 📋
- Architecture diagram showing component relationships and data flow (draw.io, mermaid, image, or any format)
- Written document explaining your architectural decisions and technology choices
- Justification of how the architecture meets the system requirements

### 2. Infrastructure as Code Development 🛠️ Estimated time: 1.5h - 2h

Implement the ECS infrastructure using your choice of IaC tool:
- **Terraform** (HCL)
- **AWS CloudFormation** (YAML/JSON)
- **Crossplane** (YAML) - *we especially value this option*

**ECS Components to Implement:**
- ECS Cluster configuration
- ECS Service definitions with auto-scaling
- Task Definitions for containerized applications
- IAM Roles and Policies for ECS tasks and services
- Service discovery and networking configuration
- Load balancer integration and target groups

**Dependencies and Assumptions:**
You can assume or simulate the following components (but explain your assumptions):
- VPC and subnets already exist
- Application Load Balancer is available
- MongoDB and other external services are configured
- Networking and security groups are properly set up
- Environment variables and configuration management

## Deliverables 📋
- Complete ECS infrastructure code with proper structure and organization
- Documentation explaining your IaC tool choice and reasoning
- Clear assumptions and dependencies documented with justifications
- Deployment instructions with step-by-step commands and prerequisites
- Implementation of linters and code quality tools
- Consistent naming convention and resource tagging strategy

### 3. Kubernetes and GitOps Orchestration ⚙️ Estimated time: 1h -1.5h

Design an ArgoCD deployment strategy for managing infrastructure using GitOps principles.

**Context:**
- EKS cluster will be used for tooling (where ArgoCD will run)
- ECS infrastructure could be managed through GitOps
- Focus on Kubernetes orchestration and GitOps concepts

**Key Questions to Address:**
- Which ArgoCD deployment type would you choose and why?
- How would you handle secrets management in EKS? (External Secrets Operator, AWS Secrets Manager, etc.)
- How would you configure RBAC for ArgoCD users and service accounts?
- How would you structure Git repositories for infrastructure management? (mono-repo vs multi-repo, folder structure)
- How would you configure ArgoCD Applications to manage ECS infrastructure?

## Deliverables 📋
- ArgoCD deployment using Helm (custom values.yaml with RBAC, ingress, and security configurations)
- Helm chart or manifests for any additional Kubernetes resources needed
- Documentation explaining your ArgoCD choice and GitOps strategy
- RBAC configuration and security considerations
- Repository structure and workflow documentation

### 4. CI/CD Processes 🔄 Estimated time: 1h - 1.5h

Design and implement a CI/CD pipeline that automates the build and deployment process for containerized applications.

**Application Requirements:**
- Use any public base image to simulate the ECS image (Alpine, Ubuntu, RedHat, or any lightweight option you prefer)
- Focus on the CI/CD pipeline implementation, not application complexity

**CI/CD Tool Options:**
- **GitHub Actions** (YAML) - *we especially value this option*
- **Jenkins** (Jenkinsfile)
- **GitLab CI** (gitlab-ci.yml)

**Pipeline Requirements:**
- Build Docker images and push to container registry (ECR, Harbor, Docker Hub, etc)
- Quality control with basic testing and validation
- Error handling and proper pipeline failure management
- Security scanning or linting steps
- Integration with container registry

**Pipeline Design Considerations:**
- What workflow would you create and how would it be triggered?
- What steps would your pipeline include and in what order?
- What type of runner would you need and why?
- How would you handle secrets and credentials?
- What error handling and notification strategies would you implement?

## Deliverables 📋
- Complete pipeline configuration (workflow files)
- Dockerfile for containerized application
- Documentation explaining pipeline design and trigger strategy
- Runner requirements and infrastructure considerations
- Error handling and quality control implementation
- Versioning strategy for images and releases

## Evaluation Criteria 📊

- **Architectural design**: Coherence, scalability, and best practices consideration
- **Code quality**: Clean code, DRY principles, structure and organization
- **Documentation**: Clarity, completeness and usefulness
- **Best practices**: Application of DevOps and cloud-native principles
- **Technical justification**: Reasoning behind decisions made
- **Security**: Implementation of appropriate security measures

## Important Notes 📝

- **Estimated time**: 4-6 hours
- **Exercise Independence**: Each exercise can be completed independently. If you cannot complete one exercise, you can still proceed with the others
- **Flexibility**: If you cannot complete all points, prioritize quality over quantity
- **Creativity**: Feel free to add elements you consider valuable
- **Questions**: If you have doubts, document them and explain the assumptions you have made

Good luck! We look forward to seeing your approach and creativity in solving this challenge. 🚀
