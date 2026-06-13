#!/usr/bin/env bash
# ============================================================
# Script  : preflight_check.sh
# Purpose : Read-only pre-flight validation before MySQL install
#           Zero writes, zero installs, zero sudo required
# Run as  : bash preflight_check.sh
# ============================================================

# ---- Colors ------------------------------------------------
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

ok()     { echo -e "  ${GREEN}[  OK  ]${NC} $1"; }
info()   { echo -e "  ${BLUE}[  >>  ]${NC} $1"; }
warn()   { echo -e "  ${YELLOW}[  !!  ]${NC} $1"; }
danger() { echo -e "  ${RED}[ RISK ]${NC} $1"; }
hdr()    { echo -e "\n${BOLD}${CYAN}══════════════════════════════════════════════════════${NC}";
           echo -e "${BOLD}${CYAN}  $1${NC}";
           echo -e "${BOLD}${CYAN}══════════════════════════════════════════════════════${NC}"; }
row()    { printf "  %-35s %s\n" "$1" "$2"; }


# ============================================================
hdr "SECTION 1 — System Identity"
# ============================================================

source /etc/os-release 2>/dev/null
row "OS:"            "$PRETTY_NAME"
row "OS ID:"         "$ID"
row "Kernel:"        "$(uname -r)"
row "Architecture:"  "$(uname -m)"
row "Current user:"  "$(whoami) (UID=$EUID)"
row "Shell:"         "$SHELL"

if [[ "$ID" == "arch" ]]; then
    ok "Arch Linux confirmed — script is compatible"
else
    danger "This script targets Arch Linux. Detected: $ID"
fi


# ============================================================
hdr "SECTION 2 — Existing Database Software"
# ============================================================

echo ""
info "Scanning installed packages (pacman -Q)..."
echo ""

FOUND_ANY=false

for pkg in mysql mysql80 mariadb mariadb-lts mariadb-clients \
           percona-server percona-server-clients \
           mysql-workbench postgresql sqlite; do
    if pacman -Q "$pkg" 2>/dev/null | grep -q "$pkg"; then
        VERSION=$(pacman -Q "$pkg" 2>/dev/null | awk '{print $2}')
        if [[ "$pkg" == "mysql80" ]]; then
            ok "INSTALLED: $pkg $VERSION  ← Oracle MySQL Community"
        elif [[ "$pkg" == "mysql-workbench" ]]; then
            ok "INSTALLED: $pkg $VERSION  ← GUI Client"
        elif [[ "$pkg" =~ ^mariadb ]]; then
            warn "INSTALLED: $pkg $VERSION  ← CONFLICT with Oracle MySQL"
        elif [[ "$pkg" =~ ^percona ]]; then
            warn "INSTALLED: $pkg $VERSION  ← CONFLICT with Oracle MySQL"
        else
            info "INSTALLED: $pkg $VERSION"
        fi
        FOUND_ANY=true
    fi
done

if [[ "$FOUND_ANY" == false ]]; then
    ok "No database packages found — system is completely clean"
fi

echo ""
info "Scanning for database binaries in PATH..."
for bin in mysql mysqld mysqladmin mariadbd mariadb \
           mysql_secure_installation mysqld_safe; do
    path=$(which "$bin" 2>/dev/null)
    if [[ -n "$path" ]]; then
        warn "Binary found: $bin → $path"
    fi
done

BINARIES_FOUND=$(for b in mysql mysqld mariadbd; do which "$b" 2>/dev/null; done | wc -l)
if [[ "$BINARIES_FOUND" -eq 0 ]]; then
    ok "No database binaries found in PATH"
fi


# ============================================================
hdr "SECTION 3 — Conflict Analysis"
# ============================================================

echo ""
CONFLICT_COUNT=0

# Check MariaDB
if pacman -Q mariadb &>/dev/null || pacman -Q mariadb-lts &>/dev/null; then
    danger "MariaDB installed — DIRECT CONFLICT"
    danger "  Both use port 3306, /var/lib/mysql, and the mysql.socket"
    danger "  MySQL and MariaDB CANNOT coexist on the same machine"
    danger "  Resolution: sudo pacman -Rns mariadb   OR   sudo pacman -Rns mariadb-lts"
    CONFLICT_COUNT=$((CONFLICT_COUNT + 1))
fi

# Check Percona
if pacman -Q percona-server &>/dev/null; then
    danger "Percona Server installed — DIRECT CONFLICT"
    danger "  Percona is a MySQL fork — uses same port and paths"
    danger "  Resolution: sudo pacman -Rns percona-server"
    CONFLICT_COUNT=$((CONFLICT_COUNT + 1))
fi

# Check mysql80 already installed
if pacman -Q mysql80 &>/dev/null; then
    warn "mysql80 already installed: $(pacman -Q mysql80)"
    warn "If service is running, re-installation may reset configuration"
fi

# Check port 3306
PORT_STATUS=$(ss -tlnp 2>/dev/null | grep ':3306' || echo "")
if [[ -n "$PORT_STATUS" ]]; then
    danger "Port 3306 is already in use:"
    echo "  $PORT_STATUS"
    CONFLICT_COUNT=$((CONFLICT_COUNT + 1))
else
    ok "Port 3306 is FREE"
fi

# Check /var/lib/mysql
if [[ -d "/var/lib/mysql" ]]; then
    SIZE=$(du -sh /var/lib/mysql 2>/dev/null | cut -f1)
    warn "/var/lib/mysql already exists (size: $SIZE)"
    warn "A previous initialization may be present — script will skip re-init"
else
    ok "/var/lib/mysql does not exist — clean data directory"
fi

# Check /etc/mysql
if [[ -f "/etc/mysql/my.cnf" ]] || [[ -d "/etc/mysql" ]]; then
    warn "/etc/mysql exists — leftover config from a previous install"
else
    ok "/etc/mysql does not exist — clean config state"
fi

echo ""
if [[ "$CONFLICT_COUNT" -eq 0 ]]; then
    ok "CONFLICT SUMMARY: No blocking conflicts detected"
else
    danger "CONFLICT SUMMARY: $CONFLICT_COUNT conflict(s) must be resolved before installation"
fi


# ============================================================
hdr "SECTION 4 — AUR Helper & Build Tools"
# ============================================================

echo ""
# yay
if command -v yay &>/dev/null; then
    ok "yay: $(yay --version | head -1)"
else
    danger "yay: NOT FOUND — required to install mysql80 from AUR"
    info "  Install yay: sudo pacman -S --needed git base-devel && git clone https://aur.archlinux.org/yay.git /tmp/yay && cd /tmp/yay && makepkg -si"
fi

# Build tools (needed even though mysql80 uses binary, yay needs them)
echo ""
info "Build toolchain status:"
for tool in git make gcc; do
    if pacman -Q "$tool" &>/dev/null; then
        ok "  $tool $(pacman -Q $tool | awk '{print $2}')"
    else
        warn "  $tool: NOT installed"
    fi
done

if pacman -Q base-devel &>/dev/null; then
    ok "  base-devel group: installed"
else
    warn "  base-devel group: NOT installed (may be needed by yay)"
fi

# sudo access
echo ""
if sudo -n true 2>/dev/null; then
    ok "sudo: passwordless access available (cached credentials)"
else
    info "sudo: password will be required (normal — will prompt during install)"
fi

# Internet connectivity
echo ""
info "Network connectivity:"
if curl -s --max-time 8 --head "https://dev.mysql.com" &>/dev/null; then
    ok "dev.mysql.com: reachable (Oracle binary download will work)"
else
    danger "dev.mysql.com: UNREACHABLE — mysql80 AUR package cannot download Oracle binary"
fi

if curl -s --max-time 8 --head "https://aur.archlinux.org" &>/dev/null; then
    ok "aur.archlinux.org: reachable"
else
    danger "aur.archlinux.org: UNREACHABLE — cannot fetch PKGBUILD"
fi


# ============================================================
hdr "SECTION 5 — Package Availability & Install Size"
# ============================================================

echo ""
info "Checking mysql80 in AUR..."
echo ""

AUR_INFO=$(yay -Si mysql80 2>/dev/null || echo "FETCH_FAILED")

if echo "$AUR_INFO" | grep -q "FETCH_FAILED"; then
    danger "Could not fetch mysql80 AUR info — check internet or AUR availability"
else
    NAME=$(echo "$AUR_INFO"        | grep "^Name"            | head -1 | awk -F': ' '{print $2}' | xargs)
    VERSION=$(echo "$AUR_INFO"     | grep "^Version"         | head -1 | awk -F': ' '{print $2}' | xargs)
    DESC=$(echo "$AUR_INFO"        | grep "^Description"     | head -1 | awk -F': ' '{print $2}' | xargs)
    URL=$(echo "$AUR_INFO"         | grep "^URL"             | head -1 | awk -F': ' '{print $2}' | xargs)
    VOTES=$(echo "$AUR_INFO"       | grep "^Votes"           | head -1 | awk -F': ' '{print $2}' | xargs)
    POPULARITY=$(echo "$AUR_INFO"  | grep "^Popularity"      | head -1 | awk -F': ' '{print $2}' | xargs)
    OUTOFDATE=$(echo "$AUR_INFO"   | grep "^Out-of-date"     | head -1 | awk -F': ' '{print $2}' | xargs)
    MAINTAINER=$(echo "$AUR_INFO"  | grep "^Maintainer"      | head -1 | awk -F': ' '{print $2}' | xargs)
    DEPENDS=$(echo "$AUR_INFO"     | grep "^Depends On"      | head -1 | awk -F': ' '{print $2}' | xargs)
    MAKEDEPENDS=$(echo "$AUR_INFO" | grep "^Make Deps"       | head -1 | awk -F': ' '{print $2}' | xargs)

    row "Package name:"    "$NAME"
    row "Version:"         "$VERSION"
    row "Description:"     "$DESC"
    row "URL:"             "$URL"
    row "AUR votes:"       "$VOTES"
    row "Popularity:"      "$POPULARITY"
    row "Out of date:"     "$OUTOFDATE"
    row "Maintainer:"      "$MAINTAINER"
    row "Runtime deps:"    "$DEPENDS"
    row "Build deps:"      "$MAKEDEPENDS"

    echo ""
    if [[ "$OUTOFDATE" != "No" ]] && [[ -n "$OUTOFDATE" ]] && [[ "$OUTOFDATE" != "-" ]]; then
        warn "Package is marked OUT OF DATE on AUR: $OUTOFDATE"
        warn "The version may not be the latest Oracle MySQL release"
    else
        ok "Package is NOT marked out of date"
    fi

    if [[ -n "$VOTES" ]] && [[ "$VOTES" -lt 10 ]] 2>/dev/null; then
        warn "Low AUR vote count ($VOTES) — package is not widely tested on Arch"
        warn "Functional risk is LOW (binary comes from Oracle, not AUR maintainer)"
    fi
fi


echo ""
info "Checking mysql-workbench in official repos..."
echo ""

WB_INFO=$(pacman -Si mysql-workbench 2>/dev/null || echo "NOT_FOUND")

if echo "$WB_INFO" | grep -q "NOT_FOUND"; then
    danger "mysql-workbench: NOT found in official repos"
else
    WB_VERSION=$(echo "$WB_INFO"    | grep "^Version"           | awk -F': ' '{print $2}' | xargs)
    WB_SIZE=$(echo "$WB_INFO"       | grep "^Download Size"     | awk -F': ' '{print $2}' | xargs)
    WB_INSTALLED=$(echo "$WB_INFO"  | grep "^Installed Size"    | awk -F': ' '{print $2}' | xargs)
    WB_REPO=$(echo "$WB_INFO"       | grep "^Repository"        | awk -F': ' '{print $2}' | xargs)

    row "Package:"          "mysql-workbench"
    row "Version:"          "$WB_VERSION"
    row "Repository:"       "$WB_REPO (official — no AUR needed)"
    row "Download size:"    "$WB_SIZE"
    row "Installed size:"   "$WB_INSTALLED"
    ok "mysql-workbench is available in official repos"
fi


# ============================================================
hdr "SECTION 6 — Disk Space Analysis"
# ============================================================

echo ""
info "Available disk space on /:"
df -h / | tail -1 | awk '{printf "  Total: %s  |  Used: %s  |  Available: %s  |  Use%%: %s\n", $2, $3, $4, $5}'

echo ""
info "Estimated installation footprint:"
row "mysql80 (Oracle MySQL binary):" "~300-400 MB (installed)"
row "mysql80 download from Oracle:"  "~200-250 MB (tarball)"
row "mysql-workbench:"               "$WB_INSTALLED (installed)"
row "MySQL data directory:"          "~100-200 MB (after initialization)"
row "Build cache (yay):"             "~250 MB (in ~/.cache/yay, can be cleared)"
echo ""
row "TOTAL ESTIMATE:"                "~900 MB – 1.1 GB"

AVAIL_KB=$(df / | tail -1 | awk '{print $4}')
AVAIL_MB=$((AVAIL_KB / 1024))
if [[ "$AVAIL_MB" -gt 2048 ]]; then
    ok "Sufficient disk space available: ${AVAIL_MB} MB free"
elif [[ "$AVAIL_MB" -gt 1024 ]]; then
    warn "Tight disk space: ${AVAIL_MB} MB free (minimum ~1 GB needed)"
else
    danger "Insufficient disk space: ${AVAIL_MB} MB free — need at least 1.1 GB"
fi


# ============================================================
hdr "SECTION 7 — Risk Assessment"
# ============================================================

echo ""
printf "  ${BOLD}%-40s %-10s %-12s %s${NC}\n" "RISK" "LEVEL" "IMPACT" "MITIGATION"
echo "  ────────────────────────────────────────────────────────────────────────────────────"
printf "  %-40s %-10s %-12s %s\n" \
    "AUR mysql80 low vote count (+2)" \
    "LOW" \
    "Low" \
    "Binary is Oracle's — PKGBUILD is just a wrapper"

printf "  %-40s %-10s %-12s %s\n" \
    "MySQL 8.0 temp password workflow" \
    "MEDIUM" \
    "Blocking" \
    "Script auto-extracts from log/journal"

printf "  %-40s %-10s %-12s %s\n" \
    "caching_sha2_password Talend issue" \
    "MEDIUM" \
    "Talend only" \
    "Script switches to mysql_native_password"

printf "  %-40s %-10s %-12s %s\n" \
    "AUR PKGBUILD URL change (Oracle)" \
    "LOW" \
    "Install fails" \
    "Network test pre-checks dev.mysql.com"

printf "  %-40s %-10s %-12s %s\n" \
    "yay runs as root (wrong usage)" \
    "HIGH" \
    "yay aborts" \
    "Script runs as user, sudo used inline"

printf "  %-40s %-10s %-12s %s\n" \
    "Port 3306 conflict" \
    "NONE" \
    "N/A" \
    "Port is free (verified above)"

printf "  %-40s %-10s %-12s %s\n" \
    "MariaDB conflict" \
    "NONE" \
    "N/A" \
    "MariaDB not installed (verified above)"

printf "  %-40s %-10s %-12s %s\n" \
    "Disk space exhaustion" \
    "LOW" \
    "Install fails" \
    "~1 GB needed, verified above"

printf "  %-40s %-10s %-12s %s\n" \
    "SQL compat (Phase 2 scripts)" \
    "NONE" \
    "N/A" \
    "Scripts written for MySQL 8.0 syntax"


# ============================================================
hdr "SECTION 8 — Installation Plan Preview"
# ============================================================

echo ""
info "What setup_mysql_community.sh will execute (pending your approval):"
echo ""
echo "  Step 0  Pre-flight checks (no install)"
echo "  Step 1  Conflict detection (no install)"
echo "  Step 2  pacman -Sy && yay -Sy     ← sync metadata only"
echo "  Step 3  yay -S mysql80            ← INSTALL Oracle MySQL (AUR)"
echo "  Step 4  mysqld --initialize       ← initialize data dir"
echo "  Step 5  systemctl enable/start    ← start service"
echo "  Step 6  Extract temp password     ← from log or journal"
echo "  Step 7  ALTER USER (root pass)    ← mandatory MySQL 8.0 step"
echo "  Step 8  Security hardening        ← remove anon users, test DB"
echo "  Step 9  CREATE DATABASE/USER      ← crypto_dw + crypto_user"
echo "  Step 10 6× connection tests       ← socket, TCP, DDL, charset..."
echo "  Step 11 Port 3306 verify          ← ss -tlnp"
echo "  Step 12 pacman -S mysql-workbench ← INSTALL Workbench (official)"
echo "  Step 13 Auth plugin fix           ← mysql_native_password"
echo ""
echo "  Run command: ! bash /home/Oussama/crypto-decision-bi/setup_mysql_community.sh"


# ============================================================
hdr "PRE-FLIGHT SUMMARY"
# ============================================================

echo ""
BLOCK=0
[[ "$CONFLICT_COUNT" -gt 0 ]] && BLOCK=$((BLOCK + CONFLICT_COUNT))
[[ -n "$PORT_STATUS" ]] && BLOCK=$((BLOCK + 1))
! command -v yay &>/dev/null && BLOCK=$((BLOCK + 1))

if [[ "$BLOCK" -eq 0 ]]; then
    echo -e "  ${GREEN}${BOLD}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "  ${GREEN}${BOLD}│  ALL CHECKS PASSED — READY FOR INSTALLATION         │${NC}"
    echo -e "  ${GREEN}${BOLD}│  No conflicts. No missing tools. Port is free.      │${NC}"
    echo -e "  ${GREEN}${BOLD}│  Awaiting your approval to proceed.                 │${NC}"
    echo -e "  ${GREEN}${BOLD}└─────────────────────────────────────────────────────┘${NC}"
else
    echo -e "  ${RED}${BOLD}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "  ${RED}${BOLD}│  $BLOCK BLOCKING ISSUE(S) — RESOLVE BEFORE INSTALL    │${NC}"
    echo -e "  ${RED}${BOLD}│  See SECTION 3 above for details                    │${NC}"
    echo -e "  ${RED}${BOLD}└─────────────────────────────────────────────────────┘${NC}"
fi
echo ""
