#!/bin/bash

# ============================================================================
# Pterodactyl Minecraft Server Backup Script - Linux Version
# ============================================================================
# This script automatically backs up your Minecraft servers from Pterodactyl
# Compatible with: Ubuntu, Debian, CentOS, Fedora, Arch Linux, etc.
# ============================================================================

# Determine paths
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_ROOT_PATH="$(dirname "$PARENT_DIR")"
CONFIG_FILE="${PARENT_DIR}/backup-config.conf"

# Log files
ERROR_LOG_FILE="${SCRIPT_DIR}/backup-errors.log"
SIZE_CACHE_FILE="${SCRIPT_DIR}/.backup-sizes.cache"

# Load configuration
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: Configuration file not found at $CONFIG_FILE"
    echo "Please make sure backup-config.conf exists in the Script folder."
    exit 1
fi

# Parse INI-style configuration
SERVERS=()
MAX_BACKUPS=10
current_server=""
server_name=""
server_host=""
server_port=""
server_username=""
server_password=""
server_remote_path=""
server_local_folder=""

while IFS= read -r line || [ -n "$line" ]; do
    # Remove inline comments
    line="${line%%#*}"
    # Trim whitespace
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    
    # Skip empty lines
    [[ -z "$line" ]] && continue
    
    # Check for server section
    if [[ "$line" =~ ^\[SERVER_[0-9]+\]$ ]]; then
        # Save previous server if exists
        if [ -n "$current_server" ] && [ -n "$server_name" ]; then
            SERVERS+=("${server_name}|${server_host}|${server_port}|${server_username}|${server_password}|${server_remote_path}|${server_local_folder}")
        fi
        current_server="$line"
        server_name=""
        server_host=""
        server_port=""
        server_username=""
        server_password=""
        server_remote_path=""
        server_local_folder=""
        continue
    fi
    
    # Parse key-value pairs
    if [[ "$line" =~ ^([^:]+):[[:space:]]*(.*)$ ]]; then
        key="${BASH_REMATCH[1]// /_}"
        value="${BASH_REMATCH[2]}"
        value="${value#"${value%%[![:space:]]*}"}" # trim leading whitespace
        value="${value%"${value##*[![:space:]]}"}" # trim trailing whitespace
        
        case "$key" in
            MAX_BACKUPS)
                MAX_BACKUPS="$value"
                ;;
            Name)
                [ -n "$current_server" ] && server_name="$value"
                ;;
            Host)
                [ -n "$current_server" ] && server_host="$value"
                ;;
            Port)
                [ -n "$current_server" ] && server_port="$value"
                ;;
            Username)
                [ -n "$current_server" ] && server_username="$value"
                ;;
            Password)
                [ -n "$current_server" ] && server_password="$value"
                ;;
            Remote_Path)
                [ -n "$current_server" ] && server_remote_path="$value"
                ;;
            Local_Folder)
                [ -n "$current_server" ] && server_local_folder="$value"
                ;;
        esac
    fi
done < "$CONFIG_FILE"

# Save last server
if [ -n "$current_server" ] && [ -n "$server_name" ]; then
    SERVERS+=("${server_name}|${server_host}|${server_port}|${server_username}|${server_password}|${server_remote_path}|${server_local_folder}")
fi

# Colors (Blue Theme)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
LIGHT_BLUE='\033[1;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
GRAY='\033[0;37m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# ============================================================================
# FUNCTIONS
# ============================================================================

log_error() {
    local message=$1
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] ERROR: ${message}" >> "${ERROR_LOG_FILE}"
}

log_info() {
    local message=$1
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] INFO: ${message}" >> "${ERROR_LOG_FILE}"
}

show_banner() {
    echo -e "\n${BOLD}${LIGHT_BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}      Pterodactyl Minecraft Server Backup - Linux${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}═══════════════════════════════════════════════════════════${NC}\n"
}

show_menu() {
    clear
    show_banner
    echo -e "${BLUE}Please select servers to backup:${NC}\n"
    
    local i=1
    for server_config in "${SERVERS[@]}"; do
        IFS='|' read -r name host port username password remote_path local_folder <<< "$server_config"
        if [[ " ${SELECTED_SERVERS[@]} " =~ " ${i} " ]]; then
            echo -e "  ${GREEN}[✓]${NC} ${i}. ${BOLD}${name}${NC} (${host})"
        else
            echo -e "  ${GRAY}[ ]${NC} ${i}. ${name} (${host})"
        fi
        ((i++))
    done
    
    echo -e "\n  ${LIGHT_BLUE}[A]${NC} Select All"
    echo -e "  ${LIGHT_BLUE}[N]${NC} Select None"
    echo -e "  ${GREEN}[S]${NC} Start Backup"
    echo -e "  ${RED}[Q]${NC} Quit\n"
    echo -ne "${BLUE}Enter your choice: ${NC}"
}

install_sshpass() {
    if ! command -v sshpass &> /dev/null; then
        echo -e "${BLUE}📦 Installing sshpass...${NC}"
        log_info "Installing sshpass"
        
        if command -v apt-get &> /dev/null; then
            echo -e "${BLUE}Detected Debian/Ubuntu system${NC}"
            sudo apt-get update && sudo apt-get install -y sshpass 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v yum &> /dev/null; then
            echo -e "${BLUE}Detected CentOS/RHEL system${NC}"
            sudo yum install -y sshpass 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v dnf &> /dev/null; then
            echo -e "${BLUE}Detected Fedora system${NC}"
            sudo dnf install -y sshpass 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v pacman &> /dev/null; then
            echo -e "${BLUE}Detected Arch Linux system${NC}"
            sudo pacman -S --noconfirm sshpass 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v zypper &> /dev/null; then
            echo -e "${BLUE}Detected openSUSE system${NC}"
            sudo zypper install -y sshpass 2>&1 | tee -a "${ERROR_LOG_FILE}"
        else
            echo -e "${RED}✗ Could not detect package manager. Please install sshpass manually.${NC}"
            log_error "Could not detect package manager for sshpass installation"
            return 1
        fi
        
        if command -v sshpass &> /dev/null; then
            echo -e "${GREEN}✓ sshpass installed successfully.${NC}"
            log_info "sshpass installed successfully"
            return 0
        else
            echo -e "${RED}✗ Failed to install sshpass.${NC}"
            log_error "Failed to install sshpass"
            return 1
        fi
    fi
    return 0
}

check_requirements() {
    echo -e "${BLUE}Checking requirements...${NC}"
    log_info "Starting requirement check"
    
    local all_good=true
    
    if ! command -v sftp &> /dev/null; then
        echo -e "${RED}✗ Error: sftp not found.${NC}"
        log_error "sftp not found"
        all_good=false
    fi
    
    if ! command -v zip &> /dev/null || ! command -v unzip &> /dev/null; then
        echo -e "${RED}✗ Error: zip/unzip not found. Installing...${NC}"
        if command -v apt-get &> /dev/null; then
            sudo apt-get install -y zip unzip 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v yum &> /dev/null; then
            sudo yum install -y zip unzip 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v dnf &> /dev/null; then
            sudo dnf install -y zip unzip 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v pacman &> /dev/null; then
            sudo pacman -S --noconfirm zip unzip 2>&1 | tee -a "${ERROR_LOG_FILE}"
        fi
        
        if ! command -v zip &> /dev/null || ! command -v unzip &> /dev/null; then
            log_error "zip/unzip not found and could not be installed"
            all_good=false
        fi
    fi
    
    if ! command -v bc &> /dev/null; then
        echo -e "${YELLOW}Installing bc calculator...${NC}"
        if command -v apt-get &> /dev/null; then
            sudo apt-get install -y bc 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v yum &> /dev/null; then
            sudo yum install -y bc 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v dnf &> /dev/null; then
            sudo dnf install -y bc 2>&1 | tee -a "${ERROR_LOG_FILE}"
        elif command -v pacman &> /dev/null; then
            sudo pacman -S --noconfirm bc 2>&1 | tee -a "${ERROR_LOG_FILE}"
        fi
    fi
    
    if ! install_sshpass; then
        all_good=false
    fi
    
    if [ "$all_good" = true ]; then
        echo -e "${GREEN}✓ All requirements met.${NC}"
        log_info "All requirements met"
        return 0
    else
        echo -e "${RED}✗ Some requirements could not be satisfied.${NC}"
        log_error "Requirements check failed"
        return 1
    fi
}

download_via_sftp() {
    local hostname=$1
    local port=$2
    local username=$3
    local password=$4
    local remote_path=$5
    local local_path=$6
    local server_name=$7
    
    echo -e "  ${BLUE}Using SFTP download method${NC}"
    log_info "Using SFTP method for ${server_name}"
    
    echo -e "  ${BLUE}Starting download...${NC}"
    
    # Read estimated size from cache
    local estimated_size_mb=0
    if [ -f "$SIZE_CACHE_FILE" ]; then
        estimated_size_mb=$(grep "^${server_name}=" "$SIZE_CACHE_FILE" 2>/dev/null | cut -d'=' -f2)
        if [ -z "$estimated_size_mb" ]; then
            estimated_size_mb=0
        fi
    fi
    
    # Convert to integer for comparisons (strip decimals)
    local estimated_size_int=${estimated_size_mb%%.*}
    if [ -z "$estimated_size_int" ]; then
        estimated_size_int=0
    fi
    
    # Create wrapper script
    local wrapper_script=$(mktemp)
    chmod 700 "$wrapper_script"
    
    cat > "$wrapper_script" <<WRAPPEREOF
#!/bin/bash
cd '${local_path}'
export SSHPASS='${password}'
sshpass -e sftp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -P ${port} ${username}@${hostname} <<SFTPEOF
mget -r *
bye
SFTPEOF
WRAPPEREOF
    
    # Start download
    "$wrapper_script" > /tmp/sftp_output_${server_name}.log 2>&1 &
    local sftp_pid=$!
    
    local start_time=$(date +%s)
    
    if [ "$estimated_size_int" -gt 0 ]; then
        echo -e "  ${BLUE}Downloading from ${hostname} (estimated: ${estimated_size_mb} MB)...${NC}"
    else
        echo -e "  ${BLUE}Downloading from ${hostname}...${NC}"
    fi
    
    while kill -0 $sftp_pid 2>/dev/null; do
        if [ -d "$local_path" ]; then
            local current_count=$(find "${local_path}" -type f 2>/dev/null | wc -l | tr -d ' ')
            local current_size=$(du -sk "$local_path" 2>/dev/null | cut -f1)
            local current_size_mb=$(echo "scale=2; $current_size / 1024" | bc 2>/dev/null || echo "0")
            
            local elapsed=$(($(date +%s) - start_time))
            if [ $elapsed -gt 0 ] && [ "$current_size" -gt 0 ]; then
                local speed=$(echo "scale=2; $current_size_mb / $elapsed" | bc 2>/dev/null || echo "0")
                
                local bar_width=30
                local percent=0
                
                if [ "$estimated_size_int" -gt 0 ]; then
                    percent=$(echo "scale=0; ($current_size_mb * 100) / $estimated_size_mb" | bc 2>/dev/null || echo "0")
                    percent=${percent%%.*}  # Ensure integer
                    if [ "$percent" -gt 100 ]; then
                        percent=100
                    fi
                    local filled=$(echo "scale=0; ($bar_width * $percent) / 100" | bc 2>/dev/null || echo "0")
                    filled=${filled%%.*}  # Ensure integer
                    
                    local bar=""
                    for ((i=0; i<bar_width; i++)); do
                        if [ $i -lt $filled ]; then
                            bar="${bar}█"
                        else
                            bar="${bar}░"
                        fi
                    done
                    
                    # Clear line and print progress bar (stay on same line)
                    printf "\r\033[K  [${bar}] ${percent}%% | Files: ${current_count} | Downloaded: ${current_size_mb}/${estimated_size_mb} MB | Speed: ${speed} MB/s   " >&2
                else
                    local filled=$((elapsed % (bar_width + 1)))
                    local bar=""
                    for ((i=0; i<bar_width; i++)); do
                        if [ $i -lt $filled ]; then
                            bar="${bar}█"
                        else
                            bar="${bar}░"
                        fi
                    done
                    
                    # Clear line and print progress bar (stay on same line)
                    printf "\r\033[K  [${bar}] Files: ${current_count} | Downloaded: ${current_size_mb} MB | Speed: ${speed} MB/s   " >&2
                fi
            else
                printf "\r\033[K  Connecting and downloading...   " >&2
            fi
        fi
        sleep 0.5
    done
    
    wait $sftp_pid
    rm -f "$wrapper_script"
    
    echo -e "\n"
    
    local file_count=$(find "${local_path}" -type f 2>/dev/null | wc -l | tr -d ' ')
    local final_size=$(du -sk "$local_path" 2>/dev/null | cut -f1)
    local final_size_mb=$(echo "scale=2; $final_size / 1024" | bc 2>/dev/null || echo "0")
    
    rm -f /tmp/sftp_output_${server_name}.log
    
    if [ "$file_count" -gt 0 ]; then
        echo -e "  ${GREEN}✓ Download completed! ${file_count} files (${final_size_mb} MB)${NC}"
        log_info "Download successful for ${server_name} (${file_count} files, ${final_size_mb} MB)"
        
        # Save size
        touch "$SIZE_CACHE_FILE"
        if grep -q "^${server_name}=" "$SIZE_CACHE_FILE" 2>/dev/null; then
            sed -i "s/^${server_name}=.*/${server_name}=${final_size_mb}/" "$SIZE_CACHE_FILE"
        else
            echo "${server_name}=${final_size_mb}" >> "$SIZE_CACHE_FILE"
        fi
        
        return 0
    else
        echo -e "  ${RED}✗ Download failed - no files downloaded${NC}"
        log_error "Download failed for ${server_name}"
        return 1
    fi
}

create_zip_archive() {
    local source_path=$1
    local destination_path=$2
    
    echo -e "  ${BLUE}Creating zip archive...${NC}"
    
    if [ -f "${destination_path}" ]; then
        rm -f "${destination_path}"
    fi
    
    local zip_output
    zip_output=$(cd "${source_path}" && zip -r -q "${destination_path}" . 2>&1)
    
    if [ $? -eq 0 ]; then
        echo -e "  ${GREEN}✓ Archive created: $(basename ${destination_path})${NC}"
        log_info "Archive created: ${destination_path}"
        return 0
    else
        echo -e "  ${RED}✗ Error creating archive${NC}"
        log_error "Failed to create archive: ${destination_path}"
        return 1
    fi
}

rotate_backups() {
    local backup_folder=$1
    local max_backups=$2
    
    local backup_count=$(ls -1 "${backup_folder}"/*.zip 2>/dev/null | wc -l | tr -d ' ')
    
    if [ "$backup_count" -gt "$max_backups" ]; then
        echo -e "  ${BLUE}Found ${backup_count} backups. Removing oldest $((backup_count - max_backups))...${NC}"
        log_info "Rotating backups in ${backup_folder}"
        
        ls -1t "${backup_folder}"/*.zip 2>/dev/null | tail -n +$((max_backups + 1)) | while read -r backup; do
            rm -f "$backup"
            echo -e "  ${GRAY}Deleted: $(basename "$backup")${NC}"
            log_info "Deleted old backup: $(basename "$backup")"
        done
    else
        echo -e "  ${GREEN}✓ Backup count (${backup_count}) is within limit (${max_backups})${NC}"
    fi
}

start_backup_process() {
    local selected_indices=("$@")
    
    echo -e "\n${BOLD}${LIGHT_BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}           Starting Backup Process${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}           Started: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}═══════════════════════════════════════════════════════════${NC}\n"
    
    log_info "========== Backup session started =========="
    
    if ! check_requirements; then
        echo -e "${RED}Failed to meet requirements. Exiting.${NC}"
        log_error "Failed to meet requirements. Backup aborted."
        exit 1
    fi
    
    if [ ${#selected_indices[@]} -eq 0 ]; then
        for i in "${!SERVERS[@]}"; do
            selected_indices+=($((i + 1)))
        done
    fi
    
    for index in "${selected_indices[@]}"; do
        local array_index=$((index - 1))
        
        if [ $array_index -lt 0 ] || [ $array_index -ge ${#SERVERS[@]} ]; then
            continue
        fi
        
        local server_config="${SERVERS[$array_index]}"
        IFS='|' read -r server_name server_host server_port server_username server_password server_remote_path server_local_folder <<< "$server_config"
        
        echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${BOLD}${LIGHT_BLUE}Processing: ${server_name}${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
        log_info "Processing server: ${server_name}"
        
        local server_folder="${BACKUP_ROOT_PATH}/${server_local_folder}"
        local temp_root="${BACKUP_ROOT_PATH}/.temp"
        local temp_download_path="${temp_root}/${server_local_folder}"
        
        mkdir -p "${server_folder}"
        mkdir -p "${temp_root}"
        
        if [ -d "${temp_download_path}" ]; then
            rm -rf "${temp_download_path}"
        fi
        mkdir -p "${temp_download_path}"
        
        if download_via_sftp "${server_host}" "${server_port}" "${server_username}" "${server_password}" "${server_remote_path}" "${temp_download_path}" "${server_name}"; then
            local date_string=$(date +"%m-%d-%Y")
            local zip_number=1
            local zip_filename="${date_string}.zip"
            local zip_path="${server_folder}/${zip_filename}"
            
            while [ -f "${zip_path}" ]; do
                ((zip_number++))
                zip_filename="${date_string}_${zip_number}.zip"
                zip_path="${server_folder}/${zip_filename}"
            done
            
            if create_zip_archive "${temp_download_path}" "${zip_path}"; then
                rotate_backups "${server_folder}" "${MAX_BACKUPS}"
            fi
        else
            echo -e "  ${RED}✗ Failed to backup ${server_name}${NC}"
            log_error "Failed to backup ${server_name}"
        fi
        
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${BOLD}${LIGHT_BLUE}Completed: ${server_name}${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
    done
    
    local temp_root="${BACKUP_ROOT_PATH}/.temp"
    if [ -d "${temp_root}" ]; then
        echo -e "${BLUE}Cleaning up temporary files...${NC}"
        rm -rf "${temp_root}"
        echo -e "${GREEN}✓ Temporary files cleaned up${NC}"
        log_info "Temporary folder cleaned up"
    fi
    
    echo -e "\n${BOLD}${LIGHT_BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${GREEN}           Backup Process Completed!${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}           Finished: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
    echo -e "${BOLD}${LIGHT_BLUE}═══════════════════════════════════════════════════════════${NC}\n"
    
    log_info "========== Backup session completed =========="
}

# ============================================================================
# MAIN
# ============================================================================

if [ $# -eq 0 ] && [ -t 0 ]; then
    # Interactive mode
    SELECTED_SERVERS=()
    
    while true; do
        show_menu
        read -r choice
        
        case $choice in
            [1-9]|[1-9][0-9])
                if [ "$choice" -le "${#SERVERS[@]}" ]; then
                    if [[ " ${SELECTED_SERVERS[@]} " =~ " ${choice} " ]]; then
                        SELECTED_SERVERS=("${SELECTED_SERVERS[@]/$choice}")
                    else
                        SELECTED_SERVERS+=("$choice")
                    fi
                fi
                ;;
            [Aa])
                SELECTED_SERVERS=()
                for ((i=1; i<=${#SERVERS[@]}; i++)); do
                    SELECTED_SERVERS+=("$i")
                done
                ;;
            [Nn])
                SELECTED_SERVERS=()
                ;;
            [Ss])
                if [ ${#SELECTED_SERVERS[@]} -eq 0 ]; then
                    clear
                    show_banner
                    echo -e "${YELLOW}No servers selected. Please select at least one server.${NC}"
                    echo -e "\nPress Enter to continue..."
                    read
                else
                    clear
                    start_backup_process "${SELECTED_SERVERS[@]}"
                    echo -e "\n${BLUE}Press Enter to return to menu or Ctrl+C to exit...${NC}"
                    read
                fi
                ;;
            [Qq])
                clear
                echo -e "${LIGHT_BLUE}Goodbye!${NC}\n"
                exit 0
                ;;
        esac
    done
else
    # Automated mode
    if [ $# -gt 0 ]; then
        start_backup_process "$@"
    else
        start_backup_process
    fi
fi