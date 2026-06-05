# Advanced Service Provider Routing & Peering (eBGP)

## Project Overview
This project demonstrates the implementation and verification of **Border Gateway Protocol (BGP)**, the routing protocol that powers the global internet. The objective of this lab is to architect an external BGP (**eBGP**) session connecting an Enterprise Edge network to an Internet Service Provider (ISP) core router. This setup simulates how private corporate networks advertise their public IP spaces and achieve dynamic, internet-scale connectivity across distinct Autonomous Systems (AS).

## Network Architecture & Design
The infrastructure is segmented into two distinct administrative domains called Autonomous Systems:

* **Enterprise Administrative Domain (AS 65001):** Consists of an internal corporate network hosting localized resources, simulated by `Corporate_Web_Server` (`192.168.50.50`) sitting behind the `Enterprise_Edge` gateway.
* **Internet Service Provider Core Domain (AS 65002):** Represents the public internet infrastructure routing traffic for external entities, simulated by `Internet_User_PC` (`8.8.8.8`) sitting behind the `ISP_Core_Router`.
* **Public Transit Peering WAN (`198.51.100.0/30`):** A scoped point-to-point Layer 3 WAN link dedicated entirely to the eBGP peering relationship:
  * `Enterprise_Edge` WAN Port (Gi0/1): `198.51.100.1`
  * `ISP_Core_Router` WAN Port (Gi0/1): `198.51.100.2`

---

## Technical Implementation Details

### 1. Manual Peering Mechanics (TCP Handshake)
Unlike IGPs (such as OSPF) that leverage automated multicast discovery, BGP operates explicitly on top of a reliable TCP transport mechanism. Sessions require precise, manual peer declarations defining the neighbor's interface IP and remote AS boundaries.

### 2. Prefixes and Path Advertisement
* Initialized BGP routing processes globally using explicit, globally recognized private Autonomous System Numbers (ASN).
* Used the IOS `network` mask syntax to explicitly advertise local IP subnets into the global BGP routing table, allowing the ISP to learn the path back to the Enterprise LAN and vice versa.

---

## Diagnostics & Real-World Troubleshooting Log

### Troubleshooting Context: Resolving Peer Pointer Mismatches
During the initial staging phase, the peering state failed to transition to established. Running operational analytics revealed that a typographical input error occurred on the ISP core routing node. 

**Root Cause Analysis:** The ISP routing block was configured with a neighbor statement pointing to an invalid host pointer address (`192.51.100.1`) instead of the true enterprise peer address (`198.51.100.1`). Because BGP mandates strict matching for the underlying TCP connection, the handshake dropped entirely.

**Remediation Action:** Cleared the invalid peer entry from the active BGP configuration using the standard negate syntax (`no neighbor 192.51.100.1 remote-as 65001`) and applied the correct configuration statement pointing directly to the target.

### Active BGP Convergence Verification
The moment the typo was rectified, the underlying TCP connection established successfully, exchanging routing information. The Cisco IOS logs confirm a healthy convergence:

```text
%BGP-5-ADJCHANGE: neighbor 198.51.100.1 Up