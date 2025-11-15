(define-map translation-projects
  { project-id: uint }
  {
    project-name: (string-ascii 256),
    source-language: (string-ascii 50),
    target-language: (string-ascii 50),
    document-type: (string-ascii 100),
    status: (string-ascii 50),
    completion-percentage: uint
  }
)

(define-map terminology-records
  { term-id: uint }
  {
    english-term: (string-ascii 200),
    translated-term: (string-ascii 200),
    field-category: (string-ascii 100),
    approval-status: (string-ascii 50)
  }
)

(define-map regulatory-compliance
  { compliance-id: uint }
  {
    project-id: uint,
    jurisdiction: (string-ascii 100),
    compliance-standard: (string-ascii 150),
    verification-status: (string-ascii 50),
    notes: (string-ascii 300)
  }
)

(define-map cultural-adaptations
  { adaptation-id: uint }
  {
    project-id: uint,
    adaptation-type: (string-ascii 100),
    description: (string-ascii 500),
    approval-status: (string-ascii 50)
  }
)

(define-data-var total-projects uint u0)
(define-data-var total-terms uint u0)
(define-data-var total-compliance uint u0)
(define-data-var total-adaptations uint u0)
(define-data-var manager-principal principal tx-sender)

(define-public (create-translation-project (project-name (string-ascii 256)) (source-lang (string-ascii 50)) (target-lang (string-ascii 50)) (doc-type (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (let ((project-id (var-get total-projects)))
      (map-set translation-projects
        { project-id: project-id }
        {
          project-name: project-name,
          source-language: source-lang,
          target-language: target-lang,
          document-type: doc-type,
          status: "initiation",
          completion-percentage: u0
        }
      )
      (var-set total-projects (+ (var-get total-projects) u1))
      (ok project-id)
    )
  )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 50)) (completion-pct uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (asserts! (<= completion-pct u100) (err u101))
    (match (map-get? translation-projects { project-id: project-id })
      project
        (begin
          (map-set translation-projects
            { project-id: project-id }
            (merge project
              {
                status: new-status,
                completion-percentage: completion-pct
              }
            )
          )
          (ok true)
        )
      (err u102)
    )
  )
)

(define-public (register-accounting-terminology (english-term (string-ascii 200)) (translated-term (string-ascii 200)) (category (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (let ((term-id (var-get total-terms)))
      (map-set terminology-records
        { term-id: term-id }
        {
          english-term: english-term,
          translated-term: translated-term,
          field-category: category,
          approval-status: "pending-review"
        }
      )
      (var-set total-terms (+ (var-get total-terms) u1))
      (ok term-id)
    )
  )
)

(define-public (approve-terminology (term-id uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? terminology-records { term-id: term-id })
      term
        (begin
          (map-set terminology-records
            { term-id: term-id }
            (merge term { approval-status: "approved" })
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (record-compliance-requirement (project-id uint) (jurisdiction (string-ascii 100)) (standard (string-ascii 150)) (notes (string-ascii 300)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (asserts! (is-some (map-get? translation-projects { project-id: project-id })) (err u102))
    (let ((compliance-id (var-get total-compliance)))
      (map-set regulatory-compliance
        { compliance-id: compliance-id }
        {
          project-id: project-id,
          jurisdiction: jurisdiction,
          compliance-standard: standard,
          verification-status: "pending",
          notes: notes
        }
      )
      (var-set total-compliance (+ (var-get total-compliance) u1))
      (ok compliance-id)
    )
  )
)

(define-public (verify-compliance (compliance-id uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? regulatory-compliance { compliance-id: compliance-id })
      compliance
        (begin
          (map-set regulatory-compliance
            { compliance-id: compliance-id }
            (merge compliance { verification-status: "verified" })
          )
          (ok true)
        )
      (err u104)
    )
  )
)

(define-public (record-cultural-adaptation (project-id uint) (adaptation-type (string-ascii 100)) (description (string-ascii 500)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (asserts! (is-some (map-get? translation-projects { project-id: project-id })) (err u102))
    (let ((adaptation-id (var-get total-adaptations)))
      (map-set cultural-adaptations
        { adaptation-id: adaptation-id }
        {
          project-id: project-id,
          adaptation-type: adaptation-type,
          description: description,
          approval-status: "pending"
        }
      )
      (var-set total-adaptations (+ (var-get total-adaptations) u1))
      (ok adaptation-id)
    )
  )
)

(define-public (approve-adaptation (adaptation-id uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? cultural-adaptations { adaptation-id: adaptation-id })
      adaptation
        (begin
          (map-set cultural-adaptations
            { adaptation-id: adaptation-id }
            (merge adaptation { approval-status: "approved" })
          )
          (ok true)
        )
      (err u105)
    )
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? translation-projects { project-id: project-id })
)

(define-read-only (get-terminology (term-id uint))
  (map-get? terminology-records { term-id: term-id })
)

(define-read-only (get-compliance (compliance-id uint))
  (map-get? regulatory-compliance { compliance-id: compliance-id })
)

(define-read-only (get-adaptation (adaptation-id uint))
  (map-get? cultural-adaptations { adaptation-id: adaptation-id })
)

(define-read-only (get-total-projects)
  (var-get total-projects)
)

(define-read-only (get-total-terms)
  (var-get total-terms)
)

