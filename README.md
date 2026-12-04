<div align="center">

<img src="assets/logo.svg" width="560" alt="Termuxify">

**Make your Termux beautiful in a few taps**

![version](https://img.shields.io/badge/version-0.0.1-ff5f9e?style=for-the-badge)
![platform](https://img.shields.io/badge/platform-Termux-7a5cff?style=for-the-badge&logo=android&logoColor=white)
![shell](https://img.shields.io/badge/shell-bash-00e5ff?style=for-the-badge&logo=gnubash&logoColor=black)
![license](https://img.shields.io/github/license/<your-username>/termuxify?style=for-the-badge&color=50fa7b)

[Screenshot](#-screenshot) •
[Features](#-features) •
[Install](#-installation) •
[Usage](#-usage) •
[FAQ](#-faq) •
[Roadmap](#-roadmap)

</div>

---

## 📸 Screenshot

<div align="center">

<img src="screenshots/preview.png" width="320" alt="Termuxify main menu">

</div>

---

## 🚀 Features

| | Feature | Details |
|---|---|---|
| 🎨 | **Color schemes** | 8 built-in themes with live preview |
| 🧪 | **Custom theme builder** | Create your own, import from file or URL, export to share |
| 🔠 | **Nerd Fonts** | JetBrainsMono, FiraCode, Hack, Meslo, Cascadia, Iosevka, UbuntuMono |
| 💲 | **Prompt styles** | minimal, classic, git, two-line, powerline, hacker, Starship |
| 🌄 | **20+ banners** | figlet, matrix rain, hacker boot, typewriter, clock, random per session |
| 📱 | **Android info** | Robot + device details, neofetch-style |
| 🧾 | **Info card** | Pick exactly which fields to show (device, API, RAM, battery, IP...) |
| 👻 | **ASCII art gallery** | ghost, cat, rocket, tux, robot, heart, coffee, hoodie, android |
| 🐚 | **Zsh setup** | Oh My Zsh + autosuggestions + syntax highlighting |
| 🧰 | **Basic tools installer** | git, python, nodejs, vim, htop, nmap and more, with ✔ / ○ status |
| 🎹 | **Extra keys** | Developer / hacker / minimal presets, cursor style, bell off |
| ⚡ | **One-click presets** | Hacker, Modern Dev, Cozy |
| 💾 | **Backup & restore** | Safe to experiment, reset anytime |

### 🎨 Built-in themes

`Dracula` · `Nord` · `Gruvbox` · `Tokyo Night` · `Catppuccin Mocha` · `One Dark` · `Hacker Green` · `Cyberpunk`

### ⚡ Presets

| Preset | Theme | Prompt | Banner | Font |
|---|---|---|---|---|
| **Hacker** | Hacker Green | hacker | boot sequence | FiraCode |
| **Modern Dev** | Tokyo Night | two-line | info card | JetBrainsMono |
| **Cozy** | Catppuccin Mocha | git | big clock | Meslo |

---

## 📦 Installation

> Install Termux from **F-Droid** or **GitHub**. The Play Store version is outdated.

```bash
pkg update && pkg upgrade -y
pkg install -y git
git clone https://github.com/<your-username>/termuxify
cd termuxify
bash termuxify.sh
```

Optional: make it a command you can run from anywhere.

```bash
cp termuxify.sh $PREFIX/bin/termuxify && chmod +x $PREFIX/bin/termuxify
termuxify
```

---

## 🕹 Usage

Run `bash termuxify.sh` and press a number. No Enter needed on the main menu.

| Key | Menu | What it does |
|:---:|---|---|
| `1` | 🎨 Color schemes | Apply, randomize, create, import, export themes |
| `2` | 🔠 Nerd fonts | Download and apply a font |
| `3` | 💲 Prompt styles | Change your shell prompt |
| `4` | 🌄 Banners | Welcome screen shown when Termux opens |
| `5` | 🎹 Extra keys | Keyboard row, cursor, bell |
| `6` | ⚡ Presets | A full look in one tap |
| `7` | 💾 Backup | Backup, restore, reset |
| `8` | 🐚 Zsh setup | Oh My Zsh, plugins, themes |
| `9` | 🧰 Basic tools | Install common commands by category |
| `0` | 👋 Exit | |

> 💡 Restart Termux after changing fonts, prompts or banners.

### 📋 What gets installed

Termuxify installs things only when you use a feature that needs them.

| Feature | Packages |
|---|---|
| Fonts | `curl`, `unzip` |
| Figlet banners | `figlet`, `ruby` + `lolcat` (rainbow) |
| Matrix / Fastfetch / Cowsay | `cmatrix`, `fastfetch`, `fortune`, `cowsay` |
| Zsh | `zsh`, Oh My Zsh, 2 plugins |
| Starship prompt | `starship` |
| Battery in info card | `termux-api` + the **Termux:API** app |

Themes, most prompts and the ASCII art banners need nothing extra.

---

## ❓ FAQ

<details>
<summary><b>My font or prompt did not change</b></summary>

Close Termux completely and open it again. Fonts and prompts apply to new sessions.
</details>

<details>
<summary><b>The powerline prompt shows broken symbols</b></summary>

It needs a Nerd Font. Open **Nerd fonts** (key `2`) and pick one, then restart Termux.
</details>

<details>
<summary><b>Battery is missing from the info card</b></summary>

Run `pkg install termux-api` and install the **Termux:API** app. Then enable Battery in **Banners → Customize info fields**.
</details>

<details>
<summary><b>How do I go back to the default look?</b></summary>

Open **Backup** (key `7`) and choose **Reset everything to default**. It makes a backup first.
</details>

<details>
<summary><b>How do I uninstall it completely?</b></summary>

```bash
sed -i '/# >>> termuxify >>>/,/# <<< termuxify <<</d' ~/.bashrc ~/.zshrc 2>/dev/null
rm -rf ~/.termuxify
```
Then reset colors and font from the Backup menu first if you want the stock look.
</details>

<details>
<summary><b>Does it work outside Termux?</b></summary>

It is built for Termux. Some parts (colors, prompts) may work elsewhere, but it is not supported.
</details>

---

## 🗺 Roadmap

- [x] Color schemes + custom theme builder
- [x] Nerd Fonts, prompts, 20+ banners
- [x] Zsh + Oh My Zsh setup
- [x] Basic tools installer
- [x] Android info banner
- [ ] Favorites: save a full look under a name
- [ ] Arrow-key menu navigation
- [ ] Bangla / English menu language
- [ ] Security tools menu
- [ ] More themes and banners from the community

---

## 🤝 Contributing

New themes, banners and ideas are very welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

If Termuxify made your terminal nicer, a ⭐ on the repo helps a lot.

## 📄 License

See the [LICENSE](LICENSE) file.

---

<div align="center">

Created with ❤️ by **Nabil Rahman** · [NabilTechVerse](https://nabiltechverse.blogspot.com)

</div>
