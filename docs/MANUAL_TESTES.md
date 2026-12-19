# Manual de testes — Porto Rotas Demo

Este manual explica como instalar e testar a versão de demonstração.

A demo não precisa de internet para as rotas, porque os dados são gerados na app. Só o mapa precisa de rede, porque usa os tiles do OpenStreetMap.

---

## 1. Requisitos

| Para | É preciso |
|---|---|
| Instalar o APK | Telemóvel **Android 7.0 ou superior** (64 ou 32 bits) |
| Instalar o `.ipa` | **iPhone com iOS 15 ou superior**, um computador (Windows ou Mac), um cabo USB e uma conta Apple |
| Compilar o código | **Flutter 3.50+** (Dart 3), **Android SDK** (API 37) e **JDK 17**. Android Studio ou VS Code é opcional |
| Compilar para iPhone | Um **Mac** com **Xcode** e Flutter 3.50+; iOS 15 ou superior |

---

## 2. Instalar sem compilar

### Android (APK)

1. No telemóvel, abrir a página **[Releases](../../../releases/latest)** do repositório e descarregar `porto-rotas-demo-<versão>.apk`.
2. Abrir o ficheiro descarregado: pela notificação, ou em *Ficheiros* → *Transferências*.
3. Quando o Android pedir, autorizar a app usada para abrir o ficheiro (Chrome ou Ficheiros) a **instalar apps desconhecidas**.
4. Se o **Play Protect** avisar que a app não é conhecida, tocar em *Mais detalhes* → **Instalar mesmo assim**. O aviso aparece porque a app não vem da Play Store.
5. O instalador mostra o nome com a versão (ex.: "Porto Rotas Demo 1.2.1"). No ecrã inicial, a app chama-se **Porto Rotas Demo**.

### Samsung (One UI 6 ou mais recente)
- O **Bloqueador automático** impede a instalação de APK. Desligá-lo em *Definições → Segurança e privacidade → Bloqueador automático*; pode voltar a ser ligado depois de instalar.
- Para o lembrete funcionar com a app fechada, escolher *Definições → Apps → Porto Rotas Demo → Bateria → **Sem restrições***.

### Xiaomi, Huawei e outros
- Pode ser preciso ativar *Instalar apps desconhecidas* nas definições de segurança.
- Também pode ser preciso desativar a otimização de bateria para a app.

### Instalar no iPhone (IPA sem assinatura)

O iPhone só abre apps assinadas. O ficheiro `porto-rotas-demo-<versão>-unsigned.ipa` não está assinado, por isso tocar nele no iPhone não o instala. É preciso assiná-lo com uma conta Apple, num computador:

1. Descarregar o `.ipa` da página **[Releases](../../../releases/latest)** para o computador.
2. Instalar o [Sideloadly](https://sideloadly.io) (Windows ou Mac) ou o [AltStore](https://altstore.io). No Windows, também é preciso o iTunes descarregado do site da Apple, e não o da Microsoft Store.
3. Ligar o iPhone por USB e aceitar **Confiar neste computador**.
4. No Sideloadly, escolher o `.ipa` e o iPhone, indicar a conta Apple e iniciar.
5. No iPhone, em *Definições → Geral → VPN e gestão de dispositivos*, confiar na conta usada.
6. No iOS 16 ou superior, ativar *Definições → Privacidade e segurança → Modo de programador* e reiniciar.

**A ter em conta:**
- Com uma conta Apple gratuita, a app deixa de abrir ao fim de **7 dias** e tem de ser instalada de novo. O limite é de 3 apps deste tipo por iPhone.
- O Sideloadly e o AltStore são programas de terceiros, sem ligação a este projeto, e pedem os dados da conta Apple. É preferível usar uma conta secundária.
- A versão iOS só foi testada num simulador, e não num iPhone físico.

### Verificar o ficheiro (opcional)
Na página da *release* está o SHA-256 de cada ficheiro. No Windows (PowerShell), o valor calculado deve ser igual:
```powershell
Get-FileHash .\porto-rotas-demo-<versão>.apk -Algorithm SHA256
```

---

## 3. Compilar a partir do código

```bash
git clone <url-do-repositório>
cd porto-rotas-demo
flutter pub get
flutter doctor          # confirmar que o Android SDK está pronto
```

| Objetivo | Comando |
|---|---|
| Correr no telemóvel ou emulador | `flutter run` |
| Correr os testes | `flutter test` |
| Análise estática | `flutter analyze` |
| APK final (todos os telemóveis) | `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` |
| APK por arquitetura (mais pequenos) | `flutter build apk --release --split-per-abi` |

### iPhone (num Mac)

| Objetivo | Comando |
|---|---|
| Correr no simulador | `open -a Simulator` e depois `flutter run` |
| Teste ponta a ponta no simulador | `flutter test integration_test` |
| Compilar sem assinatura | `flutter build ios --release --no-codesign` |

Para instalar num iPhone, abrir `ios/Runner.xcworkspace` no Xcode, escolher a equipa em *Signing & Capabilities* (basta uma conta Apple gratuita; a app expira ao fim de 7 dias) e correr `flutter run --release`.

### Notas

- **Assinatura:** sem o ficheiro `android/key.properties`, a versão *release* é assinada com a chave de *debug* do computador. Serve para testar. Para publicar, criar uma chave própria e o `android/key.properties` (estão no `.gitignore`).
- **Telemóvel por USB:** ativar as *Opções do programador* (tocar 7 vezes em *Número de compilação*) e depois a **Depuração USB**.

---

## 4. Cenários de teste

No 1.º arranque, a app pede autorização para a localização.
- Se for permitida, a origem passa a ser a posição atual.
- Se for recusada, a app continua a funcionar: basta escolher a origem na pesquisa ou no mapa.

### 4.1 Pesquisa e rotas
| # | Passos | Resultado esperado |
|---|---|---|
| 1 | Na **origem**, escrever `trindade` | Aparece "Trindade" nas sugestões |
| 2 | Escolher "Trindade". No **destino**, escrever `matosinhos` e escolher "Matosinhos Sul" | Após ~0,5 s aparecem várias rotas (a pé, autocarro, metro e combinações) |
| 3 | Escrever `sao bento`, sem acento | Encontra "São Bento" |
| 4 | Tocar no botão de **trocar** origem e destino | Os campos trocam e as rotas são recalculadas |
| 5 | Tocar num ponto do mapa | O ponto passa a ser origem ou destino |
| 6 | Repetir a mesma pesquisa | As rotas são as mesmas (os dados são estáveis para o mesmo pedido) |

### 4.2 Detalhe da rota
| # | Passos | Resultado esperado |
|---|---|---|
| 1 | Tocar numa rota com autocarro ou metro | Abre a linha temporal com os troços a pé, a linha, o destino, o operador "Demo …" e as paragens |
| 2 | Ver o mapa | O percurso aparece com a cor da linha e marcadores nas paragens |
| 3 | Procurar um troço com tempo real | Mostra o atraso ou adiantamento e a hora prevista no horário |
| 4 | Tocar numa paragem da linha temporal | A paragem fica destacada no mapa |
| 5 | Botão **ajustar rota** (canto superior direito do mapa) | O mapa enquadra o percurso todo |
| 6 | Na lista de rotas, ver a etiqueta à direita das linhas | Rotas com transporte mostram a zona (ex.: **Z2**); rotas só a pé não mostram |
| 7 | No detalhe, descer até ao fim da linha temporal | Aparece **Título necessário** com a zona, o preço, o passe 24 h, as zonas (DEMO1, DEMO2…) e o passe mensal |
| 8 | Arrastar a pega do painel para cima e depois para baixo | O painel passa a 2/3 do ecrã, volta a meio ecrã e, por fim, fica minimizado com o resumo da rota |
| 9 | Tocar na pega sem arrastar | Nada muda, e o mapa não regista o toque |
| 10 | Num troço a pé, tocar em **Navegar a pé** | Abre o Google Maps com a navegação a pé até à paragem ou ao destino |
| 11 | Repetir com um destino mais longe (ex.: Trindade → Matosinhos Sul) | A zona sobe (Z3 ou Z4) e o preço também |

### 4.3 Horário e opções
| # | Passos | Resultado esperado |
|---|---|---|
| 1 | Tocar em **Agora** e escolher *Chegar às*, amanhã, 09:00 | As rotas chegam antes das 09:00 |
| 2 | Em **Opções**, deixar só *Metro* | Só aparecem rotas de metro (com troços a pé) |
| 3 | Em **Opções**, mudar o **Idioma** para English, Français e Español | Toda a interface muda logo; cada idioma tem a sua bandeira |
| 4 | Em **Opções**, mudar o **Tema** para escuro | A interface e o mapa ficam em modo escuro |
| 5 | Fechar e voltar a abrir a app | As opções, o idioma e o tema mantêm-se |
| 6 | Em **Opções**, tocar em **Versão …** (canto inferior esquerdo) | Mostra a versão instalada e abre esta página do GitHub no navegador |

### 4.4 Favoritos e partilha
| # | Passos | Resultado esperado |
|---|---|---|
| 1 | Marcar "Casa da Música" como favorito (estrela) | Aparece na lista de favoritos |
| 2 | Abrir os favoritos, arrastar para reordenar e remover um | A ordem e a remoção ficam guardadas |
| 3 | Tocar num ponto do mapa, tocar na estrela da caixa e escolher **Guardar este ponto** | Pede um nome e guarda o ponto nos favoritos. Também funciona com "A minha localização" |
| 4 | Em **Opções → Favoritos**, tocar no lápis de um ponto | O nome muda. As paragens não têm lápis |
| 5 | Numa rota, tocar em **Partilhar** e escolher "hora de chegada" ou "trajeto completo" | Abre a partilha do Android com o texto e uma ligação para o mapa |

### 4.5 Lembrete de partida
| # | Passos | Resultado esperado |
|---|---|---|
| 1 | Numa rota que parte daqui a mais de 5 min, tocar no **sino** | Pede autorização de notificações (1.ª vez) e mostra uma notificação com a contagem decrescente |
| 2 | Fechar a app | A notificação continua a contar |
| 3 | Esperar até 5 min antes da partida | Toca o alarme. Se não tocar, ver *Definições → Apps → Porto Rotas Demo → Alarmes e lembretes* |
| 4 | Tocar em **Desligar lembrete** na notificação (ou no sino) | O lembrete desliga-se |

**No iPhone** o comportamento é diferente: em vez da contagem decrescente aparece um aviso silencioso com a hora de partida, e o alarme toca uma vez, com o som de notificação. Não toca com o iPhone em silêncio. Fechar a app não cancela o alarme.

### 4.6 Testes automáticos
```bash
flutter test
```
Os testes cobrem:
- a leitura de rotas, os atrasos e a hora prevista;
- o filtro por transportes;
- a hora de partida e a passagem da meia-noite;
- o PlannerViewModel (pesquisa, respostas atrasadas, preferências);
- os favoritos (guardar um ponto e mudar o nome) e o horário (agora, partir às, chegar às);
- a linha temporal e as alturas do painel;
- o lembrete no iPhone (alarme agendado, botão "Desligar");
- o lembrete (reagendar com atraso, desligar depois da partida);
- os idiomas e o idioma do sistema;
- os dados de demonstração;
- o desenho das bandeiras.

Resultado esperado: **All tests passed!**

---

## 5. Problemas comuns

| Problema | Solução |
|---|---|
| "App não instalada" | Desinstalar uma versão antiga assinada com outra chave, ou confirmar que o APK é o certo para o telemóvel. O APK universal serve em todos |
| Instalação bloqueada (Samsung) | Desligar o *Bloqueador automático* (ver 2) |
| Mapa em branco | Sem internet: o mapa precisa de rede (as rotas não) |
| O lembrete não toca | Bateria *Sem restrições*, notificações permitidas e *Alarmes e lembretes* ativo |
| Não encontra um local | A demo só conhece cerca de 30 locais do Porto (ex.: Aliados, Boavista, Campanhã, Foz, Gaia, Maia, Aeroporto). Também se pode tocar no mapa |
