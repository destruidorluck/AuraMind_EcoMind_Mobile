<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&height=170&color=0:050816,40:111a3a,72:4b0082,100:00ffff&section=header&text=AuraMind%20Mobile&fontColor=ffffff&fontSize=42&fontAlignY=35&desc=Eco%20Mind%20%E2%80%A2%20A%20Luz%20do%20Seu%20Pensamento&descAlignY=58"/>

<div align="center">

# AuraMind Mobile

### IA conversacional, automação residencial e experiência multimodal no Android

<p>
  <a href="./README.md">Início</a> |
  <a href="./flutter_app/README.md">Aplicativo</a> |
  <a href="./flutter_app/supabase/aura_mind_schema.sql">Supabase</a> |
  <a href="./guidelines/Guidelines.md">Docs</a> |
  <a href="./CHANGELOG.md">Changelog</a>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-Mobile-0B1020?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-Language-111827?style=for-the-badge&logo=dart&logoColor=00D9FF" alt="Dart" />
  <img src="https://img.shields.io/badge/Flask-Backend-111827?style=for-the-badge&logo=flask&logoColor=00FFFF" alt="Flask" />
  <img src="https://img.shields.io/badge/Supabase-Auth%20%26%20Data-062B2B?style=for-the-badge&logo=supabase&logoColor=3ECF8E" alt="Supabase" />
  <img src="https://img.shields.io/badge/Android-24%2B-001B2E?style=for-the-badge&logo=android&logoColor=3DDC84" alt="Android" />
  <img src="https://img.shields.io/badge/Release-1.0.2%2B3-4B0082?style=for-the-badge" alt="Release 1.0.2+3" />
</p>

</div>

> AuraMind combina voz, texto, música, automação e feedback contextual para reduzir fricção cognitiva e deixar a rotina mais fluida.

## Visão Geral

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Experiência</h3>
      <ul>
        <li>assistente multimodal por voz e texto</li>
        <li>música em segundo plano com controles do Android</li>
        <li>EcoMind, Bluetooth, dispositivos, grupos e rotinas</li>
        <li>perfis sincronizados com Supabase</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Stack Principal</h3>
      <ul>
        <li><code>flutter_app/</code>: aplicativo Flutter</li>
        <li><code>Supabase</code>: autenticação, dados e imagens</li>
        <li><code>Flask</code>: IA, voz e resolução de áudio</li>
        <li><code>audio_service</code>: mídia em background</li>
      </ul>
    </td>
  </tr>
</table>

## Arquitetura Rápida

```text
Mobile_auramind/
|- flutter_app/
|  |- lib/core/          # configuração, tema e rede
|  |- lib/features/      # repositórios por domínio
|  |- lib/screens/       # telas e navegação
|  |- lib/services/      # áudio, Bluetooth e recursos nativos
|  |- lib/state/         # estado global
|  |- supabase/          # schema e migrations
|  `- test/              # testes Flutter
|- guidelines/           # documentação técnica
`- CHANGELOG.md
```

O backend Flask permanece no repositório do site:

```text
front_Aura_Mind/server/server.py
```

## Quickstart

### 1. Dependências

```powershell
cd flutter_app
flutter pub get
```

### 2. Supabase

Execute primeiro:

```text
flutter_app/supabase/migrations/20260619_profile_storage_alignment.sql
```

Depois, para uma instalação nova, execute o schema consolidado:

```text
flutter_app/supabase/aura_mind_schema.sql
```

### 3. Executar

```powershell
flutter run `
  --dart-define=ORACLE_API_BASE_URL=https://seu-backend `
  --dart-define=SUPABASE_URL=https://seu-projeto.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=sua-chave-publicavel
```

## Ambiente

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Flutter</h3>
      <ul>
        <li><code>ORACLE_API_BASE_URL</code></li>
        <li><code>SUPABASE_URL</code></li>
        <li><code>SUPABASE_ANON_KEY</code></li>
        <li><code>AURA_WEB_REDIRECT_URL</code></li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Backend Flask</h3>
      <ul>
        <li><code>YOUTUBE_API_KEY</code></li>
        <li><code>AURA_PUBLIC_BASE_URL</code></li>
        <li><code>SPOTIFY_*</code></li>
        <li><code>GEMINI_API_KEY</code> / <code>GROQ_API_KEY</code></li>
        <li><code>HOME_ASSISTANT_URL</code> / <code>HOME_ASSISTANT_TOKEN</code></li>
      </ul>
    </td>
  </tr>
</table>

## Perfis e Imagens

- o perfil principal usa `profiles.full_name`;
- o avatar principal usa o bucket público `avatars`;
- o caminho oficial é `users/<userId>/profile/avatar-<timestamp>.<ext>`;
- membros e grupos permanecem no bucket privado `aura-profile-photos`;
- fotos privadas são exibidas por URL assinada;
- imagens antigas não são apagadas durante a migration.

## Música

O servidor retorna `music.audio_url` apontando para
`/api/music/audio/<video_id>`. O aplicativo reproduz esse áudio com
`just_audio` e `audio_service`.

- não existe iframe ou vídeo oculto dentro do aplicativo;
- a música continua ao trocar de tela ou bloquear o aparelho;
- play, pause, stop, anterior e próxima ficam disponíveis no Android;
- o link do YouTube é mantido somente como fallback externo.

## Lâmpadas e EcoMind

- lâmpadas Wi-Fi e EcoMind/ESP32 devem usar rede Wi-Fi 2,4 GHz;
- a PLW102 fica exposta no Home Assistant como entidade `light.*`;
- o app envia comandos para o backend Flask, que chama o Home Assistant;
- sem `HOME_ASSISTANT_URL` e `HOME_ASSISTANT_TOKEN`, o backend responde em modo simulado;
- a integração oficial Google Smart Home fica como caminho futuro, dependente de credenciais e action própria do Google.

## Qualidade e Build

```powershell
cd flutter_app
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --no-pub
```

Testes do backend:

```powershell
cd ../front_Aura_Mind/server
python -m unittest discover -s tests -p "test_*.py" -v
```

APK:

```text
flutter_app/build/app/outputs/flutter-apk/app-release.apk
```

## Troubleshooting

### A foto desaparece depois de reiniciar

- aplique a migration de perfil;
- confirme que `profiles` possui `full_name`, `avatar_url` e `avatar_path`;
- confirme que o bucket `avatars` está público;
- verifique se a linha do usuário contém uma URL em `avatar_url`.

### Música não inicia

- valide `GET /api/health`;
- confirme `youtube: true`;
- teste `/api/music/audio/<video_id>`;
- configure `AURA_PUBLIC_BASE_URL` quando o backend estiver atrás de proxy.

### Controles não aparecem na tela bloqueada

- permita notificações do Aura Mind;
- desative restrição de bateria para testes;
- confirme que a instalação usa o APK `1.0.2+3` ou superior.

## Mapa de Leitura

- [Aplicativo Flutter](./flutter_app/README.md)
- [Schema Supabase](./flutter_app/supabase/aura_mind_schema.sql)
- [Migration de perfil](./flutter_app/supabase/migrations/20260619_profile_storage_alignment.sql)
- [Guia técnico](./guidelines/Guidelines.md)
- [Histórico de versões](./CHANGELOG.md)

<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&height=130&color=0:00ffff,35:4b0082,70:111a3a,100:050816&section=footer"/>
