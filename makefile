IMAGE_NAME = dev-env
LANGS_ZIG = zig@0.15.1 zls@0.15.0
LANGS_GLEAM = erlang@28.2 gleam@1.13.0

# 安装 ruby 前, ubuntu 需要安装一系列的包
LANGS_ROR = ruby@3.4.7
# 安装完 ruby 后, 需要安装 rails

.PHONY: build-img

build-img:
	docker build -t $(IMAGE_NAME) .

zig:
	docker run -it \
		--name "mise-zig-dev" \
		-e ENV_LANGS="$(LANGS_ZIG)" \
		-e SCRIPT_LIST="hello_test" \
		-v /root/.cache/mise:/root/.cache/mise \
		-v /root/.local/share/mise:/root/.local/share/mise \
		-v $(CURDIR)/mise_post_script:/opt/scripts/mise_post \
		$(IMAGE_NAME)
