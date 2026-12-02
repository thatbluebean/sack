
set -l commands add peek dump rummage shake weigh help

complete -c sack -f

complete -c sack -n "not __fish_seen_subcommand_from $commands" -a add -d "Stuff files into the sack (cut, not copy)"
complete -c sack -n "not __fish_seen_subcommand_from $commands" -a peek -d "Look at the top 3 items in the sack"
complete -c sack -n "not __fish_seen_subcommand_from $commands" -a dump -d "Pour everything out into the current directory"
complete -c sack -n "not __fish_seen_subcommand_from $commands" -a rummage -d "Pull one random item out into the current directory"
complete -c sack -n "not __fish_seen_subcommand_from $commands" -a shake -d "Shuffle the sack"
complete -c sack -n "not __fish_seen_subcommand_from $commands" -a weigh -d "Count what's in the sack"
complete -c sack -n "not __fish_seen_subcommand_from $commands" -a help -d "Show help"

complete -c sack -n "__fish_seen_subcommand_from add" -F

complete -c sack -s h -l help -d "Show help"
complete -c sack -s v -l version -d "Show the version"
