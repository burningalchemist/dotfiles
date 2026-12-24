status is-interactive; or exit

set -q KUBE_PS1_BINARY; or set -g KUBE_PS1_BINARY kubectl
set -q KUBE_PS1_SYMBOL_ENABLE; or set -g KUBE_PS1_SYMBOL_ENABLE true
set -q _KUBE_PS1_SYMBOL_DEFAULT; or set -g _KUBE_PS1_SYMBOL_DEFAULT \u2388
set -q KUBE_PS1_SYMBOL_PADDING; or set -g KUBE_PS1_SYMBOL_PADDING false
set -q KUBE_PS1_SYMBOL_USE_IMG; or set -g KUBE_PS1_SYMBOL_USE_IMG false
set -q KUBE_PS1_SYMBOL_OC_IMG; or set -g KUBE_PS1_SYMBOL_OC_IMG false
set -q _KUBE_PS1_SYMBOL_OC; or set -g _KUBE_PS1_SYMBOL_OC \ue7b7

set -q KUBE_PS1_NS_ENABLE; or set -g KUBE_PS1_NS_ENABLE true
set -q KUBE_PS1_CONTEXT_ENABLE; or set -g KUBE_PS1_CONTEXT_ENABLE true
set -q KUBE_PS1_PREFIX; or set -g KUBE_PS1_PREFIX "("
set -q KUBE_PS1_SEPARATOR; or set -g KUBE_PS1_SEPARATOR "|"
set -q KUBE_PS1_DIVIDER; or set -g KUBE_PS1_DIVIDER ":"
set -q KUBE_PS1_SUFFIX; or set -g KUBE_PS1_SUFFIX ")"

set -q KUBE_PS1_SYMBOL_COLOR; or set -g KUBE_PS1_SYMBOL_COLOR blue
set -q KUBE_PS1_CTX_COLOR; or set -g KUBE_PS1_CTX_COLOR red
set -q KUBE_PS1_NS_COLOR; or set -g KUBE_PS1_NS_COLOR cyan
set -q KUBE_PS1_BG_COLOR; or set -g KUBE_PS1_BG_COLOR ""
set -q KUBE_PS1_PREFIX_COLOR; or set -g KUBE_PS1_PREFIX_COLOR ""
set -q KUBE_PS1_SUFFIX_COLOR; or set -g KUBE_PS1_SUFFIX_COLOR ""

set -q KUBE_PS1_CLUSTER_FUNCTION; or set -g KUBE_PS1_CLUSTER_FUNCTION ""
set -q KUBE_PS1_NAMESPACE_FUNCTION; or set -g KUBE_PS1_NAMESPACE_FUNCTION ""

set -g _KUBE_PS1_KUBECONFIG_CACHE "$KUBECONFIG"
set -g _KUBE_PS1_DISABLE_PATH "$HOME/.kube/kube-ps1/disabled"
set -g _KUBE_PS1_LAST_TIME 0
set -g _KUBE_PS1_CFGFILES_READ_CACHE ""
set -g KUBE_PS1_CONTEXT ""
set -g KUBE_PS1_NAMESPACE ""

if test -f "$_KUBE_PS1_DISABLE_PATH"
    set -g KUBE_PS1_ENABLED off
else if not set -q KUBE_PS1_ENABLED
    set -g KUBE_PS1_ENABLED on
end

function _kube_ps1_kubeconfigs
    set -l raw "$KUBECONFIG"
    test -z "$raw"; and set raw "$HOME/.kube/config"
    string split : -- "$raw"
end

function _kube_ps1_file_newer_than --argument-names file check_time
    test -r "$file"; or return 1
    set -l mtime ""
    if stat -c "%s" /dev/null >/dev/null 2>&1
        set mtime (command stat -L -c %Y -- "$file" 2>/dev/null)
    else
        set mtime (command stat -L -f %m -- "$file" 2>/dev/null)
    end
    test -n "$mtime"; and test "$mtime" -gt "$check_time"
end

function _kube_ps1_get_context
    if test "$KUBE_PS1_CONTEXT_ENABLE" = true
        set -g KUBE_PS1_CONTEXT (command $KUBE_PS1_BINARY config current-context 2>/dev/null)
        test -z "$KUBE_PS1_CONTEXT"; and set -g KUBE_PS1_CONTEXT "N/A"
        if test -n "$KUBE_PS1_CLUSTER_FUNCTION"
            set -g KUBE_PS1_CONTEXT ($KUBE_PS1_CLUSTER_FUNCTION "$KUBE_PS1_CONTEXT")
        end
    end
end

function _kube_ps1_get_ns
    if test "$KUBE_PS1_NS_ENABLE" = true
        set -g KUBE_PS1_NAMESPACE (command $KUBE_PS1_BINARY config view --minify --output 'jsonpath={..namespace}' 2>/dev/null)
        test -z "$KUBE_PS1_NAMESPACE"; and set -g KUBE_PS1_NAMESPACE "N/A"
        if test -n "$KUBE_PS1_NAMESPACE_FUNCTION"
            set -g KUBE_PS1_NAMESPACE ($KUBE_PS1_NAMESPACE_FUNCTION "$KUBE_PS1_NAMESPACE")
        end
    end
end

function _kube_ps1_get_context_ns
    set -g _KUBE_PS1_LAST_TIME (command date +%s)
    test -z "$KUBE_PS1_CONTEXT"; and set -g KUBE_PS1_CONTEXT "N/A"
    test -z "$KUBE_PS1_NAMESPACE"; and set -g KUBE_PS1_NAMESPACE "N/A"

    set -l cache ""
    for conf in (_kube_ps1_kubeconfigs)
        if test -r "$conf"
            set cache "$cache:$conf"
        end
    end
    set -g _KUBE_PS1_CFGFILES_READ_CACHE "$cache"

    _kube_ps1_get_context
    _kube_ps1_get_ns
end

function _kube_ps1_prompt_update --on-event fish_prompt
    test "$KUBE_PS1_ENABLED" = off; and return

    if not type -q "$KUBE_PS1_BINARY"
        set -g KUBE_PS1_CONTEXT "BINARY-N/A"
        set -g KUBE_PS1_NAMESPACE "N/A"
        return
    end

    if test "$KUBECONFIG" != "$_KUBE_PS1_KUBECONFIG_CACHE"
        set -g _KUBE_PS1_KUBECONFIG_CACHE "$KUBECONFIG"
        _kube_ps1_get_context_ns
        return
    end

    set -l config_file_cache ""
    for conf in (_kube_ps1_kubeconfigs)
        test -r "$conf"; or continue
        set config_file_cache "$config_file_cache:$conf"
        if _kube_ps1_file_newer_than "$conf" "$_KUBE_PS1_LAST_TIME"
            _kube_ps1_get_context_ns
            return
        end
    end

    if test "$config_file_cache" != "$_KUBE_PS1_CFGFILES_READ_CACHE"
        _kube_ps1_get_context_ns
    end
end

function kubeon
    switch "$argv[1]"
        case -h --help
            echo "Toggle kube-ps1 prompt on"
            echo "Usage: kubeon [-g | --global] [-h | --help]"
            return 0
        case -g --global
            rm -f -- "$_KUBE_PS1_DISABLE_PATH"
        case ''
            # no args
        case '*'
            echo "error: unrecognized flag $argv[1]" >&2
            return 1
    end
    set -g KUBE_PS1_ENABLED on
end

function kubeoff
    switch "$argv[1]"
        case -h --help
            echo "Toggle kube-ps1 prompt off"
            echo "Usage: kubeoff [-g | --global] [-h | --help]"
            return 0
        case -g --global
            mkdir -p -- (dirname -- "$_KUBE_PS1_DISABLE_PATH")
            touch -- "$_KUBE_PS1_DISABLE_PATH"
        case ''
            # no args
        case '*'
            echo "error: unrecognized flag $argv[1]" >&2
            return 1
    end
    set -g KUBE_PS1_ENABLED off
end
