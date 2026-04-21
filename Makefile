x64:
	docker build --platform linux/amd64 --build-arg ARCH=x86_64 --pull -t ttclient:amd64 .

arm64:
	docker build --platform linux/arm64 --build-arg ARCH=aarch64 --pull -t ttclient:arm64 .

export: arm64
	docker save ttclient:arm64 -o ttclient-arm64.tar