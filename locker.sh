#!/usr/bin/bash

# Color definitions
GREEN="\033[1;32m"
RED="\033[1;31m"
CYAN="\033[1;36m"
YELLOW="\033[1;33m"
MAGENTA="\033[1;35m"
WHITE="\033[1;37m"
NC="\033[0m" # No Color / reset

usage() {
    clear
    echo -e "${MAGENTA}╔══════════════════════════════════════╗${NC}"
    echo -e "${MAGENTA}║         ${CYAN} FILE LOCKER TOOL        ${MAGENTA}║${NC}"
    echo -e "${MAGENTA}╚══════════════════════════════════════╝${NC}"
    echo
    echo -e "${YELLOW}Description:${NC}"
    echo -e "  ${WHITE}A simple utility to encrypt and decrypt files using OpenSSL${NC}"
    echo
    echo -e "${CYAN}Usage:${NC} ${WHITE}locker.sh [OPTION]${NC}"
    echo
    echo -e "${GREEN}Options:${NC}"
    echo -e "  ${WHITE}-lock, -l${NC}      ${WHITE}Encrypt a file with password protection${NC}"
    echo -e "  ${WHITE}-unlock, -u${NC}    ${WHITE}Decrypt a previously encrypted file${NC}"
}

if [[ "$1" == "-lock" || "$1" == "-l" ]]; then 
    # Prompt for file (prompt in cyan)
    read -p $'\033[1;36menter the file name you wish to encrypt: \033[0m' file 

    if [[ ! -f "$file" ]]; then
        echo -e "${RED}No such file${NC}"
        exit 1
    fi
    echo -e "${WHITE}File exists${NC}"

    # Password prompts in cyan, hidden input (-s)
    read -s -p $'\033[1;36mEnter your password here: \033[0m' password
    echo     
    read -s -p $'\033[1;36mEnter your password again: \033[0m' confirm_pass
    echo

    if [[ "$password" != "$confirm_pass" ]]; then
        echo -e "${RED}Passwords do not match${NC}"
        exit 1
    fi
    echo 

    echo -e "${WHITE}Encrypting File.....${NC}"
    if openssl enc -aes-256-cbc -pbkdf2 -salt \
        -pass pass:"$password" \
        -in "$file" -out "$file".enc; then
        
        rm -f "$file"
        echo -e "${GREEN}File encrypted successfully: ${WHITE}$file.enc${NC}"

    else
        echo -e "${RED}Encryption failed${NC}"
    fi

elif [[ "$1" == '-unlock' || "$1" == "-u" ]]; then
    # Prompt for file base name (cyan)
    read -p $'\033[1;36menter the file name you wish to decrypt without .enc: \033[0m' file 

    if [[ ! -f "$file.enc" ]]; then 
        echo -e "${RED}No such file${NC}"
        exit 1
    fi
    
    echo 
    read -s -p $'\033[1;36mEnter the password: \033[0m' password
    echo

    echo -e "${WHITE}Decrypting file....${NC}"
    if openssl enc -d -aes-256-cbc -pbkdf2 \
        -pass pass:"$password" \
        -in "$file".enc -out "$file"; then 

        rm -f "$file".enc
        echo -e "${GREEN}File decrypted successfully${NC}"
    else
        # Remove potentially partial output, report wrong password in red
        rm -f "$file"
        echo -e "${RED}Wrong Password${NC}"
    fi

elif [[ -z "$1" || "$1" == '-h' ]]; then 
    usage

else
    echo -e "${RED}Invalid option.${NC}"

fi