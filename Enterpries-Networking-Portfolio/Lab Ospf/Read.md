# Multi-Site Corporate Scaling via Dynamic Routing (OSPF)

## Project Overview
This repository contains the architecture, configuration scripts, and operational verification for a multi-site corporate network expansion simulated in Cisco Packet Tracer. The project demonstrates how to scale an enterprise network across disparate geographical locations by establishing a point-to-point WAN backbone link and implementing **OSPF (Open Shortest Path First)** to orchestrate dynamic routing and automatic network discovery.

## Network Architecture & Design
The infrastructure links a Main Headquarters (HQ) site to a newly established remote Branch Office using an isolated point-to-point Layer 3 WAN channel:

* **Main Headquarters LAN (`192.168.1.0/24`):** Local user segment located at HQ, managed by the `HQ_Router` gateway (`192.168.1.1`).
* **Remote Branch Office LAN (`192.168.2.0/24`):** Local user segment located at the Branch, managed by the `Branch_Router` gateway (`192.168.2.1`).
* **Point-to-Point WAN Backbone (`10.0.0.0/30`):** A high-speed connection link intersecting the two sites. Engineered with a `/30` subnet mask to optimize IP allocation by restricting the domain to exactly two usable endpoint interfaces:
  * `HQ_Router` WAN Interface: `10.0.0.1`
  * `Branch_Router` WAN Interface: `10.0.0.2`

---

## Technical Implementation Details

### 1. Physical Layer Link Deployment
* Provisioned standalone Layer 2 switching matrices at both the HQ and Branch locations to handle localized endpoint traffic.
* Established a cross-site point-to-point connection linking the two core routing engines via their respective GigabitEthernet interfaces (`Gi0/1` to `Gi0/1`).

### 2. Dynamic Routing Engine Configuration (OSPFv2)
* Initialized OSPF Process ID `1` globally across both regional routing nodes.
* Configured distinct `Router-ID` addresses (`1.1.1.1` for HQ, `2.2.2.2` for Branch) to ensure unique cryptographic and administrative identifiers within the OSPF database.
* Executed inverted bit conversions to transform network criteria into **Wildcard Masks** to advertise networks accurately:
  * Local LAN scopes (`/24`) map to a `0.0.0.255` wildcard mask.
  * Point-to-point WAN links (`/30`) map to a `0.0.0.3` wildcard mask.
* Bound all operational interface scopes to **OSPF Area 0 (Backbone)** to enable rapid, zero-overhead convergence.

---

## Verification & Operational Proof

### OSPF Adjacency Convergence Validation
Upon executing the OSPF statements, the routing nodes successfully initiated a handshake sequence, verified interface parameters, and transitioned to a fully synchronized state. The Cisco IOS logs confirm convergence:

```text
%OSPF-5-ADJCHG: Process 1, Nbr 1.1.1.1 on GigabitEthernet0/1 from LOADING to FULL, Loading Done