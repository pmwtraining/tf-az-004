# Day 03 — Configuration, Networking and Modules

**Classroom hours:** 09:00–16:00<br>
**Total duration:** 420 minutes (7 hours)<br>
**Protected revision and exam-practice time:** 75 minutes

## Instructor timetable

| Time | Duration | Session |
|---|---:|---|
| 09:00–09:15 | 15 min | Welcome, objectives, environment check and recap |
| 09:15–09:45 | 30 min | Module 10 — Resource Dependencies (focused recap and graph interpretation) |
| 09:45–10:20 | 35 min | Module 11 — Lifecycle Meta-Arguments (focused recap and plan interpretation) |
| 10:20–10:35 | 15 min | Morning break |
| 10:35–11:35 | 60 min | Module 12 — Virtual Networks and Subnets |
| 11:35–12:35 | 60 min | Module 13 — Network Security Groups and Firewall Rules |
| 12:35–13:20 | 45 min | Lunch |
| 13:20–14:30 | 70 min | Module 14 — Connecting VMs to Azure Networks |
| 14:30–14:45 | 15 min | Afternoon break |
| 14:45–16:00 | 75 min | Revision, exam-style questions, knowledge gaps and practical consolidation |

## Lab timeboxes

- **Module 10 — 30 minutes:** revisit implicit and explicit dependencies, inspect the graph and interpret the plan. Do not repeat the full lab from scratch.
- **Module 11 — 35 minutes:** revisit lifecycle meta-arguments, focus on when each is appropriate and interpret the isolated demonstration plans. Do not repeat the full lab from scratch.
- **Module 12 — 60 minutes:** design a VNet address space, create two subnets, run format/init/validate/plan and explain CIDR choices.
- **Module 13 — 60 minutes:** create an NSG, define a small set of carefully scoped rules, look up the existing subnet, associate the NSG and interpret rule priority and traffic flow.
- **Module 14 — 70 minutes:** look up the existing VNet, subnet and NSG; create a NIC and VM; inspect dependencies and review the plan. Azure deployment is not part of the timed core lab unless explicitly authorised and prepared.

## Delivery controls

1. Modules 10 and 11 are consolidation/revision sessions because their full labs are already complete.
2. Module 12 owns the VNet and subnet resources in its local state.
3. Module 13 discovers the existing VNet and subnet with Azure data sources. It owns the NSG, rules and subnet-to-NSG association; it must not manage the VNet or subnet again.
4. Module 14 discovers the existing VNet, subnet and NSG with Azure data sources. It creates only its own NIC and VM; it must not manage the network or NSG resources again.
5. These data-source dependencies require prerequisite resources to exist in Azure. If students are not authorised to apply Modules 12 and 13, the instructor must prepare equivalent resources before Modules 13 and 14. A plan-only lab does not create resources for later data sources to discover.
6. Use prepared student variables and the assigned resource group; avoid spending classroom time on account administration.
7. The core outcome for each module is a valid configuration and a reasoned Terraform plan. Deployment is optional and requires instructor authorisation.
8. If a lab overruns, defer optional deployment, extended troubleshooting and additional rule variations. Protect the 75-minute revision block.
9. Use the revision block for Terraform workflow, dependencies, lifecycle, variables, networking, state concepts and exam-style scenario questions.

## Environment baseline for Modules 12–14

- Terraform CLI: **1.12.2**
- AzureRM provider: **4.74.0**
- Azure region: **Norway West (`norwaywest`)**
- VM size: **Standard DSv5 series** for Module 14; verify a suitable SKU is available in the region and classroom quota before deployment.
- State: local in each module.
- Scope: assigned student resource group only.

## Instructor preparation

Before delivery, decide whether Modules 12 and 13 will be applied in the classroom or whether the instructor will prepare the prerequisite VNet, subnet and NSG resources. Verify the resource names and assigned resource groups used by the student data-source lookups. Do not assume that a successful plan in one module makes resources available to data sources in another module.

Do not deploy billable resources without the required authorisation. Keep any instructor-prepared resources within the intended classroom resource groups and apply the course cleanup controls.
