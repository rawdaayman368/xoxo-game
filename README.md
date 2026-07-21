# 🐍 Console Snake

> A terminal-based Snake game written in **C++** with background music support.

**Author:** Rawda Ayman

---

## 📖 Introduction

**Console Snake** is a classic Snake game that runs entirely in the terminal. It was built using **C++11** and leverages two powerful libraries:

- **[libncurses](https://invisible-island.net/ncurses/)** — A terminal UI library that allows rendering text-based interfaces in a terminal-independent manner.
- **[libcplayer (Console-Player)](https://github.com/leehom0123/Console-Player)** — A lightweight audio player library used to play background music (BGM) during gameplay.

The game features a **leaderboard**, **dynamic difficulty scaling**, and support for **custom audio tracks**.

---

## ✨ Features

- 🎮 Classic Snake gameplay in the terminal
- 🎵 Background music with support for `.wav`, `.ogg`, and `.flac` formats
- 🏆 Persistent leaderboard (top 3 scores saved to `record.dat`)
- 📈 Auto difficulty increase every 5 points
- 🐳 Docker support for easy cross-platform execution
- 🎵 Custom BGM — bring your own soundtrack!

---

## 🗂️ Project Structure

```
Console-Snake/
├── audios/
│   └── bgm.wav              # Default background music
├── docker/
│   └── snake.Dockerfile     # Docker image definition
├── include/                 # Header files
├── lib/                     # Library files
├── modules/
│   └── Console-Player/      # Audio player submodule (libcplayer)
├── src/
│   ├── CMakeLists.txt
│   ├── main.cpp             # Entry point
│   ├── game.cpp / game.h    # Core game logic & rendering
│   └── snake.cpp / snake.h  # Snake movement & body management
├── bin/                     # Compiled binary output
├── build/                   # CMake build directory
├── record.dat               # Saved leaderboard scores
└── CMakeLists.txt           # Root build configuration
```

---

## 🚀 Getting Started

### Option 1 — Docker (Recommended)

The easiest way to run the game without manual dependency installation.

**1. Build the Docker image:**
```bash
docker build -f docker/snake.Dockerfile --no-cache --tag=snake:0.0.1 .
```

**2. Run the container:**
```bash
docker run -it --rm --device /dev/snd -v $(pwd):/mnt snake:0.0.1
```

> ⚠️ The `--device /dev/snd` flag is required to pass the host's audio device into the container for music playback.

---

### Option 2 — Build from Source

**1. Install dependencies (Ubuntu/Debian):**
```bash
sudo apt-get install libncurses-dev libsndfile-dev libasound2-dev
```

**2. Clone the repository with submodules:**
```bash
git clone --recurse-submodules https://github.com/your-username/Console-Snake.git
cd Console-Snake
```

**3. Configure and build:**
```bash
mkdir build && cd build
cmake ..
make
make install
```

The compiled binary will be placed in the `bin/` directory.

---

## 🎮 How to Play

### Run with default background music:
```bash
cd bin/
./main
```

### Run with a custom audio track:
```bash
cd bin/
./main /path/to/your/music.wav
```

> Supported audio formats: **`.wav`**, **`.ogg`**, **`.flac`**

---

## 🕹️ Game Controls

| Key | Action |
|-----|--------|
| `↑` / `W` | Move Up |
| `↓` / `S` | Move Down |
| `←` / `A` | Move Left |
| `→` / `D` | Move Right |
| `Q` | Quit Game |

---

## 📜 Game Rules

1. Control the snake to eat food (`#`) on the board.
2. Each food item eaten awards **+1 point**.
3. Difficulty (snake speed) increases every **5 points**.
4. The game ends if the snake collides with a wall or itself.
5. Top **3 scores** are saved to `record.dat` and displayed in the leaderboard.

---

## 🛠️ Dependencies

| Library | Purpose | Install |
|---------|---------|---------|
| `libncurses` | Terminal UI rendering | `libncurses-dev` |
| `libsndfile` | Reading audio files | `libsndfile-dev` |
| `libasound2` | ALSA audio output | `libasound2-dev` |
| `libcplayer` | Console audio player | Included as git submodule |

---

## ⚙️ Build Requirements

- **CMake** >= 3.13.0
- **C++11** compatible compiler (GCC, Clang)
- **Git** (for submodule management)

---

## 📄 License

This project is open source. See the [LICENSE](./modules/Console-Player/LICENSE.md) file for details.


