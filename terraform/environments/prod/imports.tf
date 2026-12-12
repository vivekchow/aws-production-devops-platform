
# ============================================
# TaskFlow Production - AWS Resource Imports
# Region: us-east-1
# ============================================

# 1. VPC

import {
  to = aws_vpc.taskflow
  id = "vpc-0e2ec20a5d865b10d"
}

# 2. Public Subnets

import {
  to = aws_subnet.public_a
  id = "subnet-07ff99d3f813c0593"
}

import {
  to = aws_subnet.public_b
  id = "subnet-043d2bb3129923043"
}

# 3. Private Application Subnets

import {
  to = aws_subnet.app_private_a
  id = "subnet-09516f539a6982f03"
}

import {
  to = aws_subnet.app_private_b
  id = "subnet-05035d74b4213665f"
}

# 4. Private Database Subnets

import {
  to = aws_subnet.db_private_a
  id = "subnet-0228380f7d231b552"
}

import {
  to = aws_subnet.db_private_b
  id = "subnet-031d23b5a78efb199"
}

# 5. Internet Gateway

import {
  to = aws_internet_gateway.taskflow
  id = "igw-0245f6be41987d501"
}

# 6. Elastic IP

import {
  to = aws_eip.nat_a
  id = "eipalloc-0dd3d62a23645521d"
}

# 7. NAT Gateway

import {
  to = aws_nat_gateway.nat_a
  id = "nat-0e3691a6ad2262356"
}

# 8. Route Tables

import {
  to = aws_route_table.public
  id = "rtb-054483281930bcbd7"
}

import {
  to = aws_route_table.private
  id = "rtb-006b2d0b1c5381013"
}

# 9. Routes

import {
  to = aws_route.public_internet
  id = "rtb-054483281930bcbd7_0.0.0.0/0"
}

import {
  to = aws_route.private_nat
  id = "rtb-006b2d0b1c5381013_0.0.0.0/0"
}

# 10. Public Route Table Associations

import {
  to = aws_route_table_association.public_a
  id = "subnet-07ff99d3f813c0593/rtb-054483281930bcbd7"
}

import {
  to = aws_route_table_association.public_b
  id = "subnet-043d2bb3129923043/rtb-054483281930bcbd7"
}

# 11. Private Route Table Associations

import {
  to = aws_route_table_association.app_private_a
  id = "subnet-09516f539a6982f03/rtb-006b2d0b1c5381013"
}

import {
  to = aws_route_table_association.app_private_b
  id = "subnet-05035d74b4213665f/rtb-006b2d0b1c5381013"
}

import {
  to = aws_route_table_association.db_private_a
  id = "subnet-0228380f7d231b552/rtb-006b2d0b1c5381013"
}

import {
  to = aws_route_table_association.db_private_b
  id = "subnet-031d23b5a78efb199/rtb-006b2d0b1c5381013"
}

# 12. Security Groups

import {
  to = aws_security_group.alb
  id = "sg-07e4eb49eccf1cba1"
}

import {
  to = aws_security_group.eks
  id = "sg-0ab2b7a211e5287a7"
}

import {
  to = aws_security_group.rds
  id = "sg-075f52746f168a26f"
}
