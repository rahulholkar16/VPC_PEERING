# Availability zones for primary region
data "aws_availability_zones" "primary" {
    region = aws.primary
    state  = "available"
}

# Availability zones for secondary region
data "aws_availability_zones" "secondary" {
    region = aws.secondary
    state  = "available"
}

# AMI for Ubuntu Server 24.04 LTS
data "aws_ami" "ubuntu_server" {
    most_recent = true
    owners      = ["099720109477"] # Canonical

    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd/ubuntu-noble-24.04-amd64-server-*"]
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
