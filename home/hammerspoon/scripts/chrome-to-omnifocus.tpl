set ofLib to load script POSIX file (POSIX path of (path to home folder) & ".config/Hammerspoon2/scripts/of_library.scpt")

tell application "${app}"
  set t to active tab of front window
  set tabTitle to title of t
  set tabURL to URL of t
end tell

ofLib's addOfTask(tabTitle, tabURL, ofLib's urlTag(tabURL), true)
