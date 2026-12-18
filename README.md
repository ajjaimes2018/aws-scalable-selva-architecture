
# SELVA — Scalable Multi-Tier AWS Architecture

## Project Overview

Designed, deployed, and tested a scalable multi-tier cloud architecture on Amazon Web Services (AWS) for SELVA, a premium performance running apparel brand.

This project demonstrates cloud networking, load balancing, horizontal scaling, automated server deployment, fault recovery, database security, and cost management.

## Project Objectives

- Design a custom Virtual Private Cloud (VPC).
- Deploy application servers across multiple Availability Zones.
- Distribute incoming traffic using an Application Load Balancer.
- Configure automatic instance replacement and scaling policies.
- Deploy a private Amazon RDS MySQL database.
- Implement security group-based access controls.
- Test infrastructure availability and recovery.
- Minimize unnecessary cloud resource consumption.

## AWS Services Used

| Service | Purpose |
|---|---|
| Amazon VPC | Isolated cloud networking |
| Amazon EC2 | Application hosting |
| Application Load Balancer | HTTP traffic distribution |
| EC2 Auto Scaling | Capacity management and instance replacement |
| EC2 Launch Templates | Repeatable server configuration |
| Amazon RDS | Managed MySQL database |
| Amazon EBS | Persistent block storage |
| Amazon CloudWatch | Monitoring and scaling metrics |
| Security Groups | Network access control |
| AWS KMS | Database encryption at rest |
| AWS Budgets | Cost monitoring |

## Architecture Diagram

```mermaid
flowchart TD
    U[Internet Users] --> IGW[Internet Gateway]

    subgraph VPC["SELVA VPC - 10.0.0.0/16"]
        subgraph PUBLIC["Public Subnets - AZ A and AZ B"]
            ALB[Application Load Balancer]
            TEST[Temporary Database Test EC2]
        end

        subgraph PRIVATE["Private Application and Database Subnets"]
            subgraph AZA["Availability Zone A"]
                EC1[EC2 Application Server]
                DB[(Private RDS MySQL)]
            end

            subgraph AZB["Availability Zone B"]
                EC2[EC2 Application Server]
            end

            ASG[Auto Scaling Group]
            ASG -. Manages .-> EC1
            ASG -. Manages .-> EC2
        end

        ALB -->|HTTP 80| EC1
        ALB -->|HTTP 80| EC2
        TEST -->|MySQL 3306| DB
    end

    IGW --> ALB
    LT[EC2 Launch Template] -. Configuration .-> ASG
    CW[CloudWatch Metrics] -. Scaling Policy .-> ASG
```

The database connection was validated using a temporary EC2 testing instance. The website itself was not dynamically connected to MySQL.

## Network Configuration

Region: US East (Ohio) — us-east-2

VPC CIDR: 10.0.0.0/16

| Subnet | Availability Zone | CIDR |
|---|---|---|
| Public Subnet 1 | us-east-2a | 10.0.0.0/20 |
| Public Subnet 2 | us-east-2b | 10.0.16.0/20 |
| Private Subnet 1 | us-east-2a | 10.0.128.0/20 |
| Private Subnet 2 | us-east-2b | 10.0.144.0/20 |

Public subnets provide internet connectivity through an Internet Gateway.

Private subnets do not have direct internet access. Application instances were deployed without public IPv4 addresses.

A NAT Gateway was intentionally omitted to minimize lab costs.

## Security Architecture

| Security Group | Inbound Access |
|---|---|
| SELVA-ALB-SG | HTTP port 80 from the internet |
| SELVA-App-SG | HTTP port 80 from the load balancer security group |
| SELVA-DB-SG | MySQL port 3306 from the application security group |
| Temporary SSH Security Group | SSH port 22 restricted to the administrator's IP |

Security measures included:

- Private application instances.
- Private RDS database.
- Security group references instead of unrestricted database access.
- IMDSv2 required on application instances.
- Database encryption at rest.
- TLS certificate verification for database connectivity.
- Restricted SSH access for temporary testing.
- No database credentials stored in source code.

## EC2 Launch Template

| Configuration | Value |
|---|---|
| Operating System | Amazon Linux 2023 |
| Instance Type | t3.micro |
| Root Storage | 8 GiB gp3 |
| Public IPv4 | Disabled for application servers |
| Application Port | 80 |
| Deployment | EC2 User Data |
| Metadata Security | IMDSv2 required |

The launch template automatically deploys the SELVA landing page and configures a systemd service to run a lightweight Python HTTP server.

This approach avoids external package downloads during application instance initialization.

The Python HTTP server is intended for demonstration purposes rather than production workloads.

## Application Load Balancer

- Internet-facing Application Load Balancer.
- Public subnets across two Availability Zones.
- HTTP listener on port 80.
- Instance-based target group.
- Automated health checks.
- Traffic forwarding to healthy application instances.

The website displays the serving instance hostname to demonstrate traffic distribution.

## Auto Scaling Configuration

| Setting | Value |
|---|---|
| Minimum Capacity | 2 |
| Desired Capacity | 2 |
| Maximum Capacity | 4 |
| Scaling Policy | Target Tracking |
| Target CPU Utilization | 50% |
| Health Checks | EC2 and ELB |
| Health Check Grace Period | 300 seconds |

The Auto Scaling Group was configured to maintain application capacity and replace terminated instances automatically.

CPU-based target tracking was configured but not load-tested.

## Amazon RDS Configuration

| Setting | Value |
|---|---|
| Database Engine | MySQL 8.4 |
| Instance Class | db.t4g.micro |
| Storage | 20 GiB gp2 |
| Deployment | Single-AZ |
| Database Name | selva |
| Public Access | Disabled |
| Encryption | Enabled |
| Automated Backups | Enabled |
| Backup Retention | 1 day |
| Database Port | 3306 |

A database subnet group was created using private subnets across two Availability Zones.

A Single-AZ database instance was selected to minimize development costs. A production deployment would use Multi-AZ for improved database availability.

## Testing and Validation

### 1. Load Balancing

Sent 10 HTTP requests to the Application Load Balancer.

| Result | Requests |
|---|---:|
| Application Instance A | 6 |
| Application Instance B | 4 |
| Total Responses | 10 |

Both application instances successfully served requests, validating traffic distribution across Availability Zones.

### 2. Automatic Instance Replacement

Manually terminated an application instance to simulate an instance failure.

The Auto Scaling Group detected the capacity reduction and automatically launched a replacement instance.

Two replacement launch activities were observed, each completing in approximately five seconds after launch initiation.

These timings represent instance launch activities, not complete application recovery times.

### 3. Availability Testing

Continuous HTTP requests were used to observe application behavior during instance termination.

The tests recorded successful HTTP 200 responses, temporary HTTP 502 responses, and connection timeouts.

The initial captured sample contained six successful responses out of nine requests.

The second saved test summary reported 31 successful responses out of 35 requests. The displayed terminal excerpt contained 34 completed responses, so the saved summary should be treated as provisional.

The tests demonstrated automatic recovery but did not establish uninterrupted availability or a production availability SLA.

### 4. Health Check Optimization

| Setting | Initial | Updated |
|---|---:|---:|
| Health Check Interval | 30 seconds | 10 seconds |
| Healthy Threshold | 5 | 2 |
| Unhealthy Threshold | 2 | 2 |
| Timeout | 5 seconds | 5 seconds |

Health checks were adjusted to reduce the time required to evaluate target health.

Additional controlled testing would be required to quantify the improvement.

### 5. Horizontal Scaling

Manually increased desired capacity from two to three instances.

Verified that the additional instance registered with the target group and became healthy.

Reduced desired capacity back to two instances and observed successful scale-in activity.

### 6. Database Connectivity

Launched a temporary EC2 instance inside the SELVA VPC.

Connected to the private RDS MySQL database using restricted security group access and TLS certificate verification.

Created a products table and inserted three sample inventory records.

| Product | Sample Price | Sample Stock |
|---|---:|---:|
| SELVA Half Tights | $85.00 | 100 |
| SELVA 5-Inch Shorts | $75.00 | 150 |
| SELVA Performance Singlet | $55.00 | 80 |

SQL execution results:

- Three records successfully inserted.
- Zero duplicate records.
- Zero warnings.
- INSERT execution time: 0.011 seconds.
- SELECT execution time: 0.001 seconds.

These are fictional development records and are not official product prices or inventory quantities.

## Project Screenshots

The screenshots directory contains implementation and testing evidence, including:

- VPC resource map and routing configuration.
- Security groups and network ACLs.
- RDS configuration and backup settings.
- Application Load Balancer and target groups.
- EC2 Launch Template and Auto Scaling Group.
- Multi-AZ application deployment.
- Load balancing and instance replacement tests.
- Health check configuration.
- Horizontal scaling activities.
- Successful MySQL queries.

## Repository Structure

```text
aws-scalable-selva-architecture/
├── README.md
├── index.html
├── user-data.sh
├── database.sql
└── screenshots/
```

## Cost Management and Resource Cleanup

Cost-conscious architectural decisions included:

- Small EC2 and RDS instance types.
- Single-AZ database deployment.
- No NAT Gateway.
- Temporary testing infrastructure.
- AWS Budgets and credit monitoring.

After testing:

- Temporary database testing instance terminated.
- Auto Scaling minimum and desired capacities reduced to zero.
- Remaining application instances terminated.
- Application Load Balancer deleted.
- RDS database initially stopped, then permanently deleted after database connectivity and SQL testing were completed.
- Billing and storage resources reviewed.

The VPC and reusable infrastructure configurations were retained for future development.

Stopping the database was a temporary cost-control measure, not permanent cleanup. I subsequently deleted it to avoid continued instance and storage usage. Any retained backups or snapshots must be reviewed separately.

## Production Improvements

A production-ready implementation would include:

- Multi-AZ RDS deployment.
- HTTPS using AWS Certificate Manager.
- AWS Secrets Manager for database credentials.
- AWS Systems Manager for administrative access.
- Production-grade application server.
- Dynamic application-to-database integration.
- Automated deployment using Infrastructure as Code.
- CloudWatch alarms and centralized logging.
- Controlled load testing of automatic scaling.
- Improved failure testing and recovery measurement.
- Separate private application and database subnet tiers.
- AWS WAF and additional security controls.

## Skills Demonstrated

- AWS Solutions Architecture
- Cloud Networking
- Infrastructure Deployment
- High-Availability Architecture
- Network Security
- Load Balancing
- Auto Scaling
- Linux Administration
- Bash Scripting
- MySQL and SQL
- Infrastructure Troubleshooting
- Cost Optimization
- Technical Documentation

## Author

Abel Jaimes

Computer Science graduate with a background in data analysis, software engineering, and business administration.

AWS Cloud Architecture Portfolio — Project 03

Part of an ongoing hands-on AWS Solutions Architect Associate learning program.
