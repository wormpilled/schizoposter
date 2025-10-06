#!/bin/sh
# /home/user/.local/bin/schizoposter/schizoposter.sh
# author: wormpilled @1759748605

# Create a new blog post template in Obsidian vault

# --- CONFIGURATION ---
# Source the user's configuration file
if [ -f "$HOME/.config/schizoposter/config.sh" ]; then
    . "$HOME/.config/schizoposter/config.sh"
else
    echo "Configuration file not found!"
    echo "Please create a configuration file at ~/.config/schizoposter/config.sh"
    exit 1
fi

# Check if VAULT_PATH and VAULT_NAME are set
if [ -z "$VAULT_PATH" ] || [ -z "$VAULT_NAME" ]; then
    echo "VAULT_PATH and VAULT_NAME must be set in your configuration file."
    exit 1
fi

# --- DMENU SETTINGS ---
DMENU_FONT=${DMENU_FONT:-"monospace-19"}
DMENU_LINES=${DMENU_LINES:-20}

# --- COLOR SCHEMES ---
DMENU_FG1=${DMENU_FG1:-"#ffffff"}; DMENU_BG1=${DMENU_BG1:-"#000000"}; DMENU_SEL_FG1=${DMENU_SEL_FG1:-"#088C59"}; DMENU_SEL_BG1=${DMENU_SEL_BG1:-"#03311C"} # Title
DMENU_FG2=${DMENU_FG2:-"#000000"}; DMENU_BG2=${DMENU_BG2:-"#FFD700"}; DMENU_SEL_FG2=${DMENU_SEL_FG2:-"#ffffff"}; DMENU_SEL_BG2=${DMENU_SEL_BG2:-"#A36F00"} # Category
DMENU_FG3=${DMENU_FG3:-"#ffffff"}; DMENU_BG3=${DMENU_BG3:-"#1C1C3A"}; DMENU_SEL_FG3=${DMENU_SEL_FG3:-"#FFD700"}; DMENU_SEL_BG3=${DMENU_SEL_BG3:-"#303060"} # Type

# --- PROMPTS ---
DMENU_PROMPT1="📝 Title: "
DMENU_PROMPT2="📁 Category: "
DMENU_PROMPT3="📄 Type: "

# --- PATHS ---
POSTS_DIR="$VAULT_PATH/POSTS"
STANDALONE_DIR="$VAULT_PATH/STANDALONE"

# --- HELPER: dmenu wrapper ---
dmenu_custom() {
  local prompt="$1" font="$2" fg="$3" bg="$4" sel_fg="$5" sel_bg="$6"
  shift 6
  dmenu -i -p "$prompt" -fn "$font" -l "$DMENU_LINES" \
        -nf "$fg" -nb "$bg" \
        -sf "$sel_fg" -sb "$sel_bg" "$@"
}

# Function to check if Obsidian vault is open
check_obsidian_open() {
    wmctrl -l | grep -q -- "- $VAULT_NAME - Obsidian"
}

# Function to activate Obsidian window
activate_obsidian() {
    wmctrl -a "$VAULT_NAME - Obsidian"
}

# Function to open file in Obsidian
open_in_obsidian() {
    local filepath="$1"
    local relative_path=$(echo "$filepath" | sed "s|$VAULT_PATH/||" | sed 's/ /%20/g' | sed 's/&/%26/g')
    local obsidian_uri="obsidian://open?vault=$VAULT_NAME&file=$relative_path"

    if check_obsidian_open; then
        activate_obsidian
    fi

    xdg-open "$obsidian_uri" 2>/dev/null &
}

# Main execution
if [ ! -d "$VAULT_PATH" ]; then
    notify-send "Error" "Vault path does not exist: $VAULT_PATH"
    exit 1
fi

# Step 1: Get title
title=$(dmenu_custom "$DMENU_PROMPT1" "$DMENU_FONT" \
    "$DMENU_FG1" "$DMENU_BG1" "$DMENU_SEL_FG1" "$DMENU_SEL_BG1")

if [ -z "$title" ]; then
    exit 0
fi

# Step 2: Choose post type
post_type=$(printf "Regular Post\nStandalone/Evergreen" | \
    dmenu_custom "$DMENU_PROMPT3" "$DMENU_FONT" \
    "$DMENU_FG3" "$DMENU_BG3" "$DMENU_SEL_FG3" "$DMENU_SEL_BG3")

if [ -z "$post_type" ]; then
    exit 0
fi

# Step 3: Choose category (for regular posts)
if [ "$post_type" = "Regular Post" ]; then
    # Get existing categories + option to create new
    categories=$(find "$POSTS_DIR" -mindepth 1 -maxdepth 1 -type d -printf "%f\n" | sort)
    category=$(printf "%s\n+ Create New Category" "$categories" | \
        dmenu_custom "$DMENU_PROMPT2" "$DMENU_FONT" \
        "$DMENU_FG2" "$DMENU_BG2" "$DMENU_SEL_FG2" "$DMENU_SEL_BG2")

    if [ -z "$category" ]; then
        exit 0
    fi

    # Handle new category creation
    if [ "$category" = "+ Create New Category" ]; then
        new_category=$(echo "" | dmenu_custom "📁 New Category: " "$DMENU_FONT" \
            "$DMENU_FG2" "$DMENU_BG2" "$DMENU_SEL_FG2" "$DMENU_SEL_BG2")

        if [ -z "$new_category" ]; then
            exit 0
        fi

        category="$new_category"
        folder="$POSTS_DIR/$category"
        mkdir -p "$folder"
    else
        folder="$POSTS_DIR/$category"
    fi

    is_draft="true"
    filepath="$folder/${title}.md"
else
    # Standalone post
    folder="$STANDALONE_DIR"
    is_draft="false"
    filepath="$folder/${title}.md"
fi

# Check if file exists
if [ -f "$filepath" ]; then
    notify-send "File Exists" "Opening existing file: $title"
    open_in_obsidian "$filepath"
    exit 0
fi

# Create the post with template
current_date=$(date +%Y-%m-%d)

cat > "$filepath" << EOF
---
title: $title
description:
date: $current_date
tags:
  -
draft: $is_draft
cover:
---

# $title

EOF

notify-send "Blog Post Created" "$title"
open_in_obsidian "$filepath"
