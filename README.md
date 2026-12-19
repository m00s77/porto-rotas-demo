<p align="center">
  <img src="assets/branding/logo_mark.png" alt="Logótipo do Porto Rotas" width="200">
</p>

<h1 align="center">Porto Rotas — Demo</h1>

<p align="center">
  Planeador de rotas de transportes públicos para a Área Metropolitana do Porto, para Android e iOS, feito em Flutter.<br>
  <b>Versão de demonstração: todos os horários, linhas e operadores são fictícios.</b>
</p>

<p align="center">
  <a href="../../releases/latest"><b>⬇️ Descarregar: Android (APK) · iOS (IPA sem assinatura)</b></a><br>
  <a href="docs/MANUAL_TESTES.md#instalar-no-iphone-ipa-sem-assinatura">Como instalar no iPhone</a> ·
  <a href="docs/MANUAL_TESTES.md">Manual de testes</a>
</p>

---

## Objetivo

O Porto Rotas responde a uma pergunta simples: **"como chego de A a B de transportes públicos, e quando tenho de sair?"**

A app junta numa só experiência:
- o planeamento de rotas (autocarro, metro, comboio e a pé), com a zona e o preço do título necessário;
- a hora de partida em contagem decrescente;
- um lembrete com alarme que avisa quando está na hora de sair.

Também mostra o percurso no mapa, guarda os locais favoritos e permite partilhar a hora de chegada.

A versão real usa a API de um parceiro de dados de transportes, com autorização. Esse acesso não pode ser publicado, por isso **este repositório tem só a versão de demonstração**.
- Os dados vêm de uma fonte fictícia (`DemoTripRepository`) gerada na própria app, sem rede nem chaves.
- O resto da app (interface, lógica, lembretes, idiomas) segue a versão real.

> Os nomes e as coordenadas dos locais são pontos públicos da cidade. As linhas ("D42", "MA"), os horários, os atrasos, as zonas e preços e os operadores ("Demo Bus", "Demo Metro", "Demo Rail") são inventados e não correspondem a nenhum serviço real.

## Capturas de ecrã

| Planeador | Rotas | Detalhe | Opções |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01_planner.png" width="200"> | <img src="docs/screenshots/02_routes.png" width="200"> | <img src="docs/screenshots/03_detail.png" width="200"> | <img src="docs/screenshots/04_options.png" width="200"> |

| Pesquisa | Horário | Modo escuro | Lembrete e painel minimizado |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/05_search.png" width="200"> | <img src="docs/screenshots/06_datetime.png" width="200"> | <img src="docs/screenshots/07_dark.png" width="200"> | <img src="docs/screenshots/08_reminder.png" width="200"> |

| Painel expandido e título necessário | Favoritos |
|:---:|:---:|
| <img src="docs/screenshots/09_fare.png" width="200"> | <img src="docs/screenshots/10_favorites.png" width="200"> |

## Funcionalidades

**Planeamento**
- Pesquisa de origem e destino com sugestões. A pesquisa ignora acentos e maiúsculas.
- Origem automática na posição atual. Também se pode escolher um ponto tocando no mapa, e trocar origem e destino com um toque.
- **Horário** num só sítio: *Agora*, *Partir às* ou *Chegar às*, até 15 dias à frente.
- Até 5 rotas alternativas, com as horas, a duração, as linhas usadas e a zona do título (ex.: "Z2").
- Contagem decrescente até à partida ("Faltam 7 min para…").

**Detalhe da rota**
- Linha temporal da origem ao destino, com todos os troços: a pé (com a distância), linha, destino da linha, operador, paragens intermédias e códigos de paragem.
- Nos transbordos, mostra a paragem de saída e a de entrada.
- Tempo real (simulado na demo): atraso ou adiantamento e a hora prevista no horário.
- Percurso desenhado no mapa com a cor de cada linha. Tocar numa paragem destaca-a no mapa.
- Navegação a pé no Google Maps em todos os troços a pé, incluindo nos transbordos.
- Título de transporte necessário: zona, preço da viagem, passe de 24 h, zonas atravessadas e passe mensal equivalente (valores ilustrativos na demo).

**Painel ajustável**
- O painel sobre o mapa ajusta-se só por arrastamento: minimizado, altura normal ou, no detalhe de uma rota, 2/3 do ecrã.
- Minimizado, mostra o percurso, a contagem decrescente e o sino do lembrete.
- Falhar a pega por pouco não conta como toque no mapa.

**Favoritos**
- Guardar paragens, um ponto tocado no mapa ou a localização atual, com um nome à escolha.
- Mudar o nome dos pontos guardados, reordenar a arrastar e remover.

**Lembrete de partida**
- Notificação contínua com contagem decrescente, que continua com a app fechada (Android; ver [diferenças no iOS](#diferenças-no-ios)).
- Alarme 5 minutos antes da partida.
- O lembrete reagenda-se quando o transporte se atrasa (tempo real) e desliga-se depois da partida.

**Personalização**
- Transportes a usar (autocarro, metro, comboio, a pé), distância máxima a pé e prioridade (mais rápida, menos transbordos, menos caminhada).
- Tema claro, escuro ou do sistema.
- Versão instalada no fundo das Opções, com ligação para este repositório.
- **4 idiomas**: Português (PT), English, Français e Español. Por omissão segue o idioma do sistema; as bandeiras são desenhadas com `CustomPainter`.

**Partilha**
- Partilhar a hora de chegada prevista ("Vou a caminho de…") ou o trajeto completo, passo a passo, com uma ligação para o mapa.

## Tecnologias

| Área | Tecnologia |
|---|---|
| Linguagem e framework | **Dart 3**, **Flutter** (Material 3), Android e iOS |
| Arquitetura | MVVM com **Provider** (`ChangeNotifier`), repositório por interface (`TripRepository`), `Result<T>` em vez de exceções entre camadas |
| Mapa | **flutter_map** + **OpenStreetMap**, tiles guardados em disco (`flutter_cache_manager`) |
| Localização | **geolocator** |
| Notificações e alarmes | **flutter_local_notifications**, **timezone**, serviço em primeiro plano, alarmes exatos (Android), avisos agendados no sistema (iOS) |
| Armazenamento local | **shared_preferences** (opções, favoritos, tema, idioma) |
| Internacionalização | Classe `S` própria com 4 idiomas e escolha do idioma na app |
| Partilha e ligações | **share_plus**, **url_launcher** |
| Qualidade | `flutter_lints`, 59 testes unitários e de widgets (`flutter_test`), teste ponta a ponta (`integration_test`) num simulador de iPhone com **GitHub Actions** |

**Na versão real (não incluída aqui):**
- um proxy *serverless* guarda as credenciais da API fora da app;
- o canal entre a app e o proxy é cifrado;
- a app é compilada ofuscada;
- as atualizações obrigatórias são distribuídas fora da Play Store, com verificação SHA-256 do APK.

### Estrutura

```
lib/
├── config/      tema e configuração
├── core/        Result<T>, armazenamento local
├── data/        TripRepository (interface) e DemoTripRepository (dados fictícios)
├── domain/      regras: hora de partida, filtro por transportes
├── l10n/        textos em PT/EN/FR/ES e escolha do idioma
├── models/      Place, Trip, SubTrip, Passing, preferências
├── screens/     arranque e planeador
├── services/    localização, favoritos, lembretes, partilha, cache de mapas
├── viewmodels/  PlannerViewModel, ReminderController, pesquisa
└── widgets/     mapa, painel ajustável, cartões de rota, linha temporal, horário, opções, favoritos, bandeiras
test/            testes (modelos, regras, viewmodels, dados demo, widgets)
integration_test/  teste ponta a ponta (telemóvel ou simulador)
ios/ android/    projetos nativos
```

A app só conhece a interface `TripRepository`. Para ligar a uma fonte real basta outra implementação (por exemplo um cliente HTTP), sem mexer nos ecrãs.

### Diferenças no iOS

| | Android | iOS |
|---|---|---|
| Lembrete | Notificação fixa com contagem decrescente, mantida por um serviço em primeiro plano | Aviso silencioso com a hora de partida (o iOS não permite contagem decrescente numa notificação normal) |
| Alarme 5 min antes | Som de alarme, repetido até ser visto | Som de notificação, uma vez; respeita o modo silencioso e os modos de concentração |
| Atrasos em tempo real | Seguidos com a app fechada | Seguidos só com a app aberta; o alarme já agendado toca na mesma |

O iOS é compilado e testado num simulador em cada *commit* ([workflow](.github/workflows/ios.yml)). Ainda não foi testado num iPhone físico.

O `.ipa` disponível em [Releases](../../releases/latest) não está assinado, por isso **não instala diretamente** no iPhone: cada pessoa tem de o assinar com a sua conta Apple ([como instalar](docs/MANUAL_TESTES.md#instalar-no-iphone-ipa-sem-assinatura)). A instalação direta exige uma conta Apple Developer paga (TestFlight ou App Store).

### Limites do mapa (OpenStreetMap)

A demo usa os tiles públicos de `tile.openstreetmap.org`, um serviço gratuito mantido por voluntários e donativos. A [política de utilização](https://operations.osmfoundation.org/policies/tiles/) **não indica um número máximo de pedidos**: o serviço é prestado sem garantias e o acesso pode ser bloqueado sem aviso em caso de uso excessivo.

| Regra da política | Na demo |
|---|---|
| Pedir só os tiles da zona que se está a ver | O mapa só carrega a área visível |
| Não descarregar zonas em massa nem para uso offline | Não existe essa função |
| Guardar os tiles em cache (validade indicada pelo servidor; na falta dela, pelo menos 7 dias) | Cache em disco, até 4000 tiles e 30 dias sem uso |
| Identificar a app no *User-Agent* | `com.transports.route_planner.demo` |
| Mostrar os créditos no mapa | "©" no canto, que expande para os créditos do OpenStreetMap |

Serve para uma demonstração com poucos utilizadores. Uma app publicada deve usar um fornecedor de tiles pago ou um servidor próprio.

## Modelo de negócio

- **Para o utilizador:** gratuita, sem anúncios, sem conta e sem recolha de dados pessoais. As opções e os favoritos ficam só no telemóvel.
- **Custos baixos:** o *backend* da versão real é um proxy *serverless*, com custo próximo de zero até um volume elevado de utilizadores.
- **Fontes de receita possíveis:**
  - **B2B / licenciamento:** versão com a marca de operadores, municípios ou empresas (por exemplo, apoio à mobilidade dos colaboradores);
  - **Patrocínio institucional:** entidades de mobilidade ou ambiente interessadas em promover o transporte público;
  - **Funcionalidades premium opcionais:** lembretes recorrentes, widgets no ecrã inicial, rotas guardadas com alertas. As funções base continuam grátis.

## Como experimentar

- **Android (mais rápido):** descarregar o APK em [Releases](../../releases/latest) e instalar num telemóvel Android 7 ou superior.
- **iPhone:** descarregar o `.ipa` em [Releases](../../releases/latest) e assiná-lo num computador, com a própria conta Apple ([passos](docs/MANUAL_TESTES.md#instalar-no-iphone-ipa-sem-assinatura)). iOS 15 ou superior.
- **A partir do código:**
  ```bash
  flutter pub get
  flutter run          # telemóvel ligado por USB ou emulador
  flutter test         # testes
  flutter build apk --release
  flutter build ios --release   # só num Mac com Xcode
  ```

Os passos completos, incluindo a instalação em Samsung e Pixel e os cenários de teste, estão no **[Manual de testes](docs/MANUAL_TESTES.md)**.

## O que poderia ser melhorado

- **Dados reais abertos:** ligar a feeds **GTFS / GTFS-Realtime** públicos e a um motor de rotas como o **OpenTripPlanner**, em vez da fonte fictícia.
- **Percursos pelas ruas:** na demo o desenho do percurso é uma curva aproximada; com OSRM ou OpenTripPlanner seguiria as ruas.
- **iOS:** testar num iPhone físico, mostrar a contagem decrescente no ecrã bloqueado (*Live Activity*) e distribuir pelo TestFlight.
- **Mapa em produção:** os tiles públicos do OpenStreetMap têm [limites de uso](#limites-do-mapa-openstreetmap). Uma versão publicada deve usar um fornecedor de tiles próprio ou pago.
- **Testes de integração e CI:** o iOS já corre análise, testes, build e um teste ponta a ponta em cada *commit*. Falta o mesmo para Android e mais cenários.
- **Acessibilidade:** rever etiquetas para leitores de ecrã, contraste e tamanhos de letra grandes.
- **Internacionalização:** migrar os textos para ficheiros ARB (`flutter gen-l10n`), para facilitar tradutores externos.
- **Monitorização:** relatórios de erros (Crashlytics ou Sentry) com respeito pela privacidade.
- **Mais funcionalidades:** widgets no ecrã inicial, versão para relógio (Wear OS) e acessibilidade das paragens.
- **Distribuição:** publicar na Play Store, com assinatura própria e *app bundle*.

## Licença e créditos

- Mapa: © [OpenStreetMap](https://www.openstreetmap.org/copyright), dados sob licença ODbL.
- Código para fins de portfólio. Os dados de demonstração são fictícios.
