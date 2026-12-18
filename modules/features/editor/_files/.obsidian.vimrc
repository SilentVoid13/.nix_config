unmap <Space>

vmap <Space>cp "+y<CR>

exmap switcher obcommand switcher:open
exmap jump_closest obcommand templater-obsidian:Resources/Templates/Scripts/jump_to_closest.md
exmap daily_note obcommand templater-obsidian:Resources/Templates/Scripts/daily_note.md
exmap toggle_checkbox obcommand templater-obsidian:Resources/Templates/Scripts/toggle_checkbox.md
exmap floatsearch obcommand float-search:search-obsidian-globally-state

nmap <Space>ro :switcher<CR>
nmap <Space>fs :floatsearch<CR>
nmap gd :jump_closest<CR>
nmap <Space>rd :daily_note<CR>
nmap <Space>rl :toggle_checkbox<CR>

exmap tp_insert obcommand templater-obsidian:insert-templater
exmap tp_create obcommand templater-obsidian:Resources/Templates/Scripts/create_note.md

map <Space>ri :tp_insert<CR>
map <Space>re :tp_create<CR>

"exmap focusRight obcommand editor:focus-right
"exmap focusLeft obcommand editor:focus-left
"exmap focusTop obcommand editor:focus-top
"exmap focusBottom obcommand editor:focus-bottom
"exmap splitVertical obcommand workSpace:split-vertical
"exmap splitHorizontal obcommand workSpace:split-horizontal
"exmap only obcommand workSpace:close-others
"nmap <C-w>h :focusLeft
"nmap <C-w>j :focusBottom
"nmap <C-w>k :focusTop
"nmap <C-w>l :focusRight
"nmap <C-w>v :splitVertical
"nmap <C-w>s :splitHorizontal
"nmap <C-w>o :only

exmap back obcommand app:go-back
exmap forward obcommand app:go-forward

nmap <C-l> :nohl<CR>
nmap <C-o> :back<CR>
nmap <C-i> :forward<CR>

exmap close obcommand workSpace:close

nmap ZZ :close<CR>
nmap ZQ :close<CR>
