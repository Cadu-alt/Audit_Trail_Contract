

# Audit Trail Contract - Security and Compliance Tracking

## Overview

The **Audit Trail Contract** provides a secure and immutable way to track critical operations for security, compliance, and accountability on the **Stacks blockchain**.
It records actions such as identity creation, claim verification, access control changes, and contract state transitions, ensuring full transparency and auditability.

This contract is designed to support **regulatory compliance**, **security auditing**, and **trust in decentralized applications (dApps)** by maintaining a tamper-proof log of events.

---

## Features

* 🔐 **Authorization Control**

  * Only the contract owner or explicitly authorized contracts can log audit events.
* 📜 **Event Tracking**

  * Logs key system actions like identity creation, claim verification, access granting/revoking, and contract lifecycle changes.
* 📊 **Immutable Audit Trail**

  * All events are timestamped with the Stacks block height, ensuring provable history.
* ✅ **Compliance Ready**

  * Helps organizations meet audit and governance requirements with transparent, verifiable logs.
* 🔎 **Read-Only Queries**

  * Fetch individual events, check total event count, and verify contract authorizations.

---

## Event Types

Each logged event corresponds to a specific action:

| Event Type          | Code |
| ------------------- | ---- |
| Identity Created    | `u1` |
| Claim Added         | `u2` |
| Claim Verified      | `u3` |
| Access Granted      | `u4` |
| Access Revoked      | `u5` |
| Verifier Authorized | `u6` |
| Contract Paused     | `u7` |
| Contract Resumed    | `u8` |

---

## Contract Functions

### 🔹 Public Functions

1. **Log Event**

   ```clarity
   (log-event (event-type uint) 
              (target (optional principal)) 
              (identity-id (optional uint)) 
              (claim-type (optional (string-ascii 50))) 
              (metadata (string-ascii 200)))
   ```

   Records a new audit event. Only the owner or authorized contracts can call this.

2. **Authorize Contract**

   ```clarity
   (authorize-contract (contract principal))
   ```

   Grants permission for a contract to log events. (Owner-only)

3. **Revoke Contract Authorization**

   ```clarity
   (revoke-contract (contract principal))
   ```

   Revokes event logging rights from a contract. (Owner-only)

---

### 🔹 Read-Only Functions

* **Get Event by ID**

  ```clarity
  (get-event (event-id uint))
  ```

  Fetches details of a specific audit event.

* **Get Events Count**

  ```clarity
  (get-events-count)
  ```

  Returns the total number of logged events.

* **Check Contract Authorization**

  ```clarity
  (is-contract-authorized (contract principal))
  ```

  Returns `true` if a contract is authorized.

* **Query Events by Actor/Identity** *(Simplified)*

  ```clarity
  (get-events-by-actor (actor principal))
  (get-events-by-identity (identity-id uint))
  ```

  Returns a note instructing off-chain indexing for advanced queries.

---

## Data Structures

* **Audit Events Map (`audit-events`)**
  Stores all logged events with details like event type, actor, target, timestamp, and metadata.

* **Contract Permissions Map (`contract-permissions`)**
  Tracks whether a contract is authorized to log events and when it was authorized/revoked.

* **Event ID Tracker (`next-event-id`)**
  Maintains the unique ID for the next audit event.

---

## Security Considerations

* Only the **contract owner** can authorize or revoke logging permissions.
* Unauthorized attempts to log events will fail with `ERR_NOT_AUTHORIZED`.
* Invalid event types are rejected with `ERR_INVALID_INPUT`.
* For complex queries (e.g., filtering by actor, identity, or claim type), use **off-chain indexing tools**.

---

## Example Use Cases

* **Compliance Monitoring**: Financial services recording KYC/AML checks.
* **Access Control Auditing**: Logging when user access is granted or revoked in an app.
* **Identity Management**: Tracking lifecycle events for decentralized identities (DIDs).
* **Smart Contract Governance**: Recording administrative changes like pausing/resuming contracts.

---

## License

This contract is released under the **MIT License**.
