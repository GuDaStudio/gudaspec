#!/bin/bash
# GudaCC Skills Installer
# https://github.com/GuDaStudio/skills

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Available skills
AVAILABLE_SKILLS=("gudaspec")

# Directories
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo -e "${BLUE}GudaCC Skills Installer${NC}"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -u, --user              Install to user-level"
    echo "  -p, --project           Install to project-level"
    echo "  -t, --target <path>     Install to custom target path"
    echo "  --codex                 Install for Codex (default: Claude Code)"
    echo "  -a, --all               Install all available skills"
    echo "  -s, --skill <name>      Install specific skill (can be used multiple times)"
    echo "  -l, --list              List available skills"
    echo "  -h, --help              Show this help message"
    echo ""
    echo "Platform paths:"
    echo "  Claude Code (default):  ~/.claude/skills/ (user) | ./.claude/skills/ (project)"
    echo "  Codex (--codex):        ~/.codex/skills/  (user) | ./.codex/skills/  (project)"
    echo ""
    echo "Examples:"
    echo "  $0 --user --all                    # Install all skills for Claude Code"
    echo "  $0 --codex --user --all            # Install all skills for Codex"
    echo "  $0 --project -s gudaspec           # Install gudaspec for Claude Code"
    echo "  $0 --codex --project -s gudaspec   # Install gudaspec for Codex"
    echo "  $0 --target /custom/path --all"
    echo ""
    echo "Available skills:"
    for skill in "${AVAILABLE_SKILLS[@]}"; do
        echo "  - $skill"
    done
}

list_skills() {
    echo -e "${BLUE}Available Skills:${NC}"
    echo ""
    for skill in "${AVAILABLE_SKILLS[@]}"; do
        if [ -d "$SCRIPT_DIR/$skill" ]; then
            echo -e "  ${GREEN}✓${NC} $skill"
        else
            echo -e "  ${RED}✗${NC} $skill (not found in source)"
        fi
    done
}

install_skill() {
    local skill=$1
    local target_dir=$2
    local source_dir="$SCRIPT_DIR/$skill"
    local dest_dir="$target_dir/$skill"

    if [ ! -d "$source_dir" ]; then
        echo -e "${RED}Error: Skill '$skill' not found in source directory${NC}"
        return 1
    fi

    echo -e "${BLUE}Installing${NC} $skill -> $dest_dir"

    mkdir -p "$target_dir"

    if [ -d "$dest_dir" ]; then
        echo -e "${YELLOW}  Removing existing installation...${NC}"
        rm -rf "$dest_dir"
    fi

    # Copy skill directory
    cp -r "$source_dir" "$dest_dir"

    # Remove .git file if it's a submodule reference
    if [ -f "$dest_dir/.git" ]; then
        rm "$dest_dir/.git"
    fi

    echo -e "${GREEN}  ✓ Installed${NC}"
}

# Parse arguments
TARGET_PATH=""
INSTALL_ALL=false
LIST_SKILLS=false
SELECTED_SKILLS=()
SCOPE=""
PLATFORM="claude"

while [[ $# -gt 0 ]]; do
    case $1 in
        --codex)
            PLATFORM="codex"
            shift
            ;;
        -u|--user)
            SCOPE="user"
            shift
            ;;
        -p|--project)
            SCOPE="project"
            shift
            ;;
        -t|--target)
            TARGET_PATH="$2"
            shift 2
            ;;
        -a|--all)
            INSTALL_ALL=true
            shift
            ;;
        -s|--skill)
            SELECTED_SKILLS+=("$2")
            shift 2
            ;;
        -l|--list)
            LIST_SKILLS=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            usage
            exit 1
            ;;
    esac
done

# Resolve source directory from platform
SCRIPT_DIR="$REPO_DIR/$PLATFORM"

if [ "$LIST_SKILLS" = true ]; then
    list_skills
    exit 0
fi

# Resolve target path from scope + platform
if [ -n "$SCOPE" ] && [ -z "$TARGET_PATH" ]; then
    if [ "$PLATFORM" = "codex" ]; then
        [ "$SCOPE" = "user" ]    && TARGET_PATH="$HOME/.codex/skills"
        [ "$SCOPE" = "project" ] && TARGET_PATH="./.codex/skills"
    else
        [ "$SCOPE" = "user" ]    && TARGET_PATH="$HOME/.claude/skills"
        [ "$SCOPE" = "project" ] && TARGET_PATH="./.claude/skills"
    fi
fi

# Validate arguments
if [ -z "$TARGET_PATH" ]; then
    echo -e "${RED}Error: Please specify installation target (-u, -p, or -t)${NC}"
    echo ""
    usage
    exit 1
fi

if [ "$INSTALL_ALL" = false ] && [ ${#SELECTED_SKILLS[@]} -eq 0 ]; then
    echo -e "${RED}Error: Please specify skills to install (-a or -s)${NC}"
    echo ""
    usage
    exit 1
fi

# Determine skills to install
if [ "$INSTALL_ALL" = true ]; then
    SKILLS_TO_INSTALL=("${AVAILABLE_SKILLS[@]}")
else
    SKILLS_TO_INSTALL=("${SELECTED_SKILLS[@]}")
fi

# Validate selected skills
for skill in "${SKILLS_TO_INSTALL[@]}"; do
    valid=false
    for available in "${AVAILABLE_SKILLS[@]}"; do
        if [ "$skill" = "$available" ]; then
            valid=true
            break
        fi
    done
    if [ "$valid" = false ]; then
        echo -e "${RED}Error: Unknown skill '$skill'${NC}"
        echo "Available skills: ${AVAILABLE_SKILLS[*]}"
        exit 1
    fi
done

# Install
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}GudaCC Skills Installer${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
PLATFORM_LABEL="Claude Code"
[ "$PLATFORM" = "codex" ] && PLATFORM_LABEL="Codex"
echo -e "Platform: ${GREEN}$PLATFORM_LABEL${NC}"
echo -e "Target:   ${GREEN}$TARGET_PATH${NC}"
echo -e "Skills:   ${GREEN}${SKILLS_TO_INSTALL[*]}${NC}"
echo ""

for skill in "${SKILLS_TO_INSTALL[@]}"; do
    install_skill "$skill" "$TARGET_PATH"
done

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}Installation complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"