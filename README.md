# Nova Ai - Production-Grade AI Chat Assistant

Nova Ai is a complete, production-ready AI Chat Assistant mobile application built using Flutter. This project follows clean software engineering principles, adhering strictly to **Clean Architecture**, and features robust local data persistence, custom networking, and **Bloc State Management**.

Designed for mobile interns and startups alike, the interface is minimal, elegant, and responsive. It feels like a premium, consumer-facing commercial product.

---

## Features

* **Conversation Threads Management**: Create, view, search, and delete local chat sessions.
* **Offline-First Storage**: SQLite relational database stores conversations and message logs locally for immediate offline browsing.
* **Multi-Provider AI Integration**: Support for OpenAI, Google Gemini, OpenRouter, and local LM Studio servers.
* **Secure Local Configs**: Persisted API Keys and custom URL endpoints directly in the local sandbox database rather than hardcoding.
* **Typing Indicators & Auto-scrolling**: Polished micro-interactions, shimmer loading states, and automatic list alignment.
* **Markdown Support**: Rich formatting for assistant responses, including inline code formatting and code block styling.
* **Responsive Master-Detail Screen Layout**: Two-column layout on wider screens (tablet/web) and standard pushes on phone views.
* **Premium Design System**: Tailored light and dark visual aesthetics matching modern material guidelines.

---

## Setup Instructions

### Prerequisites

* **Flutter SDK**: Ensure you have Flutter SDK installed (bootstrapped at `D:\flutter` or custom system path).
* **Dart SDK**: Included in Flutter SDK.

### Installation

1. **Clone/Copy Project**: Navigate to your local workspace directory:
   ```bash
   cd "d:/nova ai plus"
   ```
2. **Fetch Dependencies**: Install the package dependencies specified in `pubspec.yaml`:
   ```bash
   flutter pub get
   ```
3. **Configure Environment Variables**: Verify that the `.env` file exists at the root of the project to define default model names and URLs. See the **Environment Variables** section below.

### Running the App

To launch the project on a connected device (Android Emulator, iOS Simulator, Chrome/Web, etc.):
```bash
flutter run
```

To build a release bundle:
```bash
# For Android APK
flutter build apk --release

# For Web deployment
flutter build web
```

---

## Environment Variables

The application uses `flutter_dotenv` to load default configurations from a `.env` file at the root of the project. These values define the fallback model IDs and endpoints.

> [!IMPORTANT]
> Never store sensitive API keys in the `.env` file or hardcode them. Users input and save their API keys securely inside the application's settings, which are stored locally in the database.

Example `.env` configuration:
```env
DEFAULT_OPENAI_MODEL=gpt-4o-mini
DEFAULT_GEMINI_MODEL=gemini-1.5-flash
DEFAULT_OPENROUTER_MODEL=meta-llama/llama-3-8b-instruct:free
DEFAULT_LM_STUDIO_MODEL=meta-llama-3-8b-instruct
DEFAULT_LM_STUDIO_URL=http://localhost:1234/v1
```

### Supported Variables
* `DEFAULT_OPENAI_MODEL`: Default model identifier to use when communicating with OpenAI (e.g. `gpt-4o-mini`).
* `DEFAULT_GEMINI_MODEL`: Default model identifier to use when communicating with Google Gemini (e.g. `gemini-1.5-flash`).
* `DEFAULT_OPENROUTER_MODEL`: Default model identifier to use when communicating with OpenRouter.
* `DEFAULT_LM_STUDIO_MODEL`: Default model identifier to use when communicating with a local LM Studio server.
* `DEFAULT_LM_STUDIO_URL`: Default base URL for LM Studio (e.g., `http://localhost:1234/v1`).

---

## Application Architecture

Nova Ai uses standard **Clean Architecture** to segregate core logic from third-party tools, UI, and external data interfaces:

```mermaid
graph TD
    Presentation[Presentation Layer: Blocs, Screens, Widgets] --> Domain[Domain Layer: Use Cases, Entities, Repositories definitions]
    Data[Data Layer: Models, Repositories implementations, Data Sources] --> Domain
    Data --> LocalDB[(SQLite Database)]
    Data --> RemoteAPI[AI REST Endpoints]
```

### Folder Structure

```
lib/
├── core/
│   ├── constants/            # Application constants and configuration defaults
│   ├── dependency_injection/ # GetIt Service Locator configuration
│   ├── errors/               # Application Failures definitions
│   ├── network/              # Dio API client client configurations
│   ├── services/             # Core local database initialisation helpers
│   ├── theme/                # Light and Dark Material 3 styles
│   └── utils/                # Lightweight monadic Result abstraction
│
├── domain/
│   ├── entities/             # Plain core data models (Conversation, Message, Provider)
│   ├── repositories/         # Abstract definitions for data boundaries
│   └── usecases/             # Single-responsibility interactors (e.g. SendMessage, SaveProvider)
│
├── data/
│   ├── models/               # Data serialization schemas for SQLite/JSON maps
│   ├── datasources/          # Raw queries (Local SQLite vs Remote APIs)
│   └── repositories/         # Implementations of Domain repositories
│
└── presentation/
    ├── blocs/                # BLoC state management files (Chat, Conversation, Settings)
    ├── screens/              # UI screens (Splash, Main, Settings, Chat)
    └── widgets/              # Reusable components (Composer, MessageBubble, SkeletonLoader)
```

---

## Bloc Architecture Overview

The application utilizes the **Bloc (Business Logic Component)** library to decouple the presentation layer from business logic. State is emitted reactively based on incoming events.

```mermaid
flowchart LR
    UI[UI Screens & Widgets] -- Trigger Events --> Bloc[BLoC Layer]
    Bloc -- Emits State Updates --> UI
    Bloc -- Calls --> UseCases[Domain Use Cases]
```

### Core Blocs
* **SettingsBloc**: Manages active theme modes (Light/Dark), saves and edits provider configurations (API keys, models, base URLs), toggles active status, and triggers connection testing to verify provider status.
* **ConversationBloc**: Controls the list of local chats, sidebar UI states (expansion, search filtration, active session changes), swipe-to-delete actions, and instantiating empty conversation templates.
* **ChatBloc**: Manages messaging within the current active chat workspace. Emits states for loaded messages, typing indicators/skeleton loaders, sending messages, and handles API errors via the monadic `Result` type.

---

## Local Storage Design

Nova Ai operates with an **Offline-First** storage design utilizing `sqflite` (SQLite) for structured relational data and `shared_preferences` for simple key-value settings.

### 1. Key-Value Storage (SharedPreferences)
Used to keep lightweight user preferences across app restarts:
* `theme_mode`: Stores the active theme (e.g., Light, Dark, or System default).
* `active_provider_id`: Stores the ID of the currently selected AI provider (e.g., `openai`).

### 2. Relational Database Schema (SQLite)
The relational schema manages three core tables with foreign keys and cascading delete behavior:

```mermaid
erDiagram
    conversations ||--o{ messages : "has"
    conversations {
        TEXT id PK
        TEXT title
        TEXT createdAt
        TEXT updatedAt
        TEXT activeProviderId
    }
    messages {
        TEXT id PK
        TEXT conversationId FK
        TEXT role
        TEXT content
        TEXT createdAt
    }
    ai_providers {
        TEXT id PK
        TEXT name
        TEXT baseUrl
        TEXT apiKey
        TEXT model
        INTEGER isActive
    }
```

#### Table `conversations`
* `id` (`TEXT PRIMARY KEY`): Unique conversation identifier (UUID v4).
* `title` (`TEXT NOT NULL`): The title of the conversation.
* `createdAt` (`TEXT NOT NULL`): Timestamp when the thread was opened.
* `updatedAt` (`TEXT NOT NULL`): Timestamp when the thread was last active.
* `activeProviderId` (`TEXT NOT NULL`): The selected AI provider ID used in this thread.

#### Table `messages`
* `id` (`TEXT PRIMARY KEY`): Unique message identifier (UUID v4).
* `conversationId` (`TEXT NOT NULL`): Foreign key referring to `conversations(id)` with `ON DELETE CASCADE` behavior.
* `role` (`TEXT NOT NULL`): Role of writer (`user` or `assistant`).
* `content` (`TEXT NOT NULL`): The text payload of the message.
* `createdAt` (`TEXT NOT NULL`): Timestamp when the message was sent.

#### Table `ai_providers`
* `id` (`TEXT PRIMARY KEY`): E.g., `openai`, `gemini`, `openrouter`, `lmstudio`.
* `name` (`TEXT NOT NULL`): Human-readable name.
* `baseUrl` (`TEXT NOT NULL`): Base API endpoint URL.
* `apiKey` (`TEXT NOT NULL`): API keys entered by user.
* `model` (`TEXT NOT NULL`): Active model name (e.g., `gpt-4o-mini`).
* `isActive` (`INTEGER NOT NULL`): Flag (`1` for active, `0` for inactive).

