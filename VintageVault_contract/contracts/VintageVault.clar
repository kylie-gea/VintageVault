
;; title: VintageVault
;; version: 1.0
;; summary: Escrow system for collectibles and vintage item transactions
;; description: A smart contract that enables secure escrow transactions between buyers and sellers for collectibles and vintage items

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-amount (err u105))
(define-constant err-transfer-failed (err u106))

;; data vars
(define-data-var next-escrow-id uint u1)

;; data maps
(define-map escrows
  { escrow-id: uint }
  {
    seller: principal,
    buyer: principal,
    item-description: (string-ascii 256),
    amount: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map user-escrows
  { user: principal }
  { escrow-ids: (list 100 uint) }
)

;; public functions

;; Create a new escrow transaction
(define-public (create-escrow (buyer principal) (item-description (string-ascii 256)) (amount uint))
  (let ((escrow-id (var-get next-escrow-id)))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set escrows
      { escrow-id: escrow-id }
      {
        seller: tx-sender,
        buyer: buyer,
        item-description: item-description,
        amount: amount,
        status: "pending",
        created-at: block-height,
        completed-at: none
      }
    )
    (update-user-escrows tx-sender escrow-id)
    (update-user-escrows buyer escrow-id)
    (var-set next-escrow-id (+ escrow-id u1))
    (ok escrow-id)
  )
)

;; Buyer confirms receipt of item and releases funds to seller
(define-public (confirm-delivery (escrow-id uint))
  (let ((escrow-data (unwrap! (map-get? escrows { escrow-id: escrow-id }) err-not-found)))
    (asserts! (is-eq tx-sender (get buyer escrow-data)) err-unauthorized)
    (asserts! (is-eq (get status escrow-data) "pending") err-invalid-status)
    (try! (as-contract (stx-transfer? (get amount escrow-data) tx-sender (get seller escrow-data))))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow-data {
        status: "completed",
        completed-at: (some block-height)
      })
    )
    (ok true)
  )
)

;; Cancel escrow and refund seller (only if buyer hasn't confirmed)
(define-public (cancel-escrow (escrow-id uint))
  (let ((escrow-data (unwrap! (map-get? escrows { escrow-id: escrow-id }) err-not-found)))
    (asserts! (is-eq tx-sender (get seller escrow-data)) err-unauthorized)
    (asserts! (is-eq (get status escrow-data) "pending") err-invalid-status)
    (try! (as-contract (stx-transfer? (get amount escrow-data) tx-sender (get seller escrow-data))))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow-data {
        status: "cancelled",
        completed-at: (some block-height)
      })
    )
    (ok true)
  )
)

;; Emergency refund by contract owner (dispute resolution)
(define-public (emergency-refund (escrow-id uint) (refund-to principal))
  (let ((escrow-data (unwrap! (map-get? escrows { escrow-id: escrow-id }) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status escrow-data) "pending") err-invalid-status)
    (try! (as-contract (stx-transfer? (get amount escrow-data) tx-sender refund-to)))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow-data {
        status: "refunded",
        completed-at: (some block-height)
      })
    )
    (ok true)
  )
)

;; read only functions

;; Get escrow details by ID
(define-read-only (get-escrow (escrow-id uint))
  (map-get? escrows { escrow-id: escrow-id })
)

;; Get user's escrow IDs
(define-read-only (get-user-escrows (user principal))
  (default-to { escrow-ids: (list) } (map-get? user-escrows { user: user }))
)

;; Get current escrow ID counter
(define-read-only (get-next-escrow-id)
  (var-get next-escrow-id)
)

;; Check if user is involved in specific escrow
(define-read-only (is-user-in-escrow (user principal) (escrow-id uint))
  (match (map-get? escrows { escrow-id: escrow-id })
    escrow-data (or
      (is-eq user (get seller escrow-data))
      (is-eq user (get buyer escrow-data))
    )
    false
  )
)

;; private functions

;; Update user escrow list
(define-private (update-user-escrows (user principal) (escrow-id uint))
  (let ((current-escrows (get escrow-ids (get-user-escrows user))))
    (map-set user-escrows
      { user: user }
      { escrow-ids: (unwrap-panic (as-max-len? (append current-escrows escrow-id) u100)) }
    )
  )
)
