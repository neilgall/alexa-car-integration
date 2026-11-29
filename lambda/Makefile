# Builds the Alexa-facing Lambda zip. Deployment is done by Terraform (infra/).
# Dependencies come from the `lambda` dependency group in ../pyproject.toml,
# installed for the Lambda runtime's platform rather than this machine's.
ZIP := build/lambda_function.zip
PKG := build/packages.zip
SRC := lambda_function.py
PY_VERSION := 3.12
PLATFORM := x86_64-manylinux2014

.PHONY: all clean
all: $(ZIP)

clean:
	rm -rf build package

build/lambda-requirements.txt: ../pyproject.toml ../uv.lock
	mkdir -p build
	uv export --project .. --frozen --only-group lambda --no-hashes --no-emit-project -o $@

package/.installed: build/lambda-requirements.txt
	rm -rf package
	uv pip install --compile-bytecode --python-platform $(PLATFORM) --python-version $(PY_VERSION) \
		--target package -r build/lambda-requirements.txt
	touch $@

$(PKG): package/.installed
	mkdir -p build
	rm -f $@
	cd package && zip -qr ../$@ .

$(ZIP): $(PKG) $(SRC)
	mkdir -p build
	cp -f $(PKG) $@
	zip -q $@ $(SRC)
