# ADR 0008: Hub and spoke network without firewall

Status: accepted

## Decision
- One hub network (10.0.0.0/22) and one spoke for the Lakeside demo (10.1.0.0/22), peered in both directions. New spokes get the next /22 and peer only with the hub.
- Every subnet has a network security group with an explicit rule denying inbound traffic from the internet.
- No public IP addresses anywhere. Subnets are private: they have no default outbound internet access.
- No firewall, route table or private DNS zone yet.

## Why
The firewall is the only part of a hub that costs real money while it exists, and the demo does not need traffic inspection to prove the design. Peering, NSGs and address planning show the structure without the cost.

## Consequences
- Machines in the spoke cannot reach the internet. The Lakeside stage must provide outbound access deliberately (for example a NAT gateway during the demo window) and its cost is checked before use.
- Adding the firewall later means a firewall subnet in the hub, a route table on the spoke subnet sending 0.0.0.0/0 to it, and a policy exemption for the firewall's public IP.
- All spoke traffic stays inside Azure's private network.
