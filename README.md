# Viagem em Conta

App Flutter para controlar os gastos de viagens em grupo. Funciona offline (SQLite) e sincroniza com o Supabase quando a conexão volta.

- **Estado:** Cubit (`flutter_bloc`)
- **Banco local:** SQLite (`sqflite`)
- **API:** Supabase REST com o pacote `http`, usando Auth, PostgREST e Storage
- **Conexão:** `connectivity_plus`
- **Recurso nativo:** câmera e galeria (`image_picker`)

---

## 1. Configurar o Supabase

1. Crie um projeto em supabase.com.
2. Abra o **SQL Editor**, cole o conteúdo de `supabase/schema.sql` e rode. Isso cria as 4 tabelas, o RLS e o bucket `comprovantes`.
3. Em **Authentication > Providers > Email**, desligue **Confirm email**. Assim o cadastro já entra direto no app, o que facilita a apresentação.
4. Em **Project Settings > API**, copie a *Project URL* e a *anon public key* para `lib/core/config.dart`.

## 2. Gerar as pastas de plataforma e rodar

Dentro da pasta do projeto:

```bash
flutter create --project-name viagem_em_conta --platforms android,ios .
flutter pub get
```

O `flutter create .` só adiciona o que falta (android/, ios/...). Ele não apaga o `lib/`.

**Android:** em `android/app/src/main/AndroidManifest.xml`, adicione antes de `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

**iOS:** em `ios/Runner/Info.plist`, adicione dentro de `<dict>`:

```xml
<key>NSCameraUsageDescription</key>
<string>Para fotografar o comprovante da despesa.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Para escolher a foto do comprovante na galeria.</string>
```

Depois:

```bash
flutter run
```

---

## 3. Estrutura do código

```
lib/
├── main.dart                 # monta as dependências e os providers
├── app.dart                  # MaterialApp; tela inicial depende do AuthCubit
├── core/                     # config do Supabase, formatação, exceção de regra
├── data/
│   ├── models/               # Viagem, Participante, Categoria, Despesa
│   ├── local/app_database.dart     # SQLite: tabelas + colunas de controle
│   ├── remote/auth_service.dart    # Supabase Auth (signup, login, refresh)
│   ├── remote/api_client.dart      # GET / POST / PATCH / DELETE + upload Storage
│   ├── repositories/         # 1 por entidade: grava no SQLite e avisa o sync
│   └── sync/sync_service.dart      # envia pendentes e baixa do servidor
├── cubits/
│   ├── crud_state.dart       # Carregando / Vazio / Carregado / Erro
│   ├── crud_cubit.dart       # base dos 4 CRUDs
│   ├── viagem_cubit.dart, participante_cubit.dart,
│   │   categoria_cubit.dart, despesa_cubit.dart
│   ├── auth_cubit.dart       # Verificando / Deslogado / Processando / Logado
│   └── sync_cubit.dart       # online, sincronizando, pendentes, erro
└── ui/
    ├── screens/              # listagens, formulários e detalhes
    └── widgets/              # EstadoLista, SyncIndicator, ComprovanteImagem
```

---
