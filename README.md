# tf-demo-web-modern

Terraform **1.17** solution repo built on `terraform-aws-demo-web` `v2.0.0`.

- adopts the existing shared security group and Elastic IP through `import` blocks (no recreate)
- creates only the **green** EC2 instance
- cutover is one variable: `active_color` (`blue` to `green`)

State: S3 bucket `tf-upgrade-demo-state-sunilp1986`, key `modern/terraform.tfstate`, S3-native locking.

Setup: copy `terraform.tfvars.example` to `terraform.tfvars`, fill in ids from the legacy stack outputs.

Run order (human-approved, never automatic):
1. Legacy repo releases the SG and EIP from its state (`removed` blocks with `destroy = false`) and is applied.
2. `terraform plan` here: imports SG, EIP and association, creates green. No changes to the security group.
3. `terraform apply`. Test green directly: `curl http://<green_public_ip>`.
4. Cutover: set `active_color = "green"`, plan, apply. `curl http://<elastic_ip>` now shows green.
5. Rollback: set `active_color = "blue"` and apply.
