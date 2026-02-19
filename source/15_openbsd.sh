
function openbsd-ssh-update() {
	ssh $1 'doas bash -c "(syspatch || [ $? -eq 2 ]) && (pkg_add -Uu)"'
}
