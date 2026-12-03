.PHONY: build run dev install release

install:
	npm install

build:
	npm run build

run:
	npm start

dev:
	npm run dev

# Slipp main til produksjon (fast-forward av origin/production, med sjekker og bekreftelse)
release:
	@./scripts/release.sh
