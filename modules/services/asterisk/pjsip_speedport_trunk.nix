let
  trunkName = "speedport";
  sipDomain = "speedport.ip";
  # TODO del
  #authName = "nutzer-1@${sipDomain}";
in

''
; ============================================================
;  pjsip.conf  -  Asterisk + Speedport config
; ============================================================

; ----------------------
; Global UDP transport
; ----------------------
[transport-udp]
type = transport
protocol = udp
bind = 0.0.0.0

; ----------------------
; Templates for endpoint's, auth's, and AOR's
; ----------------------
[endpoint_internal](!)
type = endpoint
context = from-internal
disallow = all
allow = ulaw,alaw

[auth_userpass](!)
type = auth
auth_type = userpass

[aor_single_reg](!)
type = aor
max_contacts = 1

; ============================================================
; Speedport trunk
; ============================================================

; --- Authentication ---
[${trunkName}-auth]
type = auth
auth_type = userpass
; the line below set both:
;username = <e.g nutzer-14@speedport.ip>; auth_name from router
;password = <-4unstpkuAS>; auth_pass from router
#include /run/secrets/speedport_sip_credentials/auth

; --- Address of record (FIXED - added contact) ---
[${trunkName}-aor]
type = aor
max_contacts = 1
contact = sip:${sipDomain}          ; FIXED: Added contact for outbound calls

; --- Endpoint definition (FIXED - added from_user) ---
[${trunkName}]
type = endpoint
context = from-pstn                 ; incoming calls arrive here
disallow = all
allow = ulaw,alaw
outbound_auth = ${trunkName}-auth
aors = ${trunkName}-aor
transport = transport-udp
; the line below sets from_user to the sip username (e.g)
;from_user = **74; FIXED: Added from_user for proper caller ID
#include /run/secrets/speedport_sip_credentials/from_user

; --- Registration ---
[reg-${trunkName}]
type = registration
outbound_auth = ${trunkName}-auth
server_uri = sip:${sipDomain}
; below sets the client_uri ... eg
; client_uri = sip:nutzer-44@speedport.ip
#include /run/secrets/speedport_sip_credentials/client_uri
retry_interval = 60
forbidden_retry_interval = 300
transport = transport-udp


''
