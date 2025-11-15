;; Community Safety Coordinator
;; Manages neighborhood watch volunteers, incident reporting, and emergency response

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Incident status
(define-constant status-reported u1)
(define-constant status-investigating u2)
(define-constant status-resolved u3)

;; Incident severity
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)

;; Data Variables
(define-data-var next-volunteer-id uint u1)
(define-data-var next-incident-id uint u1)
(define-data-var next-patrol-id uint u1)
(define-data-var next-alert-id uint u1)
(define-data-var total-incidents uint u0)
(define-data-var total-resolved uint u0)

;; Data Maps
(define-map volunteers
  principal
  {
    volunteer-id: uint,
    name: (string-ascii 50),
    total-patrols: uint,
    total-hours: uint,
    active: bool,
    registration-block: uint
  }
)

(define-map volunteer-ids
  uint
  principal
)

(define-map incidents
  uint
  {
    incident-id: uint,
    reporter: principal,
    incident-type: (string-ascii 50),
    description: (string-ascii 200),
    location: (string-ascii 100),
    severity: uint,
    status: uint,
    reported-block: uint,
    resolved-block: uint,
    responder: (optional principal)
  }
)

(define-map patrol-schedules
  uint
  {
    patrol-id: uint,
    volunteer: principal,
    start-time: uint,
    end-time: uint,
    coverage-area: (string-ascii 100),
    completed: bool,
    notes: (string-ascii 200)
  }
)

(define-map volunteer-patrol-count
  principal
  uint
)

(define-map safety-alerts
  uint
  {
    alert-id: uint,
    issuer: principal,
    message: (string-ascii 200),
    severity: uint,
    broadcast-block: uint,
    active: bool
  }
)

(define-map emergency-contacts
  principal
  {
    contact-name: (string-ascii 50),
    phone-hash: (buff 32),
    role: (string-ascii 30),
    available: bool
  }
)

;; Read-only functions
(define-read-only (get-volunteer (volunteer principal))
  (map-get? volunteers volunteer)
)

(define-read-only (get-volunteer-by-id (id uint))
  (match (map-get? volunteer-ids id)
    volunteer-principal (map-get? volunteers volunteer-principal)
    none
  )
)

(define-read-only (get-incident (incident-id uint))
  (map-get? incidents incident-id)
)

(define-read-only (get-patrol (patrol-id uint))
  (map-get? patrol-schedules patrol-id)
)

(define-read-only (get-alert (alert-id uint))
  (map-get? safety-alerts alert-id)
)

(define-read-only (get-emergency-contact (contact principal))
  (map-get? emergency-contacts contact)
)

(define-read-only (get-total-incidents)
  (ok (var-get total-incidents))
)

(define-read-only (get-total-resolved)
  (ok (var-get total-resolved))
)

(define-read-only (get-volunteer-patrol-count (volunteer principal))
  (ok (default-to u0 (map-get? volunteer-patrol-count volunteer)))
)

;; Public functions

;; Register as a volunteer
(define-public (register-volunteer (name (string-ascii 50)))
  (let
    (
      (volunteer-id (var-get next-volunteer-id))
      (volunteer tx-sender)
    )
    (asserts! (is-none (map-get? volunteers volunteer)) err-already-exists)
    (map-set volunteers
      volunteer
      {
        volunteer-id: volunteer-id,
        name: name,
        total-patrols: u0,
        total-hours: u0,
        active: true,
        registration-block: stacks-block-height
      }
    )
    (map-set volunteer-ids volunteer-id volunteer)
    (var-set next-volunteer-id (+ volunteer-id u1))
    (ok volunteer-id)
  )
)

;; Update volunteer status
(define-public (update-volunteer-status (volunteer principal) (active bool))
  (let
    (
      (volunteer-data (unwrap! (map-get? volunteers volunteer) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set volunteers
      volunteer
      (merge volunteer-data { active: active })
    )
    (ok true)
  )
)

;; Report an incident
(define-public (report-incident (incident-type (string-ascii 50)) (description (string-ascii 200)) (location (string-ascii 100)) (severity uint))
  (let
    (
      (incident-id (var-get next-incident-id))
    )
    (asserts! (<= severity severity-high) err-invalid-input)
    (asserts! (>= severity severity-low) err-invalid-input)
    (map-set incidents
      incident-id
      {
        incident-id: incident-id,
        reporter: tx-sender,
        incident-type: incident-type,
        description: description,
        location: location,
        severity: severity,
        status: status-reported,
        reported-block: stacks-block-height,
        resolved-block: u0,
        responder: none
      }
    )
    (var-set next-incident-id (+ incident-id u1))
    (var-set total-incidents (+ (var-get total-incidents) u1))
    (ok incident-id)
  )
)

;; Update incident status
(define-public (update-incident-status (incident-id uint) (new-status uint))
  (let
    (
      (incident-data (unwrap! (map-get? incidents incident-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-status status-resolved) err-invalid-input)
    (asserts! (>= new-status status-reported) err-invalid-input)
    (map-set incidents
      incident-id
      (merge incident-data { status: new-status })
    )
    (ok true)
  )
)

;; Resolve an incident
(define-public (resolve-incident (incident-id uint))
  (let
    (
      (incident-data (unwrap! (map-get? incidents incident-id) err-not-found))
      (volunteer-data (unwrap! (map-get? volunteers tx-sender) err-not-found))
    )
    (asserts! (get active volunteer-data) err-unauthorized)
    (asserts! (not (is-eq (get status incident-data) status-resolved)) err-invalid-input)
    (map-set incidents
      incident-id
      (merge incident-data {
        status: status-resolved,
        resolved-block: stacks-block-height,
        responder: (some tx-sender)
      })
    )
    (var-set total-resolved (+ (var-get total-resolved) u1))
    (ok true)
  )
)

;; Schedule a patrol
(define-public (schedule-patrol (start-time uint) (end-time uint) (coverage-area (string-ascii 100)))
  (let
    (
      (patrol-id (var-get next-patrol-id))
      (volunteer tx-sender)
      (volunteer-data (unwrap! (map-get? volunteers volunteer) err-not-found))
      (patrol-count (default-to u0 (map-get? volunteer-patrol-count volunteer)))
    )
    (asserts! (get active volunteer-data) err-unauthorized)
    (asserts! (> end-time start-time) err-invalid-input)
    (map-set patrol-schedules
      patrol-id
      {
        patrol-id: patrol-id,
        volunteer: volunteer,
        start-time: start-time,
        end-time: end-time,
        coverage-area: coverage-area,
        completed: false,
        notes: ""
      }
    )
    (map-set volunteer-patrol-count volunteer (+ patrol-count u1))
    (var-set next-patrol-id (+ patrol-id u1))
    (ok patrol-id)
  )
)

;; Complete a patrol
(define-public (complete-patrol (patrol-id uint) (notes (string-ascii 200)))
  (let
    (
      (patrol-data (unwrap! (map-get? patrol-schedules patrol-id) err-not-found))
      (volunteer (get volunteer patrol-data))
      (volunteer-data (unwrap! (map-get? volunteers volunteer) err-not-found))
      (hours (- (get end-time patrol-data) (get start-time patrol-data)))
    )
    (asserts! (is-eq tx-sender volunteer) err-unauthorized)
    (asserts! (not (get completed patrol-data)) err-already-exists)
    (map-set patrol-schedules
      patrol-id
      (merge patrol-data { completed: true, notes: notes })
    )
    (map-set volunteers
      volunteer
      (merge volunteer-data {
        total-patrols: (+ (get total-patrols volunteer-data) u1),
        total-hours: (+ (get total-hours volunteer-data) hours)
      })
    )
    (ok true)
  )
)

;; Broadcast safety alert
(define-public (broadcast-alert (message (string-ascii 200)) (severity uint))
  (let
    (
      (alert-id (var-get next-alert-id))
      (volunteer-data (unwrap! (map-get? volunteers tx-sender) err-not-found))
    )
    (asserts! (get active volunteer-data) err-unauthorized)
    (asserts! (<= severity severity-high) err-invalid-input)
    (asserts! (>= severity severity-low) err-invalid-input)
    (map-set safety-alerts
      alert-id
      {
        alert-id: alert-id,
        issuer: tx-sender,
        message: message,
        severity: severity,
        broadcast-block: stacks-block-height,
        active: true
      }
    )
    (var-set next-alert-id (+ alert-id u1))
    (ok alert-id)
  )
)

;; Deactivate an alert
(define-public (deactivate-alert (alert-id uint))
  (let
    (
      (alert-data (unwrap! (map-get? safety-alerts alert-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get issuer alert-data)) (is-eq tx-sender contract-owner)) err-unauthorized)
    (map-set safety-alerts
      alert-id
      (merge alert-data { active: false })
    )
    (ok true)
  )
)

;; Register emergency contact
(define-public (register-emergency-contact (contact-name (string-ascii 50)) (phone-hash (buff 32)) (role (string-ascii 30)))
  (let
    (
      (contact tx-sender)
    )
    (asserts! (is-none (map-get? emergency-contacts contact)) err-already-exists)
    (map-set emergency-contacts
      contact
      {
        contact-name: contact-name,
        phone-hash: phone-hash,
        role: role,
        available: true
      }
    )
    (ok true)
  )
)

;; Update emergency contact availability
(define-public (update-contact-availability (available bool))
  (let
    (
      (contact tx-sender)
      (contact-data (unwrap! (map-get? emergency-contacts contact) err-not-found))
    )
    (map-set emergency-contacts
      contact
      (merge contact-data { available: available })
    )
    (ok true)
  )
)

