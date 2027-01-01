# Plano do protótipo 2: frutas, canhão e escolha no andar 1

Segue o `docs/GDD.md`, versão 6. Substitui o plano do protótipo 1, que continua no Git na tag `prototipo-1`.

**Situação:** plano aprovado em 31 de dezembro de 2026, etapas 1 e 2 aprovadas, e etapa 3 pronta para sua conferência. A etapa 5, "repetir ou seguir", entrou com o GDD 6. Cada etapa seguinte espera aprovação.

## Resultado esperado

Até 5 jogadores entram no andar 1 em mapa cinza. Cada um recolhe maçãs, bananas e melancias, vê no inventário a energia que terá, sobe a escada, dispara o canhão e vê o teto quebrar em 20/50/75/100%. Depois do disparo final, escolhe entre repetir o andar, mais rápido, ou seguir para a plataforma de cima, onde o protótipo termina e ele pode recomeçar.

**Fora do protótipo 2:** dados salvos, base e elevador, minas, andares 2 e 3, crescimento dos andares, chegada ao céu, checagem de velocidade, loja, sons finais, modelo 3D do canhão e a arte do tema Pomar (o mapa segue cinza). Sair do jogo zera tudo.

## 1. O que fica, o que muda e o que sai

### Fica igual

- **Autoridade:** o servidor lê a posição 10 vezes por segundo e decide tudo. O cliente não envia nenhum pedido até a etapa 5, que cria o primeiro: a escolha do painel.
- **Regras puras:** `Climb`, `Route`, `Proximity`, `RateLimiter`, `TextFormat` e `Finale`, com seus testes.
- **Subida:** cada degrau vale uma vez, só para cima, começando por um dos 3 primeiros.
- **Teto:** estágios, sequência de 0,4 s, contagem de 3 s e teto sempre sólido no servidor.
- **Movimento:** escorregador, queda, reset, voo final e recomeço.
- **Câmera e tremor:** `BlastCamera`, `SpawnCamera`, `CameraShake`, `SlideRide`, `LaunchFlight`, `CeilingView` e `ClimbView`.
- **Coleta:** resposta imediata no cliente, com a fruta voltando se o servidor não confirmar em 1 segundo.
- **Mapa:** tamanhos e posições, inclusive os da escada.

### Muda

| Hoje | Passa a ser |
| --- | --- |
| `Detonator` (mapa e código) | `Cannon` |
| `ExplosiveArea` (mapa e código) | `FruitArea` |
| `ExplosivesView.luau`, pasta `MyExplosives` | `FruitsView.luau`, pasta `MyFruits` |
| `DepositShow.luau` | `ShotShow.luau` |
| `Config.Explosives` e `ExplosiveColors` | `Config.Fruits`, com raridade, chance, valor, quantidade inicial e aparência |
| `FloorRun.collect()` soma 1 | `collect(raridade)` ocupa 1 espaço e soma 1, 3 ou 10 à carga |
| `FloorRun.deposit()` entrega a carga | `shoot()` entrega carga × força |
| Força começa em 0 | Começa em 100 |
| Meta de 100 explosivos | 18 mil de energia |
| Rachaduras a partir de 20% | A partir do primeiro disparo |
| Tamanho da explosão pela carga | Pela porcentagem da meta que o disparo cumpriu |
| Mochila na tela | Carga em destaque, espaços, 3 frutas com quantidade e energia prevista |
| Eventos `deposit` e `otherBlast` | `shot` e `otherShot`; a fruta enviada ao dono leva a raridade |

### Sai

- **Velocidade progressiva:** `Progression.speed`, `Config.Speed`, `FloorRun.speed`, o campo `collected`, o campo `speed` dos eventos, `applySpeed` a cada coleta, o rótulo "Velocidade" e os testes de velocidade. Fica uma única velocidade, 20, aplicada quando o personagem nasce. Na etapa 5 ela volta a crescer, mas por pontos ganhos ao repetir ou seguir, e não por coleta.
- **Mochila que cresce:** `Progression.backpack`, `Config.Backpack`, o destaque do novo tamanho na interface e seus testes. Ficam 15 espaços fixos.
- **Aparência antiga:** foguete, bombinha, bomba de tinta e textos com "detone", "mochila" e "explosivo".

## 2. Etapas

### Etapa 1: regras e testes

O jogo continua jogável ao fim dela, ainda com a aparência antiga.

**Antes de tudo:** você salva uma cópia do place com o mapa atual (*File > Save to File As*). A tag `prototipo-1` procura os nomes antigos, e o mapa não está no Git: sem a cópia, o protótipo 1 não abre mais.

**Arquivos**
- `src/shared/Data/Config.luau` e `Texts.luau`: números e textos do GDD 5.
- `src/shared/Logic/Fruits.luau` (novo): sorteio da raridade, quantidades iniciais e carga de um inventário.
- `src/shared/Logic/Progression.luau`: sai velocidade e mochila; entra a energia do disparo e seu tamanho pela porcentagem.
- `src/shared/Logic/FloorRun.luau`: inventário por raridade, `shoot()` e força inicial 100.
- `src/shared/Logic/TextFormat.luau`: números abreviados.
- `src/shared/Remotes.luau`, `src/server/FloorMap.luau`, `src/server/FloorService.luau` e os módulos de `src/client`: nomes novos e só o necessário para funcionar.
- **Mapa, pelo MCP:** renomear `Detonator` para `Cannon` e `ExplosiveArea` para `FruitArea`. `MineArea` não é exigida no andar 1.

**Testes**
- 9 maçãs, 5 bananas e 1 melancia dão carga 34; com força 150, energia 5.100.
- O 16º item é recusado, seja qual for a raridade.
- Começo com exatamente 42, 15 e 3 frutas; em 100 mil sorteios, a chance fica perto de 70/25/5.
- Força 100, 150, 200 e 250 após cada subida; disparo vazio não rearma degraus.
- O primeiro disparo mostra as rachaduras abaixo de 20%, e o segundo não as repete.
- Estágios corretos com energia; o excesso não passa de 100%; o andar é liberado uma única vez.
- Cair perde só as frutas; recomeçar volta à força 100.
- 8.850, 25 mil e 1,2 mi aparecem como no GDD.
- O disparo final continua maior que qualquer parcial.

**Como você confere**
1. `lune run check` termina em `APROVADO`.
2. Aperte Play: velocidade 20 do começo ao fim, força começando em 100 e nenhum erro no Output.
3. Uma busca por `Detonator`, `Explosive` e `speed` em `src` não acha sobras do protótipo 1.

### Etapa 2: frutas com raridade e reaparecimento

**Arquivos**
- `src/server/FloorService.luau`: sorteia e envia a raridade; a fruta recolhida volta em outro ponto após 2 s, com novo sorteio.
- `src/client/FruitShapes.luau` (novo): formas simples, separadas do resto para trocar pelos modelos na etapa 5.
- `src/client/FruitsView.luau`: usa essas formas e refaz as frutas no recomeço.
- `src/client/Sounds.luau`: tom diferente para cada raridade.
- `src/shared/Data/Config.luau`: raio de coleta de 3 studs.

**Formas provisórias**, reconhecíveis também sem cor:

| Raridade | Fruta | Forma | Tamanho | Efeito |
| --- | --- | --- | --- | --- |
| Baixa | Maçã | Bola vermelha com cabinho | 1× | Nenhum |
| Média | Banana | Arco amarelo de 3 peças | 1,3× | Brilho leve |
| Alta | Melancia | Oval verde listrada, deitada | 2× | Facho de luz vertical |

**Testes**
- Reaparece longe do ponto recolhido e do jogador, sempre com 60 no total.

**Como você confere**
1. Da chegada, aponte as 3 melancias sem se mexer.
2. Recolha uma fruta e conte 2 segundos: outra aparece em outro lugar.
3. Vá direto a uma melancia: tudo o que estiver no caminho entra.
4. No emulador de celular, em pé e deitado, diferencie as três de longe.

### Etapa 3: inventário na tela

**Arquivos**
- `src/client/InventoryView.luau` (novo): as 3 frutas com quantidade, espaços usados, carga, força e energia prevista. Os ícones usam as mesmas formas do chão, então os modelos 3D entram neles sozinhos.
- `src/shared/Logic/Fruits.luau` e `FloorRun.luau`: com o inventário cheio, a fruta melhor entra no lugar da pior. O servidor decide, e a tela usa a mesma regra para responder na hora.
- `src/client/FruitShapes.luau` e `FruitsView.luau`: facho da melancia até o teto, mais largo de longe e pulsando, e contorno visível através das paredes.
- `src/client/ScreenLayout.luau` (novo): diz se a tela é baixa (celular deitado) ou estreita (em pé).
- `src/client/Hud.luau`: fica com a barra do teto, os avisos e o botão de tremor.
- `src/client/SpawnCamera.luau`: câmera inicial mais afastada no celular em pé.
- `src/client/init.client.luau`: inclui na conta as coletas ainda não confirmadas.

**Celular:** com o aparelho deitado, a interface do protótipo 1 ocupava metade da altura e cobria o bloco de recomeço. Nessa posição, tudo cabe em uma faixa compacta no topo.

**Testes**
- Com espaço, qualquer fruta entra. Cheio, a melhor tira a pior; igual ou pior não entra e não muda nada.
- Em sequências sorteadas, a carga nunca diminui, e recolher frutas comuns antes nunca deixa a carga final menor.
- A conta de carga e energia já está nos testes da etapa 1; a tela usa a mesma função que o servidor.

**Como você confere**
1. Recolha uma de cada: as quantidades sobem para 1, 1 e 1, e a carga para 14.
2. Suba a escada: a energia prevista cresce a cada degrau.
3. Encha com 15: o aviso aparece uma vez, com a trilha até a escada.
4. Ainda cheio, encoste em uma maçã: nada acontece. Encoste em uma melancia: ela entra com destaque, a carga sobe, e uma maçã some do inventário.
5. De qualquer canto do andar, ache uma melancia pelo facho.
6. No celular, em pé e deitado: tudo legível, sem cobrir o direcional, o pulo ou o bloco de recomeço.

### Etapa 4: canhão e disparo

**Arquivos**
- **Mapa, pelo MCP:** canhão de brinquedo com peças simples em `Cannon`, apontado para o teto, sem scripts.
- `src/client/ShotShow.luau`, `Effects.luau` e `Sounds.luau`: as frutas recolhidas saem do canhão, voam até o teto e espirram suco nas cores delas. A energia aparece grande.
- `src/server/FloorService.luau`: envia aos outros jogadores quantas frutas de cada raridade foram no disparo, para a versão reduzida.

**Testes**
- O tamanho do disparo cresce com a porcentagem cumprida e respeita mínimo e máximo.
- A quantidade de frutas no ar tem limite e mantém ao menos uma de cada tipo recolhido.

**Como você confere**
1. Dispare com frutas dos três tipos: as três aparecem no ar, com suco das cores certas.
2. O número na tela é igual à energia prevista antes do disparo.
3. A câmera só sai do jogador quando o teto muda de estágio.
4. Resete com a câmera longe: ela volta ao personagem novo.
5. Jogue até o disparo final e recomece. Confira que ele é claramente maior que os parciais.
6. Com 2 jogadores, o outro vê o parcial reduzido e o final inteiro.

**Parada importante:** aqui o protótipo já responde se escolher frutas é divertido. Sugiro testar com pessoas antes da etapa 6.

### Etapa 5: repetir ou seguir

Vale só para o andar 1. "Seguir" leva à plataforma de cima, com aviso de fim do protótipo. O crescimento dos andares e a chegada ao céu ficam de fora.

**Arquivos**
- `src/shared/Data/Config.luau` e `Texts.luau`: pontos por escolha (1 e 0,5), velocidade inicial 20, máxima 44, escala 10,4 e textos do painel.
- `src/shared/Logic/Progression.luau`: velocidade a partir dos pontos.
- `src/shared/Logic/FloorRun.luau`: andar concluído esperando escolha, força ao entrar no andar, `repeatFloor()` e `goOn()`. Hoje o próximo andar é liberado no disparo; passa a ser liberado só ao seguir.
- `src/shared/Logic/Finale.luau`: depois do disparo final, espera a escolha sem limite de tempo, e só então vem o voo.
- `src/shared/Remotes.luau`: primeiro pedido do cliente, com um único valor: repetir ou seguir.
- `src/server/FloorService.luau`: confere tipo, frequência e se há escolha pendente; decide os pontos e aplica a velocidade. Pedido repetido ou fora de hora não faz nada.
- `src/client/ChoicePanel.luau` (novo): dois botões grandes, com a velocidade atual e a que o jogador terá em cada escolha.
- `src/client/Hud.luau`: velocidade e pontos na tela, vindos do servidor.

**Testes**
- Velocidade 20, 22, 24, 26, 29, 35 e 40 com 0, 1, 2, 3, 5, 10 e 20 pontos; sempre cresce e nunca passa de 44.
- Repetir: força volta à da entrada (100 no andar 1), teto inteiro, 42/15/3 frutas e +1 ponto.
- Seguir: força mantida, próximo andar liberado e +0,5 ponto.
- Cada conclusão aceita uma única escolha. Escolha sem andar concluído, repetida ou com valor inválido é recusada.
- Cair ou resetar antes de escolher não perde a conquista nem os pontos.
- Coleta e degraus contam em 26, 35 e 44 studs por segundo, inclusive com leituras atrasadas do servidor.

**Medição antecipada, em 31 de dezembro de 2026**
Na etapa 3, medi as três velocidades mudando só a partida de teste, sem código. Coleta, corrimão e escorregador passaram. **A escada falhou:** a subida rendeu 49 de força em vez de 50 na única medida a 35 e em uma das duas a 44. A 26, não medi a chegada ao canhão em uma subida que rendesse força. O servidor lê a posição 10 vezes por segundo, e o jogador passa do degrau 49 direto para o canhão. Correção nesta etapa: ao chegar ao canhão depois de uma subida válida, contar os últimos degraus que a leitura pulou, com teste para cada velocidade.

**Playtest nas velocidades 26, 35 e 44**

| Parte | O que precisa acontecer |
| --- | --- |
| Coleta | Recolhe tudo o que estiver no caminho, sem falhas |
| Escada | Os 50 degraus rendem 50 de força, sem o personagem saltar ou travar |
| Corrimão | Correr e pular contra ele não derruba ninguém, na escada e no canhão |
| Escorregador | Desce reto, sai em pé e continua sem servir de atalho |

**Como você confere**
1. Quebre o teto: o painel mostra a velocidade atual e as duas novas.
2. Escolha **Repetir**: andar novo, força 100 e velocidade 22 na tela.
3. Quebre de novo e escolha **Seguir**: você vai à plataforma de cima com o aviso de fim.
4. Resete com o painel aberto: ele continua lá, e a conquista também.
5. No celular, em pé e deitado: os dois botões cabem e não ficam sob os controles.

### Etapa 6: modelos 3D da maçã, da banana e da melancia

**Arquivos**
- Três modelos, cada um com menos de 500 triângulos, sem scripts, sem marcas e sem colisão.
- `src/client/FruitShapes.luau` e `ShotShow.luau`: usam os modelos no lugar das formas simples.

**Como faço:** mostro primeiro a maçã, para você aprovar o estilo. Depois faço as outras duas. A origem dos modelos é a lacuna 9.

**Testes**
- Contagem de triângulos e lista de scripts de cada modelo, conferidas pelo MCP.
- Desempenho com 60 frutas no celular simulado, comparado ao da etapa 4.

**Como você confere**
1. Reconheça as três frutas de longe, no computador e no celular.
2. Jogue uma partida inteira e compare com a etapa 4: nada deve ficar mais lento.

## 3. Contradições e lacunas do GDD

Todas decididas em 31 de dezembro de 2026 e incluídas no GDD 5 quando mudam regra do jogo. Os números vêm de uma simulação simples, com 300 partidas por caso e 22 segundos por volta fora da coleta. Servem como sinal, não como prova.

**Números**

1. **Desviar das comuns quase não é possível.** O raio de coleta atual é 5 studs, com frutas a 7 uma da outra: 61% da área recolhe algo. *Decidido:* raio 3, que baixa para 24%. Desde 1º de janeiro de 2027, desviar deixou de ser necessário: as comuns nunca tiram o lugar das melhores.
2. **Escolher frutas não compensa com 25 mil.** Quem escolhe leva 99 s, e quem pega a mais próxima, 96 s, porque cabe fruta demais no inventário de 25. *Decidido:* 15 espaços e 18 mil no andar 1. Quem escolhe passa a levar 90 s, contra 99 s: cerca de 10% mais rápido.

**Regras que faltam**

3. **Energia que passa de 100%.** O GDD não diz se sobra para o próximo andar. *Decidido:* o excesso se perde, como hoje, mas o número grande mostra a energia inteira.
4. **Base.** Cair leva ao andar 0, que não existe neste protótipo. *Decidido:* manter a volta à chegada do andar 1.
5. **"A força nunca diminui" e o bloco de recomeço.** *Decidido:* o bloco é só ferramenta de teste e volta a força a 100.
6. **Números abreviados.** Não está dito quando abreviar nem como arredondar. *Decidido:* inteiro até 9.999; depois, uma casa decimal, sempre para baixo, para não mostrar a meta antes da hora.
7. **Disparo dos outros jogadores.** Não está dito se eles veem as suas frutas. *Decidido:* sim, em quantidade reduzida e nas cores certas.
8. **Disparo de 1 fruta rearma a escada.** Dá para ganhar força quase sem recolher. No andar 1 é mais lento que jogar normalmente. *Decidido:* não mexer agora e rever junto com os dados salvos.

**Modelos e mapa**

9. **Origem dos modelos 3D.** O GDD não diz de onde vêm. *Decidido:* gerar no Studio com limite de 500 triângulos e guardar os arquivos no Git. Isso pode criar assets na sua conta Roblox. *Decidido:* pedir autorização ao chegar à etapa 6. Se o resultado não servir, monto com peças simples.
10. **Modelo do canhão.** O GDD o descreve como brinquedo de festa, mas seu pedido só inclui as frutas. *Decidido:* peças simples neste protótipo.
11. **`MineArea` em todos os andares.** A lista de nomes a exige, mas as minas só começam no andar 2. *Decidido:* exigir só do andar 2 em diante.

**Repetir ou seguir (GDD 6), a decidir antes da etapa 5**

12. **Onde o jogador fica enquanto o painel está aberto.** *Sugestão:* parado no canhão, sem recolher nem disparar. Se cair ou resetar, volta à chegada, e o painel continua aberto.
13. **"O teto nunca se conserta" e repetir com o teto inteiro.** *Sugestão:* a frase vale durante o andar; repetir é a única exceção.
14. **Quando a energia zera.** A seção 3 diz ao concluir o andar; a tabela de dados salvos diz ao liberar o próximo, o que agora só ocorre ao seguir. *Sugestão:* ao concluir.
15. **O bloco `Restart` e a velocidade.** O GDD diz que ele volta tudo ao início, mas também que a velocidade nunca se perde. *Sugestão:* ele zera os pontos, por ser ferramenta de teste.

## 4. Riscos

- **O mapa existe só no Studio.** Salve o place a cada mudança e não use `publicar-teste.yml`, que o apagaria.
- **Trapaça de movimento não é barrada.** Só teste fechado, até existir a checagem de velocidade.
- **Muitos fachos e brilhos no celular.** Só as frutas altas têm facho, e meço o desempenho nas etapas 2 e 6.
- **Velocidade alta.** A 35 e 44, a escada às vezes perde o último degrau; a 26, falta medir. O conserto está previsto na etapa 5; os corrimões já aguentaram 44.
- **Pendente do protótipo 1:** teste com 2 jogadores reais. Entra na conferência da etapa 4.

## 5. Regras de trabalho

- Em toda etapa: `lune run check` em `APROVADO`, playtest pelo MCP sem erros no console, capturas no computador e no celular, e resumo do que não foi testado.
- Paro ao fim de cada etapa e também se algo falhar ou o GDD for ambíguo.
- Scripts só nos arquivos do disco; MCP só para mapa, modelos, playtest e capturas.
- Sem commit, push ou publicação sem pedido seu.
