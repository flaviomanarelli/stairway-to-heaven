# Stairway to Heaven (nome provisório)

Concept versão 3, de 30 de dezembro de 2026. Itens com **[confirmar]** são propostas ainda não aprovadas pelo dono do jogo. Não programe um item marcado sem perguntar.

## 1. Essência

- **Frase única:** recolha explosivos, suba a escada, quebre o teto explosão por explosão e suba andar por andar até o céu.
- **Gênero e público:** progressão, para todas as idades. Visual cartunesco, sem ferimento, sangue ou armas.
- **O que o jogador faz a cada 30 segundos:** corre pelo andar recolhendo explosivos, sobe a escada até o detonador, detona a carga, vê o teto rachar e desce pelo escorregador para buscar mais.
- **Por que ele volta amanhã:** quer ver o próximo andar, ficar mais rápido e chegar ao céu.

### Ciclo principal

1. **Recolher** explosivos no andar. Cada um aumenta a velocidade e ocupa um espaço na mochila.
2. **Subir** a escada do andar. Cada degrau aumenta a força, e a força aumenta a mochila.
3. **Detonar** a carga no topo da escada. Cada depósito causa uma explosão parcial e danifica o teto.
4. **Descer** pelo escorregador e repetir até atingir a meta do andar.
5. **Explosão final:** com 100% da meta, o teto explode e o jogador é lançado ao próximo andar.

## 2. Partida

- **Jogadores por servidor:** até 5.
- **Modo:** individual. Os jogadores se veem, mas não competem nem interferem um no outro.
- **Explosivos, minas e teto:** próprios de cada jogador. Ninguém vê nem recolhe os explosivos de outro.
- **Explosões:** a parcial aparece para os outros jogadores em versão reduzida; a final aparece inteira para todos.
- **Estado do teto:** cada jogador vê o dano do seu próprio teto. No servidor o teto é sempre sólido: não se abre passagem, é o servidor que lança ao próximo andar quem o explodiu.
- **Fim:** explodir o teto do andar 10 e chegar ao céu.
- **Places:** um só.

## 3. Sistemas

### Andares
- 10 andares no total. A primeira versão de teste tem 3.
- O andar 0 é a base, com elevador para qualquer andar já liberado.
- Um andar liberado continua liberado.
- O depósito vale só para o andar mais alto liberado. Nos andares já concluídos, o detonador não aceita carga.

### Explosivos e velocidade
- Tocar em um explosivo o recolhe, se houver espaço na mochila.
- Mochila cheia: o explosivo continua no chão e a interface avisa.
- No máximo 150 explosivos visíveis por jogador. Os recolhidos reaparecem em outro ponto do andar.
- A velocidade tem limite, para o personagem não atravessar nem cair da escada.

### Degraus e força
- Cada degrau vale uma vez por subida, e só para cima.
- Os degraus voltam a valer depois que o jogador deposita ao menos 1 explosivo.
- Descer, parar ou pular no mesmo degrau não rende força.
- A força só aumenta. Ela define o tamanho da mochila.
- A escada e a plataforma do detonador têm corrimão alto, para ninguém pular em vez de usar o escorregador. O escorregador é mais rápido que voltar pela escada.

### Detonador e explosões parciais
- Recebe toda a carga da mochila de uma vez e a detona na hora.
- O tamanho da explosão parcial acompanha a quantidade de explosivos entregue.
- Toda explosão tem som e um tremor leve de câmera, mais fortes na final. O jogador pode desligar o tremor.
- A câmera só sai do jogador quando o teto muda de estágio, para mostrá-lo. Sem mudança, a explosão acontece com a câmera no jogador.
- O dano do teto segue a porcentagem da meta, não o número de viagens. O número de viagens varia com a mochila.
- O dano é permanente: o que foi depositado está seguro, e o teto nunca se conserta.
- Ao chegar a 100%, o servidor libera o próximo andar e zera o depósito na mesma operação. A contagem de 3 segundos até a explosão final é só visual: quem sair durante ela não perde o andar.
- Se um depósito passar por mais de um estágio, o teto mostra cada estágio cruzado em sequência rápida, cerca de 0,4 segundo cada. Em 100%, a contagem começa depois da sequência.

| Meta atingida | Estado do teto |
| --- | --- |
| 0% | Inteiro |
| 20% | Primeiras rachaduras |
| 50% | Pedaços caem e entra luz |
| 75% | Buraco pequeno, dá para espiar o próximo andar |
| 100% | Explosão final, jogador lançado ao próximo andar |

O primeiro estágio é em 20% porque o primeiro depósito de cada andar chega a cerca de 23% a 25% da meta.

### Queda e minas
- **Cair do prédio ou pisar em uma mina** leva o jogador à base, no andar 0.
- **Resetar o personagem** vale como cair do prédio.
- Cair dentro do andar, sem sair do prédio, não tira nada.
- A mina lança o jogador pelos ares, em tom cômico. Não há dano nem morte.
- **O que perde:** só a carga da mochila que ainda não foi depositada.
- **O que mantém:** força, velocidade, andares liberados, explosivos depositados e dano do teto.
- Volta ao andar em segundos, pelo elevador.
- Minas aparecem a partir do andar 2, piscam e fazem som de aviso. Nunca ficam na escada, no escorregador nem perto do ponto de chegada.
- Depois de voltar ao andar, o jogador fica 3 segundos imune.

A graça está no risco: levar mais carga em uma viagem é mais rápido, mas há mais a perder.

### Regras de segurança
- O servidor decide coleta, força, mochila, depósito, explosão e andar.
- O servidor sorteia as posições dos explosivos e das minas de cada jogador e confere distância e frequência de cada coleta.
- **Obrigatório antes de abrir ao público, fora da menor versão jogável:** o servidor confere a velocidade. Movimento acima do possível não rende coleta, degrau nem depósito, e o jogador volta à última posição válida.
- O Server Authority da Roblox não é usado por enquanto. Reavaliar antes de criar placar ou trocas.
- O cliente só mostra objetos, efeitos e interface.

## 4. Números

Valores iniciais, para ajustar no teste. Todos ficam em `src/shared/Data`.

| Regra | Valor |
| --- | --- |
| Degraus por andar | 50 |
| Força por degrau | número do andar (andar 1 dá 1, andar 2 dá 2) |
| Mochila | 25 + 2 × raiz quadrada da força, arredondado para baixo |
| Velocidade | 16 + 8 × (1 − e^(−n ÷ 40)) + 24 × (1 − e^(−n ÷ 1800)), em que n são os explosivos recolhidos na vida |
| Limite de velocidade | 48 |
| Estágios do teto | 20%, 50%, 75% e 100% |
| Tempo de cada estágio na sequência | 0,4 s |

| Andar | Meta de explosivos | Viagens | Mochila na última viagem | Velocidade ao final | Tempo simulado |
| --- | --- | --- | --- | --- | --- |
| 1 | 100 | 3 | 45 | 25 | 1,3 min |
| 2 | 200 | 4 | 67 | 28 | 1,8 min |
| 3 | 300 | 4 | 88 | 31 | 2,2 min |
| 4 | 400 | 4 | 108 | 34 | 2,6 min |
| 5 | 500 | 5 | 133 | 38 | 2,9 min |
| 6 | 600 | 5 | 157 | 40 | 3,1 min |
| 7 | 700 | 5 | 181 | 43 | 3,3 min |
| 8 | 800 | 5 | 204 | 45 | 3,6 min |
| 9 | 900 | 5 | 227 | 46 | 3,8 min |
| 10 | 1000 | 5 | 250 | 47 | 4,1 min |

A simulação soma cerca de 5 minutos nos 3 primeiros andares e 29 minutos nos 10. A velocidade passa de 16 para cerca de 24 no primeiro minuto. Ela supõe jogo perfeito: 10 studs entre explosivos, 3 studs por degrau, 3 segundos de descida por viagem, sem mina, queda ou pausa. O tempo real será maior; o teste com pessoas é que vale.

## 5. Dados salvos

| Campo | Valor inicial | Quando muda |
| --- | --- | --- |
| Força | 0 | Ao subir degrau |
| Explosivos recolhidos na vida | 0 | Ao recolher |
| Andar mais alto liberado | 1 | Ao explodir o teto |
| Explosivos depositados no andar mais alto liberado | 0 | Ao depositar; zera na mesma operação que libera o próximo |

Velocidade, mochila e estágio do teto são calculados, não salvos. A carga na mochila não é salva ao sair do jogo.

- Cada jogador tem uma chave própria: `User_{UserId}`.
- Se os dados não carregarem, o jogador não joga com dados vazios: o jogo avisa e o desconecta, sem salvar nada.

## 6. Monetização [confirmar]

Fora da primeira versão. Ideias: rastros e efeitos de explosão visuais, mochila maior e dobro de força. Nada de itens pagos por sorteio.

## 7. Mapa e estilo visual

Uma torre única, com escada, escorregador, detonador e teto em cada andar. Cores fortes e formas simples.

**Textos:** em português, todos em `src/shared/Data/Texts.luau`.

**Celular:** interface legível e nenhum botão cobrindo os controles de toque.

**Temas:** 1 Canteiro de obras, 2 Fábrica de doces, 3 Selva, 4 Fundo do mar, 5 Deserto, 6 Gelo, 7 Vulcão, 8 Nuvens de tempestade, 9 Espaço, 10 Portões do céu.

**Explosivos:** foguetes, bombinhas e bombas de tinta coloridas, combinando com o tema do andar.

Nomes que o código procura no Workspace:

- `Tower/Floor01` a `Tower/Floor10`
- Em cada andar: `Steps` (degraus `Step01` a `Step50`), `Slide`, `Detonator`, `Ceiling`, `Arrival`, `ExplosiveArea`, `MineArea`
- Dentro de `Ceiling`, um modelo por estágio: `Stage0`, `Stage20`, `Stage50`, `Stage75`
- `Base`, com `Elevator` e `SpawnLocation`

**Publicação:** `publicar-teste.yml` substitui o place inteiro pelo que está no Git. Não usar esse workflow enquanto o mapa existir só no Studio; antes, exportar o mapa para o repositório.

## 8. Fora do escopo da primeira versão

- Andares 4 a 10
- Renascimento. Na simulação da versão 2, só aumentar a força em 50% por renascimento encurta pouco a partida, de 33 para 29 minutos; precisa de um prêmio melhor.
- Loja e itens pagos
- Mascotes, trocas, placar e modo cooperativo

## 9. Critério do primeiro teste

Mapa cinza, 3 andares. Seguir em frente só se jogadores que nunca viram o jogo:

1. entenderem o ciclo sem explicação;
2. perceberem que cada depósito danifica o teto e fizerem a explosão final;
3. quiserem continuar depois do andar 3.

## 10. Pendências

Adiadas na versão 3. Não programar sem nova decisão.

- **Última viagem fraca:** do andar 5 em diante, a explosão final usa só a sobra da meta (18 explosivos no andar 5). Ideia: ajustar as metas.
- **Motivo para voltar amanhã:** o jogo simulado dura cerca de 29 minutos e nada vem depois do andar 10. Ideia: decidir o renascimento antes de fazer os andares 4 a 10.
- **Força ao sair e entrar:** os degraus já usados na subida não são salvos, então sair e entrar os rearma sem depósito. Ideia: salvar se a subida já foi usada. Decidir junto com os dados salvos.
- **Checagem de velocidade:** adiada na menor versão jogável, mas obrigatória antes de abrir ao público.
- **Server Authority:** recusado por enquanto. Reavaliar antes de placar ou trocas.
