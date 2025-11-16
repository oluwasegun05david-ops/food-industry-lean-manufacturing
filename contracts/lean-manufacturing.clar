(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1001))
(define-constant ERR_INVALID_ID (err u1002))
(define-constant ERR_INSUFFICIENT_BALANCE (err u1003))
(define-constant ERR_INVALID_METRIC (err u1004))

(define-map process-analyses
  { analysis-id: uint }
  {
    facility-name: (string-ascii 64),
    current-efficiency: uint,
    target-efficiency: uint
  }
)

(define-map waste-elimination-tasks
  { task-id: uint }
  {
    process-id: uint,
    estimated-savings: uint,
    priority: uint
  }
)

(define-map improvement-cycles
  { cycle-id: uint }
  {
    process-id: uint,
    efficiency-gain: uint,
    cost-reduction: uint
  }
)

(define-map training-modules
  { module-id: uint }
  {
    title: (string-ascii 64),
    completion-rate: uint
  }
)

(define-data-var next-analysis-id uint u0)
(define-data-var next-task-id uint u0)
(define-data-var next-cycle-id uint u0)
(define-data-var next-module-id uint u0)
(define-data-var total-efficiency-gain uint u0)
(define-data-var total-cost-saved uint u0)

(define-public (analyze-process (facility-name (string-ascii 64)) (current-eff uint) (target-eff uint) (identified-waste (string-ascii 256)))
  (begin
    (asserts! (and (>= current-eff u0) (<= current-eff u100)) (err u1005))
    (asserts! (and (>= target-eff u0) (<= target-eff u100)) (err u1006))
    (let ((analysis-id (var-get next-analysis-id)))
      (map-set process-analyses
        { analysis-id: analysis-id }
        {
          facility-name: facility-name,
          current-efficiency: current-eff,
          target-efficiency: target-eff
        }
      )
      (var-set next-analysis-id (+ analysis-id u1))
      (ok analysis-id)
    )
  )
)

(define-public (create-elimination-task (process-id uint) (description (string-ascii 256)) (savings uint) (priority uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? process-analyses { analysis-id: process-id })) ERR_INVALID_ID)
    (let ((task-id (var-get next-task-id)))
      (map-set waste-elimination-tasks
        { task-id: task-id }
        {
          process-id: process-id,
          estimated-savings: savings,
          priority: priority
        }
      )
      (var-set next-task-id (+ task-id u1))
      (ok task-id)
    )
  )
)

(define-public (record-improvement-cycle (process-id uint) (cycle-num uint) (eff-gain uint) (cost-reduction uint))
  (begin
    (let ((cycle-id (var-get next-cycle-id)))
      (map-set improvement-cycles
        { cycle-id: cycle-id }
        {
          process-id: process-id,
          efficiency-gain: eff-gain,
          cost-reduction: cost-reduction
        }
      )
      (var-set next-cycle-id (+ cycle-id u1))
      (var-set total-efficiency-gain (+ (var-get total-efficiency-gain) eff-gain))
      (var-set total-cost-saved (+ (var-get total-cost-saved) cost-reduction))
      (ok cycle-id)
    )
  )
)

(define-public (create-training-module (title (string-ascii 64)) (content (string-ascii 512)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (let ((module-id (var-get next-module-id)))
      (map-set training-modules
        { module-id: module-id }
        {
          title: title,
          completion-rate: u0
        }
      )
      (var-set next-module-id (+ module-id u1))
      (ok module-id)
    )
  )
)

(define-read-only (get-process-analysis (analysis-id uint))
  (map-get? process-analyses { analysis-id: analysis-id })
)

(define-read-only (get-elimination-task (task-id uint))
  (map-get? waste-elimination-tasks { task-id: task-id })
)

(define-read-only (get-improvement-cycle (cycle-id uint))
  (map-get? improvement-cycles { cycle-id: cycle-id })
)

(define-read-only (get-training-module (module-id uint))
  (map-get? training-modules { module-id: module-id })
)

(define-read-only (get-platform-stats)
  {
    total-analyses: (var-get next-analysis-id),
    total-tasks: (var-get next-task-id),
    total-cycles: (var-get next-cycle-id),
    total-modules: (var-get next-module-id),
    total-efficiency-gain: (var-get total-efficiency-gain),
    total-cost-saved: (var-get total-cost-saved)
  }
)

