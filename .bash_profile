# Load ~/.extra, ~/.bash_prompt, ~/.exports, ~/.aliases and ~/.functions
# ~/.extra can be used for settings you don’t want to commit
for file in ~/.{extra,bash_prompt,exports,aliases,functions,secret,dc}; do
	[ -r "$file" ] && source "$file"
done
unset file

# generic colouriser
GRC=`which grc`
if [ "$TERM" != dumb ] && [ -n "$GRC" ]
    then
        alias colourify="$GRC -es --colour=auto"
        alias configure='colourify ./configure'
        for app in {diff,make,gcc,g++,mtr,ping,traceroute}; do
            alias "$app"='colourify '$app
        done
fi

##
## bash history → centralizzata in ~/proj/dotfiles/.shared
## (sorgente in fondo a questo file, condivisa con Omarchy)
##


##
## Completion…
##

# bash completion.
#if which brew > /dev/null && [ -f "$(brew --prefix)/share/bash-completion/bash_completion" ]; then
#    source "$(brew --prefix)/share/bash-completion/bash_completion";
#elif [ -f /etc/bash_completion ]; then
#    source /etc/bash_completion;
# fi;

if [ -f $(brew --prefix)/etc/bash_completion ]; then
    . $(brew --prefix)/etc/bash_completion
fi

# Enable tab completion for `g` by marking it as an alias for `git`
if type _git &> /dev/null && [ -f /usr/local/etc/bash_completion.d/git-completion.bash ]; then
    complete -o default -o nospace -F _git g;
fi;

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
[ -e "$HOME/.ssh/config" ] && complete -o "default" -o "nospace" -W "$(grep "^Host" ~/.ssh/config | grep -v "[?*]" | cut -d " " -f2)" scp sftp ssh

# Add tab completion for `defaults read|write NSGlobalDomain`
# You could just use `-g` instead, but I like being explicit
complete -W "NSGlobalDomain" defaults


##
## better `cd`'ing
##

# Case-insensitive globbing (used in pathname expansion)
shopt -s nocaseglob;

# Autocorrect typos in path names when using `cd`
shopt -s cdspell;

#
# setup ssh-agent: un solo agent su socket fisso (OpenSSH 10.x non usa piu' /tmp/ssh-*),
# chiave caricata dal portachiavi macOS; inoltrata a mulo con ForwardAgent
#
# in una sessione ssh verso il Mac con agent inoltrato, si usa quello
if [ -z "$SSH_TTY" ] || [ -z "$SSH_AUTH_SOCK" ]; then
  export SSH_AUTH_SOCK="$HOME/.ssh/agent.sock"
  ssh-add -l >/dev/null 2>&1
  if [ $? -eq 2 ]; then   # 2 = nessun agent raggiungibile
    rm -f "$SSH_AUTH_SOCK"
    eval "$(ssh-agent -a "$SSH_AUTH_SOCK" -s)" >/dev/null
  fi
  ssh-add -l >/dev/null 2>&1 || ssh-add --apple-use-keychain ~/.ssh/id_ed25519 </dev/null >/dev/null 2>&1
fi

# z beats cd most of the time.
#   github.com/rupa/z
source ~/proj/z/z.sh

# docker machine
#eval "$(docker-machine env default)"

#aws autocomplete
#complete -C aws_completer aws

#export PATH=/usr/local/lib/python2.7:$PATH

# ansible conf hosts
# export ANSIBLE_HOSTS=$HOME/.ansible/hosts

if [ -f ~/.git-completion.bash ]; then
  source ~/.git-completion.bash
fi

## nvm (node version manager)
export NVM_DIR="$HOME/.nvm"
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion

## pyenv : https://github.com/pyenv/pyenv?tab=readme-ov-file#b-set-up-your-shell-environment-for-pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - bash)"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"

# ClaudeCode
export PATH="$HOME/.local/bin:$PATH"
export PATH="/opt/homebrew/opt/mysql-client@8.0/bin:$PATH"

# Alias/funzioni/history portabili condivisi con Omarchy (sorgi per ultimo,
# così vince sulle impostazioni qui sopra). Vedi README → "Dove vanno le modifiche".
[ -r ~/proj/dotfiles/.shared ] && source ~/proj/dotfiles/.shared
