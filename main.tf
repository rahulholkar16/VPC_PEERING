# primary VPC
resource "aws_vpc" "primary_vpc" {
    provider             = aws.primary
    cidr_block           = var.primary_vpc_cidr
    enable_dns_support   = true
    enable_dns_hostnames = true

    tags = {
        Name = "Primary-VPC-${var.primary_region}"
    }
}

# secondary VPC
resource "aws_vpc" "secondary_vpc" {
    provider             = aws.secondary
    cidr_block           = var.secondary_vpc_cidr
    enable_dns_support   = true
    enable_dns_hostnames = true

    tags = {
        Name = "Secondary-VPC-${var.secondary_region}"
    }
}

resource "aws_subnet" "primary_subnet" {
    provider          = aws.primary
    vpc_id            = aws_vpc.primary_vpc.id
    cidr_block        = var.primary_vpc_cidr
    availability_zone = data.aws_availability_zones.primary.names[0]

    tags = {
        Name = "Primary-Subnet"
    }
}
