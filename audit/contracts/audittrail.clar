;; Audit Trail Contract - Security and Compliance Tracking
;; Tracks all critical operations for security and compliance

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_INVALID_INPUT (err u201))

;; Event Types
(define-constant EVENT_IDENTITY_CREATED u1)
(define-constant EVENT_CLAIM_ADDED u2)
(define-constant EVENT_CLAIM_VERIFIED u3)
(define-constant EVENT_ACCESS_GRANTED u4)
(define-constant EVENT_ACCESS_REVOKED u5)
(define-constant EVENT_VERIFIER_AUTHORIZED u6)
(define-constant EVENT_CONTRACT_PAUSED u7)
(define-constant EVENT_CONTRACT_RESUMED u8)

;; Data Variables
(define-data-var next-event-id uint u1)
(define-data-var authorized-contracts (list 10 principal) (list))

;; Data Maps
(define-map audit-events
  { event-id: uint }
  {
    event-type: uint,
    actor: principal,
    target: (optional principal),
    identity-id: (optional uint),
    claim-type: (optional (string-ascii 50)),
    timestamp: uint,
    block-height: uint,
    metadata: (string-ascii 200)
  }
)

(define-map contract-permissions
  { contract: principal }
  { is-authorized: bool, authorized-at: uint }
)

;; Private Functions
(define-private (is-authorized-contract (contract principal))
  (default-to false (get is-authorized (map-get? contract-permissions { contract: contract })))
)



;; Public Functions

;; Log audit event (authorized contracts only)
(define-public (log-event
  (event-type uint)
  (target (optional principal))
  (identity-id (optional uint))
  (claim-type (optional (string-ascii 50)))
  (metadata (string-ascii 200))
)
  (let ((event-id (var-get next-event-id))
        (safe-target (if (is-some target) target none))
        (safe-identity-id (if (is-some identity-id) identity-id none))
        (safe-claim-type (if (is-some claim-type) claim-type none))
        (safe-metadata (if (> (len metadata) u0) metadata "")))
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-authorized-contract tx-sender)) ERR_NOT_AUTHORIZED)
    (asserts! (and (>= event-type u1) (<= event-type u8)) ERR_INVALID_INPUT)
    ;; Validate metadata is not empty
    (asserts! (> (len safe-metadata) u0) ERR_INVALID_INPUT)

    ;; Store audit event directly
    (map-set audit-events
      { event-id: event-id }
      {
        event-type: event-type,
        actor: tx-sender,
        target: safe-target,
        identity-id: safe-identity-id,
        claim-type: safe-claim-type,
        timestamp: stacks-block-height,
        block-height: stacks-block-height,
        metadata: safe-metadata
      }
    )

    ;; Increment event ID
    (var-set next-event-id (+ event-id u1))

    (ok event-id)
  )
)

;; Authorize contract (owner only)
(define-public (authorize-contract (contract principal))
  (let ((safe-contract (if (is-standard contract) contract contract)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)

    (map-set contract-permissions
      { contract: safe-contract }
      { is-authorized: true, authorized-at: stacks-block-height }
    )

    (ok true)
  )
)

;; Revoke contract authorization (owner only)
(define-public (revoke-contract (contract principal))
  (let ((safe-contract (if (is-standard contract) contract contract)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)

    (map-set contract-permissions
      { contract: safe-contract }
      { is-authorized: false, authorized-at: stacks-block-height }
    )

    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-event (event-id uint))
  (map-get? audit-events { event-id: event-id })
)

(define-read-only (get-events-count)
  (- (var-get next-event-id) u1)
)

(define-read-only (is-contract-authorized (contract principal))
  (let ((safe-contract (if (is-standard contract) contract contract)))
    (is-authorized-contract safe-contract))
)

;; Get events by type (simplified version - in production would need pagination)
(define-read-only (get-events-by-actor (actor principal))
  (ok "Use off-chain indexing for complex queries")
)

(define-read-only (get-events-by-identity (identity-id uint))
  (ok "Use off-chain indexing for complex queries")
)
