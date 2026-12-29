CRYSTAL ?= crystal
.PHONY: build test demo grafico serve assets check clean
build:
	$(CRYSTAL) build src/main.cr -o bin/ara6080-bin
test:
	$(CRYSTAL) spec
demo:
	./bin/ara6080 demo
grafico:
	./bin/ara6080 grafico assets/grafico.svg
serve:
	./bin/ara6080 serve
assets:
	python3 tools/make_assets.py
check:
	$(CRYSTAL) tool format --check src spec
	$(CRYSTAL) spec
	./bin/ara6080 demo
	./bin/ara6080 grafico /tmp/ara6080-grafico.svg
	diff assets/grafico.svg /tmp/ara6080-grafico.svg
	$(CRYSTAL) build src/main.cr -o /tmp/ara6080-bin
clean:
	rm -f bin/ara6080-bin
