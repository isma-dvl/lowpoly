FROM debian:bookworm-slim

ARG GODOT_VERSION=4.7.2

RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		ca-certificates \
		libasound2 \
		libdbus-1-3 \
		libfontconfig1 \
		libgl1 \
		libpulse0 \
		libwayland-client0 \
		libwayland-cursor0 \
		libwayland-egl1 \
		libx11-6 \
		libxcursor1 \
		libxext6 \
		libxfixes3 \
		libxi6 \
		libxinerama1 \
		libxkbcommon0 \
		libxrandr2 \
		libxrender1 \
		passwd \
		unzip \
		wget \
	&& rm -rf /var/lib/apt/lists/*

RUN wget -q "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip" -O /tmp/godot.zip \
	&& echo "cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4  /tmp/godot.zip" | sha256sum -c - \
	&& unzip -q /tmp/godot.zip -d /usr/local/bin \
	&& mv "/usr/local/bin/Godot_v${GODOT_VERSION}-stable_linux.x86_64" /usr/local/bin/godot \
	&& chmod +x /usr/local/bin/godot \
	&& rm /tmp/godot.zip

RUN useradd --system --uid 10001 --create-home --home-dir /home/godot godot

RUN wget -q "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_export_templates.tpz" -O /tmp/godot-templates.tpz \
	&& echo "f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011  /tmp/godot-templates.tpz" | sha256sum -c - \
	&& mkdir -p /tmp/godot-templates /home/godot/.local/share/godot/export_templates/${GODOT_VERSION}.stable \
	&& unzip -q /tmp/godot-templates.tpz -d /tmp/godot-templates \
	&& cp -a /tmp/godot-templates/templates/. /home/godot/.local/share/godot/export_templates/${GODOT_VERSION}.stable/ \
	&& chown -R godot:godot /home/godot/.local/share/godot/export_templates \
	&& rm -rf /tmp/godot-templates /tmp/godot-templates.tpz

WORKDIR /app
COPY --chown=godot:godot . .
RUN mkdir -p /app/build && chown godot:godot /app /app/build

USER godot
RUN godot --headless --path /app --export-release "Linux Server" /app/build/lowpoly-server.x86_64 \
	&& test -s /app/build/lowpoly-server.x86_64

ENV GODOT_SILENCE_ROOT_WARNING=1

CMD ["sh", "-c", "exec /app/build/lowpoly-server.x86_64 --headless -- --server --proxy-tls --map=${MAP:-arena} --mode=${MODE:-0}"]
