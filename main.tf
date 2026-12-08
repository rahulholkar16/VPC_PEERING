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

# primary subnet
resource "aws_subnet" "primary_subnet" {
    provider          = aws.primary
    vpc_id            = aws_vpc.primary_vpc.id
    cidr_block        = var.primary_vpc_cidr
    availability_zone = data.aws_availability_zones.primary.names[0]
    map_public_ip_on_launch = true

    tags = {
        Name = "Primary-Subnet-${var.primary_region}"
    }
}

# secondary subnet
resource "aws_subnet" "secondary_subnet" {
    provider          = aws.secondary
    vpc_id            = aws_vpc.secondary_vpc.id
    cidr_block        = var.secondary_vpc_cidr
    availability_zone = data.aws_availability_zones.secondary.names[0]
    map_public_ip_on_launch = true

    tags = {
        Name = "Secondary-Subnet-${var.secondary_region}"
    }
}

# primary internet gateway
resource "aws_internet_gateway" "primary-igw" {
    provider = aws.primary
    vpc_id   = aws_vpc.primary_vpc.id

    tags = {
        Name = "Primary-IGW-${var.primary_region}"
    }
}

# secondary internet gateway
resource "aws_internet_gateway" "secondary-igw" {
    provider = aws.secondary
    vpc_id   = aws_vpc.secondary_vpc.id

    tags = {
        Name = "Secondary-IGW-${var.secondary_region}"
    }
}

# primary route table
resource "aws_route_table" "primary_rt" {
    provider = aws.primary
    vpc_id   = aws_vpc.primary_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.primary-igw.id
    }

    tags = {
        Name = "Primary-Route-Table-${var.primary_region}"
    }
}

# secondary route table
resource "aws_route_table" "secondary_rt" {
    provider = aws.secondary
    vpc_id   = aws_vpc.secondary_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.secondary-igw.id
    }

    tags = {
        Name = "Secondary-Route-Table-${var.secondary_region}"
    }
}

# primary route table association
resource "aws_route_table_association" "primary_rta" {
    provider       = aws.primary
    subnet_id      = aws_subnet.primary_subnet.id
    route_table_id = aws_route_table.primary_rt.id
}

# secondary route table association
resource "aws_route_table_association" "secondary_rta" {
    provider       = aws.secondary
    subnet_id      = aws_subnet.secondary_subnet.id
    route_table_id = aws_route_table.secondary_rt.id
}

# aws_vpc_peering_connection
resource "aws_vpc_peering_connection" "primary_to_secondary" {
    provider              = aws.primary
    vpc_id                = aws_vpc.primary_vpc.id
    peer_vpc_id           = aws_vpc.secondary_vpc.id
    peer_region           = var.secondary_region
    auto_accept           = false

    timeouts {
        create = "10m"
    }

    tags = {
        Name = "Primary-to-Secondary-Peering"
    }
}

# aws_vpc_peering_connection_accepter
resource "aws_vpc_peering_connection_accepter" "secondary_accepter" {
    provider                  = aws.secondary
    vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
    auto_accept               = true

    tags = {
        Name = "Primary-to-Secondary-Peering-Accepter"
        Side = "Secondary"
    }
}

# route from primary to secondary
resource "aws_route" "primary_to_secondary_route" {
    provider                  = aws.primary
    route_table_id            = aws_route_table.primary_rt.id
    destination_cidr_block    = var.secondary_vpc_cidr
    vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
    depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}

# route from secondary to primary
resource "aws_route" "secondary_to_primary_route" {
    provider                  = aws.secondary
    route_table_id            = aws_route_table.secondary_rt.id
    destination_cidr_block    = var.primary_vpc_cidr
    vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
    depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}

# Security Groups
resource "aws_security_group" "primary_sg" {
    provider = aws.primary
    name     = "Primary-SG-${var.primary_region}"
    description = "Security group for primary VPC"
    vpc_id   = aws_vpc.primary_vpc.id

    tags = {
        Name = "Primary-SG-${var.primary_region}"
    }
}

# Security Group Ingress and Egress Rules for Primary Security Group
resource "aws_vpc_security_group_ingress_rule" "primary_sg_ingress_SSH" {
    provider          = aws.primary
    security_group_id = aws_security_group.primary_sg.id
    cidr_ipv4         = "0.0.0.0/0"
    from_port         = 22
    ip_protocol       = "tcp"
    to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "primary_sg_ingress_ICMP" {
    provider          = aws.primary
    security_group_id = aws_security_group.primary_sg.id
    cidr_ipv4         = var.secondary_vpc_cidr
    from_port         = -1
    ip_protocol       = "icmp"
    to_port           = -1
}

resource "aws_vpc_security_group_ingress_rule" "primary_sg_ingress_HTTP" {
    provider          = aws.primary
    security_group_id = aws_security_group.primary_sg.id
    cidr_ipv4         = var.secondary_vpc_cidr
    from_port         = 0
    ip_protocol       = "tcp"
    to_port           = 65535
}

resource "aws_vpc_security_group_egress_rule" "primary_sg_egress" {
    provider          = aws.primary
    security_group_id = aws_security_group.primary_sg.id
    cidr_ipv4         = "0.0.0.0/0"
    ip_protocol       = "-1"
}

# Security Groups for Secondary VPC
resource "aws_security_group" "secondary_sg" {
    provider    = aws.secondary
    name        = "Secondary-SG-${var.secondary_region}"
    description = "Security group for secondary VPC"
    vpc_id      = aws_vpc.secondary_vpc.id

    tags = {
        Name = "Secondary-SG-${var.secondary_region}"
    }
}

# Security Group Ingress and Egress Rules for Secondary Security Group
resource "aws_vpc_security_group_ingress_rule" "secondary_sg_ingress_SSH" {
    provider          = aws.secondary
    security_group_id = aws_security_group.secondary_sg.id
    cidr_ipv4         = "0.0.0.0/0"
    from_port         = 22
    ip_protocol       = "tcp"
    to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "secondary_sg_ingress_ICMP" {
    provider          = aws.secondary
    security_group_id = aws_security_group.secondary_sg.id
    cidr_ipv4         = var.primary_vpc_cidr
    from_port         = -1
    ip_protocol       = "icmp"
    to_port           = -1
}

resource "aws_vpc_security_group_ingress_rule" "secondary_sg_ingress_HTTP" {
    provider          = aws.secondary
    security_group_id = aws_security_group.secondary_sg.id
    cidr_ipv4         = var.primary_vpc_cidr
    from_port         = 0
    ip_protocol       = "tcp"
    to_port           = 65535
}

resource "aws_vpc_security_group_egress_rule" "secondary_sg_egress" {
    provider          = aws.secondary
    security_group_id = aws_security_group.secondary_sg.id
    cidr_ipv4         = "0.0.0.0/0"
    ip_protocol       = "-1"
}

# EC2 Instances
resource "aws_instance" "primary_instance" {
    provider               = aws.primary
    ami                    = data.aws_ami.ubuntu_primary.id
    instance_type          = var.instance_type
    subnet_id              = aws_subnet.primary_subnet.id
    vpc_security_group_ids = [aws_security_group.primary_sg.id]
    user_data              = file("scripts/primary.sh")
    key_name               = var.primary_key_name 

    tags = {
        Name = "Primary-Instance-${var.primary_region}"
        Region = var.primary_region
    }
}

# EC2 Instance in Secondary VPC
resource "aws_instance" "secondary_instance" {
    provider               = aws.secondary
    ami                    = data.aws_ami.ubuntu_secondary.id
    instance_type          = var.instance_type
    subnet_id              = aws_subnet.secondary_subnet.id
    vpc_security_group_ids = [aws_security_group.secondary_sg.id]
    user_data              = file("scripts/secondary.sh")
    key_name               = var.secondary_key_name 

    tags = {
        Name = "Secondary-Instance-${var.secondary_region}"
        Region = var.secondary_region
    }
}