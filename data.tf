# Availability zones for primary region
data "aws_availability_zones" "primary" {
    region = var.primary_region
    state  = "available"
}

# Availability zones for secondary region
data "aws_availability_zones" "secondary" {
    region = var.secondary_region
    state  = "available"
}

# AMI for Ubuntu Server 24.04 LTS
data "aws_ami" "ubuntu_primary" {
    region      = var.primary_region
    most_recent = true
    owners      = ["099720109477"] # Canonical

    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
    }

    filter {
        name   = "virtualization-type"
        values = ["hvm"]
    }

    filter {
        name   = "architecture"
        values = ["x86_64"]
    }
}

# AMIs for Ubuntu Server 24.04 LTS in secondary region
data "aws_ami" "ubuntu_secondary" {
    region      = var.secondary_region
    most_recent = true
    owners      = ["099720109477"] # Canonical

    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
    }

    filter {
        name   = "virtualization-type"
        values = ["hvm"]
    }

    filter {
        name   = "architecture"
        values = ["x86_64"]
    }
}
