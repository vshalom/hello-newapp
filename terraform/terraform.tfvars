# Values used for the real run (see the Region section of the README).
# The task asks for us-east-1, but the organization policy of the AWS account I used only allows eu-north-1.
# For the AWS Academy lab, or any account without that restriction, use:
#   region            = "us-east-1"
#   availability_zone = "us-east-1a"
region            = "eu-north-1"
availability_zone = "eu-north-1a"

# Optional. By default Terraform detects my current public IP at plan time and allows only that /32.
# allowed_cidr = "203.0.113.10/32"

# Only non-secret values belong in this file, because it is committed.
