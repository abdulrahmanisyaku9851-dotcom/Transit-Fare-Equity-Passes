;; title: id-income-oracle
;; summary: Store and expose identity and income eligibility flags for riders.
;; description: Simple registry for low-income eligibility.

(define-constant ERR-NOT-AUTHORIZED u200)
(define-constant ERR-NOT-FOUND u202)

(define-data-var admin principal tx-sender)

(define-map income-registry
  { rider: principal }
  {
    verified: bool,
    household-size: uint,
    annual-income: uint
  }
)

;; PUBLIC FUNCTIONS

(define-public (set-admin (new-admin principal))
  (begin
    (try! (assert-is-admin))
    (begin
      (var-set admin new-admin)
      (ok true)
    )
  )
)

(define-public (upsert-income-record
    (rider principal)
    (verified bool)
    (household-size uint)
    (annual-income uint)
  )
  (begin
    (try! (assert-is-admin))
    (map-set income-registry
      { rider: rider }
      {
        verified: verified,
        household-size: household-size,
        annual-income: annual-income
      }
    )
    (ok true)
  )
)

(define-public (clear-income-record (rider principal))
  (begin
    (try! (assert-is-admin))
    (let ((maybe (map-get? income-registry { rider: rider })))
      (if (is-none maybe)
          (err ERR-NOT-FOUND)
          (begin
            (map-delete income-registry { rider: rider })
            (ok true)
          )
      )
    )
  )
)

;; READ-ONLY FUNCTIONS

(define-read-only (get-admin)
  (var-get admin)
)

(define-read-only (get-income-record (rider principal))
  (map-get? income-registry { rider: rider })
)

(define-read-only (is-verified-low-income (rider principal))
  (let ((maybe (map-get? income-registry { rider: rider })))
    (if (is-none maybe)
        false
        (let ((rec (unwrap! maybe { verified: false, household-size: u0, annual-income: u0 })))
          (get verified rec)
        )
    )
  )
)

;; PRIVATE HELPERS

(define-private (assert-is-admin)
  (if (is-eq tx-sender (var-get admin))
      (ok true)
      (err ERR-NOT-AUTHORIZED)
  )
)
