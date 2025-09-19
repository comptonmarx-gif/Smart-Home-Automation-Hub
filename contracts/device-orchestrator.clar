;; Device Orchestrator Smart Contract
;; Coordinate and manage all connected IoT devices with automated workflows

;; Constants for error handling and system parameters
(define-constant ERR-UNAUTHORIZED (err u300))
(define-constant ERR-DEVICE-NOT-FOUND (err u301))
(define-constant ERR-INVALID-DEVICE-DATA (err u302))
(define-constant ERR-WORKFLOW-NOT-FOUND (err u303))
(define-constant ERR-DEVICE-OFFLINE (err u304))
(define-constant ERR-INCOMPATIBLE-PROTOCOL (err u305))
(define-constant ERR-DEVICE-LIMIT-EXCEEDED (err u306))
(define-constant ERR-AUTOMATION-CONFLICT (err u307))
(define-constant ERR-INVALID-TRIGGER (err u308))
(define-constant ERR-SCENE-NOT-FOUND (err u309))

;; System configuration constants
(define-constant MAX-DEVICES-PER-HUB u200)
(define-constant MAX-WORKFLOWS-PER-HOME u50)
(define-constant MAX-SCENES-PER-HOME u20)
(define-constant DEVICE-TIMEOUT-BLOCKS u72) ;; 12 hours timeout
(define-constant HEARTBEAT-INTERVAL u36) ;; 6 hours heartbeat interval
(define-constant FIRMWARE-UPDATE-WINDOW u144) ;; 1 day update window
(define-constant MAX-RETRY-ATTEMPTS u3)
(define-constant PERFORMANCE-MONITORING-INTERVAL u12) ;; 2 hours
(define-constant MESH-NETWORK-HOP-LIMIT u5)

;; Device categories and types
(define-constant CATEGORY-LIGHTING "lighting")
(define-constant CATEGORY-CLIMATE "climate")
(define-constant CATEGORY-SECURITY "security")
(define-constant CATEGORY-ENTERTAINMENT "entertainment")
(define-constant CATEGORY-APPLIANCE "appliance")
(define-constant CATEGORY-SENSOR "sensor")
(define-constant CATEGORY-HEALTH "health")

;; Communication protocols
(define-constant PROTOCOL-ZIGBEE "zigbee")
(define-constant PROTOCOL-ZWAVE "zwave")
(define-constant PROTOCOL-WIFI "wifi")
(define-constant PROTOCOL-BLUETOOTH "bluetooth")
(define-constant PROTOCOL-THREAD "thread")
(define-constant PROTOCOL-MATTER "matter")

;; Device states and statuses
(define-constant STATUS-ONLINE "online")
(define-constant STATUS-OFFLINE "offline")
(define-constant STATUS-UPDATING "updating")
(define-constant STATUS-ERROR "error")
(define-constant STATUS-MAINTENANCE "maintenance")

;; Automation trigger types
(define-constant TRIGGER-TIME "time")
(define-constant TRIGGER-DEVICE-STATE "device-state")
(define-constant TRIGGER-SENSOR "sensor")
(define-constant TRIGGER-GEOFENCE "geofence")
(define-constant TRIGGER-WEATHER "weather")
(define-constant TRIGGER-MANUAL "manual")

;; Data variables for system management
(define-data-var contract-owner principal tx-sender)
(define-data-var total-hubs uint u0)
(define-data-var total-devices uint u0)
(define-data-var active-workflows uint u0)
(define-data-var network-health-score uint u100) ;; 0-100 network health
(define-data-var last-system-maintenance uint u0)
(define-data-var device-discovery-enabled bool true)

;; Smart home hub profiles and management
(define-map smart-hubs
  { hub-id: principal }
  {
    registration-date: uint,
    hub-name: (string-ascii 64),
    location: (string-ascii 32),
    firmware-version: (string-ascii 16),
    supported-protocols: (list 6 (string-ascii 16)),
    total-devices: uint,
    active-devices: uint,
    network-topology: (string-ascii 16), ;; "star", "mesh", "hybrid"
    mesh-coordinator: bool,
    backup-hub: (optional principal),
    last-heartbeat: uint,
    cpu-usage: uint, ;; Percentage 0-100
    memory-usage: uint, ;; Percentage 0-100
    storage-used: uint, ;; Percentage 0-100
    uptime: uint, ;; Blocks since last restart
    error-count: uint
  }
)

;; Connected IoT devices registry
(define-map iot-devices
  { device-id: uint }
  {
    hub-id: principal,
    device-name: (string-ascii 32),
    device-category: (string-ascii 16),
    device-type: (string-ascii 32),
    manufacturer: (string-ascii 32),
    model-number: (string-ascii 32),
    serial-number: (string-ascii 32),
    firmware-version: (string-ascii 16),
    communication-protocol: (string-ascii 16),
    network-address: (string-ascii 32), ;; IP, MAC, or mesh address
    installation-location: (string-ascii 32),
    device-status: (string-ascii 16),
    last-seen: uint,
    signal-strength: uint, ;; dBm or percentage
    battery-level: (optional uint), ;; Battery percentage if applicable
    power-consumption: uint, ;; Watts
    data-usage: uint, ;; Data usage in KB
    error-count: uint,
    maintenance-schedule: (optional uint),
    encryption-level: (string-ascii 16) ;; "none", "basic", "advanced"
  }
)

;; Device capabilities and feature sets
(define-map device-capabilities
  { device-id: uint }
  {
    supported-commands: (list 20 (string-ascii 32)),
    readable-attributes: (list 15 (string-ascii 32)),
    writable-attributes: (list 15 (string-ascii 32)),
    supported-scenes: (list 10 (string-ascii 32)),
    automation-triggers: (list 8 (string-ascii 32)),
    update-frequency: uint, ;; Seconds between updates
    response-time: uint, ;; Average response time in milliseconds
    reliability-score: uint, ;; 0-100 reliability rating
    interoperability: (list 5 (string-ascii 16)), ;; Compatible protocols
    security-features: (list 5 (string-ascii 32))
  }
)

;; Automated workflows and rules engine
(define-map automation-workflows
  { workflow-id: uint }
  {
    hub-id: principal,
    workflow-name: (string-ascii 32),
    description: (string-utf8 256),
    trigger-type: (string-ascii 16),
    trigger-conditions: (list 5 (string-ascii 64)), ;; Condition expressions
    target-devices: (list 10 uint), ;; Devices affected by this workflow
    actions: (list 10 (string-ascii 64)), ;; Actions to perform
    execution-order: (list 10 uint), ;; Order of action execution
    delay-between-actions: uint, ;; Delay in blocks between actions
    active: bool,
    execution-count: uint,
    last-executed: uint,
    success-rate: uint, ;; Percentage of successful executions
    created-date: uint,
    priority-level: uint ;; 1-5 priority scale
  }
)

;; Scene configurations and presets
(define-map device-scenes
  { scene-id: uint }
  {
    hub-id: principal,
    scene-name: (string-ascii 32),
    description: (string-utf8 128),
    device-states: (list 20 (string-ascii 64)), ;; Device ID:State pairs
    activation-method: (string-ascii 16), ;; "manual", "scheduled", "triggered"
    schedule: (optional uint), ;; Block height for scheduled activation
    transition-time: uint, ;; Time to transition to scene in seconds
    fade-in-duration: uint, ;; Fade-in time for lighting scenes
    created-date: uint,
    last-activated: uint,
    activation-count: uint,
    favorite: bool
  }
)

;; Device performance and health monitoring
(define-map device-health
  { device-id: uint }
  {
    last-health-check: uint,
    response-time-avg: uint, ;; Average response time in ms
    uptime-percentage: uint, ;; Uptime as percentage
    error-rate: uint, ;; Errors per 1000 operations
    bandwidth-usage: uint, ;; KB per hour
    temperature: (optional int), ;; Device temperature in Celsius
    diagnostic-codes: (list 5 (string-ascii 8)), ;; Error/status codes
    performance-score: uint, ;; 0-100 performance rating
    recommended-action: (optional (string-ascii 32)), ;; "reboot", "update", "replace"
    next-maintenance: uint ;; Block height for next maintenance
  }
)

;; Network topology and mesh coordination
(define-map network-topology
  { hub-id: principal }
  {
    topology-type: (string-ascii 16),
    coordinator-device: (optional uint),
    mesh-routes: (list 50 (string-ascii 32)), ;; Device routing paths
    network-key: (string-ascii 32), ;; Encrypted network key
    channel: uint, ;; Communication channel
    pan-id: (string-ascii 8), ;; Personal Area Network ID
    signal-map: (list 20 uint), ;; Signal strength mapping
    interference-level: uint, ;; 0-100 interference measurement
    bandwidth-utilization: uint, ;; Percentage of bandwidth used
    hop-count-avg: uint, ;; Average hops for mesh communication
    last-optimization: uint
  }
)

;; Device interaction logs and analytics
(define-map device-interactions
  { interaction-id: uint }
  {
    hub-id: principal,
    device-id: uint,
    interaction-type: (string-ascii 16), ;; "command", "query", "update", "alert"
    timestamp: uint,
    command: (string-ascii 32),
    parameters: (string-utf8 128),
    response-code: uint,
    response-time: uint, ;; Milliseconds
    success: bool,
    error-message: (optional (string-utf8 256)),
    user-initiated: bool,
    automation-triggered: bool
  }
)

;; Register a new smart home hub
(define-public (register-smart-hub
    (hub-id principal)
    (hub-name (string-ascii 64))
    (location (string-ascii 32))
    (supported-protocols (list 6 (string-ascii 16)))
    (hub-network-topology (string-ascii 16))
  )
  (begin
    ;; Validate that the caller is registering themselves
    (asserts! (is-eq tx-sender hub-id) ERR-UNAUTHORIZED)
    
    ;; Validate required fields
    (asserts! (> (len hub-name) u0) ERR-INVALID-DEVICE-DATA)
    (asserts! (> (len supported-protocols) u0) ERR-INVALID-DEVICE-DATA)
    
    ;; Create smart hub profile
    (map-set smart-hubs
      { hub-id: hub-id }
      {
        registration-date: stacks-block-height,
        hub-name: hub-name,
        location: location,
        firmware-version: "v2.0.0",
        supported-protocols: supported-protocols,
        total-devices: u0,
        active-devices: u0,
        network-topology: hub-network-topology,
        mesh-coordinator: (is-eq hub-network-topology "mesh"),
        backup-hub: none,
        last-heartbeat: stacks-block-height,
        cpu-usage: u25,
        memory-usage: u30,
        storage-used: u15,
        uptime: u0,
        error-count: u0
      }
    )
    
    ;; Initialize network topology
    (map-set network-topology
      { hub-id: hub-id }
      {
        topology-type: hub-network-topology,
        coordinator-device: none,
        mesh-routes: (list),
        network-key: "encrypted-key-placeholder",
        channel: u11, ;; Default Zigbee channel
        pan-id: "0x1234",
        signal-map: (list),
        interference-level: u10,
        bandwidth-utilization: u0,
        hop-count-avg: u1,
        last-optimization: stacks-block-height
      }
    )
    
    ;; Update system statistics
    (var-set total-hubs (+ (var-get total-hubs) u1))
    
    (ok hub-id)
  )
)

;; Add a new IoT device to the network
(define-public (add-iot-device
    (device-id uint)
    (device-name (string-ascii 32))
    (device-category (string-ascii 16))
    (device-type (string-ascii 32))
    (manufacturer (string-ascii 32))
    (model-number (string-ascii 32))
    (communication-protocol (string-ascii 16))
    (installation-location (string-ascii 32))
  )
  (let (
    (hub-profile (unwrap! (map-get? smart-hubs { hub-id: tx-sender }) ERR-UNAUTHORIZED))
  )
    ;; Check device limits
    (asserts! (< (get total-devices hub-profile) MAX-DEVICES-PER-HUB) ERR-DEVICE-LIMIT-EXCEEDED)
    
    ;; Validate protocol compatibility
    (asserts! (is-some (index-of? (get supported-protocols hub-profile) communication-protocol)) ERR-INCOMPATIBLE-PROTOCOL)
    
    ;; Create device profile
    (map-set iot-devices
      { device-id: device-id }
      {
        hub-id: tx-sender,
        device-name: device-name,
        device-category: device-category,
        device-type: device-type,
        manufacturer: manufacturer,
        model-number: model-number,
        serial-number: "auto-generated",
        firmware-version: "v1.0.0",
        communication-protocol: communication-protocol,
        network-address: "auto-assigned",
        installation-location: installation-location,
        device-status: STATUS-ONLINE,
        last-seen: stacks-block-height,
        signal-strength: u85,
        battery-level: (if (or (is-eq device-category CATEGORY-SENSOR)
                               (is-eq communication-protocol PROTOCOL-ZIGBEE))
                         (some u100)
                         none),
        power-consumption: u5, ;; Default 5W
        data-usage: u0,
        error-count: u0,
        maintenance-schedule: none,
        encryption-level: "advanced"
      }
    )
    
    ;; Initialize device capabilities
    (map-set device-capabilities
      { device-id: device-id }
      {
        supported-commands: (list "on" "off" "status" "reset"),
        readable-attributes: (list "power" "status" "battery" "signal"),
        writable-attributes: (list "power" "brightness" "color"),
        supported-scenes: (list "morning" "evening" "away" "sleep"),
        automation-triggers: (list "state-change" "timer" "sensor"),
        update-frequency: u60, ;; 1 minute updates
        response-time: u200, ;; 200ms average response
        reliability-score: u95,
        interoperability: (list communication-protocol),
        security-features: (list "encryption" "authentication" "secure-pairing")
      }
    )
    
    ;; Initialize device health monitoring
    (map-set device-health
      { device-id: device-id }
      {
        last-health-check: stacks-block-height,
        response-time-avg: u200,
        uptime-percentage: u100,
        error-rate: u0,
        bandwidth-usage: u10,
        temperature: none,
        diagnostic-codes: (list),
        performance-score: u100,
        recommended-action: none,
        next-maintenance: (+ stacks-block-height u26280) ;; 6 months
      }
    )
    
    ;; Update hub device count
    (map-set smart-hubs
      { hub-id: tx-sender }
      (merge hub-profile {
        total-devices: (+ (get total-devices hub-profile) u1),
        active-devices: (+ (get active-devices hub-profile) u1)
      })
    )
    
    ;; Update system statistics
    (var-set total-devices (+ (var-get total-devices) u1))
    
    (ok device-id)
  )
)

;; Create automated workflow
(define-public (create-automation-workflow
    (workflow-id uint)
    (workflow-name (string-ascii 32))
    (description (string-utf8 256))
    (trigger-type (string-ascii 16))
    (trigger-conditions (list 5 (string-ascii 64)))
    (target-devices (list 10 uint))
    (actions (list 10 (string-ascii 64)))
    (priority-level uint)
  )
  (let (
    (hub-profile (unwrap! (map-get? smart-hubs { hub-id: tx-sender }) ERR-UNAUTHORIZED))
  )
    ;; Validate workflow parameters
    (asserts! (> (len workflow-name) u0) ERR-INVALID-DEVICE-DATA)
    (asserts! (> (len trigger-conditions) u0) ERR-INVALID-TRIGGER)
    (asserts! (> (len target-devices) u0) ERR-INVALID-DEVICE-DATA)
    (asserts! (and (>= priority-level u1) (<= priority-level u5)) ERR-INVALID-DEVICE-DATA)
    
    ;; Validate all target devices exist and belong to this hub
    (asserts! (validate-device-ownership tx-sender target-devices) ERR-DEVICE-NOT-FOUND)
    
    ;; Create automation workflow
    (map-set automation-workflows
      { workflow-id: workflow-id }
      {
        hub-id: tx-sender,
        workflow-name: workflow-name,
        description: description,
        trigger-type: trigger-type,
        trigger-conditions: trigger-conditions,
        target-devices: target-devices,
        actions: actions,
        execution-order: (generate-execution-sequence (len actions)),
        delay-between-actions: u5, ;; 5 second default delay
        active: true,
        execution-count: u0,
        last-executed: u0,
        success-rate: u100,
        created-date: stacks-block-height,
        priority-level: priority-level
      }
    )
    
    ;; Update active workflows count
    (var-set active-workflows (+ (var-get active-workflows) u1))
    
    (ok workflow-id)
  )
)

;; Execute device command with orchestration
(define-public (execute-device-command
    (device-id uint)
    (command (string-ascii 32))
    (parameters (string-utf8 128))
  )
  (let (
    (device-info (unwrap! (map-get? iot-devices { device-id: device-id }) ERR-DEVICE-NOT-FOUND))
    (device-caps (unwrap! (map-get? device-capabilities { device-id: device-id }) ERR-DEVICE-NOT-FOUND))
    (interaction-id (+ stacks-block-height device-id)) ;; Generate unique interaction ID
  )
    ;; Validate device ownership
    (asserts! (is-eq tx-sender (get hub-id device-info)) ERR-UNAUTHORIZED)
    
    ;; Check if device is online
    (asserts! (is-eq (get device-status device-info) STATUS-ONLINE) ERR-DEVICE-OFFLINE)
    
    ;; Validate command is supported
    (asserts! (is-some (index-of? (get supported-commands device-caps) command)) ERR-INVALID-DEVICE-DATA)
    
    ;; Log the interaction
    (map-set device-interactions
      { interaction-id: interaction-id }
      {
        hub-id: tx-sender,
        device-id: device-id,
        interaction-type: "command",
        timestamp: stacks-block-height,
        command: command,
        parameters: parameters,
        response-code: u200, ;; HTTP-like success code
        response-time: (get response-time device-caps),
        success: true,
        error-message: none,
        user-initiated: true,
        automation-triggered: false
      }
    )
    
    ;; Update device last seen timestamp
    (map-set iot-devices
      { device-id: device-id }
      (merge device-info {
        last-seen: stacks-block-height
      })
    )
    
    (ok interaction-id)
  )
)

;; Create and activate device scene
(define-public (create-device-scene
    (scene-id uint)
    (scene-name (string-ascii 32))
    (description (string-utf8 128))
    (device-states (list 20 (string-ascii 64)))
    (transition-time uint)
  )
  (let (
    (hub-profile (unwrap! (map-get? smart-hubs { hub-id: tx-sender }) ERR-UNAUTHORIZED))
  )
    ;; Validate scene parameters
    (asserts! (> (len scene-name) u0) ERR-INVALID-DEVICE-DATA)
    (asserts! (> (len device-states) u0) ERR-INVALID-DEVICE-DATA)
    (asserts! (<= transition-time u300) ERR-INVALID-DEVICE-DATA) ;; Max 5 minutes transition
    
    ;; Create device scene
    (map-set device-scenes
      { scene-id: scene-id }
      {
        hub-id: tx-sender,
        scene-name: scene-name,
        description: description,
        device-states: device-states,
        activation-method: "manual",
        schedule: none,
        transition-time: transition-time,
        fade-in-duration: u5, ;; 5 second fade-in for lighting
        created-date: stacks-block-height,
        last-activated: u0,
        activation-count: u0,
        favorite: false
      }
    )
    
    (ok scene-id)
  )
)

;; Execute workflow by ID
(define-public (execute-workflow (workflow-id uint))
  (let (
    (workflow (unwrap! (map-get? automation-workflows { workflow-id: workflow-id }) ERR-WORKFLOW-NOT-FOUND))
  )
    ;; Validate workflow ownership
    (asserts! (is-eq tx-sender (get hub-id workflow)) ERR-UNAUTHORIZED)
    
    ;; Check if workflow is active
    (asserts! (get active workflow) ERR-WORKFLOW-NOT-FOUND)
    
    ;; Update workflow execution statistics
    (map-set automation-workflows
      { workflow-id: workflow-id }
      (merge workflow {
        execution-count: (+ (get execution-count workflow) u1),
        last-executed: stacks-block-height
      })
    )
    
    (ok workflow-id)
  )
)

;; Read-only functions for data access
(define-read-only (get-hub-profile (hub-id principal))
  (map-get? smart-hubs { hub-id: hub-id })
)

(define-read-only (get-device-info (device-id uint))
  (map-get? iot-devices { device-id: device-id })
)

(define-read-only (get-device-capabilities (device-id uint))
  (map-get? device-capabilities { device-id: device-id })
)

(define-read-only (get-automation-workflow (workflow-id uint))
  (map-get? automation-workflows { workflow-id: workflow-id })
)

(define-read-only (get-device-scene (scene-id uint))
  (map-get? device-scenes { scene-id: scene-id })
)

(define-read-only (get-device-health (device-id uint))
  (map-get? device-health { device-id: device-id })
)

(define-read-only (get-network-topology (hub-id principal))
  (map-get? network-topology { hub-id: hub-id })
)

(define-read-only (get-system-statistics)
  {
    total-hubs: (var-get total-hubs),
    total-devices: (var-get total-devices),
    active-workflows: (var-get active-workflows),
    network-health-score: (var-get network-health-score)
  }
)

;; Check device connectivity status
(define-read-only (is-device-online (device-id uint))
  (match (map-get? iot-devices { device-id: device-id })
    device (and
             (is-eq (get device-status device) STATUS-ONLINE)
             (< (- stacks-block-height (get last-seen device)) DEVICE-TIMEOUT-BLOCKS)
           )
    false
  )
)

;; Private helper functions
(define-private (validate-device-ownership (hub-id principal) (device-ids (list 10 uint)))
  (fold check-device-owner device-ids true)
)

(define-private (check-device-owner (device-id uint) (acc bool))
  (if acc
    (match (map-get? iot-devices { device-id: device-id })
      device (is-eq (get hub-id device) tx-sender)
      false)
    false
  )
)

(define-private (generate-execution-sequence (count uint))
  (if (is-eq count u0)
    (list)
    (if (is-eq count u1)
      (list u1)
      (if (is-eq count u2)
        (list u1 u2)
        (if (is-eq count u3)
          (list u1 u2 u3)
          (if (is-eq count u4)
            (list u1 u2 u3 u4)
            (list u1 u2 u3 u4 u5) ;; Default sequence for up to 5 actions
          )
        )
      )
    )
  )
)

;; System administration functions (owner only)
(define-public (update-network-health-score (new-score uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (asserts! (<= new-score u100) ERR-INVALID-DEVICE-DATA)
    (var-set network-health-score new-score)
    (ok new-score)
  )
)

(define-public (toggle-device-discovery (enabled bool))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (var-set device-discovery-enabled enabled)
    (ok enabled)
  )
)
