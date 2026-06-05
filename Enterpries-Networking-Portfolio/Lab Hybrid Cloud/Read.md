# Hybrid Cloud Infrastructure Integration (Site-to-Site IPSec VPN Tunnel)

## Project Overview
This project simulates the engineering of a secure, production-grade Hybrid Cloud infrastructure framework using Cisco Packet Tracer. The objective is to establish an encrypted, private communication channel linking an **On-Premise Corporate Data Center** directly to an isolated **Public Cloud VPC (Virtual Private Cloud)** environment over an untrusted public internet transit network using an **IPSec Site-to-Site VPN Tunnel**.

## Network Architecture & Design
The topology maps an on-premise hardware subnet to a flexible, cloud-allocated network block via virtualized edge gateways:

* **On-Premise Corporate Data Center (`192.168.10.0/24`):** Hosts internal private enterprise services, simulated by `Local_App_Server` (`192.168.10.50`) navigating through the `OnPrem_Edge_Router`.
* **Public Cloud VPC Segment (`172.16.0.0/16`):** Class B cloud-allocated infrastructure hosting compute workloads, simulated by `Cloud_Database_Instance` (`172.16.0.50`) routing behind the `Cloud_VPC_Gateway`.
* **Public Internet WAN Backbone (`203.0.113.0/30`):** An isolated point-to-point public transit boundary link:
  * On-Premise Public IP: `203.0.113.1`
  * Cloud Public IP: `203.0.113.2`

---

## Cryptographic & Security Configuration (IPSec Suite)

The security channel is constructed using a two-phase architecture to guarantee Confidentiality, Integrity, and Authentication (CIA Triad):

### 1. Phase 1: ISAKMP (Internet Security Association and Key Management Protocol)
Established a secure management frame to negotiate protection policies between edge gates:
* **Encryption Algorithm:** Advanced Encryption Standard (AES)
* **Hashing Algorithm:** Secure Hash Algorithm (SHA)
* **Authentication Method:** Pre-Shared Secret Key (`CISCO_CLOUD_SECRET`)
* **Diffie-Hellman Key Exchange:** Group 2

### 2. Phase 2: IPSec Data Tunnel Mechanics
Defined specific rules for formatting and encrypting operational corporate payloads traveling across the public link:
* **Transform Set Layer:** Encapsulating Security Payload with AES encryption and SHA Hash-Based Message Authentication Code (`esp-aes esp-sha-hmac`).
* **Interesting Traffic Identification:** Implemented strict Extended Access Control Lists (ACL 100) isolating exactly what source/destination traffic is authorized to trigger the crypto-engine.

### 3. Edge Optimization & Traffic Binding
* Configured directional default gateway routing statements to handle public routing across the internet link.
* Implemented strict interface maps to pin security crypto-policies directly to outward public interfaces (`Gi0/1`), preventing internal payload leaks.

---

## Verification, Diagnostics & Troubleshooting Log

### Troubleshooting Context: Resolving Interface Cryptographic Bounds
During initial deployments, internal hosts experienced transmission drops (`Request Timed Out`). Executing runtime analytics on the cryptographic state table via `show crypto isakmp sa` revealed empty allocation matrices. 

**Root Cause Analysis:** Diagnostic probing determined that a configuration block had bounds misaligned, binding the active encryption map to internal interface vectors (`Gi0/0`) instead of the public transport node (`Gi0/1`).

**Remediation Action:** Executed strict unbinding scripts on the internal node boundaries (`no crypto map MY_VPN_MAP`) and bound the target crypto engines to the public internet transport boundaries.

### Active Tunnel Verification
Once re-bound, sending a data packet from `Local_App_Server` successfully initialized the cryptographic handshake. Running `show crypto isakmp sa` confirms a verified, encrypted state:

```text
OnPrem_Edge_Router# show crypto isakmp sa
IPv4 Crypto ISAKMP SA
dst             src             state          conn-id slot status
203.0.113.2     203.0.113.1     QM_IDLE           1001    0 ACTIVE