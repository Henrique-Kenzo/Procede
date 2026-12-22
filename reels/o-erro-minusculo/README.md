# O Erro Minúsculo

Reels de 30 a 45 s com histórias reais de falhas pequenas que causaram desastres enormes.

## Formato fixo

1. **0–4 s: prejuízo.** O número gigante, sem saudação nem vinheta.
2. **4–9 s: pista falsa.** "Não foi X. Não foi Y. Foi [coisa banal]."
3. **9–24 s: contexto.** Só o necessário, com um aviso que alguém ignorou.
4. **24–36 s: o erro acorda.** A tela enche.
5. **36–42 s: a causa em uma frase, e "E foi assim que..."** A frase continua no primeiro segundo do vídeo.

**Regras:** só casos com fonte, citada na legenda. Erro de sistema ou processo, sem expor nem ridicularizar uma pessoa.
**Visual:** papel salmão de jornal financeiro, tinta preta e vermelho reservado para o erro e o dinheiro perdido.

## Ep. 1: Knight Capital (vídeo pronto)

Grave ouvindo o vídeo no fone. Fale cada frase quando a legenda dela aparecer.

| Tempo | Narração |
|---|---|
| 0:00 | Esta empresa perdeu 460 milhões de dólares em 45 minutos. |
| 0:04 | Não foi hacker. Não foi golpe. *(pausa)* Foi um servidor esquecido. |
| 0:09 | Em 2012, a Knight Capital atualizou seu sistema de compra e venda de ações. |
| 0:14 | Eram oito servidores. O código novo chegou em sete. |
| 0:18 | Ninguém conferiu. O sistema mandou 97 e-mails de alerta. *(pausa)* Ninguém agiu. |
| 0:24 | A bolsa abriu. O oitavo servidor acordou um código antigo. |
| 0:27 | Para atender 212 pedidos, ele disparou mais de 4 milhões de ordens. |
| 0:32 | 45 minutos depois, 460 milhões de dólares a menos. |
| 0:36 | Tudo porque um servidor ficou para trás. |
| 0:39 | E foi assim que... *(termine com a voz no ar, sem baixar o tom)* |

**Legenda do post:**
> Oito servidores. Sete atualizados. Um esquecido.
> Qual foi o menor erro que já te deu o maior prejuízo? 👇
> Fonte: SEC, comunicado 2013-222.

Fontes: [SEC 2013-222](https://www.sec.gov/newsroom/press-releases/2013-222) (ordens, pedidos, tempo, prejuízo), [ordem da SEC](https://contracts.justia.com/companies/kcg-holdings-inc-18985/contract/555902) (servidor, e-mails).
A Knight estimou primeiro US$ 440 milhões; a SEC registra "mais de US$ 460 milhões".

## Ep. 2: Mars Climate Orbiter

- **0–4 s:** A NASA perdeu uma sonda de 125 milhões de dólares por causa de uma conversão.
- **4–9 s:** Não foi asteroide. Não foi falha no motor. Foi uma unidade de medida.
- **9–18 s:** Em 1999, a sonda chegava a Marte. Na Terra, um programa calculava cada empurrãozinho dos propulsores em libras.
- **18–24 s:** Só que o programa que recebia os números esperava newtons. Cada valor chegava mais de quatro vezes menor.
- **24–33 s:** O plano era passar a 226 quilômetros de Marte. Ela passou cerca de 170 quilômetros mais baixo. E entrou na atmosfera.
- **33–40 s:** A sonda nunca mais respondeu. Tudo porque ninguém converteu um número. E foi assim que...

**Visual:** duas réguas que parecem iguais; a trajetória desvia até a tela ficar vermelha.
Fontes: [relatório da NASA](https://discovery.larc.nasa.gov/PDF_FILES/MCO_report_2.pdf), [JPL](https://www.jpl.nasa.gov/news/mars-climate-orbiter-team-finds-likely-cause-of-loss/), [IEEE Spectrum](https://spectrum.ieee.org/why-the-mars-probe-went-off-course).

## Ep. 3: Ariane 5

- **0–4 s:** Este foguete durou 40 segundos. Um número não coube na memória.
- **4–9 s:** Não foi o combustível. Não foi o clima. Foi um número grande demais.
- **9–18 s:** Em 1996, o Ariane 5 estreou usando um software herdado do Ariane 4, um foguete com outra trajetória.
- **18–25 s:** Uma parte guardava a velocidade em um espaço que só ia até 32.767. No Ariane 4, sempre coube.
- **25–33 s:** O Ariane 5 passou do limite. O sistema de navegação desligou. O foguete virou e se despedaçou.
- **33–40 s:** E o pior: depois da decolagem, aquele cálculo não servia para nada. E foi assim que...

**Visual:** um contador de velocidade dentro de uma caixa; em 32.767 a caixa estoura.
Fontes: [relatório da comissão de inquérito](https://www-users.cse.umn.edu/~arnold/disasters/ariane5rep.html), [ESA](https://www.esa.int/Newsroom/Press_Releases/Ariane_501_-_Presentation_of_Inquiry_Board_report).

## Ep. 4: GitLab

- **0–4 s:** Ele percebeu o erro em dois segundos. Já tinha apagado quase 300 gigas.
- **4–9 s:** Não foi invasão. Não foi vírus. Foi a janela errada.
- **9–18 s:** Janeiro de 2017. O GitLab estava lento, e um engenheiro foi limpar o banco de dados reserva.
- **18–24 s:** Só que o terminal estava no banco principal. De 300 gigas, sobraram 4 e meio.
- **24–33 s:** Tudo bem, tem backup. Eles abriram a pasta dos backups: vazia. O processo vinha falhando sem ninguém ver.
- **33–40 s:** O que salvou foi uma cópia feita à mão, por acaso, seis horas antes. E foi assim que...

**Visual:** dois terminais idênticos, `db1` e `db2`; a barra de 300 GB despenca.
Fontes: [relatório do GitLab](https://about.gitlab.com/blog/postmortem-of-database-outage-of-january-31/), [relato do incidente](https://about.gitlab.com/blog/gitlab-dot-com-database-incident).

## Ep. 5: Citibank

- **0–4 s:** O banco queria pagar 7,8 milhões. Mandou 894 milhões.
- **4–9 s:** Não foi fraude. Não foi hacker. Foram duas caixinhas desmarcadas.
- **9–18 s:** Em 2020, o Citibank ia pagar os juros de um empréstimo da Revlon. Para segurar o valor principal, era preciso marcar três campos.
- **18–24 s:** Marcaram um. Três pessoas revisaram. As três aprovaram.
- **24–33 s:** O dinheiro saiu. Parte de quem recebeu respondeu: não vamos devolver. Eram uns 500 milhões.
- **33–40 s:** Só em 2022 a Justiça deu razão ao banco. Dois anos de briga por duas caixinhas. E foi assim que...

**Visual:** três caixinhas na tela, só uma marcada; o valor cresce de 7,8 para 894.
Fontes: [CNBC](https://www.cnbc.com/2022/09/08/citigroup-wins-appeal-over-mistaken-revlon-wire-transfer.html), [análise do caso](https://jdsupra.com/legalnews/too-complex-to-succeed-citibank-6406989), [National Law Review](https://natlawreview.com/article/when-six-eyes-just-aren-t-enough).

## Editar o vídeo

Abra `ep01-knight-capital/fonte/cena.html` no navegador para ver a animação. Os textos e tempos ficam na lista `CAPS`.
Para gerar o MP4 (Node com Playwright, Python com NumPy, ffmpeg), dentro de `fonte/`:

```sh
python3 audio.py /tmp/trilha.wav && node render.cjs ../ep01-knight-capital.mp4 /tmp/trilha.wav
```
