build:
	rm -rf stopwatch.plasmoid && sh build.sh

build-raw:
	rm -rf stopwatch.plasmoid && zip -r stopwatch.plasmoid metadata.json contents po

test:
	kbuildsycoca6 && /usr/bin/systemctl --user restart plasma-plasmashell
