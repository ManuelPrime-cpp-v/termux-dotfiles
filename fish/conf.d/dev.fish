if status is-interactive
    function py
        python3 $argv
    end

    function ccr
        if test (count $argv) -lt 1
            echo "Usage: ccr <file.cpp|file.c> [extra_flags]"
            return 1
        end
        set -l src $argv[1]
        set -l out "$PREFIX/tmp/ccr_out"
        set -l extra $argv[2..-1]
        switch $src
            case "*.c"
                clang -Wall -Wextra -std=c17 $extra $src -o $out; and $out
            case "*"
                clang++ -Wall -Wextra -std=c++20 $extra $src -o $out; and $out
        end
    end
end
