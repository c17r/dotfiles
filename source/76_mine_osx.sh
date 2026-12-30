is_osx || return 1

function __announce() {
	now=$(date -j "+%D %T")
	say $*
	echo "$now - $*"
}


function say_ping() {
	address=$1
	prev=255

	if [ -z "$2" ]; then
		name=$1
	else
		shift
		name=$*
	fi

	while true; do
		ping -c 1 $address > /dev/null 2>&1
		code=$?

		if [ $code != $prev ]; then
			if [ $code -eq 0 ]; then
				__announce $name is up
			else
				__announce $name is down
			fi
			prev=$code
		fi

		sleep 1
	done
}


function stream() {
	if [ ! "$1" ]; then
		echo "Usage: <twitch username>"
		exit 0
	fi

	[ -d ~/Applications/VLC.app ] && vlc=~/Applications/VLC.app/Contents/MacOS/VLC
	[ -d /Applications/VLC.app ] && vlc=/Applications/VLC.app/Contents/MacOS/VLC

	if [ -z "$vlc" ]; then
		echo "Couldn't find VLC, exiting..."
		exit 1
	fi

	level=best
	[ "$2" ] && level=$2

	streamlink twitch.tv/$1 $level -p "$vlc --auhal-volume 128 --network-caching 500 --file-caching 500" --player-http -v --hls-segment-threads 4 &
}


function finder-show-files() {
	defaults write com.apple.finder AppleShowAllFiles YES
	killall Finder /System/Library/CoreServices/Finder.app
}


function finder-hide-files() {
	defaults write com.apple.finder AppleShowAllFiles NO
	killall Finder /System/Library/CoreServices/Finder.app
}


function osx-clear-dns() {
	sudo dscacheutil -flushcache
	sudo killall -HUP mDNSResponder
}


function osx-restart-dnsmasq() {
	sudo launchctl unload /Library/LaunchDaemons/homebrew.mxcl.dnsmasq.plist
	sudo launchctl load /Library/LaunchDaemons/homebrew.mxcl.dnsmasq.plist
}


function osx-wakeall() {
	# workbookpro
	echo workbookpro is 10.0.14.14
	wakeonlan 14:10:9f:dd:e4:29

	# tvmini
	echo tvmini is 10.0.14.81
	wakeonlan 00:26:b0:de:28:72

	# playbookpro
	echo playbookpro is 10.0.14.15
	wakeonlan b8:f6:b1:19:76:cb
}


function osx-lock() {
	sleep 0.5

	if [[ "$(ioreg -c AppleSmartBattery | grep '"ExternalConnected" = Yes')" ]]; then
	  # Plugged in: start screensaver.
	  open /System/Library/CoreServices/ScreenSaverEngine.app
	else
	  # Battery power: go to lock menu.
	  /System/Library/CoreServices/Menu\ Extras/User.menu/Contents/Resources/CGSession -suspend
	fi
}


function restart-flux() {
	pid=$(ps auxwww | grep -E "[F]lux" | awk '{ print $2 }')
	if [ -n "$pid" ]; then
		echo "Killing flux ($pid)"
		kill -9 $pid

		sleep 1

		open "/Applications/Flux.app"
	fi
}


function osx-alias() {
	[[ -f "$1" ]] && type="file"
	[[ -d "$1" ]] && type="folder"

	if [ -z "$type" ]; then
		echo "Invalid path or unsupported type"
		exit 1
	fi

	osascript <<EOF
	tell application "Finder"
	   make new alias to $type (posix file "$1") at desktop
	end tell
EOF
}


function electron-check() {
	for f in /Applications/*/Contents/Frameworks/Electron\ Framework.framework/Versions/A/Electron\ Framework; do
		app=${f#/Applications/};
		app=${app%%/Contents/*};
		ev=$(rg -a -m1 -o -r '$1' 'Chrome/.*Electron/([0-9]+(\.[0-9]+){1,3})' -- "$f");
		[ -z "$ev" ] && ev=$(rg -a -m1 -o -r '$1' 'Electron/([0-9]+(\.[0-9]+){1,3})' -- "$f");
		if rg -a -q -F "_cornerMask" -- "$f"; then
			echo -e "\033[31m❌ $app \033[2m(Electron ${ev:-})\033[0m";
		else
			echo -e "\033[32m✅ $app \033[2m(Electron ${ev:-})\033[0m";
		fi;
	done
}


function personal-update() {
#		&& header "Updating Gaming Linux" \
#		&& ubuntu-ssh-dist-upgrade gaming-linux \
	header "Local Update" \
		&& brew-update \
		&& header "Updating Sentinel" \
		&& ubuntu-ssh-dist-upgrade sentinel \
		&& header "Updating Crow" \
		&& ubuntu-ssh-dist-upgrade crow \
		&& header "Updating Rosie" \
		&& ubuntu-ssh-dist-upgrade ex.rosie \
		&& header "Updating Paladin" \
		&& openbsd-ssh-update paladin
}


function stay-awake() {
	caffeinate -dimsu
}

function say-loop() {
	counter=1

	while true
	do
		echo $counter
		say $counter
		((counter++))
		sleep 2
	done
}
