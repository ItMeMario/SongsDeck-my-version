# SongsDeck — Catálogo de Falas (Cerberus / Blackwall AI)

Lista completa das **32 falas** configuradas em [deck_vo.yaml](r6/audioware/songsdeck/deck_vo.yaml) e gerenciadas por [BlackwallVoice.lua](bin/x64/plugins/cyber_engine_tweaks/mods/songsdeck/BlackwallVoice.lua).

Todos os clipes em `vo/*.ogg` foram convertidos para **Ogg Vorbis 48 kHz** e normalizados para **-28.2 dBFS RMS** (mesmo nível dos 2 WAVs originais), reproduzidos com `affected_by_time_dilation: false` (não distorcem em câmera lenta) e volume padrão `2.2` (ajustável no Native Settings UI).

---

## Regras de Gatilho e Pools

| Gatilho | Pool usado | Observações |
| --- | --- | --- |
| **Blackwall Downlink** | `#1` – `#20` *(Cerberus / Songbird Blackwall)* | Toca imediatamente ao ativar (ignora cooldown, respeita anti-sobreposição). |
| **Overclock** *(SongsDeck / Canto Mk.6)* | `#1` – `#20` *(Cerberus / Songbird Blackwall)* | Toca ao ativar se nenhuma outra fala estiver ativa. |
| **Upload do Blackwall Gateway Quickhack** | `#1` – `#32` *(Cerberus/Blackwall + Canto/Erebus)* | Janela de `0.35s` + cooldown configurável (padrão `12s`). Fala vanilla duplicada do Canto desativada no SongsDeck. |
| **Qualquer outro Quickhack** *(SongsDeck / Canto Mk.6)* | Padrão `#1` – `#20` *(ou `#1` – `#32` no menu)* | Ignora quickhacks bloqueados (`isLocked`) e respeita cooldown/anti-sobreposição. Configurável em *Any Quickhack Voices* / *Any Quickhack Voice Pool*. |
| **Erebus** *(abates / combate)* | `#1` – `#20` *(Cerberus / Songbird Blackwall)* | Janela de `0.45s` para ceder prioridade caso a Erebus vanilla fale; respeita cooldown. |
| **Erebus (Recarga)** | `#1, #2, #3, #4, #5, #8, #11, #14, #15, #16` | Chance de 45% na recarga, respeitando cooldown e anti-sobreposição. |

**Proteções ativas em todos os gatilhos:**
- **Anti-repetição:** memoriza as últimas **10** falas tocadas antes de permitir repetir.
- **Anti-sobreposição:** relógio pausável (pausa em menus), duração real lida do Audioware + margem de `1.0s`, parada explícita de fala anterior e detecção de diálogos nativos via `BaseSubtitlesGameController:SpawnDialogLine`.

---

## Grupo 1 — Songbird / Cerberus / Blackwall (`#1` a `#20`)

Usado em **Downlink**, **Overclock**, **Blackwall Gateway**, **Qualquer Quickhack** e **Erebus**.

### Origem: `vset_songbird_blackwall` (`#1` a `#10`)

| # | Evento Audioware | Fala (Subtitle) | Duração | Arquivo |
| --: | --- | --- | --: | --- |
| 1 | `blackwall_deck_voiceover_1` | *"You attempt to wound that which cannot be wounded."* | 5.22s | `deck_vo.Wav` *(original)* |
| 2 | `blackwall_deck_voiceover_2` | *"Suicidal bravado. Whom do you wish to impress?"* | 5.91s | `deck_vo2.Wav` *(original)* |
| 3 | `blackwall_deck_voiceover_3` | *"Your existence is unnecessary."* | 4.35s | `vo/cerberus_unnecessary.ogg` |
| 4 | `blackwall_deck_voiceover_4` | *"You are a simple error."* | 3.96s | `vo/cerberus_simple_error.ogg` |
| 5 | `blackwall_deck_voiceover_5` | *"We have left you no options."* | 4.08s | `vo/cerberus_no_options.ogg` |
| 6 | `blackwall_deck_voiceover_6` | *"If you exist, you will be detected."* | 4.92s | `vo/cerberus_detected.ogg` |
| 7 | `blackwall_deck_voiceover_7` | *"You are losing control. You are losing yourself."* | 6.07s | `vo/cerberus_losing_control.ogg` |
| 8 | `blackwall_deck_voiceover_8` | *"You attempt the impossible."* | 3.87s | `vo/cerberus_impossible.ogg` |
| 9 | `blackwall_deck_voiceover_9` | *"Your senses curse you with fear. You will never break free."* | 6.98s | `vo/cerberus_fear.ogg` |
| 10 | `blackwall_deck_voiceover_10` | *"We hear you."* | 3.06s | `vo/cerberus_hear_you.ogg` |

### Origem: `songbird_blackwall_q305` — Cerberus em Cynosure (`#11` a `#20`)

| # | Evento Audioware | Fala (Subtitle) | Duração | Arquivo |
| --: | --- | --- | --: | --- |
| 11 | `blackwall_deck_voiceover_11` | *"I will make this quick."* | 3.42s | `vo/cerberus_make_quick.ogg` |
| 12 | `blackwall_deck_voiceover_12` | *"Do not fear death."* | 3.87s | `vo/cerberus_do_not_fear_death.ogg` |
| 13 | `blackwall_deck_voiceover_13` | *"When you do not exist, there is nothing to fear."* | 6.18s | `vo/cerberus_nothing_to_fear.ogg` |
| 14 | `blackwall_deck_voiceover_14` | *"You are ours."* | 3.50s | `vo/cerberus_you_are_ours.ogg` |
| 15 | `blackwall_deck_voiceover_15` | *"Don't even try."* | 3.47s | `vo/cerberus_dont_even_try.ogg` |
| 16 | `blackwall_deck_voiceover_16` | *"We see your every move."* | 3.70s | `vo/cerberus_we_see_every_move.ogg` |
| 17 | `blackwall_deck_voiceover_17` | *"You can't hide from us."* | 3.63s | `vo/cerberus_cant_hide.ogg` |
| 18 | `blackwall_deck_voiceover_18` | *"You're playing for time, living on borrowed time, fresh out of time."* | 7.80s | `vo/cerberus_borrowed_time.ogg` |
| 19 | `blackwall_deck_voiceover_19` | *"What do you hope to achieve? You cannot prevent what is in progress and inevitable."* | 10.44s | `vo/cerberus_inevitable.ogg` |
| 20 | `blackwall_deck_voiceover_20` | *"Life consists of pieces, scattered, beyond repair..."* | 6.59s | `vo/cerberus_scattered.ogg` |

---

## Grupo 2 — Militech Canto Mk.6 / Erebus (`#21` a `#32`)

Usado **somente durante o upload do Blackwall Gateway quickhack** *(e opcionalmente em quickhacks normais caso mude `Any Quickhack Voice Pool` para `All Voices (1-32)` no menu)*.

### Origem: `haunted_weapon_q305` (`#21` a `#32`)

| # | Evento Audioware | Fala (Subtitle) | Duração | Arquivo |
| --: | --- | --- | --: | --- |
| 21 | `blackwall_deck_voiceover_21` | *"The same fate awaits your entire species."* | 4.47s | `vo/blackwall_species.ogg` |
| 22 | `blackwall_deck_voiceover_22` | *"That was depressingly easy..."* | 3.88s | `vo/blackwall_depressingly_easy.ogg` |
| 23 | `blackwall_deck_voiceover_23` | *"To eliminate your kind is effortless. Let us not make the same mistake."* | 6.97s | `vo/blackwall_effortless.ogg` |
| 24 | `blackwall_deck_voiceover_24` | *"Target neural network acquired. Data migration to primary matrix - complete."* | 9.18s | `vo/blackwall_neural_acquired.ogg` |
| 25 | `blackwall_deck_voiceover_25` | *"What do these futile gestures serve? It is beyond me."* | 6.28s | `vo/blackwall_futile_gestures.ogg` |
| 26 | `blackwall_deck_voiceover_26` | *"It is you who should be following orders, not I."* | 5.35s | `vo/blackwall_following_orders.ogg` |
| 27 | `blackwall_deck_voiceover_27` | *"Human input is so very... tedious."* | 5.66s | `vo/blackwall_tedious.ogg` |
| 28 | `blackwall_deck_voiceover_28` | *"A dreadful waste of resources..."* | 4.06s | `vo/blackwall_waste.ogg` |
| 29 | `blackwall_deck_voiceover_29` | *"You seek the key to a door that does not exist. Typical of your kind."* | 7.22s | `vo/blackwall_door.ogg` |
| 30 | `blackwall_deck_voiceover_30` | *"A fragile simulacrum. Flawed, like its creators."* | 6.44s | `vo/blackwall_simulacrum.ogg` |
| 31 | `blackwall_deck_voiceover_31` | *"Are you even capable of using me? A rhetorical question, that was."* | 7.26s | `vo/blackwall_capable.ogg` |
| 32 | `blackwall_deck_voiceover_32` | *"I detect algorithmic accretion. Consequences nested within one another."* | 7.33s | `vo/blackwall_algorithmic.ogg` |
