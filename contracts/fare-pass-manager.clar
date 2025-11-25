;; title: fare-pass-manager
;; summary: Manage issuance and usage of transit fare passes for riders.
;; description: Each rider can hold a pass with an expiry height and a ride allowance.

(define-constant ERR-NO-PASS u100)
(define-constant ERR-NO-RIDES-LEFT u101)
(define-constant ERR-ALREADY-HAS-PASS u102)
(define-constant ERR-INVALID-LIMITS u103)

;; A rider can have at most one pass at a time.
;; valid-until: abstract expiry height (uint)
;; rides-remaining: number of rides left on the pass.
(define-map passes
  { rider: principal }
  { valid-until: uint, rides-remaining: uint }
)

(define-read-only (get-pass-or-none (rider principal))
  (map-get? passes { rider: rider })
)

;; PUBLIC FUNCTIONS

;; issue-pass
;; Creates a new pass for a rider when there is no existing pass.
(define-public (issue-pass (rider principal) (valid-until uint) (ride-limit uint))
  (if (or (<= ride-limit u0) (<= valid-until u0))
      (err ERR-INVALID-LIMITS)
      (let ((existing (get-pass-or-none rider)))
        (if (is-some existing)
            (err ERR-ALREADY-HAS-PASS)
            (begin
              (map-set passes
                { rider: rider }
                { valid-until: valid-until, rides-remaining: ride-limit }
              )
              (ok true)
            )
        )
      )
  )
)

;; consume-ride
;; Decrements rides-remaining if > 0.
(define-public (consume-ride (rider principal))
  (let ((maybe (get-pass-or-none rider)))
    (if (is-none maybe)
        (err ERR-NO-PASS)
        (let (
              (pass (unwrap! maybe (err ERR-NO-PASS)))
              (remaining (get rides-remaining pass))
             )
          (if (<= remaining u0)
              (err ERR-NO-RIDES-LEFT)
              (let ((new-remaining (- remaining u1)))
                (begin
                  (map-set passes
                    { rider: rider }
                    {
                      valid-until: (get valid-until pass),
                      rides-remaining: new-remaining
                    }
                  )
                  (ok new-remaining)
                )
              )
          )
        )
    )
  )
)

;; revoke-pass
(define-public (revoke-pass (rider principal))
  (let ((maybe (get-pass-or-none rider)))
    (if (is-none maybe)
        (err ERR-NO-PASS)
        (begin
          (map-delete passes { rider: rider })
          (ok true)
        )
    )
  )
)

;; READ-ONLY FUNCTIONS

(define-read-only (get-pass (rider principal))
  (get-pass-or-none rider)
)

(define-read-only (get-rides-remaining (rider principal))
  (let ((maybe (get-pass-or-none rider)))
    (if (is-none maybe)
        u0
        (let ((pass (unwrap! maybe { valid-until: u0, rides-remaining: u0 })))
          (get rides-remaining pass)
        )
    )
  )
)

(define-read-only (has-active-pass (rider principal))
  (let ((maybe (get-pass-or-none rider)))
    (if (is-none maybe)
        false
        (let ((pass (unwrap! maybe { valid-until: u0, rides-remaining: u0 })))
          (> (get rides-remaining pass) u0)
        )
    )
  )
)
