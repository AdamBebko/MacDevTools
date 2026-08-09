-- Copy Full Path -- Finder toolbar button
--
-- Copies the POSIX path of every selected Finder item to the clipboard, one
-- per line. Same output as the Copy Full Path Quick Action, but reachable in a
-- single click instead of a context-menu submenu.
--
-- Two entry points, because a toolbar app can be triggered two ways:
--   on open -- files dropped onto the button (and, on some macOS versions,
--             the current selection handed over when the button is clicked)
--   on run  -- plain click; ask Finder for its selection directly

on open theItems
	copyPaths(theItems)
end open

on run
	set theItems to {}
	tell application "Finder"
		try
			set theItems to selection as alias list
		end try
		-- Nothing selected: fall back to the folder the front window is showing.
		if theItems is {} then
			try
				set theItems to {(insertion location) as alias}
			end try
		end if
	end tell
	copyPaths(theItems)
end run

on copyPaths(theItems)
	if theItems is {} then return

	set thePaths to {}
	repeat with anItem in theItems
		set end of thePaths to trimTrailingSlash(POSIX path of (anItem as alias))
	end repeat

	set savedDelims to AppleScript's text item delimiters
	set AppleScript's text item delimiters to linefeed
	set theText to (thePaths as text) & linefeed
	set AppleScript's text item delimiters to savedDelims

	set the clipboard to theText
end copyPaths

-- `POSIX path of` appends "/" to folders; the Quick Action's paths don't have
-- one, so strip it to keep both tools' output identical.
on trimTrailingSlash(aPath)
	if (count of aPath) > 1 and aPath ends with "/" then
		return text 1 thru -2 of aPath
	end if
	return aPath
end trimTrailingSlash
