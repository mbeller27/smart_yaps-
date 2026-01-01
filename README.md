# SmartYaps - AI Public Speaking Coach 🎙️

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docker](https://img.shields.io/badge/Docker-Ready-blue.svg)](https://www.docker.com/)
[![NVIDIA GPU](https://img.shields.io/badge/NVIDIA-GPU%20Accelerated-76B900.svg)](https://developer.nvidia.com/cuda-zone)

AI-powered public speaking coach that provides real-time feedback on your presentations using state-of-the-art speech recognition and large language models.

## ✨ Features

- 🎙️ **Mode 1: Audio Analysis** - Get AI-powered feedback on your speaking content
  - Real-time audio transcription (Whisper)
  - Intelligent feedback generation (Mistral 7B)
  - Filler word detection
- 📹 **Mode 2: Video Analysis** - Holistic feedback on body language and content
  - Video upload & processing
  - Combined visual and audio analysis
- 📊 **Session History** - Track your progress over time
  - View detailed stats and transcripts
  - **Delete unwanted sessions**
- ⚙️ **User Settings** - detailed profile management
  - **Update Profile** (Name, Email)
  - **Change Password**
  - Dark Mode / Light Mode toggle
- 🔐 **Secure Authentication** - PocketBase integration
- 🐳 **Docker-based Deployment** - Easy setup and deployment
- ⚡ **GPU Acceleration** - Lightning-fast AI processing with NVIDIA GPUs

## 🚀 Tech Stack

### Frontend
- **Flutter/Dart** - Cross-platform mobile app
- **Material Design** - Modern, responsive UI

### Backend
- **Python FastAPI** - High-performance API server
- **PostgreSQL** - Reliable data storage
- **PocketBase** - Authentication & user management
- **Redis** - Caching layer

### AI/ML
- **Whisper (small)** - OpenAI's speech recognition model
- **Mistral 7B** - Open-source LLM for feedback generation
- **Ollama** - Local LLM serving
- **CUDA/GPU** - Hardware acceleration

### Infrastructure
- **Docker & Docker Compose** - Containerization
- **NVIDIA Container Toolkit** - GPU support in containers

## 📋 Prerequisites

### Hardware
- **GPU**: NVIDIA GPU with 6GB+ VRAM (recommended for best performance)
  - Tested on: RTX 3050 6GB Laptop GPU
  - Alternative: CPU-only mode (slower)
- **RAM**: 8GB minimum, 12GB+ recommended
- **Disk**: 10GB free space

### Software
- **Docker** & **Docker Compose** (latest version)
- **NVIDIA Container Toolkit** (for GPU support)
- **Flutter SDK** (3.0+)
- **Git**

## 🛠️ Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/yourusername/smart_yaps.git
cd smart_yaps
```

### 2. Setup Environment
```bash
# Copy environment template
cp .env.example .env

# Edit .env with your settings
# Important: Update SERVER_HOST with your laptop's IP address
nano .env
```

### 3. Start Backend Services
```bash
# Start all services (backend, database, AI models)
docker-compose up -d

# Check services status
docker-compose ps

# View logs
docker-compose logs -f
```

### 4. Download AI Models
```bash
# Download Mistral 7B (one-time, ~4.4 GB)
docker-compose exec ollama ollama pull mistral:7b-instruct

# Verify model installed
docker-compose exec ollama ollama list
```

### 5. Run Flutter App
```bash
# Get dependencies
flutter pub get

# Run on connected device
flutter run

# Or build APK
flutter build apk --release
```

## ⚙️ Configuration

### Network Setup (Multi-Device)

**For development across multiple devices:**

1. Find your laptop's IP address:
   ```bash
   # Windows
   ipconfig
   
   # Linux/Mac
   ifconfig
   ```

2. Update Flutter app configuration:
   ```dart
   // lib/core/constants.dart
   static const String serverHost = "192.168.x.x"; // Your laptop IP
   ```

3. Ensure all devices are on the **same WiFi network**

4. Rebuild Flutter app

### GPU Configuration

**Default:** GPU acceleration enabled (if NVIDIA GPU detected)

**To disable GPU (CPU-only mode):**
```bash
# Edit .env
WHISPER_DEVICE=cpu

# Restart services
docker-compose restart backend
```

**To check GPU usage:**
```bash
# Inside ollama container
docker-compose exec ollama nvidia-smi

# Watch in real-time
watch -n 1 nvidia-smi
```

### Model Selection

**Default model:** `mistral:7b-instruct` (4.4 GB, professional quality)

**Alternative models:**
```bash
# Faster, lower quality (2 GB)
docker-compose exec ollama ollama pull llama3.2:3b

# Update .env
OLLAMA_MODEL=llama3.2:3b
```

## 📊 Performance

### Expected Metrics (RTX 3050 6GB)

| Component | Time | Notes |
|-----------|------|-------|
| **Audio Recording** | User input | Flutter native |
| **Transcription (Whisper)** | 2-5s | 30s audio, GPU-accelerated |
| **AI Analysis (Mistral 7B)** | 30-60s | First load slower |
| **Total Mode 1** | 35-70s | End-to-end |

### Resource Usage

| Resource | Usage | Notes |
|----------|-------|-------|
| **GPU VRAM** | 4-5 GB | During inference |
| **CPU** | <20% | GPU doing heavy lifting |
| **RAM** | ~5 GB | Docker containers |
| **Disk** | ~6 GB | Images + models |

## 🐛 Troubleshooting

### Common Issues

**1. "Cannot connect to backend"**
- Solution: Update `serverHost` in `lib/core/constants.dart` with correct IP
- Verify: `docker-compose ps` shows all services running
- Check: Devices on same WiFi network

**2. "AI server busy / Fallback message"**
- First use: Model loading takes time (one-time)
- Solution: Wait 60s, subsequent requests will be faster
- Alternative: Increase timeout in `backend/services/llm_service.py`

**3. "GPU not detected"**
- Solution: Install NVIDIA Container Toolkit
- Verify: `docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi`
- Fallback: Set `WHISPER_DEVICE=cpu` in `.env`

**4. "Docker build fails"**
- Clear cache: `docker system prune -a`
- Update Docker to latest version
- Check disk space: `df -h`

**Full troubleshooting guide:** See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)

## 📚 Documentation

- **[Configuration Guide](docs/CONFIGURATION.md)** - Detailed setup instructions
- **[GPU Setup](docs/GPU_SETUP.md)** - NVIDIA GPU configuration
- **[API Documentation](docs/API.md)** - Backend API reference
- **[Contributing Guide](CONTRIBUTING.md)** - How to contribute

## 🤝 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

**Quick contribution steps:**
1. Fork the repository
2. Create feature branch: `git checkout -b feature/AmazingFeature`
3. Commit changes: `git commit -m 'Add AmazingFeature'`
4. Push to branch: `git push origin feature/AmazingFeature`
5. Open Pull Request

## 👥 Contributors

Thanks to these wonderful people who have contributed to SmartYaps:

<!-- ALL-CONTRIBUTORS-LIST:START - Do not remove or modify this section -->
<table>
  <tr>
    <td align="center">
      <a href="https://github.com/yourusername">
        <img src="https://github.com/yourusername.png" width="100px;" alt="Lead Developer"/>
        <br />
        <sub><b>Lead Developer</b></sub>
      </a>
      <br />
      💻 🎨 📖 🤔 🚇
    </td>
    <td align="center">
      <a href="https://github.com/rosyad8863">
        <img src="https://github.com/rosyad8863.png" width="100px;" alt="Rosyad"/>
        <br />
        <sub><b>Rosyad</b></sub>
      </a>
      <br />
      💻 📖 🤔
    </td>
    <td align="center">
      <a href="https://github.com/mbeller27">
        <img src="https://github.com/mbeller27.png" width="100px;" alt="M. Beller"/>
        <br />
        <sub><b>M. Beller</b></sub>
      </a>
      <br />
      💻 📖 🐛
    </td>
  </tr>
</table>
<!-- ALL-CONTRIBUTORS-LIST:END -->

**Legend:**
- 💻 Code
- 🎨 Design
- 📖 Documentation
- 🤔 Ideas & Planning
- 🐛 Bug Reports
- 🌍 Translation

### How to Contribute

Interested in contributing? See our [Contributing Guide](CONTRIBUTING.md) or check out the [good first issues](https://github.com/yourusername/smart_yaps/labels/good%20first%20issue)!

---

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **[OpenAI Whisper](https://github.com/openai/whisper)** - Speech recognition model
- **[Mistral AI](https://mistral.ai/)** - Open-source LLM
- **[Ollama](https://ollama.ai/)** - Local LLM serving platform
- **[PocketBase](https://pocketbase.io/)** - Backend as a service
- **[FastAPI](https://fastapi.tiangolo.com/)** - Modern Python web framework

## 📧 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/smart_yaps/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/smart_yaps/discussions)

## 🗺️ Roadmap

### v1.1 (Next Release)
- [ ] Optimize GPU layer allocation (33/33 on GPU)
- [ ] Mode 3: Face Expression Analysis
- [ ] Performance dashboard
- [ ] Export reports (PDF)

### v2.0 (Future)
- [ ] Real-time feedback during recording
- [ ] Multi-language support
- [ ] Team/classroom features
- [ ] Cloud deployment option

---

**Made with ❤️ by the SmartYaps Team**

**Star ⭐ this repo if you find it useful!**
