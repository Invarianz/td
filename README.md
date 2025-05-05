# (T)O (D)O → `td`

`td` is a simple, fully POSIX compliant shell script, handling simple todo
files in markdown and acts inside your terminal.

- Goals: Keep it short, Keep it simple, Keep it POSIX
- Non-Goals: Feature creep

## Installation
To use `td` you only need one thing: set the `TD` environment variable in your
shell.

`TD` must point to a writable folder and acts as the storage for you
plain text todo markdown files.

In addition it is recommend to add `td` to your path, i.e., add it to
`/usr/local/bin` or `~/.local/bin` (if you set it up to act as your local
executable `PATH`).

Also, if you like a fancier display of your todos, it supports
[`mdcat`](https://github.com/swsnr/mdcat).

## Anatomy of a todo file

A todo file is very simple. It contains a header with a time stamp and an
itemized list with subitems, e.g.

```
Todos                                                                     250430
================================================================================

- [x] Summer time -> Fetch balcony table from basement
- [ ] 12:00 Reserve dinner table for dinner with friends
- [ ] Go shopping
    - [x] Baby stuff
    - [ ] Groceries
    - Don't forget to buy milk!
- [w] Complete the report
    - [ ] Add explanation for the financial usage
    - [w] Let supervisor review and refine
```

## Usage
Calling `td -eT` creates a new todo file for the current day and/or opens it
your `EDITOR`, if the file exists (`-e` edits the file in `EDITOR` or `vi`,
omitting `-e` prints).

The new todo file will appear in the directory specified in the `TD` environment
variable. It's name is `YYMMDD.md`

Simply calling `td` or `td -T` prints the current todo file. For Printing
`mdcat` or `cat` is used (if `mdcat` is not installed).

`td -t YYMMDD` does the same, however requires a timestamp given by the user.

## Todo Migration
A special feature of `td` is the todos migration.
If a top level todo item is open or waiting (depends on another event out of
our control) i.e.
```
- [ ] 12:00 Reserve dinner table for dinner with friends
- [ ] Go shopping
    - [x] Baby stuff
    - [ ] Groceries
    - Don't forget to buy milk!
- [w] Complete the report
    - [ ] Add explanation for the financial usage
    - [w] Let supervisor review and refine
```
the item and all subitems can be moved to a new todo file.
Other possibilites are:

- Mark old top level item and subitems as done (if `- [ ]` or `- [w]` is found)
- Remove old top level item and subitems

The user will be prompted.

Options are
- y (move item)
- n (don't move)
- x (mark item as done in old todo file)
- r (remove item in old todo file)
