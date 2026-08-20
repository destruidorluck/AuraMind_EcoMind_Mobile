<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&height=150&color=0:050816,45:111a3a,75:4b0082,100:00ffff&section=header&text=AuraMind%20Flutter&fontColor=ffffff&fontSize=38&fontAlignY=38"/>

<div align="center">

# Aplicativo AuraMind

### Guia técnico de desenvolvimento, dados, mídia e release

<p>
  <a href="../README.md">Projeto</a> |
  <a href="./supabase/aura_mind_schema.sql">Supabase</a> |
  <a href="../guidelines/Guidelines.md">Arquitetura</a> |
  <a href="../CHANGELOG.md">Changelog</a>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.44-0B1020?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.12-111827?style=for-the-badge&logo=dart&logoColor=00D9FF" alt="Dart" />
  <img src="https://img.shields.io/badge/Release-1.0.2%2B3-4B0082?style=for-the-badge" alt="Release" />
</p>

</div>

## Módulos

| Pasta | Responsabilidade |
|---|---|
| `lib/core` | configuração, tema, rede e armazenamento |
| `lib/features` | repositórios e contratos de domínio |
| `lib/services` | áudio, plataforma, Bluetooth e notificações |
| `lib/state` | sessão e estado global |
| `lib/screens` | shell, rotas e telas |
| `lib/widgets` | componentes compartilhados |
| `supabase` | schema consolidado e migrations |
| `test` | testes automatizados |

## Instalação

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run
```

## Supabase

O contrato vigente é:

```text
profiles
|- id
|- email
|- full_name
|- avatar_url
|- avatar_path
`- updated_at
```

Não utilize `profiles.name`: essa coluna não existe no projeto compartilhado
com o site.

### Storage

| Conteúdo | Bucket | Caminho |
|---|---|---|
| perfil principal | `avatars` público | `users/<uid>/profile/avatar-<timestamp>.<ext>` |
| membro gerenciado | `aura-profile-photos` privado | `<owner>/managed/<id>/avatar.<ext>` |
| grupo | `aura-profile-photos` privado | `<owner>/groups/<id>/avatar.<ext>` |

Migration:

```text
supabase/migrations/20260619_profile_storage_alignment.sql
```

O app só substitui a foto mostrada depois de confirmar upload e `upsert` no
Supabase. A imagem anterior é removida apenas após a confirmação.

## Áudio em Background

O aplicativo usa:

- `just_audio` para reprodução;
- `audio_service` para notificação, tela bloqueada e botões de mídia;
- `audio_session` para coordenar o foco de áudio.

O backend deve retornar:

```json
{
  "music": {
    "audio_url": "https://backend/api/music/audio/<video_id>",
    "video_id": "xxxxxxxxxxx",
    "youtube_url": "https://www.youtube.com/watch?v=xxxxxxxxxxx",
    "title": "Faixa",
    "artist": "Artista",
    "thumbnail_url": "https://..."
  }
}
```

`audio_url` é a fonte interna. `youtube_url` serve somente para abrir o YouTube
externamente.

## Android

O Manifest declara o foreground service de mídia e o `MainActivity` herda de
`AudioServiceActivity`. O MethodChannel de telefonia continua registrado no
mesmo arquivo Kotlin.

Permissões importantes:

- `POST_NOTIFICATIONS`;
- `FOREGROUND_SERVICE`;
- `FOREGROUND_SERVICE_MEDIA_PLAYBACK`;
- `WAKE_LOCK`.

## Build

```powershell
flutter build apk --release --no-pub
```

Saída:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Checklist Manual

- entrar, fechar o processo e abrir novamente;
- trocar foto e confirmar no site;
- iniciar música e navegar por todas as abas;
- bloquear o aparelho e usar os controles de mídia;
- testar próxima, anterior, pause, seek e stop;
- testar Bluetooth, EcoMind, alarmes e voz.
- testar Wi-Fi 2,4 GHz no EcoMind/ESP32 e comandos de lâmpada via Home Assistant.

<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&height=110&color=0:00ffff,35:4b0082,70:111a3a,100:050816&section=footer"/>
