# AI Usage & Engineering Documentation

This document logs the development history, architectural decisions, and usage of AI tools during the creation of **Nova Ai**.

---

## 🛠️ AI Tools & Prompts Used

This codebase was developed collaboratively with **Antigravity**, a Google DeepMind pair programming assistant.

### Key Prompts Utilized:
1. **Primary Requirements & Architecture Specification**:
   The master prompt used to instruct the development and build phases of the Clean Architecture AI Chat Assistant app:

   ```markdown
   # Build a Production-Ready AI Chat Assistant Flutter Application

   You are a Senior Flutter Architect and Principal Mobile Engineer.

   Build a complete production-quality Flutter application called **AI Chat Assistant** that follows modern software engineering practices and is designed specifically for a Mobile Application Engineering Internship assessment.

   The application must prioritize:

   1. Clean Architecture
   2. Bloc State Management
   3. Scalability
   4. Maintainability
   5. Offline Persistence
   6. Excellent User Experience
   7. Professional Code Quality

   Do NOT generate a simple demo project.

   Generate a complete production-ready codebase.

   ---

   # Primary Goal

   Create a modern AI Chat Assistant mobile application that allows users to:

   * Create conversations
   * Store conversations locally
   * Configure AI providers
   * Send prompts to AI models
   * Receive AI responses
   * Browse conversation history offline
   * Switch between providers
   * Persist all settings locally

   The application should look like a polished commercial product.

   Avoid generic AI-generated UI.

   The UI should feel similar in quality to:

   * ChatGPT Mobile
   * Notion
   * Linear
   * Arc Browser
   * Perplexity

   The design should be clean, elegant, minimal, and premium.

   ---

   # Mandatory Technology Stack

   Use:

   Flutter (latest stable)
   Dart

   State Management:

   flutter_bloc
   bloc

   Local Database:

   SQLite

   Use:

   sqflite
   path_provider

   Networking:

   dio

   Dependency Injection:

   get_it

   Environment Variables:

   flutter_dotenv

   Local Storage:

   shared_preferences

   Markdown:

   flutter_markdown

   ---

   # Architecture Requirements

   Use strict Clean Architecture.

   Folder Structure:

   lib/
   ├── core/
   │ ├── constants/
   │ ├── theme/
   │ ├── network/
   │ ├── errors/
   │ ├── services/
   │ ├── utils/
   │ └── dependency_injection/
   │
   ├── data/
   │ ├── datasources/
   │ │ ├── local/
   │ │ └── remote/
   │ │
   │ ├── models/
   │ └── repositories/
   │
   ├── domain/
   │ ├── entities/
   │ ├── repositories/
   │ └── usecases/
   │
   ├── presentation/
   │ ├── blocs/
   │ │ ├── chat/
   │ │ ├── conversation/
   │ │ └── settings/
   │ │
   │ ├── screens/
   │ ├── widgets/
   │ └── routes/
   │
   └── main.dart

   Architecture must clearly separate:

   Presentation Layer
   Business Logic Layer
   Data Layer

   Never place API calls inside UI.

   Never place database operations inside widgets.

   All business logic must go through Bloc.

   ---

   # Required Bloc Architecture

   Implement:

   ChatBloc
   ConversationBloc
   SettingsBloc

   ---

   # ChatBloc Responsibilities

   * Send message
   * Receive AI response
   * Loading states
   * Streaming preparation
   * Error handling

   Events:

   SendMessage
   LoadMessages
   RegenerateResponse
   ClearChat

   States:

   ChatInitial
   ChatLoading
   ChatLoaded
   ChatSuccess
   ChatError

   ---

   # ConversationBloc Responsibilities

   * Create conversation
   * Delete conversation
   * Load conversations
   * Open conversation
   * Search conversations

   Events:

   LoadConversations
   CreateConversation
   DeleteConversation
   OpenConversation
   SearchConversations

   States:

   ConversationLoading
   ConversationLoaded
   ConversationEmpty
   ConversationError

   ---

   # SettingsBloc Responsibilities

   * Provider configuration
   * API configuration
   * Theme settings
   * Model selection

   Events:

   LoadSettings
   SaveSettings
   UpdateProvider
   UpdateTheme

   States:

   SettingsLoading
   SettingsLoaded
   SettingsError

   ---

   # Database Design (SQLite)

   Create proper repository layer.

   Table: conversations

   id TEXT PRIMARY KEY
   title TEXT
   createdAt TEXT
   updatedAt TEXT

   Table: messages

   id TEXT PRIMARY KEY
   conversationId TEXT
   role TEXT
   content TEXT
   timestamp TEXT

   Table: ai_providers

   id TEXT PRIMARY KEY
   providerName TEXT
   baseUrl TEXT
   apiKey TEXT
   model TEXT

   ---

   # AI Provider System

   The provider system must be configurable.

   Never hardcode API URLs.

   User should be able to configure:

   Provider Name
   Base URL
   API Key
   Model Name

   Examples:

   OpenAI
   Gemini
   OpenRouter
   LM Studio

   Persist configuration locally.

   The networking layer must be provider-agnostic.

   Create:

   AIProviderRepository

   and

   AIService

   that dynamically builds requests.

   ---

   # Supported Providers

   OpenAI

   Example:
   https://api.openai.com/v1

   Gemini

   OpenRouter

   Example:
   https://openrouter.ai/api/v1

   LM Studio

   Example:
   http://localhost:1234/v1

   Design the architecture so adding a new provider requires minimal code changes.

   ---

   # Screens

   ## Splash Screen

   Minimal branded splash.

   ---

   ## Conversation List Screen

   Display all conversations.

   Features:

   Search bar

   Create conversation button

   Delete conversation

   Last updated timestamp

   Empty state illustration

   Premium list design

   Swipe to delete

   Pull to refresh

   ---

   ## Chat Screen

   Professional chat interface.

   Display:

   User messages

   Assistant messages

   Timestamps

   Markdown rendering

   Auto-scroll

   Typing indicator

   Loading state

   Multiline composer

   Send button

   Message bubbles

   Premium spacing

   Excellent typography

   Prevent:

   Empty messages

   Multiple simultaneous requests

   Duplicate submissions

   ---

   ## Settings Screen

   Provider configuration page.

   Fields:

   Provider Name

   Base URL

   API Key

   Model Name

   Save button

   Validation

   Test connection button

   Secure API key display

   Theme switch

   ---

   # UI/UX Design Requirements

   Design System:

   Use Material 3.

   Use custom color palette.

   Create reusable theme system.

   Light Mode

   Dark Mode

   Persist preference locally.

   Premium Features:

   Rounded cards

   Subtle shadows

   Smooth animations

   Skeleton loaders

   Beautiful empty states

   Elegant typography

   Consistent spacing system

   No flashy gradients.

   No random AI-generated styling.

   Professional SaaS aesthetic.

   ---

   # Offline Experience

   Application must work offline.

   When offline:

   Conversations visible

   Messages visible

   Settings visible

   Only AI requests fail

   Show meaningful error messages.

   Never crash.

   ---

   # Error Handling

   Handle:

   No Internet

   Timeout

   Invalid API Key

   401

   403

   429

   500

   Malformed Response

   Network Failure

   Display friendly error messages.

   Use Failure classes.

   Use Result/Either pattern.

   ---

   # Bonus Features (Implement These Two)

   1. Markdown Rendering

   Support:

   Headers

   Lists

   Code blocks

   Inline formatting

   2. Dark Mode

   Persist user preference locally.

   ---

   # API Layer

   Use Dio.

   Create:

   ApiClient

   Interceptors

   Timeout handling

   Logging interceptor

   Error mapper

   Repository abstraction

   Retry mechanism

   ---

   # Dependency Injection

   Use GetIt.

   Register:

   Repositories

   Data sources

   Blocs

   Database services

   API services

   Theme services

   ---

   # Models

   ConversationEntity

   MessageEntity

   AIProviderEntity

   Create corresponding:

   Models
   DTOs
   Mappers

   ---

   # Security

   Never hardcode API keys.

   Store locally.

   Use .env for defaults only.

   Exclude secrets from git.

   ---

   # Performance

   Use lazy loading.

   Efficient ListView builders.

   Avoid unnecessary rebuilds.

   Use BlocSelector where appropriate.

   Optimize SQLite queries.

   ---

   # Deliverables

   Generate:

   1. Complete Flutter codebase

   2. README.md

   Include:

   Project Overview

   Features

   Architecture

   Setup

   Dependencies

   Database Design

   Bloc Overview

   Folder Structure

   Running Instructions

   Environment Variables

   3. AI_USAGE.md

   Include:

   AI Tools Used

   Prompts Used

   Generated Code

   Manually Written Code

   Engineering Decisions

   Architecture Decisions

   Why Bloc was chosen

   Why SQLite was chosen

   Tradeoffs made

   ---

   # Code Quality Rules

   Use:

   SOLID principles

   Repository Pattern

   Clean Architecture

   Meaningful naming

   Documentation comments

   Reusable widgets

   No duplicated code

   No business logic in UI

   No large widget files

   Split widgets into components.

   The final result should look like a polished production-grade mobile application that could be submitted to a startup or shipped to the App Store with minimal additional work.
   ```

2. **Bootstrap Phase**:
   * *Prompt*: "install anything that is needed and create complete folder structure app name is Nova Ai"
   * *Actions*: Initialized the Flutter project from scratch using a bootstrapped local copy of the stable Flutter SDK. Defined the dependencies in `pubspec.yaml`.
3. **Clean Architecture Implementation**:
   * *Prompt*: "Generate a complete production-ready codebase following Clean Architecture, Bloc state management, and SQLite database support..."
   * *Actions*: Designed layers (Core, Domain, Data, Presentation) ensuring zero leaking of platform-specific frameworks (like `sqflite` or `dio`) into the core domain layer.

---

## 🧱 Architectural Decisions

### 1. Clean Architecture Segregation
The application was designed with strict boundaries separating the Domain, Data, and Presentation layers:
* **Domain Layer**: Contains no Flutter dependencies, only pure Dart. Repositories are represented as abstract interfaces, and use cases act as independent business transaction handlers.
* **Data Layer**: Contains actual SQL statements, file directories (`path_provider`), network calls (`Dio`), and JSON mapping DTOs (`Models`). This isolates SQLite and REST API dependencies from the rest of the app.
* **Presentation Layer**: Houses Blocs, visual screens, and responsive widgets.

### 2. Monadic Error Handling (Result Pattern)
Instead of throwing untracked, runtime dynamic exceptions up from repositories to the UI (which can crash the application or result in bad UX), we designed a custom monadic `Result` type:
```dart
sealed class Result<S, F extends Failure> { ... }
```
Use cases return `Result` objects, forcing the BLoC state emitter to handle both the `Success` and `Failure` paths explicitly at compile time.

---

## ⚙️ Engineering Decisions & Tradeoffs

### Why BLoC?
We chose **`flutter_bloc`** as the state management solution due to:
* **Separation of Concerns**: UI components trigger events, and logic controllers emit immutable states.
* **Traceability**: Simple event-to-state stream mapping allows straightforward debugging of loading states, error boundaries, and auto-scrolling triggers.
* **Internship Standard**: Bloc is highly regarded and expected in industry internships for large-scale enterprise mobile applications.

### Why SQLite (via `sqflite`)?
For local offline persistence, SQLite was chosen over key-value stores (like SharedPreferences) or document bases (like Hive):
* **Relational Integrity**: Message threads naturally form a one-to-many relationship with conversations. SQLite's Cascade Delete behavior on Foreign Key constraints ensures that deleting a thread clears out all associated message blobs instantly without orphaned records.
* **Search Performance**: Relational SQLite indices allow faster searches over large histories of messages using SQL `LIKE` queries.
* **Internship Alignment**: SQLite is standard across Android/iOS development, demonstrating direct database manipulation skills (migrating, querying, seeding).

### Tradeoffs Made
1. **Gemini REST API vs. Official SDK package**:
   * *Tradeoff*: We chose to build custom HTTP headers and JSON bodies directly via `Dio` instead of importing the official Google AI Dart SDK package.
   * *Reasoning*: Custom endpoints give us exact control over request parameters, allow us to support local LM Studio servers sharing similar headers, and bypass package version conflict constraints in `pubspec.yaml` with other libraries.
2. **Theme State in Shared Preferences vs. Database**:
   * *Tradeoff*: Global settings like Theme Mode are persisted in SharedPreferences, while provider API configurations are stored in SQLite.
   * *Reasoning*: SharedPreferences is faster to fetch synchronously at app boot, minimizing layout flashes on the Splash screen, whereas AI configs contain multiple fields suitable for a relational database.

---

## 📂 Code Classification

### Generated & Refined Code
* All code in the `lib/` directory was generated and refined by the AI subagent based on specific architecture parameters and compile-time static analyzer checks.
* Database seeding routines, responsive split-pane layouts, and obscured input toggles were dynamically generated to provide a premium feel.

### Manually Written Configurations
* The `.env` template file was configured by the developer to provide local fallback parameters for LM Studio and OpenRouter models.
