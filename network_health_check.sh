#!/bin/bash
 
# ============================================================
#  network_health_check.sh
#  Junior DevOps Assignment – Server Network Health Report
# ============================================================
 
REPORT_FILE="network_report.txt"
 
# ---------- helper: print to screen AND file ----------
log() {
    echo "$1" | tee -a "$REPORT_FILE"
}
 
# Clear / create a fresh report file
> "$REPORT_FILE"
 
log "============================================================"
log "          NETWORK HEALTH CHECK REPORT"
log "============================================================"
log ""
 
# ------------------------------------------------------------
# 1. SERVER INFORMATION
# ------------------------------------------------------------
log "------------------------------------------------------------"
log " 1. SERVER INFORMATION"
log "------------------------------------------------------------"
log "Hostname     : $(hostname)"
log "Current User : $(whoami)"
log "Date & Time  : $(date)"
log ""
 
# ------------------------------------------------------------
# 2. NETWORK INFORMATION
# ------------------------------------------------------------
log "------------------------------------------------------------"
log " 2. NETWORK INFORMATION"
log "------------------------------------------------------------"
 
# IP Address – works on Linux; falls back gracefully
IP_ADDR=$(hostname -I 2>/dev/null | awk '{print $1}')
[ -z "$IP_ADDR" ] && IP_ADDR=$(ip addr show 2>/dev/null \
    | grep 'inet ' | grep -v '127.0.0.1' | awk '{print $2}' | cut -d/ -f1 | head -1)
log "IP Address       : ${IP_ADDR:-N/A}"
 
# Default Gateway
GATEWAY=$(ip route 2>/dev/null | grep default | awk '{print $3}' | head -1)
log "Default Gateway  : ${GATEWAY:-N/A}"
 
# DNS Server (first nameserver in resolv.conf)
DNS=$(grep '^nameserver' /etc/resolv.conf 2>/dev/null | awk '{print $2}' | head -1)
log "DNS Server       : ${DNS:-N/A}"
log ""
 
# ------------------------------------------------------------
# 3. INTERNET CONNECTIVITY  (ping 8.8.8.8)
# ------------------------------------------------------------
log "------------------------------------------------------------"
log " 3. INTERNET CONNECTIVITY"
log "------------------------------------------------------------"
if ping -c 1 -W 3 8.8.8.8 > /dev/null 2>&1; then
    log "Internet Connectivity: UP"
else
    log "Internet Connectivity: DOWN"
fi
log ""
 
# ------------------------------------------------------------
# 4. DNS RESOLUTION  (resolve google.com)
# ------------------------------------------------------------
log "------------------------------------------------------------"
log " 4. DNS RESOLUTION"
log "------------------------------------------------------------"
if nslookup google.com > /dev/null 2>&1 || \
   host google.com    > /dev/null 2>&1 || \
   dig google.com     > /dev/null 2>&1; then
    log "DNS Resolution: WORKING"
else
    log "DNS Resolution: FAILED"
fi
log ""
 
# ------------------------------------------------------------
# 5. WEBSITE AVAILABILITY
# ------------------------------------------------------------
log "------------------------------------------------------------"
log " 5. WEBSITE AVAILABILITY"
log "------------------------------------------------------------"
 
WEBSITES="google.com github.com amazon.com"
 
for site in $WEBSITES; do
    # curl: silent, head-only, 5-second timeout, follow redirects
    if curl -s --head --max-time 5 "https://$site" > /dev/null 2>&1; then
        log "$site : UP"
    else
        log "$site : DOWN"
    fi
done
log ""
 
# ------------------------------------------------------------
# 6. REPORT SAVED
# ------------------------------------------------------------
log "============================================================"
log " Report saved to: $REPORT_FILE"
log " Generated on   : $(date)"
log "============================================================"
 
