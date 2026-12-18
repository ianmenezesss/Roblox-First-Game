# Ninguém Disse! (Nobody Said It!)

Jogo para o Roblox, do gênero "nomeie algo que ninguém pensou". Todos da mesa recebem a mesma pergunta, cada um digita UMA resposta, e quanto mais rara a resposta, mais pontos ela vale. O nome aparece em cada idioma em `src/shared/Localization.lua`.

## O que este jogo tem a mais

| Recurso | Como funciona |
|---|---|
| **Resposta repetida vale menos** | Se 2 ou mais jogadores dão a mesma resposta (mesmo em idiomas diferentes, como "cachorro" e "dog"), cada um ganha menos: 20% a menos por pessoa repetida (mínimo 5). Ex.: Comum 10 vira 5, Incomum 25 vira 20. Nunca há pontos negativos. Valores em `Config.DUPLICATE`. |
| **Temas escolhidos pelo líder** | O primeiro a sentar na mesa é o líder 👑. Só ele escolhe os temas da partida ("Geral" mistura tudo; se escolher só Comida, a mesa inteira joga só Comida). Se o líder sair, o próximo da fila vira líder. |
| **Tentativas até acertar** | Se a resposta não está na lista, ela aparece em vermelho e o jogador tenta de novo, quantas vezes quiser até o tempo acabar. Só vale a palavra exata ou a tradução dela (acentos, maiúsculas, artigos e plural simples são ignorados); o jogo nunca corrige para outra resposta parecida. Também dá para Pular. |
| **Jogo contínuo** | No fim da partida ninguém levanta da mesa: aparece a tela de espera com Pronto e Sair (e Temas para o líder). Quando todos que estão sentados clicam Pronto, começa outra partida, completando com bots se faltar gente. |
| **Raridade Secreta** | Acima da Lendária: 150 pontos. Por padrão é a última resposta da lista de lendárias de cada pergunta (ou a lista `s`). Épica, Lendária e Secreta têm animação com raios, confete e som. |
| **Mais modos** | Duelo 1v1, Duplas 2v2, Times 3v3 e 4v4, Mesas de 3, 4, 5, 6, 7 e 8, Batalha eliminatória e Treino contra bots. |
| **Banco grande e multilíngue** | 13 temas, 95 perguntas e cerca de 3.000 respostas aceitas, em português, inglês e espanhol. O jogo usa o idioma do Roblox do jogador, que pode trocar no menu. |
| **Sem repetir perguntas** | O servidor lembra as últimas 60 perguntas e cada jogador guarda as últimas 300 que viu. |
| **Raridade de verdade** | Depois de 200 respostas numa pergunta, a raridade passa a vir do que os jogadores do mundo todo responderam (`RarityStats`). |
| **Sem gacha** | As moedas saem só de jogar. Isso evita o problema dos loot boxes pagos. |

## Pontuação

| Raridade | Pontos |
|---|---|
| Comum | 10 |
| Incomum | 25 |
| Raro | 50 |
| Épico | 75 |
| Lendário | 100 |
| Resposta que não vale / sem resposta | 0 |

**Resposta repetida:** pontos = base × multiplicador + penalidade, e nunca menos de -30 numa rodada.

| Quantos deram a mesma resposta | Multiplicador | Penalidade | Comum (10) | Lendário (100) |
|---|---|---|---|---|
| 1 | 100% | 0 | 10 | 100 |
| 2 | 50% | -10 | **-5** | 40 |
| 3 | 35% | -20 | **-16** | 15 |
| 4 ou mais | 25% | -30 | **-27** | -5 |

Nos modos em times, a repetição entre colegas também é punida, então o time precisa combinar respostas diferentes (`PUNISH_TEAMMATES`).

Erros de digitação: palavras de 4 a 6 letras aceitam 1 erro e as maiores aceitam 2. Acentos, maiúsculas, hífens e artigos ("o", "the", "el") são ignorados.

## Modos

| Modo | Jogadores | Regra |
|---|---|---|
| Duelo 1v1 | 2 | 7 rodadas, maior pontuação vence |
| Duplas 2v2 / Times 3v3 / 4v4 | 4 / 6 / 8 | Pontos somados por time |
| Mesas de 3 a 8 | 3 a 8 | Todos contra todos, 7 rodadas |
| Batalha | 8 | A partir da 2ª rodada, o último no placar sai. Os 2 últimos fazem uma final de 3 rodadas começando do zero |
| Treino | 1 + 3 bots | 5 rodadas, para aprender |

Se a fila demorar 20 segundos, a mesa é completada com bots. Partidas com bots dão moedas, mas não contam no ranking.

## Estrutura (Rojo)

```
default.project.json          mapeia as pastas para o Roblox
src/shared/   -> ReplicatedStorage.Shared
  Config.lua                  números do jogo (pontos, tempos, modos)
  TextNormalizer.lua          acentos, artigos, erros de digitação
  QuestionBank.lua            índice de respostas e escolha de perguntas
  Scoring.lua                 pontuação e bônus negativo
  Localization.lua            textos da interface (pt/en/es)
  Questions/*.lua             um arquivo por tema
src/server/   -> ServerScriptService.Server
  Ranked.lua                  divisões e cálculo dos pontos de ranque
  Chairs.lua                  cadeiras, Máquina de Cadeiras e Loja da Hora
  Cosmetics.lua               títulos e emblemas
  Main.server.lua             liga tudo: mapa, mesas, ranqueada, parkour, loja
  World.lua                   monta as ilhas por código
  Tables.lua                  mesas físicas (sentar = entrar)
  RankedService.lua           fila e partidas ranqueadas
  Parkour.lua                 checkpoints, lava e prêmio do topo
  Economy.lua                 moedas, lojas, gacha, baú e pergunta diária
  ChairBuilder.lua            modelos 3D das cadeiras e efeitos
  ChairFx.lua                 troca a cadeira da mesa pela cadeira equipada
  Match.lua                   rodadas, revelação, eliminação e resultado
  PlayerData.lua              moedas, vitórias, sequência e rankings (DataStore)
  RarityStats.lua             raridade dinâmica
  Bots.lua                    bots
src/client/   -> StarterPlayerScripts.Client
  UI.client.lua               menu, rodada, revelação e placar
tests/
  run_tests.lua               testes da lógica (Lua 5.4)
  sim/                        simulação de partidas completas no Luau
```

## Como adicionar perguntas

Cada resposta é um texto `"português|inglês|espanhol"`. Apelidos vão separados por `/`. Sem `|`, o mesmo texto vale para os três idiomas.

```lua
{
	id = "food_fruit", -- único no jogo todo
	q = { pt = "Nomeie uma fruta", en = "Name a fruit", es = "Nombra una fruta" },
	a = {
		c = { "maçã|apple|manzana" },               -- comum
		u = { "morango|strawberry|fresa/frutilla" }, -- incomum
		r = { "kiwi" },                              -- raro
		e = { "maracujá|passion fruit|maracuyá" },   -- épico
		l = { "jabuticaba" },                        -- lendário
	},
},
```

Para criar um tema novo, crie outro arquivo em `src/shared/Questions/`. Ele aparece sozinho no seletor.

## Rodar no Roblox Studio

1. Instale o [Rojo](https://rojo.space) (plugin do Studio e programa).
2. Na pasta do projeto, rode `rojo serve`.
3. No Studio, abra um lugar vazio, clique em Rojo, depois em Connect, e dê Play.
4. Para DataStore funcionar no Studio, ative em Game Settings, Security, "Enable Studio Access to API Services".

## Testes

- `sh tests/check_globals.sh` acusa função ou variável que não existe (foi o que travou as mesas em 17/12).
- `lua tests/run_tests.lua` checa o banco (traduções, raridades, palavras repetidas), o reconhecimento de respostas, a pontuação e o seletor de temas.
- `python3 tests/sim/build.py . && luau tests/sim/bundle.lua` simula partidas completas de Duelo, Duplas, Mesa de 5, Batalha, Treino e Ranqueada (1v1 e de 4).

## O mapa e a HUD

O mapa é montado por código quando o servidor liga (`src/server/World.lua`). Não precisa construir nada no Studio. É uma ilha tropical grande flutuando num mar azul, de dia. Quem cai no mar volta para o começo.

- **Ilha principal:** a chegada fica no sul, com a Lâmpada das Ideias, o Baú Grátis e o Poço da Pergunta do Dia. Um caminho largo atravessa a ilha. Dos dois lados ficam poucas mesas de madeira, bem espaçadas: 6 duelos 1v1, 2 de treino com bots, 2 de duplas, 1 mesa de 4 e 1 de batalha. Cada mesa tem uma placa grande com o modo, quantos estão sentados e o estado. Ao sentar aparece o painel da mesa: Jogar com bots, Temas (só o líder escolhe), Convidar amigos e Sair da mesa. No fundo (norte) ficam a Vitrine da Hora, a Máquina de Cadeiras, a Barraca de Estilo e o placar do top global.
- **Arena Ranqueada:** colada no lado oeste da ilha, sem ponte. Tem portão de entrada, balcão da fila, mesas de mármore e um placar gigante com o Top 10 da temporada.
- **Torre do Cérebro (parkour):** um cantinho colado no lado leste. São 42 plataformas em volta de uma pilha de livros gigantes, com um checkpoint a cada 7 e um baú de 150 moedas no topo (1 vez por dia).
- **HUD:** cartão de perfil no canto (foto, divisão e barra de pontos), moedas no topo e uma grade de botões grandes e coloridos à esquerda: Ranqueada, Áreas, Máquina de Cadeiras, Loja da Hora, Estilo, Inventário, Estatísticas e Configurações. À direita ficam a Pergunta Diária e o Baú Grátis. Na partida, a HUD fica limpa: cartão branco da pergunta com relógio, faixa de jogadores (pensando / pronto) e a barra de resposta embaixo, com os erros em vermelho.

### Quer um visual ainda melhor?

Tudo é feito com peças simples por código, então fica com cara de "blocos". Para ficar com qualidade de jogo grande, dá para trocar enfeites (árvores, pedras, barracas) por modelos 3D grátis da Loja do Criador do Roblox Studio (Toolbox). Coloque esses modelos numa pasta própria dentro do Workspace (por exemplo `Workspace.Enfeites`): o código só apaga e recria a pasta `NinguemDisseMap` e a pasta `Tables`.

## Ranqueada

- Fila separada (1v1 ou arena de 4). O jogo junta pessoas com pontos parecidos; a faixa aceita cresce com o tempo de espera.
- Pontos de ranque (RP) no estilo Elo: ganhar de alguém mais forte vale mais. Vitória vale no mínimo +8; sequência de vitórias dá bônus de até +16; derrota tira no máximo 30. Ninguém fica abaixo de 0.
- As 5 primeiras partidas da temporada (classificação) valem 1,5x.
- Divisões: Bronze, Prata, Ouro, Platina, Diamante, Mestre (cada uma com III, II, I) e Lenda. Ouro, Diamante e Lenda dão títulos exclusivos.
- Sair no meio conta como derrota (a penalidade fica salva mesmo se a pessoa fechar o jogo).
- Top global por temporada (OrderedDataStore `NinguemDisse_RP_S1`). Para começar uma nova temporada, mude `Config.RANKED.SEASON`.
- Partidas ranqueadas são só entre pessoas. **Só dentro do Roblox Studio** a fila é completada com bots depois de 12 segundos, para dar para testar sozinho.

## Cadeiras: Máquina e Loja da Hora

- `src/shared/Chairs.lua`: 25 cadeiras originais em 5 raridades (Comum, Rara, Épica, Lendária e Mítica). Cada uma tem um modelo 3D próprio montado por `src/server/ChairBuilder.lua` (Gatinha, Samurai, Relâmpago, Gelo e Fogo, Trono das Sombras, Trono do Cérebro, Arco-Íris...) e efeitos de partículas (fogo, gelo, raios, aura sombria, estrelas, corações, pétalas, bolhas). A cadeira equipada aparece em qualquer mesa onde você sentar.
- **Máquina de Cadeiras:** usa só moedas ganhas jogando (250 por giro, 2.250 por 10). As chances ficam sempre na tela: 55% / 28% / 12% / 4% / 1%. Garantia: Épica ou melhor no 10º giro sem sorte, Lendária ou melhor no 60º. Cadeira repetida vira moedas.
- **Loja da Hora:** 4 cadeiras (uma Comum, uma Rara, uma Épica e uma Lendária, às vezes Mítica) com 0 a 25% de desconto. São as mesmas no mundo todo e trocam a cada hora cheia (UTC).
- Não existe compra com Robux no sorteio, por causa das regras de caixas de recompensa para menores (no Brasil e em outros países).

## Próximos passos

- Trocar as peças simples do mapa por modelos mais bonitos (o código continua funcionando, desde que a pasta `Workspace.Tables` mantenha os atributos e as cadeiras).
- Sons, efeitos ao revelar respostas lendárias e música.
- Mais perguntas, novos temas e mais idiomas.
