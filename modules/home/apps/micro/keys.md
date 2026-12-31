# Keys

F1 shows this page again, Ctrl-q closes it. Alt-g toggles the key bar at
the bottom, Ctrl-g opens micro's full help.

## Files

    Ctrl-s        save
    Ctrl-o        open a file by name
    Ctrl-p        find a file in the project (fuzzy search)
    Ctrl-b        file tree: Tab or click opens, arrows fold folders
    Ctrl-t        new tab           Alt-, / Alt-.  previous / next tab
    Ctrl-w        next split pane
    Ctrl-q        close (quits micro on the last one)

## Editing

    Ctrl-z / Ctrl-y   undo / redo
    Ctrl-c / Ctrl-x / Ctrl-v   copy / cut / paste (system clipboard)
    Ctrl-a        select all
    Ctrl-d        duplicate line or selection
    Ctrl-k        cut line
    Alt-Up/Down   move line up / down
    Ctrl-/        comment or uncomment
    Alt-n         add a cursor at the next match of the selection
    Alt-p         remove the last added cursor
    Tab           complete (language server), or indent

## Search

    Ctrl-f        find              Ctrl-n / F3   next match
    Shift-F3      previous match
    Ctrl-l        go to line
    Ctrl-e        command prompt, e.g. "replace old new" or "help"

## Code (language server)

    F12           go to definition
    Alt-r         find references
    F2            rename symbol
    Alt-k         info about the symbol under the cursor
    Alt-f         format the file
    Alt-e         full error message for the current line
    Alt-s         list functions and variables of the file

Servers start by themselves for Nix, Python, Bash, JavaScript/TypeScript,
JSON, CSS, HTML, YAML, TOML, LaTeX and Kotlin; the status line shows which
ones are running. Errors are marked in the left gutter.

## Macros

    Ctrl-u        start / stop recording
    Ctrl-j        play the recording
