#!/usr/bin/env nu

# Mirror an internal display onto a connected HDMI/DP output on demand.
#
# Usage:
#   display-mirror              Toggle: stop if running, otherwise pick an output
#   display-mirror HDMI-A-1     Mirror onto the given output
#   display-mirror off          Stop mirroring

def notify [message: string] {
    ^notify-send --app-name "Display mirror" --icon "video-display-symbolic" "Display mirror" $message
}

def mirror-pids [] {
    (^pgrep -x wl-mirror | complete).stdout
    | str trim
    | lines
    | where { $in != "" }
    | each { into int }
}

def outputs [] {
    if "UMBRIEL_SOCKET" in $env {
        ^umbriel outputs --json | from json
    } else {
        ^niri msg --json outputs | from json | transpose name info
        | each {|output|
            {name: $output.name, enabled: ($output.info.current_mode != null)}
        }
    }
}

def source-output [outputs: list]: nothing -> string {
    let internal = ($outputs | where enabled | get name | where $it =~ '^(eDP|DSI|LVDS)')
    if "eDP-1" in $internal {
        "eDP-1"
    } else if ($internal | is-not-empty) {
        $internal | first
    } else if "UMBRIEL_SOCKET" in $env {
        $outputs | where focused | get name | first | default ""
    } else {
        ^niri msg --json focused-output | from json | get -o name | default ""
    }
}

def enable-output [name: string] {
    if "UMBRIEL_SOCKET" in $env {
        ^umbriel msg output-enable $name
        ^umbriel msg dpms-on $name
    } else {
        ^niri msg output $name on
    }
}

def external-outputs [outputs: list, source: string]: nothing -> list<string> {
    $outputs | get name | where {|name| $name != $source and $name =~ '^(DP-|HDMI-A-)' }
}

def pick-target [candidates: list<string>]: nothing -> string {
    if ($candidates | length) == 1 {
        return ($candidates | first)
    }

    let choice = ($candidates | str join (char nl) | ^fuzzel --dmenu --prompt "Mirror on: " | complete)
    $choice.stdout | str trim
}

def wait-enabled [name: string]: nothing -> bool {
    for _ in 0..20 {
        if (outputs | any {|output| $output.name == $name and $output.enabled }) {
            return true
        }
        sleep 100ms
    }
    false
}

def main [
    target?: string  # HDMI/DP output to mirror onto, or "off"
] {
    let running = (mirror-pids)

    if ($target == "off") or (($target == null) and ($running | is-not-empty)) {
        if ($running | is-empty) {
            notify "Mirror is not running."
        } else {
            ^pkill -x wl-mirror
            notify "Stopped mirroring."
        }
        return
    }

    let outs = (outputs)
    let source = (source-output $outs)
    if ($source | is-empty) {
        notify "No active display to mirror."
        exit 1
    }

    let chosen = if $target != null {
        $target
    } else {
        let candidates = (external-outputs $outs $source)
        if ($candidates | is-empty) {
            notify "No HDMI/DP display connected."
            exit 1
        }
        pick-target $candidates
    }

    if ($chosen | is-empty) {
        # fuzzel was cancelled
        return
    }

    if $chosen == $source or $chosen not-in ($outs | get name) {
        notify $"($chosen) is not a connected external display."
        exit 1
    }

    # Switching targets: stop the old mirror first.
    if ($running | is-not-empty) {
        ^pkill -x wl-mirror
    }

    enable-output $chosen | ignore
    if not (wait-enabled $chosen) {
        notify $"Could not enable ($chosen)."
        exit 1
    }

    notify $"Mirroring ($source) on ($chosen). Use the shortcut again to stop."
    exec wl-mirror --fullscreen-output $chosen $source
}
