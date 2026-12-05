# INSTRUCTOR — Update Module 10 README
# This script only updates the README. It does not run Terraform or change Azure resources.

Set-Location "/usr/csuser/clouddrive/tf-az-004"
$ErrorActionPreference = "Stop"

$Readme = "./Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/README.md"

if (-not (Test-Path -LiteralPath $Readme -PathType Leaf)) {
    throw "README not found: $Readme"
}

$ExistingContent = Get-Content -LiteralPath $Readme -Raw

if ($ExistingContent -match '(?m)^## Terraform Resource Dependency Graph\s*$') {
    Write-Host "The dependency graph section is already present. No changes made." -ForegroundColor Yellow
}
else {
    $Section = @'

## Terraform Resource Dependency Graph

Terraform builds a dependency graph to determine the order in which resources are created, updated and destroyed.

### Visual dependency diagram

```mermaid
flowchart TD
    RG[Existing Student Resource Group]

    RG --> VNET[Virtual Network]
    RG --> NSG[Network Security Group]

    VNET --> SUBNET[Subnet]

    SUBNET --> ASSOC[Subnet / NSG Association]
    NSG --> ASSOC

    ASSOC --> NIC[Network Interface]

    style NIC fill:#d5f5e3,stroke:#239b56
    style ASSOC fill:#d6eaf8,stroke:#2874a6
    style RG fill:#fcf3cf,stroke:#b7950b
```

The arrows show dependency flow from a prerequisite resource to the resource that depends on it. Terraform's raw DOT graph displays edges in the opposite direction: from a dependent resource to its dependency.

### Student exercise

1. Identify at least three implicit dependencies in the configuration.
2. Locate the explicit `depends_on` argument in the network interface resource.
3. Explain why the network interface must wait for the subnet and NSG association.
4. Run `terraform graph` and inspect the relationships.
5. Temporarily comment out the `depends_on` argument and generate the graph again. Do not run `terraform apply`.
6. Compare the two graphs and explain what changed.
7. Restore `depends_on` and run `terraform validate`.

### Learning outcomes

After completing this exercise, you should be able to:

- Explain the difference between implicit and explicit dependencies.
- Identify dependencies between Terraform resources.
- Interpret the Terraform dependency graph.
- Explain how dependencies affect resource creation and destruction order.
- Recognize when an explicit `depends_on` is appropriate.

**Safety:** This exercise requires no `terraform apply` or `terraform destroy`.
'@

    Add-Content -LiteralPath $Readme -Value $Section -Encoding utf8
    Write-Host "Module 10 README dependency graph section appended." -ForegroundColor Green
}

Write-Host "`nREADME ending:" -ForegroundColor Cyan
Get-Content -LiteralPath $Readme -Tail 65
