function nvim-options --description 'Write ~/.config/nvim/lua/options.lua with the mise Python, Node, Ruby, Perl and Go paths'
    argparse u/update -- $argv
    or return

    if set -ql _flag_u
        mise upgrade --yes python node ruby perl go
    end

    set -l lua $HOME/.config/nvim/lua/options.lua
    mkdir -p (path dirname $lua)
    echo -n >$lua

    if set -l py (mise which python 2>/dev/null)
        $py -m pip install --quiet --upgrade pynvim
        echo "vim.g.python3_host_prog = '$py'" >>$lua
    end
    if mise which node &>/dev/null
        mise exec node -- npm install --global --silent neovim
        echo "vim.g.node_host_prog = '"(mise exec node -- npm root --global)"/neovim/bin/cli.js'" >>$lua
    end
    if mise which ruby &>/dev/null
        mise exec ruby -- gem install --silent neovim
        echo "vim.g.ruby_host_prog = '"(mise which neovim-ruby-host)"'" >>$lua
    end
    if set -l perl (mise which perl 2>/dev/null)
        mise exec perl -- sh -c 'command -v cpanm >/dev/null || curl -fsSL https://cpanmin.us | perl - --notest --quiet App::cpanminus'
        mise exec perl -- cpanm --notest --quiet Neovim::Ext
        echo "vim.g.perl_host_prog = '$perl'" >>$lua
    end
    if set -l go (mise which go 2>/dev/null)
        echo "vim.env.PATH = '"(path dirname $go)":"(mise exec go -- go env GOPATH)"/bin:' .. vim.env.PATH" >>$lua
    end
end
