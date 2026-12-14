# Module 10 – Resource Dependencies and `depends_on`

## Purpose
Learn how Terraform builds a dependency graph and determines resource operation order. Compare implicit dependencies created by references with explicit dependencies declared using `depends_on`.

## Learning outcomes
Students will be able to:
1. Explain implicit and explicit dependencies.
2. Identify dependencies created by resource references.
3. Inspect a Terraform dependency graph.
4. Explain when an explicit dependency is justified.
5. Interpret dependency order during create and destroy operations.

## Baseline
- Terraform CLI **1.12.2** (`required_version = "= 1.12.2"`).
- AzureRM provider **4.74.0**.
- Region `uksouth`.
- Existing student resource group (default `rg-tf004-student01`).
- Local state; no remote backend.
- This lab does not create or delete the student resource group.

## Architecture
The lab defines a virtual network, subnet, network security group, subnet/NSG association, and an unattached network interface. It does not create a VM or public IP.

```text
Existing student resource group (data source)
       |                         |
       v                         v
Virtual network             Network security group
       |
       v
     Subnet
       |                         |
       +------> Subnet/NSG association
                              |
                              | explicit depends_on
                              v
                       Network interface
```

The NIC has an implicit dependency on the subnet through `subnet_id`. Its explicit `depends_on` also makes it wait for the subnet/NSG association.

## Student setup
1. Open Azure Cloud Shell and select PowerShell or Bash.
2. Confirm the assigned student subscription and resource group.
3. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars`.
4. Enter the correct subscription ID. Never commit the real `terraform.tfvars`.
5. Follow the matching shell instructions in `powershell/` or `bash/`.

## Exercises

### 1. Identify implicit dependencies
Inspect `terraform/main.tf`. Find:
- The virtual network reference in the subnet.
- The subnet and NSG references in the association.
- The subnet reference in the NIC.

Explain how these references create dependency edges without `depends_on`.

### 2. Inspect the dependency graph
From the `terraform` directory, run:
```shell
terraform init
terraform validate
terraform graph
```
Inspect the DOT output. Render it with Graphviz if available.

### 3. Identify the explicit dependency
Inspect the NIC resource. Explain why it depends explicitly on the subnet/NSG association instead of repeating the subnet dependency already inferred from `subnet_id`.

### 4. Compare graph behavior
Temporarily comment out the NIC `depends_on` block, run `terraform graph`, and compare the graph. Restore the original block. Do not apply the modified configuration.

### 5. Plan and explain
Run `terraform plan`. Explain the proposed operations and their dependency ordering. A plan does not prove that Azure resources have been created.

### 6. Optional deployment
Only with instructor authorization, run `terraform apply`. Inspect the Module 10 resources in Azure Portal.

### 7. Cleanup
Only with instructor authorization, review a destroy plan and remove Module 10 resources. Preserve the student resource group and resources belonging to other modules.

## Key teaching point
Terraform infers dependencies from references such as `subnet_id = azurerm_subnet.lab.id`. Use `depends_on` only for hidden dependencies Terraform cannot infer from expressions. Unnecessary explicit dependencies can make plans more conservative and reduce parallelism.

## Assessment
Students explain the dependency chain, identify implicit and explicit edges, interpret the graph, and justify the explicit dependency.

## Certification mapping
- **4b** – Use references between resources.
- **4f** – Understand resource dependencies.
- **3a–3d** – Core workflow: initialize, validate, plan, and interpret configuration.

This lab does not claim coverage of lifecycle rules, custom conditions, preconditions/postconditions, Vault, ephemeral values, or write-only arguments.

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
