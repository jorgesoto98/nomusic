# NoMusic

**[English](#english) | [Español](#español)**

---

## English

Replace Apple Music with Spotify for media keys on macOS.

When you press Play/Pause without an audio app open, macOS launches Apple Music automatically. NoMusic intercepts that launch, closes Apple Music before it fully opens, and plays Spotify instead.

### How it works

Uses `NSWorkspace.willLaunchApplicationNotification` — a native macOS event that fires **before** Apple Music finishes launching. It's event-driven: **zero CPU at idle**, no polling or timers.

### Quick Install (recommended)

1. **Download** the latest `NoMusic-X.Y.Z.pkg` from [Releases](https://github.com/jorgesoto98/nomusic/releases)
2. **Double-click** the `.pkg` file
3. **Follow the installer** — click "Install" and enter your password
4. Done — NoMusic is running in the background for every user on this Mac
5. The first time you press Play, macOS asks for permission to control Spotify: click **Allow**

To uninstall, open **NoMusic Uninstaller** from your Applications folder.

### Opening Apple Music

Hold **Shift** while you open Apple Music and NoMusic leaves it open.

### Requirements

- macOS Catalina (10.15) or later
- Spotify installed (while it isn't, Apple Music works as usual)

### Manual Install (for developers)

Requires [Xcode Command Line Tools](https://developer.apple.com/xcode/resources/).

1. **Install Xcode Command Line Tools** (skip if you already have them):

```bash
xcode-select --install
```

2. **Clone the repository** (click the green **Code** button above, or):

```bash
git clone https://github.com/jorgesoto98/nomusic.git
cd nomusic
```

3. **Run the installer**:

```bash
chmod +x install.sh
./install.sh
```

This compiles the Swift source, copies the binary to `~/.local/bin/`, sets up the LaunchAgent, and starts it.

4. **Verify it's running**:

```bash
launchctl print gui/$(id -u)/com.isdelnorte.nomusic
```

If you see process info and `state = running`, you're good.

### Uninstall

```bash
chmod +x uninstall.sh
./uninstall.sh
```

### Troubleshooting

| Problem | Solution |
|---------|----------|
| `xcode-select: error` | Run `xcode-select --install` and wait for the download |
| Installer says "failed to start" | Check the agent status with `launchctl print gui/$(id -u)/com.isdelnorte.nomusic` |
| Apple Music still opens | Check that Spotify is installed, then run `launchctl print gui/$(id -u)/com.isdelnorte.nomusic` to check status |
| Spotify opens but doesn't play | In System Settings → Privacy & Security → Automation, turn on Spotify for `nomusic` |

**See what NoMusic did in the last hour:**

```bash
/usr/bin/log show --last 1h --predicate 'subsystem == "com.isdelnorte.nomusic"'
```

**Restart the agent:**

```bash
launchctl kickstart -k gui/$(id -u)/com.isdelnorte.nomusic
```

### Files

| File | Description |
|------|-------------|
| `nomusic.swift` | Source code (compiled during installation) |
| `nomusic-Info.plist` | Permission text embedded in the binary |
| `install.sh` | Compiles and installs the binary + LaunchAgent |
| `uninstall.sh` | Removes the manual installation |
| `com.isdelnorte.nomusic.plist` | LaunchAgent template |
| `test.sh` | Pre-release checks: compile, script syntax, plist templates, pkg payload |
| `build-pkg.sh` | Runs `test.sh`, then builds, signs and notarizes the `.pkg` |

---

## Español

Reemplaza Apple Music con Spotify para las teclas multimedia en macOS.

Cuando presionas Play/Pause sin una app de audio abierta, macOS abre Apple Music automáticamente. NoMusic intercepta ese lanzamiento, cierra Apple Music antes de que aparezca y pone a sonar Spotify en su lugar.

### Cómo funciona

Usa `NSWorkspace.willLaunchApplicationNotification`, un evento nativo de macOS que se dispara **antes** de que Apple Music termine de abrir. Trabaja por eventos: **cero CPU en reposo**.

### Instalación rápida (recomendada)

1. **Descarga** el último `NoMusic-X.Y.Z.pkg` de [Releases](https://github.com/jorgesoto98/nomusic/releases)
2. **Haz doble clic** en el archivo `.pkg`
3. **Sigue el instalador**: haz clic en "Instalar" e ingresa tu contraseña
4. Listo: NoMusic está corriendo en segundo plano para todos los usuarios de esta Mac
5. La primera vez que presiones Play, macOS pide permiso para controlar Spotify: haz clic en **Permitir**

Para desinstalar, abre **NoMusic Uninstaller** desde tu carpeta de Aplicaciones.

### Abrir Apple Music

Mantén presionada **Shift** mientras abres Apple Music y NoMusic la deja abierta.

### Requisitos

- macOS Catalina (10.15) o superior
- Spotify instalado (mientras no lo esté, Apple Music funciona como siempre)

### Instalación manual (para desarrolladores)

Requiere [Xcode Command Line Tools](https://developer.apple.com/xcode/resources/).

1. **Instala Xcode Command Line Tools** (omite este paso si ya los tienes):

```bash
xcode-select --install
```

2. **Clona el repositorio** (clic en el botón verde **Code** arriba, o):

```bash
git clone https://github.com/jorgesoto98/nomusic.git
cd nomusic
```

3. **Ejecuta el instalador**:

```bash
chmod +x install.sh
./install.sh
```

Esto compila el código Swift, copia el binario a `~/.local/bin/`, configura el LaunchAgent y lo activa.

4. **Verifica que está corriendo**:

```bash
launchctl print gui/$(id -u)/com.isdelnorte.nomusic
```

Si ves la información del proceso y `state = running`, todo está bien.

### Desinstalación

```bash
chmod +x uninstall.sh
./uninstall.sh
```

### Solución de problemas

| Problema | Solución |
|----------|----------|
| `xcode-select: error` | Ejecuta `xcode-select --install` y espera a que descargue |
| El instalador dice "failed to start" | Revisa el estado del agente con `launchctl print gui/$(id -u)/com.isdelnorte.nomusic` |
| Apple Music sigue abriéndose | Confirma que Spotify está instalado y ejecuta `launchctl print gui/$(id -u)/com.isdelnorte.nomusic` para ver el estado |
| Spotify abre pero no suena | En Ajustes del Sistema → Privacidad y seguridad → Automatización, activa Spotify para `nomusic` |

**Ver qué hizo NoMusic en la última hora:**

```bash
/usr/bin/log show --last 1h --predicate 'subsystem == "com.isdelnorte.nomusic"'
```

**Reiniciar el agente:**

```bash
launchctl kickstart -k gui/$(id -u)/com.isdelnorte.nomusic
```

### Archivos

| Archivo | Descripción |
|---------|-------------|
| `nomusic.swift` | Código fuente (se compila durante la instalación) |
| `nomusic-Info.plist` | Texto del permiso, incrustado en el binario |
| `install.sh` | Compila e instala el binario + LaunchAgent |
| `uninstall.sh` | Elimina la instalación manual |
| `com.isdelnorte.nomusic.plist` | Plantilla del LaunchAgent |
| `test.sh` | Revisiones antes de publicar: compilación, sintaxis de scripts, plantillas de plist, contenido del pkg |
| `build-pkg.sh` | Corre `test.sh` y luego compila, firma y notariza el `.pkg` |
