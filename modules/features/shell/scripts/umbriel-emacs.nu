let windows = (^umbriel windows --json | from json)
let emacs = ($windows | where app_id in [emacs Emacs emacsclient] | first)

if $emacs == null {
    ^umbriel msg spawn "emacsclient -c -a emacs"
    exit
}

let workspace = (^umbriel workspaces --json | from json | where focused | first)
if $workspace == null {
    exit 1
}

if $emacs.workspace != $workspace.id {
    # Umbriel moves the focused window, so capture the destination before focusing Emacs.
    ^umbriel msg window-focus-warp $emacs.id
    ^umbriel msg window-move-to-workspace ($workspace.index | into string) --output $workspace.output
}

if $emacs.floating {
    ^umbriel msg window-toggle-floating $emacs.id
}
^umbriel msg window-focus $emacs.id
