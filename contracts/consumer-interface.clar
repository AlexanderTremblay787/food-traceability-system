;; consumer-interface
;; Enables consumer scanning, displays sourcing details, shows sustainability metrics,
;; manages allergen alerts, tracks freshness, facilitates producer feedback, and provides recall notifications

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var scan-counter uint u0)
(define-data-var feedback-counter uint u0)
(define-data-var consumer-profile-counter uint u0)

;; Data Maps

;; Product information for consumer display
(define-map product-display
  { product-id: uint }
  {
    product-name: (string-ascii 100),
    qr-code: (string-ascii 200),
    barcode: (string-ascii 50),
    farm-story: (string-ascii 1000),
    producer-name: (string-ascii 100),
    producer-contact: (string-ascii 200),
    expiration-date: uint,
    registered-by: principal,
    is-active: bool
  }
)

;; Sustainability metrics for products
(define-map sustainability-metrics
  { product-id: uint }
  {
    water-usage-liters: uint,
    carbon-footprint-kg: uint,
    biodiversity-score: uint,
    organic-certified: bool,
    fair-trade-certified: bool,
    local-sourced: bool,
    packaging-recyclable: bool
  }
)

;; Consumer profiles with allergen preferences
(define-map consumer-profiles
  { consumer-id: uint }
  {
    wallet-address: principal,
    allergen-list: (string-ascii 500),
    dietary-restrictions: (string-ascii 500),
    notification-enabled: bool,
    created-at: uint
  }
)

;; Product allergen information
(define-map product-allergens
  { product-id: uint }
  {
    contains-dairy: bool,
    contains-eggs: bool,
    contains-nuts: bool,
    contains-soy: bool,
    contains-gluten: bool,
    contains-shellfish: bool,
    other-allergens: (string-ascii 300)
  }
)

;; Scan history
(define-map scan-history
  { scan-id: uint }
  {
    product-id: uint,
    consumer: principal,
    scan-location: (string-ascii 200),
    timestamp: uint,
    purchase-intent: bool
  }
)

;; Consumer feedback
(define-map consumer-feedback
  { feedback-id: uint }
  {
    product-id: uint,
    consumer: principal,
    rating: uint,
    comment: (string-ascii 500),
    feedback-type: (string-ascii 50),
    timestamp: uint,
    producer-response: (optional (string-ascii 500))
  }
)

;; Recall notifications
(define-map recall-notifications
  { product-id: uint }
  {
    recall-reason: (string-ascii 500),
    severity-level: uint,
    return-instructions: (string-ascii 1000),
    safety-information: (string-ascii 1000),
    recall-date: uint,
    compensation-offered: bool
  }
)

;; Freshness tracking
(define-map freshness-indicators
  { product-id: uint }
  {
    production-date: uint,
    expiration-date: uint,
    shelf-life-days: uint,
    storage-instructions: (string-ascii 300),
    freshness-score: uint
  }
)

;; Read-only functions

(define-read-only (get-product-display (product-id uint))
  (ok (map-get? product-display { product-id: product-id }))
)

(define-read-only (get-sustainability-metrics (product-id uint))
  (ok (map-get? sustainability-metrics { product-id: product-id }))
)

(define-read-only (get-consumer-profile (consumer-id uint))
  (ok (map-get? consumer-profiles { consumer-id: consumer-id }))
)

(define-read-only (get-product-allergens (product-id uint))
  (ok (map-get? product-allergens { product-id: product-id }))
)

(define-read-only (get-scan-record (scan-id uint))
  (ok (map-get? scan-history { scan-id: scan-id }))
)

(define-read-only (get-feedback (feedback-id uint))
  (ok (map-get? consumer-feedback { feedback-id: feedback-id }))
)

(define-read-only (get-recall-notification (product-id uint))
  (ok (map-get? recall-notifications { product-id: product-id }))
)

(define-read-only (get-freshness-indicator (product-id uint))
  (ok (map-get? freshness-indicators { product-id: product-id }))
)

(define-read-only (get-scan-counter)
  (ok (var-get scan-counter))
)

(define-read-only (check-allergen-match (product-id uint) (consumer-id uint))
  (let
    (
      (allergens (map-get? product-allergens { product-id: product-id }))
      (profile (map-get? consumer-profiles { consumer-id: consumer-id }))
    )
    (ok { has-match: (and (is-some allergens) (is-some profile)) })
  )
)

;; Public functions

;; Register product for consumer display
(define-public (register-product-display
  (product-id uint)
  (product-name (string-ascii 100))
  (qr-code (string-ascii 200))
  (barcode (string-ascii 50))
  (farm-story (string-ascii 1000))
  (producer-name (string-ascii 100))
  (producer-contact (string-ascii 200))
  (expiration-date uint))
  (begin
    (asserts! (> (len product-name) u0) err-invalid-input)
    (asserts! (> (len producer-name) u0) err-invalid-input)
    
    (map-set product-display
      { product-id: product-id }
      {
        product-name: product-name,
        qr-code: qr-code,
        barcode: barcode,
        farm-story: farm-story,
        producer-name: producer-name,
        producer-contact: producer-contact,
        expiration-date: expiration-date,
        registered-by: tx-sender,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Set sustainability metrics
(define-public (set-sustainability-metrics
  (product-id uint)
  (water-usage-liters uint)
  (carbon-footprint-kg uint)
  (biodiversity-score uint)
  (organic-certified bool)
  (fair-trade-certified bool)
  (local-sourced bool)
  (packaging-recyclable bool))
  (let
    (
      (product (unwrap! (map-get? product-display { product-id: product-id }) err-not-found))
    )
    (map-set sustainability-metrics
      { product-id: product-id }
      {
        water-usage-liters: water-usage-liters,
        carbon-footprint-kg: carbon-footprint-kg,
        biodiversity-score: biodiversity-score,
        organic-certified: organic-certified,
        fair-trade-certified: fair-trade-certified,
        local-sourced: local-sourced,
        packaging-recyclable: packaging-recyclable
      }
    )
    (ok true)
  )
)

;; Create consumer profile
(define-public (create-consumer-profile
  (allergen-list (string-ascii 500))
  (dietary-restrictions (string-ascii 500)))
  (let
    (
      (new-consumer-id (+ (var-get consumer-profile-counter) u1))
    )
    (map-set consumer-profiles
      { consumer-id: new-consumer-id }
      {
        wallet-address: tx-sender,
        allergen-list: allergen-list,
        dietary-restrictions: dietary-restrictions,
        notification-enabled: true,
        created-at: stacks-block-height
      }
    )
    (var-set consumer-profile-counter new-consumer-id)
    (ok new-consumer-id)
  )
)

;; Set product allergens
(define-public (set-product-allergens
  (product-id uint)
  (contains-dairy bool)
  (contains-eggs bool)
  (contains-nuts bool)
  (contains-soy bool)
  (contains-gluten bool)
  (contains-shellfish bool)
  (other-allergens (string-ascii 300)))
  (let
    (
      (product (unwrap! (map-get? product-display { product-id: product-id }) err-not-found))
    )
    (map-set product-allergens
      { product-id: product-id }
      {
        contains-dairy: contains-dairy,
        contains-eggs: contains-eggs,
        contains-nuts: contains-nuts,
        contains-soy: contains-soy,
        contains-gluten: contains-gluten,
        contains-shellfish: contains-shellfish,
        other-allergens: other-allergens
      }
    )
    (ok true)
  )
)

;; Record product scan
(define-public (record-scan
  (product-id uint)
  (scan-location (string-ascii 200))
  (purchase-intent bool))
  (let
    (
      (new-scan-id (+ (var-get scan-counter) u1))
      (product (unwrap! (map-get? product-display { product-id: product-id }) err-not-found))
    )
    (map-set scan-history
      { scan-id: new-scan-id }
      {
        product-id: product-id,
        consumer: tx-sender,
        scan-location: scan-location,
        timestamp: stacks-block-height,
        purchase-intent: purchase-intent
      }
    )
    (var-set scan-counter new-scan-id)
    (ok new-scan-id)
  )
)

;; Submit consumer feedback
(define-public (submit-feedback
  (product-id uint)
  (rating uint)
  (comment (string-ascii 500))
  (feedback-type (string-ascii 50)))
  (let
    (
      (new-feedback-id (+ (var-get feedback-counter) u1))
      (product (unwrap! (map-get? product-display { product-id: product-id }) err-not-found))
    )
    (asserts! (<= rating u5) err-invalid-input)
    (asserts! (> (len feedback-type) u0) err-invalid-input)
    
    (map-set consumer-feedback
      { feedback-id: new-feedback-id }
      {
        product-id: product-id,
        consumer: tx-sender,
        rating: rating,
        comment: comment,
        feedback-type: feedback-type,
        timestamp: stacks-block-height,
        producer-response: none
      }
    )
    (var-set feedback-counter new-feedback-id)
    (ok new-feedback-id)
  )
)

;; Add producer response to feedback
(define-public (add-producer-response
  (feedback-id uint)
  (response (string-ascii 500)))
  (let
    (
      (feedback (unwrap! (map-get? consumer-feedback { feedback-id: feedback-id }) err-not-found))
    )
    (asserts! (> (len response) u0) err-invalid-input)
    
    (map-set consumer-feedback
      { feedback-id: feedback-id }
      (merge feedback { producer-response: (some response) })
    )
    (ok true)
  )
)

;; Create recall notification
(define-public (create-recall-notification
  (product-id uint)
  (recall-reason (string-ascii 500))
  (severity-level uint)
  (return-instructions (string-ascii 1000))
  (safety-information (string-ascii 1000))
  (compensation-offered bool))
  (let
    (
      (product (unwrap! (map-get? product-display { product-id: product-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= severity-level u5) err-invalid-input)
    
    (map-set recall-notifications
      { product-id: product-id }
      {
        recall-reason: recall-reason,
        severity-level: severity-level,
        return-instructions: return-instructions,
        safety-information: safety-information,
        recall-date: stacks-block-height,
        compensation-offered: compensation-offered
      }
    )
    (ok true)
  )
)

;; Set freshness indicator
(define-public (set-freshness-indicator
  (product-id uint)
  (production-date uint)
  (expiration-date uint)
  (shelf-life-days uint)
  (storage-instructions (string-ascii 300))
  (freshness-score uint))
  (let
    (
      (product (unwrap! (map-get? product-display { product-id: product-id }) err-not-found))
    )
    (asserts! (<= freshness-score u100) err-invalid-input)
    
    (map-set freshness-indicators
      { product-id: product-id }
      {
        production-date: production-date,
        expiration-date: expiration-date,
        shelf-life-days: shelf-life-days,
        storage-instructions: storage-instructions,
        freshness-score: freshness-score
      }
    )
    (ok true)
  )
)

;; Update consumer profile
(define-public (update-consumer-profile
  (consumer-id uint)
  (allergen-list (string-ascii 500))
  (dietary-restrictions (string-ascii 500))
  (notification-enabled bool))
  (let
    (
      (profile (unwrap! (map-get? consumer-profiles { consumer-id: consumer-id }) err-not-found))
    )
    (asserts! (is-eq (get wallet-address profile) tx-sender) err-unauthorized)
    
    (map-set consumer-profiles
      { consumer-id: consumer-id }
      (merge profile {
        allergen-list: allergen-list,
        dietary-restrictions: dietary-restrictions,
        notification-enabled: notification-enabled
      })
    )
    (ok true)
  )
)

;; title: consumer-interface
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

