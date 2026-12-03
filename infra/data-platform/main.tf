# ---------- S3 ----------
# APPSEC_AWS_20 on aws_s3_bucket.public_a  -> SUPPRESSED by the exception from step 1.5
resource "aws_s3_bucket" "public_a" {
  bucket = "acme-dp-website-assets"
  acl    = "public-read"
}

# APPSEC_AWS_20 on aws_s3_bucket.public_b  -> BLOCKS (same rule, different resource)
resource "aws_s3_bucket" "public_b" {
  bucket = "acme-dp-raw-exports"
  acl    = "public-read"
}

# ---------- EBS ----------  APPSEC_AWS_3 -> blocks
resource "aws_ebs_volume" "warehouse_data" {
  availability_zone = "us-east-1a"
  size              = 500
  encrypted         = false
}

# ---------- IAM ----------  APPSEC_AWS_62 / 63 / 355 / 290 ... -> block
resource "aws_iam_policy" "etl_admin" {
  name   = "acme-dp-etl-admin"
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "*", Resource = "*" }]
  })
}

# APPSEC_AWS_60 -> blocks
resource "aws_iam_role" "etl_runner" {
  name = "acme-dp-etl-runner"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { AWS = "*" } }]
  })
}

# ---------- EC2 ----------  APPSEC_AWS_88 -> blocks
resource "aws_instance" "bastion" {
  ami                         = "ami-0c55b159cbfafe1f0"
  instance_type               = "t3.micro"
  associate_public_ip_address = true
}

# ---------- GCP ----------  APPSEC_GCP_28 -> blocks
resource "google_storage_bucket" "exports" {
  name     = "acme-dp-exports"
  location = "US"
}
resource "google_storage_bucket_iam_member" "exports_public" {
  bucket = google_storage_bucket.exports.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# ---------- Azure ----------  APPSEC_AZURE_9 -> blocks
resource "azurerm_network_security_rule" "rdp_any" {
  name                        = "allow-rdp-any"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = "acme-dp-rg"
  network_security_group_name = "acme-dp-nsg"
}
