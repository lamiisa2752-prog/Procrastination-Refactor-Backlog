;; Deadline Illusion Stabilizer
;; Projects confidence that there's still 'plenty of time' until there isn't

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-params (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-deadline-passed (err u104))

;; Data Variables
(define-data-var task-counter uint u0)
(define-data-var total-extensions uint u0)
(define-data-var panic-mode-threshold uint u60) ;; minutes before panic

;; Data Maps
(define-map tasks
  uint
  {
    owner: principal,
    title: (string-ascii 256),
    description: (string-utf8 512),
    created-at: uint,
    original-deadline: uint,
    current-deadline: uint,
    extensions-count: uint,
    total-extended-time: uint,
    illusion-score: uint,
    completed: bool,
    panic-mode: bool
  }
)

(define-map user-stats
  principal
  {
    tasks-created: uint,
    tasks-completed: uint,
    total-extensions: uint,
    average-illusion-score: uint,
    procrastination-level: uint
  }
)

(define-map deadline-extensions
  { task-id: uint, extension-id: uint }
  {
    extended-at: uint,
    time-added: uint,
    reason: (string-ascii 128)
  }
)

;; Private Functions

(define-private (calculate-illusion-score (original-deadline uint) (current-deadline uint) (extensions uint))
  (let
    (
      (time-diff (if (>= current-deadline original-deadline)
                     (- current-deadline original-deadline)
                     u0))
      (extension-penalty (* extensions u10))
      (base-score u100)
    )
    (if (> (+ time-diff extension-penalty) base-score)
        u0
        (- base-score (+ (/ time-diff u1440) extension-penalty)))
  )
)

(define-private (check-panic-mode (deadline uint) (current-time uint))
  (let
    (
      (time-remaining (if (>= deadline current-time)
                          (- deadline current-time)
                          u0))
    )
    (<= time-remaining (var-get panic-mode-threshold))
  )
)

(define-private (update-user-stats (user principal) (task-completed bool))
  (let
    (
      (current-stats (default-to
        { tasks-created: u0, tasks-completed: u0, total-extensions: u0, 
          average-illusion-score: u50, procrastination-level: u0 }
        (map-get? user-stats user)))
    )
    (map-set user-stats user
      (merge current-stats
        {
          tasks-created: (+ (get tasks-created current-stats) u1),
          tasks-completed: (if task-completed 
                              (+ (get tasks-completed current-stats) u1)
                              (get tasks-completed current-stats))
        }
      )
    )
  )
)

;; Public Functions

(define-public (create-task (title (string-ascii 256)) (description (string-utf8 512)) (deadline-minutes uint))
  (let
    (
      (task-id (+ (var-get task-counter) u1))
      (current-time stacks-block-height)
      (deadline (+ current-time deadline-minutes))
    )
    (asserts! (> deadline-minutes u0) err-invalid-params)
    (asserts! (> (len title) u0) err-invalid-params)
    
    (map-set tasks task-id
      {
        owner: tx-sender,
        title: title,
        description: description,
        created-at: current-time,
        original-deadline: deadline,
        current-deadline: deadline,
        extensions-count: u0,
        total-extended-time: u0,
        illusion-score: u100,
        completed: false,
        panic-mode: false
      }
    )
    
    (var-set task-counter task-id)
    (update-user-stats tx-sender false)
    (ok task-id)
  )
)

(define-public (extend-deadline (task-id uint) (additional-minutes uint) (reason (string-ascii 128)))
  (let
    (
      (task (unwrap! (map-get? tasks task-id) err-not-found))
      (current-time stacks-block-height)
      (extension-id (+ (get extensions-count task) u1))
    )
    (asserts! (is-eq tx-sender (get owner task)) err-unauthorized)
    (asserts! (not (get completed task)) err-invalid-params)
    (asserts! (> additional-minutes u0) err-invalid-params)
    
    (let
      (
        (new-deadline (+ (get current-deadline task) additional-minutes))
        (new-total-extended (+ (get total-extended-time task) additional-minutes))
        (new-illusion-score (calculate-illusion-score 
                              (get original-deadline task) 
                              new-deadline 
                              extension-id))
        (is-panic (check-panic-mode new-deadline current-time))
      )
      
      (map-set deadline-extensions
        { task-id: task-id, extension-id: extension-id }
        {
          extended-at: current-time,
          time-added: additional-minutes,
          reason: reason
        }
      )
      
      (map-set tasks task-id
        (merge task
          {
            current-deadline: new-deadline,
            extensions-count: extension-id,
            total-extended-time: new-total-extended,
            illusion-score: new-illusion-score,
            panic-mode: is-panic
          }
        )
      )
      
      (var-set total-extensions (+ (var-get total-extensions) u1))
      (ok new-deadline)
    )
  )
)

(define-public (complete-task (task-id uint))
  (let
    (
      (task (unwrap! (map-get? tasks task-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner task)) err-unauthorized)
    (asserts! (not (get completed task)) err-invalid-params)
    
    (map-set tasks task-id
      (merge task { completed: true })
    )
    
    (update-user-stats tx-sender true)
    (ok true)
  )
)

(define-public (activate-panic-mode (task-id uint))
  (let
    (
      (task (unwrap! (map-get? tasks task-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner task)) err-unauthorized)
    (asserts! (not (get completed task)) err-invalid-params)
    
    (map-set tasks task-id
      (merge task { panic-mode: true })
    )
    (ok true)
  )
)

(define-public (update-panic-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (> new-threshold u0) err-invalid-params)
    (var-set panic-mode-threshold new-threshold)
    (ok new-threshold)
  )
)

;; Read-only Functions

(define-read-only (get-task (task-id uint))
  (ok (map-get? tasks task-id))
)

(define-read-only (get-task-deadline (task-id uint))
  (ok (get current-deadline (unwrap! (map-get? tasks task-id) err-not-found)))
)

(define-read-only (get-illusion-score (task-id uint))
  (ok (get illusion-score (unwrap! (map-get? tasks task-id) err-not-found)))
)

(define-read-only (is-in-panic-mode (task-id uint))
  (ok (get panic-mode (unwrap! (map-get? tasks task-id) err-not-found)))
)

(define-read-only (get-time-remaining (task-id uint))
  (let
    (
      (task (unwrap! (map-get? tasks task-id) err-not-found))
      (current-time stacks-block-height)
      (deadline (get current-deadline task))
    )
    (ok (if (>= deadline current-time)
            (- deadline current-time)
            u0))
  )
)

(define-read-only (get-extension (task-id uint) (extension-id uint))
  (ok (map-get? deadline-extensions { task-id: task-id, extension-id: extension-id }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats user))
)

(define-read-only (get-total-tasks)
  (ok (var-get task-counter))
)

(define-read-only (get-total-extensions)
  (ok (var-get total-extensions))
)

(define-read-only (get-panic-threshold)
  (ok (var-get panic-mode-threshold))
)

(define-read-only (calculate-procrastination-score (task-id uint))
  (let
    (
      (task (unwrap! (map-get? tasks task-id) err-not-found))
      (extensions (get extensions-count task))
      (extended-time (get total-extended-time task))
      (original-time (- (get original-deadline task) (get created-at task)))
    )
    (ok (if (> original-time u0)
            (+ (* extensions u20) (/ (* extended-time u100) original-time))
            u0))
  )
)


