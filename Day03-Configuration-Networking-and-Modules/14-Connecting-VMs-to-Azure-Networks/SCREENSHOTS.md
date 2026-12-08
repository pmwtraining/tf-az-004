# Module 14 — Screenshot Evidence Checklist

Course: PMWI Terraform Associate 004 — Azure
Terraform CLI: 1.12.2
AzureRM Provider: 4.74.0
Region: Norway West
Student resource group: rg-tf004-student01

## Required Evidence

| ID | Filename | Evidence purpose | Learning outcome |
|---|---|---|---|
| M14-01 | M14-01-terraform-plan.png | Terraform plan showing the NIC and Linux VM configuration, VM size and region | Interpret the plan and confirm Module 14 resource ownership |
| M14-02 | M14-02-vm-network-details.png | Azure Portal VM/NIC networking details showing private IP, VNet, subnet and NSG, with no public IP | Verify VM network attachment and private addressing |
| M14-03 | M14-03-http-application-response.png | Azure Run Command output showing cloud-init complete, service active and HTTP 200 | Verify the application endpoint is operational |

## Evidence Capture Instructions

### M14-01 — Terraform Plan

Location:
terraform/

PowerShell command:

    terraform plan -input=false

Capture the plan showing the VM and NIC configuration and no unexpected changes.

### M14-02 — VM Network Details

Azure Portal navigation:

Virtual machines > vm-tf004-student01 > Networking

The screenshot should show:

- VM: vm-tf004-student01
- Status: Running
- Size: Standard_D2s_v5
- Private IP: 10.40.1.4
- No public IP
- Virtual network: vnet-tf004-student01
- Subnet: snet-app
- Network security group: nsg-app-tf004-student01

Instructor/student distinction:

An instructor Portal screenshot is acceptable as instructor verification evidence. It must not be represented as proof that a student account can independently view the VM.

Student Portal access is a separate verification activity.

### M14-03 — Application Response

Run from PowerShell:

    az vm run-command invoke `
        --resource-group "rg-tf004-student01" `
        --name "vm-tf004-student01" `
        --command-id RunShellScript `
        --scripts "cloud-init status --wait; systemctl is-active tf004-web.service; curl -s -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' http://127.0.0.1:8080/" `
        --query "value[0].message" `
        --output tsv

Expected output:

    status: done
    active
    HTTP_STATUS=200

## Evidence Storage

Save all screenshots in this module's evidence directory using the exact filenames listed above.

Do not include credentials, private SSH keys, Terraform state files or secrets in screenshots.

## Sign-off Criteria

- All three required screenshot files are present.
- No required screenshot is missing.
- No unlisted PNG files are present.
- Evidence supports the stated learning outcomes.
