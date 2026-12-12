function fish_prompt
    set_color 60ebf0
    echo -n (whoami)
    set_color normal
    echo -n '@'
    set_color 559bf0
    echo -n (hostname)
    set_color normal
    echo -n ' '
    set_color e9f2fc
    echo -n (prompt_pwd)
    set_color normal
    echo -n '> '
end
