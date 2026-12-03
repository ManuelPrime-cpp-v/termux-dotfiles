if status is-interactive
    if test -d /data/data/com.termux
        if not test -d ~/storage
            termux-setup-storage
        end

        function dotsync
            bash ~/dotfiles/sync.sh $argv
        end

        function rsu
            if test (count $argv) -eq 0
                su -c "PATH=$PREFIX/bin:\$PATH exec bash"
            else
                su -c "PATH=$PREFIX/bin:\$PATH $argv"
            end
        end

        function pkg
            command pkg $argv
            if contains -- $argv[1] install upgrade up
                mkdir -p ~/dotfiles/packages
                pkg list-installed > ~/dotfiles/packages/pkglist.txt
            end
        end

        if test -d ~/dotfiles/.git
            set -l dirty (git -C ~/dotfiles status --porcelain 2>/dev/null)
            set -l ahead (git -C ~/dotfiles rev-list --count @{u}..HEAD 2>/dev/null)
            if test -n "$dirty"; or test "$ahead" -gt 0 2>/dev/null
                echo "dotfiles: uncommitted/unpushed changes in ~/dotfiles (run dotsync)"
            end
        end
    end
end
