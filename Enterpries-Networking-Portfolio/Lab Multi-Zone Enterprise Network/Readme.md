# Secure Multi-Zone Enterprise Network (Inter-VLAN Routing & Infrastructure Lockdown)

## Project Overview
This repository contains the design, implementation, and security hardening of a production-grade three-tier enterprise network architecture simulated via Cisco Packet Tracer. The objective of this project is to demonstrate segmenting corporate assets into isolated broadcast domains (VLANs), engineering efficient Inter-VLAN routing, and applying structural perimeter defenses to protect sensitive management zones.

## Network Architecture & Design
The topology utilizes a **Router-on-a-Stick (RoaS)** model leveraging a single physical trunk link to manage traffic across three logically isolated subnets:

* **VLAN 10 | Corporate Zone (`192.168.10.0/24`):** Allocated for general internal employee workstations and operational traffic.
* **VLAN 20 | Server Zone (`192.168.20.0/24`):** Houses business-critical infrastructure, hosting enterprise services such as Active Directory, DNS, and application servers.
* **VLAN 30 | Restricted Security Zone (`192.168.30.0/24`):** Highly isolated zone reserved exclusively for network administrators, security monitoring engines, and core terminal management.

---

## Technical Implementation Details

### 1. Layer 2 Switching & Segmenting
* Configured distinct VLAN broadcast domains on the Cisco 2960 switch database.
* Provisioned physical ports into explicit access modes mapped directly to assigned operational zones.
* Configured an `802.1Q` encapsulation trunk link on interface `FastEthernet 0/1` to aggregate and transport multi-VLAN tagged traffic to the core layers.

### 2. Layer 3 Routing Logic
* Initialized sub-interfaces on the Cisco Core Router (`Gi0/0.10`, `Gi0/0.20`, `Gi0/0.30`) to serve as default gateways for respective subnets.
* Deployed localized automated IP allocation architectures by configuring internal DHCP pools directly on the router to dynamically manage corporate and server endpoints.
* Engineered static overrides for high-security infrastructure elements to bypass dynamic broadcast dependencies, eliminating common edge risks like APIPA failovers.

### 3. Cybersecurity & Perimeter Hardening
* Engineered and compiled **Extended Access Control Lists (ACLs)** targeting the layer-3 ingress boundaries.
* Implemented precise traffic inspection policies: Explicitly **Denying** the Corporate Zone (`VLAN 10`) from probing, pinging, or mapping the Restricted Security Zone (`VLAN 30`).
* Configured catch-all forwarding protocols (`permit ip any any`) ensuring non-restricted traffic maintains seamless bidirectional pathways across trusted nodes.

---

## Verification & Proof of Functionality

### Core Routing Engine Validation
Running `show ip route` confirms the core routing engine successfully populates the routing table with directly connected operational networks:
* `C 192.168.10.0/24 is directly connected, GigabitEthernet0/0.10`
* `C 192.168.20.0/24 is directly connected, GigabitEthernet0/0.20`
* `C 192.168.30.0/24 is directly connected, GigabitEthernet0/0.30`

### Firewall Policy Enforcement Tests
* **VLAN 10 to VLAN 20:** `Ping 192.168.20.x` returns **Success (0% packet loss)**. Internal employees maintain verified access to critical server infrastructure.
* **VLAN 10 to VLAN 30:** `Ping 192.168.30.50` returns **Request Timed Out / Dropped**. The applied extended ACL efficiently black-holes unauthorized data streams attempting to cross into the security perimeter.

---

## Repository Contents
* `enterprise_topology.pkt` - The complete Cisco Packet Tracer network simulation file.
* `router_config.txt` - Raw Cisco IOS running configurations for the core router layer.
* `switch_config.txt` - Raw Cisco IOS running configurations for the access/distribution switch layer.