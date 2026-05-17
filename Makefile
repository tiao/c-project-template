BUILD_DIR    ?= build
BUILD_TYPE   ?= Debug
DOCKER_IMAGE ?= c-project-template-dev
USE_DOCKER   ?= 1

IN_DOCKER := $(shell [ -f /.dockerenv ] && echo 1)

.PHONY: all test coverage sanitizers valgrind tidy cppcheck format clean \
        docker-build docker-%

# USE_DOCKER=1 and not inside a container: redirect build/test targets to Docker
ifeq ($(USE_DOCKER)$(IN_DOCKER),1)

all test coverage sanitizers valgrind tidy cppcheck: docker-build
	docker run --rm \
		-v $(shell pwd):/workspace \
		--user $(shell id -u):$(shell id -g) \
		$(DOCKER_IMAGE) make $@ BUILD_DIR=build-docker

else

# Real targets — run here when inside Docker or USE_DOCKER=0
all:
	cmake -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=$(BUILD_TYPE)
	cmake --build $(BUILD_DIR) --parallel

test: all
	ctest --test-dir $(BUILD_DIR) --output-on-failure

coverage:
	cmake -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) -DENABLE_COVERAGE=ON
	cmake --build $(BUILD_DIR) --parallel
	cmake --build $(BUILD_DIR) --target coverage

sanitizers:
	cmake -B $(BUILD_DIR)-san -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) -DENABLE_SANITIZERS=ON
	cmake --build $(BUILD_DIR)-san --parallel
	ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=print_stacktrace=1 \
		ctest --test-dir $(BUILD_DIR)-san --output-on-failure

valgrind:
	cmake -B $(BUILD_DIR)-val -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) -DENABLE_VALGRIND=ON
	cmake --build $(BUILD_DIR)-val --parallel
	ctest --test-dir $(BUILD_DIR)-val --output-on-failure -R valgrind

tidy:
	cmake -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
	cmake --build $(BUILD_DIR) --parallel
	clang-tidy -p $(BUILD_DIR) --warnings-as-errors='*' src/*.c lib/*.c

cppcheck:
	mkdir -p $(BUILD_DIR)/cppcheck-html
	cppcheck \
		--xml --xml-version=2 \
		--enable=all \
		--inconclusive \
		--std=c17 \
		--suppress=missingIncludeSystem \
		--addon=threadsafety \
		--addon=y2038 \
		-I lib/ \
		lib/ src/ \
		2> $(BUILD_DIR)/cppcheck.xml; true
	cppcheck-htmlreport \
		--file=$(BUILD_DIR)/cppcheck.xml \
		--report-dir=$(BUILD_DIR)/cppcheck-html \
		--source-dir=.
	@grep -q 'severity="error"' $(BUILD_DIR)/cppcheck.xml && \
		{ echo "cppcheck: errors found — $(BUILD_DIR)/cppcheck-html/index.html"; exit 1; } || \
		echo "cppcheck: OK — report: $(BUILD_DIR)/cppcheck-html/index.html"

endif

# Always run locally
format:
	clang-format -i src/*.c lib/*.c lib/*.h

clean:
	rm -rf build build-san build-val
	-docker run --rm \
		-v $(shell pwd):/workspace \
		$(DOCKER_IMAGE) \
		rm -rf build-docker build-docker-san build-docker-val 2>/dev/null

docker-build:
	docker build -t $(DOCKER_IMAGE) -f Dockerfile.dev .

docker-%: docker-build
	docker run --rm \
		-v $(shell pwd):/workspace \
		--user $(shell id -u):$(shell id -g) \
		$(DOCKER_IMAGE) make $* BUILD_DIR=build-docker
