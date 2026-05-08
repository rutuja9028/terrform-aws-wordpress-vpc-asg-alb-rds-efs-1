# High-Availability WordPress Infrastructure (Terraform)

This repository contains a production-ready Terraform configuration for a scalable, Multi-AZ WordPress deployment on AWS. The infrastructure is designed to be self-healing, secure, and performant.

---

## 🏗️ Technical Architecture Details

### 🌐 Networking & Connectivity
* **VPC Design:** A custom VPC (`10.0.0.0/16`) with a **4-subnet layout** (2 Public, 2 Private) across multiple Availability Zones.
* **Redundancy:** Dual **NAT Gateways** are deployed (one per Public Subnet) to ensure that instances in Private Subnets maintain internet access for updates even if an entire AZ goes down.
* **Traffic Routing:** * Public Route Table connects to the **Internet Gateway (IGW)**.
    * Private Route Tables route outbound traffic through their respective **NAT Gateways**.

### 🚀 Compute & Scaling
* **Auto Scaling Group (ASG):** Dynamically manages EC2 instances (Min: 1, Desired: 2, Max: 3) within **Private Subnets**.
* **Launch Template:** Uses the latest **Amazon Linux 2 AMI** and `t3.micro` instances.
* **Health Checks:** Integrated with the ALB; uses an EC2-based health check with a 300-second grace period.

### 💾 Storage & Database
* **Shared File System (EFS):** An encrypted **Amazon EFS** is mounted to `/var/www/html` on all instances. This ensures that WordPress media uploads and plugins are synchronized across all nodes in the ASG.
* **Managed Database (RDS):** A **MySQL 8.0** instance (`db.t3.micro`) hosted in a Private Subnet group. It uses a sensitive variable for the master password to prevent exposure.

### 🛡️ Security Logic (Security Group Chaining)
The infrastructure follows the **Principle of Least Privilege**:
| Layer | Inbound Rules | Source |
| :--- | :--- | :--- |
| **ALB SG** | HTTP (80) | `0.0.0.0/0` (Public) |
| **EC2 SG** | HTTP (80) | ALB Security Group |
| **RDS SG** | MySQL (3306) | EC2 Security Group |
| **EFS SG** | NFS (2049) | EC2 Security Group |

---

## ⚙️ Automation Workflow (`user_data.sh`)

Upon instance launch, the following automated steps occur:
1.  **System Update:** Updates packages and enables the `php8.1` topic.
2.  **Stack Installation:** Installs Apache (`httpd`), PHP 8.1, and MySQL client.
3.  **EFS Integration:** Mounts the EFS volume to `/var/www/html` and updates `/etc/fstab` for persistence.
4.  **WordPress Setup:**
    * Downloads and extracts the latest WordPress core.
    * Dynamically generates `wp-config.php` using Terraform variables (`db_id`, `db_password`).
    * Applies correct permissions (`apache:apache`) to the web directory.

---
## 🚀 Prerequisites

- Terraform v1.0 or later
- AWS CLI configured with appropriate IAM permissions
- AWS account
- (Optional) AWS EC2 key pair for SSH access

---

## 📁 File Structure

| File | Description |
|------|------------|
| network.tf | VPC, subnets, IGW, NAT Gateway, route tables |
| alb.tf | Load balancer, listener, and target group |
| asg_and_template.tf | Launch Template and Auto Scaling Group |
| rds.tf | MySQL RDS instance and subnet groups |
| efs.tf | Elastic File System and mount targets |
| security_groups.tf | Security groups for ALB, EC2, RDS, and EFS |
| iam.tf | IAM roles and instance profiles |
| user_data.sh | Apache, PHP, and WordPress bootstrap script |

---

## 🛠️ Usage

### 1. Clone the repository
```bash
git clone https://github.com/rutuja9028/terrform-aws-wordpress-vpc-asg-alb-rds-efs-1
cd terrform-aws-wordpress-vpc-asg-alb-rds-efs-1
```

### 2. Initialize Terraform
```bash
terraform init
```

### 3. Plan the infrastructure
```bash
terraform plan
```

### 4. Apply the configuration
```bash
terraform apply 
```

### 5. Access WordPress
After the Terraform apply completes, the output will include the Application Load Balancer DNS name (alb_dns).
Copy and paste this URL into your browser to complete the WordPress installation.

---

## 🔐 Security Notes (Important)

### Database Credentials
- Password is passed securely using Terraform variables
- Marked as **sensitive = true**
- Not hardcoded
- Recommended improvement: Use AWS Secrets Manager for production

### Instance Access
- EC2 instances have no public IP
- Accessible only via:
  * ALB (HTTP)
  * Bastion host (if added later)

---

## 🧹 Cleanup
To avoid ongoing AWS charges, destroy the infrastructure when finished:
```bash
terraform destroy
```

---

## 📌 Key Highlights

✔ Fully automated WordPress deployment  
✔ Horizontally scalable  
✔ Secure private networking  
✔ Shared storage using EFS  
✔ Production-ready Terraform structure  

---

<div align="center">

### 🌟 Support the Project
If you found this useful, Give the repository a ⭐ on GitHub!

</div>




