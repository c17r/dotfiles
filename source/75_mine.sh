[ -d ~/bin ] || mkdir ~/bin
export PATH="$HOME/bin:$(path_remove $HOME/bin)"

export PATH="$HOME/.local/bin:$(path_remove $HOME/.local/bin)"


function hr() {
	marker="="
	[[ -n $1 ]] && marker=$1
	marker_size=${#marker};

	for (( char_index=0; char_index<${marker_size}; char_index++ ))
	do
		current=${marker:char_index:1}
		line=''
		columns=$(tput cols)

		for (( i=1; i<columns; i++ ))
		do
			line+="${current}"
		done

		echo $line
	done
}


function header() {
	word=$1
	word_size=${#word};

	line=''
	for (( i=1; i<=word_size; i++ )); do
		line+="="
	done

	echo ""
	echo $word
	echo $line
}


function calc() {
	echo "scale=2;$*" | bc
}


function pyn() {
	pid=$(ps auxwww | awk '/[j]upyter/ { print $2 }')

	case "$1" in
		stop)
			if [ -n "$pid" ]
			then
				kill $pid
			fi
			;;
		*)

			case "$2" in
				lab)
					style=lab
					;;
				*)
					style=notebook
					;;
			esac

			if [ -z "$pid" ]
			then
				mkdir -p ~/odrive/Box/Sync/ipython-notebook/
				pushd ~/odrive/Box/Sync/ipython-notebook/
				nohup jupyter notebook --no-browser < /dev/null > /dev/null 2>&1 &
				popd
			fi
			open http://localhost:8888
			;;
	esac
}

function no-comments() {
	egrep "^[^#]" $*
}
