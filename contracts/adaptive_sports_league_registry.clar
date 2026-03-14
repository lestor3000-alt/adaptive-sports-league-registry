;; title: adaptive_sports_league_registry
;; version: 1.0.0
;; summary: Smart contract for Adaptive Sports League Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-map leagues
  { league-id: uint }
  {
    name: (string-ascii 100),
    commissioner: principal,
    created-at: uint,
    total-athletes: uint,
    is-active: bool
  }
)

(define-map athletes
  { athlete-id: uint }
  {
    name: (string-ascii 100),
    league-id: uint,
    disability-category: (string-ascii 50),
    registration-date: uint,
    is-active: bool
  }
)

(define-map events
  { event-id: uint }
  {
    league-id: uint,
    event-name: (string-ascii 100),
    sport-type: (string-ascii 50),
    event-date: uint,
    max-participants: uint,
    registered-count: uint
  }
)

(define-data-var next-league-id uint u1)
(define-data-var next-athlete-id uint u1)
(define-data-var next-event-id uint u1)

(define-public (register-league (name (string-ascii 100)))
  (let
    (
      (league-id (var-get next-league-id))
    )
    (map-set leagues
      { league-id: league-id }
      {
        name: name,
        commissioner: tx-sender,
        created-at: burn-block-height,
        total-athletes: u0,
        is-active: true
      }
    )
    (var-set next-league-id (+ league-id u1))
    (ok league-id)
  )
)

(define-public (register-athlete (athlete-name (string-ascii 100)) (league-id uint) (disability-category (string-ascii 50)))
  (let
    (
      (league (map-get? leagues { league-id: league-id }))
      (athlete-id (var-get next-athlete-id))
    )
    (match league
      league-data
      (begin
        (map-set athletes
          { athlete-id: athlete-id }
          {
            name: athlete-name,
            league-id: league-id,
            disability-category: disability-category,
            registration-date: burn-block-height,
            is-active: true
          }
        )
        (map-set leagues
          { league-id: league-id }
          (merge league-data { total-athletes: (+ (get total-athletes league-data) u1) })
        )
        (var-set next-athlete-id (+ athlete-id u1))
        (ok athlete-id)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (create-event (league-id uint) (event-name (string-ascii 100)) (sport-type (string-ascii 50)) (event-date uint) (max-participants uint))
  (let
    (
      (league (map-get? leagues { league-id: league-id }))
      (event-id (var-get next-event-id))
    )
    (match league
      league-data
      (if (is-eq tx-sender (get commissioner league-data))
        (begin
          (map-set events
            { event-id: event-id }
            {
              league-id: league-id,
              event-name: event-name,
              sport-type: sport-type,
              event-date: event-date,
              max-participants: max-participants,
              registered-count: u0
            }
          )
          (var-set next-event-id (+ event-id u1))
          (ok event-id)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-league (league-id uint))
  (let
    (
      (league (map-get? leagues { league-id: league-id }))
    )
    (match league
      league-data
      (if (is-eq tx-sender (get commissioner league-data))
        (begin
          (map-set leagues
            { league-id: league-id }
            (merge league-data { is-active: false })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-league (league-id uint))
  (map-get? leagues { league-id: league-id })
)

(define-read-only (get-athlete (athlete-id uint))
  (map-get? athletes { athlete-id: athlete-id })
)

(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)
