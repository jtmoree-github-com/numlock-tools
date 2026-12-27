#!/bin/bash

check() {
    return 0
}

depends() {
    return 0
}

install() {
    inst_multiple setleds
    inst_simple /etc/default/numlock-tools
    inst_simple /usr/lib/numlock-tools/numlock-apply.sh
    inst_hook cmdline 91 "$moddir/numlock-tools.sh"
}
