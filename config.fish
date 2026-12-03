
function pushlap
    if test (count $argv) -lt 1
        echo "Usage: pushlap <local_path> [remote_dir]"
        return 1
    end
    set -l dest "~/transfer/"
    if test (count $argv) -ge 2
        set dest $argv[2]
    end
    scp -r $argv[1] probook:$dest
end

function pulllap
    if test (count $argv) -lt 1
        echo "Usage: pulllap <remote_path> [local_dir]"
        return 1
    end
    set -l dest "."
    if test (count $argv) -ge 2
        set dest $argv[2]
    end
    scp -r probook:$argv[1] $dest
end
