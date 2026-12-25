tell application "Ghostty"
    activate
    delay 0.5
    if (count of windows) = 0 then new window
    set leftTerm to focused terminal of selected tab of front window
    set rightTop to split leftTerm direction right
    split rightTop direction down
    focus leftTerm
end tell
