;; Compost Logger Contract
;; Record compost weight, frequency, quality verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-weight (err u101))
(define-constant err-invalid-quality (err u102))
(define-constant err-not-registered (err u103))
(define-constant err-already-registered (err u104))
(define-constant err-no-entries (err u105))
(define-constant err-invalid-verifier (err u106))

;; Quality score ranges
(define-constant min-quality-score u0)
(define-constant max-quality-score u100)

;; Minimum weight in grams (100g minimum)
(define-constant min-weight u100)

;; Data Variables
(define-data-var total-compost-weight uint u0)
(define-data-var total-entries uint u0)
(define-data-var total-users uint u0)

;; Data Maps

;; User registration tracking
(define-map users
  principal
  {
    registered: bool,
    total-weight: uint,
    total-entries: uint,
    average-quality: uint,
    last-entry-block: uint,
    registration-block: uint
  }
)

;; Individual compost entries
(define-map compost-entries
  { user: principal, entry-id: uint }
  {
    weight: uint,
    quality-score: uint,
    timestamp: uint,
    verified: bool,
    verifier: (optional principal)
  }
)

;; User entry counter
(define-map user-entry-count
  principal
  uint
)

;; Authorized verifiers
(define-map authorized-verifiers
  principal
  bool
)

;; Initialize contract owner as first verifier
(map-set authorized-verifiers contract-owner true)

;; Read-only functions

(define-read-only (get-user-info (user principal))
  (ok (map-get? users user))
)

(define-read-only (get-compost-entry (user principal) (entry-id uint))
  (ok (map-get? compost-entries { user: user, entry-id: entry-id }))
)

(define-read-only (get-user-entry-count (user principal))
  (ok (default-to u0 (map-get? user-entry-count user)))
)

(define-read-only (get-total-compost-weight)
  (ok (var-get total-compost-weight))
)

(define-read-only (get-total-entries)
  (ok (var-get total-entries))
)

(define-read-only (get-total-users)
  (ok (var-get total-users))
)

(define-read-only (is-registered (user principal))
  (ok (default-to false (get registered (map-get? users user))))
)

(define-read-only (is-verifier (user principal))
  (ok (default-to false (map-get? authorized-verifiers user)))
)

(define-read-only (get-user-stats (user principal))
  (let
    (
      (user-data (map-get? users user))
    )
    (ok {
      registered: (default-to false (get registered user-data)),
      total-weight: (default-to u0 (get total-weight user-data)),
      total-entries: (default-to u0 (get total-entries user-data)),
      average-quality: (default-to u0 (get average-quality user-data))
    })
  )
)

;; Public functions

(define-public (register-user)
  (let
    (
      (user tx-sender)
      (existing-user (map-get? users user))
    )
    (asserts! (is-none existing-user) err-already-registered)
    (map-set users user {
      registered: true,
      total-weight: u0,
      total-entries: u0,
      average-quality: u0,
      last-entry-block: stacks-block-height,
      registration-block: stacks-block-height
    })
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

(define-public (log-compost (weight uint) (quality-score uint))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? users user) err-not-registered))
      (entry-count (default-to u0 (map-get? user-entry-count user)))
      (new-entry-count (+ entry-count u1))
      (current-total-weight (get total-weight user-data))
      (current-total-entries (get total-entries user-data))
      (current-avg-quality (get average-quality user-data))
      (new-total-weight (+ current-total-weight weight))
      (new-total-entries (+ current-total-entries u1))
      (new-avg-quality (/ (+ (* current-avg-quality current-total-entries) quality-score) new-total-entries))
    )
    ;; Validations
    (asserts! (>= weight min-weight) err-invalid-weight)
    (asserts! (and (>= quality-score min-quality-score) (<= quality-score max-quality-score)) err-invalid-quality)
    
    ;; Create compost entry
    (map-set compost-entries
      { user: user, entry-id: new-entry-count }
      {
        weight: weight,
        quality-score: quality-score,
        timestamp: stacks-block-height,
        verified: false,
        verifier: none
      }
    )
    
    ;; Update user entry count
    (map-set user-entry-count user new-entry-count)
    
    ;; Update user data
    (map-set users user {
      registered: true,
      total-weight: new-total-weight,
      total-entries: new-total-entries,
      average-quality: new-avg-quality,
      last-entry-block: stacks-block-height,
      registration-block: (get registration-block user-data)
    })
    
    ;; Update global stats
    (var-set total-compost-weight (+ (var-get total-compost-weight) weight))
    (var-set total-entries (+ (var-get total-entries) u1))
    
    (ok new-entry-count)
  )
)

(define-public (verify-compost-entry (user principal) (entry-id uint))
  (let
    (
      (verifier tx-sender)
      (entry (unwrap! (map-get? compost-entries { user: user, entry-id: entry-id }) err-no-entries))
    )
    ;; Only authorized verifiers can verify
    (asserts! (default-to false (map-get? authorized-verifiers verifier)) err-invalid-verifier)
    
    ;; Update entry with verification
    (map-set compost-entries
      { user: user, entry-id: entry-id }
      (merge entry { verified: true, verifier: (some verifier) })
    )
    
    (ok true)
  )
)

(define-public (add-verifier (new-verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-verifiers new-verifier true)
    (ok true)
  )
)

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq verifier contract-owner)) err-owner-only)
    (map-set authorized-verifiers verifier false)
    (ok true)
  )
)

;; Calculate frequency score (entries per 1000 blocks)
(define-read-only (get-user-frequency-score (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) err-not-registered))
      (blocks-since-registration (- stacks-block-height (get registration-block user-data)))
      (entries (get total-entries user-data))
    )
    (if (> blocks-since-registration u0)
      (ok (/ (* entries u1000) blocks-since-registration))
      (ok u0)
    )
  )
)

;; title: compost-logger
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

