;; Security Monitor Smart Contract
;; Real-time security monitoring with intelligent threat detection and alerts

;; Constants for error handling and system parameters
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-DEVICE-NOT-FOUND (err u201))
(define-constant ERR-INVALID-SECURITY-DATA (err u202))
(define-constant ERR-ALERT-NOT-FOUND (err u203))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u204))
(define-constant ERR-THREAT-LEVEL-INVALID (err u205))
(define-constant ERR-DEVICE-OFFLINE (err u206))
(define-constant ERR-ZONE-NOT-FOUND (err u207))
(define-constant ERR-ACCESS-DENIED (err u208))
(define-constant ERR-EMERGENCY-PROTOCOL-ACTIVE (err u209))

;; System configuration constants
(define-constant MAX-SECURITY-DEVICES u100)
(define-constant MAX-ZONES-PER-HOME u20)
(define-constant HIGH-THREAT-THRESHOLD u75)
(define-constant EMERGENCY-RESPONSE-TIME u12) ;; 12 blocks (~1 hour) for emergency response
(define-constant ACCESS-CODE-EXPIRY u144) ;; 1 day access code validity
(define-constant ALERT-ESCALATION-TIME u36) ;; 36 blocks (~6 hours) before escalation
(define-constant MAX-FAILED-ATTEMPTS u3)
(define-constant MONITORING-FEE u50) ;; 50 cents daily monitoring fee
(define-constant PANIC-BUTTON-DELAY u1) ;; Immediate response for panic button

;; Threat levels and security states
(define-constant THREAT-LEVEL-LOW u1)
(define-constant THREAT-LEVEL-MEDIUM u2)
(define-constant THREAT-LEVEL-HIGH u3)
(define-constant THREAT-LEVEL-CRITICAL u4)
(define-constant THREAT-LEVEL-EMERGENCY u5)

;; Device types and categories
(define-constant DEVICE-TYPE-CAMERA "camera")
(define-constant DEVICE-TYPE-MOTION "motion")
(define-constant DEVICE-TYPE-DOOR "door")
(define-constant DEVICE-TYPE-WINDOW "window")
(define-constant DEVICE-TYPE-SMOKE "smoke")
(define-constant DEVICE-TYPE-GLASS-BREAK "glass-break")
(define-constant DEVICE-TYPE-PANIC-BUTTON "panic-button")

;; Security system modes
(define-constant MODE-DISARMED "disarmed")
(define-constant MODE-HOME "home")
(define-constant MODE-AWAY "away")
(define-constant MODE-VACATION "vacation")
(define-constant MODE-EMERGENCY "emergency")

;; Alert types and classifications
(define-constant ALERT-TYPE-INTRUSION "intrusion")
(define-constant ALERT-TYPE-FIRE "fire")
(define-constant ALERT-TYPE-MEDICAL "medical")
(define-constant ALERT-TYPE-ENVIRONMENTAL "environmental")
(define-constant ALERT-TYPE-TECHNICAL "technical")

;; Data variables for system management
(define-data-var contract-owner principal tx-sender)
(define-data-var total-homes uint u0)
(define-data-var total-security-devices uint u0)
(define-data-var active-alerts uint u0)
(define-data-var emergency-responders principal tx-sender)
(define-data-var monitoring-center principal tx-sender)
(define-data-var system-threat-level uint THREAT-LEVEL-LOW)

;; Home security system profiles
(define-map security-systems
  { home-id: principal }
  {
    registration-date: uint,
    system-name: (string-ascii 64),
    monitoring-plan: (string-ascii 16), ;; "basic", "premium", "professional"
    current-mode: (string-ascii 16),
    total-devices: uint,
    active-zones: uint,
    last-armed: uint,
    last-disarmed: uint,
    system-status: (string-ascii 16), ;; "online", "offline", "maintenance"
    threat-level: uint,
    failed-access-attempts: uint,
    emergency-contacts: (list 3 (string-ascii 20)),
    professional-monitoring: bool,
    backup-power: bool,
    cellular-backup: bool,
    last-maintenance: uint
  }
)

;; Security device registry and management
(define-map security-devices
  { device-id: uint }
  {
    home-id: principal,
    device-name: (string-ascii 32),
    device-type: (string-ascii 16),
    zone-id: uint,
    location: (string-ascii 32),
    installation-date: uint,
    battery-level: uint, ;; Battery percentage 0-100
    signal-strength: uint, ;; Signal strength 0-100
    device-status: (string-ascii 16), ;; "active", "inactive", "maintenance", "fault"
    sensitivity-level: uint, ;; Sensitivity 1-10
    last-triggered: uint,
    trigger-count: uint,
    firmware-version: (string-ascii 16),
    encryption-enabled: bool,
    tamper-detection: bool,
    last-heartbeat: uint
  }
)

;; Security zones and area management
(define-map security-zones
  { zone-id: uint }
  {
    home-id: principal,
    zone-name: (string-ascii 32),
    zone-type: (string-ascii 16), ;; "perimeter", "interior", "basement", "garage"
    device-count: uint,
    armed-status: bool,
    bypass-enabled: bool,
    entry-delay: uint, ;; Delay in blocks before triggering
    exit-delay: uint, ;; Delay in blocks for exiting
    threat-level: uint,
    last-event: uint,
    monitoring-enabled: bool,
    recording-enabled: bool
  }
)

;; Security alerts and incident management
(define-map security-alerts
  { alert-id: uint }
  {
    home-id: principal,
    device-id: uint,
    zone-id: uint,
    alert-type: (string-ascii 16),
    threat-level: uint,
    timestamp: uint,
    description: (string-utf8 256),
    location: (string-ascii 32),
    alert-status: (string-ascii 16), ;; "active", "acknowledged", "resolved", "false-alarm"
    response-time: uint,
    responder-id: (optional principal),
    resolution-notes: (optional (string-utf8 512)),
    evidence-hash: (optional (string-ascii 64)), ;; Hash of video/photo evidence
    escalated: bool,
    authorities-notified: bool
  }
)

;; User access control and permissions
(define-map access-permissions
  { user-id: principal, home-id: principal }
  {
    permission-level: (string-ascii 16), ;; "owner", "admin", "user", "guest"
    granted-by: principal,
    granted-date: uint,
    expiry-date: uint,
    access-zones: (list 10 uint), ;; Zones this user can access
    can-arm-disarm: bool,
    can-view-alerts: bool,
    can-modify-settings: bool,
    temporary-access: bool,
    access-code: (optional (string-ascii 8)),
    last-access: uint,
    access-count: uint
  }
)

;; Security event logs and audit trail
(define-map security-events
  { event-id: uint }
  {
    home-id: principal,
    user-id: principal,
    event-type: (string-ascii 16), ;; "arm", "disarm", "bypass", "alert", "maintenance"
    timestamp: uint,
    device-id: (optional uint),
    zone-id: (optional uint),
    event-data: (string-utf8 256),
    success: bool,
    ip-address: (optional (string-ascii 15)),
    user-agent: (optional (string-ascii 64)),
    geolocation: (optional (string-ascii 32))
  }
)

;; Threat intelligence and pattern recognition
(define-map threat-patterns
  { pattern-id: uint }
  {
    pattern-name: (string-ascii 32),
    threat-indicators: (list 5 (string-ascii 32)),
    risk-score: uint, ;; Risk score 0-100
    detection-algorithm: (string-ascii 32),
    false-positive-rate: uint, ;; False positive percentage
    active: bool,
    last-updated: uint,
    detection-count: uint,
    effectiveness-rating: uint
  }
)

;; Register a new home security system
(define-public (register-security-system
    (home-id principal)
    (system-name (string-ascii 64))
    (monitoring-plan (string-ascii 16))
    (emergency-contacts (list 3 (string-ascii 20)))
    (professional-monitoring bool)
  )
  (begin
    ;; Validate that the caller is registering themselves
    (asserts! (is-eq tx-sender home-id) ERR-UNAUTHORIZED)
    
    ;; Validate required fields
    (asserts! (> (len system-name) u0) ERR-INVALID-SECURITY-DATA)
    (asserts! (> (len emergency-contacts) u0) ERR-INVALID-SECURITY-DATA)
    
    ;; Create security system profile
    (map-set security-systems
      { home-id: home-id }
      {
        registration-date: stacks-block-height,
        system-name: system-name,
        monitoring-plan: monitoring-plan,
        current-mode: MODE-DISARMED,
        total-devices: u0,
        active-zones: u0,
        last-armed: u0,
        last-disarmed: stacks-block-height,
        system-status: "online",
        threat-level: THREAT-LEVEL-LOW,
        failed-access-attempts: u0,
        emergency-contacts: emergency-contacts,
        professional-monitoring: professional-monitoring,
        backup-power: false,
        cellular-backup: false,
        last-maintenance: stacks-block-height
      }
    )
    
    ;; Grant owner permissions
    (map-set access-permissions
      { user-id: home-id, home-id: home-id }
      {
        permission-level: "owner",
        granted-by: home-id,
        granted-date: stacks-block-height,
        expiry-date: u0, ;; No expiry for owner
        access-zones: (list),
        can-arm-disarm: true,
        can-view-alerts: true,
        can-modify-settings: true,
        temporary-access: false,
        access-code: none,
        last-access: stacks-block-height,
        access-count: u0
      }
    )
    
    ;; Update system statistics
    (var-set total-homes (+ (var-get total-homes) u1))
    
    (ok home-id)
  )
)

;; Add a security device to the system
(define-public (add-security-device
    (device-id uint)
    (device-name (string-ascii 32))
    (device-type (string-ascii 16))
    (zone-id uint)
    (location (string-ascii 32))
    (sensitivity-level uint)
  )
  (let (
    (system-profile (unwrap! (map-get? security-systems { home-id: tx-sender }) ERR-UNAUTHORIZED))
    (user-permissions (unwrap! (map-get? access-permissions { user-id: tx-sender, home-id: tx-sender }) ERR-INSUFFICIENT-PERMISSIONS))
  )
    ;; Check user permissions
    (asserts! (get can-modify-settings user-permissions) ERR-INSUFFICIENT-PERMISSIONS)
    
    ;; Validate device limits
    (asserts! (< (get total-devices system-profile) MAX-SECURITY-DEVICES) ERR-INVALID-SECURITY-DATA)
    
    ;; Validate device parameters
    (asserts! (> (len device-name) u0) ERR-INVALID-SECURITY-DATA)
    (asserts! (and (>= sensitivity-level u1) (<= sensitivity-level u10)) ERR-INVALID-SECURITY-DATA)
    
    ;; Create device profile
    (map-set security-devices
      { device-id: device-id }
      {
        home-id: tx-sender,
        device-name: device-name,
        device-type: device-type,
        zone-id: zone-id,
        location: location,
        installation-date: stacks-block-height,
        battery-level: u100,
        signal-strength: u100,
        device-status: "active",
        sensitivity-level: sensitivity-level,
        last-triggered: u0,
        trigger-count: u0,
        firmware-version: "v1.0.0",
        encryption-enabled: true,
        tamper-detection: true,
        last-heartbeat: stacks-block-height
      }
    )
    
    ;; Update system device count
    (map-set security-systems
      { home-id: tx-sender }
      (merge system-profile {
        total-devices: (+ (get total-devices system-profile) u1)
      })
    )
    
    ;; Update system statistics
    (var-set total-security-devices (+ (var-get total-security-devices) u1))
    
    ;; Log device installation event
    (log-security-event
      (+ (var-get total-security-devices) u1000) ;; Generate unique event ID
      "device-install"
      (some device-id)
      (some zone-id)
      u"Security device installed and activated"
      true
    )
    
    (ok device-id)
  )
)

;; Create or update security zone configuration
(define-public (configure-security-zone
    (zone-id uint)
    (zone-name (string-ascii 32))
    (zone-type (string-ascii 16))
    (entry-delay uint)
    (exit-delay uint)
    (monitoring-enabled bool)
  )
  (let (
    (system-profile (unwrap! (map-get? security-systems { home-id: tx-sender }) ERR-UNAUTHORIZED))
    (user-permissions (unwrap! (map-get? access-permissions { user-id: tx-sender, home-id: tx-sender }) ERR-INSUFFICIENT-PERMISSIONS))
  )
    ;; Check user permissions
    (asserts! (get can-modify-settings user-permissions) ERR-INSUFFICIENT-PERMISSIONS)
    
    ;; Validate zone parameters
    (asserts! (> (len zone-name) u0) ERR-INVALID-SECURITY-DATA)
    (asserts! (<= entry-delay u144) ERR-INVALID-SECURITY-DATA) ;; Max 1 day delay
    (asserts! (<= exit-delay u144) ERR-INVALID-SECURITY-DATA)
    
    ;; Create or update zone configuration
    (map-set security-zones
      { zone-id: zone-id }
      {
        home-id: tx-sender,
        zone-name: zone-name,
        zone-type: zone-type,
        device-count: u0,
        armed-status: false,
        bypass-enabled: false,
        entry-delay: entry-delay,
        exit-delay: exit-delay,
        threat-level: THREAT-LEVEL-LOW,
        last-event: stacks-block-height,
        monitoring-enabled: monitoring-enabled,
        recording-enabled: true
      }
    )
    
    (ok zone-id)
  )
)

;; Arm or disarm the security system
(define-public (set-system-mode
    (mode (string-ascii 16))
    (access-code (optional (string-ascii 8)))
  )
  (let (
    (system-profile (unwrap! (map-get? security-systems { home-id: tx-sender }) ERR-UNAUTHORIZED))
    (user-permissions (unwrap! (map-get? access-permissions { user-id: tx-sender, home-id: tx-sender }) ERR-INSUFFICIENT-PERMISSIONS))
  )
    ;; Check user permissions
    (asserts! (get can-arm-disarm user-permissions) ERR-INSUFFICIENT-PERMISSIONS)
    
    ;; Validate access code if provided
    (match access-code
      code (asserts! (validate-access-code tx-sender code) ERR-ACCESS-DENIED)
      true ;; No access code required for owner
    )
    
    ;; Update system mode
    (map-set security-systems
      { home-id: tx-sender }
      (merge system-profile {
        current-mode: mode,
        last-armed: (if (is-eq mode MODE-DISARMED) (get last-armed system-profile) stacks-block-height),
        last-disarmed: (if (is-eq mode MODE-DISARMED) stacks-block-height (get last-disarmed system-profile)),
        failed-access-attempts: u0 ;; Reset failed attempts on successful mode change
      })
    )
    
    ;; Log system mode change event
    (log-security-event
      (+ stacks-block-height u2000) ;; Generate unique event ID
      (if (is-eq mode MODE-DISARMED) "disarm" "arm")
      none
      none
      u"Security system mode changed"
      true
    )
    
    (ok mode)
  )
)

;; Trigger security alert
(define-public (trigger-security-alert
    (alert-id uint)
    (device-id uint)
    (alert-type (string-ascii 16))
    (threat-level uint)
    (description (string-utf8 256))
  )
  (let (
    (device-info (unwrap! (map-get? security-devices { device-id: device-id }) ERR-DEVICE-NOT-FOUND))
    (system-profile (unwrap! (map-get? security-systems { home-id: (get home-id device-info) }) ERR-UNAUTHORIZED))
  )
    ;; Validate threat level
    (asserts! (and (>= threat-level THREAT-LEVEL-LOW) (<= threat-level THREAT-LEVEL-EMERGENCY)) ERR-THREAT-LEVEL-INVALID)
    
    ;; Check if device is active
    (asserts! (is-eq (get device-status device-info) "active") ERR-DEVICE-OFFLINE)
    
    ;; Create security alert
    (map-set security-alerts
      { alert-id: alert-id }
      {
        home-id: (get home-id device-info),
        device-id: device-id,
        zone-id: (get zone-id device-info),
        alert-type: alert-type,
        threat-level: threat-level,
        timestamp: stacks-block-height,
        description: description,
        location: (get location device-info),
        alert-status: "active",
        response-time: u0,
        responder-id: none,
        resolution-notes: none,
        evidence-hash: none,
        escalated: (>= threat-level HIGH-THREAT-THRESHOLD),
        authorities-notified: false
      }
    )
    
    ;; Update device trigger count
    (map-set security-devices
      { device-id: device-id }
      (merge device-info {
        last-triggered: stacks-block-height,
        trigger-count: (+ (get trigger-count device-info) u1)
      })
    )
    
    ;; Update system threat level if necessary
    (if (> threat-level (get threat-level system-profile))
      (map-set security-systems
        { home-id: (get home-id device-info) }
        (merge system-profile {
          threat-level: threat-level
        })
      )
      true
    )
    
    ;; Update active alerts count
    (var-set active-alerts (+ (var-get active-alerts) u1))
    
    ;; Auto-escalate critical threats
    (if (>= threat-level THREAT-LEVEL-CRITICAL)
      (escalate-to-authorities alert-id)
      (ok alert-id)
    )
  )
)

;; Read-only functions for data access
(define-read-only (get-security-system (home-id principal))
  (map-get? security-systems { home-id: home-id })
)

(define-read-only (get-security-device (device-id uint))
  (map-get? security-devices { device-id: device-id })
)

(define-read-only (get-security-zone (zone-id uint))
  (map-get? security-zones { zone-id: zone-id })
)

(define-read-only (get-security-alert (alert-id uint))
  (map-get? security-alerts { alert-id: alert-id })
)

(define-read-only (get-user-permissions (user-id principal) (home-id principal))
  (map-get? access-permissions { user-id: user-id, home-id: home-id })
)

(define-read-only (get-system-status)
  {
    total-homes: (var-get total-homes),
    total-security-devices: (var-get total-security-devices),
    active-alerts: (var-get active-alerts),
    system-threat-level: (var-get system-threat-level)
  }
)

;; Check if home security system is armed
(define-read-only (is-system-armed (home-id principal))
  (match (map-get? security-systems { home-id: home-id })
    system (not (is-eq (get current-mode system) MODE-DISARMED))
    false
  )
)

;; Private helper functions
(define-private (validate-access-code (user-id principal) (code (string-ascii 8)))
  ;; Simplified access code validation - in real implementation would check against stored codes
  (> (len code) u3)
)

(define-private (log-security-event
    (event-id uint)
    (event-type (string-ascii 16))
    (device-id (optional uint))
    (zone-id (optional uint))
    (event-data (string-utf8 256))
    (success bool)
  )
  (map-set security-events
    { event-id: event-id }
    {
      home-id: tx-sender,
      user-id: tx-sender,
      event-type: event-type,
      timestamp: stacks-block-height,
      device-id: device-id,
      zone-id: zone-id,
      event-data: event-data,
      success: success,
      ip-address: none,
      user-agent: none,
      geolocation: none
    }
  )
)

(define-private (escalate-to-authorities (alert-id uint))
  (let (
    (alert-info (unwrap-panic (map-get? security-alerts { alert-id: alert-id })))
  )
    ;; Mark alert as escalated and authorities notified
    (map-set security-alerts
      { alert-id: alert-id }
      (merge alert-info {
        escalated: true,
        authorities-notified: true
      })
    )
    (ok alert-id)
  )
)

;; System administration functions (owner only)
(define-public (update-system-threat-level (new-level uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (asserts! (and (>= new-level THREAT-LEVEL-LOW) (<= new-level THREAT-LEVEL-EMERGENCY)) ERR-THREAT-LEVEL-INVALID)
    (var-set system-threat-level new-level)
    (ok new-level)
  )
)

(define-public (set-emergency-responders (responder-principal principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (var-set emergency-responders responder-principal)
    (ok responder-principal)
  )
)
