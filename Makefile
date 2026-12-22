default: build

build:
	@ dart packages/journal/bin/build.dart

serve:
	@ dart packages/journal/bin/build.dart --serve

# Run the server and enable the design testing pages. Use this when iterating
# on the design of the blog itself.
design:
	@ dart packages/journal/bin/build.dart --serve --design

# Remove all build outputs and intermediate files.
clean:
	@ rm -rf build

.PHONY: build clean serve test
