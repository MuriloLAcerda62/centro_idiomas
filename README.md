# Centro de Idiomas - Flutter + API REST

Aplicativo Flutter com CRUD completo do recurso **curso** (idioma, nível, vagas),
consumindo uma API REST já disponibilizada pelo professor.

**Disciplina:** CMP2304 - Tecnologia de Construção de Software I (Prova P4)
**Aluno(a):** Murilo Lacerda

## URL-base utilizada
- Android (emulador): `http://10.0.2.2:3000/cursos`
- iOS / Web: `http://localhost:3000/cursos`
- Dispositivo físico: ajustar o IP em `lib/services/curso_service.dart`

## Como executar
1. Suba a API do professor na porta 3000.
2. Crie as pastas de plataforma (se necessário): `flutter create .`
3. `flutter pub get`
4. `flutter run`

### Configurações de rede (HTTP)
- **Android:** em `android/app/src/main/AndroidManifest.xml`, dentro de `<application>`, adicione
  `android:usesCleartextTraffic="true"` e, antes dele, `<uses-permission android:name="android.permission.INTERNET"/>`.
- **iOS:** em `ios/Runner/Info.plist`, adicione `NSAppTransportSecurity` com `NSAllowsLocalNetworking = true`.

## Funcionalidades
- GET: lista cursos (idioma, nível, vagas)
- POST: cadastra via formulário com validação
- PUT: edita com formulário pré-preenchido (id preservado)
- DELETE: exclui com diálogo de confirmação
- Listagem atualizada após cada operação; erros da API exibidos ao usuário

## Estrutura
```
lib/
  main.dart
  models/curso.dart
  services/curso_service.dart
  pages/lista_page.dart
  pages/form_page.dart
```
