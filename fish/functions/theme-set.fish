function theme-set --description "Aplica tema Material You com matugen no MangoWM e foot"
    if test (count $argv) -lt 1
        echo "Uso: theme-set /caminho/para/wallpaper.jpg"
        return 1
    end

    set wallpaper $argv[1]
    matugen image -m dark -t scheme-tonal-spot "$wallpaper"
    or return $status

    if type -q mangowc
        mangowc -r 2>/dev/null
    end

    echo "Tema atualizado! Novas janelas do foot já usam ~/.config/foot/colors.ini."
end
