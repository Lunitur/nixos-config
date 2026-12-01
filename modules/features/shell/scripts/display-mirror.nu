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
    ^niri msg --json outputs | from json
}

def is-enabled [outputs: record, name: string]: nothing -> bool {
    let info = ($outputs | get --optional $name)
    $info != null and (($info | get --optional current_mode) != null)
}

# Enabled internal panel (eDP/DSI/LVDS), falling back to the focused output.
def source-output [outputs: record]: nothing -> string {
    let internal = ($outputs | columns | where { $in =~ '^(eDP|DSI|LVDS)' })
    let enabled = ($internal | where {|name| is-enabled $outputs $name })

    if ($enabled | is-empty) {
        ^niri msg --json focused-output | from json | get name
    } else if ($enabled | any { $in == "eDP-1" }) {
        "eDP-1"
    } else {
        $enabled | first
    }
}

def external-outputs [outputs: record, source: string]: nothing -> list<string> {
    $outputs | columns | where {|name| $name != $source and $name =~ '^(DP-|HDMI-A-)' }
}

def pick-target [candidates: list<string>]: nothing -> string {
    if ($candidates | length) == 1 {
        return ($candidates | first)
    }

    let choice = ($candidates | str join (char nl) | ^fuzzel --dmenu --prompt "Mirror on: ")
    $choice | str trim
}

# Wait until niri has actually configured the output (e.g. after `on`).
def wait-enabled [name: string]: nothing -> bool {
    mut enabled = false
    for _ in 0..20 {
        if (is-enabled (outputs) $name) {
            $enabled = true
            break
        }
        sleep 100ms
    }
    $enabled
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

    if not ($outs | columns | any { $in == $chosen }) or $chosen == $source {
        notify $"($chosen) is not a connected external display."
        exit 1
    }

    # Switching targets: stop the old mirror first.
    if ($running | is-not-empty) {
        ^pkill -x wl-mirror
    }

    ^niri msg output $chosen on | ignore
    if not (wait-enabled $chosen) {
        notify $"Could not enable ($chosen)."
        exit 1
    }

    notify $"Mirroring ($source) on ($chosen). Use the shortcut again to stop."
    exec wl-mirror --fullscreen-output $chosen $source
}
