# Stairway to Heaven (nome provisório)

Concept versão 6, de 31 de dezembro de 2026. Itens com **[confirmar]** são propostas ainda não aprovadas pelo dono do jogo. Não programe um item marcado sem perguntar.

**Ajuste na versão 6, em 1º de janeiro de 2027:** recolher é sempre bom. Com o inventário cheio, a fruta melhor entra no lugar da pior.

**O que mudou da versão 5:** ao quebrar o teto, o jogador escolhe entre repetir o andar, com a força original e mais velocidade, ou seguir para o próximo. A velocidade deixa de ser fixa, e os andares crescem com a altura.

**O que mudou da versão 4:** inventário de 15 espaços, meta de 18 mil no andar 1, primeiras rachaduras já no primeiro disparo, e regras para energia excedente, números abreviados e disparos dos outros. As metas dos andares 2 a 10 serão recalculadas.

**O que mudou da versão 3:** frutas no lugar de explosivos, canhão no lugar do detonador, inventário por fruta, velocidade fixa, e o teto passa a pedir energia (carga × força). O protótipo anterior está no Git com a marca `prototipo-1`.

## 1. Essência

- **Frase única:** recolha frutas, suba a escada, carregue o canhão e quebre o teto a tiros de fruta, andar por andar, até o céu.
- **Gênero e público:** progressão, para todas as idades. Visual cartunesco, sem ferimento, sangue ou armas realistas. O canhão é um brinquedo de festa: atira frutas e espirra suco colorido.
- **O que o jogador faz a cada 30 segundos:** corre pelo andar escolhendo frutas, sobe a escada, dispara o canhão, vê o teto rachar e desce pelo escorregador para buscar mais.
- **Por que ele volta amanhã:** quer ver o próximo andar, suas frutas novas e chegar ao céu.

### Princípio: recolher é sempre bom

A criança é atraída pela melancia e captura tudo o que estiver no caminho. **Nenhuma fruta recolhida pode impedir ou piorar a captura de outra melhor.** Toda regra nova de coleta precisa respeitar isto.

### Ciclo principal

1. **Recolher** frutas. Cada uma ocupa um espaço no inventário e soma seu valor à carga.
2. **Subir** a escada. Cada degrau aumenta a força.
3. **Disparar** o canhão, no topo. A carga multiplicada pela força vira energia e danifica o teto.
4. **Descer** pelo escorregador e repetir até atingir a energia do andar.
5. **Disparo final:** com 100% da energia, o teto explode.
6. **Escolher:** repetir o andar para ficar mais rápido, ou ser lançado ao próximo.

### A fórmula

**Energia do disparo = carga × força**

- **Carga:** soma dos valores das frutas no inventário.
- **Força:** cresce a cada degrau. Só volta atrás quando o jogador escolhe repetir.

Exemplo: 9 maçãs (9 × 1), 5 bananas (5 × 3) e 1 melancia (1 × 10) enchem os 15 espaços e dão carga 34. Com força 150, a energia é 5.100.

## 2. Partida

- **Jogadores por servidor:** até 5.
- **Modo:** individual. Os jogadores se veem, mas não competem nem interferem um no outro.
- **Frutas, minas e teto:** próprios de cada jogador. Ninguém vê nem recolhe as frutas de outro.
- **Disparos:** o parcial aparece para os outros jogadores em versão reduzida; o final aparece inteiro para todos.
- **Estado do teto:** cada jogador vê o dano do seu próprio teto. No servidor o teto é sempre sólido: não se abre passagem, é o servidor que lança ao próximo andar quem o explodiu.
- **Fim:** explodir o teto do andar 10 e chegar ao céu.
- **Places:** um só.

## 3. Sistemas

### Andares
- 10 andares no total. A primeira versão de teste tem 3.
- O andar 0 é a base, com elevador para qualquer andar já liberado.
- Um andar liberado continua liberado.
- A energia vale só para o andar mais alto liberado. Nos andares já concluídos, o canhão não aceita carga.

### Frutas
- Cada andar tem 3 frutas, uma de cada raridade.
- 60 frutas visíveis por jogador. O andar começa com 42 baixas, 15 médias e 3 altas.
- Uma fruta recolhida reaparece em outro ponto do andar 2 segundos depois, com a raridade sorteada de novo em 70/25/5. Assim não dá para recolher só as raras.
- O servidor sorteia tipo e posição.
- Encostar recolhe, a até 3 studs. Não é preciso desviar de nenhuma: as comuns nunca tiram o lugar das melhores.
- A raridade se reconhece pela forma, pelo tamanho e pelo brilho, não só pela cor: baixa sem efeito, média um pouco maior com brilho leve, alta maior com um facho de luz que chama a atenção de qualquer ponto do andar.

| Raridade | Chance | Valor na carga |
| --- | --- | --- |
| Baixa | 70% | 1 |
| Média | 25% | 3 |
| Alta | 5% | 10 |

### Inventário
- 15 espaços, somando todas as frutas. O tamanho é fixo nesta versão. Com mais espaço, cabe fruta demais e buscar as raras deixa de compensar.
- Com espaço, toda fruta encostada entra, sem exceção.
- Com o inventário cheio, a fruta melhor sempre entra no lugar da pior. A que sai desaparece; não volta ao chão.
- A troca parece um ganho: a fruta que entrou ganha destaque e a carga sobe na tela. A que sai some de forma discreta.
- Com o inventário cheio, encostar em fruta igual ou pior não faz nada: sem som, sem aviso, e ela continua no chão.
- O aviso de inventário cheio aparece uma vez a cada enchimento, junto com a trilha até a escada.
- A interface separa duas ideias: **quantas frutas cabem** (12/15) e **o poder da mochila** (carga). A carga é o número de maior destaque e sobe com animação a cada fruta.
- Mostra também as 3 frutas do andar com a quantidade de cada uma e a energia prevista (carga × força).
- O canhão esvazia o inventário a cada disparo.
- Sem álbum, venda ou troca nesta versão.

### Repetir ou seguir
Ao quebrar o teto, o jogador escolhe em um painel com dois botões grandes:

| Escolha | Força | Teto | Velocidade |
| --- | --- | --- | --- |
| **Repetir** | Volta à original | Volta inteiro | +1 ponto |
| **Seguir** | Mantém | Próximo andar | +0,5 ponto |

- O painel mostra a velocidade atual e a que o jogador terá em cada escolha.
- Sem limite de tempo. Quem sair do jogo sem escolher não perde a conquista e escolhe ao voltar.
- O próximo andar só é liberado para quem escolhe seguir.
- O ganho de velocidade nunca se perde, em nenhuma escolha, queda ou mina.
- Repetir sempre vale a pena um pouco menos que da vez anterior. Não há limite de repetições.
- Repetir refaz sempre o andar que o jogador acabou de concluir, com a força que ele tinha ao entrar nele. No andar 1, essa força é 100.

### Chegada ao céu [confirmar]
Depois do andar 10, o jogador escolhe entre:

- **Renascer:** recomeça o mesmo prédio com um ganho permanente novo, diferente da velocidade.
- **Novo mundo:** um prédio novo, com outros temas e frutas.

O ganho do renascimento ainda não foi definido.

### Velocidade
- Começa em 20 studs por segundo e cresce com os pontos ganhos ao repetir e seguir.
- **Velocidade = 20 × (1 + 1,2 × (1 − e^(−pontos ÷ 10,4)))**
- Nunca passa de 44 studs por segundo, para a escada e a coleta continuarem controláveis.

### Tamanho dos andares
- Cada andar tem distâncias 25% do andar 1 maiores que o anterior. No andar 10, são cerca de 3 vezes as do andar 1.
- É o que dá sentido à velocidade: em andares grandes, quem repetiu no começo ganha tempo.

### Degraus e força
- A força começa em 100. Cada degrau dá força igual ao número do andar.
- Cada degrau vale uma vez por subida, e só para cima.
- Uma subida só conta se começar por um dos 3 primeiros degraus.
- Os degraus voltam a valer depois de um disparo com ao menos 1 fruta.
- Descer, parar ou pular no mesmo degrau não rende força.
- A escada e a plataforma do canhão têm corrimão alto. O escorregador empurra para baixo e não serve de atalho para subir.

### Canhão e teto
- Chegar ao canhão com frutas dispara tudo de uma vez, na hora.
- O disparo mostra as frutas recolhidas voando até o teto e espirrando suco nas cores delas.
- O tamanho do disparo acompanha a porcentagem da meta que ele cumpriu.
- O número da energia aparece grande no momento do disparo, inteiro, mesmo quando passa da meta. O excesso se perde: não vai para o próximo andar.
- O primeiro disparo de cada andar sempre mostra as primeiras rachaduras, mesmo abaixo de 20%. A porcentagem não muda por isso.
- No disparo parcial de outro jogador, as frutas dele aparecem em quantidade reduzida, nas cores certas.
- Todo disparo tem som e um tremor leve de câmera, mais fortes no final. O jogador pode desligar o tremor.
- A câmera só sai do jogador quando o teto muda de estágio, para mostrá-lo.
- O dano é permanente: a energia entregue está segura, e o teto nunca se conserta.
- Se um disparo passar por mais de um estágio, o teto mostra cada um em sequência rápida, cerca de 0,4 segundo cada. Em 100%, a contagem começa depois da sequência.
- Ao chegar a 100%, o servidor registra o andar como concluído e zera a energia na mesma operação. A contagem de 3 segundos até o disparo final é só visual: quem sair durante ela não perde a conquista. O painel de escolha aparece depois do disparo final.

| Energia atingida | Estado do teto |
| --- | --- |
| 0% | Inteiro |
| 20%, ou o primeiro disparo | Primeiras rachaduras |
| 50% | Pedaços caem e entra luz |
| 75% | Buraco pequeno, dá para espiar o próximo andar |
| 100% | Disparo final e escolha: repetir ou seguir |

### Queda e minas
- **Cair do prédio ou pisar em uma mina** leva o jogador à base, no andar 0. Enquanto a base não existir, leva à chegada do andar.
- **Resetar o personagem** vale como cair do prédio.
- Cair dentro do andar, sem sair do prédio, não tira nada.
- A mina lança o jogador pelos ares, em tom cômico. Não há dano nem morte.
- **O que perde:** só as frutas do inventário.
- **O que mantém:** força, velocidade, andares liberados, energia entregue e dano do teto.
- O bloco `Restart` do protótipo é só ferramenta de teste: volta tudo ao início, inclusive a força.
- Volta ao andar em segundos, pelo elevador.
- Minas aparecem a partir do andar 2, piscam e fazem som de aviso. Nunca ficam na escada, no escorregador nem perto do ponto de chegada.
- Depois de voltar ao andar, o jogador fica 3 segundos imune.

A graça está na escolha: disparar logo que encher, ou andar mais atrás das raras, trocando as comuns por elas, com o risco de pisar em uma mina.

### Regras de segurança
- O servidor decide coleta, raridade, força, inventário, energia, disparo e andar.
- O servidor confere distância e frequência de cada coleta.
- **Obrigatório antes de abrir ao público, fora do protótipo:** o servidor confere a velocidade. Movimento acima do possível não rende coleta, degrau nem disparo, e o jogador volta à última posição válida.
- O Server Authority da Roblox não é usado por enquanto. Reavaliar antes de criar placar ou trocas.
- O cliente só mostra objetos, efeitos e interface.

## 4. Números

Valores iniciais, para ajustar no teste. Todos ficam em `src/shared/Data`.

| Regra | Valor |
| --- | --- |
| Velocidade inicial | 20 |
| Velocidade máxima | 44 |
| Pontos de velocidade | repetir 1, seguir 0,5 |
| Crescimento dos andares | 25% do andar 1 a cada andar |
| Espaços no inventário | 15 |
| Raio de coleta | 3 studs |
| Frutas visíveis por jogador | 60 |
| Degraus por andar | 50 |
| Força inicial | 100 |
| Força por degrau | número do andar |
| Estágios do teto | 20%, 50%, 75% e 100% |
| Tempo de cada estágio na sequência | 0,4 s |

| Andar | Energia para o teto | Disparos | Força ao final | Tempo simulado |
| --- | --- | --- | --- | --- |
| 1 | 18 mil | 3 | 250 | 1,5 min |
| 2 | recalcular | 4 | 650 | 1,5 min |
| 3 | recalcular | 4 | 1.250 | 1,5 min |
| 4 | recalcular | 4 | 2.050 | 1,5 min |
| 5 | recalcular | 4 | 3.050 | 1,5 min |
| 6 | recalcular | 4 | 4.250 | 1,5 min |
| 7 | recalcular | 5 | 6.000 | 1,9 min |
| 8 | recalcular | 4 | 7.600 | 1,5 min |
| 9 | recalcular | 5 | 9.850 | 1,9 min |
| 10 | recalcular | 5 | 12.350 | 1,9 min |

A tabela é de um jogador que escolhe as frutas, sem mina, queda ou pausa. Nos andares 2 a 10, disparos, força e tempo ainda são os da versão 4, com 25 espaços, e mudam junto com as metas. O tempo real será maior; o teste com pessoas é que vale.

**Ganho de velocidade por repetição no andar 1:**

| Repetições | Ganho | Velocidade |
| --- | --- | --- |
| 1 | 11% | 22 |
| 2 | 21% | 24 |
| 3 | 30% | 26 |
| 5 | 46% | 29 |
| 10 | 74% | 35 |
| 20 | 102% | 40 |

**Balanceamento de repetir:** em uma simulação dos 10 andares, com 3 disparos no andar 1 subindo até 8 no andar 10, o tempo total até o céu fica entre 34,6 e 35,2 minutos para quem repete o andar 1 de zero a cinco vezes. O melhor caso é repetir 2 vezes. Repetir é uma escolha de estilo, não obrigação nem erro. Com andares do mesmo tamanho, repetir só faria perder tempo.

**Buscar as raras compensa:** no andar 1, em uma simulação com a troca, quem vai atrás das melancias e continua trocando de 5 a 10 segundos depois de encher leva carga de 50 a 60 e termina em cerca de 85 segundos, com 2 ou 3 disparos. Quem pega o que está mais perto e sobe ao encher leva carga 29 e termina em cerca de 99, com 3 ou 4. Ficar 20 segundos trocando já não compensa: o tempo volta a 99.

Números aparecem inteiros até 9.999. Daí em diante, abreviados com no máximo uma casa decimal, sempre arredondada para baixo: 8.850, 25 mil, 12,2 mil, 1,2 mi.

## 5. Dados salvos

| Campo | Valor inicial | Quando muda |
| --- | --- | --- |
| Força | 100 | Ao subir degrau; volta à original ao repetir |
| Força ao entrar no andar | 100 | Ao seguir para o próximo |
| Pontos de velocidade | 0 | Ao repetir ou seguir |
| Andar concluído esperando escolha | não | Ao quebrar o teto; limpa ao escolher |
| Andar mais alto liberado | 1 | Ao escolher seguir |
| Energia entregue no andar mais alto liberado | 0 | A cada disparo; zera na mesma operação que libera o próximo |

A velocidade e o estágio do teto são calculados, não salvos. As frutas do inventário não são salvas ao sair do jogo.

- Cada jogador tem uma chave própria: `User_{UserId}`.
- Se os dados não carregarem, o jogador não joga com dados vazios: o jogo avisa e o desconecta, sem salvar nada.

## 6. Monetização [confirmar]

Fora da primeira versão. Ideias: mais espaços no inventário, canhões e respingos com visual especial, rastros. Nada de itens pagos por sorteio.

## 7. Mapa e estilo visual

Uma torre única, com escada, escorregador, canhão e teto em cada andar. Cores fortes e formas simples.

**Textos:** em português, todos em `src/shared/Data/Texts.luau`.

**Celular:** interface legível e nenhum botão cobrindo os controles de toque.

**Frutas:** modelos 3D arredondados, reconhecíveis de longe e leves, com menos de 500 triângulos cada. Sem marcas nem personagens de terceiros.

| Andar | Tema | Baixa (70%) | Média (25%) | Alta (5%) |
| --- | --- | --- | --- | --- |
| 1 | Pomar | Maçã | Banana | Melancia |
| 2 | Fábrica de doces | Cereja | Morango | Maçã do amor |
| 3 | Selva | Goiaba | Mamão | Abacaxi |
| 4 | Fundo do mar | Limão | Coco | Carambola |
| 5 | Deserto | Tâmara | Figo | Pitaya |
| 6 | Gelo | Mirtilo | Kiwi | Framboesa |
| 7 | Vulcão | Laranja | Manga | Romã |
| 8 | Nuvens de tempestade | Ameixa | Pera | Pêssego |
| 9 | Espaço | Uva | Lichia | Melão |
| 10 | Portões do céu | Maçã verde | Pera dourada | Maçã dourada |

A lista de frutas é **[confirmar]** do andar 2 em diante.

Nomes que o código procura no Workspace:

- `Tower/Floor01` a `Tower/Floor10`
- Em cada andar: `Steps` (degraus `Step01` a `Step50`), `Slide`, `Cannon`, `Ceiling`, `Arrival`, `FruitArea` e, do andar 2 em diante, `MineArea`
- Dentro de `Ceiling`, um modelo por estágio: `Stage0`, `Stage20`, `Stage50`, `Stage75`
- `Base`, com `Elevator` e `SpawnLocation`

**Publicação:** `publicar-teste.yml` substitui o place inteiro pelo que está no Git. Não usar esse workflow enquanto o mapa existir só no Studio; antes, exportar o mapa para o repositório.

## 8. Fora do escopo da primeira versão

- Andares 4 a 10
- Renascimento no céu e novos mundos
- Álbum de frutas, venda e troca
- Loja e itens pagos
- Mascotes, placar e modo cooperativo

## 9. Critério do primeiro teste

Seguir em frente só se jogadores que nunca viram o jogo:

1. entenderem o ciclo sem explicação;
2. perceberem que fruta rara vale mais e mudarem o caminho para buscá-la;
3. perceberem que cada disparo danifica o teto e fizerem o disparo final;
4. entenderem a escolha entre repetir e seguir, e sentirem a diferença de velocidade;
5. quiserem continuar depois do último andar disponível.

## 10. Pendências

Não programar sem nova decisão.

- **Metas dos andares 2 a 10:** recalcular para 15 espaços e para os andares maiores antes de fazer o andar 2. Mirar em 3 disparos nos primeiros andares e até 8 no último.
- **Disparo de 1 fruta rearma a escada:** dá para ganhar força quase sem recolher. No andar 1 é mais lento que jogar normalmente. Rever junto com os dados salvos.
- **Motivo para voltar amanhã:** o jogo simulado dura poucos minutos (cerca de 16 na versão 4, a recalcular) e nada vem depois do andar 10. Repetir andares ajuda, mas ainda falta algo depois do céu. A direção é renascer com um ganho novo ou abrir um novo mundo. Definir o ganho antes de fazer os andares 4 a 10. Aumentar o inventário não serve, porque buscar as raras deixaria de compensar.
- **Força ao sair e entrar:** os degraus já usados na subida não são salvos, então sair e entrar os rearma sem disparo. Decidir junto com os dados salvos.
- **Checagem de velocidade:** obrigatória antes de abrir ao público.
- **Server Authority:** recusado por enquanto. Reavaliar antes de placar ou trocas.
