if status is-interactive
    set -g fish_greeting ""

    if set -q TERMUX_VERSION; or test -d /data/data/com.termux
        set -gx EDITOR micro
        set -gx VISUAL micro

        function dotsync
            bash "$HOME/dotfiles/sync.sh" $argv
        end

        function rsu
            set -l cmd (string escape -- $argv)
            su -c "PATH=$PREFIX/bin:\$PATH $cmd"
        end

        function pkg --wraps pkg
            command pkg $argv
            set -l rc $status
            if test $rc -eq 0; and contains -- $argv[1] install uninstall upgrade up
                if test -d "$HOME/dotfiles"
                    command pkg list-installed 2>/dev/null | cut -d"/" -f1 | sort -u > "$HOME/dotfiles/pkglist.txt"
                end
            end
            return $rc
        end

        if command -v git >/dev/null 2>&1; and test -d "$HOME/dotfiles/.git"
            set -l dirty (git -C "$HOME/dotfiles" status --porcelain 2>/dev/null)
            set -l ahead (git -C "$HOME/dotfiles" rev-list --count "@{u}..HEAD" 2>/dev/null)
            if test -n "$dirty"; or begin; test -n "$ahead"; and test "$ahead" -gt 0; end
                echo "dotfiles: uncommitted/unpushed changes in ~/dotfiles (run dotsync)"
            end
        end
    end
end
