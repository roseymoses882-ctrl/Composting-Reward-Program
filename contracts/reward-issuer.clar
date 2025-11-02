;; Reward Issuer Contract
;; Mint tokens based on volume, redeem for municipal services

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-insufficient-balance (err u201))
(define-constant err-invalid-amount (err u202))
(define-constant err-service-not-found (err u203))
(define-constant err-service-inactive (err u204))
(define-constant err-already-claimed (err u205))
(define-constant err-invalid-service-cost (err u206))
(define-constant err-transfer-failed (err u207))
(define-constant err-unauthorized (err u208))

;; Token settings
(define-constant token-name "Compost Reward Token")
(define-constant token-symbol "CRT")
(define-constant token-decimals u6)

;; Reward rate: 10 tokens per 1000 grams (1kg) of compost
(define-constant tokens-per-kg u10000000) ;; 10 tokens with 6 decimals
(define-constant grams-per-kg u1000)

;; Quality bonus multiplier (percentage)
(define-constant quality-bonus-threshold u80) ;; Quality score above 80 gets bonus
(define-constant quality-bonus-multiplier u150) ;; 150% = 1.5x multiplier

;; Data Variables
(define-data-var total-tokens-minted uint u0)
(define-data-var total-tokens-redeemed uint u0)
(define-data-var service-counter uint u0)

;; Fungible Token Definition
(define-fungible-token compost-reward-token)

;; Data Maps

;; User token balances and claim tracking
(define-map user-rewards
  principal
  {
    total-earned: uint,
    total-redeemed: uint,
    last-claim-block: uint,
    total-weight-claimed: uint
  }
)

;; Track claimed compost entries to prevent double-claiming
(define-map claimed-entries
  { user: principal, entry-id: uint }
  bool
)

;; Municipal services available for redemption
(define-map services
  uint
  {
    name: (string-ascii 50),
    cost: uint,
    active: bool,
    description: (string-ascii 200),
    total-redemptions: uint
  }
)

;; User service redemption history
(define-map user-redemptions
  { user: principal, redemption-id: uint }
  {
    service-id: uint,
    amount: uint,
    timestamp: uint
  }
)

(define-map user-redemption-count
  principal
  uint
)

;; Read-only functions

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance compost-reward-token account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply compost-reward-token))
)

(define-read-only (get-token-name)
  (ok token-name)
)

(define-read-only (get-token-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-user-rewards (user principal))
  (ok (map-get? user-rewards user))
)

(define-read-only (get-service (service-id uint))
  (ok (map-get? services service-id))
)

(define-read-only (has-claimed-entry (user principal) (entry-id uint))
  (ok (default-to false (map-get? claimed-entries { user: user, entry-id: entry-id })))
)

(define-read-only (get-total-tokens-minted)
  (ok (var-get total-tokens-minted))
)

(define-read-only (get-total-tokens-redeemed)
  (ok (var-get total-tokens-redeemed))
)

(define-read-only (get-user-redemption (user principal) (redemption-id uint))
  (ok (map-get? user-redemptions { user: user, redemption-id: redemption-id }))
)

(define-read-only (get-user-redemption-count (user principal))
  (ok (default-to u0 (map-get? user-redemption-count user)))
)

;; Calculate reward tokens based on weight and quality
(define-read-only (calculate-reward (weight uint) (quality-score uint))
  (let
    (
      (base-reward (/ (* weight tokens-per-kg) grams-per-kg))
      (has-quality-bonus (>= quality-score quality-bonus-threshold))
    )
    (if has-quality-bonus
      (ok (/ (* base-reward quality-bonus-multiplier) u100))
      (ok base-reward)
    )
  )
)

;; Public functions

;; Claim rewards for compost entries
(define-public (claim-rewards (weight uint) (quality-score uint) (entry-id uint))
  (let
    (
      (user tx-sender)
      (already-claimed (default-to false (map-get? claimed-entries { user: user, entry-id: entry-id })))
      (reward-amount (unwrap! (calculate-reward weight quality-score) err-invalid-amount))
      (current-rewards (default-to 
        { total-earned: u0, total-redeemed: u0, last-claim-block: u0, total-weight-claimed: u0 }
        (map-get? user-rewards user)
      ))
    )
    ;; Prevent double claiming
    (asserts! (not already-claimed) err-already-claimed)
    (asserts! (> reward-amount u0) err-invalid-amount)
    
    ;; Mark entry as claimed
    (map-set claimed-entries { user: user, entry-id: entry-id } true)
    
    ;; Mint tokens to user
    (try! (ft-mint? compost-reward-token reward-amount user))
    
    ;; Update user rewards tracking
    (map-set user-rewards user {
      total-earned: (+ (get total-earned current-rewards) reward-amount),
      total-redeemed: (get total-redeemed current-rewards),
      last-claim-block: stacks-block-height,
      total-weight-claimed: (+ (get total-weight-claimed current-rewards) weight)
    })
    
    ;; Update global stats
    (var-set total-tokens-minted (+ (var-get total-tokens-minted) reward-amount))
    
    (ok reward-amount)
  )
)

;; Redeem tokens for municipal services
(define-public (redeem-for-service (service-id uint) (token-amount uint))
  (let
    (
      (user tx-sender)
      (service (unwrap! (map-get? services service-id) err-service-not-found))
      (user-balance (ft-get-balance compost-reward-token user))
      (current-rewards (default-to 
        { total-earned: u0, total-redeemed: u0, last-claim-block: u0, total-weight-claimed: u0 }
        (map-get? user-rewards user)
      ))
      (redemption-count (default-to u0 (map-get? user-redemption-count user)))
      (new-redemption-count (+ redemption-count u1))
    )
    ;; Validations
    (asserts! (get active service) err-service-inactive)
    (asserts! (>= token-amount (get cost service)) err-invalid-amount)
    (asserts! (>= user-balance token-amount) err-insufficient-balance)
    
    ;; Burn tokens from user
    (try! (ft-burn? compost-reward-token token-amount user))
    
    ;; Update user rewards
    (map-set user-rewards user {
      total-earned: (get total-earned current-rewards),
      total-redeemed: (+ (get total-redeemed current-rewards) token-amount),
      last-claim-block: (get last-claim-block current-rewards),
      total-weight-claimed: (get total-weight-claimed current-rewards)
    })
    
    ;; Record redemption
    (map-set user-redemptions
      { user: user, redemption-id: new-redemption-count }
      {
        service-id: service-id,
        amount: token-amount,
        timestamp: stacks-block-height
      }
    )
    
    (map-set user-redemption-count user new-redemption-count)
    
    ;; Update service stats
    (map-set services service-id
      (merge service { total-redemptions: (+ (get total-redemptions service) u1) })
    )
    
    ;; Update global stats
    (var-set total-tokens-redeemed (+ (var-get total-tokens-redeemed) token-amount))
    
    (ok true)
  )
)

;; Admin function to create municipal services
(define-public (create-service (name (string-ascii 50)) (cost uint) (description (string-ascii 200)))
  (let
    (
      (new-service-id (+ (var-get service-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> cost u0) err-invalid-service-cost)
    
    (map-set services new-service-id {
      name: name,
      cost: cost,
      active: true,
      description: description,
      total-redemptions: u0
    })
    
    (var-set service-counter new-service-id)
    (ok new-service-id)
  )
)

;; Admin function to update service status
(define-public (update-service-status (service-id uint) (active bool))
  (let
    (
      (service (unwrap! (map-get? services service-id) err-service-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set services service-id
      (merge service { active: active })
    )
    
    (ok true)
  )
)

;; Admin function to update service cost
(define-public (update-service-cost (service-id uint) (new-cost uint))
  (let
    (
      (service (unwrap! (map-get? services service-id) err-service-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-cost u0) err-invalid-service-cost)
    
    (map-set services service-id
      (merge service { cost: new-cost })
    )
    
    (ok true)
  )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? compost-reward-token amount sender recipient))
    (ok true)
  )
)

;; title: reward-issuer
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

