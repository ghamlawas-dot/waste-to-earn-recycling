;; title: waste-to-earn
;; version: 1.0.0
;; summary: Waste-to-Earn Recycling Rewards System
;; description: A blockchain-based incentive platform that rewards participants for verified recycling activities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-material (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-invalid-center (err u108))
(define-constant err-center-inactive (err u109))
(define-constant err-invalid-submission (err u110))
(define-constant err-invalid-weight (err u111))

;; Material type constants
(define-constant material-plastic "plastic")
(define-constant material-glass "glass")
(define-constant material-paper "paper")
(define-constant material-metal "metal")
(define-constant material-electronic "electronic")

;; Default reward multipliers (per kg)
(define-constant default-plastic-rate u10)
(define-constant default-glass-rate u8)
(define-constant default-paper-rate u5)
(define-constant default-metal-rate u15)
(define-constant default-electronic-rate u25)

;; Data Variables
(define-data-var submission-nonce uint u0)
(define-data-var total-recycled-weight uint u0)
(define-data-var total-tokens-distributed uint u0)
(define-data-var contract-paused bool false)
(define-data-var center-nonce uint u0)

;; Data Maps

;; User information
(define-map users
  principal
  {
    registered: bool,
    token-balance: uint,
    total-recycled: uint,
    submission-count: uint,
    total-earned: uint,
    total-redeemed: uint,
    registration-height: uint
  }
)

;; Drop-off center information
(define-map dropoff-centers
  uint
  {
    operator: principal,
    name: (string-ascii 50),
    location: (string-ascii 100),
    active: bool,
    total-submissions: uint,
    total-weight-processed: uint,
    registration-height: uint
  }
)

;; Map principal to center ID
(define-map center-operators
  principal
  uint
)

;; Recycling submission records
(define-map submissions
  uint
  {
    submitter: principal,
    center-id: uint,
    material-type: (string-ascii 20),
    weight: uint,
    tokens-earned: uint,
    verified: bool,
    submission-height: uint,
    verification-height: (optional uint)
  }
)

;; Material reward rates (tokens per kg)
(define-map material-rates
  (string-ascii 20)
  uint
)

;; Redemption records
(define-map redemptions
  { user: principal, redemption-id: uint }
  {
    amount: uint,
    redemption-height: uint,
    description: (string-ascii 100)
  }
)

(define-map user-redemption-count
  principal
  uint
)

;; Private Functions

(define-private (is-valid-material (material (string-ascii 20)))
  (or
    (is-eq material material-plastic)
    (is-eq material material-glass)
    (is-eq material material-paper)
    (is-eq material material-metal)
    (is-eq material material-electronic)
  )
)

(define-private (get-material-rate-internal (material (string-ascii 20)))
  (default-to u0 (map-get? material-rates material))
)

(define-private (calculate-reward (material (string-ascii 20)) (weight uint))
  (let
    (
      (rate (get-material-rate-internal material))
    )
    (* weight rate)
  )
)

(define-private (initialize-material-rates)
  (begin
    (map-set material-rates material-plastic default-plastic-rate)
    (map-set material-rates material-glass default-glass-rate)
    (map-set material-rates material-paper default-paper-rate)
    (map-set material-rates material-metal default-metal-rate)
    (map-set material-rates material-electronic default-electronic-rate)
    true
  )
)

(define-private (is-center-operator (user principal))
  (is-some (map-get? center-operators user))
)

(define-private (get-center-id-by-operator (operator principal))
  (map-get? center-operators operator)
)

;; Read-Only Functions

(define-read-only (get-user-balance (user principal))
  (ok (get token-balance (default-to 
    { registered: false, token-balance: u0, total-recycled: u0, submission-count: u0, 
      total-earned: u0, total-redeemed: u0, registration-height: u0 }
    (map-get? users user)
  )))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? users user))
)

(define-read-only (is-user-registered (user principal))
  (ok (default-to false (get registered (map-get? users user))))
)

(define-read-only (get-center-info (center-id uint))
  (ok (map-get? dropoff-centers center-id))
)

(define-read-only (get-submission-details (submission-id uint))
  (ok (map-get? submissions submission-id))
)

(define-read-only (get-material-rate (material (string-ascii 20)))
  (ok (get-material-rate-internal material))
)

(define-read-only (get-total-recycled-weight)
  (ok (var-get total-recycled-weight))
)

(define-read-only (get-total-tokens-distributed)
  (ok (var-get total-tokens-distributed))
)

(define-read-only (get-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-submission-count)
  (ok (var-get submission-nonce))
)

(define-read-only (get-center-count)
  (ok (var-get center-nonce))
)

(define-read-only (get-redemption-info (user principal) (redemption-id uint))
  (ok (map-get? redemptions { user: user, redemption-id: redemption-id }))
)

(define-read-only (get-user-redemption-count (user principal))
  (ok (default-to u0 (map-get? user-redemption-count user)))
)

;; Public Functions

;; Initialize contract (sets default material rates)
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (initialize-material-rates))
  )
)

;; Register a new user
(define-public (register-user)
  (let
    (
      (existing-user (map-get? users tx-sender))
    )
    (asserts! (is-none existing-user) err-already-registered)
    (ok (map-set users tx-sender {
      registered: true,
      token-balance: u0,
      total-recycled: u0,
      submission-count: u0,
      total-earned: u0,
      total-redeemed: u0,
      registration-height: stacks-block-height
    }))
  )
)

;; Register a drop-off center
(define-public (register-dropoff-center (name (string-ascii 50)) (location (string-ascii 100)))
  (let
    (
      (center-id (+ (var-get center-nonce) u1))
      (existing-center (map-get? center-operators tx-sender))
    )
    (asserts! (is-none existing-center) err-already-registered)
    (var-set center-nonce center-id)
    (map-set dropoff-centers center-id {
      operator: tx-sender,
      name: name,
      location: location,
      active: true,
      total-submissions: u0,
      total-weight-processed: u0,
      registration-height: stacks-block-height
    })
    (map-set center-operators tx-sender center-id)
    (ok center-id)
  )
)

;; Submit a recycling action
(define-public (submit-recycling (center-id uint) (material (string-ascii 20)) (weight uint))
  (let
    (
      (submission-id (+ (var-get submission-nonce) u1))
      (user-data (unwrap! (map-get? users tx-sender) err-not-found))
      (center-data (unwrap! (map-get? dropoff-centers center-id) err-invalid-center))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (get registered user-data) err-not-found)
    (asserts! (get active center-data) err-center-inactive)
    (asserts! (is-valid-material material) err-invalid-material)
    (asserts! (> weight u0) err-invalid-weight)
    
    (var-set submission-nonce submission-id)
    
    (map-set submissions submission-id {
      submitter: tx-sender,
      center-id: center-id,
      material-type: material,
      weight: weight,
      tokens-earned: u0,
      verified: false,
      submission-height: stacks-block-height,
      verification-height: none
    })
    
    (map-set users tx-sender (merge user-data {
      submission-count: (+ (get submission-count user-data) u1)
    }))
    
    (ok submission-id)
  )
)

;; Verify a recycling submission (center operators only)
(define-public (verify-submission (submission-id uint))
  (let
    (
      (submission-data (unwrap! (map-get? submissions submission-id) err-not-found))
      (center-id (unwrap! (get-center-id-by-operator tx-sender) err-unauthorized))
      (center-data (unwrap! (map-get? dropoff-centers center-id) err-invalid-center))
      (submitter (get submitter submission-data))
      (user-data (unwrap! (map-get? users submitter) err-not-found))
      (material (get material-type submission-data))
      (weight (get weight submission-data))
      (reward (calculate-reward material weight))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (is-eq (get center-id submission-data) center-id) err-unauthorized)
    (asserts! (not (get verified submission-data)) err-already-verified)
    (asserts! (get active center-data) err-center-inactive)
    
    ;; Update submission record
    (map-set submissions submission-id (merge submission-data {
      verified: true,
      tokens-earned: reward,
      verification-height: (some stacks-block-height)
    }))
    
    ;; Update user balance and stats
    (map-set users submitter (merge user-data {
      token-balance: (+ (get token-balance user-data) reward),
      total-recycled: (+ (get total-recycled user-data) weight),
      total-earned: (+ (get total-earned user-data) reward)
    }))
    
    ;; Update center stats
    (map-set dropoff-centers center-id (merge center-data {
      total-submissions: (+ (get total-submissions center-data) u1),
      total-weight-processed: (+ (get total-weight-processed center-data) weight)
    }))
    
    ;; Update global stats
    (var-set total-recycled-weight (+ (var-get total-recycled-weight) weight))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) reward))
    
    (ok reward)
  )
)

;; Redeem tokens
(define-public (redeem-tokens (amount uint) (description (string-ascii 100)))
  (let
    (
      (user-data (unwrap! (map-get? users tx-sender) err-not-found))
      (current-redemption-count (default-to u0 (map-get? user-redemption-count tx-sender)))
      (redemption-id (+ current-redemption-count u1))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (get registered user-data) err-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (get token-balance user-data) amount) err-insufficient-balance)
    
    ;; Update user balance
    (map-set users tx-sender (merge user-data {
      token-balance: (- (get token-balance user-data) amount),
      total-redeemed: (+ (get total-redeemed user-data) amount)
    }))
    
    ;; Record redemption
    (map-set redemptions { user: tx-sender, redemption-id: redemption-id } {
      amount: amount,
      redemption-height: stacks-block-height,
      description: description
    })
    
    (map-set user-redemption-count tx-sender redemption-id)
    
    (ok redemption-id)
  )
)

;; Update material reward rate (admin only)
(define-public (update-material-rate (material (string-ascii 20)) (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-material material) err-invalid-material)
    (ok (map-set material-rates material new-rate))
  )
)

;; Toggle center active status (center operator or admin)
(define-public (toggle-center-status (center-id uint))
  (let
    (
      (center-data (unwrap! (map-get? dropoff-centers center-id) err-invalid-center))
    )
    (asserts! 
      (or 
        (is-eq tx-sender contract-owner)
        (is-eq tx-sender (get operator center-data))
      ) 
      err-unauthorized
    )
    (ok (map-set dropoff-centers center-id (merge center-data {
      active: (not (get active center-data))
    })))
  )
)

;; Pause/unpause contract (admin only)
(define-public (set-contract-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set contract-paused paused))
  )
)

;; Transfer tokens between users
(define-public (transfer-tokens (recipient principal) (amount uint))
  (let
    (
      (sender-data (unwrap! (map-get? users tx-sender) err-not-found))
      (recipient-data (unwrap! (map-get? users recipient) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (get registered sender-data) err-not-found)
    (asserts! (get registered recipient-data) err-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (get token-balance sender-data) amount) err-insufficient-balance)
    
    ;; Update sender balance
    (map-set users tx-sender (merge sender-data {
      token-balance: (- (get token-balance sender-data) amount)
    }))
    
    ;; Update recipient balance
    (map-set users recipient (merge recipient-data {
      token-balance: (+ (get token-balance recipient-data) amount)
    }))
    
    (ok true)
  )
)

