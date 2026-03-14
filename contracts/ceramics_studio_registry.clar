;; title: ceramics_studio_registry
;; version: 1.0.0
;; summary: Smart contract for Ceramics Studio Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-map studios
  { studio-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 100),
    specialization: (string-ascii 50),
    created-at: uint,
    is-active: bool
  }
)

(define-map studio-inventory
  { studio-id: uint, item-name: (string-ascii 50) }
  {
    quantity: uint,
    price-per-unit: uint,
    last-updated: uint
  }
)

(define-map artist-certifications
  { artist: principal, studio-id: uint }
  {
    certification-level: uint,
    certified-at: uint,
    techniques: (string-ascii 200)
  }
)

(define-data-var next-studio-id uint u1)
(define-data-var total-studios uint u0)

(define-public (register-studio (name (string-ascii 100)) (location (string-ascii 100)) (specialization (string-ascii 50)))
  (let
    (
      (studio-id (var-get next-studio-id))
    )
    (map-set studios
      { studio-id: studio-id }
      {
        owner: tx-sender,
        name: name,
        location: location,
        specialization: specialization,
        created-at: burn-block-height,
        is-active: true
      }
    )
    (var-set next-studio-id (+ studio-id u1))
    (var-set total-studios (+ (var-get total-studios) u1))
    (ok studio-id)
  )
)

(define-public (update-studio-inventory (studio-id uint) (item-name (string-ascii 50)) (quantity uint) (price uint))
  (let
    (
      (studio (map-get? studios { studio-id: studio-id }))
    )
    (if (is-none studio)
      (err ERR-NOT-FOUND)
      (if (not (is-eq tx-sender (get owner (unwrap! studio (err ERR-NOT-FOUND)))))
        (err ERR-UNAUTHORIZED)
        (begin
          (map-set studio-inventory
            { studio-id: studio-id, item-name: item-name }
            {
              quantity: quantity,
              price-per-unit: price,
              last-updated: burn-block-height
            }
          )
          (ok true)
        )
      )
    )
  )
)

(define-public (certify-artist (artist principal) (studio-id uint) (level uint) (techniques (string-ascii 200)))
  (let
    (
      (studio (map-get? studios { studio-id: studio-id }))
    )
    (if (is-none studio)
      (err ERR-NOT-FOUND)
      (if (not (is-eq tx-sender (get owner (unwrap! studio (err ERR-NOT-FOUND)))))
        (err ERR-UNAUTHORIZED)
        (begin
          (map-set artist-certifications
            { artist: artist, studio-id: studio-id }
            {
              certification-level: level,
              certified-at: burn-block-height,
              techniques: techniques
            }
          )
          (ok true)
        )
      )
    )
  )
)

(define-public (deactivate-studio (studio-id uint))
  (let
    (
      (studio (map-get? studios { studio-id: studio-id }))
    )
    (if (is-none studio)
      (err ERR-NOT-FOUND)
      (if (not (is-eq tx-sender (get owner (unwrap! studio (err ERR-NOT-FOUND)))))
        (err ERR-UNAUTHORIZED)
        (begin
          (map-set studios
            { studio-id: studio-id }
            (merge (unwrap! studio (err ERR-NOT-FOUND)) { is-active: false })
          )
          (ok true)
        )
      )
    )
  )
)

(define-read-only (get-studio (studio-id uint))
  (map-get? studios { studio-id: studio-id })
)

(define-read-only (get-studio-inventory (studio-id uint) (item-name (string-ascii 50)))
  (map-get? studio-inventory { studio-id: studio-id, item-name: item-name })
)

(define-read-only (get-artist-certification (artist principal) (studio-id uint))
  (map-get? artist-certifications { artist: artist, studio-id: studio-id })
)

(define-read-only (get-total-studios)
  (ok (var-get total-studios))
)
