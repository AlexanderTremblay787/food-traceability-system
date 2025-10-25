;; supply-chain-tracker
;; Records food origin, tracks custody transfers, monitors handling conditions,
;; maintains certifications, enables recall functionality, and provides granular ingredient tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var product-counter uint u0)
(define-data-var transfer-counter uint u0)
(define-data-var condition-log-counter uint u0)

;; Data Maps

;; Product registration with origin information
(define-map products
  { product-id: uint }
  {
    grower-name: (string-ascii 100),
    farm-location: (string-ascii 200),
    harvest-date: uint,
    product-type: (string-ascii 50),
    lot-number: (string-ascii 50),
    batch-code: (string-ascii 50),
    registered-by: principal,
    registered-at: uint,
    is-recalled: bool
  }
)

;; Custody transfer records
(define-map custody-transfers
  { transfer-id: uint }
  {
    product-id: uint,
    from-party: principal,
    to-party: principal,
    transfer-type: (string-ascii 50),
    location: (string-ascii 200),
    timestamp: uint,
    notes: (string-ascii 500)
  }
)

;; Environmental condition monitoring
(define-map condition-logs
  { log-id: uint }
  {
    product-id: uint,
    temperature: int,
    humidity: uint,
    location: (string-ascii 200),
    recorded-by: principal,
    timestamp: uint,
    alert-triggered: bool
  }
)

;; Certification records
(define-map certifications
  { product-id: uint, cert-type: (string-ascii 50) }
  {
    certification-name: (string-ascii 100),
    issuing-body: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    verification-document: (string-ascii 200),
    is-valid: bool
  }
)

;; Processing steps for complex foods
(define-map processing-steps
  { product-id: uint, step-number: uint }
  {
    process-type: (string-ascii 50),
    description: (string-ascii 300),
    performed-by: principal,
    timestamp: uint,
    location: (string-ascii 200)
  }
)

;; Ingredient tracking for multi-source products
(define-map product-ingredients
  { product-id: uint, ingredient-id: uint }
  {
    ingredient-name: (string-ascii 100),
    source-product-id: (optional uint),
    supplier: (string-ascii 100),
    quantity: uint,
    unit: (string-ascii 20)
  }
)

;; Read-only functions

(define-read-only (get-product (product-id uint))
  (ok (map-get? products { product-id: product-id }))
)

(define-read-only (get-transfer (transfer-id uint))
  (ok (map-get? custody-transfers { transfer-id: transfer-id }))
)

(define-read-only (get-condition-log (log-id uint))
  (ok (map-get? condition-logs { log-id: log-id }))
)

(define-read-only (get-certification (product-id uint) (cert-type (string-ascii 50)))
  (ok (map-get? certifications { product-id: product-id, cert-type: cert-type }))
)

(define-read-only (get-processing-step (product-id uint) (step-number uint))
  (ok (map-get? processing-steps { product-id: product-id, step-number: step-number }))
)

(define-read-only (get-ingredient (product-id uint) (ingredient-id uint))
  (ok (map-get? product-ingredients { product-id: product-id, ingredient-id: ingredient-id }))
)

(define-read-only (get-product-counter)
  (ok (var-get product-counter))
)

(define-read-only (is-product-recalled (product-id uint))
  (ok (get is-recalled (default-to 
    { grower-name: "", farm-location: "", harvest-date: u0, product-type: "", 
      lot-number: "", batch-code: "", registered-by: contract-owner, 
      registered-at: u0, is-recalled: false }
    (map-get? products { product-id: product-id }))))
)

;; Public functions

;; Register new product with origin information
(define-public (register-product 
  (grower-name (string-ascii 100))
  (farm-location (string-ascii 200))
  (harvest-date uint)
  (product-type (string-ascii 50))
  (lot-number (string-ascii 50))
  (batch-code (string-ascii 50)))
  (let
    (
      (new-product-id (+ (var-get product-counter) u1))
    )
    (asserts! (> (len grower-name) u0) err-invalid-input)
    (asserts! (> (len product-type) u0) err-invalid-input)
    
    (map-set products
      { product-id: new-product-id }
      {
        grower-name: grower-name,
        farm-location: farm-location,
        harvest-date: harvest-date,
        product-type: product-type,
        lot-number: lot-number,
        batch-code: batch-code,
        registered-by: tx-sender,
        registered-at: stacks-block-height,
        is-recalled: false
      }
    )
    (var-set product-counter new-product-id)
    (ok new-product-id)
  )
)

;; Record custody transfer
(define-public (record-transfer
  (product-id uint)
  (to-party principal)
  (transfer-type (string-ascii 50))
  (location (string-ascii 200))
  (notes (string-ascii 500)))
  (let
    (
      (new-transfer-id (+ (var-get transfer-counter) u1))
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    )
    (asserts! (> (len transfer-type) u0) err-invalid-input)
    
    (map-set custody-transfers
      { transfer-id: new-transfer-id }
      {
        product-id: product-id,
        from-party: tx-sender,
        to-party: to-party,
        transfer-type: transfer-type,
        location: location,
        timestamp: stacks-block-height,
        notes: notes
      }
    )
    (var-set transfer-counter new-transfer-id)
    (ok new-transfer-id)
  )
)

;; Log environmental conditions
(define-public (log-conditions
  (product-id uint)
  (temperature int)
  (humidity uint)
  (location (string-ascii 200)))
  (let
    (
      (new-log-id (+ (var-get condition-log-counter) u1))
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
      (alert (or (< temperature -10) (> temperature 40)))
    )
    (map-set condition-logs
      { log-id: new-log-id }
      {
        product-id: product-id,
        temperature: temperature,
        humidity: humidity,
        location: location,
        recorded-by: tx-sender,
        timestamp: stacks-block-height,
        alert-triggered: alert
      }
    )
    (var-set condition-log-counter new-log-id)
    (ok new-log-id)
  )
)

;; Add certification
(define-public (add-certification
  (product-id uint)
  (cert-type (string-ascii 50))
  (certification-name (string-ascii 100))
  (issuing-body (string-ascii 100))
  (issue-date uint)
  (expiry-date uint)
  (verification-document (string-ascii 200)))
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    )
    (asserts! (> (len cert-type) u0) err-invalid-input)
    (asserts! (> (len certification-name) u0) err-invalid-input)
    
    (map-set certifications
      { product-id: product-id, cert-type: cert-type }
      {
        certification-name: certification-name,
        issuing-body: issuing-body,
        issue-date: issue-date,
        expiry-date: expiry-date,
        verification-document: verification-document,
        is-valid: true
      }
    )
    (ok true)
  )
)

;; Add processing step
(define-public (add-processing-step
  (product-id uint)
  (step-number uint)
  (process-type (string-ascii 50))
  (description (string-ascii 300))
  (location (string-ascii 200)))
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    )
    (asserts! (> (len process-type) u0) err-invalid-input)
    
    (map-set processing-steps
      { product-id: product-id, step-number: step-number }
      {
        process-type: process-type,
        description: description,
        performed-by: tx-sender,
        timestamp: stacks-block-height,
        location: location
      }
    )
    (ok true)
  )
)

;; Add ingredient for complex products
(define-public (add-ingredient
  (product-id uint)
  (ingredient-id uint)
  (ingredient-name (string-ascii 100))
  (source-product-id (optional uint))
  (supplier (string-ascii 100))
  (quantity uint)
  (unit (string-ascii 20)))
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    )
    (asserts! (> (len ingredient-name) u0) err-invalid-input)
    (asserts! (> quantity u0) err-invalid-input)
    
    (map-set product-ingredients
      { product-id: product-id, ingredient-id: ingredient-id }
      {
        ingredient-name: ingredient-name,
        source-product-id: source-product-id,
        supplier: supplier,
        quantity: quantity,
        unit: unit
      }
    )
    (ok true)
  )
)

;; Trigger product recall
(define-public (trigger-recall (product-id uint))
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set products
      { product-id: product-id }
      (merge product { is-recalled: true })
    )
    (ok true)
  )
)

;; Revoke certification
(define-public (revoke-certification (product-id uint) (cert-type (string-ascii 50)))
  (let
    (
      (cert (unwrap! (map-get? certifications { product-id: product-id, cert-type: cert-type }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set certifications
      { product-id: product-id, cert-type: cert-type }
      (merge cert { is-valid: false })
    )
    (ok true)
  )
)

;; title: supply-chain-tracker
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

