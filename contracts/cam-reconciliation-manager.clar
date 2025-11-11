;; cam-reconciliation-manager
;; Real estate management platform for calculating tenant CAM charges,
;; conducting year-end reconciliations, and processing tenant adjustments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-tenant-inactive (err u105))
(define-constant err-reconciliation-locked (err u106))
(define-constant err-invalid-percentage (err u107))

;; Data Variables
(define-data-var administrator principal contract-owner)
(define-data-var property-sqft uint u0)
(define-data-var fiscal-year uint u0)
(define-data-var total-tenants uint u0)
(define-data-var total-expenses uint u0)
(define-data-var total-disputes uint u0)

;; Data Maps
(define-map tenants
    { tenant-id: uint }
    {
        business-name: (string-ascii 100),
        leased-sqft: uint,
        pro-rata-share: uint,
        monthly-cam-estimate: uint,
        total-billed: uint,
        is-active: bool,
        lease-start: uint
    }
)

(define-map operating-expenses
    { expense-id: uint }
    {
        fiscal-year: uint,
        category: (string-ascii 50),
        amount: uint,
        description: (string-ascii 200),
        recorded-time: uint,
        is-reconciled: bool
    }
)

(define-map annual-budgets
    { fiscal-year: uint }
    {
        budgeted-amount: uint,
        actual-expenses: uint,
        variance: int,
        is-finalized: bool
    }
)

(define-map reconciliations
    { tenant-id: uint, fiscal-year: uint }
    {
        total-expenses: uint,
        total-billed: uint,
        adjustment-amount: int,
        adjustment-type: (string-ascii 20),
        is-approved: bool,
        reconciliation-date: uint,
        payment-status: (string-ascii 20)
    }
)

(define-map cam-disputes
    { dispute-id: uint }
    {
        tenant-id: uint,
        fiscal-year: uint,
        disputed-amount: uint,
        reason: (string-ascii 300),
        filed-date: uint,
        status: (string-ascii 20),
        resolution: (string-ascii 300),
        resolved-date: uint
    }
)

(define-map expense-categories
    { fiscal-year: uint, category: (string-ascii 50) }
    { total-amount: uint }
)

;; Authorization check
(define-private (is-administrator)
    (is-eq tx-sender (var-get administrator))
)

;; Read-only functions
(define-read-only (get-administrator)
    (ok (var-get administrator))
)

(define-read-only (get-property-sqft)
    (ok (var-get property-sqft))
)

(define-read-only (get-total-tenants)
    (ok (var-get total-tenants))
)

(define-read-only (get-tenant-details (tenant-id uint))
    (ok (map-get? tenants { tenant-id: tenant-id }))
)

(define-read-only (get-expense-details (expense-id uint))
    (ok (map-get? operating-expenses { expense-id: expense-id }))
)

(define-read-only (get-budget-details (year uint))
    (ok (map-get? annual-budgets { fiscal-year: year }))
)

(define-read-only (get-reconciliation-details (tenant-id uint) (year uint))
    (ok (map-get? reconciliations { tenant-id: tenant-id, fiscal-year: year }))
)

(define-read-only (get-dispute-details (dispute-id uint))
    (ok (map-get? cam-disputes { dispute-id: dispute-id }))
)

(define-read-only (get-category-total (year uint) (category (string-ascii 50)))
    (default-to { total-amount: u0 } 
        (map-get? expense-categories { fiscal-year: year, category: category }))
)

;; Public functions
(define-public (update-administrator (new-admin principal))
    (begin
        (asserts! (is-administrator) err-owner-only)
        (ok (var-set administrator new-admin))
    )
)

(define-public (initialize-property (total-sqft uint) (year uint))
    (begin
        (asserts! (is-administrator) err-owner-only)
        (asserts! (> total-sqft u0) err-invalid-amount)
        (var-set property-sqft total-sqft)
        (var-set fiscal-year year)
        (ok true)
    )
)

(define-public (register-tenant
    (tenant-id uint)
    (name (string-ascii 100))
    (sqft uint)
    (monthly-estimate uint))
    (let
        (
            (property-total (var-get property-sqft))
            (pro-rata (if (> property-total u0)
                        (/ (* sqft u10000) property-total)
                        u0))
        )
        (asserts! (is-administrator) err-owner-only)
        (asserts! (is-none (map-get? tenants { tenant-id: tenant-id })) err-already-exists)
        (asserts! (> sqft u0) err-invalid-amount)
        (map-set tenants
            { tenant-id: tenant-id }
            {
                business-name: name,
                leased-sqft: sqft,
                pro-rata-share: pro-rata,
                monthly-cam-estimate: monthly-estimate,
                total-billed: u0,
                is-active: true,
                lease-start: burn-block-height
            }
        )
        (var-set total-tenants (+ (var-get total-tenants) u1))
        (ok tenant-id)
    )
)

(define-public (update-tenant-allocation (tenant-id uint) (new-sqft uint))
    (let
        (
            (tenant-data (unwrap! (map-get? tenants { tenant-id: tenant-id }) err-not-found))
            (property-total (var-get property-sqft))
            (new-pro-rata (if (> property-total u0)
                            (/ (* new-sqft u10000) property-total)
                            u0))
        )
        (asserts! (is-administrator) err-owner-only)
        (asserts! (get is-active tenant-data) err-tenant-inactive)
        (ok (map-set tenants
            { tenant-id: tenant-id }
            (merge tenant-data {
                leased-sqft: new-sqft,
                pro-rata-share: new-pro-rata
            })
        ))
    )
)

(define-public (deactivate-tenant (tenant-id uint))
    (let
        (
            (tenant-data (unwrap! (map-get? tenants { tenant-id: tenant-id }) err-not-found))
        )
        (asserts! (is-administrator) err-owner-only)
        (ok (map-set tenants
            { tenant-id: tenant-id }
            (merge tenant-data { is-active: false })
        ))
    )
)

(define-public (record-operating-expense
    (category (string-ascii 50))
    (amount uint)
    (description (string-ascii 200)))
    (let
        (
            (new-expense-id (+ (var-get total-expenses) u1))
            (current-year (var-get fiscal-year))
            (current-category-total (get total-amount (get-category-total current-year category)))
        )
        (asserts! (is-administrator) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (map-set operating-expenses
            { expense-id: new-expense-id }
            {
                fiscal-year: current-year,
                category: category,
                amount: amount,
                description: description,
                recorded-time: burn-block-height,
                is-reconciled: false
            }
        )
        (map-set expense-categories
            { fiscal-year: current-year, category: category }
            { total-amount: (+ current-category-total amount) }
        )
        (var-set total-expenses new-expense-id)
        (ok new-expense-id)
    )
)

(define-public (set-annual-budget (year uint) (budgeted-amount uint))
    (begin
        (asserts! (is-administrator) err-owner-only)
        (asserts! (> budgeted-amount u0) err-invalid-amount)
        (ok (map-set annual-budgets
            { fiscal-year: year }
            {
                budgeted-amount: budgeted-amount,
                actual-expenses: u0,
                variance: (to-int budgeted-amount),
                is-finalized: false
            }
        ))
    )
)

(define-public (record-cam-payment (tenant-id uint) (amount uint))
    (let
        (
            (tenant-data (unwrap! (map-get? tenants { tenant-id: tenant-id }) err-not-found))
        )
        (asserts! (is-administrator) err-owner-only)
        (asserts! (get is-active tenant-data) err-tenant-inactive)
        (ok (map-set tenants
            { tenant-id: tenant-id }
            (merge tenant-data {
                total-billed: (+ (get total-billed tenant-data) amount)
            })
        ))
    )
)

(define-public (perform-year-end-reconciliation
    (tenant-id uint)
    (year uint)
    (total-actual-expenses uint)
    (total-tenant-billings uint))
    (let
        (
            (tenant-data (unwrap! (map-get? tenants { tenant-id: tenant-id }) err-not-found))
            (tenant-share-expenses (/ (* total-actual-expenses (get pro-rata-share tenant-data)) u10000))
            (adjustment (- (to-int tenant-share-expenses) (to-int total-tenant-billings)))
            (adj-type (if (>= adjustment 0) "additional-charge" "credit"))
        )
        (asserts! (is-administrator) err-owner-only)
        (ok (map-set reconciliations
            { tenant-id: tenant-id, fiscal-year: year }
            {
                total-expenses: tenant-share-expenses,
                total-billed: total-tenant-billings,
                adjustment-amount: adjustment,
                adjustment-type: adj-type,
                is-approved: false,
                reconciliation-date: burn-block-height,
                payment-status: "pending"
            }
        ))
    )
)

(define-public (approve-reconciliation (tenant-id uint) (year uint))
    (let
        (
            (recon-data (unwrap! (map-get? reconciliations 
                { tenant-id: tenant-id, fiscal-year: year }) err-not-found))
        )
        (asserts! (is-administrator) err-owner-only)
        (ok (map-set reconciliations
            { tenant-id: tenant-id, fiscal-year: year }
            (merge recon-data { is-approved: true })
        ))
    )
)

(define-public (update-payment-status
    (tenant-id uint)
    (year uint)
    (status (string-ascii 20)))
    (let
        (
            (recon-data (unwrap! (map-get? reconciliations 
                { tenant-id: tenant-id, fiscal-year: year }) err-not-found))
        )
        (asserts! (is-administrator) err-owner-only)
        (ok (map-set reconciliations
            { tenant-id: tenant-id, fiscal-year: year }
            (merge recon-data { payment-status: status })
        ))
    )
)

(define-public (file-cam-dispute
    (tenant-id uint)
    (year uint)
    (disputed-amount uint)
    (reason (string-ascii 300)))
    (let
        (
            (new-dispute-id (+ (var-get total-disputes) u1))
            (tenant-data (unwrap! (map-get? tenants { tenant-id: tenant-id }) err-not-found))
        )
        (asserts! (get is-active tenant-data) err-tenant-inactive)
        (map-set cam-disputes
            { dispute-id: new-dispute-id }
            {
                tenant-id: tenant-id,
                fiscal-year: year,
                disputed-amount: disputed-amount,
                reason: reason,
                filed-date: burn-block-height,
                status: "pending",
                resolution: "",
                resolved-date: u0
            }
        )
        (var-set total-disputes new-dispute-id)
        (ok new-dispute-id)
    )
)

(define-public (resolve-dispute
    (dispute-id uint)
    (resolution (string-ascii 300)))
    (let
        (
            (dispute-data (unwrap! (map-get? cam-disputes { dispute-id: dispute-id }) err-not-found))
        )
        (asserts! (is-administrator) err-owner-only)
        (ok (map-set cam-disputes
            { dispute-id: dispute-id }
            (merge dispute-data {
                status: "resolved",
                resolution: resolution,
                resolved-date: burn-block-height
            })
        ))
    )
)

(define-public (update-dispute-status
    (dispute-id uint)
    (new-status (string-ascii 20)))
    (let
        (
            (dispute-data (unwrap! (map-get? cam-disputes { dispute-id: dispute-id }) err-not-found))
        )
        (asserts! (is-administrator) err-owner-only)
        (ok (map-set cam-disputes
            { dispute-id: dispute-id }
            (merge dispute-data { status: new-status })
        ))
    )
)

