#!/bin/sh
# macOS preferences. Safe to re-run.

# Finder
defaults write com.apple.finder ShowPathbar -bool true             # breadcrumb bar at bottom
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXDefaultSearchScope -string SCcf  # search the current folder, not the whole Mac
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv  # list view
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder NewWindowTarget -string PfHm       # new windows open at ~
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder QuitMenuItem -bool true          # cmd+Q quits Finder (desktop icons hide while quit)
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
killall Finder
