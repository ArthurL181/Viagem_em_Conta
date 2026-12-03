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

## 4. Roteiro da apresentação (máx. 10 min, sem slides)

Sugestão de divisão. Os dois precisam falar de código.

| Parte | Quem | Tempo | Onde mostrar |
|---|---|---|---|
| 1. Demonstração do app | Arthur | ~3 min | App rodando |
| 2. Arquitetura e Cubit | Arthur | ~2,5 min | `cubits/crud_state.dart`, `crud_cubit.dart`, `widgets/estado_lista.dart`, `main.dart` |
| 3. Dados, API e offline-first | Lucas | ~3 min | `repositorio_base.dart`, `app_database.dart`, `sync_service.dart`, `sync_cubit.dart`, `api_client.dart` |
| 4. Recurso nativo | Lucas | ~1,5 min | `despesa_form_screen.dart` (`_escolherFoto`) e `sync_service.dart` (`_enviarComprovante`) |

### 1) Demonstração (sugestão de sequência)
1. Login, com uma viagem já cadastrada antes da apresentação.
2. Criar uma viagem e adicionar 2 participantes.
3. Lançar uma despesa **com foto pela câmera**. Mostrar a barra de orçamento e o total pago por participante mudando.
4. Tentar excluir uma categoria ou participante que tem despesa e mostrar o bloqueio.
5. **Ligar o modo avião**: o ícone vira nuvem cortada. Criar ou editar uma despesa e mostrar o contador de pendentes.
6. **Desligar o modo avião**: o ícone gira, sincroniza e fica "tudo sincronizado". Abrir o painel do Supabase (Table Editor) e mostrar o registro lá.

### 2) Arquitetura e Cubit: pontos para explicar
- Camadas: **UI → Cubit → Repository → SQLite**. O `SyncService` fica ao lado e conversa com a API.
- `CrudState` é uma *sealed class* com 4 estados. O `CrudCubit` emite `Carregando`, depois `Carregado` ou `Vazio`, ou então `Erro`.
- `EstadoLista` usa um `switch` no estado para trocar o widget: spinner, mensagem de vazio, lista ou erro com "tentar novamente". **É aqui que a tela muda conforme o estado** (critério da banca).
- `BlocBuilder` redesenha a tela, `BlocListener` recarrega as listas quando a sincronização termina e `context.read` dispara as ações.
- `ParticipanteCubit` e `DespesaCubit` são criados na tela da viagem (um por viagem). `ViagemCubit` e `CategoriaCubit` são globais.
- O `AuthCubit` decide qual é a tela inicial (`app.dart`), e o `SyncCubit` alimenta o ícone da AppBar.

### 3) Offline-first: pontos para explicar
- As telas **sempre leem do SQLite**, nunca direto da API.
- Ids são **UUID gerados no app** (`const Uuid().v4()`), então o registro criado offline tem o mesmo id no servidor.
- Colunas de controle: `sincronizado` (0 = falta enviar), `excluido` (remoção offline aguardando DELETE) e `no_servidor` (decide entre POST e PATCH).
- Fluxo (`repositorio_base.dart`): grava no SQLite com `sincronizado = 0` e chama `aoAlterar()`, que tenta sincronizar.
- `SyncCubit` escuta o `connectivity_plus`. Quando a conexão volta, chama `sincronizar()`.
- `SyncService`:
  1. exclusões dos filhos para os pais (DELETE);
  2. inclusões (POST) e alterações (PATCH) dos pais para os filhos, por causa das chaves estrangeiras;
  3. depois baixa tudo (GET), **sem sobrescrever o que ainda está pendente** no aparelho.
- Cada requisição usa o token do usuário. O RLS do Supabase garante que cada um só vê os próprios dados.

### 4) Recurso nativo: pontos para explicar
- `ImagePicker().pickImage(source: ImageSource.camera | gallery)` com `imageQuality` e `maxWidth` para a foto ficar leve.
- A foto é **copiada para a pasta do app** (`path_provider`). O arquivo temporário do picker pode sumir, e a cópia garante que ela continua disponível offline.
- Na sincronização, `_enviarComprovante` faz upload para o bucket `comprovantes/{usuario}/{despesa}.jpg` e grava o caminho em `comprovante_url`.
- `ComprovanteImagem` mostra a foto local ou, se não houver (outro aparelho), baixa do Storage.

---

## 5. Checklist antes da apresentação
- [ ] `schema.sql` rodado e confirmação de e-mail desligada
- [ ] `config.dart` com URL e chave certas
- [ ] App testado no **celular físico** (a câmera do emulador é simulada)
- [ ] Conta de teste com uma viagem já preenchida
- [ ] Testado o ciclo modo avião → cadastro → reconectar → conferir no Supabase
- [ ] Cada integrante ensaiou a própria parte com o código aberto
