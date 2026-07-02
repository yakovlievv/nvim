This file is made in order to explain some of the ideas, and flows this configuration has.

### HJKL keys

This config differs from other configs by how HJKL works in this config in all
layers. In a lot of configs you will find (and it s lazyvim's defaults):

1. <C-h/j/k/l> — move to splits or vim-tmux-navigator navigation keys 
2. <A-j/k> — move lines in visual, normal and insert modes
3. H/L — move buffers (bufferline)

In my config:

1. <C-h/l> — move buffers (bufferline)
2. <A-h/j/k/l> — vim-tmux-navigator
3. H/L — experimental replacement for _ and g_ keys
4. J/K in visual — move lines

This setup in my opinion is better because using A-hjkl for moving splits make
it seemless for neovim terminals, C-l is a terminal clear command, and binding
C-l to moving left inside of terminal mode would break. Keeping A-hjkl this is
not a problem and you can move in all modes no problem. Because i use a lot of
claudecode.nvim plugin this is very important for me cause it launches inside
of a snacks.terminal. Apart from that <C-h/l> instead of H/L allow me to switch
buffers in all modes even in insert mode, and keep normal mode H/L for more
ergonomic binding for first non-blank character of the line and last non-blank
character of the line, which replace $ _ with more comfy alternatives. J/K in
visual for moving lines is also increacibly comfy, it's simple and it works
amazing, I don't have a lot of situations where i need to move lines in insert
mode, and when i do need to move something i'm just quickly going to
visual-line select what i need to move and move it. Also C-j/k are free, they
can be bound to anything else. so i'm still testing out things

