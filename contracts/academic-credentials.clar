;; Academic Credentials NFT Contract
;; A system for issuing, verifying, and managing academic awards and honours as NFTs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-institution (err u101))
(define-constant err-not-token-owner (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-already-revoked (err u104))
(define-constant err-institution-exists (err u105))
(define-constant err-institution-not-found (err u106))
(define-constant err-invalid-recipient (err u107))
(define-constant err-token-revoked (err u108))
(define-constant err-unauthorized (err u109))
(define-constant err-institution-inactive (err u110))
(define-constant err-invalid-metadata (err u111))

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var total-institutions uint u0)
(define-data-var total-credentials-issued uint u0)
(define-data-var total-credentials-revoked uint u0)

;; Data Maps

;; Institution registry with comprehensive metadata
(define-map institutions
  principal
  {
    name: (string-ascii 100),
    country: (string-ascii 50),
    institution-type: (string-ascii 50),
    registration-date: uint,
    is-active: bool,
    total-issued: uint
  }
)

;; NFT ownership mapping
(define-map credential-owners
  uint
  principal
)

;; Comprehensive credential metadata
(define-map credential-metadata
  uint
  {
    recipient-name: (string-utf8 100),
    award-title: (string-utf8 150),
    award-type: (string-ascii 50),
    field-of-study: (string-utf8 100),
    honours-level: (string-ascii 30),
    issue-date: uint,
    issuing-institution: principal,
    metadata-uri: (string-ascii 256),
    credential-hash: (buff 32)
  }
)

;; Revocation status tracking
(define-map credential-revoked
  uint
  {
    is-revoked: bool,
    revocation-date: uint,
    revocation-reason: (string-utf8 200),
    revoked-by: principal
  }
)

;; Institution authorization mapping
(define-map institution-authorized
  principal
  bool
)

;; Credential approval status (for workflow management)
(define-map credential-approval
  uint
  {
    approved: bool,
    approval-date: uint,
    approver: principal
  }
)

;; Read-only functions

;; Get credential owner
(define-read-only (get-owner (token-id uint))
  (ok (map-get? credential-owners token-id))
)

;; Get credential metadata
(define-read-only (get-credential-metadata (token-id uint))
  (ok (map-get? credential-metadata token-id))
)

;; Get institution details
(define-read-only (get-institution-info (institution principal))
  (ok (map-get? institutions institution))
)

;; Check if credential is revoked
(define-read-only (is-credential-revoked (token-id uint))
  (match (map-get? credential-revoked token-id)
    revocation-data (ok (get is-revoked revocation-data))
    (ok false)
  )
)

;; Get revocation details
(define-read-only (get-revocation-info (token-id uint))
  (ok (map-get? credential-revoked token-id))
)

;; Check if address is authorized institution
(define-read-only (is-institution-authorized (institution principal))
  (match (map-get? institution-authorized institution)
    authorized (ok authorized)
    (ok false)
  )
)

;; Get total credentials issued
(define-read-only (get-total-credentials)
  (ok (var-get total-credentials-issued))
)

;; Get total institutions registered
(define-read-only (get-total-institutions)
  (ok (var-get total-institutions))
)

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-credentials: (var-get total-credentials-issued),
    total-revoked: (var-get total-credentials-revoked),
    total-institutions: (var-get total-institutions),
    last-token-id: (var-get last-token-id)
  })
)

;; Verify credential authenticity (comprehensive check)
(define-read-only (verify-credential (token-id uint))
  (let
    (
      (owner-data (map-get? credential-owners token-id))
      (metadata (map-get? credential-metadata token-id))
      (revocation (map-get? credential-revoked token-id))
    )
    (ok {
      exists: (is-some owner-data),
      owner: owner-data,
      metadata: metadata,
      is-revoked: (match revocation
        rev-data (get is-revoked rev-data)
        false
      ),
      revocation-info: revocation
    })
  )
)

;; Check if caller is institution
(define-private (is-institution (caller principal))
  (match (map-get? institutions caller)
    institution-data (get is-active institution-data)
    false
  )
)

;; Check if credential exists
(define-private (credential-exists (token-id uint))
  (is-some (map-get? credential-owners token-id))
)

;; Public functions

;; Register new academic institution
(define-public (register-institution 
    (institution principal)
    (name (string-ascii 100))
    (country (string-ascii 50))
    (institution-type (string-ascii 50))
  )
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? institutions institution)) err-institution-exists)
    
    (map-set institutions institution {
      name: name,
      country: country,
      institution-type: institution-type,
      registration-date: burn-block-height,
      is-active: true,
      total-issued: u0
    })
    
    (map-set institution-authorized institution true)
    (var-set total-institutions (+ (var-get total-institutions) u1))
    
    (ok true)
  )
)

;; Update institution status
(define-public (update-institution-status (institution principal) (active bool))
  (let
    (
      (institution-data (unwrap! (map-get? institutions institution) err-institution-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set institutions institution
      (merge institution-data { is-active: active })
    )
    
    (map-set institution-authorized institution active)
    (ok true)
  )
)

;; Mint new academic credential
(define-public (mint-credential
    (recipient principal)
    (recipient-name (string-utf8 100))
    (award-title (string-utf8 150))
    (award-type (string-ascii 50))
    (field-of-study (string-utf8 100))
    (honours-level (string-ascii 30))
    (metadata-uri (string-ascii 256))
    (credential-hash (buff 32))
  )
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (institution-data (unwrap! (map-get? institutions tx-sender) err-not-institution))
    )
    ;; Verify institution is authorized and active
    (asserts! (get is-active institution-data) err-institution-inactive)
    (asserts! (not (is-eq recipient contract-owner)) err-invalid-recipient)
    
    ;; Set credential ownership
    (map-set credential-owners token-id recipient)
    
    ;; Store credential metadata
    (map-set credential-metadata token-id {
      recipient-name: recipient-name,
      award-title: award-title,
      award-type: award-type,
      field-of-study: field-of-study,
      honours-level: honours-level,
      issue-date: burn-block-height,
      issuing-institution: tx-sender,
      metadata-uri: metadata-uri,
      credential-hash: credential-hash
    })
    
    ;; Initialize revocation status as not revoked
    (map-set credential-revoked token-id {
      is-revoked: false,
      revocation-date: u0,
      revocation-reason: u"",
      revoked-by: tx-sender
    })
    
    ;; Update counters
    (var-set last-token-id token-id)
    (var-set total-credentials-issued (+ (var-get total-credentials-issued) u1))
    
    ;; Update institution stats
    (map-set institutions tx-sender
      (merge institution-data {
        total-issued: (+ (get total-issued institution-data) u1)
      })
    )
    
    (ok token-id)
  )
)

;; Transfer credential to another address
(define-public (transfer-credential (token-id uint) (new-owner principal))
  (let
    (
      (current-owner (unwrap! (map-get? credential-owners token-id) err-token-not-found))
      (revocation-data (unwrap! (map-get? credential-revoked token-id) err-token-not-found))
    )
    ;; Verify ownership and revocation status
    (asserts! (is-eq tx-sender current-owner) err-not-token-owner)
    (asserts! (not (get is-revoked revocation-data)) err-token-revoked)
    (asserts! (not (is-eq new-owner current-owner)) err-invalid-recipient)
    
    ;; Transfer ownership
    (map-set credential-owners token-id new-owner)
    
    (ok true)
  )
)

;; Revoke credential
(define-public (revoke-credential (token-id uint) (reason (string-utf8 200)))
  (let
    (
      (metadata (unwrap! (map-get? credential-metadata token-id) err-token-not-found))
      (revocation-data (unwrap! (map-get? credential-revoked token-id) err-token-not-found))
      (issuing-institution (get issuing-institution metadata))
    )
    ;; Only issuing institution or contract owner can revoke
    (asserts! 
      (or 
        (is-eq tx-sender issuing-institution)
        (is-eq tx-sender contract-owner)
      )
      err-unauthorized
    )
    (asserts! (not (get is-revoked revocation-data)) err-already-revoked)
    
    ;; Update revocation status
    (map-set credential-revoked token-id {
      is-revoked: true,
      revocation-date: burn-block-height,
      revocation-reason: reason,
      revoked-by: tx-sender
    })
    
    (var-set total-credentials-revoked (+ (var-get total-credentials-revoked) u1))
    
    (ok true)
  )
)

;; Reinstate revoked credential
(define-public (reinstate-credential (token-id uint))
  (let
    (
      (metadata (unwrap! (map-get? credential-metadata token-id) err-token-not-found))
      (revocation-data (unwrap! (map-get? credential-revoked token-id) err-token-not-found))
      (issuing-institution (get issuing-institution metadata))
    )
    ;; Only issuing institution or contract owner can reinstate
    (asserts! 
      (or 
        (is-eq tx-sender issuing-institution)
        (is-eq tx-sender contract-owner)
      )
      err-unauthorized
    )
    (asserts! (get is-revoked revocation-data) err-token-not-found)
    
    ;; Reset revocation status
    (map-set credential-revoked token-id {
      is-revoked: false,
      revocation-date: u0,
      revocation-reason: u"",
      revoked-by: tx-sender
    })
    
    (var-set total-credentials-revoked (- (var-get total-credentials-revoked) u1))
    
    (ok true)
  )
)

;; Batch mint credentials (for graduation ceremonies)
(define-public (batch-mint-start)
  (begin
    (asserts! (is-institution tx-sender) err-not-institution)
    (ok true)
  )
)

;; Update credential metadata URI
(define-public (update-metadata-uri (token-id uint) (new-uri (string-ascii 256)))
  (let
    (
      (metadata (unwrap! (map-get? credential-metadata token-id) err-token-not-found))
      (issuing-institution (get issuing-institution metadata))
    )
    (asserts! (is-eq tx-sender issuing-institution) err-unauthorized)
    
    (map-set credential-metadata token-id
      (merge metadata { metadata-uri: new-uri })
    )
    
    (ok true)
  )
)

;; title: academic-credentials
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

