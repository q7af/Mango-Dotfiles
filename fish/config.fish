set --erase fish_greeting
set fish_greeting

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end


starship init fish | source

set -g __done_sway_mode false
fastfetch

# opencode
fish_add_path /home/sophie/.opencode/bin
