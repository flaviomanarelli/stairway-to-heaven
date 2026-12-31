# Plano da menor versão jogável

Segue o `docs/GDD.md`, versão 3. Plano aprovado em 30 de dezembro de 2026, com ajustes já incluídos. Etapas 1 e 2 liberadas; cada etapa seguinte espera aprovação.

## Resultado esperado

Até 5 jogadores entram em um mapa cinza com o andar 1. Cada um, com seu próprio progresso, recolhe explosivos, sobe a escada, detona a carga, vê o teto quebrar em 20/50/75/100%, desce pelo escorregador e repete até a explosão final. Depois dela, o servidor o lança a uma plataforma simples acima do teto, onde pode recomeçar.

**Fora desta versão:** checagem de velocidade, dados salvos, minas, base com elevador, andares 2 e 3, loja, sons e arte finais. Sair do jogo zera tudo.

### Simplificações só desta versão

- Cair do prédio ou resetar leva ao ponto de chegada do andar 1, não à base, que ainda não existe.
- `Tower/Floor02` tem só uma plataforma com `Arrival` e um bloco `Restart`. Pisar nele zera a partida do jogador, inclusive velocidade e força, para repetir o teste do primeiro minuto.
- Liberar o andar e zerar o depósito juntos já vale na memória. O salvamento vem depois.

## Decisões técnicas

- **Sem pedidos do cliente.** O servidor lê a posição do personagem 10 vezes por segundo e decide coleta, degrau, detonação, queda e recomeço. Os RemoteEvents vão só do servidor para o cliente, então não há pedido a falsificar. O `RateLimiter` continua no projeto para quando houver.
- **Checagens desta versão.** O servidor confere a distância e a frequência de cada coleta.
- **Limite conhecido.** Sem checagem de velocidade, esta versão não barra teleporte nem speed hack. Por isso ela é só para teste fechado: a checagem é obrigatória antes de abrir ao público.
- **Textos.** Todo texto que o jogador vê fica em `src/shared/Data/Texts.luau`, em português.
- **Explosivos próprios.** O servidor sorteia as posições e as envia só ao dono. As peças existem apenas no cliente dele.
- **Teto.** É sólido no servidor. Cada cliente mostra só o estágio do seu jogador. Na explosão final, o servidor conduz o personagem ancorado através do teto até `Floor02/Arrival` e então o solta.
- **Regras puras recebem os números por parâmetro.** Assim rodam no Lune, e os números ficam só em `src/shared/Data`.
- **Streaming.** `Floor01` e `Floor02` ficam como modelos persistentes, para o cliente sempre achar o teto e os degraus.

## Etapa 1: números e regras puras

Nenhuma mudança visível no jogo; é a base testada das outras etapas.

**Arquivos**
- `src/shared/Data/Config.luau` (editar): velocidade, mochila, força por degrau, meta do andar 1, estágios, 0,4 s por estágio, contagem de 3 s, raio e frequência máxima de coleta, frequência de leitura e quantidade, espaçamento e reaparecimento dos explosivos.
- `src/shared/Data/Texts.luau` (novo): todos os textos do jogo, em português.
- `src/shared/Logic/Progression.luau` (novo): velocidade, mochila, porcentagem da meta, estágio atual e lista de estágios cruzados por um depósito.
- `src/shared/Logic/FloorRun.luau` (novo): estado de um jogador e as ações recolher, pisar em degrau, depositar, cair, concluir e recomeçar.

**Testes**
- `tests/progression.luau`
  - velocidade 16 com 0 explosivos, cerca de 20,0 com 25 e 24,6 com 100;
  - velocidade sempre crescente e nunca acima de 48;
  - mochila de 25 com força 0, 39 com 50 e 45 com 100;
  - estágio correto em 19/20, 49/50, 74/75 e 99/100%;
  - de 25% para 64% cruza só o 50; de 64% para 100% cruza 75 e 100, nessa ordem.
- `tests/floor_run.luau`
  - mochila cheia recusa o explosivo e não aumenta a velocidade;
  - cada degrau vale uma vez, só para cima; descer, parar ou pular no mesmo não rende;
  - a subida só começa pelos primeiros degraus, para quem acabou de depositar no topo não ganhar a escada inteira ao pisar no último;
  - em alta velocidade, os degraus pulados entre duas leituras contam;
  - depósito com ao menos 1 explosivo rearma os degraus; depósito vazio não faz nada;
  - depósito esvazia a mochila e nunca passa da meta;
  - 100% libera o próximo andar e zera o depósito na mesma ação, uma única vez;
  - depois de concluir, o detonador não aceita carga;
  - cair perde só a carga e mantém força, velocidade e depósito;
  - recomeçar volta tudo ao início; dois jogadores não se misturam;
  - partida perfeita termina em 3 depósitos: 25, 39 e 36.

**Como você confere**
1. No terminal, na pasta do projeto, rode `lune run check`: deve terminar em `APROVADO`, com os casos novos marcados `ok`.
2. No Studio, com `rojo serve` conectado, veja `Progression` e `FloorRun` em `ReplicatedStorage > Shared > Logic`.
3. Aperte Play: o jogo abre como antes, sem erros no Output.

## Etapa 2: mapa cinza

Feito pelo MCP, só com peças simples, sem modelos da Creator Store e sem scripts dentro do mapa.

**No Workspace**
- `Tower/Floor01`: piso elevado de cerca de 160 × 120 studs, com dois lados abertos por onde dá para cair do prédio.
- `Steps`, de `Step01` a `Step50`: cada um sobe 1,5 stud e avança 2,6, cerca de 3 studs de percurso, como na simulação.
- `Detonator`: plataforma no topo da escada, com corrimão alto e barreira invisível, também ao longo da escada.
- `Slide`: do detonador até perto da área de explosivos.
- `Ceiling`: `Stage0`, `Stage20`, `Stage50` e `Stage75`, em cinzas diferentes, com buraco visível no último.
- `ExplosiveArea` e `Arrival`. `MineArea` fica para a etapa das minas.
- `Tower/Floor02`: plataforma com `Arrival` e `Restart`.
- `Base/SpawnLocation`: nesta versão fica sobre `Floor01/Arrival`, para o personagem já nascer no andar.

**Arquivos**
- `src/server/FloorMap.luau` (novo): localiza as peças pelos nomes do GDD e dá erro claro dizendo qual falta.
- `src/server/init.server.luau` (editar): valida o mapa ao iniciar.

**Testes**
- Sem teste automático, porque depende do Workspace. A validação do `FloorMap` a cada início faz esse papel.

**Como você confere**
1. No Explorer, abra `Workspace > Tower > Floor01` e confira os nomes acima, com 50 degraus.
2. Aperte Play: o Output mostra que o mapa é válido, sem erros.
3. Suba a escada inteira sem travar e tente pular dela: o corrimão deve impedir.
4. Pare, renomeie `Detonator` e aperte Play: o erro deve citar esse nome. Desfaça com Ctrl+Z.
5. Salve o place. **O mapa existe só no Studio:** não rode `publicar-teste.yml`, que o apagaria.

## Etapa 3: recolher

**Arquivos**
- `src/shared/Logic/Spawner.luau` (novo): sorteia posições na área, com espaçamento mínimo e gerador recebido por parâmetro.
- `src/shared/Logic/Proximity.luau` (novo): distância entre um ponto e o trajeto do jogador entre duas leituras, para não perder coleta em alta velocidade.
- `src/server/FloorService.luau` (novo): estado de cada jogador, leitura de posição, coleta com distância e frequência conferidas, velocidade do personagem e envio de estado.
- `src/server/init.server.luau` (editar): inicia o serviço e cria os RemoteEvents.
- `src/client/ExplosivesView.luau` (novo): desenha e anima os explosivos do jogador.
- `src/client/Hud.luau` (novo): mochila, velocidade, força, porcentagem do teto e aviso de mochila cheia.
- `src/client/PickupSound.luau` (novo): som leve provisório, já incluído no Roblox.
- `src/client/SpawnCamera.luau` (novo): ao nascer, põe a câmera atrás do personagem, virada para os explosivos.
- `src/client/init.client.luau` (editar): liga os módulos visuais.
- `src/shared/Remotes.luau` (novo): cria no servidor e encontra no cliente o evento do servidor para o cliente.
- `src/shared/Logic/TextFormat.luau` (novo): preenche os trechos `{assim}` dos textos.

**Resposta da coleta**
- Imediata no cliente: o explosivo dá um salto curto e some, toca um som e a mochila na tela pulsa. Se o servidor não confirmar em 1 segundo, o explosivo volta. Quem decide continua sendo o servidor.
- Explosivos em cores fortes e três formas simples: foguete, bombinha e bomba de tinta.

**Testes**
- `tests/spawner.luau`: posições dentro da área, espaçamento respeitado, quantidade certa, nunca acima de 150; o recolhido reaparece em outro ponto.
- `tests/proximity.luau`: recolhe o que está no caminho a 48 studs/s; recusa fora do raio; funciona parado.
- `tests/rate_limiter.luau` (ampliar): com os números da coleta, aceita a corrida mais rápida possível e recusa o excesso.
- `tests/text_format.luau`: preenche os trechos e mantém os desconhecidos.

**Como você confere**
1. Aperte Play e corra pelos explosivos: eles somem, a mochila sobe até 25 e a velocidade vai de 16 a cerca de 20. Cada um salta, faz som e dá um pulso na mochila.
2. Com a mochila cheia, passe por outro: ele continua no chão e aparece o aviso.
3. Teste com 2 jogadores em *Test > Clients and Servers*: cada um vê e recolhe só os seus.
4. No emulador de celular do Studio, em pé e deitado: a interface é legível, e nada cobre o direcional nem o botão de pulo.

## Etapa 4: subir

**Arquivos**
- `src/server/FloorService.luau` (editar): identifica o degrau sob o jogador e soma a força.
- `src/client/Hud.luau` (editar): mostra "+força" ao lado da força e destaca o novo tamanho da mochila.
- `src/shared/Logic/Climb.luau` (novo): acha o degrau sob o personagem e conta os que rendem força.
- `src/shared/Logic/Route.luau` (novo): pontos da trilha até a escada.
- `src/shared/Boxes.luau` e `src/client/ClientMap.luau` (novos): medidas das peças do mapa.
- `src/client/ClimbView.luau` (novo): acende o degrau que rende força, com um som que sobe de tom até o topo.
- `src/client/GuideView.luau` (novo): trilha e seta até a escada, a partir do instante em que a mochila enche. Na escada, a seta passa para o detonador. Some ao depositar.
- `src/client/Sounds.luau` (substitui `PickupSound.luau`): todos os sons provisórios.

**Testes**
- `tests/floor_run.luau`, da etapa 1, já cobre degraus pulados e o começo da subida.
- `tests/climb.luau`: acha o degrau certo; embaixo ou ao lado da escada não conta.
- `tests/route.luau`: a trilha segue os trechos e acaba na escada.

**Como você confere**
1. Suba os 50 degraus: a força vai a 50 e a mochila a 39.
2. Desça e suba de novo sem depositar: a força continua em 50.
3. Pule parado em um degrau: nada muda.

## Etapa 5: detonar a carga e quebrar o teto

**Arquivos**
- `src/server/FloorService.luau` (editar): entrar na área do detonador com carga a deposita e detona na hora.
- `src/client/CeilingView.luau` (novo): mostra o estágio do jogador e passa pelos cruzados em sequência, 0,4 s cada.
- `src/client/Effects.luau` (novo): explosão parcial, com tamanho conforme a carga, e versão reduzida para os outros jogadores. Usa um som provisório que já vem com o Roblox.
- `src/client/DepositShow.luau` (novo): a carga sobe do detonador, explode no teto e o estágio muda logo em seguida.
- `src/client/BlastCamera.luau` (novo): quando o teto muda de estágio, mostra-o por cerca de 2,5 segundos e devolve a câmera ao jogador. Sem mudança, a câmera não sai do lugar.
- `src/client/CameraShake.luau` (novo): tremor leve de câmera, que cresce com a explosão e é mais forte na final.
- `src/client/Hud.luau` (editar): barra de porcentagem do teto e botão para desligar o tremor. O tremor também começa desligado para quem usa a opção de reduzir movimento da Roblox.
- `src/shared/Data/Config.luau` (editar): som, volume, força e duração do tremor.

**Testes**
- `tests/progression.luau` e `tests/floor_run.luau`, da etapa 1, já cobrem estágios e depósito.
- `tests/progression.luau` (ampliar): o tamanho da explosão cresce com a carga e respeita mínimo e máximo.

**Como você confere**
1. Com 25 explosivos, suba até o detonador: mochila em 0, teto em 25% e as primeiras rachaduras.
2. Volte com 39: o teto vai a 64% e mostra o estágio de 50%.
3. Fique no detonador sem carga: nada acontece.
4. A cada detonação há som e um tremor leve. Desligue o tremor no botão e detone de novo: a câmera fica parada, e o som continua.
5. Com 2 jogadores, detone com um: o outro vê a explosão reduzida, e o teto dele não muda.

## Etapa 6: descer e cair

**Arquivos**
- `src/client/SlideRide.luau` (novo): faz o personagem deslizar ao entrar no escorregador; é só movimento, sem recompensa. Também empurra para baixo quem tenta subir por ele. Ao entrar por cima, a câmera vira para a descida.
- `src/client/SpawnCamera.luau` (editar): quem renasce no meio da explosão recebe a câmera de volta na hora.
- `src/server/FloorService.luau` (editar): trata queda do prédio e reset.
- `src/shared/Data/Config.luau` (editar): velocidade do escorregador.
- `src/client/Hud.luau` (editar): aviso de carga perdida.

**Testes**
- A perda da carga já está em `tests/floor_run.luau`. O movimento no escorregador é conferido no playtest.

**Como você confere**
1. Desça pelo escorregador: leva poucos segundos, sem travar. Tente subir por ele: não deve dar, para ninguém pular a escada.
2. Suba de novo: os degraus voltam a render força, porque houve depósito.
3. Recolha alguns explosivos e caia por um lado aberto: você volta à chegada com mochila 0, e força, velocidade e teto iguais.
4. Repita usando *Reset Character* no menu: mesmo resultado.
5. No emulador de celular, desça e caia usando só o toque: controles livres e avisos legíveis.

## Etapa 7: explosão final

**Arquivos**
- `src/server/FloorService.luau` (editar): conclui o andar uma única vez, espera a sequência e a contagem, lança o jogador e trata o recomeço.
- `src/shared/Logic/Finale.luau` (novo): tempos da sequência, da contagem e do voo.
- `src/client/LaunchFlight.luau` (novo): anima o voo em todos os clientes; o servidor prende o personagem e decide o destino.
- `src/client/DepositShow.luau`, `CeilingView.luau`, `Effects.luau` e `Hud.luau` (editar): sequência 75 e 100%, contagem de 3 s, explosão inteira para todos, com som e tremor mais fortes, e mensagem de fim.

**Testes**
- `tests/floor_run.luau`, da etapa 1, já cobre: sair, cair ou resetar durante a contagem não desfaz o andar liberado nem causa segunda conclusão.
- `tests/finale.luau` (novo): tempo da sequência antes da contagem, ordem das fases, altura do voo e explosão final maior que qualquer parcial.

**Como você confere**
1. Faça o terceiro depósito, de 36: o teto passa por 75%, começa a contagem e você é lançado a `Floor02/Arrival`.
2. Resete durante a contagem, em outra partida: você ainda chega à plataforma.
3. Pise em `Restart`: tudo volta ao início, com teto inteiro e velocidade 16.
4. Com 2 jogadores, conclua com um: o outro vê a explosão inteira, e o teto dele continua como estava.

## Etapa 8: verificação final

**Arquivos:** só correções do que a verificação achar.

**Testes**
- `lune run check` termina em `APROVADO`.
- Playtest pelo MCP do ciclo completo, sem erros no console e com capturas em 0, 20, 50, 75 e 100%. O estágio 20 aparece com 25%, e o 75 durante a sequência final.
- Teste com 2 jogadores em *Clients and Servers*. Se eu não conseguir rodá-lo pelo MCP, digo que ficou pendente para você.
- Ciclo completo no emulador de celular, em pé e deitado: interface legível e controles de toque sem botões cobertos.
- Conexão ruim simulada no Studio, para ver se a coleta continua justa.

**Como você confere**
1. Jogue do início ao fim sem parar. A simulação perfeita dá 1,3 minuto; o real deve ser maior.
2. Peça a alguém que nunca viu o jogo para jogar sem explicação e observe se a pessoa entende o ciclo, percebe que ficou mais rápida e nota o teto piorar a cada depósito.
3. Leia o resumo final: o que mudou, o que não foi testado e as dúvidas de design.

## Riscos

- **Trapaça de movimento** não é barrada nesta versão. Não abrir ao público sem a checagem de velocidade.
- **Escorregador** é a parte de movimento mais incerta. Se a física ficar instável, uso um percurso guiado.
- **Mapa fora do Git.** Salve o place ao fim da etapa 2 e a cada mudança de mapa.

## Depois desta versão

1. Dados salvos com ProfileStore, incluindo a decisão pendente sobre degraus já usados.
2. Base, elevador e andar 2, com minas.
3. Andar 3 e o teste da seção 9 do GDD.
4. **Obrigatório antes de abrir ao público:** checagem de velocidade no servidor (`MovementCheck`) e volta à última posição válida.

## Regras de trabalho

- Scripts só nos arquivos do disco; MCP só para mapa, playtest, console e capturas.
- Paro ao fim de cada etapa se o `lune run check` falhar ou se o GDD estiver ambíguo.
- Sem commit, push ou publicação sem pedido seu.
