
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh \
	&& sh install.sh \
	&& rm install.sh

export BLOOD_BIN_PATH=$HOME/.blood/bin

export PATH="$BLOOD_BIN_PATH:$(path_remove $BLOOD_BIN_PATH)"
