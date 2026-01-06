;; title: BNS
;; version:
;; summary:
;; description:

;; constants
(define-constant ERR-NOT-FOUND (err u100))
(define-constant ERR-NOT-LESSEE (err u101))
(define-constant ERR-INVALID-NAME (err u102))
(define-constant ERR-EXPIRED (err u103))
(define-constant ERR-DURATION (err u104))
(define-constant ERR-UNAUTHORIZED (err u105))

(define-constant MIN-RENEWAL-BLOCKS u144)
(define-constant MAX-RENEWAL-BLOCKS u52560)
(define-constant GRACE-PERIOD-BLOCKS u1440)
(define-constant PRICE-PER-BLOCK u10)

;; data vars
(define-data-var contract-owner principal tx-sender)

;; data maps
(define-map leases
  { subdomain: (buff 48), parent: (buff 48) }
  { lessee: principal, expires: uint }
)

;; public functions
(define-public (renew-lease (subdomain (buff 48)) (parent (buff 48)) (duration uint))
  (begin
    (asserts! (is-valid-name subdomain) ERR-INVALID-NAME)
    (asserts! (is-valid-name parent) ERR-INVALID-NAME)
    (asserts! (is-valid-duration duration) ERR-DURATION)
    (match (map-get? leases { subdomain: subdomain, parent: parent }) lease
      (let (
        (lessee (get lessee lease))
        (expires (get expires lease))
        (grace-expires (+ expires GRACE-PERIOD-BLOCKS))
        (price (* duration PRICE-PER-BLOCK))
        (start-height (if (> stacks-block-height expires) stacks-block-height expires))
        (new-expires (+ start-height duration))
      )
        (begin
          (asserts! (is-eq tx-sender lessee) ERR-NOT-LESSEE)
          (asserts! (<= stacks-block-height grace-expires) ERR-EXPIRED)
          (try! (stx-transfer? price tx-sender (var-get contract-owner)))
          (map-set leases
            { subdomain: subdomain, parent: parent }
            { lessee: lessee, expires: new-expires }
          )
          (print {
            event: "renew",
            subdomain: subdomain,
            parent: parent,
            lessee: lessee,
            new-expires: new-expires,
            amount: price
          })
          (ok new-expires)
        )
      )
      ERR-NOT-FOUND
    )
  )
)

;; read only functions
(define-read-only (get-lease (subdomain (buff 48)) (parent (buff 48)))
  (map-get? leases { subdomain: subdomain, parent: parent })
)

(define-read-only (get-renewal-price (duration uint))
  (if (is-valid-duration duration)
    (ok (* duration PRICE-PER-BLOCK))
    ERR-DURATION
  )
)

;; private functions
(define-private (is-valid-name (name (buff 48)))
  (>= (len name) u1)
)

(define-private (is-valid-duration (duration uint))
  (and (>= duration MIN-RENEWAL-BLOCKS) (<= duration MAX-RENEWAL-BLOCKS))
)
