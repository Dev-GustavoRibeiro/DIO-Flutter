# DIO Flutter Labs — Portfolio App

A premium, modular, and professional Flutter portfolio application that consolidates four practical challenges into a single, cohesive showcase app. Built with modern visual aesthetics (**Material 3**), high-quality styling harmonies, micro-animations, and clean separation of concerns.

---

## 🚀 Desafios Consolidados

1. **Consulta de CEP (ViaCEP + Back4App)**
   - Integração com a API do ViaCEP para busca assíncrona.
   - Saneamento de dados (remoção de caracteres não numéricos).
   - Validação robusta de 8 dígitos.
   - Verificação inteligente de duplicidade e salvamento automatizado no Back4App Parse REST API.
   - CRUD completo (Listagem, Edição de campos e Exclusão física com confirmação).

2. **Agenda de Contatos**
   - CRUD completo de contatos integrada ao Back4App.
   - Seleção de foto de perfil via `image_picker` da galeria.
   - Armazenamento local da imagem com salvamento exclusivo do path absoluto no banco.
   - Verificação dinâmica de caminhos locais e avatar fallback (iniciais do nome) quando a imagem física for removida.
   - Pesquisa de contatos em tempo real por nome e telefone.

3. **Lista de Tarefas (Reativa com Provider)**
   - To-do board reativo utilizando **Provider** para o gerenciamento de estado.
   - CRUD completo das tarefas diretamente conectado à Parse REST API (sem listas voláteis em memória).
   - Classificação e identificação visual por prioridades (Alta: Vermelho, Média: Laranja, Baixa: Verde).
   - Filtros dinâmicos: Todas, Pendentes e Concluídas.
   - Seleção de data limite de entrega via DatePicker nativo.

4. **Chat por Salas (Firestore Real-time)**
   - Sistema de conversas em tempo real impulsionado por streams do **Firebase Cloud Firestore**.
   - Fluxo de entrada solicitando o nome de identificação do usuário.
   - Escolha ou criação de salas de bate-papo em tempo real.
   - Sincronização atômica das mensagens com subcoleções (`rooms/{roomId}/messages`) e atualização dinâmica do painel principal da sala (`lastMessage` e `lastMessageAt`) via escrita em lote (Firestore Batch).
   - Customização de balões de mensagens divididos entre remetente (cor primária alinhada à direita) e outros usuários.

---

## 🛠️ Tecnologias e Dependências

- **Core**: Flutter & Dart (Material 3 Theme System)
- **State Management**: Provider (ChangeNotifier)
- **HTTP client**: Dio (configurado com logs de depuração, interceptadores e timeouts de 15s)
- **Backend Services**: Back4App REST API & Firebase Cloud Firestore
- **Utilities**: Image Picker, Path Provider, Flutter Dotenv, e Intl.

---

## ⚙️ Configuração e Instalação

### 1. Requisitos Prévios
- Flutter SDK instalado (versão estável mais recente).
- Conta no [Back4App](https://www.back4app.com) e um app criado.
- Projeto no console do [Firebase](https://console.firebase.google.com) com Firestore ativado.

### 2. Variáveis de Ambiente
Na raiz do projeto, crie o arquivo `.env` baseado no `.env.example`:

```env
BACK4APP_BASE_URL=https://parseapi.back4app.com
BACK4APP_APP_ID=COLOQUE_SEU_APP_ID_AQUI
BACK4APP_REST_API_KEY=COLOQUE_SUA_REST_API_KEY_AQUI
VIACEP_BASE_URL=https://viacep.com.br/ws
```

### 3. Integração com Firebase
- Baixe o arquivo `google-services.json` (do seu projeto Android do Firebase) e coloque-o em `android/app/`.
- Baixe o arquivo `GoogleService-Info.plist` (do seu projeto iOS do Firebase) e insira-o no Xcode na pasta `Runner/`.

### 4. Executando o Projeto
Instale as dependências e inicie a execução:

```bash
# Baixar dependências
flutter pub get

# Rodar os testes unitários
flutter test

# Iniciar emulador/dispositivo
flutter run
```

---

## 📝 Checklist de Entrega DIO

### Módulo CEP
- [x] Consultar CEP no ViaCEP
- [x] Validar formato e dígitos numéricos
- [x] Impedir duplicidade no banco
- [x] Cadastrar CEP se não existir no Back4App
- [x] Permitir edição e exclusão de CEPs salvos

### Módulo Agenda de Contatos
- [x] Cadastro completo de contatos (Nome, Telefone, E-mail, Observações)
- [x] Seleção de foto de perfil
- [x] Persistência exclusiva do path da imagem na base
- [x] Avatar fallback quando a foto física não for encontrada

### Módulo Lista de Tarefas
- [x] Gerenciamento de estado reativo com Provider
- [x] Integração completa com o banco de dados Back4App
- [x] Classificação visual de prioridades e seleção de data de vencimento

### Módulo Chat por Salas
- [x] Identificação de sessão por apelido
- [x] Listagem e criação dinâmica de salas no Firestore
- [x] Stream Builder para atualização em tempo real
- [x] Escritas atômicas em lote (Messages + Room updates)
