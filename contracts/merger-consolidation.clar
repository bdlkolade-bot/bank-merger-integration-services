(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))

(define-map merger-projects
  { project-id: uint }
  {
    acquiring-bank: (string-ascii 100),
    target-bank: (string-ascii 100),
    integration-status: (string-ascii 50),
    staff-training-complete: bool,
    customer-migration-complete: bool,
    created-at: uint
  }
)

(define-map system-integrations
  { project-id: uint, system-name: (string-ascii 100) }
  { integrated: bool, integration-date: uint }
)

(define-data-var project-counter uint u0)

(define-public (create-merger-project (acquiring-bank (string-ascii 100)) (target-bank (string-ascii 100)))
  (let
    (
      (new-project-id (+ (var-get project-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set merger-projects
      { project-id: new-project-id }
      {
        acquiring-bank: acquiring-bank,
        target-bank: target-bank,
        integration-status: "initiated",
        staff-training-complete: false,
        customer-migration-complete: false,
        created-at: stacks-block-height
      }
    )
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

(define-public (update-integration-status (project-id uint) (new-status (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? merger-projects { project-id: project-id })
      project (ok (map-set merger-projects
        { project-id: project-id }
        (merge project { integration-status: new-status })
      ))
      err-not-found
    )
  )
)

(define-public (mark-training-complete (project-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? merger-projects { project-id: project-id })
      project (ok (map-set merger-projects
        { project-id: project-id }
        (merge project { staff-training-complete: true })
      ))
      err-not-found
    )
  )
)

(define-public (mark-migration-complete (project-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? merger-projects { project-id: project-id })
      project (ok (map-set merger-projects
        { project-id: project-id }
        (merge project { customer-migration-complete: true })
      ))
      err-not-found
    )
  )
)

(define-public (record-system-integration (project-id uint) (system-name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set system-integrations
      { project-id: project-id, system-name: system-name }
      { integrated: true, integration-date: stacks-block-height }
    ))
  )
)

(define-read-only (get-merger-project (project-id uint))
  (map-get? merger-projects { project-id: project-id })
)

(define-read-only (get-system-integration (project-id uint) (system-name (string-ascii 100)))
  (map-get? system-integrations { project-id: project-id, system-name: system-name })
)

(define-read-only (get-project-count)
  (ok (var-get project-counter))
)
