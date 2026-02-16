# AWS Infrastructure with Terraform

This project demonstrates the deployment of a web application infrastructure on AWS using Terraform. The implementation includes a static website hosted on an EC2 instance with assets stored in S3.

## Current Implementation

### Architecture Components

1. **EC2 Instance**

   - Region: eu-north-1
   - Instance Type: t3.micro
   - Amazon Linux 2 AMI (ami-040d60c831d02d41c)
   - Runs Nginx web server
   - Automatically fetches website content from S3

2. **S3 Bucket**

   - Name: terraform-static-content-hussein
   - Stores static content (index.html, logo.png)
   - Private access with EC2 IAM role permissions

3. **Security Groups**

   - Inbound:
     - HTTP (Port 80)
     - SSH (Port 22)
   - Outbound: All traffic

4. **IAM Configuration**

   - EC2 instance role (ec2_s3_read_role)
   - S3 read-only policy
   - Instance profile for EC2

5. **State Management**
   - Remote state storage in S3
   - Bucket: terraform-state-hussein
   - State file: terraform/website.tfstate
   - Encryption enabled
   - State locking enabled

### Prerequisites

- AWS CLI configured
- Terraform installed
- AWS account with appropriate permissions

### Usage

1. Initialize Terraform:

   ```bash
   terraform init
   ```

2. Plan the deployment:

   ```bash
   terraform plan
   ```

3. Apply the configuration:

   ```bash
   terraform apply
   ```

4. Destroy resources when done:
   ```bash
   terraform destroy
   ```

## Additional AWS Services Research

### NAT Gateway vs Internet Gateway

#### Internet Gateway (IGW)

- **Purpose**: Allows resources in a VPC to connect to the internet
- **Key Features**:
  - Horizontally scaled, redundant, and highly available
  - Enables internet access for public subnets
  - Required for public-facing resources
- **Use Cases**:
  - Public web servers
  - Public-facing applications
  - Resources that need direct internet access

#### NAT Gateway

- **Purpose**: Allows private subnet resources to access the internet while remaining private
- **Key Features**:
  - Managed by AWS
  - Provides outbound internet access
  - Supports up to 45 Gbps of bandwidth
  - Automatic scaling
- **Use Cases**:
  - Private subnet resources needing updates/patches
  - Private applications that need to call external APIs
  - Security compliance requiring private resources

### AWS Lambda

#### Overview

- Serverless compute service
- Runs code without managing servers
- Pay-per-use pricing model

#### Free Tier Limits

- 1 million free requests per month
- 400,000 GB-seconds of compute time per month
- Sufficient for testing and small applications

#### Key Features

- Supports multiple programming languages
- Automatic scaling
- Integration with other AWS services
- Event-driven execution

#### Common Use Cases

1. Real-time file processing
2. Data transformation
3. Backend APIs
4. Scheduled tasks
5. Stream processing

### Route 53

#### Overview

- AWS's DNS web service
- Highly available and scalable
- Global service with edge locations

#### Key Features

1. **Domain Registration**

   - Register and manage domains
   - Transfer existing domains

2. **Routing Policies**

   - Simple routing
   - Weighted routing
   - Latency-based routing
   - Geolocation routing
   - Failover routing

3. **Health Checking**
   - Automated DNS failover
   - Route traffic to healthy endpoints

#### Use Cases

1. Domain management
2. Global load balancing
3. Disaster recovery
4. Multi-region applications

## Future Improvements

1. **High Availability**

   - Deploy across multiple AZs
   - Add load balancer
   - Implement auto-scaling

2. **Security Enhancements**

   - Add HTTPS support
   - Implement WAF
   - VPC endpoints for AWS services
   - Restrict SSH access to specific IP ranges

3. **Monitoring and Logging**
   - CloudWatch integration
   - CloudTrail audit logs
   - S3 access logging

## Contributing

Feel free to submit issues and enhancement requests.

## License

[MIT](LICENSE)
