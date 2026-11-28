# Aranha Volt — arquivos da skin para o Roblox

| Arquivo | O que é | Onde usar |
|---|---|---|
| `aranha-volt-camisa.png` | Molde de **Camisa clássica** (585×559) | Tronco + braços |
| `aranha-volt-calca.png` | Molde de **Calça clássica** (585×559) | Quadril + pernas |
| `aranha-volt-mascara-decal.png` | Lentes da máscara (512×512, fundo transparente) | Decal na cabeça, só no Studio |
| `previa-*.png` | Prévia ampliada com fundo cinza | Só para ver — **não envie** |

As camisas e calças clássicas funcionam em qualquer corpo R15, inclusive nos corpos novos com braços e pernas mais realistas: o Roblox estica o molde sobre a malha do corpo.

## Pôr no seu avatar (Marketplace)
1. Entre em create.roblox.com → **Creations** → **Avatar Items** → **Classic Shirts** → Upload.
2. Envie `aranha-volt-camisa.png`. Depois faça o mesmo em **Classic Pants** com `aranha-volt-calca.png`.
3. Para vestir no seu avatar, o item precisa ser publicado no Marketplace. O Roblox cobra uma taxa em Robux por item publicado (confira o valor atual na tela de envio).
4. No editor de avatar: escolha um corpo R15 todo em **preto (#16171D)**, vista a camisa e a calça.
5. Rosto/máscara: escolha uma cabeça lisa e um rosto escuro ou sem expressão no catálogo. O decal da máscara não vira item de avatar.

## Usar de graça dentro do seu jogo (Roblox Studio)
1. No Studio, abra **Asset Manager** → **Bulk Import** e importe os três PNGs.
2. No seu personagem (StarterCharacter), adicione um objeto **Shirt** e um **Pants** e coloque o ID das imagens em `ShirtTemplate` e `PantsTemplate`.
3. Na cabeça, adicione um **Decal** com face **Front** e a imagem `aranha-volt-mascara-decal.png`. (Em cabeças dinâmicas novas o decal pode não aparecer; use uma cabeça clássica.)

## O que não está incluído
Roupa 3D em camadas (layered clothing) e corpos novos exigem modelagem 3D no Blender com "cages" — não fazem parte destes arquivos.

## Modelo 3D (`aranha-volt.glb`)
Boneco 3D da Aranha Volt (corpo R15 com mãos e dedos), já com a textura dentro do arquivo. `aranha-volt-textura.png` é a mesma textura separada, caso precise.

1. No Roblox Studio: aba **Home** (ou **Avatar**) → **Import 3D** → escolha `aranha-volt.glb`.
2. Na janela de importação, confira a prévia e clique em **Import**. Ele entra no jogo como um **Model** com 33 peças (cabeça, tronco, braços, mãos, dedos, pernas).
3. Se ficar pequeno, selecione o Model e use **Scale** — ou ajuste a escala na janela de importação.

Isso serve como estátua, NPC ou decoração no seu jogo. Para virar o corpo jogável do seu avatar ele precisaria ser rigado (ossos) — o Studio tem a ferramenta **Avatar Setup** para isso, mas ela exige um modelo preparado para avatar e não foi testada com este arquivo.
