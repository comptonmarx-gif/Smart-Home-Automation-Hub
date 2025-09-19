;; Energy Optimizer Smart Contract
;; Automatically optimizes energy consumption based on usage patterns and utility rates

;; Constants for error handling and system parameters
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-DEVICE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-USAGE-DATA (err u102))
(define-constant ERR-SCHEDULE-CONFLICT (err u103))
(define-constant ERR-INSUFFICIENT-SAVINGS (err u104))
(define-constant ERR-RATE-NOT-AVAILABLE (err u105))
(define-constant ERR-OPTIMIZATION-FAILED (err u106))
(define-constant ERR-INVALID-DEVICE-TYPE (err u107))
(define-constant ERR-BATTERY-LOW (err u108))
(define-constant ERR-GRID-OVERLOAD (err u109))

;; System configuration constants
(define-constant MAX-DEVICES-PER-HOME u50)
(define-constant MIN-OPTIMIZATION-SAVINGS u5) ;; Minimum 5% savings required
(define-constant PEAK-HOURS-START u17) ;; 5 PM in 24-hour format
(define-constant PEAK-HOURS-END u21) ;; 9 PM in 24-hour format
(define-constant OFF-PEAK-DISCOUNT u20) ;; 20% discount during off-peak hours
(define-constant BATTERY-LOW-THRESHOLD u20) ;; 20% battery level
(define-constant OPTIMIZATION-WINDOW u144) ;; 1 day in blocks for optimization window
(define-constant MAX-LOAD-THRESHOLD u8000) ;; Maximum load in watts
(define-constant RENEWABLE-BONUS-RATE u15) ;; 15% bonus for renewable energy

;; Device types and categories
(define-constant DEVICE-TYPE-HVAC "hvac")
(define-constant DEVICE-TYPE-LIGHTING "lighting")
(define-constant DEVICE-TYPE-APPLIANCE "appliance")
(define-constant DEVICE-TYPE-SOLAR "solar")
(define-constant DEVICE-TYPE-BATTERY "battery")
(define-constant DEVICE-TYPE-EV-CHARGER "ev-charger")

;; Optimization modes
(define-constant MODE-ECO "eco")
(define-constant MODE-COMFORT "comfort")
(define-constant MODE-PERFORMANCE "performance")
(define-constant MODE-EMERGENCY "emergency")

;; Data variables for system management
(define-data-var contract-owner principal tx-sender)
(define-data-var total-homes uint u0)
(define-data-var total-devices uint u0)
(define-data-var total-energy-saved uint u0)
(define-data-var current-utility-rate uint u12) ;; 12 cents per kWh
(define-data-var grid-load-factor uint u75) ;; 75% grid capacity
(define-data-var emergency-mode-enabled bool false)

;; Home energy management profiles
(define-map energy-homes
  { home-id: principal }
  {
    registration-date: uint,
    home-name: (string-ascii 64),
    location: (string-ascii 32), ;; City/Region for rate zones
    total-devices: uint,
    optimization-mode: (string-ascii 16),
    monthly-budget: uint, ;; Budget in cents
    current-usage: uint, ;; Current month usage in kWh
    projected-usage: uint, ;; AI-projected usage
    total-savings: uint, ;; Lifetime savings in cents
    renewable-capacity: uint, ;; Solar/wind capacity in watts
    battery-capacity: uint, ;; Battery storage in watt-hours
    last-optimization: uint,
    preferences: (string-ascii 32), ;; User comfort preferences
    emergency-contact: (string-ascii 20)
  }
)

;; Smart device registry and management
(define-map smart-devices
  { device-id: uint }
  {
    home-id: principal,
    device-name: (string-ascii 32),
    device-type: (string-ascii 16),
    power-rating: uint, ;; Maximum power consumption in watts
    current-consumption: uint, ;; Current power draw
    daily-usage-pattern: (list 24 uint), ;; Hourly usage pattern
    optimization-enabled: bool,
    priority-level: uint, ;; 1-5 scale (5 = critical)
    schedule: (list 10 uint), ;; Scheduled operation times
    efficiency-rating: uint, ;; Energy efficiency score 0-100
    maintenance-due: uint, ;; Block height for next maintenance
    install-date: uint,
    last-activity: uint
  }
)

;; Real-time energy monitoring and analytics
(define-map energy-usage-logs
  { log-id: uint }
  {
    home-id: principal,
    timestamp: uint,
    total-consumption: uint, ;; kWh consumed in time period
    peak-demand: uint, ;; Maximum instantaneous power
    renewable-generation: uint, ;; Energy generated from renewables
    grid-import: uint, ;; Energy imported from grid
    grid-export: uint, ;; Energy exported to grid
    cost: uint, ;; Total cost in cents
    savings: uint, ;; Savings from optimization
    carbon-footprint: uint, ;; CO2 equivalent in grams
    efficiency-score: uint ;; Overall efficiency rating
  }
)

;; Dynamic utility rate management
(define-map utility-rates
  { rate-period-id: uint }
  {
    start-time: uint, ;; Start hour (0-23)
    end-time: uint, ;; End hour (0-23)
    rate-per-kwh: uint, ;; Rate in cents per kWh
    demand-charge: uint, ;; Demand charge in cents per kW
    time-of-use-multiplier: uint, ;; Multiplier for TOU rates
    seasonal-adjustment: int, ;; Seasonal rate adjustment (+/-)
    grid-stability-bonus: uint, ;; Bonus for grid support
    renewable-credit: uint, ;; Credit for renewable generation
    active: bool
  }
)

;; Optimization schedules and automation
(define-map optimization-schedules
  { schedule-id: uint }
  {
    home-id: principal,
    device-id: uint,
    schedule-name: (string-ascii 32),
    start-time: uint,
    end-time: uint,
    target-consumption: uint, ;; Target power level
    optimization-type: (string-ascii 16), ;; "load-shift", "demand-response", "peak-shave"
    priority: uint,
    recurring: bool, ;; Daily recurring schedule
    weather-dependent: bool, ;; Adjust based on weather
    savings-estimate: uint, ;; Estimated savings in cents
    active: bool
  }
)

;; Predictive analytics and forecasting
(define-map energy-forecasts
  { forecast-id: uint }
  {
    home-id: principal,
    forecast-date: uint,
    predicted-usage: uint, ;; Predicted daily usage in kWh
    confidence-level: uint, ;; Prediction confidence 0-100
    weather-factor: int, ;; Weather impact on usage
    seasonal-adjustment: int, ;; Seasonal usage adjustment
    special-events: (list 5 (string-ascii 16)), ;; Holiday/event adjustments
    optimization-opportunities: uint, ;; Potential savings in cents
    peak-demand-forecast: uint, ;; Predicted peak demand
    renewable-forecast: uint ;; Predicted renewable generation
  }
)

;; Register a new home for energy optimization
(define-public (register-home
    (home-id principal)
    (home-name (string-ascii 64))
    (location (string-ascii 32))
    (monthly-budget uint)
    (renewable-capacity uint)
    (battery-capacity uint)
    (preferences (string-ascii 32))
    (emergency-contact (string-ascii 20))
  )
  (begin
    ;; Validate that the caller is registering themselves
    (asserts! (is-eq tx-sender home-id) ERR-UNAUTHORIZED)
    
    ;; Validate required fields
    (asserts! (> (len home-name) u0) ERR-INVALID-USAGE-DATA)
    (asserts! (> monthly-budget u0) ERR-INVALID-USAGE-DATA)
    
    ;; Create home energy profile
    (map-set energy-homes
      { home-id: home-id }
      {
        registration-date: stacks-block-height,
        home-name: home-name,
        location: location,
        total-devices: u0,
        optimization-mode: MODE-COMFORT,
        monthly-budget: monthly-budget,
        current-usage: u0,
        projected-usage: u0,
        total-savings: u0,
        renewable-capacity: renewable-capacity,
        battery-capacity: battery-capacity,
        last-optimization: stacks-block-height,
        preferences: preferences,
        emergency-contact: emergency-contact
      }
    )
    
    ;; Update system statistics
    (var-set total-homes (+ (var-get total-homes) u1))
    
    (ok home-id)
  )
)

;; Add a smart device to the energy management system
(define-public (add-smart-device
    (device-id uint)
    (device-name (string-ascii 32))
    (device-type (string-ascii 16))
    (power-rating uint)
    (priority-level uint)
    (efficiency-rating uint)
  )
  (let (
    (home-profile (unwrap! (map-get? energy-homes { home-id: tx-sender }) ERR-UNAUTHORIZED))
  )
    ;; Validate device limits
    (asserts! (< (get total-devices home-profile) MAX-DEVICES-PER-HOME) ERR-INVALID-USAGE-DATA)
    
    ;; Validate device parameters
    (asserts! (> power-rating u0) ERR-INVALID-USAGE-DATA)
    (asserts! (and (>= priority-level u1) (<= priority-level u5)) ERR-INVALID-USAGE-DATA)
    (asserts! (<= efficiency-rating u100) ERR-INVALID-USAGE-DATA)
    
    ;; Create device profile
    (map-set smart-devices
      { device-id: device-id }
      {
        home-id: tx-sender,
        device-name: device-name,
        device-type: device-type,
        power-rating: power-rating,
        current-consumption: u0,
        daily-usage-pattern: (list u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0
                                    u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0),
        optimization-enabled: true,
        priority-level: priority-level,
        schedule: (list),
        efficiency-rating: efficiency-rating,
        maintenance-due: (+ stacks-block-height u52560), ;; 1 year maintenance cycle
        install-date: stacks-block-height,
        last-activity: stacks-block-height
      }
    )
    
    ;; Update home device count
    (map-set energy-homes
      { home-id: tx-sender }
      (merge home-profile {
        total-devices: (+ (get total-devices home-profile) u1)
      })
    )
    
    ;; Update system statistics
    (var-set total-devices (+ (var-get total-devices) u1))
    
    (ok device-id)
  )
)

;; Log energy usage data and perform real-time optimization
(define-public (log-energy-usage
    (log-id uint)
    (total-consumption uint)
    (peak-demand uint)
    (renewable-generation uint)
    (grid-import uint)
    (grid-export uint)
  )
  (let (
    (home-profile (unwrap! (map-get? energy-homes { home-id: tx-sender }) ERR-UNAUTHORIZED))
    (current-rate (var-get current-utility-rate))
    (import-cost (* grid-import current-rate))
    (export-credit (* grid-export (/ current-rate u2))) ;; 50% credit for export
    (net-cost (if (> import-cost export-credit) (- import-cost export-credit) u0))
    (carbon-footprint (* grid-import u500)) ;; 500g CO2 per kWh approximation
    (efficiency-score (calculate-efficiency-score total-consumption renewable-generation))
  )
    ;; Create energy usage log
    (map-set energy-usage-logs
      { log-id: log-id }
      {
        home-id: tx-sender,
        timestamp: stacks-block-height,
        total-consumption: total-consumption,
        peak-demand: peak-demand,
        renewable-generation: renewable-generation,
        grid-import: grid-import,
        grid-export: grid-export,
        cost: net-cost,
        savings: u0, ;; Will be calculated by optimization
        carbon-footprint: carbon-footprint,
        efficiency-score: efficiency-score
      }
    )
    
    ;; Update home usage tracking
    (map-set energy-homes
      { home-id: tx-sender }
      (merge home-profile {
        current-usage: (+ (get current-usage home-profile) total-consumption),
        last-optimization: stacks-block-height
      })
    )
    
    (ok log-id)
  )
)

;; Create optimization schedule for device load management
(define-public (create-optimization-schedule
    (schedule-id uint)
    (device-id uint)
    (schedule-name (string-ascii 32))
    (start-time uint)
    (end-time uint)
    (target-consumption uint)
    (optimization-type (string-ascii 16))
  )
  (let (
    (device-info (unwrap! (map-get? smart-devices { device-id: device-id }) ERR-DEVICE-NOT-FOUND))
    (estimated-savings (calculate-schedule-savings start-time end-time target-consumption))
  )
    ;; Validate that caller owns the device
    (asserts! (is-eq tx-sender (get home-id device-info)) ERR-UNAUTHORIZED)
    
    ;; Validate time parameters
    (asserts! (< start-time u24) ERR-INVALID-USAGE-DATA)
    (asserts! (< end-time u24) ERR-INVALID-USAGE-DATA)
    (asserts! (< start-time end-time) ERR-INVALID-USAGE-DATA)
    
    ;; Validate that savings meet minimum threshold
    (asserts! (>= estimated-savings MIN-OPTIMIZATION-SAVINGS) ERR-INSUFFICIENT-SAVINGS)
    
    ;; Create optimization schedule
    (map-set optimization-schedules
      { schedule-id: schedule-id }
      {
        home-id: tx-sender,
        device-id: device-id,
        schedule-name: schedule-name,
        start-time: start-time,
        end-time: end-time,
        target-consumption: target-consumption,
        optimization-type: optimization-type,
        priority: (get priority-level device-info),
        recurring: true,
        weather-dependent: false,
        savings-estimate: estimated-savings,
        active: true
      }
    )
    
    (ok schedule-id)
  )
)

;; Execute demand response program participation
(define-public (participate-demand-response
    (device-id uint)
    (reduction-target uint)
    (duration-hours uint)
    (incentive-rate uint)
  )
  (let (
    (device-info (unwrap! (map-get? smart-devices { device-id: device-id }) ERR-DEVICE-NOT-FOUND))
    (home-profile (unwrap! (map-get? energy-homes { home-id: tx-sender }) ERR-UNAUTHORIZED))
    (potential-reduction (* (get power-rating device-info) duration-hours))
    (incentive-payment (* potential-reduction incentive-rate))
  )
    ;; Validate that caller owns the device
    (asserts! (is-eq tx-sender (get home-id device-info)) ERR-UNAUTHORIZED)
    
    ;; Validate that device can meet reduction target
    (asserts! (>= potential-reduction reduction-target) ERR-OPTIMIZATION-FAILED)
    
    ;; Check if device is critical and cannot be curtailed
    (asserts! (< (get priority-level device-info) u5) ERR-UNAUTHORIZED)
    
    ;; Update device consumption temporarily
    (map-set smart-devices
      { device-id: device-id }
      (merge device-info {
        current-consumption: (- (get current-consumption device-info) reduction-target),
        last-activity: stacks-block-height
      })
    )
    
    ;; Credit home with incentive payment
    (map-set energy-homes
      { home-id: tx-sender }
      (merge home-profile {
        total-savings: (+ (get total-savings home-profile) incentive-payment),
        last-optimization: stacks-block-height
      })
    )
    
    ;; Update system-wide energy savings
    (var-set total-energy-saved (+ (var-get total-energy-saved) reduction-target))
    
    (ok incentive-payment)
  )
)

;; Read-only functions for data access and analysis
(define-read-only (get-home-profile (home-id principal))
  (map-get? energy-homes { home-id: home-id })
)

(define-read-only (get-device-info (device-id uint))
  (map-get? smart-devices { device-id: device-id })
)

(define-read-only (get-usage-log (log-id uint))
  (map-get? energy-usage-logs { log-id: log-id })
)

(define-read-only (get-optimization-schedule (schedule-id uint))
  (map-get? optimization-schedules { schedule-id: schedule-id })
)

(define-read-only (get-current-utility-rate)
  (var-get current-utility-rate)
)

(define-read-only (get-system-stats)
  {
    total-homes: (var-get total-homes),
    total-devices: (var-get total-devices),
    total-energy-saved: (var-get total-energy-saved),
    current-utility-rate: (var-get current-utility-rate),
    grid-load-factor: (var-get grid-load-factor)
  }
)

;; Calculate potential energy savings for optimization schedule
(define-read-only (calculate-optimization-savings
    (device-id uint)
    (current-consumption uint)
    (optimized-consumption uint)
    (hours uint)
  )
  (let (
    (consumption-reduction (- current-consumption optimized-consumption))
    (energy-saved (* consumption-reduction hours))
    (cost-savings (* energy-saved (var-get current-utility-rate)))
  )
    (ok cost-savings)
  )
)

;; Private helper functions for internal calculations
(define-private (calculate-efficiency-score (consumption uint) (renewable-generation uint))
  (if (> consumption u0)
    (/ (* renewable-generation u100) consumption)
    u100
  )
)

(define-private (calculate-schedule-savings (start-time uint) (end-time uint) (target-consumption uint))
  (let (
    (duration (- end-time start-time))
    (current-rate (var-get current-utility-rate))
    (off-peak-rate (/ (* current-rate (- u100 OFF-PEAK-DISCOUNT)) u100))
    (rate-to-use (if (and (>= start-time PEAK-HOURS-END) (< start-time PEAK-HOURS-START))
                   off-peak-rate
                   current-rate))
  )
    (* target-consumption rate-to-use duration)
  )
)

(define-private (is-peak-hour (hour uint))
  (and (>= hour PEAK-HOURS-START) (< hour PEAK-HOURS-END))
)

;; System administration functions (owner only)
(define-public (update-utility-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (var-set current-utility-rate new-rate)
    (ok new-rate)
  )
)

(define-public (set-emergency-mode (enabled bool))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (var-set emergency-mode-enabled enabled)
    (ok enabled)
  )
)
